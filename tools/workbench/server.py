#!/usr/bin/env python3
"""Case workbench: paste a case in the browser, Claude formalizes it, Lean checks it.

    tools/workbench/.venv/bin/python tools/workbench/server.py [--port 8770]

Then open http://localhost:8770. Claude reads the case, searches the rules
catalog, writes cases/<slug>/case.md and Case.lean, and runs the same check
as `python3 -I tools/case.py check <slug>`, fixing Lean errors until the case
compiles. You can also edit Case.lean in the page and re-check it by hand
(no Claude call).

Credentials for Claude: `ant auth login`, or set ANTHROPIC_API_KEY.
Needs the project built: `lake build TxLaw.Rules TxLaw.Rules.Theft TxLaw.Cases.Harness`.
"""
import argparse
import json
import pathlib
import queue
import re
import subprocess
import sys
import threading
import time
import traceback
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = pathlib.Path(__file__).resolve().parents[2]
CASES = ROOT / "cases"
STATIC = pathlib.Path(__file__).resolve().parent / "static"
SKILL = ROOT / ".claude" / "skills" / "case" / "SKILL.md"
CASE_PY = ROOT / "tools" / "case.py"

MODEL = "claude-opus-5-5"
MAX_TURNS = 40
SLUG_RE = re.compile(r"[a-z0-9][a-z0-9-]{0,80}")

# One Lean process at a time: each check maps ~1.5 GB of .olean files.
LEAN_LOCK = threading.Lock()


# ------------------------------------------------------------------ tools

def run_case_py(*args, timeout=600):
    p = subprocess.run([sys.executable, "-I", str(CASE_PY), *args], cwd=ROOT,
                       capture_output=True, text=True, timeout=timeout)
    return (p.stdout + p.stderr).strip(), p.returncode


def check_slug(slug):
    """Run case.py check on cases/<slug>; return (console output, report.md, ok)."""
    with LEAN_LOCK:
        t = time.time()
        out, code = run_case_py("check", slug)
        secs = time.time() - t
    report_path = CASES / slug / "report.md"
    report = report_path.read_text() if report_path.exists() else ""
    return out, report, code == 0, secs


def safe_read(path):
    """Read-only access for Claude: case files, the harness, rules sources."""
    p = (ROOT / path).resolve()
    if ROOT not in p.parents:
        raise ValueError("path outside the project")
    rel = p.relative_to(ROOT).as_posix()
    if not (rel.startswith(("cases/", "TxLaw/")) and p.suffix in (".md", ".lean")):
        raise ValueError("only .md and .lean files under cases/ or TxLaw/ can be read")
    if not p.exists():
        raise ValueError(f"no file {rel}")
    text = p.read_text()
    if len(text) > 60_000:
        text = text[:60_000] + "\n\n[... truncated at 60,000 characters]"
    return text


TOOLS = [
    {
        "name": "find_blocks",
        "description": "Rank rules blocks (Lean modules) for a case. Give `words` from the facts "
                       "(offense, conduct, amounts, procedure), or `cite` as code and section, e.g. "
                       "'PE 31.03', to list the blocks that cite a section; pass \"\" for the one you do not use. "
                       "Same as `tools/case.py find`.",
        "input_schema": {"type": "object", "additionalProperties": False, "required": ["words", "cite"],
                         "properties": {"words": {"type": "string"}, "cite": {"type": "string"}}},
    },
    {
        "name": "show_block",
        "description": "Show a rules block: its fact types with each field's docstring (units, what "
                       "counts), its rules, and its open questions. Same as `tools/case.py show MODULE`.",
        "input_schema": {"type": "object", "additionalProperties": False, "required": ["module"],
                         "properties": {"module": {"type": "string",
                                                   "description": "e.g. TxLaw.Rules.Theft"}}},
    },
    {
        "name": "read_file",
        "description": "Read a .md or .lean file under cases/ or TxLaw/ (read-only): an existing "
                       "case for its style (cases/<slug>/Case.lean, case.md), the harness "
                       "(TxLaw/Cases/Harness.lean) or a rules module's source.",
        "input_schema": {"type": "object", "additionalProperties": False, "required": ["path"],
                         "properties": {"path": {"type": "string"}}},
    },
    {
        "name": "list_cases",
        "description": "List the slugs of the existing cases, to pick one to read as an example.",
        "input_schema": {"type": "object", "additionalProperties": False, "properties": {}},
    },
    {
        "name": "write_and_check",
        "description": "Write this case's case.md and Case.lean (whole files, replacing the last "
                       "version) and run the check. Returns the checker's console output (compile "
                       "errors with line numbers, failing claims) and report.md. Call it again with "
                       "fixed files until the case compiles.",
        "input_schema": {"type": "object", "additionalProperties": False,
                         "required": ["case_md", "case_lean"],
                         "properties": {"case_md": {"type": "string"},
                                        "case_lean": {"type": "string"}}},
    },
]
for _t in TOOLS:
    _t["strict"] = True
    _t["eager_input_streaming"] = True


