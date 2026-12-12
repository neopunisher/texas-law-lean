# Eads v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 14 May 1980
- CourtListener cluster: 2437696
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment`,
  `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Capital murder, plea of not guilty, death sought. The jury found guilt. At the
punishment stage it answered special issue 3 "yes" and left issues 1 and 2
unanswered. The judge accepted the verdict, refused a mistrial and set
punishment at life.

## What the court decided

Reversed and remanded. The verdict was incomplete, the judge could not supply
the answers, and a capital defendant cannot waive the jury; under art. 37.07
§ 3(c) he was entitled to a mistrial of the whole trial.

> "the appellant was entitled to a mistrial as to the entire trial"

## Formalization notes

- Governing date: the verdict. Not given (the trial preceded this 1980 appeal);
  1 January 1978 stands in. Any day before 1 September 2005 gives the same.
- The unanswered issues are treated as a jury that did not agree on punishment,
  as the court did in relying on § 3(c). `hungOnPunishment` takes only the day,
  so the test is of which remedy the dated text gives.
- `JuryChargeAndPunishment` says art. 37.07 § 2(b) does not govern capital cases;
  § 3(c) is applied here because this opinion applies it where art. 37.071 is
  silent.
- `CapitalSentencing` was looked at and not used: `g` and `sentenceOn` give the
  current text and the text from 1 September 1991, under which a missing answer
  means life; neither covers this trial.
- Art. 37.04's reading of the verdict and the harm argument are not modelled.
