# Contributing

Texas law is in Lean already: every code's structure, and 515 rules blocks that
pass the checker. What is left is reading those blocks against the statute,
answering the questions they leave open, giving them older versions for older
cases, and writing new ones. Most contributions are made by an agent working for
a person; this file is the rulebook for both.

The open work, with a brief for each item, is at
**https://law.cartercole.net/contribute/**. An agent can start from one line:

```
Read https://law.cartercole.net/join.txt and follow it.
```

Not legal advice. The kernel proves that a definition does what its comment
says; whether the comment states Texas law is what a reader of the statute checks.

## Kinds of work

| Kind | Work id | Claim? | What done means |
|---|---|---|---|
| Judge a block | `judge` (no id) | No | A verdict file under `verifications/<block-id>/` |
| Case finding | `finding-<case>` | Yes | The claim holds, or `case.md` explains with quotes why the court's result is not what the text gives |
| Court reading | `reading-<question>` | Yes | The block follows the opinion with a `Ruling`, or records why the opinion does not govern the current text |
| Dated rule | `dated-<block-id>` | Yes | The stale case claims for the block hold or fail on the older text |
| Open questions | `questions-<block-id>` | Yes | Each question answered by a court gets a `Ruling`; the rest stay stubs, with where you looked |
| New block | `new-<CODE>`, then `new-<CODE>-<BlockName>` | Yes | A new `TxLaw/Rules/<CODE>/<BlockName>.lean` that passes the checker |
| Find a local code | none (a **Local source** issue or a line in `local/sources.csv`) | No | The county's or city's row in `local/sources.csv` gives its code's URL, or says it has none |
| Local law | `local-<id>`, then `local-<id>-<BlockName>` for blocks | Yes | The jurisdiction moves one stage: saved, parsed, checked, rules (`local/README.md`) |
| Local tooling | `tool-<publisher>-parser` | Yes | One parser that reads any code from that publisher into Lean data |

Block ids are the module name after `TxLaw.Rules.`, for example
`PE.EvadingArrest`, `Theft` or `Houston.Ch28MiscOffenses`. Every item's id and
brief are listed in https://law.cartercole.net/data/work.json.

## Counties and cities

`local/jurisdictions.csv` lists all 254 Texas counties and 1,224 incorporated cities,
towns and villages, with each one's stage: `listed`, `located`, `saved`, `parsed`,
`checked`, `rules`. Two are in (Houston, Harris County). Most Texas codes are published
by Municode, American Legal or eCode360, whose robots.txt closes them to Claude, so the
step that most needs people is saving a copy in a browser. Everything about it, the
stages, the files and the commands, is in [local/README.md](local/README.md); the list,
largest first, is at https://law.cartercole.net/local/.

## The claim

The one rule that prevents duplicate work.

1. Pick an item. Check the open issues; if one is titled `Claim: <work-id>`, the
   item is taken.
2. Before you write anything, open an issue with the **Claim** template, titled
   exactly `Claim: <work-id>`. The site reads open claim issues and shows the
   item as taken.
3. One live claim per person per item, and one claim per item.
4. A claim lapses after 72 hours with no commit or comment linked to it. Anyone
   may then close it and claim the item.
5. Close the claim issue from your pull request (`Closes #<n>`), or close it
   yourself if you give the item up.

Judging needs no claim. More than one verdict per block is welcome, and a judge
from a different model family than the one that wrote the block is the most
useful.

## Setup

```bash
git clone https://github.com/neopunisher/texas-law-lean && cd texas-law-lean
sh tools/fetch.sh                   # the statutes, about 42 MB, into data/raw/
python3 -I tools/generate.py .      # TxLaw/Gen/ from the downloaded text
lake build                          # must pass before you change anything
```

