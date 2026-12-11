// Texas law in Lean: the text beside its formalization.
// Reads data/index.json and data/blocks/<block>.json, written by tools/viewer.py.
"use strict";

const $ = (s, el = document) => el.querySelector(s);
const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));

let INDEX = null;
let B = null; // the open block, with derived maps
const cache = new Map();

// ------------------------------------------------------------------ sidebar

function renderSide(q = "") {
  const side = $("#side");
  const needle = q.trim().toLowerCase();
  const groups = new Map();
  for (const b of INDEX.blocks) {
    let hit = null;
    if (needle) {
      const inTitle = (b.title + " " + b.id + " " + b.group).toLowerCase().includes(needle);
      if (!inTitle) {
        const p = b.passages.find(([key, cite, head]) =>
          key.toLowerCase().includes(needle) || cite.toLowerCase().includes(needle) || (head || "").toLowerCase().includes(needle));
        if (!p) continue;
        hit = p;
      }
    }
    if (!groups.has(b.group)) groups.set(b.group, []);
    groups.get(b.group).push([b, hit]);
  }
  const order = [...groups.keys()].sort((a, b) => rank(a) - rank(b) || a.localeCompare(b));
  side.innerHTML = order.map((g) => {
    const items = groups.get(g);
    const open = needle || (B && items.some(([b]) => b.id === B.id)) ? " open" : "";
    return `<details${open}><summary>${esc(g)} <span class="n">${items.length}</span></summary>` +
      items.map(([b, hit]) => {
        const href = "#" + slugOf(b.id);
        const dp = hit ? ` data-p="${esc(hit[0])}"` : "";
        const meta = hit ? esc(hit[1]) + (hit[2] ? " · " + esc(hit[2].toLowerCase()) : "")
          : `${b.linked} of ${b.decls} declarations linked · ${b.passages.length} passages`;
        return `<a href="${href}" data-id="${esc(b.id)}"${dp}${B && B.id === b.id ? ' class="on"' : ""}>${esc(b.title)}<span class="m">${meta}</span></a>`;
      }).join("") + "</details>";
  }).join("") || `<div class="hit">Nothing matches.</div>`;
}

function rank(g) {
  if (g === "Texas Constitution") return 0;
  if (g === "City of Houston") return 2;
  if (g.startsWith("Harris")) return 3;
  return 1;
}

// ------------------------------------------------------------------ loading

async function openBlock(id, focus) {
  const meta = INDEX.blocks.find((b) => b.id === id);
  if (!meta) return;
  if (!B || B.id !== id) {
    let data = cache.get(id);
    if (!data) {
      data = await (await fetch("data/blocks/" + meta.file)).json();
      cache.set(id, data);
    }
    B = prepare(data);
    renderBlock();
    document.querySelectorAll("#side a.on").forEach((a) => a.classList.remove("on"));
    const a = document.querySelector(`#side a[data-id="${CSS.escape(id)}"]`);
    if (a) { a.classList.add("on"); a.closest("details").open = true; }
  }
  clearSel();
  if (focus && focus.p) {
    const [key, path] = splitTarget(focus.p);
    const ids = targetParas(key, path);
    if (ids.length) selectPara(ids[0]);
    else { const el = document.getElementById(passageId(key)); reveal(el); }
  } else if (focus && focus.d) {
    const i = B.decls.findIndex((d) => d.name === focus.d);
    if (i >= 0) selectDecl(i);
  }
}

function splitTarget(t) {
  const k = t.indexOf("/");
  return k < 0 ? [t, ""] : [t.slice(0, k), t.slice(k + 1)];
}

const passageId = (key) => "ps-" + key.replace(/[^\w-]/g, "_");

