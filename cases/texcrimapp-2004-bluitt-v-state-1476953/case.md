# Bluitt v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 723-02
- Decided: 9 June 2004
- CourtListener cluster: 1476953
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

A jury convicted Bluitt of indecency with a child and assessed twenty years,
the maximum, and a $5,000 fine. At punishment the State offered evidence of
prior offenses: one final conviction (1998, assault on a family member), a
two-year misdemeanor probation and a four-year deferred adjudication (both 1998,
Colorado; nothing showed either was revoked or adjudicated), and a deferred
adjudication for sexual assault (1987, Dallas County) that he had discharged.
The judge did not tell the jury to find extraneous offenses beyond a reasonable
doubt. Bluitt's counsel had said he had no objection to the charge.

## What the court decided

1. Saying "no objection" is the same as not objecting: the complaint is not
   waived, but reverses only on egregious harm.
2. No reasonable-doubt instruction was owed for any of these priors, the
   deferred adjudications included. Judgment of the court of appeals reversed.

> "Thus, in all such cases no further proof of guilt is required."

## Formalization notes

- The opinion gives no offense or trial date. 1 January 2000 stands in for the
  trial (the court of appeals decided in 2002); no result turns on the day.
- "No objection" is no `Complaint` at all, as the block's `Complaint` docstring
  directs.
- `minimumPunishment := false`: the jury gave the maximum.
- `needsReasonableDoubtCharge`'s second argument is "convictedOrProbated", which
  the block glosses as "a final conviction or a probated or suspended sentence".
  It is `true` for the final conviction and the probation. It is `false` for the
  deferred adjudications: a deferred adjudication is not a conviction (guilt is
  not adjudicated) and no sentence is imposed, so none is probated or suspended.
  Setting it `true` because the court found them "judicially tested" would put
  the holding into the facts.
- Not modelled: the court of appeals' egregious-harm weighing (not reached).

## Finding: the block is narrower than the holding

The claim "no instruction owed for a deferred adjudication" **fails**: the block
gives `true`. *Bluitt* holds that any prior offense already subjected to
judicial testing, "regardless of whether the judicial proceeding concluded with
a final conviction", needs no further proof, and names deferred adjudication.
The block takes *Bluitt* for convictions and probation only.

The words of art. 37.07, § 3(a)(1) ask for proof beyond a reasonable doubt of an
extraneous crime "regardless of whether he has previously been charged with or
finally convicted of the crime or act", so the block's answer for deferred
adjudication is what the words say. But the block already departs from those
words, following *Bluitt*, for convictions. Suspected block error: the argument
of `needsReasonableDoubtCharge` (and its docstring) should cover deferred
adjudication as *Bluitt* does. The block was not edited.

## Stale marks

The checker marks every claim *stale*: the claims take no `Day`, and art. 37.07
was amended after the stand-in trial date. So the report counts no failure,
although the deferred-adjudication claim fails under today's text. The mark does
not explain that failure away: the 2001 amendment to § 3(a) (Acts 2001, ch. 585)
is not to the reasonable-doubt clause, which reads today as *Bluitt* quotes it.

Not legal advice.

## Update: block revised

The deferred-adjudication claim is now `#disputed`: art. 37.07, § 3(a)(1) asks for proof beyond a reasonable doubt 'regardless of whether he has previously been charged with or finally convicted of the crime or act'; a deferred adjudication is a charge without a final conviction. *Bluitt* holds otherwise, reading such a case as part of the criminal record. The block keeps the words; it follows *Bluitt* only for convictions and probated or suspended sentences.
