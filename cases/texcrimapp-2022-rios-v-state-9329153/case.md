# Rios v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0441-21
- Decided: 7 December 2022
- CourtListener cluster: 9329153
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Continuous sexual abuse of a child; plea of not guilty; bench trial on 28
February and 1 March 2019; 35 years. Rios signed no written jury waiver, was not
admonished about a jury, and a waiver was never discussed in open court. There
were pass slips marked "Trial by the Court" and a recital in the judgment form.
The court of appeals held the art. 1.13 violation harmless under Johnson and
affirmed.

## What the court decided

Reversed and remanded for a new trial: the record does not expressly show a
knowing and intelligent waiver, and the error is structural.

> "because the error is structural"

## Formalization notes

- Governing date: the trial, 28 February 2019.
- `inWriting := false`, `inOpenCourt := false`; `saidInCourt := false` (pass
  slips and the form recital are not a statement by the defendant in court). The
  State's side of the waiver keeps its defaults: the State went to trial without
  a jury; whether it signed anything does not change the result.
- The holding is under the Sixth Amendment. The block's `waiverReversed` builds
  this holding in (its docstring cites Rios), so the agreement checks the wiring
  and is not independent support for the rule.
- Not modelled: deference to the abatement findings, preservation of error.
