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
- The checker marks the claims stale because chapter 42A dates from 2017.
  H.B. 2299 was a recodification, but former art. 42.12's words are not in this
  project, so the stale mark stands.
- Sexual assault (§ 22.011) is listed in art. 42A.453(b)(3), so
  `childSafetyZoneFelony := true`.
- `eligible` is the block's art. 42A.053(c) (judge-ordered); art. 42A.055 has its
  own conditions (no prior felony), not modelled.

## Result: the five-year floor claim is recorded as disputed

The court applied a five-year minimum to jury-recommended supervision (former
art. 42.12, §§ 3(f), 13B(b)(2)). The block's `minJury` gives two years, its
assumed answer to `juryCaseFiveYearFloor`.

Why `#disputed`:

- Art. 42A.055(c) permits "any period permitted under Articles 42A.053(d) and
  (f)". The five-year floor is in (e), which speaks of supervision "under this
  article" (42A.053).
- Footnote 13 shows former § 4(b) likewise named only §§ 3(b) and 3(c). The
  court took the § 3(f) floor to apply and did not discuss how it reached a
  jury recommendation.

What cuts the other way, so this is not a settlement:

- (e) begins "Notwithstanding Subsection (d)", which can be read to limit what
  (d) permits.
- Before H.B. 1678 (2007), former § 3(b) opened "Except as provided by
  Subsection (f)". Those words were struck for a defendant initially placed on
  community supervision on or after 1 September 2007. The opinion does not say
  when Mayes was first placed on supervision.
- The words of former § 3(f) are not in this project.
- This is the Court of Criminal Appeals, and it called the jury, whose charge
  stated the five-year minimum, "properly instructed". Whether that passage
  decides the open question should get a second reading before anyone records
  it as a ruling.

The claims are also out of date in the checker's sense: chapter 42A dates from
2017.

Not legal advice.
