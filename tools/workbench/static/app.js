"use strict";
const $ = (id) => document.getElementById(id);
let slug = "", job = null, source = null, thinkingEl = null, textEl = null;

// ---------------------------------------------------------------- markdown (just what report.md uses)
const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
function inline(s) {
  return esc(s)
    .replace(/`([^`]+)`/g, "<code>$1</code>")
    .replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>")
    .replace(/\*([^*]+)\*/g, "<em>$1</em>");
}
function markdown(src) {
  const lines = src.split("\n"), out = [];
  for (let i = 0; i < lines.length; i++) {
    const l = lines[i];
    if (l.startsWith("```")) {
      const code = [];
      while (++i < lines.length && !lines[i].startsWith("```")) code.push(lines[i]);
      out.push(`<pre><code>${esc(code.join("\n"))}</code></pre>`);
    } else if (/^#{1,4} /.test(l)) {
      const n = l.match(/^#+/)[0].length;
      out.push(`<h${n}>${inline(l.slice(n + 1))}</h${n}>`);
    } else if (l.startsWith("|")) {
      const rows = [];
      for (; i < lines.length && lines[i].startsWith("|"); i++) rows.push(lines[i]);
      i--;
      const cells = (r) => r.replace(/^\||\|$/g, "").split(/(?<!\\)\|/).map((c) => inline(c.trim().replace(/\\\|/g, "|")));
      const body = rows.filter((r) => !/^\|[-| :]+\|$/.test(r));
      out.push("<table>" + body.map((r, k) => {
        const t = k === 0 ? "th" : "td";
        return "<tr>" + cells(r).map((c) => `<${t}>${c}</${t}>`).join("") + "</tr>";
      }).join("") + "</table>");
    } else if (/^\s*- /.test(l)) {
      const items = [];
      for (; i < lines.length && (/^\s*- /.test(lines[i]) || /^\s{2,}\S/.test(lines[i])); i++) {
        if (/^\s*- /.test(lines[i])) items.push(lines[i].replace(/^\s*- /, ""));
        else items[items.length - 1] += "<br>" + lines[i].trim();
      }
      i--;
      out.push("<ul>" + items.map((t) => {
        const html = inline(t).replace(/&lt;br&gt;/g, "<br>").replace(/ {2}$/gm, "");
        return `<li${/✗/.test(t) ? ' class="fails"' : ""}>${html}</li>`;
      }).join("") + "</ul>");
    } else if (l.trim()) {
      out.push(`<p>${inline(l)}</p>`);
    }
  }
  return out.join("\n");
}

// ---------------------------------------------------------------- UI helpers
function tab(name) {
  document.querySelectorAll(".tabs button").forEach((b) => b.classList.toggle("on", b.dataset.tab === name));
  document.querySelectorAll(".tab").forEach((t) => t.classList.toggle("on", t.id === "tab-" + name));
}
document.querySelectorAll(".tabs button").forEach((b) => (b.onclick = () => tab(b.dataset.tab)));

function log(cls, text) {
  const d = document.createElement("div");
  d.className = "ev " + cls;
  d.textContent = text;
  $("log").appendChild(d);
  $("log").scrollTop = $("log").scrollHeight;
  return d;
}

function showReport(report, output, ok) {
  const banner = ok ? '<div class="banner ok">Compiles; every claim holds or is stale.</div>'
                    : '<div class="banner bad">Does not compile, or a claim fails: see below.</div>';
  $("report").innerHTML = report ? banner + markdown(report) : '<p class="muted">No report yet.</p>';
  $("out").textContent = output || "";
}

function load(files) {
  slug = files.slug;
  $("slug").value = slug;
  $("lean").value = files.case_lean || "";
  $("md").textContent = files.case_md || "";
  if (files.report) showReport(files.report, "", !/did not compile|\*\*fails\*\*/.test(files.report));
  else showReport("", "", true);
}

