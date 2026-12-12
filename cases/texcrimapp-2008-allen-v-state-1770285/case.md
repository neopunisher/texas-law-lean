# Allen v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 7 May 2008
- CourtListener cluster: 1770285
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Misdemeanor assault, 14 December 2002. The trial court charged on the defense of
consent but did not say that a reasonable doubt on it required acquittal. Allen
had submitted a written proposed instruction that was never presented for a
ruling, and did not object at the charge conference. The court of appeals found
egregious harm and reversed.

## What the court decided

The instruction was erroneous and the complaint unpreserved; the harm was not
egregious. Vacated and remanded. With an objection the court might well have
found some harm.

> "Had the appellant objected to the absence of a proper assignment of the burden of proof in the consent instruction, we might very well find "some harm,""

## Formalization notes

- The unpresented proposed instruction: `specialRequest := true`,
  `refused := false` (the court never ruled on it).
- `defensiveIssue` with `givenWrongly := true`: unrequested defenses need not be
  charged, but one that is charged must be right.
- Consent was "the central issue", so `contested` stays true.
- Trial date: not stated; 2005 stands in.
- The harm result is a weighing and is not computed.

Not legal advice.
