# Harris v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 23 September 1970 (457 S.W.2d 903)
- CourtListener cluster: 1778128
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (former art. 38.22, *Miranda*, voluntariness)

## Facts (from the opinion)

Two women were found with their throats cut on 15 January 1967. Appellant was
arrested at the scene and at 4:45 a.m. a justice of the peace warned him under
art. 15.17 and *Miranda*; he said he understood and asked for nothing. On the
drive back from Houston officers started a conversation with him, after which
they went to the house and he pointed out in the knife rack the knife he said he
had used. At 10:25 a.m. a deputy gave the art. 38.22 warnings; appellant said he
did not want a lawyer, and a confession was typed. A second justice of the peace
warned him again, and he read and signed it before witnesses at about 1:29 p.m.
He had been fed, and there was no sign of abuse or impaired faculties.

## What the court held

The written confession was admissible and voluntary; the earlier oral confession
that led to the weapon had been admissible. Judgment affirmed.

> "Thus the requirements of the said Article 38.22 were met."

Of the earlier oral confession that led to the weapon:

> "it was shown to have been admissible"

Results checked:

1. The written confession was admissible.
2. The earlier oral confession leading to the knife was admissible.

## Formalization notes

- Governing date: 15 January 1967.
- `warnings`: from the magistrate at 4:45 a.m. (`fromMagistrate`); the four
  *Miranda* warnings are also set from "in accordance with ... Miranda".
- `writing.showsWarnings` and `showsWaiver` are taken as true: the opinion holds
  art. 38.22 met but does not describe the face of the paper. Claim 1 assumes it.
- Oral confession: `custody.formallyArrested`, `answeredAfterWarnings`;
  `factFoundTrue` (the knife was where he said), `factAlreadyKnown := false`
  (police did not know which knife).
- Witherspoon, the examining trial and the autopsy points are not tested.
