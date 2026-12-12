# Malone v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 7 May 2008 (Keasler; 253 S.W.3d 253)
- CourtListener cluster: 2940618
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

A police informant, Olachia, testified about buying $1,000 of crack from
Malone in the autumn of 2003. Apart from him: an investigator searched the
informants, gave them money and a recorder, followed them to Malone's house,
saw Malone with them in the driveway and saw them go in with him; about eighty
minutes later they left with crack and without the money. The recording holds
voices the jury could match to Malone, telling them to "come in and wait" and
that the product would be "Cooked to customer satisfaction".

## What the court held

Reversed the court of appeals' acquittal. Corroboration of a covert agent
under art. 38.141 is judged by the art. 38.14 standard, and the other evidence
shows more than mere presence.

> "Taken as a whole, the non-covert agent evidence shows more than mere presence ."

Results checked: the other evidence tends to connect Malone; the court of
appeals' contrary result rejected.

## Formalization notes

- No block computes art. 38.141. The court held its standard is that of art.
  38.14, so `tendsToConnect`, the art. 38.14 test, is applied to the evidence
  other than the informant's. `maySustainConviction` is not used: the informant
  is not an accomplice.
- Items: Malone at his house with the informants is `presentNearScene`; his own
  recorded words during the deal are `ownAdmission` (the court held the jury
  could identify his voice); the searches and the crack are `offenseOccurred`.

Not legal advice.
