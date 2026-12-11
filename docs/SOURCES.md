# Sources

Every Texas legal source this project has, and every one it lacks, with where
it comes from, how big it is, when it was taken, the command that fetches it,
and what the publisher's robots.txt and terms say. Surveyed 2026-12-11.

All downloads live under `data/raw/` (gitignored). Scripts are in `tools/` and
run from the project root with `python3 -I`. Fetchers use one connection, one
request at a time, a pause between requests, and the User-Agent
`texas-law-research (+https://cartercole.net/bot)`. Web fetchers read
robots.txt first and check every URL against it.

**A note on robots.txt.** Several publishers now list `ClaudeBot` by name with
`Disallow: /` while allowing `User-agent: *`. This work is done by Claude, so
those sites are treated as closed to it, whatever User-Agent a script sends.
They are marked *closed to Claude* below.

## What the project has

| Source | Publisher / host | On disk | Size | Taken | Command | robots / terms |
|---|---|---|---|---|---|---|
| Texas statutes: Constitution, Vernon's Civil Statutes, 29 codes (31 zips of HTML) | Texas Legislative Council, `tcss.legis.texas.gov/resources/Zips/<CODE>.htm.zip` | `data/raw/zips/`, unpacked in `data/raw/html/`; chapter lists in `data/raw/chapter-lists/` | 40 MB zips, 221 MB HTML | 2026-12-10 (current through the 89th Leg., 2nd C.S., 2025) | `tools/fetch.sh` | no robots.txt on the host |
| Statute text, one line per section | derived from the above | `data/derived/text/<CODE>.jsonl` | 31 files | 2026-12-10 | `python3 -I tools/generate.py .` | |
| Enrolled bills the statutes' source notes link to | Texas Legislative Council anonymous FTP, `ftp.legis.state.tx.us/bills/<session>/billtext/html/` | `data/raw/session-laws/<session>/<BILL>.htm`, `manifest.csv` | 12,982 files, 666 MB | 2026-12-10, 2026-12-11 | `python3 -I tools/fetch_session_laws.py .` | `capitol.texas.gov/tlodocs/` is closed to robots (`Disallow: /TLODOCS/`); the Council's `Acceptable_Use_FTP_Public_Site.txt` sends bulk users to the FTP site |
| Historical statute material: the Constitution as published 1995, 1997, 1999, 2003, 2008; Legislative Council drafts of the nonsubstantive code revisions (Business & Commerce, Estates, Insurance, Occupations, Special District Local Laws, Transportation); the 81st Legislature's code update bill | same FTP site, `/pub/` | `data/raw/legis-pub/<dir>/`, `manifest.csv` | 120 of 124 files, 58 MB (four WordPerfect zips in `occcode/` stall on the server every time; their plain-text twins are here) | 2026-12-11 | `python3 -I tools/fetch_legis_pub.py .` (`--list` to see what it would take) | as above |
| Court rules: TRCP, TRAP, TRE, TRJA, TDRPC, TRDP, Code of Judicial Conduct, judicial bypass rules, judicial discipline rules, criminal e-filing rules | Supreme Court of Texas / Court of Criminal Appeals, `txcourts.gov/rules-forms/rules-standards/` | `data/raw/court-rules/<SET>.pdf` | 10 PDFs, 6.5 MB | 2026-12-10 | by hand from the page; split by `python3 -I tools/court_rules.py .` into `data/derived/text/<SET>.jsonl` | robots.txt allows the rules PDFs |
| Texas Register: the current issue and every previous issue the Secretary of State still serves (about one year), each issue's HTML sections and PDF sections, plus the issue listings | Texas Secretary of State, `www.sos.texas.gov/rules-and-meetings/texreg-previous-issues` and `/sites/default/files/register/` | `data/raw/texas-register/<YYYY-MM-DD>/{html,pdf}/`, `index/`, `manifest.csv` | 52 issues, 2025-12-19 to 2026-12-11 (the latest is Vol. 51, No. 50), 1,311 files (855 HTML, 456 PDF), 2.4 GB | 2026-12-11 | `python3 -I tools/fetch_texas_register.py .` (`--no-pdf` for HTML only) | robots.txt allows these paths; no terms page restricts them |
| Texas opinions (691,439) | CourtListener bulk data (Free Law Project), dump of 2026-09-30 | on `gputy`: `/mnt/seagate/data/courtlistener/`; here only candidates and packets in `data/raw/caselaw/` | 55 GB dump, 2.2 GB Texas slice (gzip) on gputy; 229 MB here | 2026-12-11 | `python3 -I tools/fetch_caselaw.py .` (see `docs/CASELAW.md`) | bulk data published for reuse |
| Attorney General opinions (23,005, 1939 to Sept. 2026; series O, V, WW, MW, JM, DM, JC, GA, KP and others) | CourtListener, court id `texag` ("Texas Attorney General Reports"), cut from the Texas slice | `data/raw/ag-opinions/texag-opinions.jsonl.gz`, `manifest.csv` | 75 MB gzip (228 M characters) | 2026-12-11 | on gputy: `python3 -I fetch_ag_opinions.py texas ag-opinions` in `/mnt/seagate/data/courtlistener/texas-law/`, then `rsync -a gputy:/mnt/seagate/data/courtlistener/texas-law/ag-opinions/ data/raw/ag-opinions/` (script: `tools/fetch_ag_opinions.py`) | as CourtListener |
| City of Houston Charter and Code of Ordinances | Municode publication PDF | `data/raw/houston/code_of_ordinances.pdf` | 44 MB | 2026-12-08 (PDF), saved 2026-12-10 | by hand in a browser (README, "Reproduce"); Municode issues a one-hour link | library.municode.com: *closed to Claude* (`User-agent: ClaudeBot`, `Disallow: /`) |
| Harris County Code | Harris County, `harriscounty.municipalcodeonline.com/book?type=ordinances` | `data/raw/harris/hc_Chapter_<NN>.html` | 24 chapters, 7.8 MB | 2026-12-10 | see README, "Harris County Code" | |

