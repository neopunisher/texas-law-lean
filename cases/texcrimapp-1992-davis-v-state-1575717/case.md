# Davis v. State

- Court: Court of Criminal Appeals of Texas (en banc), opinion on the State's motion for rehearing
- Docket: 200-91 (829 S.W.2d 218)
- Decided: 15 April 1992
- CourtListener cluster: 1575717
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23)

## Facts (from the opinion)

On 23 February 1990 Officer Bonasto answered a dispatch reporting three black
males selling narcotics in front of apartment eight. He found appellant with two
other men; they hurried toward a car. Appellant wore a trench coat on a
65-degree day. In a pat-down for weapons the officer felt a solid mass in the
coat pocket, reached in, found keys, papers and a matchbox, opened the matchbox
and found cocaine. Appellant pleaded guilty after his motion to suppress was
denied. The court of appeals affirmed.

## What the court decided

Reversed. The stop was justified; there were grounds to frisk for weapons;
opening the matchbox was not justified, so the cocaine was inadmissible.

> "Although there were adequate grounds to search appellant for weapons, the
> scope of the search conducted by Officer Bonasto clearly exceeded any
> justification that he might have had to search for weapons for his
> protection"

## Formalization notes

- Governing date: the search, 23 February 1990.
- The stop is `act := .stop` with `specificFacts` (the dispatch and what the
  officer saw).
- The frisk and the matchbox are both `act := .personSearch`; the block has no
  separate act for a protective frisk. The matchbox facts are only what was
  observable: no warrant, consent or arrest, and nothing in plain view.
- The State's argument that the officer's experience gave probable cause
  (he had seen narcotics hidden in matchboxes) has no field. The block cannot
  accept it, so the third claim does not test that part of the holding.
- The holding rests on article I, § 9 and the Fourth Amendment; art. 38.23 is
  how the block states the exclusion.

## Analysis

The second claim fails, and the block is the thing that is off.
`justified` for `.personSearch` is `warrant || consent ||
incidentToLawfulArrest || sawOrSmelledContraband || plainView`. There is no
ground for a protective frisk for weapons on specific facts (*Terry v. Ohio*),
so every warrantless frisk short of those is computed as a violation, and
evidence from a lawful frisk would be computed as excluded. Art. 38.23(a) keeps
out evidence obtained "in violation of any provisions of the Constitution or
laws"; a lawful Terry frisk violates neither, and this opinion says there were
grounds for one. The block needs a frisk ground (specific facts that the person
is armed and dangerous), limited to a search for weapons. Not marked
`#disputed`: the court is right here. The block was not edited.

Because of the same gap, the third claim would hold for any warrantless frisk;
it is a weak test of the scope holding.

## Block change since the analysis above (December 2026)

The block now has a protective frisk ground (`weaponsFrisk`), set for the
pat-down and not for opening the matchbox. All claims hold.
