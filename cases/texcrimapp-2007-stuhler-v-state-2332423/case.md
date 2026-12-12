# Stuhler v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1723-05 (218 S.W.3d 706)
- Decided: 24 January 2007
- CourtListener cluster: 2332423
- Block: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

About 31 March 2003 Stuhler confined or restrained her stepson (three when he
came to the home in December 2002) in a bathroom. He developed moderate to
severe constipation, with a hard distended abdomen. The treating pediatrician
said he was not at risk of death as he presented, though the condition could
have progressed, and that there were no serious long-term effects. A therapist
testified to post-traumatic stress disorder; serious mental injury was assumed
proved. Indicted for intentionally or knowingly causing serious bodily injury or
serious mental injury; convicted, first degree, 65 years.

## What the court decided

Affirmed the court of appeals: the evidence did not support serious bodily
injury (the risk is that of the injury actually inflicted), and the jury had to
be unanimous on which kind of injury. New trial on the mental-injury theory.

> "We agree with its conclusion that the evidence did not support a jury finding
> of serious bodily injury beyond a reasonable doubt."

Results checked:

1. The constipation is bodily injury only: third degree, not first.
2. Serious mental injury intentionally caused would still be first degree.
3. The State's theory that the constipation made a first-degree offense is
   rejected.

## Formalization notes

- Governing date: 31 March 2003.
- `constipation`: illness and impairment, and none of the four limbs of
  § 1.07(a)(46). That it "could have" become deadly is not a limb: the block has
  no field for a risk the injury did not itself create, which is the court's
  reading of the words.
- `seriousMental := true` is assumed, as the court assumed it.
- Jury unanimity (that the two results are separate) is not modelled.
- Four judges dissented on both points.
