# Scott v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 30 October 1968 (434 S.W.2d 678)
- CourtListener cluster: 2400802
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (former art. 38.22)

## Facts (from the opinion)

Appellant was convicted of rape. He had made a written confession on 18 October
1966, in which he referred to having lost his billfold at the park where the
rape occurred. The day after, at the county jail, he told Texas Ranger Rundell
that he had lost some property at the scene. He went with the Ranger and a
deputy to the place, kicked grass off the billfold, picked it up, handed it
over and said it was his.

## What the court held

The oral statement that led to finding the billfold, and the billfold, were
admissible under former art. 38.22 § 1(e). Judgment affirmed.

> "the statement which led to the finding of the billfold at the scene, as well
> as the billfold, were admissible."

The court also held the written confession admissible, on a finding that the
warnings of arts. 38.22 and 15.17 were given.

Results checked:

1. Former art. 38.22 does not bar the oral statement (the found-true exception).
2. It is admissible although made in custody.

## Formalization notes

- Governing date: the oral statement, 19 October 1966 (former art. 38.22 of the
  1965 Code).
- `custody.formallyArrested := true`: he was held in the county jail after
  confessing.
- `prompt := .volunteered`: the opinion says he "advised" the Ranger and reports
  no question.
- `factAlreadyKnown := false`: the police had his own earlier word that the
  billfold was lost at the park, but did not know where it lay or that it was
  there until he led them to it. This is the judgment the result turns on.
- The written confession is not tested: the opinion says only that the statutory
  warnings were given, so any warning fields would just repeat the holding.
- The jury-instruction, lesser-offense and jury-selection points are not tested.
