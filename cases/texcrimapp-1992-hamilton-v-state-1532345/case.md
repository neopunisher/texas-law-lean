# Hamilton v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 6 May 1992
- CourtListener cluster: 1532345
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23),
  `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 14.01)

## Facts (from the opinion)

On 5 May 1986 Fort Worth officers, suspecting that a car might be stolen, saw
Hamilton driving on the wrong side of the road, stopped him, and cited him for
that and for having no licence or proof of insurance. Because he was nervous,
gave an incomplete address and could not be verified, one officer arrested him
on the traffic charges; a search incident to arrest found amphetamine. The facts
of the stop and arrest were undisputed. He asked for an art. 38.23 instruction
that the arrest was a pretext; it was refused. The court of appeals held the
refusal was reversible error.

## What the court held

Reversed; conviction affirmed. A generalized suspicion does not make a valid
traffic stop a pretext, and with no fact dispute there was nothing to instruct
the jury on.

> "Appellant was therefore not entitled to an instruction concerning pretext arrests under Article 38.23."

Results checked:

1. The stop was justified.
2. An officer could arrest without a warrant for the traffic offense in view.
3. The amphetamine was not excluded, with or without the motive Hamilton alleged.
4. So no art. 38.23 instruction was due.
5. Court of appeals (rejected): the instruction was required.

## Formalization notes

- Governing date: the day of the arrest, 5 May 1986; `excludedOn` and
  `instruction3823On` use it (before the 1987 good-faith exception).
- The traffic offense is a fine-only (Class C) offense seen by the officers.
- The alleged ulterior motive is put in as `flagrantMisconduct` ("was fishing")
  on the appellant's version, and the instruction is asked for with the matter
  contested. The block still gives none, because motive does not change whether
  the stop or arrest was a violation: that is the point tested. (The court noted
  the facts were in truth undisputed.)
- The search is "incident to lawful arrest" only so far as the arrest rule says
  the arrest was lawful; the field is computed from it, not entered.
- Art. I, § 9 pretext doctrine: the court did not decide it.
- The 25-year sentence under § 12.42(d) is a recital and is not claimed.
