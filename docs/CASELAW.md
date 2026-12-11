# Case law

**Status (2026-12-11):** the full CourtListener dump of 2026-09-30 is being
downloaded to **gputy**, and Texas opinions are filtered there. Nothing large
is kept on this Mac.

| On gputy | What |
|---|---|
| `/mnt/seagate/data/courtlistener/2026-09-30/` | the whole dump as published (courts, citations, citation-map, opinion-clusters, dockets, opinions; about 63 GB, bz2), with `download.sh` (resumable) and `download.log` |
| `/mnt/seagate/data/courtlistener/texas-law/` | a copy of `tools/fetch_caselaw.py` and `data/derived/text`, the Texas slice in `texas/`, results in `results/`, and `filter.log` |

Both run in tmux on gputy (`tmux attach -t courtlistener`, `tmux attach -t
texas-filter`). The filter waits for the download, then runs
`fetch_caselaw.py --bulk-dir` on the local files. Measured download speed from
gputy: 27 MB/s (about 40 minutes for the dump), against 0.87 MB/s from the Mac.

To bring the results back:

```sh
rsync -a gputy:/mnt/seagate/data/courtlistener/texas-law/results/caselaw* results/
```

The rest of this page was written when case law was deferred, and still
describes the sources and the method.


Texas case law is deferred. This page says what it would add, where to get it,
what was measured, and how to run it when you decide to.

## What it would add

1. **Case-to-statute references.** Which sections Texas courts actually cite,
   how often, and which citations name a section that no longer exists
   (`results/caselaw-statute-citations.csv`).
2. **Answers to the open questions.** Rules files mark each question the text
   does not settle as an `OpenQuestion`, with a `sorry`-proved `Settled`
   theorem in `namespace CaseLaw` (see `TxLaw/Rules/Core.lean`). Case law is how
   each one gets answered: replace the `sorry` with a citation and keep the
   assumed reading, or rewrite the definition to the reading the courts adopted.

List every open question with:

```sh
grep -rn "theorem .*: Settled" TxLaw/Rules
```

## Sources

| Source | Status | Notes |
|---|---|---|
| CourtListener bulk data (Free Law Project) | **Use this** | Public S3 bucket, quarterly dumps, no account. Opinions are one nationwide file. |
| CourtListener REST API | Alternative | Can filter to Texas courts server-side, so far less transfer. Needs a free account and API token, which a person must create; put it in `COURTLISTENER_TOKEN`. Rate-limited. Not scripted here. |
| Caselaw Access Project (static.case.law) | **Do not crawl** | Its robots.txt is `Disallow: /`. Its Hugging Face mirror is a possible substitute; not checked. Coverage ends around 2019 anyway. |
| Vaquill API | Not used | Has Texas case law behind an API key. |

## Measured on 2026-12-10

Files of the 2026-09-30 dump, `https://com-courtlistener-storage.s3-us-west-2.amazonaws.com/bulk-data/`:

| File | Size | Used for |
|---|---|---|
| `courts-2026-09-30.csv.bz2` | < 1 MB | Texas court ids (703 courts, most of them local trial courts; the appellate ones are `tex`, `texcrimapp`, `texapp`, `txctapp1`–`txctapp15`, `texbizct`) |
| `dockets-2026-09-30.csv.bz2` | 5.14 GB | case → court |
| `opinion-clusters-2026-09-30.csv.bz2` | 2.47 GB | opinion → case |
| `opinions-2026-09-30.csv.bz2` | 55.25 GB | opinion text, every US court |

Download speed from the bucket here: 0.87 MB/s over a 100 MB test. At that
rate the three large files take about **20 hours**. The script streams them:
each is decompressed as it arrives and only Texas rows are written, so disk use
is the Texas slice only (likely a few GB), not 63 GB.

## How to run it

```sh
# end-to-end test on the first 4 MB of each file (a minute):
python3 -I tools/fetch_caselaw.py . --sample-mb 4

# the real run, in the background (about 20 hours at 0.87 MB/s):
nohup python3 -I tools/fetch_caselaw.py . > data/raw/caselaw/run.log 2>&1 &
```

Each stage writes its output when it finishes and is skipped on a rerun, so an
interrupted run resumes at the stage it was in (a stage itself restarts from
the beginning of its file).

## What was tested

- Courts stage, against the real file: 703 Texas courts found.
- Dockets and clusters stages, on 4 MB samples: rows read and filtered.
- Citation finder and corpus check, on a synthetic opinion: all seven citation
  forms found (`Tex. Penal Code Ann. § 31.03(e)(4)`, `Tex. Civ. Prac. & Rem. Code
  Ann. § 16.003`, `Tex. Code Crim. Proc. Ann. art. 12.01(1)`, `Tex. Gov't Code
  § 311.014`, `Tex. Const. art. I, § 10`, `Tex. Health & Safety Code Ann.
  § 481.121(b)(1)`), and the repealed `Tex. Fam. Code § 14.05` correctly
  reported as not in the current corpus.

**Not tested:** the join from opinion to cluster to docket on real data. The
samples are the first rows of each file, which belong to different cases, so
the sample run keeps no Texas opinions. The first real run should be watched
until the opinions stage reports Texas opinions kept.

## Limits to expect

- A citation to a section that is not in the corpus is usually not an error:
  the opinion may cite the statute as it read years ago, or before
  recodification. Compare the opinion date with the section's history.
- Citations written as "section 31.03 of the Penal Code", or with an
  unofficial abbreviation, are not found by the finder.
- Older opinions lack plain text; the script falls back to the HTML or Harvard
  XML columns.
