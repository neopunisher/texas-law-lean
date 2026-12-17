# Local law: every county and city in Texas

Texas has 254 counties and 1,224 incorporated places (970 cities, 232 towns, 22
villages). This folder lists every one of them and records how far each one's local
law has come into the project. Two are in: the City of Houston and Harris County.
The other 1,476 need people.

The list is the Census Bureau's: its 2024 population estimates for Texas
(`sub-est2024_48.csv`), which carry every county and every incorporated place, each
place's 2024 population, and the counties it lies in.

Most Texas cities publish their codes through Municode, American Legal Publishing or
eCode360. All three close their sites to Claude in robots.txt (read 2026-12-12), so
an agent cannot download those codes. A person can, in a browser, in a few minutes.
That is the main way to help.

Not legal advice. A publisher's online code is a convenience copy; the ordinances as
adopted and kept by the city secretary or county clerk govern.

## The files

| File | What it holds | Who writes it |
|---|---|---|
| `jurisdictions.csv` | One row per county and place: id, kind, name, counties, 2024 population, the name its Lean module gets, and its stage | `tools/local.py build` (do not edit by hand) |
| `sources.csv` | One row per jurisdiction whose code has been found: publisher, URL, title, edition, and once it is in Lean, the folders that hold it | People, by pull request |
| `manifests/<id>.json` | One per saved copy: each file's name, size and SHA-256, the URL, the edition, the day it was saved | `tools/local.py add` |

The saved files themselves go in `data/raw/local/<id>/`, which git ignores, like every
other download in this project. Publisher compilations carry their own copyright
notices, so the repository holds what was derived from them, never the files. The
manifest's hashes let anyone confirm they hold the same edition.

Ids are the place's name and kind: `houston-city`, `harris-county`, `round-rock-city`,
`bee-cave-city`. Two places share a name in a few cases; their ids add the county:
`oak-ridge-town-cooke`, `oak-ridge-town-kaufman`. Find one with
`python3 -I tools/local.py show . <id>` or by searching `jurisdictions.csv`.

## The stages

A jurisdiction's stage is computed from the files above, never typed.

| Stage | Means | Done by |
|---|---|---|
| `listed` | In the Census list, nothing more | |
| `located` | `sources.csv` gives the URL of its code, or says it has none (`publisher` = `none`) | Anyone: a web search and one line |
| `saved` | A manifest records a copy someone saved | A person with a browser |
| `parsed` | Its `lean` folder holds Lean data of the code's structure | An agent, from the saved copy |
| `checked` | That folder has a `Check.lean`: the kernel checks the code's cross-references | An agent |
| `rules` | Its `rules` folder holds rules blocks | Agents and judges, as for the state codes |

## How to help

### 1. Find where a code is published (no setup, no claim)

Pick a jurisdiction at `listed` on https://law.cartercole.net/local/ (largest first is
best). Find its code of ordinances, or for a county the Commissioners Court's
regulations: the city or county website usually links to it; otherwise look in the
publishers' Texas lists:

- Municode: https://library.municode.com/tx
- American Legal Publishing: https://codelibrary.amlegal.com/regions/tx
- eCode360: https://ecode360.com/
- Franklin Legal Publishing: https://www.franklinlegal.net/
- municipalcodeonline.com

Then either add a line to `sources.csv` in a pull request (`id,publisher,url,title,edition,,,notes`;
publisher is one of `municode`, `amlegal`, `ecode360`, `franklin`, `municipalcodeonline`,
`codepublishing`, `own-site`, `none`, `other`), or open a **Local source** issue with the
URL and someone will add it. Many small towns have no codified ordinances online. That
is an answer too: publisher `none`, and say in notes what you checked.

An agent may find a URL through a web search, but must not open pages on Municode,
American Legal or eCode360.

### 2. Save a copy (claim it: `Claim: local-<id>`)

Open the code in your browser and save it whole:

- **Municode:** "Download Publication PDF" on the code page. The link it issues expires after an hour.
- **American Legal:** "Export" or "Download" for the whole code, or print each title to PDF.
- **eCode360:** "Download", or print each chapter to PDF.
- **municipalcodeonline.com:** the site serves text only to a browser; open each chapter and save the rendered page (README.md, "Harris County Code", says exactly how).
- **Franklin Legal, Code Publishing, a city's own site:** save each chapter page, or the whole-code PDF where there is one.

Write down the edition the code says it is current through (supplement number, last
ordinance, date). Then, in a clone of the repository:

```sh
python3 -I tools/local.py add . <id> ~/Downloads/<the saved file>... \
  --url "<the code's URL>" --edition "<what it is current through>" --publisher <publisher>
```