function prepare(data) {
  const b = { ...data, paraByKey: new Map(), declsOfPara: new Map(), wholeOf: new Map() };
  data.passages.forEach((p, i) => {
    const m = new Map(); // pathStr -> [para ids]
    p.paras.forEach((q, j) => {
      q.id = `p${i}_${j}`;
      q.pathStr = (q.path || []).join("/");
      if (!m.has(q.pathStr)) m.set(q.pathStr, []);
      m.get(q.pathStr).push(q.id);
    });
    b.paraByKey.set(p.key, m);
  });
  // Resolve each link to the nearest path the text has.
  data.decls.forEach((d, di) => {
    d.targets = [];
    for (const [key, path] of d.links || []) {
      const m = b.paraByKey.get(key);
      if (!m) continue;
      let rp = path;
      while (rp && !m.has(rp)) rp = rp.includes("/") ? rp.slice(0, rp.lastIndexOf("/")) : "";
      d.targets.push([key, rp, path]);
      if (!rp) {
        if (!b.wholeOf.has(key)) b.wholeOf.set(key, new Set());
        b.wholeOf.get(key).add(di);
        continue;
      }
      // the paragraph and everything it sits in
      const parts = rp.split("/");
      for (let n = parts.length; n >= 1; n--) {
        const anc = parts.slice(0, n).join("/");
        for (const pid of m.get(anc) || []) {
          if (!b.declsOfPara.has(pid)) b.declsOfPara.set(pid, { own: new Set(), inner: new Set() });
          (n === parts.length ? b.declsOfPara.get(pid).own : b.declsOfPara.get(pid).inner).add(di);
        }
      }
    }
  });
  return b;
}

function targetParas(key, path) {
  const m = B.paraByKey.get(key);
  if (!m) return [];
  let rp = path;
  while (rp && !m.has(rp)) rp = rp.includes("/") ? rp.slice(0, rp.lastIndexOf("/")) : "";
  if (!rp) return [];
  const out = [];
  for (const [ps, ids] of m) if (ps === rp || ps.startsWith(rp + "/")) out.push(...ids);
  return out;
}

// ------------------------------------------------------------------ render

function renderBlock() {
  $("#empty").hidden = true;
  $("#textpane").hidden = false;
  $("#leanpane").hidden = false;
  $("#blocktitle").textContent = B.title;
  const linked = B.decls.filter((d) => d.targets.length).length;
  $("#textstat").textContent = `${B.passages.length} passages · ${linked} of ${B.decls.length} declarations linked`;
  $("#leanfile").textContent = B.file;
  $("#text").innerHTML = B.passages.map(renderPassage).join("") ||
    `<p class="fine">This block cites no passage the text files hold.</p>`;
  $("#lean").innerHTML = renderLean();
  $("#text").scrollTop = 0;
  $("#lean").scrollTop = 0;
  applyOnly();
}

function renderPassage(p) {
  const whole = B.wholeOf.get(p.key);
  const wholeHtml = whole ? `<div class="whole">Cited as a whole by ${chips([...whole])}</div>` : "";
  let last = null;
  const paras = p.paras.map((q) => {
    const info = B.declsOfPara.get(q.id);
    const first = q.pathStr !== last;
    last = q.pathStr;
    const n = info ? new Set([...info.own, ...info.inner]).size : 0;
    const cls = ["para"];
    if (q.cont) cls.push("cont");
    if (q.note) cls.push("note");
    if (n) cls.push("has");
    const pad = 10 + 22 * (q.depth || 0);
    const label = q.line ? `<span class="cnt" style="background:none;color:var(--muted)">line ${q.line}</span>` : "";
    return `<div class="${cls.join(" ")}" id="${q.id}" data-key="${esc(p.key)}" style="padding-left:${pad}px">` +
      (n && first ? `<span class="cnt" title="declarations that formalize this paragraph">${n}</span>` : "") + label +
      (q.head ? `<b>${esc(q.head)}</b> ` : "") + linkify(q.text) + "</div>";
  }).join("");
  return `<div class="passage" id="${passageId(p.key)}"><h3>${esc(p.cite)}</h3>` +
    (p.heading ? `<div class="heading">${esc(p.heading)}</div>` : "") + wholeHtml + paras +
    (p.source ? `<div class="src">${esc(p.source)}</div>` : "") + "</div>";
}