### Notes on what was fixed or found

**Court rules splitter.** `tools/court_rules.py` found no rules in the Code of
Judicial Conduct and one in the judicial bypass rules. The canons are headed
"Canon 1: Upholding ...", with a colon the pattern did not allow; it now finds
all 8 canons. The bypass rules are numbered `1.1` to `4.3` at the left margin,
with heading and text on one line; "Rule 1. General Provisions" heads only a
group. The pattern now takes those numbers, and for this set the heading ends at
its first period and the rest of the line starts the text. It finds 21 rules,
whose 40 statute citations all resolve. The other eight sets are unchanged.

**The four enrolled bills `fetch_session_laws.py` could not find.**

| Link in the statute HTML | What the source note says | Outcome |
|---|---|---|
| `87R/HJ00099F` | H.J.R. 99, 87th Leg., R.S. (Constitution Art. VIII § 1-g, twice) | Fetched. The FTP site names joint resolutions `HJ…`, in `house_joint_resolutions/HJ00001_HJ00099/`; the script knew only `HJR`. It now maps `HJ`, `SJ`, `HC`, `SC`. |
| `88R/HB02688F` (2 links) | "Acts 2025, 89th Leg., R.S., Ch. 599 (H.B. 2688)" (Civil Statutes title 109) | Wrong session in the link. 88R H.B. 2688 was never enrolled (the FTP site has only its introduced text). 89R H.B. 2688 is already here. |
| `89R/SB01778F` (2 links) | "Ch. 250 (H.B. 1778)" (Penal Code § 20A.02) | Wrong chamber in the link. 89R S.B. 1778 was never enrolled (engrossed and senate-committee versions only). 89R H.B. 1778 is already here. |
| `83R/HB04281F` | "Acts 2017, 85th Leg., R.S., Ch. 1114 (H.B. 4281)" (Government Code § 25.0005) | Wrong session in the link. The 83rd Legislature had no H.B. 4281. 85R H.B. 4281 is already here. |

So every bill the statutes cite is on disk; three links in the official HTML
point at the wrong file. They stay in `manifest.csv` as "not on the FTP site".

## What the project lacks

