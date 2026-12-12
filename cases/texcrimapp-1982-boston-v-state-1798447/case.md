# Boston v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 081-82
- Decided: 22 December 1982 (642 S.W.2d 799)
- CourtListener cluster: 1798447
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 36.19 before *Almanza*)

## Facts (from the opinion)

Boston was convicted of attempted rape (three years) for an offense of 20
December 1979. The indictment alleged an attempt to have intercourse without
consent "by knowingly and intentionally using force and threats". The charge's
definition of rape left out words of § 21.02(b)(2) about the threat that
suffices. The application paragraph followed the indictment. No objection is
reported; the complaint was raised as fundamental error.

## What the court decided

The Court of Appeals held the omission fundamental error. The Court of Criminal
Appeals reversed it and affirmed the conviction: an attempt indictment need not
set out how the intended offense would have been committed, so the flaw in the
definition was not fundamental.

> "The judgment of the Court of Appeals is reversed, and the judgment of conviction is affirmed."

## Formalization notes

- Governing date: the offense, 20 December 1979.
- `trial` is a stand-in (1 June 1980); the opinion gives no trial date. With no
  objection the date does not affect the result.
- `complaint := none` is read from the case being one of fundamental error.
- `abstractOnly := true`: the omission was in the definition of the completed
  offense. `convictsOnUnallegedTheory` and `lawNeverApplied` are false: the
  quoted application paragraph applies the law and tracks the indictment. The
  dissent thought the bad definition infected the finding of specific intent;
  the block has no field for that theory of fundamental error.
- No rule of `PE.CulpabilityAndParties` decides the appeal: it does not model
  how a charge must define the intended offense.