SYSTEM_TEMPLATE = """You formalize Texas cases for a Lean 4 project and check them against its rules blocks.
You work through tools, not a shell. The project's own instructions for this job follow;
where they say to run a command, use the tool instead:

- `python3 -I tools/case.py find ...`  -> find_blocks
- `python3 -I tools/case.py show M`    -> show_block
- `python3 -I tools/case.py new SLUG`  -> not needed: the case directory is made for you
- editing case.md / Case.lean and `python3 -I tools/case.py check SLUG` -> write_and_check
- reading an example case or the harness -> list_cases, read_file

Before writing Case.lean the first time, read one or two existing cases close to this one
(list_cases, then read_file on their Case.lean) so you follow the project's conventions.
Never change a rules block; you cannot, and a failing claim is a finding, not a bug to fix.
The Lean namespace for this case is `Cases.{ns}`. When the case compiles, end with a short
report as the instructions' step 7 describes (plain markdown, no preamble).

<project_instructions>
{skill}
</project_instructions>
"""


def namespace(slug):
    ns = "".join(p.capitalize() for p in slug.split("-"))
    return "C" + ns if ns[0].isdigit() else ns


# ------------------------------------------------------------------ jobs

class Job:
    def __init__(self, slug, text):
        self.id = uuid.uuid4().hex[:12]
        self.slug, self.text = slug, text
        self.events = []          # every event so far, so late subscribers can replay
        self.cond = threading.Condition()
        self.done = False
        self.cancelled = False

    def emit(self, kind, **data):
        with self.cond:
            self.events.append({"kind": kind, "t": time.time(), **data})
            self.cond.notify_all()

    def finish(self):
        with self.cond:
            self.done = True
            self.cond.notify_all()


JOBS = {}
NO_CREDENTIALS = ("No Claude credentials: run `ant auth login` or set ANTHROPIC_API_KEY, "
                  "then restart the server.")


def exec_tool(job, name, inp):
    if name == "find_blocks":
        if inp.get("cite"):
            out, _ = run_case_py("find", "--cite", *inp["cite"].split())
        elif inp.get("words"):
            out, _ = run_case_py("find", *inp["words"].split())
        else:
            raise ValueError("give words or cite")
        return out or "no blocks found"
    if name == "show_block":
        out, code = run_case_py("show", inp["module"])
        if code:
            raise ValueError(out)
        return out
    if name == "read_file":
        return safe_read(inp["path"])
    if name == "list_cases":
        return "\n".join(sorted(p.parent.name for p in CASES.glob("*/Case.lean")))
    if name == "write_and_check":
        d = CASES / job.slug
        d.mkdir(exist_ok=True)
        (d / "case.md").write_text(inp["case_md"])
        (d / "Case.lean").write_text(inp["case_lean"])
        job.emit("files", case_md=inp["case_md"], case_lean=inp["case_lean"])
        out, report, ok, secs = check_slug(job.slug)
        job.emit("check", output=out, report=report, ok=ok, seconds=round(secs, 2))
        return f"Checker output ({secs:.1f} s):\n{out}\n\n--- report.md ---\n{report}"
    raise ValueError(f"unknown tool {name}")


