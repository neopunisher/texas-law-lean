# Daniel v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 65357
- Decided: 15 February 1984 (668 S.W.2d 390; Onion, P.J.)
- CourtListener cluster: 2388790
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

The appellant made a written confession to a shooting on 4 March 1979, in
custody, after full *Miranda* and art. 15.17 warnings. The face of the statement
did not show that he had been warned as art. 38.22 requires. He was then
released on bail. On 19 March he came to the police station with his father,
was warned again, and signed a second, fuller typed confession, which also did
not show the warnings on its face; he stayed free on bond afterwards.

## What the court decided

Affirmed. The first confession should not have been admitted (harmless, the same
facts being properly proved). The second was properly admitted because he was
not in custody.

> "Since the appellant was not in custody when he made the second confession,
> its admission is not controlled by the provisions of Article 38.22"

## Formalization notes

- `showsWarnings := false` on both: the opinion says the confessions did not
  satisfy the face-of-the-statement requirement.
- First confession `formallyArrested := true`; second `custody := {}` (free on
  bail, came in himself). That he was out on bail is the fact; that this is not
  custody is computed.
- Signed, in a language he understood; `showsWaiver` is left true (not
  complained of).
- Harmless error is not modelled.

Not legal advice.
