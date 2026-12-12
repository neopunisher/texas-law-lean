# Agar Corp. v. Electro Circuits International, LLC

- Court: Supreme Court of Texas
- Docket: 17-0630
- Decided: 5 April 2019; this cluster is the text issued 6 September 2019
- CourtListener cluster: 4659199 (4607582 is the 5 April 2019 text)
- Blocks: `TxLaw.Rules.CP.CivilLimitations` (§§ 16.003, 16.004, 16.010),
  `TxLaw.Rules.CP.TheftLiabilityAct` (§ 134.005(b))

## Facts (from the opinion)

Agar learned of the theft of its technology and sued the alleged
co-conspirators on 3 April 2008. It added Electro Circuits and its owner
(Electro) in November 2011, alleging civil conspiracy to commit, among other
torts, conversion, misappropriation of trade secrets, fraud and breach of
fiduciary duty, and a direct claim under the Theft Liability Act. Electro won a
no-evidence summary judgment on the direct theft claim and was awarded
$64,307.44 in attorney's fees.

## What the court decided

Civil conspiracy takes the limitations period of the underlying tort, and
accrues with it (at the latest 3 April 2008). The court of appeals had applied
the two-year statute to every conspiracy claim; reversed in part. Fees to the
prevailing defendant affirmed.

> "Agar’s civil conspiracy claims may not proceed to the extent they are based on torts"

Results checked:

1. Conspiracy to convert: two years, barred.
2. Conspiracy to misappropriate trade secrets: three years, barred.
3. Conspiracy to commit fraud or breach of fiduciary duty: four years, not
   barred.
4. Electro, a prevailing defendant on the theft claim, gets its fees.

## Governing date

3 April 2008, the latest accrual day (limitations); the same facts for fees.

## Formalization notes

- The block has no "civil conspiracy" action. Each conspiracy claim is given
  its underlying tort's kind, which is the court's holding (derivative
  liability); the holding itself is not tested. What is tested is the period of
  each underlying tort and whether it had run.
- Accrual and, for trade secrets, discovery: 3 April 2008, the latest the
  court allows.
- Joinder "in November 2011", day not stated: the 1st is used for claims held
  barred, the 30th for claims held not barred (each the less favourable day).
- Theft Liability Act: no listed theft by Electro was established (the
  no-evidence summary judgment), so `defendantConduct := []`, actual damages 0.
  That is the procedural fact the fee question started from; the question
  decided was whether § 134.005(b) reaches a defendant.

## Analysis

All claims hold. The two fee claims are marked stale for a later amendment
listed for the Theft Liability Act sections.
