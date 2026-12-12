# Diamond v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 19 December 1975
- CourtListener cluster: 2376538
- Block: `TxLaw.Rules.Theft`

## Facts (from the opinion)

Diamond was indicted for theft of property worth $20 or more but less than $200,
with two prior convictions for theft of property worth $50 or more alleged. He
pleaded guilty before a jury, which assessed ten years. He argued that former
§ 31.03(d)(4)(C) (theft under $200 with two prior theft convictions is a third
degree felony) denied due process and placed him in double jeopardy, the offense
being otherwise a Class A misdemeanor.

## What the court held

Affirmed. The prior convictions create a new offense of felony grade, and the
statute is constitutional.

> "The addition of the prior theft convictions in the instant case created a new offense of the grade of felony"

Results checked:

1. The two priors bring a theft under $200 within the felony subdivision (today
   § 31.03(e)(4)(D)).
2. The offense is a felony.
3. Rejected: it is only a Class A misdemeanor.
4. Under the text then in force the grade was third degree (dated rule).

## Formalization notes

- The offense date is not given; 1 June 1974 is assumed (after the 1974 Penal
  Code, under which the case was tried).
- `value := 100_00`: any figure from $20 to under $200 gives the same results
  under the rules used.
- `priorTheftConvictions := 2`, as alleged and admitted by the plea.
- The constitutional holding itself is not computed by any block; the claims test
  the grading rule whose validity was upheld.

## Analysis

Claims 1 to 3 read today's § 31.03, so they are stale: they hold, but today's
grade is a state jail felony, and today's line is $2,500, not $200. Claim 4 is
not covered: the block has no version of § 31.03 before 1 September 2011, so
`gradeOn` gives `none`. This is a gap in dated rules, not a disagreement with the
court.

Not legal advice.
