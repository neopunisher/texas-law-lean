# Rider v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 7 June 1978 (docket number not in the text held)
- CourtListener cluster: 2420067
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (arts. 36.14, 36.19)

## Facts (from the opinion)

Conviction for burglary of a building by remaining concealed with intent to
commit theft, 13 November 1975; thirteen years. Trial began 26 May 1976. The
paragraph of the charge applying the law to the facts asked for intent to
exercise control over the property and to deprive the owner, but not intent to
do so without the owner's effective consent. Rider objected in writing and was
overruled. The abstract paragraph defined theft in the words of the statute
before its 1975 amendment, and no objection was made to that. His defence was
that he was locked in by mistake and had no intent to steal.

## What the court held

Reversed and remanded: the court erred in overruling the objection, and on this
objection and this defence the error called for reversal. The use of the former
wording in the abstract definition was no error: the meaning was essentially the
same and there was no objection.

> "The court erred in overruling such objection."

Results checked: the written objection preserved the complaint; leaving an
element out of the application of the law was error; the unobjected former
wording of the definition presents nothing.

## Formalization notes

- The omitted matter is an element of the offense (the intended theft), so it is
  entered as `lawOfTheCase`.
- The objection is written and specific, as the opinion describes it; "before
  the charge was read" rests on its being called timely.
- Whether the omission harmed Rider is weighed by the court, and
  `reversal` gives no answer for a preserved error of this kind, so the reversal
  itself is not claimed. Entering the harm the court found into `s3619` would
  only restate the holding.
- The abstract definition: `abstractOnly := true`, `complaint := none`. It
  concerns that paragraph alone, not the omission.
- The burglary itself is not tested: the court decided nothing about its
  elements on the facts.
