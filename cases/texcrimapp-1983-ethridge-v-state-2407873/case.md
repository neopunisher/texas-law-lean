# Ethridge v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 13 April 1983
- CourtListener cluster: 2407873
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09), `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

The indictment's first count charged attempted murder, alleging "intentionally"
and "knowingly". The court submitted aggravated assault as a lesser included
offense: that Ethridge intentionally, knowingly or recklessly caused bodily
injury to Bryon Johnson by shooting him with a gun. The jury convicted of
aggravated assault (8 years). He claimed fundamental error: "recklessly" was
not alleged. He conceded the evidence raised aggravated assault.

## What the court held

Following *Rocha* on rehearing, no error: recklessness is included in the
intentional and knowing states alleged for attempted murder. Affirmed.

> "it was not error for the trial court to have charged as it did with regard to the culpable mental state of “recklessly”"

Results checked:

1. Reckless aggravated assault by shooting is a lesser included offense of the
   attempted murder alleged.
2. Recklessly shooting and injuring him is aggravated assault (third degree
   under the text before 1 September 1979).

## Formalization notes

- The opinion does not quote count one's averment of manner. It calls the
  contention "almost identical" to *Rocha*'s, and the charge says "by shooting
  him", so the shooting is taken as averred, as in *Rocha*.
- Offense date: not stated. The opinion quotes § 22.02(a)(3) as "uses a deadly
  weapon", the numbering before 1 September 1979; 1 January 1978 stands in.
- The checker marks claim 1 *stale* because art. 37.07, another section this
  block reads, has been amended since 1983. Art. 37.09 is what the claim turns
  on: this is a real failure.

## Analysis

Claim 1 fails for the reason set out in
`cases/texcrimapp-1983-rocha-v-state-2407723/case.md`: `lesserIncluded` never
includes a completed offense in a charged attempt, because when the `attempt`
flags differ it asks only art. 37.09(4). The statute includes an offense if
"(1) it is established by proof of the same or less than all the facts required
to establish the commission of the offense charged", with no exception for a
charged attempt. The block is off, not the court.

Not legal advice.

## Update: block revised

`lesserIncluded` now tries art. 37.09(1) for a completed offense under a charged attempt, against the facts and injury the attempt averments show were done (`averred`, `injuryAverred`). 'By shooting him' averred bodily injury. The analysis above of a failing claim no longer applies.
