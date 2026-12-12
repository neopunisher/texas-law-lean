# In re C.E.

- Court: Supreme Court of Texas (per curiam), No. 23-0180
- Decided: 1 March 2024
- CourtListener cluster: 9480586
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 5, Family Code § 161.001(b)(1)(E))

## Facts (from the opinion)

On 25 February 2021 a seven-week-old infant was hospitalized with a fractured
skull, a brain bleed and retinal hemorrhaging that took great force. Only the
parents had been alone with him, the mother was the primary caregiver, neither
explained the injuries, and the mother's accounts were inconsistent. She had a
history of mental illness and said that morning that she was "going into
crisis". In later visits witnesses saw her handle the injured child roughly and
refuse advice. A jury found grounds (D), (E) and (O) and § 161.003. The court of
appeals reversed all of them for legal insufficiency.

## What the court decided

Reversed and remanded. The jury could infer that the mother was the person whose
conduct endangered the child, which is enough under (E). It did not reach (D),
and left the mother's other issues to the court of appeals.

> "We conclude that this evidence, taken together, is legally
> sufficient to support the jury’s finding that Mother engaged in conduct
> that endangered the physical or emotional well-being of Carlo."

Results checked:

1. Ground (E) is established.

## Formalization notes

- Governing date: the suit followed the hospitalization; 1 March 2021 (filing)
  and 1 June 2022 (order) stand in.
- `acts` = one `abuseOrNeglect`: the injury the jury could infer she inflicted.
  That is the conduct the Court says endangered the child. The other points it
  lists (timing, sole caregivers, no explanation, severity, inconsistent
  statements) are proof that she caused that injury, not further acts, and the
  Court says mental illness alone is not endangerment.
- The judgment call: the rough handling at supervised visits could be entered as
  a second act. The Court lists it among investigators' "concerns" and does not
  call it endangering conduct, so it is not entered. With it the block gives
  (E), as the `example` in `Case.lean` shows. Please check this choice.
- No best-interest result: the Court remanded.
- Not legal advice.

## Analysis

The claim fails. The block requires at least two acts for (E)
(`CaseLaw.singleActEndangers`, assumed "no"). *C.E.* upheld (E) where the one
identified act was a single violent injury, with circumstantial evidence about
who did it and evidence that mental instability may have contributed. The Court
recites the "course of conduct" wording of *Boyd* and does not say that one act
is enough, so it does not settle the open question. But on a strict reading of
the facts the block's assumption gives the opposite of the judgment. Either the
assumption is too strict for a severe inflicted injury, or `acts` cannot express
what the Court weighed (mental instability contributing to a course of conduct,
later conduct). The block, not the court, seems to be off.

A related gap, not claimed: the Court did not address (D) once (E) was upheld,
and `appealsMustReview` returns `true` for a challenged (D) finding regardless of
whether (E) was already affirmed.

## Update (2026-12-11)

The claim is now `#disputed`; the computation is unchanged. "Engaged in conduct"
states no number of acts, and *C.E.* does not decide the open question: it rests
on the evidence "taken together", which includes the later rough handling and
speaks of a course of conduct. Whether that handling is a second act remains the
formalization choice noted above.
