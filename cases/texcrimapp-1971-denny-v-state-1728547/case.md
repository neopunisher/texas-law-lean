# Denny v. State

- Court: Court of Criminal Appeals of Texas
- Date: 2 November 1971 (on rehearing; original opinion 23 June 1971), 473 S.W.2d 503, Nos. 43654, 43655
- CourtListener cluster: 1728547

## Facts

On the night of 25 April 1969 Austin officers followed a Volkswagen Karman Ghia
and saw that its license plate light was not burning. They stopped it. An officer
put his head in the window to talk to the passengers and smelled what he thought
was burned marihuana. A search of the car found loose marihuana and a marihuana
cigarette in a matchbox under the left front seat. Denny and Forfar were
passengers.

## What the court held

The unlit plate light gave the officers the right to stop the car: "Article
14.01, Section b, Vernon's Ann.C.C.P., provides that an officer may arrest for
any offense committed in his presence." The smell was enough: "The evidence was
sufficient for the trial court to conclude that there was probable cause for the
search." On rehearing the convictions were reversed for failure to charge on
circumstantial evidence. The holdings on the stop and search were not changed.

## Results checked

1. The officers could arrest (and so stop) for the unlit plate light, an offense
   committed in their view.
2. The stop did not make the evidence excludable.
3. The search of the car on the smell of marihuana did not make the evidence
   excludable.

## Formalization notes

- `offense := .classC`: the plate light offense under art. 6701d was a fine-only
  traffic offense. The grade does not change the result for an officer.
- `perceived := .theOffense`: the officers saw the light was out.
- Search: `sawOrSmelledContraband := true`, from the officer's testimony that he
  smelled burned marihuana. No warrant or consent is in the facts.
- The claim on art. 14.01 is made dated by asserting the arrest is after 28 August
  1967, the start of the text the block has; otherwise later amendments to other
  articles the block cites would mark it stale.
- The reversal on the jury charge is not checked: no block computes whether a
  circumstantial evidence charge was required under the law of 1971.

Not legal advice.
