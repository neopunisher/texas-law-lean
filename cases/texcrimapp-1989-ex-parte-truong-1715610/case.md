# Ex parte Tuan Van Truong

- Court: Court of Criminal Appeals of Texas (en banc), No. 70672
- Decided: 10 May 1989 (770 S.W.2d 810)
- CourtListener cluster: 1715610
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

On an art. 11.07 application, Truong complained that the jury at punishment was
charged on parole law under art. 37.07, § 4, which *Rose v. State* had held
unconstitutional under the Texas Constitution (separation of powers).

## What the court decided

The "Rose claim" cannot be raised by post-conviction habeas corpus, whether or
not it was presented on direct appeal: state constitutional error open to harm
analysis leaves the judgment voidable, not void. Application dismissed.

> "we hold that his \"Rose claim\" of error is not cognizable in a postconviction habeas corpus proceeding"

## Formalization notes

- Governing date: the application. Not given (after *Rose*, 1987); 1 January
  1988 stands in.
- `ground := .constitutional` (the complaint is that the charge was
  unconstitutional). `couldHaveAppealed := true`: a jury charge is in the trial
  record. The court's own reason (voidable, not void) is not a field and was not
  entered.
- A felony sentence in effect, not death, no appeal pending: the block defaults.
- The block reaches "not cognizable" by a different rule (*Townsend*, 2004:
  what could have been appealed is forfeited). With `couldHaveAppealed := false`
  it would say `merits`; Truong's rule does not turn on that.

## Analysis

- "Not cognizable" holds.
- **Fails:** the court ordered the application *dismissed*. The block's
  `Screen.dismisses` is false for `notCognizable` ("A ground that is not
  cognizable is denied"). Art. 11.07 does not say which order follows a
  non-cognizable claim; the block states a practice as a rule, and Truong did
  the other thing. The finding is about the label of the order, not about
  whether relief was available.

## Resolution (block review)

Recorded as `#disputed`: the article names no order. The block's docstring now says so.
