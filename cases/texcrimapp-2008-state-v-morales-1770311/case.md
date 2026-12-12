# State v. Morales

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: PD-0462-07
- Decided: 14 May 2008 (253 S.W.3d 686)
- CourtListener cluster: 1770311
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Morales was tried (not capitally) for aggravated sexual assault of a child and
indecency with a child. Venire member Robyn Wyatt was a prosecutor in the El
Paso County District Attorney's Office, the office prosecuting him. She had not
worked on his case, knew the prosecutors, the judge and defense counsel, and
said without contradiction that she could be fair and impartial. The defense
challenged her for cause as, in effect, a party to the case; the court denied
it. No peremptory strike was used on her and she was the presiding juror.

## What the court decided

The question before the court was ineffective assistance of counsel; it did not
decide whether the Sixth Amendment implies bias in such a juror. On the way it
held that art. 35.16 did not require the challenge to be granted, and rejected
the concurrence's reading that a fellow prosecutor is a relative of "any
prosecutor in the case" under (c)(1).

> "Nor was Wyatt even arguably shown to be challengeable for cause on the
> basis of any other provision of Article 35.16."

Results checked:

1. No ground of art. 35.16 let the defense challenge Wyatt for cause.

## Formalization notes

- Governing date: the ruling on the challenge. The voir dire day is not stated;
  the motion-for-new-trial hearing was on 12 May 2005, so 1 March 2005 stands in.
- `biasTowardDefendant := false`: no actual bias was shown, and she said she
  could be fair. `kinToInjuredOrProsecutor := none`: she is not related by blood
  or marriage to any prosecutor in the case. Judge Womack would count a
  colleague as related "in the zero degree"; the court did not. The block's
  field asks only for a degree of kinship, so that dispute is settled in the
  encoding and the claim does not test it.
- The test is a weak one: no field records employment by the prosecuting office,
  so the block's answer is the answer for any juror with no listed ground.
- Not modelled: implied bias under the Sixth Amendment, and ineffective
  assistance of counsel (the actual disposition: court of appeals reversed).
  Preservation was noted by the court but not before it.
