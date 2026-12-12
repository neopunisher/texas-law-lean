# Robinson v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 16 April 1969 (441 S.W.2d 855)
- CourtListener cluster: 2405953
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (*Miranda*, former art. 38.22, art. 38.23)

## Facts (from the opinion)

On 28 March 1966 four employees of appellant's employer, two of them off-duty
Dallas police officers working as security officers, spoke with appellant at a
company store about missing merchandise. He was told he did not have to talk to
them, was free to go, was not under arrest and could call a lawyer. He readily
admitted taking suits and offered to show them at his home. On the way he signed
a written consent to search, after being told there was no warrant and that he
need not consent. At home he handed over the suit. He was then arrested, and at
City Hall an officer wrote a memorandum of his oral confession. Trial began
21 February 1967.

## What the court held

The oral confession was admissible: appellant was not in custody, so *Miranda*
did not apply, and an oral confession leading to the fruits of the crime needs
no statutory warnings. The consent and the suit were properly admitted.
Judgment affirmed.

> "the undisputed evidence shows that appellant was not under arrest, “in
> custody” or “otherwise deprived of his freedom of action in any significant
> way” at the time of his oral confession."

Results checked:

1. Appellant was not in custody when he confessed.
2. The oral confession was admissible.
3. The suit handed over under the written consent was not to be excluded.

## Formalization notes

- Governing date: 28 March 1966.
- The confession tested is the one at the store, which the court treats as the
  oral confession. The City Hall memorandum is its written record; the opinion
  states no warnings for it and it is not tested as a custodial written
  statement.
- `listener := .peaceOfficer`, taking the off-duty officers as officers, so that
  *Miranda* turns on custody alone, as the court decided it.
- The evidence: `act := .homeSearch`, `consent := true`.

## A limit of the block this case shows

The court held *Miranda* applies to every trial begun after 13 June 1966,
although the confession was made before the decision. The block's
`mirandaViolated` tests the day of the **statement** (`date 1966 6 13 ≤ made`),
while its own docstring says "trials from 13 June 1966". For this statement the
block therefore never applies *Miranda*. The claims hold here because appellant
was not in custody; had he been, the block would wrongly pass the statement.

## Block change since the analysis above (December 2026)

`mirandaViolated` now also reaches a trial begun after 13 June 1966
(`trialBegan`, 21 February 1967). The results are unchanged.
