# Upton v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 7 April 1993
- CourtListener cluster: 2450508
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 15.17 and the right to counsel after magistration)

## Facts (from the opinion)

The capital murder was committed on 19 June 1985. Appellant was arrested for
theft of a car on the morning of 24 June, and that afternoon a magistrate
arraigned him for the theft and read him his art. 15.17 rights. Police
interrogated him; an attorney, Holmes, hired by a relative, arrived, met him
privately and told the officers he had advised appellant not to make
statements. On 25 June a magistrate arraigned him for burglary of a habitation
and again read him the art. 15.17 rights; later that day police questioned him
and got incriminating statements. On 4 July a detective started another
interrogation, and appellant's statements led to the body. Each statement came
of police-initiated interrogation. The trial court found he never invoked his
right to counsel and waived it after Miranda warnings.

## What the court held

The Sixth Amendment right had attached to the theft and burglary charges, and,
because the theft was an element of the robbery, to the capital murder. He was
represented by Holmes, so police could start questioning only through notice to
counsel. Both statements were taken in violation of the right; reversed and
remanded.

> "when an attorney-client relationship has been established after a
> defendant’s Sixth Amendment right to counsel attaches, the police may
> initiate interrogation only through notice to defense counsel"

Results checked:

1. The right to counsel attached at the theft magistration.
2. It attached at the burglary magistration.
3. Police could not start the 25 June questioning.
4. Police could not start the 4 July questioning.

## Formalization notes

- `sameOffense := true` adopts the court's ruling that the right reached the
  capital murder; the block does not compute that. It makes no difference here:
  `askedMagistrateForLawyer` is false (the opinion reports no request to either
  magistrate), and then the block allows the approach either way.
- `invokedAfterMiranda := false`: the trial court found no invocation. The
  appeals court called the 24 June remark at least an equivocal request, but
  only as an alternative it did not decide on.
- The warnings are recorded only as art. 15.17 rights read by a magistrate who
  "arraigned" him for a named offense, so `accusationAndAffidavit` is included.

## Analysis (claims 3 and 4 fail)

The block is incomplete, not the court wrong on the law of its day.
`policeMayApproach` has no input for representation by counsel. Its only bar
before 26 May 2009 is *Michigan v. Jackson* (a request to the magistrate).
*Upton* applied a second bar, from *Holloway v. State*, 780 S.W.2d 787 (Tex.
Crim. App. 1989): once an attorney-client relationship exists after the right
attaches, police may initiate only through counsel. On these facts the block
answers that police may approach.

The extension of attachment to the uncharged capital murder was later
displaced by *Texas v. Cobb*, 532 U.S. 162 (2001); the block does not reach that
question.

Not legal advice.
