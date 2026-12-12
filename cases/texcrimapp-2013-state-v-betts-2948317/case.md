# State v. Betts

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1221-12
- Decided: 17 April 2013
- CourtListener cluster: 2948317
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

On 27 April 2011 an animal control officer and police officers in Kerens went
into the backyard of a house owned by Betts's aunt and seized about thirteen of
his dogs, which he kept there with her permission and fed daily. The dogs were
about 70 yards from the street; the trial court found that officers saw from
the street that they appeared malnourished. There was no warrant, neither Betts
nor the aunt consented, and the trial court found no exigent circumstances.

## What the court decided

Affirmed suppression. Betts had standing to complain of the entry into the
backyard, which was curtilage. The officers could see the dogs from the street,
but that did not let them enter the yard and seize them; the State could not
raise community caretaking for the first time.

> "the fact that officers could see the dogs from afar does not mean that they
> were entitled to go onto the property and seize the dogs without a warrant, at
> least in the absence of some other exigency."

Results checked:

1. The evidence seized from the yard is excluded.

## Formalization notes

- Governing date: the seizure, 27 April 2011.
- `act := .homeSearch`: an entry into curtilage, which has the home's protection.
- `plainView := true`: the dogs were seen from the street, a place where the
  officers had a right to be, which is what the field asks ("Seen from a place
  the officer had a right to be"). The trial court found it and the Court of
  Criminal Appeals accepted the finding.
- `accusedOwnInterest := true`: the dogs were his, kept by permission in a yard
  he used daily.
- `consent`, `emergency` false as found.

## Analysis

The claim fails: the block says the seizure was justified. This looks like a
block error. `justified` for `.homeSearch` accepts `e.plainView` by itself, so
seeing contraband from the street justifies going into the home or curtilage to
take it. The court (quoting *Keehn v. State*, 279 S.W.3d 330, 335) requires
three things: a lawful vantage point, an incriminating character immediately
apparent, and a lawful right of access to the object; "Plain view, in the
absence of exigent circumstances, can never justify a search and seizure
without a warrant when law enforcement officials have no lawful right to access
an object." The block has only the first. The same clause for `.vehicleSearch`
and `.personSearch` does not ask about access either. The point is
constitutional case law applied through art. 38.23(a) ("in violation of any
provisions of the Constitution or laws"), not statute words.

## Block change since the analysis above (December 2026)

Plain view now opens a home or its curtilage only with a right of access
(`rightOfAccess`, false here). The claim holds.