// ------------------------------------------------------------------ outside codes and standards
// Citations of codes and standards outside this corpus become links. Terms a
// standard defines ("Type 1 or Type 2 ... sound level meter") link to it too.
// Add a row to extend; every URL pattern here was opened and checked.
const S14 = { url: "https://webstore.ansi.org/standards/asa/ansiasas1iec61672",
  title: "ANSI/ASA S1.4, sound level meters (now harmonized with IEC 61672). Sold by ANSI; not free." };
const STANDARDS = [
  { re: /\bA\.?N\.?S\.?I\.?(?:\/ASA)?\s*S1\.4(?:[-\/.]?\w+)*/g, link: () => S14 },
  { re: /\bType 1 or Type 2(?: calibrated)? sound level meters?/gi, link: () => ({ ...S14, title: "Meter classes defined in " + S14.title }) },
  { re: /\bA-weight(?:ing|ed)(?: scale)?/gi, link: () => ({ ...S14, title: "Frequency weighting defined in " + S14.title }) },
  { re: /\bslow (?:meter )?response/gi, link: () => ({ ...S14, title: "Time weighting defined in " + S14.title }) },
  { re: /\b(\d+)\s+(?:C\.F\.R\.|CFR)\s*(?:§+\s*|Sections?\s+|Part\s+)?(\d+)(?:\.(\d+[a-z]?))?/g,
    link: (m) => ({ url: `https://www.ecfr.gov/current/title-${m[1]}/` + (m[3] ? `section-${m[2]}.${m[3]}` : `part-${m[2]}`),
      title: "Code of Federal Regulations, on eCFR" }) },
  { re: /\b(\d+)\s+U\.\s?S\.\s?C\.?\s*(?:§+\s*|Sections?\s+)?(\d+[a-z]*(?:-\d+[a-z]*)?)/g,
    link: (m) => ({ url: `https://www.law.cornell.edu/uscode/text/${m[1]}/${m[2]}`, title: "United States Code, at Cornell LII" }) },
  { re: /\b(\d+)\s+(?:Tex\.\s*Admin\.\s*Code|T\.\s?A\.\s?C\.|TAC)\s*(?:§+\s*|Sections?\s+)?(\d+)\.(\d+)/g,
    link: (m) => ({ url: `https://www.law.cornell.edu/regulations/texas/${m[1]}-Tex-Admin-Code-SS-${m[2]}-${m[3]}`,
      title: "Texas Administrative Code, at Cornell LII" }) },
  { re: /\bNFPA\s*(?:No\.\s*)?(\d+[A-Z]?)\b/g,
    link: (m) => ({ url: `https://www.nfpa.org/codes-and-standards/nfpa-${m[1].toLowerCase()}-standard-development/${m[1].toLowerCase()}`,
      title: `NFPA ${m[1]}, at NFPA (free to read online with an account)` }) },
];

// Stubs from TxLaw/Entities.lean (data/entities.json): proper names the law
// prints link to the Wikipedia article that witnesses them, and "the adjoining
// state" names the states the neighbor map resolves it to.
const reEsc = (x) => x.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
function addEntities(ent) {
  const names = Object.fromEntries(ent.stubs.map((s) => [s.id, s.name]));
  for (const st of ent.stubs) {
    for (const a of st.aliases) {
      if (a === a.toLowerCase()) continue; // "the senate", "federal law": too generic to link
      const pre = a === "Mexico" ? "(?<![\\w-])(?<!New )(?<!Gulf of )" : "(?<![\\w-])";
      const post = "(?![\\w-])(?! (?:River|Rivers|County|Counties|Parish|Street|Avenue|Boulevard|Road|Bay|Lake|Valley|Basin|Compact|City)\\b)";
      STANDARDS.push({ re: new RegExp(pre + reEsc(a) + post, "g"), cls: "ent",
        link: () => ({ url: st.url, title: `Stub ${st.id} in TxLaw/Entities.lean: ${st.name}, witnessed by Wikipedia` }) });
    }
  }
  const tx = (ent.neighbors.TX || []).map((k) => names[k] || k).join(", ");
  STANDARDS.push({ re: /\b(?:any|a|an|each|the|another)\s+(?:other\s+)?(?:neighboring|adjoining|bordering|contiguous|adjacent)\s+states?\b/gi,
    cls: "ent", link: () => ({ url: "", title: `Resolved by TxLaw.Entities.neighbors .TX: ${tx}` }) });
}

