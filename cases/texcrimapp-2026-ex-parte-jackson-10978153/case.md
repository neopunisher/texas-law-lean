# Ex parte Jackson

- Court: Court of Criminal Appeals of Texas (per curiam; Yeary, J., dissenting)
- Docket: WR-93,622-01
- Decided: 17 September 2026
- CourtListener cluster: 10978153
- Blocks: `TxLaw.Rules.CR.HabeasCorpus`, `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Jackson was convicted of unlawful possession of a firearm and, as a habitual
offender, sentenced to 25 years. His art. 11.07 application, received 15 March
2022, said the sentence was illegal because an enhancement was invalid. It was
denied on 11 January 2023. On the court's own motion it was reconsidered. One
of the two enhancements was a state jail felony.

## What the court held

> "Applicant’s sentence was outside of the applicable punishment range because one of the enhancements was actually a state jail felony and not available for use as a habitual enhancement."

The sentence was set aside and a new sentencing hearing ordered.

Results checked:

1. With one usable prior felony, the punishment is that of a second degree
   felony, not the habitual 25 to 99 years.
2. 25 years is above the second degree maximum.
3. The illegal-sentence claim is decided on the merits.

## Formalization notes

- Offense grade `.third`: unlawful possession of a firearm by a felon, Penal
  Code § 46.04(e). The opinion does not state the grade or subsection.
- Priors: one `.other` felony and one `.stateJail` (§ 12.35(a)) felony. Their
  dates are not stated and do not matter once only one is usable for § 12.42(d).
- The offense date is not stated; 1 January 2003 stands in for it (cause number
  CR03127). The dated rule gives the same punishment at any date it covers.
- The prior is taken as a state jail felony "punishable under Section 12.35(a)"
  (not one under § 12.35(c)); the opinion says only "a state jail felony". The
  block's text then excludes it from § 12.42(d). The dissent doubts that such a
  prior is unusable, pointing to *Samaripas* (dicta) and *Ex parte Davis*; its
  reasoning is not set out here and was not checked.
- Habeas: `ground := .illegalSentence`, the ground as pleaded. The dissent would
  not treat a bad enhancement as a cognizable illegal sentence; the court did.
  Reconsideration on the court's own motion is not modelled.
- Not legal advice.
