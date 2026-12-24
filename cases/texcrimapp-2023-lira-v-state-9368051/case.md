# Lira v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0212-21 (with Huddleston v. State, PD-0213-21)
- Decided: 11 January 2023
- CourtListener cluster: 9368051
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Two prisoners charged with second-degree felony assault on a public servant had
plea agreements. Over their written objections the trial court took their pleas
by Zoom under the Seventeenth COVID-19 Emergency Order. They never consented to
a videoconference (art. 27.18). The court of appeals held the pleas voidable.

## What the court decided

Affirmed. Without the art. 27.18 consent, art. 27.19 did not apply; so art.
1.13(a)'s "in person" and "in open court" were not met, and the court had no
authority to proceed without a jury. The State's harmless-error argument was
rejected: earlier art. 1.13 cases involved consent in fact.

> "was not authorized to accept Appellants’ guilty pleas and proceed without a jury"

## Formalization notes

- Governing date: the plea hearing. Not given; it was while the Seventeenth
  Order was in force (May to September 2020); 1 August 2020 stands in.
- `inPerson := false`, `inOpenCourt := false` (videoconference);
  `under2719 := false` (neither art. 27.19 method was used).
- `inWriting` keeps its default `true`. The opinion speaks of the trial court
  accepting "the Appellants' jury waiver" and does not complain that none was
  written. The last claim does not turn on this: with `inWriting := false` there
  would be no express waiver, and the block would reverse on that ground too.
- `objectedToAbsence := true`: they objected in writing to the videoconference.
- The State and court consented (plea agreements accepted).
- Art. 27.18(a) is modelled (`videoMayBeAccepted`): a videoconference excuses
  presence only with both written consents on file. `video` is left at its
  default, `none`; recording the Zoom appearance with the defendant's consent
  not filed would give the same results, since neither excuses anything.

## Findings before the block review: two claims failed

Both are fixed; see the block review below and `report.md`.

1. `mayTryWithoutJury` gave `true`. **Suspected block error.** The definition
   asked only whether the jury is waivable and whether the court and the State
   consented. Art. 1.13(a) conditions the right on more: "conditioned, however,
   except as provided by Article 27.19, the waiver must be made in person by the
   defendant in writing in open court with the consent and approval of the
   court, and the attorney representing the state"; art. 1.15 says the same of a
   felony conviction. As written the function also answered `true` when the
   defendant never waived at all (Rios). The statute and the opinion agreed
   against it, so the claim was left failing, not `#disputed`.
2. `waiverReversed` gave `false`. The block treated every missed formality with
   an express waiver as harmless from 18 June 1997 (Johnson v. State, 2002).
   Lira held that the lack of in-person presence, where the defendant objected
   and did not consent in fact, is not harmless and makes the plea voidable.
   **Suspected gap in the block**: `WaiverAppeal` had no field for an objection
   or for lack of consent in fact, and its docstring did not cite Lira.

## Block review (later)

Fixed. `mayTryWithoutJury` now asks for the art. 1.13 formalities, and
`WaiverAppeal.objectedToAbsence` reverses a plea taken without the required
presence over objection. All three claims hold, each against the text in force
on 1 August 2020.
