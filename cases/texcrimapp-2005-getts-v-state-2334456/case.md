# Getts v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0093-04
- Decided: 26 January 2005 (155 S.W.3d 153)
- CourtListener cluster: 2334456
- Block: `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

Getts was charged with a DWI committed in 2002 (indicted 23 May 2002), with
prior DWI convictions of 26 April 1984 and 11 September 1997. For the 1984
conviction he served three days and was discharged on 29 April 1984, with no
community supervision or parole. No other intoxication offense is in the record.
He pleaded guilty to felony DWI.

## What the court decided

The Twelfth Court of Appeals held the 1984 conviction too remote under former
§ 49.09(e) and reformed the judgment to Class B DWI. The Court of Criminal
Appeals affirmed:

> "Because all three conditions are met, the 1984 conviction is unavailable for enhancement. And without that conviction, the current offense ceases to be a felony DWI."

Results checked:

1. The 1984 conviction is barred by former (e); the 1997 one is not.
2. The offense is not a felony.
3. The affirmed judgment: a Class B misdemeanor.

## Formalization notes

- Governing date: the offense; only the year is given, and it preceded the 23
  May indictment. 1 March 2002 stands in.
- The priors' offense dates are not given; each judgment date stands in.
  `released` is 29 April 1984 for the first; for the 1997 one it defaults to the
  judgment (a later date would not change anything).
- `gradeOn` picks the text as H.B. 2250 (2001) left it (`v2001`).

## Analysis: the affirmed Class B

The felony holding agrees with the block. The disposition does not. The court of
appeals reformed the judgment to Class B and the Court of Criminal Appeals
affirmed "the judgment of the Court of Appeals". But one prior conviction, the
1997 one, remains usable: former (e) applies to prior convictions one at a time,
and a 2002 offense was not committed more than ten years after any 1997 date, so
(e)(2) is not met for it. Section 49.09(a) as then in force then makes a DWI
after one conviction a Class A misdemeanor, which is what `gradeOn` gives. The
majority's own appendix treats the more recent conviction as available, and the
same court in State v. Morgan (2004) described a second DWI as Class A under
§ 49.09. The State's petition asked only about the felony, and the majority does
not discuss Class A against Class B. So the Class B disposition is recorded as
`#disputed`, not as a failure of the block.