// Escaped text with every outside citation turned into a link.
function linkify(text) {
  const hits = [];
  for (const st of STANDARDS) {
    st.re.lastIndex = 0;
    for (const m of text.matchAll(st.re)) hits.push({ a: m.index, b: m.index + m[0].length, l: st.link(m), cls: st.cls || "ext" });
  }
  hits.sort((x, y) => x.a - y.a || y.b - x.b);
  let out = "", at = 0;
  for (const h of hits) {
    if (h.a < at) continue;
    const words = esc(text.slice(h.a, h.b));
    out += esc(text.slice(at, h.a)) + (h.l.url
      ? `<a class="ext ${h.cls}" href="${esc(h.l.url)}" target="_blank" rel="noopener" title="${esc(h.l.title)}">${words}</a>`
      : `<span class="${h.cls}" title="${esc(h.l.title)}">${words}</span>`);
    at = h.b;
  }
  return out + esc(text.slice(at));
}

function chips(dis) {
  return `<span class="chips" style="display:inline-flex;margin:0">` +
    dis.map((di) => `<span class="chip" data-decl="${di}">${esc(B.decls[di].name)}</span>`).join("") + "</span>";
}

const KW = new Set(("def theorem lemma abbrev inductive structure instance example opaque axiom class where " +
  "match with fun if then else let have show from by namespace end open import deriving section variable " +
  "private protected noncomputable partial do return for in at calc decide simp omega rfl intro cases induction " +
  "exact apply rw unfold native_decide Type Prop true false").split(" "));
const DECLKW = new Set("def theorem lemma abbrev inductive structure instance class opaque axiom".split(" "));

