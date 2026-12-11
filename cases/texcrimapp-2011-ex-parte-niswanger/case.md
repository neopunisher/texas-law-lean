# Ex parte Niswanger

- Court: Court of Criminal Appeals of Texas
- Docket: AP-76,302 · Decided: 16 March 2011 · 335 S.W.3d 611
- CourtListener cluster: 2273781
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Applicant was charged with impersonating a public servant (Penal Code § 37.11(a)(1),
a third-degree felony) for telling an officer in a Teague grocery-store parking lot,
on 29 August 2008 (police report quoted in the dissent), that he was a fireman. The
indictment alleged six prior felony convictions: credit card abuse and two forgeries
(August 1987), and forgeries in July 1989, October 1992 and February 1993 (fn. 5),
"some of which were sequential". He pleaded guilty for ten years; on habeas he
claimed counsel was ineffective.

## What the court said

Relief denied. The court reasoned that counsel "knew for certain that the state would
enhance Applicant's sentence to a minimum of 25 years upon conviction": on conviction
with the habitual paragraphs found true he "would be punished by imprisonment for 25
years to life. TEX. PENAL CODE ANN. § 12.42(d)."

Claims: punishment 25–99 years or life (§ 12.42(d)); minimum 25 years.

## Formalization notes

- Governing date: the offense, 29 August 2008.
- Offense days of the priors are not in the opinion. The 1989 forgery is placed after
  the August 1987 convictions became final (the court says some priors were
  sequential); finality is taken as the conviction month's end (no appeals mentioned).
- Day counts for priors use `old`, the same day 400 years on, because `date` cannot
  represent days before 2000; only differences matter.
- 1987–1993 forgery and credit card abuse were third-degree felonies then (before
  state jail felonies existed), so `kind := .other`.

## Analysis

All claims are stale: the block has no dated rules and § 12.42 was amended after the governing date (in every case at least by Acts 2025, H.B. 1422 and S.B. 1610, eff. 1 September 2025). Both claims hold under today's text. Amendments since 2008 that touch the reasoning: Acts 2011, H.B. 3384 (moved former (a)(1)–(2) to § 12.425 and added (d)'s bar on § 12.35(a) state jail priors); neither changes (d) for these third-degree priors.
