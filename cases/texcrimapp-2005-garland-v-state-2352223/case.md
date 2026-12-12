# Garland v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1231-04 · Decided: 29 June 2005
- CourtListener cluster: 2352223
- Also: cluster 2936832 (slip-opinion copy of the same opinion)
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Garland was indicted on 19 December 2001 for sexual assault (Count I) and
indecency with a child (Count II), both second degree, with three prior felony
convictions alleged for enhancement. The second paragraph alleged a 12 August
1992 general court-martial conviction for rape, "an offense whose elements are
substantially similar to" sexual assault under § 22.011, which would call for an
automatic life sentence under § 12.42(c)(2). He pleaded nolo contendere to Count I
and "true" to that paragraph on the understanding that it would be used only as
a regular repeater paragraph; the trial court admonished a range of 5 to 99
years or life and assessed 25 years.

## What the court held

The State had abandoned, with the trial court's permission, the part of the
paragraph that exposed him to automatic life. So the sentence and the
admonishment were correct, and the court of appeals (which held the sentence
void for being below life) was reversed.

> "In light of the State’s abandonment, appellant’s 25-year prison sentence was not unlawful."

Results checked:

1. Second-degree sexual assault with one prior felony is punished as first degree (§ 12.42(b)).
2. 25 years is within that range.
3. With the substantially-similar allegation, § 12.42(c)(2) would require life (footnote 1).
4. Rejected: the court of appeals' holding that life was required.

## Formalization notes

- Offense date: not in the opinion. The indictment is December 2001; 1 June 2001
  is used (version `v1997`). Any date from 1 September 1997 to 31 August 2007
  gives the same results.
- `grade := .second` (the opinion calls both counts second-degree felonies).
- The court-martial conviction is entered as a previous felony (`kind := .other`,
  § 12.41 for a conviction from outside the code). The opinion does not discuss
  its classification.
- `c2A := true`: § 22.011 is listed in § 12.42(c)(2)(A). `c2B` is the flag for a
  listed previous conviction: `false` once the State abandoned the allegation
  that the court-martial offense had substantially similar elements, `true` for
  the paragraph as indicted. Whether the State abandoned it is a reading of the
  record that no block computes; the block computes what follows from each.
- The indecency count was abandoned by the State and is not formalized.
- Whether the plea was involuntary turned only on whether the admonished range
  was right, which is claim 2.

Not legal advice.