That copies the files into `data/raw/local/<id>/`, writes
`local/manifests/<id>.json`, updates `sources.csv` and rebuilds the list.
Commit `local/` (the manifest, `sources.csv`, `jurisdictions.csv`) and open a pull request
that closes your claim. If you will not parse it yourself, say in the pull request how
someone can get the file from you, or attach it to the claim issue if it is under 25 MB.

### 3. Parse it (claim it)

Turn the saved copy into Lean data under `TxLaw/Local/<lean_name>/` (the `lean_name`
column), the way `TxLaw/Houston/` does for Houston's Municode PDF and `TxLaw/Harris/`
does for Harris County's saved pages. The parsers to start from are
`tools/houston_text.py` and `tools/houston.py` (Municode PDF) and `tools/harris.py`
(municipalcodeonline pages). One parser per publisher, made general, is worth more
than a copy per city: those are their own work items on the site. Set the `lean`
column of `sources.csv` and import the module from `TxLaw.lean`.

### 4. Check it (claim it)

Write `TxLaw/Local/<lean_name>/Check.lean` as `TxLaw/Houston/Check.lean` does: every
citation of the code's own sections and of a Texas code section is proved by
`decide +kernel` to name something that exists, and the ones that do not are listed
and proved to name nothing.

### 5. Rules blocks (claim each: `Claim: local-<id>-<BlockName>`)

Write blocks in `TxLaw/Rules/<lean_name>/` in the shape of `TxLaw/Rules/Houston/`, and
set the `rules` column of `sources.csv`. They must pass `tools/check_rules.py` like
every other block.

## Parsers needed, by vendor

Each vendor prints its codes in its own layout, so the step from a saved copy to Lean
data needs one parser per vendor, written once and made general, not one per city.
From the jurisdictions located so far (`results/local/counts.json`, key `parsers`, as of
2026-12-12):

| Vendor | Located | People in those cities (2024) | What a person saves | Parser now | Work item |
|---|---|---|---|---|---|
| Municode | 12 cities: Houston, San Antonio, Austin, El Paso, Corpus Christi, Plano, Laredo, McKinney, Grand Prairie, Amarillo, Denton, Killeen | 7.4 million (5.0 million without Houston, already in) | The publication PDF: the whole code in two-column looseleaf print | Houston only (`tools/houston_text.py`, `tools/houston.py`): rebuilds reading order from `pdftotext -tsv` word positions, but its heading patterns, chapter list and misprint repairs are Houston's | `tool-municode-parser` |
| American Legal | 2 cities: Dallas, Fort Worth | 2.3 million | The whole-code export (Word or PDF), or a PDF per title | None | `tool-amlegal-parser` |
| eCode360 | 4 cities: Lubbock, Irving, Garland, Frisco | 1.0 million | The downloaded code, or a PDF per chapter | None | `tool-ecode360-parser` |
| municipalcodeonline.com | 1 county: Harris | (5.0 million in the county) | One saved HTML page per chapter | Harris County only (`tools/harris.py`): finds provisions by the site's anchor names | `tool-municipalcodeonline-parser` |
| The city's own site | 1 city: Arlington | 0.4 million | Arlington: the Charter and one PDF per chapter (80 files) | None; read one site at a time, and look at the files before deciding whether a vendor parser fits | none |

Municode matters most: it carries most of the large cities, and a Houston parser already
reads one of its PDFs. American Legal and eCode360 have no parser at all, and no copy of
either has been saved to build one from, so the first saved Dallas or Lubbock code unblocks
that vendor. Franklin Legal and Code Publishing have no parser either, but no Texas
jurisdiction on them has been located yet.

A parser takes `data/raw/local/<id>/` for any jurisdiction whose publisher is its vendor and
writes `TxLaw/Local/<lean_name>/` and `results/local/<id>/`. It lives in
`tools/local_<vendor>.py`. Test it on at least two jurisdictions. Vendor layouts change over
the years, so record the edition each one was built against.

## Commands

```sh
python3 -I tools/local.py fetch-census .   # the Census list, into data/raw/census/
python3 -I tools/local.py build .          # jurisdictions.csv and results/local/counts.json
python3 -I tools/local.py show . <id>      # one jurisdiction and its next step
python3 -I tools/local.py next . located   # the largest jurisdictions waiting at a stage
python3 -I tools/local.py add . <id> <file>... --url <url> --edition "<edition>" [--publisher P]
```

`build` works without the Census file: it keeps the census columns already in
`jurisdictions.csv` and recomputes only the stages.
