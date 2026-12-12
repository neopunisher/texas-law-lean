# Smith v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 7 December 1977 (573 S.W.2d 763; rehearing denied 15 November 1978)
- CourtListener cluster: 1773710
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder; death sentence. Venireman Payne said he would not consider life
imprisonment if the appellant were found guilty of capital murder, and held
that death should be the penalty for taking a life. When the trial court tried
to rehabilitate him he said he could consider both by answering the statutory
questions; the court of appeals called those answers equivocal and ambiguous.
The defense challenge was overruled. The defense had used its fifteen
peremptory challenges and one more the court granted, and Payne sat as the
twelfth juror.

## What the court held

The challenge should have been sustained; reversed and remanded.

> "a juror's willingness to demand of the state that it prove each question
> submitted pursuant to Art. 37.071 beyond a reasonable doubt is not equivalent
> to an assertion that the juror will consider the full range of punishment"

Results checked:

1. Payne was subject to the defense's challenge under art. 35.16(c)(2).
2. Overruling the challenge was not upheld.
3. The denial reversed the conviction.

## Formalization notes

- `vacillates := true`: the field is "Gives inconsistent or equivocal answers
  about following the law", and the court itself calls the rehabilitation
  answers "equivocal and ambiguous".
- `refusedMore := false`: the opinion reports one extra strike granted, and no
  further request refused.
- The art. 35.16 rules are the current ones; `challengeableOn` starts in 1991.

## Analysis (claims 2 and 3 fail)

The block is off for this case, in two ways. The court was applying the law of
its day, and the dissent argued for the deference the block gives.

1. `rulingUpheld` and `denialReverses` treat any vacillation as ending review.
   *Smith* weighed "the overall picture": firm statements against equivocal
   rehabilitation, and reversed. The modern deference cases the block cites
   (*Granados*) come later; the rule is not dated, and one yes-or-no field
   cannot say whether the juror vacillated on the whole or only when
   rehabilitated.
2. `preserved` requires a further strike to be asked for and refused (*Colella*,
   *Sanchez*). In 1977 it was enough that the strikes were used up and the
   challenged or another objectionable juror sat.

`case.py` labels these two failures *stale* because the functions take no day.
No amendment to art. 35.16 causes them: they come from case-law rules on
deference and preservation that the block applies without a date.

Not legal advice.
