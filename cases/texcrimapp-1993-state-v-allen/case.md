# State v. Allen

- Court: Court of Criminal Appeals of Texas
- Docket: 119-93 · Decided: 24 November 1993 · 865 S.W.2d 472
- CourtListener cluster: 2446800
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Appellee was convicted of theft, a third-degree felony under former § 31.03(e)(4)(E),
committed on or about 1 February 1991. The indictment alleged two non-theft prior
felony convictions, which the trial court found true. The court nonetheless imposed
Class A misdemeanor punishment under § 12.44(a) (one year in county jail), and the
Texarkana court of appeals affirmed.

## What the court said

Reversed: "upon finding the two felony enhancement paragraphs of the indictment to be
true, the mandatory punishment provisions of Section 12.42(d) came into operation", and
the finding "eliminated the trial court's discretion to punish a third degree felony as
a class A misdemeanor." The 1993 text of (d) quoted: "life, or for any term of not more
than 99 years or less than 25 years."

Claims: life or 25–99 years (CCA); Class A misdemeanor punishment (lower courts, reversed
— should fail).

## Formalization notes

- Governing date 1 February 1991. `date` cannot show days before 2000 and returns
  2000-01-01, so the report lists only amendments from 2000 on; the 1993–1999 acts
  (state jail felonies, 1994; (c)(2), 1997) are missing from it.
- The priors' dates are not given; they are set in sequence because the court treats
  the findings as "habitual felon status" under (d).
- § 12.44 is not modelled by the block, so the lower courts' result is entered as
  `forGrade .classA`, which the block can only reach for a Class A offense.

## Analysis

All claims are stale: the block has no dated rules and § 12.42 was amended after the governing date (in every case at least by Acts 2025, H.B. 1422 and S.B. 1610, eff. 1 September 2025). The CCA's claim holds (the 1983 range is still today's); the lower courts' § 12.44(a) result fails, as expected. Relevant intervening act: Acts 1993, ch. 900 (eff. 1994) added the state-jail exception to (d), which does not affect a third-degree offense.

**Date update (2026-12-11):** `Day` now reaches dates before 2000, so the `#date` above is the actual (or stated assumed) date, and the report lists the amendments made since it. Earlier notes saying the date was shown as 1 January 2000 no longer apply.

**Dated rules (2026-12-11):** the block's dated rules start on 1 September 1994 (S.B. 1067, the new Penal Code); the acts that wrote the earlier text are not read, so `versionOn` gives `none` for this case's date (a claim says so) and the claims are still read against today's text.
