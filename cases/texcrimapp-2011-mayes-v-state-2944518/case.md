# Mayes v. State

- Court: Court of Criminal Appeals of Texas, No. PD-1633-10
- Decided: 14 September 2011
- CourtListener cluster: 2944518 (the same opinion is also cluster 2944517)
- Block: `TxLaw.Rules.CR.CommunitySupervisionPeriods`;
  `TxLaw.Rules.PE.RepeatFelonyOffenders` for the unenhanced range

## Facts (from the opinion)

A jury found Mayes guilty of sexual assault (second degree; the victim was a
child), assessed two years and recommended community supervision. The judge
rejected the verdict because the minimum period of supervision for sexual assault
is five years; the jury then assessed five years.

## What the court held

The sentence and the supervision period are different things: two years with a
recommendation was lawful, and the period could be five to ten years.

> "appellant could receive a sentence of two years, and the trial judge could
> place him on community supervision for the minimum term of five years"

## Formalization notes

- Governing date: the offense date is not exactly given (the victim was fourteen;
  trial about 2008); 1 January 2005 stands in. Former art. 42.12 applied; the
  block models its recodification, art. 42A.053 and 42A.055.
- The checker marks all four claims stale because chapter 42A dates from 2017.
  H.B. 2299 was a recodification, but former art. 42.12's words are not in this
  project, so the stale mark stands.
- Sexual assault (§ 22.011) is listed in art. 42A.453(b)(3), so
  `childSafetyZoneFelony := true`.
- `eligible` is the block's art. 42A.053(c) (judge-ordered); art. 42A.055 has its
  own conditions (no prior felony), not modelled.

## Result: the five-year floor claim fails under today's text (stale)

The court applied a five-year minimum to jury-recommended supervision (former
§§ 3(f), 13B(b)(2)). The block's `minJury` gives two years, its assumed answer to
`juryCaseFiveYearFloor`, reading art. 42A.055(c) ("any period permitted under
Articles 42A.053(d) and (f)") as leaving out (e). The opinion's footnote 13 shows
former § 4(b) likewise named only §§ 3(b) and 3(c), yet the court took the § 3(f)
floor to apply. The point was not argued, and (e) today says "under this
article", so this is evidence against the assumption, not a settlement of it.

Not legal advice.
