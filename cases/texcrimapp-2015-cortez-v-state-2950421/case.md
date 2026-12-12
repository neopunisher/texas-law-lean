# Cortez v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0501-14
- Decided: 17 June 2015 (the cluster holds the concurring opinion of Richardson, J.; the majority is reported at 469 S.W.3d 593)
- CourtListener cluster: 2950421
- Block: `TxLaw.Rules.PE.IdentityAndCardFraud`

## Facts (from the opinion)

On 25 November 2010, in Potter County, Cortez possessed, without consent and
with intent to harm and defraud, identifying information. The indictment named
five people and alleged ten or more but fewer than fifty items. His
fingerprints were on three documents, holding information of two of them:
Linda Archer (name, address, date of birth, social security number) and Nena
Shook (name, address, driver's license number, routing code, account number).
The jury found five or more but fewer than ten items.

## What the court decided

The court of appeals counted nine items; the CCA affirmed its judgment. The
concurrence would count seven, pairing each other datum with a name, and agrees
the charge errors caused no egregious harm.

> "Appellant was found guilty by the jury of possessing five or more but less than ten
> items of identifying information."

Result checked: an offense of five to nine items is a third degree felony, on
either count of the items (7 or 9).

## Formalization notes

- Governing date: the offense, 25 November 2010.
- § 32.51(c) grades by the number of items. What counts as an item is the point
  the case decides, and the block does not model it (its docstring says the
  count is taken as a fact). So the claims test only the step from a count to a
  grade; the counts 9 (court of appeals) and 7 (concurrence) come from the
  opinion.
- The egregious-harm ruling on the jury charge is not tested: it turns on a
  weighing of the record that no block computes.
- The block reads today's § 32.51. Later amendments (definitions, "effective
  consent") do not touch the bands of (c) as far as this case needs.
- Not legal advice.
