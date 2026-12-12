# Childress v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 17 January 1990 (784 S.W.2d 361)
- CourtListener cluster: 1636666
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Conviction for failure to stop and render aid (art. 6701d, §§ 38 and 40),
punishable by up to five years in the penitentiary or up to one year in jail.
Two enhancement paragraphs alleged burglary convictions in 1946 and 1948. The
jury found both true and assessed sixty years. The First Court of Appeals held
the offense could not be enhanced under § 12.42 because its punishment is not
classified under the Penal Code.

## What the court held

The court of appeals' judgment on punishment was vacated. An offense defined
outside the Penal Code and carrying penitentiary time is classified as a third
degree felony under § 12.41(1) and may be enhanced; with one prior it would go
to second degree under § 12.42(a), and with two, § 12.42(d) applies.

> "Because on trial of any felony, proof of two prior felony convictions will authorize punishment under § 12.42(d)"

Results checked:

1. With both burglaries: life, or 25 to 99 years, under § 12.42(d).
2. Sixty years is within that range.
3. With only one burglary alleged: second degree felony punishment.
4. Court of appeals (rejected): no enhancement, only the bare offense.

## Formalization notes

- Governing date: the offense date is not given (the appeal was decided below in
  1988); 1 January 1987 is assumed.
- `grade := .third` is the § 12.41(1) classification the court made. No block
  computes § 12.41, so that step is an input, not a test. Claim 1 would hold for
  any felony grade; claim 3 depends on the input.
- The burglaries' exact dates are not given. They are set in 1946 and 1948,
  final within six months, so the second follows the first conviction's finality.
  The jury found both paragraphs true; sequence was not disputed.
- § 12.42 was amended after the offense and the block's dated rules start in
  1994, so the claims read today's text (reported as stale). The 25-to-99 range
  of (d) and the words of (a) are the same in substance.
