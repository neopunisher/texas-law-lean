# Thomas v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 22 June 1988
- CourtListener cluster: 2429865
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Convicted of third degree felony theft of a rented 1985 Ford LTD worth $750 to
$20,000. The rental began 10 December 1984; the indictment, filed 28 February
1985, alleged the theft on or about 15 December 1984.

## What the court held

The court of appeals had found no intent to deprive and ordered an acquittal.
The CCA vacated and remanded for a proper sufficiency review. On the way it held
that the State was not tied to the alleged date within the limitations period:

> "the alleged date of December 15,1984 was within the period of limitations
> prescribed for the offense with which appellant was charged."

and that any time "within five years prior to the date of indictment" would do
(art. 12.01, cited in the opinion as "12.01(e)(A)").

Results checked:

1. The limitation period for this theft is five years from commission.
2. The indictment for a theft of 15 December 1984 was in time.
3. So would be a theft earlier in the five years before the indictment.

## Formalization notes

- Governing date: the offense, 15 December 1984.
- `kind := .theft`, `grade := .third` as charged; neither fiduciary nor public
  servant.
- The 1 March 1980 date is chosen here as one well inside the five years; it is
  not in the opinion.
- Not computed: intent to deprive, the rental contract, the standard of
  sufficiency review, and the extraneous rental.
- Not legal advice.

## Analysis

All claims hold. The harness marks them stale because art. 12.01 has been
amended many times since 1984; the block has no dated rule.

## Block change since the analysis above (December 2026)

`periodOn (date 1984 12 15)` now reads the text then in force and gives five
years for this theft, the same answer. The claims still use `periodOf`, so the
stale marks remain.
