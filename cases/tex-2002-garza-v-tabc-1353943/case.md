# Garza v. Texas Alcoholic Beverage Commission

- Court: Supreme Court of Texas
- Docket: 00-1069
- Decided: 3 July 2002 (89 S.W.3d 1)
- CourtListener cluster: 1353943
- Block: `TxLaw.Rules.GV.ComputationOfTime`

## Facts (from the opinion)

The county judge denied renewal of Garza's beer and wine permit on 28 October
1997. Garza appealed to the 268th District Court on 9 January 1998. Alcoholic
Beverage Code § 11.67(b)(2) requires the appeal to be tried within ten days
after it is filed. The court heard the appeal on 16 January 1998. It signed its
judgment on 28 January 1998; the judgment recited a decision rendered on
20 January, and a docket entry carried that date. 19 January 1998 was Martin
Luther King, Jr., Day.

## What the court decided

Judgment must be rendered within ten days of filing. A rendition on 20 January
would have been timely because the tenth day, 19 January, was a legal holiday
(Gov't Code § 311.014(b)). The record showed no rendition before the signing on
28 January, which was too late, so that judgment and the later proceedings in
the district court were void.

> "A January 20, 1998 rendition would be timely"

> "We hold that the 268th District Court did not render judgment within the
> ten-day period section 11.67 mandates."

Results checked:

1. The ten-day period from 9 January 1998 runs to 20 January 1998.
2. A rendition on 20 January would have been timely.
3. The judgment of 28 January 1998 was outside the period.
4. The hearing on 16 January was within it.

## Formalization notes

- Governing date: the filing of the appeal, 9 January 1998.
- Holidays: only 19 January 1998 falls in the window searched, taken from the
  opinion (§ 662.003(a)(2)).
- "Ten days from the date it is filed" is counted with the filing day excluded
  (§ 311.014(a)), so day ten is 19 January.
- Which day the judgment was rendered (the signature date, not the docket entry
  or the recital) is the court's finding on the record; no block computes it.
  It is the input date of claim 3.
- The block has no rule for § 11.67 itself; the number of days, 10, is the
  statute's, passed in.

## Analysis

All four claims hold. The checker marks them stale because § 311.005 was
amended by H.B. 229 (2025). That act added definitions (14)–(20), of words for
sex; the two the block reads, (10) "week" and (12) "year", are unchanged, and
neither enters this count. Holidays are an input, so later changes to
§ 662.005 do not reach the claims either.
