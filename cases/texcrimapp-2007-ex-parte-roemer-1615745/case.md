# Ex parte Roemer

- Court: Court of Criminal Appeals of Texas
- Docket: AP-75,104
- Decided: 28 February 2007 (215 S.W.3d 887)
- CourtListener cluster: 1615745
- Block: `TxLaw.Rules.PE.DwiGrading`

The same decision is in the sample twice more: cluster 2939406 (the slip
opinion of the majority) and 2939407 (Keasler, J., concurring).

## Facts (from the opinions)

Roemer was charged with DWI on 8 May 2003 (date from the concurrence). He had
one prior: a 1990 conviction for involuntary manslaughter under former Penal
Code § 19.05(a)(2) (causing death by operating a vehicle while intoxicated).
On counsel's advice he stipulated to it, pleaded guilty to felony DWI and got
four years. The indictment first called the prior intoxication manslaughter
and was amended.

## What the court held

Relief granted. § 49.09(b)(1) names only § 49.08 and substantially similar
offenses of other states; former § 19.05(a)(2) appears only in
§ 49.09(c)(1)(E), a definition that (b)(1) does not use. So

> "because Applicant has only one prior conviction for an offense relating to
> the operating of a motor vehicle while intoxicated and does not have even a
> single conviction for intoxication manslaughter, his sentence cannot
> properly be enhanced to a felony."

The offense should have been Class A with a 30-day minimum under § 49.09(a).

Results checked:

1. Class A under § 49.09(a), not (b).
2. Minimum term 30 days; maximum one year, so four years is illegal.
3. A single § 49.08 conviction would have made a felony.
4. Rejected: felony DWI on this record.

Not modelled: whether counsel was ineffective (the court held he was not), and
estoppel.

## Formalization notes

- Governing date: the offense, taken as 8 May 2003, the day the concurrence says
  Roemer was charged. Any day from 1 September 2001 to 31 August 2005 gives the
  same result.
- The classification of the 1990 conviction (`priorOther`, `s4908 := false`)
  follows the statute of conviction: § 19.05(a)(2) is not § 49.08 and not
  another state's law, and the block's `Prior.s4908` asks exactly that. This is
  also the point the court decided (a court of appeals had allowed the
  enhancement, and Cochran, J., dissented), so these claims test the grading
  ladder once the prior is so classed, not the construction question itself.
  The block takes the same side: its `alwaysUsable` field lists § 19.05(a)(2)
  apart from `s4908`.
- `alwaysUsable := true`: former § 49.09(f) (2001 text). Only the year 1990 is
  given; 1 January stands in.
- The court quoted the text as it stood after the 2005 repeal of the ten-year
  rule; the offense is governed by the 2001 text, and the result is the same
  because of former (f).
- The 30-day claim uses `minHours`, which has no dated form, so the checker may
  mark it stale; § 49.09(a) said 30 days in 2003 too, as the court states.
