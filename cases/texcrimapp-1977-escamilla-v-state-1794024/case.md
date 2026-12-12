# Escamilla v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 18 May 1977 (State's motion for rehearing denied 2 November 1977); 556 S.W.2d 796
- CourtListener cluster: 1794024
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23)

## Facts (from the opinion)

Burglary of a vehicle, 26 June 1975 (punishment enhanced under § 12.42(a)). On 2 October 1975
the trial court granted the State's motion under Rule 167a, Tex. R. Civ. P., ordering a blood
sample. The motion was not sworn. On 3 October 1975 a nurse drew the blood with a detective
present. The appellant was in custody (released on bond); a detective testified they would
have taken the blood with the signed order whether or not he argued, and that he did not
resist. There was no arrest at that time to which the search was incident and no emergency.

## What the court held

Taking the blood was a search under Art. I, § 9. The unsworn motion was no affidavit, the
order was no search warrant, the appellant did not consent, and the search was neither
incident to arrest nor exigent. The results were erroneously admitted; reversed (also for
insufficient evidence).

> "the results of the blood test were erroneously admitted"

Results checked:

1. The blood-test results are excluded (art. 38.23).

## Formalization notes

- The court order is entered as the only candidate "warrant": a neutral magistrate, facts
  linking the appellant (the court assumed an indictment allegation could show probable
  cause), but not sworn (`affidavitSworn := false`). The block has to reject it and also
  refuse art. 38.23(b) good faith on it.
- `consent := false`. This rests on the court's finding: submission under a signed order is
  acquiescence, not consent. With `consent := true` the block would not exclude, so consent
  is an input here, not something the check tests.
- `emergency` and `incidentToLawfulArrest` are false: the draw was more than three months
  after the offense, under a court order.
- The court decided under Art. I, § 9, art. 1.06 and ch. 18; it does not cite art. 38.23 in
  the passage relied on. The block's question (excluded or not) is the same.
- The holding that blood was then no item a search warrant could reach (art. 18.02) is not
  modelled.
- The sufficiency holding is not modelled.

Not legal advice.
