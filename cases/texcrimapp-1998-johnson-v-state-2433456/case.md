# Johnson v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: No. 1399-96 (967 S.W.2d 848)
- Decided: 25 March 1998
- CourtListener cluster: 2433456
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion; the dissent narrates them)

The nineteen year old appellant had consensual sexual intercourse with a twelve
year old girl. She and a friend had told him she was seventeen, and she looked
older than twelve. He was charged with aggravated sexual assault of a child and
indecency with a child, asked for a mistake-of-fact instruction (§ 8.02), was
refused it, and was convicted of indecency; two years, probated.

## What the court held

No culpable mental state about the child's age is required:

> "the State is not required to show that appellant knew the victim to be under the age of 17"

The judgment was affirmed.

Results checked:

1. The facts are indecency with a child although he believed she was 17.
2. The grade by contact is second degree (the two years assessed is its
   minimum).
3. The mistake-of-age defense is rejected.

## Formalization notes

- Governing date: the offense date is not given. The court of appeals number is
  from 1995 and the dissent quotes § 21.11 as of 1994; 1 January 1995 stands in.
  Any date from 1 September 1994 gives the same results.
- `touchedAnusOrGenitals := true`: intercourse is a touching of her genitals.
  `intentToArouse := true` is the jury's finding.
- `monthsActorOlder := 84`: nineteen and twelve differ by more than six years;
  the three-year defense is out on any figure in that range.
- The second claim is about the grade the section gives; the court did not
  discuss grade.
- The block was written with this holding in mind (its header cites *Johnson*),
  so agreement on the first claim is expected.
