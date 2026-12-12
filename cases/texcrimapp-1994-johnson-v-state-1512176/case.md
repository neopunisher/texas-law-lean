# Johnson v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 103-93
- Decided: 9 March 1994 (871 S.W.2d 744)
- CourtListener cluster: 1512176
- Blocks: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01),
  `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23)

## Facts (from the opinion)

Capital murder alleged on 15 August 1990. In the early hours of 30 August
Austin officers saw Johnson get into his girlfriend's car and arrested him
without a warrant; the trial court found their claim that they arrested him for
burglary of the car not credible and that there was no probable cause. A
warrant for the murder, being sought by Harris County investigators, was signed
at 3:50 a.m.; he began a written statement at about 5:00. The trial court
suppressed the statement. The State appealed, certifying under art.
44.01(a)(5); the court of appeals reversed, holding the taint attenuated.

## What the court decided

Affirmed. The defendant may not contest the truth of the State's certification,
which the statute only requires to be made. The attenuation doctrine applies to
art. 38.23, and the court of appeals' analysis was adequate. The State's
complaint about the burglary finding, offered to justify the arrest under art.
14.01, was overruled.

> "The plain language of Art. 44.01(a)(5) simply requires the certification
> rather than any showing of the underlying basis for such."

Results checked:

1. The State could appeal the suppression order on its certification, though
   the defendant disputed it.
2. Art. 38.23 did not require the statement to be excluded.

## Formalization notes

- Governing dates: the suppression order (undated; 3 June 1991 stands in, with
  notice and certification on 10 June) and the statement, 30 August 1990.
- `certified`: the opinion says there is no claim the requirements were not met.
  The block has no field for whether the certification is true, which is the
  court's rule.
- Evidence: a warrantless arrest by officers with no ground (`offenseInView :=
  false`, following the trial court's findings the courts accepted);
  `interveningEvent := true`, the warrant signed between arrest and statement;
  `flagrantMisconduct := false`, an inference: the opinion states no flagrancy
  finding, and the officers arrested a suspect for whom a warrant was then
  being sought. The block decides attenuation on those two, not on the four
  factors of *Brown v. Illinois* that the court lists.
- Art. 14.01: not claimed. Whether the officers saw a burglary turned on
  probable cause, which no block computes.
