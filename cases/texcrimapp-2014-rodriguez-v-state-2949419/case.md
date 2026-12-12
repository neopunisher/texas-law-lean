# Rodriguez v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1189-13 (454 S.W.3d 503)
- Decided: 18 June 2014
- CourtListener cluster: 2949419
- Block: `TxLaw.Rules.PE.AssaultGrading` (§ 22.04)

## Facts (from the opinion)

Rodriguez gave birth to twins on 8 October 2008. Seven weeks later the male
twin was dead of malnutrition and dehydration. She was the only adult
responsible for his care; the indictment alleged that she starved him and
withheld food and fluid. She was convicted of felony murder, with injury to a
child as the felony.

## What the court decided

The conviction could not stand: everything alleged was an omission, and felony
murder needs an act clearly dangerous to human life. The judgment could not be
reformed to injury to a child by omission because the grade depends on the
mental state, which the jury had not found. New trial on that lesser offense.

> "Because it is not an offense to cause injury to a child by omission with
> criminal negligence, it will have to be shown that Appellant acted
> intentionally, knowingly, or recklessly in the death of her child."

Results checked:

1. Criminally negligent injury to a child by omission is not an offense.
2. Knowing or reckless injury by omission is an offense.
3. The grade differs with the mental state (first or second degree).

## Formalization notes

- Governing date: the death, about 26 November 2008 ("seven weeks" after birth;
  the opinion gives no day).
- Age 0; death (serious bodily injury); by omission; `legalDuty` as the child's
  mother with sole care of him.
- The main holding, that an omission is not an "act clearly dangerous to human
  life" under § 19.02(b)(3), is **not** tested: `CapitalMurder` takes
  `dangerousActInFelony` as a finding, so entering it would only repeat the
  court. No block computes reformation.
