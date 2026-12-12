# State v. Cowsert

- Court: Court of Criminal Appeals of Texas
- Decided: 15 November 2006 (207 S.W.3d 347)
- CourtListener cluster: 2275280
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01(a)(5), (d))

## Facts (from the opinion)

Cowsert was charged with driving while intoxicated. On 7 October 2003 the trial
court granted his pretrial motion to suppress the breath test. The State did not
appeal then. On 3 May 2004, after the authority the court had relied on was
reversed, the State moved for reconsideration; the court refused and kept the
breath test suppressed. The State appealed, and the court of appeals reached the
merits, treating the order on reconsideration as appealable.

## What the court held

Reversed. An order refusing to reconsider a suppression ruling is not one that
grants a motion to suppress, and the time to appeal the first order had run.

> "the State had no right to appeal the trial court’s order on the motion for reconsideration."

> "Once the trial court ordered suppression of the breath test results, the State had 15 days to appeal."

Results checked:

1. The State may not appeal the refusal to reconsider.
2. The last day to appeal the order of 7 October 2003 was 15 days later,
   22 October 2003.
3. A notice filed in May 2004 was too late for that order.
4. Rejected: the order on reconsideration is appealable (the court of appeals).

## Formalization notes

- Governing dates: the two orders. The date of the refusal is not given;
  3 May 2004, the day the motion was filed, is the earliest possible and stands
  in. The date of the State's notice is not given either; 3 May 2004 is again
  the earliest it could be.
- `refusesReconsideration` describes the second order on its face. The block's
  docstring for it cites this case, so claim 1 follows it by construction; claims
  2 and 3 are computed from the dates and art. 44.01(d)'s 15 days for an order
  before 1 September 2007.
- The court of appeals' jurisdiction (which the court said existed even so) is
  not something the block computes.
- Not legal advice.
