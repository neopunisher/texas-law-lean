# Ruth v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 16 May 1979 (opinion by Roberts, J.)
- CourtListener cluster: 2445079
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

In 1973 the appellant and his brother brought a shooting victim to a hospital.
Two uniformed, armed police officers came to the small waiting room where they
sat. One officer asked what happened. The appellant said he would rather not
say; the officer said he needed to find out what had happened to the boy. The
appellant then said that he had shot him, that it was an accident and that he
was hot tempered; he later demonstrated the shot for a doctor. The officer asked
where he got the gun; the appellant would say no more and wished to end the
interview, and the officer then said he would have to go downtown. No warnings
were given. The officer testified that he would not have let the appellant leave
without a statement, but that he did not suspect him until he stopped talking.

## What the court decided

Reversed and remanded. By the end the appellant was in custody, and admitting
his refusals to answer was error. Custody began when he said he had shot the
victim: that gave probable cause and focused the investigation on him.

> "After that time, the continued interrogation must be considered a custodial
> one."

His statements and refusals after that time were inadmissible under *Miranda*
and former art. 38.22. Those before it could be offered on retrial.

## Formalization notes

- The day of the questioning is not given beyond the year 1973; any day before
  29 August 1977 applies the same text (former art. 38.22, custody-triggered).
- `afterAdmission := { probableCauseManifested := true }`. He had admitted the
  shooting. `atPoliceStation := false` (a hospital). No officer had told him he
  could not leave when the question about the gun was asked: the "go downtown"
  remark came after. `gunsDrawnOrSurrounded := false`: the officers wore
  pistols, but none was drawn.
- The officer's unspoken intent to detain him has no field. The court weighed it,
  with the subjective belief of the appellant and the focus of the
  investigation (the pre-*Stansbury* factors).
- `afterwards` stands for the question about the gun and his answer to it. The
  refusal itself was also inadmissible as a comment on silence, which the block
  does not model.
- The court's custody conclusion is not put into any fact field.

## Analysis

**Two claims fail: a suspected block error.** `inCustody` says no once the
appellant had admitted the shooting, so neither former art. 38.22 nor *Miranda*
bars the later statement. Its
probable-cause prong is
`probableCauseManifested && atPoliceStation && !toldFreeToLeave`. The
four-situation formulation the docstring cites (*Dowthitt v. State*, 931 S.W.2d
244, 255, following *Shiflet v. State*, 732 S.W.2d 622, 629) reads "when there
is probable cause to arrest and law enforcement officers do not tell the suspect
that he is free to leave". It has no police-station condition; the block's own
docstring marks "(here: at the station)" as its addition. *Ruth* is a case of
custody from manifested probable cause at a hospital. Art. 38.22 states no test
of custody, so the question is one of case law, not of statute words.

Caveats: *Ruth* used factors (the officer's intent, focus) that the later
objective standard rejects, and *Dowthitt* also says the fourth situation does
not by itself always establish custody. A better proxy would drop the station
requirement, or ask for one further circumstance that a hospital waiting room
with two officers pressing for an answer can satisfy.

The first claim holds. Not legal advice.

## Block change since the analysis above (December 2026)

The station-house condition is gone. `otherRestraintSigns := true` records two
uniformed, armed officers in a small waiting room, one pressing for an answer
after appellant said he would rather not say. All claims hold.
