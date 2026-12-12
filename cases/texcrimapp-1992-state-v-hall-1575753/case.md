# State v. Hall

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: No. 1096-90
- Decided: 25 March 1992 (829 S.W.2d 184)
- CourtListener cluster: 1575753
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

On or about 27 June 1985 Hall, a deputy sheriff, allegedly caused two deaths in
a collision by criminally negligent driving (then a Class A misdemeanor, former
Penal Code § 19.07). Two indictments were presented in the 228th District Court
on 15 November 1985. Her conviction was reversed because that court had no
jurisdiction. On 23 August 1989 the State filed an information in a county
criminal court charging the same two counts. She moved to dismiss under the
two-year statute of limitations.

## What the court decided

Affirmed the dismissal. The district court was not a court of competent
jurisdiction (art. 4.05; no "official misconduct" was alleged), so the first
indictments did not toll:

> "Having determined that the district court was not a court of competent jurisdiction, we hold that the statute of limitations was not tolled."

Results checked:

1. Criminally negligent homicide as a Class A misdemeanor: two years from
   commission.
2. With nothing excluded, the information of 23 August 1989 is out of time.

## Formalization notes

- Governing date: the offense, 27 June 1985.
- `kind := .negligentHomicide`, `grade := .classA`, the 1985 grade. Penal Code
  § 19.05 now makes the offense a state jail felony, which would take three
  years; the grade is a fact input, so the old grade is entered.
- `pendingDays := 0`. This rests on the court's ruling that the district court
  had no jurisdiction. No block decides jurisdiction under art. 4.05, so the
  second claim tests the period and the day count, not the question the court
  mainly decided.
- Block gap (not a wrong computation): art. 12.05(c) starts pendency on the day
  a charge "is filed in a court of competent jurisdiction". `Dates.pendingDays`
  and `t_c` do not say so; a caller could enter the district court indictments.
- The end of the first indictments' pendency is not in the opinion, so the
  State's reading is not computed. It would need at least 787 excluded days to
  make the information timely.
