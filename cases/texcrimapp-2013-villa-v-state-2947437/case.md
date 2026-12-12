# Villa v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0792-12
- Decided: 6 November 2013
- CourtListener cluster: 2947437
- Block: `TxLaw.Rules.PE.SexualOffenses`

The same opinion is also in the sample as cluster 2947435; this directory
covers both.

## Facts (from the opinion)

S.D.H., three years old, had diaper rashes to which the family applied cream.
Villa, who lived in the house, told police that while applying medication he
had put his middle finger in her vagina. At trial he testified he put his
finger on her genitals, not in her. The jury acquitted him of indecency and
convicted him of aggravated sexual assault (50 years, on a range of 25 to 99).
Counsel had not asked for an instruction on the medical-care defense.

## What the court held

Affirmed the reversal. Villa's testimony admitted contact that is penetration
of the sexual organ (*Vernon*), so the medical-care defense of § 22.011(d),
which also applies to § 22.021, was raised, and failing to ask for it was
ineffective assistance. New trial.

> "Appellant admitted to penetration, as the term is defined by Texas law"

Results checked:

1. On Villa's account (penetration as *Vernon* defines it, as medical care, no
   contact with anyone's genitals or anus): no aggravated sexual assault.
2. Without medical care: aggravated sexual assault, first degree.
3. Without medical care: the 25-year minimum the jury was instructed on.

## Formalization notes

- The offense date is not stated. The court treats the 25-year minimum for a
  victim under six (added 1 September 2007) as applying, and the court of
  appeals decided the case in 2012, so 1 January 2009 is used.
- `penetratedSexualOrgan := true` for the touching he admitted: the block's
  field, like the court, counts contact beneath the fold as penetration. That
  step is the formalizer's use of *Vernon*, not something the block computes.
- `medicalCare := true` is Villa's account, which the court held a jury could
  believe, not a finding that it was true. Claim 1 says what follows if it did.
- The indecency count is not tested: the only fact that decides it (no intent
  to arouse) is the jury's own verdict.
- Strickland prejudice and the confession-and-avoidance doctrine are not
  modelled.