| Source | Official host | Why it is not here | What would get it |
|---|---|---|---|
| **Texas Administrative Code** (17 titles of agency rules) | Texas Secretary of State. The old `texreg.sos.state.tx.us` viewer no longer resolves. The TAC is now served only by an Appian portal, `texas-sos.appianportalsgov.com/rules-and-meetings?interface=VIEW_TAC` (and `SEARCH_TAC`, `TAC_DOC_REQUEST`). | There is no bulk download, FTP site or open-data set: the SOS pages offer none, and data.texas.gov has no TAC dataset. The portal is a script-driven app: a page is a POST/GET to `/_/ui` that answers a plain HTTP client with `406 {"message":"Client not supported"}`. That is a refusal of non-browser clients, so no script here works around it. The portal has no robots.txt and no TAC-specific terms; the SOS Portal's "Rules of Use" warn that "unauthorized or improper use" may be prosecuted. The SOS's own free channel is the document request (`TAC_DOC_REQUEST`): pick an effective date, a title, part, chapter, subchapter, division or rule, and a format (PDF, Word, plain text); the file is emailed. It works one chapter at a time. | One of: (1) ask the SOS's Texas Register section for a bulk export of the TAC (the 1995 law behind the free TAC, HB 2304, requires it be available electronically at no charge); (2) request chapters by hand through the document request, in plain text, and save them to `data/raw/tac/`; (3) a slow crawl of the portal in a real browser (`interface=VIEW_TAC&title=N&part=N&chapter=N` lists rules; each rule is `interface=VIEW_TAC_SUMMARY&recordId=N&queryAsDate=MM/DD/YYYY`), if Carter decides that is acceptable use. Mirrors exist (Cornell LII, robots `Crawl-delay: 10`; Justia, whose terms forbid scraping) but are not official. Nothing under `data/raw/tac/` or `data/derived/text/TAC-*` exists yet. |
| Texas Register before December 2025 | SOS keeps about one year online. All issues since Vol. 1, No. 1 (Jan. 6, 1976) are on UNT's Portal to Texas History, `texashistory.unt.edu/explore/collections/TR/`. | texashistory.unt.edu is *closed to Claude* (`User-agent: ClaudeBot`, `Disallow: /`). The SOS's own older archive paths (`/texreg/archive/`, `/texreg/pdf/backview/`, the yearly rule indexes `/texreg/<yy>ai/Rules.pdf`) now redirect to the one-year page or return 404. | Carter downloading from UNT by hand, or asking UNT or the SOS for the files. Run `tools/fetch_texas_register.py` weekly to keep the run going: issues fall off the SOS site after a year. |
| Attorney General opinions from the AG's own site; open-records letter rulings | `www.texasattorneygeneral.gov/opinions/<attorney-general>` (every opinion as PDF) | *closed to Claude* (`User-agent: ClaudeBot`, `Disallow: /`; also `curl`, and `/node/` for everyone). CourtListener's copy has 23,005 opinions but gaps in recent series (317 of 541 KP opinions). | Carter saving the missing KP PDFs by hand, or a request to the AG's Opinion Committee. |
| Other cities' and counties' codes (Dallas, San Antonio, Austin, Fort Worth, El Paso, Travis, Bexar, Dallas County ...) | Mostly Municode (`library.municode.com`) and American Legal Publishing (`codelibrary.amlegal.com`) | Both are *closed to Claude*. Houston's PDF was saved by hand in a browser. | The same by-hand route as Houston: open the code in a browser and save the publication PDF. |
| Historical (point-in-time) statute versions | Texas Legislative Council | The Council publishes only the current codes (`tcss.legis.texas.gov`, and the same zips in FTP `/pub/statutes/`). Past text is recoverable from the enrolled bills (here) and from the 1995-2008 Constitution files and revision drafts in `/pub` (here). The Legislative Reference Library (`lrl.texas.gov`) has older session laws; not surveyed here. | Rebuild versions from the session laws. |
| House and Senate journals, bill analyses, fiscal notes, bill histories, witness lists | FTP `ftp.legis.state.tx.us/journals/` (76R-83R) and `/bills/<session>/{analysis,billhistory,fiscalnotes,witlistbill,documents}/` | Not fetched: legislative history rather than law. Open and in scope of the FTP acceptable-use note if wanted. | `fetch_session_laws.py` could be extended to these folders. |
| Court opinions after the CourtListener dump of 2026-09-30 | CourtListener (next quarterly dump), or `search.txcourts.gov` | The next dump has not been published. | Rerun `tools/fetch_caselaw.py` on gputy with the next dump date. |
| Local rules of the courts, administrative orders, Supreme Court miscellaneous dockets | `txcourts.gov` | Not surveyed in detail; robots.txt allows the rules pages. | A fetcher like `fetch_texas_register.py` over the txcourts.gov rules and misc. docket pages. |