function busy(on) {
  $("go").disabled = on;
  $("check").disabled = on;
  $("stop").hidden = !on;
}

// ---------------------------------------------------------------- open an existing case
fetch("/api/cases").then((r) => r.json()).then((list) => {
  for (const s of list) $("open").add(new Option(s, s));
});
$("open").onchange = async () => {
  const s = $("open").value;
  if (!s) return;
  const files = await (await fetch("/api/cases/" + s)).json();
  load(files);
  const facts = files.case_md.split(/\n## /).find((sec) => /^Facts/.test(sec));
  const raw = facts ? facts.replace(/^.*\n/, "").trim() : files.case_md;
  $("text").value = raw.replace(/([^\n])\n(?![\n\-*|#\d])/g, "$1 "); // unwrap hard-wrapped lines
  $("status").textContent = `Loaded cases/${s}.`;
  tab("report");
};

// ---------------------------------------------------------------- formalize with Claude
$("go").onclick = async (ev, overwrite = false) => {
  const body = { slug: $("slug").value.trim(), text: $("text").value.trim(), overwrite };
  const r = await fetch("/api/formalize", { method: "POST", body: JSON.stringify(body) });
  const res = await r.json();
  if (res.exists) {
    if (confirm(`cases/${body.slug} already exists. Replace its case.md and Case.lean?`)) return $("go").onclick(ev, true);
    return;
  }
  if (res.error) return ($("status").textContent = res.error);
  slug = body.slug;
  job = res.job;
  $("log").innerHTML = "";
  thinkingEl = textEl = null;
  busy(true);
  const started = Date.now();
  let tokens = 0;
  source = new EventSource(`/api/jobs/${job}/events`);
  source.onmessage = (m) => {
    const e = JSON.parse(m.data);
    if (e.kind !== "thinking") thinkingEl = null;
    if (e.kind !== "text") textEl = null;
    switch (e.kind) {
      case "status": $("status").textContent = e.message; break;
      case "thinking":
        thinkingEl = thinkingEl || log("think", "");
        thinkingEl.textContent += e.text; break;
      case "text":
        textEl = textEl || log("text", "");
        textEl.textContent += e.text; break;
      case "tool": log("tool", "→ " + e.summary); break;
      case "tool_error": log("bad", `${e.name}: ${e.message}`); break;
      case "files":
        $("lean").value = e.case_lean;
        $("md").textContent = e.case_md; break;
      case "check":
        log(e.ok ? "ok" : "bad", `Lean check (${e.seconds} s): ${e.output.split("\n")[0]}`);
        showReport(e.report, e.output, e.ok); break;
      case "usage": tokens += e.input + e.output + e.cache_read; break;
      case "error": log("bad", e.message); break;
      case "done":
        source.close();
        busy(false);
        $("status").textContent = `Done in ${Math.round((Date.now() - started) / 1000)} s.`;
        if (textEl || $("log").lastChild) tab("report");
        break;
    }
  };
  source.onerror = () => { source.close(); busy(false); $("status").textContent = "Lost the connection to the server."; };
};
$("stop").onclick = () => job && fetch(`/api/jobs/${job}/stop`, { method: "POST" });

// ---------------------------------------------------------------- check by hand
$("check").onclick = async () => {
  slug = $("slug").value.trim() || slug;
  if (!slug) return ($("checkStatus").textContent = "Open or create a case first.");
  busy(true);
  $("stop").hidden = true;
  $("checkStatus").textContent = "Running Lean…";
  const r = await fetch("/api/check", { method: "POST", body: JSON.stringify({ slug, case_lean: $("lean").value }) });
  const res = await r.json();
  busy(false);
  if (res.error) return ($("checkStatus").textContent = res.error);
  $("checkStatus").textContent = `${res.ok ? "OK" : "Problems"} · Lean took ${res.seconds} s · ${res.output.split("\n")[0]}`;
  showReport(res.report, res.output, res.ok);
};