def tool_summary(name, inp):
    if name == "find_blocks":
        return f"find blocks: {inp.get('cite') or inp.get('words')}"
    if name == "show_block":
        return f"show {inp['module']}"
    if name == "read_file":
        return f"read {inp['path']}"
    if name == "list_cases":
        return "list cases"
    return "write case files and run Lean"


def run_job(job):
    try:
        import anthropic
    except ImportError:
        job.emit("error", message="The anthropic package is missing: run "
                 "`python3 -m venv tools/workbench/.venv && tools/workbench/.venv/bin/pip install anthropic`.")
        return job.finish()
    try:
        client = anthropic.Anthropic()
        system = SYSTEM_TEMPLATE.format(ns=namespace(job.slug), skill=SKILL.read_text())
        messages = [{"role": "user", "content":
                     f"Case slug: {job.slug}\n\nThe case, as the user gave it:\n\n<case>\n{job.text}\n</case>"}]
        for turn in range(MAX_TURNS):
            if job.cancelled:
                job.emit("error", message="Stopped.")
                break
            job.emit("status", message=f"Claude is working (turn {turn + 1})")
            with client.beta.messages.stream(
                model=MODEL,
                max_tokens=64000,
                system=[{"type": "text", "text": system, "cache_control": {"type": "ephemeral"}}],
                tools=TOOLS,
                messages=messages,
                thinking={"type": "adaptive", "display": "summarized"},
                output_config={"effort": "high"},
                betas=["server-side-fallback-2026-07-01"],
                fallbacks="default",
            ) as stream:
                for ev in stream:
                    if ev.type == "content_block_delta":
                        if ev.delta.type == "thinking_delta":
                            job.emit("thinking", text=ev.delta.thinking)
                        elif ev.delta.type == "text_delta":
                            job.emit("text", text=ev.delta.text)
                resp = stream.get_final_message()
            u = resp.usage
            job.emit("usage", input=u.input_tokens, output=u.output_tokens,
                     cache_read=u.cache_read_input_tokens or 0)
            if resp.stop_reason == "refusal":
                job.emit("error", message="Claude declined this request.")
                break
            messages.append({"role": "assistant", "content": resp.content})
            if resp.stop_reason == "max_tokens":
                job.emit("error", message="The reply hit the output limit.")
                break
            if resp.stop_reason == "pause_turn":
                continue
            calls = [b for b in resp.content if b.type == "tool_use"]
            if not calls:
                break
            results = []
            for c in calls:
                job.emit("tool", name=c.name, summary=tool_summary(c.name, c.input))
                try:
                    out = exec_tool(job, c.name, c.input)
                    results.append({"type": "tool_result", "tool_use_id": c.id, "content": out})
                except Exception as e:  # report to Claude, keep going
                    job.emit("tool_error", name=c.name, message=str(e))
                    results.append({"type": "tool_result", "tool_use_id": c.id,
                                    "content": f"Error: {e}", "is_error": True})
            messages.append({"role": "user", "content": results})
        else:
            job.emit("error", message=f"Stopped after {MAX_TURNS} turns.")
    except anthropic.AuthenticationError:
        job.emit("error", message=NO_CREDENTIALS)
    except TypeError as e:
        if "authentication" not in str(e):
            raise
        job.emit("error", message=NO_CREDENTIALS)
    except anthropic.APIStatusError as e:
        job.emit("error", message=f"Claude API error {e.status_code}: {e.message}")
    except anthropic.APIConnectionError as e:
        job.emit("error", message=f"Could not reach the Claude API: {e}")
    except Exception as e:
        traceback.print_exc()
        job.emit("error", message=f"{type(e).__name__}: {e}")
    job.emit("done")
    job.finish()


# ------------------------------------------------------------------ http

