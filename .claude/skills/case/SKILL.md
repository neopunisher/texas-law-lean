---
name: case
description: Formalize the facts of a Texas case and check them, and any charge, ruling, amount or deadline in it, against this project's Lean rules blocks. Use when the user gives case details (a story, a police report, an opinion, a hypothetical) and asks what the rules say, whether a result is right, or to "check this case"; or names cases/<slug>.
---

# Checking a case against the rules

The pipeline is `tools/case.py` plus `TxLaw/Cases/Harness.lean`. You do the one
step a program cannot: reading the facts and choosing field values. Do it
carefully and write down every choice; the check proves things only about the
facts as formalized.

## Steps

1. **Build once** if needed: `lake build TxLaw.Rules TxLaw.Rules.Theft TxLaw.Cases.Harness`,
   then `python3 -I tools/case.py catalog` if `results/rules-catalog.jsonl` is missing or stale.
2. **Start the case**: `python3 -I tools/case.py new <slug>`. Put the facts as
   the user gave them in `cases/<slug>/case.md`, in their words, and list every
   result to check (charge, grade, sentence range, deadline, amount, ruling).
   Ask the user only for facts that change a result and that you cannot infer.
3. **Find the blocks**: `python3 -I tools/case.py find <words from the facts>`
   and `find --cite PE 31.03` for sections the case names. Read each candidate
   with `python3 -I tools/case.py show <Module>`: its fact types, each field's
   docstring, its rules, its open questions. Use every block that bears on a
   result or on the facts; say in case.md which you used and which you looked
   at and dropped.
4. **Formalize** in `cases/<slug>/Case.lean`:
   - import `TxLaw.Cases.Harness` and each block's module; `open TxLaw.Rules TxLaw.Cases`
   - one `def` per fact value, filled from the field docstrings, which say
     units (money is cents: `$1,800` is `1_800_00`) and what counts
   - **the governing date**: `#date "the offense was committed" (date 2014 6 1)`
     before the `#rules` and `#claim`s it governs. For an offense, the day it was
     committed (Texas acts apply "only to an offense committed on or after" their
     effective date). For a civil rule, the day the rule keys on: when the claim
     accrued, the suit was filed, the judgment signed; say which in case.md.
     The checker lists every amendment to the block's sections after that date.
   - if the block has dated rules (they take a `Day`: `Theft.gradeOn`,
     `Theft.punishedAsOn`), pass a `def committed : Day := date ...` to `#rules`
     and use the dated rule in the claim, so it is checked against the text then
     in force. Without one the claim reads today's text and, if a cited section
     changed since the governing date, is reported as *stale*, not as a finding
   - plain day counts (a block taking `Nat` days) as `day 2024 3 3`, and
     weekdays as `weekday (day 2024 3 3)` (Monday 0); any year works
   - `#rules v₁ v₂ ...` for each block, passing every value its rules take
     (the block of the first value's type is run); also pass derived values a
     rule needs, e.g. `(CR.CriminalLimitations.periodOf offense)`
   - `#rejected "<result the court rejected>" : <statement>` for a reversed
     lower court's result or a party's reading the court refused: it agrees
     with the court when the statement is false. Use it, not a `#claim` that
     is expected to fail
   - `#claim "<result as told>" : <statement>` for each result in case.md.
     Use the block's main function (`grade`, `punishedAs`, `timely`, ...). Write
     the claim as the case states it, even if you expect it to fail.
   - `#disputed "<what the court said>" "<why the text does not give it>" : <statement>`
     only after a `#claim` has failed and you have established that the block
     reads the text rightly and the court did not (or assumed something). It
     passes while the statement is false and fails if the block ever gives it
5. **Check**: `python3 -I tools/case.py check <slug>`. Fix compile errors in
   Case.lean (not in the rules). Read `cases/<slug>/report.md`.
6. **Record the formalization** in case.md under "Formalization notes": each
   fact that needed a judgment (which figure is "value", whether 71 is
   "elderly"), each fact no block models, and anything the user should verify.
7. **Report** to the user: stale claims separately from real failures, with
   the amendments that make them stale; each claim (proved / fails, with what the rules
   give instead), conflicts where the text gives more than one answer, the
   open questions the results rest on (a result under an assumed reading is
   not settled law), and what was not modelled. Link `cases/<slug>/report.md`.

## Rules

- Words a court struck down stay in the code. A block models what the words
  reach and records the holding as an `Invalidation` (`TxLaw/Invalid.lean`);
  anything that says whether conduct is punishable asks `barred` too.
- Never edit a rules block to make a claim pass. A failing claim is a finding:
  either the case result is wrong under the text, the formalization is wrong,
  or the block reads the text differently. Say which you think and why.
- If no block covers a result, say so; do not approximate with a near block.
- Where a block offers two readings (`punishedAs` / `punishedAsStacked`,
  `exactly := true`), and they differ on this case, report both.
- A stale claim is not a finding. Say which amendment probably matters, and
  that the block needs a dated rule for it (see `Theft` § 4 for the pattern:
  a `Version` per act, `versionOn`, and a `versioned` list of the sections the
  dated rules account for).
- Real opinions: name the case, court, docket and date in case.md; quote the
  holding briefly; state the court's result as the claim, even when the block
  will disagree. Take the facts from the opinion, not from what the result
  needs. A disagreement between the court and a block is the point of the test.
- Not legal advice; say so once in the summary.