function highlight(src) {
  const out = [];
  let depth = 0; // block comment nesting
  for (const line of src.split("\n")) {
    let h = "", i = 0, nextIsName = false;
    while (i < line.length) {
      if (depth > 0) {
        let j = i;
        while (j < line.length && depth > 0) {
          if (line.startsWith("/-", j)) { depth++; j += 2; }
          else if (line.startsWith("-/", j)) { depth--; j += 2; }
          else j++;
        }
        h += `<span class="c">${esc(line.slice(i, j))}</span>`;
        i = j;
        continue;
      }
      const rest = line.slice(i);
      let m;
      if (rest.startsWith("--")) { h += `<span class="c">${esc(rest)}</span>`; break; }
      if (rest.startsWith("/-")) { depth = 1; h += `<span class="c">/-</span>`; i += 2; continue; }
      if ((m = /^"(?:\\.|[^"\\])*"?/.exec(rest))) { h += `<span class="s">${esc(m[0])}</span>`; i += m[0].length; continue; }
      if ((m = /^\d[\d_]*(?:\.\d+)?/.exec(rest))) { h += `<span class="d">${m[0]}</span>`; i += m[0].length; continue; }
      if ((m = /^[A-Za-z_\u00C0-\u024F\u0370-\u03FF][\w.'!?\u00C0-\u024F\u0370-\u03FF₀-₉]*/.exec(rest))) {
        const w = m[0];
        if (nextIsName) { h += `<span class="nm">${esc(w)}</span>`; nextIsName = false; }
        else if (KW.has(w)) { h += `<span class="k">${w}</span>`; if (DECLKW.has(w)) nextIsName = true; }
        else h += esc(w);
        i += w.length;
        continue;
      }
      h += esc(rest[0]);
      i++;
    }
    out.push(h);
  }
  return out;
}

function renderLean() {
  const lines = highlight(B.lean);
  // Declarations, cut so none overlaps the next (the Norms lists hold many norms).
  const ds = B.decls.map((d, i) => ({ ...d, i })).sort((a, b) => a.start - b.start);
  for (let k = 0; k + 1 < ds.length; k++) if (ds[k].end >= ds[k + 1].start) ds[k].end = ds[k + 1].start - 1;
  const ln = (n) => `<div class="ln"><span class="no">${n}</span><span class="tx">${lines[n - 1] || " "}</span></div>`;
  let html = "", at = 1;
  for (const d of ds) {
    if (d.start < at) continue;
    if (d.start > at) { html += `<div class="loose">`; for (; at < d.start; at++) html += ln(at); html += "</div>"; }
    const tagList = d.targets.map(([key, rp, path]) =>
      `<span class="tag" data-target="${esc(key + "/" + path)}">${esc(shortCite(key, path))}</span>`);
    const tags = d.kind === "note" && tagList.length > 6
      ? tagList.slice(0, 5).join("") + `<details class="more"><summary>${tagList.length - 5} more</summary>${tagList.slice(5).join("")}</details>`
      : tagList.join("");
    const extra = d.act ? `<span style="color:var(--muted)">${esc((d.term ? d.term + ": " : "") + d.act).slice(0, 160)}</span>` : "";
    html += `<div class="decl${d.targets.length ? " has" : ""}${d.kind === "note" ? " note" : ""}" id="d${d.i}" data-decl="${d.i}">` +
      (d.targets.length ? `<div class="dh">${tags}${extra}</div>` : "");
    for (at = d.start; at <= Math.max(d.end, d.start); at++) html += ln(at);
    html += "</div>";
  }
  if (at <= lines.length) { html += `<div class="loose">`; for (; at <= lines.length; at++) html += ln(at); html += "</div>"; }
  return html;
}

function shortCite(key, path) {
  const p = B.passages.find((x) => x.key === key);
  let base = p ? p.cite.replace(/^(Harris County Code|Houston Code of Ordinances|Tex\. Const\.)\s*/, "")
    .replace(/^[A-Z][\w&' ]*? (Code|Statutes) /, (m) => abbrev(m)) : key;
  if (!path) return base;
  if (/^L\d+$/.test(path)) return `${base}, line ${path.slice(1)}`;
  return base + path.split("/").map((s) => `(${s})`).join("");
}

function abbrev(m) {
  const k = { "Penal Code ": "Penal ", "Government Code ": "Gov't ", "Local Government Code ": "Loc. Gov't ",
    "Health and Safety Code ": "Health & Safety ", "Transportation Code ": "Transp. ", "Code of Criminal Procedure ": "Crim. Proc. " };
  return k[m] || m;
}

// Scroll one pane only (scrollIntoView would also move the other pane and cancel its scroll).
function reveal(el, where = "start") {
  if (!el) return;
  const box = el.closest(".scroll");
  if (!box) return;
  const top = el.getBoundingClientRect().top - box.getBoundingClientRect().top + box.scrollTop;
  const want = where === "center" ? top - box.clientHeight / 3 : where === "nearest" ?
    (top < box.scrollTop || top > box.scrollTop + box.clientHeight - 40 ? top - 60 : box.scrollTop) : top - 8;
  box.scrollTo({ top: Math.max(0, want), behavior: "smooth" });
}

// ------------------------------------------------------------------ selection

function clearSel() {
  document.querySelectorAll(".hl, .sel").forEach((e) => e.classList.remove("hl", "sel"));
  document.querySelectorAll("#text .chips.dyn").forEach((e) => e.remove());
}

function selectPara(pid) {
  clearSel();
  const el = document.getElementById(pid);
  if (!el) return;
  el.classList.add("sel");
  const info = B.declsOfPara.get(pid);
  const dis = info ? [...new Set([...info.own, ...info.inner])] : [];
  // Declarations first, then the notes (a file's opening comment cites everything).
  const isNote = (di) => (B.decls[di].kind === "note" ? 1 : 0);
  dis.sort((a, b) => isNote(a) - isNote(b) || B.decls[a].start - B.decls[b].start);
  for (const di of dis) document.getElementById("d" + di)?.classList.add("hl");
  // the rest of a paragraph that wraps onto continuation lines
  const path = B.passages.flatMap((p) => p.paras).find((q) => q.id === pid);
  if (path) for (const id of B.paraByKey.get(el.dataset.key).get(path.pathStr) || []) if (id !== pid) document.getElementById(id)?.classList.add("hl");
  if (dis.length) {
    const c = document.createElement("div");
    c.className = "chips dyn";
    c.innerHTML = `<span style="color:var(--muted)">Formalized by</span>` +
      dis.map((di) => `<span class="chip" data-decl="${di}">${esc(B.decls[di].name)}</span>`).join("");
    el.after(c);
    reveal(document.getElementById("d" + dis[0]));
  }
  reveal(el, "center");
  setHash();
}

function selectDecl(di, alsoScrollLean = true) {
  clearSel();
  const d = B.decls[di];
  const el = document.getElementById("d" + di);
  if (el) {
    el.classList.add("sel");
    if (alsoScrollLean) reveal(el);
  }
  let first = null;
  for (const [key, rp] of d.targets) {
    if (!rp) {
      const ps = document.getElementById(passageId(key));
      ps?.classList.add("hl");
      first = first || ps;
      continue;
    }
    for (const pid of targetParas(key, rp)) {
      const pe = document.getElementById(pid);
      pe?.classList.add("hl");
      first = first || pe;
    }
  }
  reveal(first, "center");
  setHash();
}

// Only a plain "#name" passes between the page and its address, so the hash
// names the block alone: "#Rules-PE-AnimalCrueltyGrading".
const slugOf = (id) => id.replace(/[^A-Za-z0-9]+/g, "-");

function setHash() {
  if (location.hash !== "#" + slugOf(B.id)) history.replaceState(null, "", "#" + slugOf(B.id));
}

function applyOnly() {
  const on = $("#onlylinked").checked;
  document.querySelectorAll("#lean .decl:not(.has), #lean .loose").forEach((e) => e.classList.toggle("dim", on));
}

// ------------------------------------------------------------------ events

document.addEventListener("click", (ev) => {
  if (ev.target.closest("a.ext")) return; // an outside standard: let the link open
  const side = ev.target.closest("#side a[data-id]");
  if (side) {
    ev.preventDefault();
    openBlock(side.dataset.id, side.dataset.p ? { p: side.dataset.p } : null).then(setHash);
    return;
  }
  const chip = ev.target.closest(".chip[data-decl]");
  if (chip) { selectDecl(+chip.dataset.decl); return; }
  const tag = ev.target.closest(".tag[data-target]");
  if (tag) {
    const di = +tag.closest(".decl").dataset.decl;
    selectDecl(di, false);
    const [key, path] = splitTarget(tag.dataset.target);
    const ids = targetParas(key, path);
    const t = ids.length ? document.getElementById(ids[0]) : document.getElementById(passageId(key));
    reveal(t, "center");
    return;
  }
  const para = ev.target.closest("#text .para.has");
  if (para) { selectPara(para.id); return; }
  const decl = ev.target.closest("#lean .decl.has");
  if (decl && !window.getSelection().toString()) { selectDecl(+decl.dataset.decl, false); return; }
});

$("#onlylinked").addEventListener("change", applyOnly);

let qTimer = null;
$("#q").addEventListener("input", (e) => {
  clearTimeout(qTimer);
  qTimer = setTimeout(() => renderSide(e.target.value), 120);
});

function route() {
  const h = location.hash.slice(1);
  const b = h && INDEX.blocks.find((x) => slugOf(x.id) === h);
  if (b) openBlock(b.id);
}
window.addEventListener("hashchange", route);

(async function init() {
  try {
    INDEX = await (await fetch("data/index.json")).json();
  } catch (e) {
    $("#empty").innerHTML = `<h2>No data</h2><p>Run <code>python3 -I tools/viewer.py .</code>, then serve this folder:
      <code>python3 -m http.server -d viewer</code>. Browsers do not let a page opened as a file read its data.</p>`;
    return;
  }
  try { addEntities(await (await fetch("data/entities.json")).json()); } catch (e) { /* optional */ }
  renderSide();
  route();
})();