def case_files(slug):
    d = CASES / slug
    get = lambda n: (d / n).read_text() if (d / n).exists() else ""
    return {"slug": slug, "case_md": get("case.md"), "case_lean": get("Case.lean"),
            "report": get("report.md")}


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        if "/events" not in self.path:
            sys.stderr.write("%s %s\n" % (self.command, self.path))

    def send_json(self, obj, code=200):
        body = json.dumps(obj).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def body(self):
        n = int(self.headers.get("Content-Length") or 0)
        return json.loads(self.rfile.read(n) or b"{}")

    def do_GET(self):
        path = self.path.split("?")[0]
        if path == "/api/cases":
            return self.send_json(sorted(p.parent.name for p in CASES.glob("*/Case.lean")))
        m = re.fullmatch(r"/api/cases/([a-z0-9-]+)", path)
        if m:
            if not (CASES / m[1]).is_dir():
                return self.send_json({"error": "no such case"}, 404)
            return self.send_json(case_files(m[1]))
        m = re.fullmatch(r"/api/jobs/(\w+)/events", path)
        if m:
            return self.stream_events(m[1])
        name = "index.html" if path == "/" else path.lstrip("/")
        f = (STATIC / name).resolve()
        if STATIC not in f.parents or not f.is_file():
            return self.send_error(404)
        ctype = {".html": "text/html", ".js": "text/javascript", ".css": "text/css"}.get(f.suffix, "text/plain")
        data = f.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", ctype + "; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-cache")
        self.end_headers()
        self.wfile.write(data)

    def do_POST(self):
        path = self.path.split("?")[0]
        try:
            req = self.body()
        except json.JSONDecodeError:
            return self.send_json({"error": "bad JSON"}, 400)
        if path == "/api/formalize":
            slug, text = (req.get("slug") or "").strip(), (req.get("text") or "").strip()
            if not SLUG_RE.fullmatch(slug):
                return self.send_json({"error": "slug: lowercase letters, digits and hyphens"}, 400)
            if not text:
                return self.send_json({"error": "paste the case first"}, 400)
            if (CASES / slug).exists() and not req.get("overwrite"):
                return self.send_json({"error": f"cases/{slug} already exists", "exists": True}, 409)
            job = Job(slug, text)
            JOBS[job.id] = job
            threading.Thread(target=run_job, args=(job,), daemon=True).start()
            return self.send_json({"job": job.id})
        m = re.fullmatch(r"/api/jobs/(\w+)/stop", path)
        if m and m[1] in JOBS:
            JOBS[m[1]].cancelled = True
            return self.send_json({"ok": True})
        if path == "/api/check":
            slug = (req.get("slug") or "").strip()
            if not SLUG_RE.fullmatch(slug) or not (CASES / slug).is_dir():
                return self.send_json({"error": "no such case"}, 404)
            if "case_lean" in req:
                (CASES / slug / "Case.lean").write_text(req["case_lean"])
            out, report, ok, secs = check_slug(slug)
            return self.send_json({"output": out, "report": report, "ok": ok, "seconds": round(secs, 2)})
        self.send_error(404)

    def stream_events(self, job_id):
        job = JOBS.get(job_id)
        if not job:
            return self.send_error(404)
        self.send_response(200)
        self.send_header("Content-Type", "text/event-stream")
        self.send_header("Cache-Control", "no-cache")
        self.end_headers()
        i = 0
        try:
            while True:
                with job.cond:
                    while i >= len(job.events) and not job.done:
                        job.cond.wait(timeout=15)
                        if i >= len(job.events) and not job.done:
                            self.wfile.write(b": keep-alive\n\n")
                            self.wfile.flush()
                    batch, i = job.events[i:], len(job.events)
                    finished = job.done
                for ev in batch:
                    self.wfile.write(f"data: {json.dumps(ev)}\n\n".encode())
                self.wfile.flush()
                if finished and i >= len(job.events):
                    break
        except (BrokenPipeError, ConnectionResetError):
            pass


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=8770)
    a = ap.parse_args()
    srv = ThreadingHTTPServer(("127.0.0.1", a.port), Handler)
    print(f"case workbench on http://localhost:{a.port}")
    srv.serve_forever()


if __name__ == "__main__":
    main()
