# Armadillo Bail Bonds v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 23 January 1991
- CourtListener cluster: 1497383
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. II § 1)

## Facts (from the opinion)

A felony defendant failed to appear on 19 November 1987 and judgment nisi was
entered against him and his surety. The forfeiture was made final nine months
later, on 16 August 1988. The surety moved for new trial under C.C.P.
art. 22.16(c)(2), which allowed no final judgment on a felony bond earlier than
18 months after the forfeiture. The motion was denied; the court of appeals
held the statute invalid.

## What the court held

Affirmed. The waiting period unduly interferes with the judiciary's exercise of
its power to enter judgment.

> "We hold, therefore, that the statute is invalid under Article 2, § 1 of the Texas Constitution."

Results checked:

1. Art. 22.16(c)(2) violates the separation of powers.
2. The surety's position that it is a valid regulation is rejected.

## Formalization notes

- The measure is the statute's own content: no final judgment on a forfeited
  bond until months have passed (`.waitingPeriodBeforeBondJudgment`).
- Weak test: the `measureViolates` entry was written from this very case, so
  the check only confirms that the table states its holding.
- The court decided under the "undue interference" way, not usurpation, so
  `usurps` is not used.
- Not legal advice.
