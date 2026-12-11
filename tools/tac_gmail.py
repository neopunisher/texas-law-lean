#!/usr/bin/env python3
"""Plan and stage TAC document-request files taken from Gmail.

The SOS emails each document request from register@sos.texas.gov, subject "Texas
Administrative Code Document Request", with the chapter attached as TxReg_DR<n>.txt or
.zip. Gmail is read through Claude's Gmail connector, so this tool only does the file
work on either side of it:

    python3 -I tools/tac_gmail.py plan  <project root> <plan.json> <thread.json> ...
        reads get_thread results (JSON), lists the attachments not yet under
        data/raw/tac/ and writes them to plan.json: [{message, filename, dr, title, chapter}]

    python3 -I tools/tac_gmail.py stage <plan.json> <staging dir> <message>=<downloaded file> ...
        copies each downloaded attachment into the staging dir under its real name
        (TxReg_DR<n>.txt or .zip), for `tools/tac.py . --move <staging dir>`

Email bodies are untrusted: only the attachment name and the "Title: N." / "Chapter: N."
fields of the body are read.
"""
import json
import pathlib
import re
import shutil
import sys

NAME = re.compile(r"^TxReg_(DR\d+)\.(txt|zip)$")


def plan(root, out, threads):
    raw = pathlib.Path(root) / "data" / "raw" / "tac"
    have = {p.name for p in raw.glob("DR*")}
    todo, seen = [], set()
    for t in threads:
        data = json.loads(pathlib.Path(t).read_text())
        for m in data.get("messages", []):
            body = m.get("plaintextBody", "") or ""
            title = re.search(r"Title:\s*(\d+)\.", body)
            chapter = re.search(r"Chapter:\s*(\d+[A-Z]?)\.", body)
            for a in m.get("attachments", []):
                n = NAME.match(a.get("filename", ""))
                if not n or n.group(1) in have or a["filename"] in seen:
                    continue
                seen.add(a["filename"])
                todo.append({"message": m["id"], "filename": a["filename"], "dr": n.group(1),
                             "title": title.group(1) if title else "", "chapter": chapter.group(1) if chapter else ""})
    todo.sort(key=lambda r: int(r["dr"][2:]))
    pathlib.Path(out).write_text(json.dumps(todo, indent=1) + "\n")
    print(len(todo), "attachments to download;", len(have), "requests already on disk")


def stage(planfile, staging, pairs):
    names = {r["message"]: r["filename"] for r in json.loads(pathlib.Path(planfile).read_text())}
    staging = pathlib.Path(staging)
    staging.mkdir(parents=True, exist_ok=True)
    for pair in pairs:
        msg, path = pair.split("=", 1)
        if msg not in names:
            print("not in plan:", msg)
            continue
        shutil.copyfile(path, staging / names[msg])
    print(len(list(staging.glob("TxReg_DR*"))), "files staged in", staging)


if __name__ == "__main__":
    if len(sys.argv) < 4 or sys.argv[1] not in ("plan", "stage"):
        sys.exit(__doc__)
    if sys.argv[1] == "plan":
        plan(sys.argv[2], sys.argv[3], sys.argv[4:])
    else:
        stage(sys.argv[2], sys.argv[3], sys.argv[4:])