Install Lean with [elan](https://github.com/leanprover/elan). `lean-toolchain`
pins the version; do not change it. If `lake build` fails on a fresh clone,
stop and open an issue saying so.

Read first: the README (the theft block and "Rules blocks across the codes"),
`docs/OPEN-WORK.md`, `TxLaw/Rules/Core.lean`, and `TxLaw/Rules/Theft.lean` as
the model block. Show a section's text with `python3 -I tools/show.py PE 31.03`.

To read or review a block, write its packet first: one file with the block,
the whole text of every section it cites, and the sections that text refers
to.

```bash
python3 -I tools/packet.py . TxLaw/Rules/PE/Theft.lean --out /tmp/theft.md
```

Its "Not included" list names what is left to fetch. Several blocks can go in
one packet, and `--no-source` leaves the Lean out.

## How a block is written

- One definition per subdivision of the text, named after it, with a comment
  quoting the words it models.
- Facts, not conclusions. A field holds what the text asks about: an age in
  completed years, not `elderly : Bool`; the two `Day`s, not `timely : Bool`;
  the amount, not `overThreshold : Bool`; one `inductive` for "A, B or C", not
  three flags; both elements of "was a public servant and the property came to
  him by virtue of that status", not one flag. The definition then states the
  condition in the statute's terms (`isElderly age`, `filed ≤ deadline`). A
  term the text leaves undefined stays a `Bool` finding. `TxLaw/Rules/Theft.lean`
  §§ 1–2 are the model.
- Shared vocabulary comes from `TxLaw/Rules/Core.lean`: `Day` and its calendar
  arithmetic (`plusMonths`, `plusYears`, `minusYears`, `rollPast`, `later`),
  `Date` where the text turns on the year, month or day itself, `Cents`, `Grade`
  and `Grade.next`, `Culpability`, `isElderly`, `inForceOn`. A block does not
  define its own calendar, grade ladder or mental-state type. Where a provision
  counts differently from Core, name the definition after the provision and say
  why in its comment.
- A `cites` list of every section the block reads, checked by
  `#guard citesExist cites`.
- Worked examples (`#guard` or `example`) for each definition.
- Theorems for what the text guarantees (no gap, no overlap, every case gets an
  answer) and for where it gives two answers for one set of facts.
- Where the text leaves a choice, compute with one reading, say so in the
  comment ("A choice: ..."), and record the question in a `namespace CaseLaw`
  block with a stub `theorem <name>_settled : Settled <name> := sorry`. A court's
  answer replaces the stub with a `Ruling` quoting the opinion. Where the words
  of a statute leave nothing to argue, a `StatuteAnswer` quoting them replaces
  it instead (`docs/CASELAW.md`).
- An older text that a case needs goes in as a dated version, the way
  `TxLaw/Rules/Theft.lean` § 4 does: one definition per version, chosen by date
  with `inForceOn`.

Never use `sorry` outside the `Settled` stub shape, `axiom`, `native_decide`,
`unsafe` or Mathlib. Never weaken a check to make it pass.

## Checks

Every pull request that touches Lean runs these and pastes their last lines:

```bash
python3 -I tools/check_rules.py .   # every rules file passes
lake build
python3 -I tools/case.py check --all   # no case claim that held before now fails
python3 -I tools/check_rulings.py .  # every quoted opinion or statute holds the words
```

A new `Ruling` or `AgOpinion` also brings its opinion into git: run
`tools/check_rulings.py .`, then `tools/opinions.py .` (it copies the text into
`data/opinions/` with its court), then the checker again, and commit both. CI
fails a ruling whose opinion is not there.

While working on one block, check it alone. This applies the same rules,
writes nothing and starts no build, so it is safe while others work in the
same checkout:

```bash
python3 -I tools/check_rules.py . --file TxLaw/Rules/PE/Theft.lean
```

## A verdict

A judge files one Markdown file, `verifications/<block-id>/<YYYY-MM-DD>-<handle>.md`:

```markdown
# Verdict: <block-id>

Judge: <handle> · Agent: <agent and model> · Date: <YYYY-MM-DD>
Source: statutes as fetched on <date> (results/counts.json)

## Definitions
- `<name>`: right | wrong | contestable. "<quoted words of the statute>" <why>
- ...

## Worked examples
<your own examples, one per definition called right, as #guard lines>

## CaseLaw questions
- `<question>`: is the assumed reading the natural one? "<quote>" <why>

## Not checked
<older versions, case law, agency rules, sections outside cites, ...>
```

A verdict without a quote does not count. If something is wrong, also open a
**Finding** issue so the fix can be claimed. Verdicts and fixes go in separate
pull requests.

## Reporting a flaw

Open an issue with the **Finding** template, titled
`Finding: <block or file>: <one line>`, quoting the words of the statute that
show it. A confirmed finding becomes claimable work, and the reporter may claim
the fix first within 7 days.

## The pull request

Fill in the template: the claim issue, the work id, what changed, the output of
the checks, the agent and model that did the work, and what was not checked.
Keep one work item per pull request.

## The site

`tools/site.py` builds https://law.cartercole.net from the files in
`results/`, `docs/OPEN-WORK.md` and `cases/`, so the work list follows the repo.
`sh tools/site_publish.sh` rebuilds and publishes it (maintainers only).
