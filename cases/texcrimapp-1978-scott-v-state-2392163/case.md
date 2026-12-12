# Scott v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 19 April 1978 (564 S.W.2d 759)
- CourtListener cluster: 2392163
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (*Miranda*, former art. 38.22)

## Facts (from the opinion)

On 12 February 1976 Houston officers stopped appellant for a license check,
arrested his passenger, then arrested appellant on an open traffic warrant,
searched him and put him in the patrol car. A search of his car found a .38
pistol in the glove compartment. An officer then asked him whose it was, and he
said it was his. The record did not show that he had been warned. There was no
showing that he was excited or in the grip of a shocking event.

## What the court held

The answer was inadmissible: not res gestae of the offense or the arrest, not an
oral confession that led to evidence, and unwarned. Reversed and remanded.

> "since appellant’s statement did not lead to the discovery of any evidence
> conducing to establish guilt, it would be inadmissible as an oral confession
> under Art. 38.22"

Results checked:

1. Former art. 38.22 bars it (no found-true exception).
2. It violated *Miranda*.
3. It was inadmissible.
4. The State's res gestae theory does not save it.

## Formalization notes

- Governing date: 12 February 1976.
- `factAlreadyKnown := true`: the pistol was found before he was asked.
- `spontaneousAtOffenseOrArrest` is false in claim 3 on the stated facts (asked
  after arrest, search and placement in the car; no excitement). Claim 4 grants
  the State the premise and the answer is still barred, by *Miranda*.
