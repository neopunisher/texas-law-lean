# Ancira v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 18 December 1974, on appellant's motion for rehearing (516 S.W.2d 924)
- CourtListener cluster: 2459352
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (*Miranda*, former art. 38.22, art. 38.23)

## Facts (from the opinion)

On 8 October 1972 a Lockhart officer, in uniform, armed, in a marked car, saw
appellant, whom he already believed on an informer's word to be selling heroin,
and asked him to ride around and talk. Appellant agreed. The officer said he had
information that appellant was selling heroin, and appellant shook his head that
he was. Asked whether he had any, he said he had some on him. The officer
stopped the car and, at his request, appellant handed it over. The ride lasted
ten to fifteen minutes; no warnings were given until after. The officer said he
would have let him go had he asked, but did not tell him so.

## What the court held

The statements and the surrender of the heroin resulted from custodial
interrogation and were inadmissible under *Miranda* and art. 38.22. Reversed.

> "appellant’s inculpatory statements and surrender of the contraband resulted
> from custodial interrogation. The failure to comply with Miranda v. Arizona,
> supra, and Art. 38.22, V.A.C.C.P., rendered same inadmissible."

Results checked:

1. This was custodial interrogation, so *Miranda* was violated.
2. His statements were inadmissible.
3. The surrendered heroin was inadmissible.

## Formalization notes

- Governing date: 8 October 1972.
- `probableCauseManifested := true`: the officer put his information to him and
  appellant at once assented. `atPoliceStation := false` (a police car), not
  restrained, not told he could not leave, no weapon drawn.
- Heroin: evidence from `questioning` whose only fault was the missing warnings
  (`onlyUnwarned := true`).

## Analysis: all three claims fail

**Custody (claims 1 and 2).** `inCustody` is false: of the four situations of
*Dowthitt v. State*, the block applies the fourth (probable cause made known,
nothing said about leaving) only at a police station. *Dowthitt* does not limit
it to a station, and the court here saw "little difference" between the station
and a police car with only the officer and the suspect. So the likely fault is
in the block's `atPoliceStation` condition, or at least its narrowness should be
recorded as a choice that decides this case. The other side: the court also
leaned on the "focus" of the investigation, a test later rejected (*Stansbury v.
California*, 1994), and *Dowthitt* asks in the end whether a reasonable person
would think himself restrained as if arrested. Under today's law the result is
arguable either way.

**The heroin (claim 3).** The block does not exclude it: `violation` treats a
*Miranda* failure alone as no illegality under art. 38.23 (*McDonald v. State*,
2026, as the block's docstring states it). The court in 1974 held the surrender
inadmissible. The rule is undated in the block; a case of 1972 is decided under
a 2026 holding.

## Block change since the analysis above (December 2026)

`atPoliceStation` no longer conditions custody. `otherRestraintSigns := true`
records the armed, uniformed officer alone with appellant in a patrol car. The
*Miranda*-only carve-out from art. 38.23 is now applied from 1997, so the 1972
surrender of the heroin is excluded. All three claims hold.
