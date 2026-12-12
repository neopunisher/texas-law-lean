# Ex parte Matthews

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 243-93
- Decided: 12 January 1994 (873 S.W.2d 40)
- CourtListener cluster: 2433152
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

The applicant was indicted for aggravated perjury (Penal Code § 37.03) alleged
committed on 12 June 1981. The indictment was presented on 28 January 1993 and
alleged that limitations was tolled by absence from the state (art. 12.05(a)).
She attacked the tolling provision by pretrial habeas corpus.

## What the court held

Reversed and remanded: pretrial habeas was a proper vehicle, because without
the tolling allegation the prosecution is barred:

> "the indictment alleges the commission of an offense on a date beyond the
> statute of limitations."

Footnote 1 states that the limitation period for aggravated perjury is three
years.

Results checked:

1. Without tolling, the 1993 indictment is out of time.
2. Aggravated perjury: three years (footnote 1).

## Formalization notes

- Governing date: the offense, 12 June 1981.
- `kind := .aggPerjury`, `grade := .third`.
- The dissent gives January 1991 for the grand jury; the majority's date,
  28 January 1993, is used. Either is out of time.
- Days of absence are not stated, so tolling is not computed.
- Not modelled: the cognizability holding itself.

## Analysis

Claim 1 holds under either period. Claim 2 is recorded as disputed. Art.
12.03(d) gives an offense titled "aggravated" the same period "as the primary
crime"; the primary crime, perjury, is a Class A misdemeanor, and art. 12.02(a)
gives it two years. The 1981 text of 12.03(d) did not yet have the words
"Except as otherwise provided by this chapter" (added 1997), so nothing there
sent the offense to the three-year residual. *State v. Schunior* (2016) held
that 12.03(d) governs, and *State v. Bennett* (2013) reports that a later
*Matthews* opinion (933 S.W.2d 134, 1996) itself gave two years. The footnote
did not decide the appeal. The check is also stale (art. 12.01 has been amended
since 1981). Not legal advice.
