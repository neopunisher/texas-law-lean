# Mata v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1724-04
- Decided: 6 June 2007
- CourtListener cluster: 2165821
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Mata was indicted for murder committed on the night of 31 December 2000, with a
prior felony conviction alleged. A jury convicted him of first-degree murder,
and he elected to have the jury assess punishment. The parole instruction given
added "plus any good conduct time earned" to the § 4(a) wording. Neither side
objected, and the prosecutor argued parole and good time to the jury.

## What the court decided

The instruction the statute required was the § 4(a) one (half the sentence or 30
years). The court of appeals held counsel ineffective for not objecting; the
Court of Criminal Appeals held the record did not show it and reversed.

> "Article 37.07, Section 4(a) of the Code of Criminal Procedure requires the court to charge the jury"

## Formalization notes

- Governing date: the offense, 31 December 2000.
- `grade := .first` (murder). `listed42A054 := true`: murder (Penal Code
  § 19.02) is in art. 42A.054(a)(2), which in 2000 was art. 42.12, § 3g(a)(1)(A).
- `enhancement := .s1242bcd`: a prior felony alleged against a first-degree
  felony is § 12.42(c)(1). It does not change the result, since § 4(b) excepts
  art. 42A.054 offenses.
- The trial date is not given; 1 January 2002 stands in (any date after the
  offense gives the same result).
- Not modelled: the wording of the instruction (so the error itself is not
  tested), the jury argument, and ineffective assistance under *Strickland*,
  which decided the appeal.

Not legal advice.
