# KPMG Peat Marwick v. Harrison County Housing Finance Corp.

- Court: Supreme Court of Texas
- Decided: 25 March 1999 (988 S.W.2d 746)
- CourtListener cluster: 2424965
- Block: `TxLaw.Rules.CP.CivilLimitations` (Civ. Prac. & Rem. Code § 16.003(a))

## Facts (from the opinion)

Peat Marwick audited a housing finance corporation's (HCH) bond trust from 1980
to 1990. The trustee sold reserve fund assets early in February 1989, and the
loss was realized in December 1991. HCH sued the trustee over that loss on
1 February 1993. It sued Peat Marwick for negligence and DTPA violations on
14 July 1995 (the date Peat Marwick concedes applies).

## What the court decided

HCH knew or should have known of its negligence claim no later than 1 February
1993, when it sued the trustee, so the two-year statute had run. The court of
appeals, applying the discovery rule, had held the claims not conclusively
barred; reversed.

> "limitations bars HCH’s claims for DTPA violations and negligence"

Results checked:

1. Negligence (accounting malpractice) has a two-year period.
2. Suit on 14 July 1995 was after the last day, even counting from 1 February 1993.

## Governing date

The latest accrual day the court found, 1 February 1993.

## Formalization notes

- Action: `trespassInjuryToProperty`. The block has no "negligence" kind; the
  court applied § 16.003(a) to negligence causing a money loss.
- Accrual is an input to the block. 1 February 1993 is the latest day the court
  allows (the filing of the suit against the trustee); an earlier day only
  strengthens the bar. Whether that filing shows knowledge is the court's
  judgment and is not tested.
- Not modelled: the discovery rule, fraudulent concealment, and the DTPA's own
  two-year period (Bus. & Com. Code § 17.565), for which there is no block.

## Analysis

All claims hold under today's text and are marked stale for later amendments to
§ 16.003; none of them changed the two-year period for this kind of claim.
