# Bradshaw v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0577-23
- Decided: 18 December 2024
- CourtListener cluster: 10302940
- Block: `TxLaw.Rules.LG.ConsolidatedCourtCosts`

## Facts (from the opinion)

Bradshaw was convicted of aggravated sexual assault of a child (Penal Code
§ 22.021, first degree) committed on 8 July 2019 and sentenced to 25 years.
Judgment was entered on 20 October 2022 and a $185 consolidated court cost was
assessed. He argued it should be $133, the amount before the 2019 amendment
(S.B. 346), which applies to offenses committed on or after 1 January 2020.

## What the court decided

Gov't Code § 51.608 (the amount in force on the date of conviction) controls in
district court over S.B. 346's offense-date transition clause; $185 is right.
The court of appeals was affirmed. (The opinion at one point states the
amendment's direction backwards; it raised the fee from $133 to $185.)

> "Because Appellant was convicted on October 20, 2022, his"

Results checked:

1. The state consolidated fee is $185.
2. Rejected: it is $133.

## Formalization notes

- The claims use `stateFee`, which gives today's amounts whatever the offense
  date. So they test the felony amount only, not the question the court
  decided, which date picks the amount. The rejection of $133 holds because
  `stateFee` takes no date; the dated `stateFeeOn` is not used here.
- Governing date: the conviction, 20 October 2022, which the court held selects
  the amount; `committed` (the offense date) only selects the allocation rule.
- Local consolidated fee (§ 134.101) was not at issue and is not claimed.

## Finding for the block

Bradshaw supplies what the block says is not on disk: the felony fee was $133
for the earlier law, S.B. 346 raised it to $185 for offenses on or after
1 January 2020, and § 51.608 moves clerks of district, county and statutory
county courts to the law at conviction. The concurrence (cluster 10302939)
notes that § 51.608 does not reach justice and municipal courts, where the
offense date would still control; there the block's current amounts would be too
high for an offense before 2020 (it gives $62 for a nonjailable misdemeanor; the
concurrence's footnote says the amount was $40 before). Not an error in reading
today's § 133.102, but a gap a dated rule would need to close.

## Block change since the finding above (December 2026)

`stateFeeOn` now takes the court and the day of conviction and picks the law by
them, going by the offense date in justice and municipal courts. For this
district-court conviction it gives $185; for a district-court conviction of the
same offense before 1 January 2020 it gives $133. The gap described above is
closed.

## Check

Both results agree and are marked stale: §§ 133.102 and 134.101 to 134.103 were
amended with effect from 1 January 2024 (H.B. 3186, S.B. 1612) and later, after
the 2022 conviction. Today's § 133.102(a)(1) still says $185 for a felony.
