# Jones v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 26 September 1990 (796 S.W.2d 183)
- CourtListener cluster: 2456443
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Driving while intoxicated, third offense (art. 6701l-1(e)). Appellant moved to
quash two enhancement paragraphs alleging prior felonies, lost, pleaded guilty
on 8 September 1988 under a plea bargain with pleas of true, and was sentenced
to 25 years under § 12.42(d). He argued the sentence exceeded the maximum
because § 12.42 cannot enhance this offense. His notice of appeal did not state
that the trial court permitted the appeal.

## What the court held

Judgment affirmed. The offense carries penitentiary time, so it is a third
degree felony and may be enhanced by two prior felonies.

> "is also subject to enhancement by proof of two prior felony convictions under § 12.42(d)."

The court also held that the court of appeals should not have reached the matter
at all, because the notice of appeal did not comply with Tex. R. App. P.
40(b)(1).

Results checked:

1. Life, or 25 to 99 years, under § 12.42(d).
2. The 25-year sentence is within it.
3. Appellant (rejected): only the unenhanced range.

## Formalization notes

- Governing date: the offense date is not given; 1 January 1988 is assumed (the
  plea was on 8 September 1988).
- `grade := .third` is the court's § 12.41(1) classification (no block computes
  § 12.41).
- The priors are not described. They are set in sequence; the pleas were "true"
  and sequence was not disputed.
- Not modelled: the notice-of-appeal holding. `CR.PleasAndWaivers` computes when
  art. 44.02 needs the trial court's permission (here it would not, the matter
  having been raised by pretrial motion), but not what Rule 40(b)(1) requires the
  notice to say, which is what the court decided. No claim is made on it.
- The claims read today's § 12.42 (stale); (d)'s range is unchanged since 1983.
