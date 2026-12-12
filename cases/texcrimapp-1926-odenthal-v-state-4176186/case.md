# Odenthal v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 24 March 1926 as listed (original opinion; reversed on rehearing)
- Reporter: 106 Tex. Crim. 1
- CourtListener cluster: 4176186
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23; then art. 727a, C.C.P. 1925)

## Facts (from the opinion)

On 13 March 1923 peace officers saw appellant driving a car on a public road.
Their suspicions were aroused; they followed him a mile or two, stopped him and
told him they would like to look in his car. He made no reply. They opened the
back of the car, found bottles of whisky, and took him and the car into custody.
The record showed no information they had about him or the car beforehand. The
statutes excluding illegally obtained evidence and forbidding search without a
warrant took effect on 7 June 1925, after the search and before the trial.

## What the court decided

The original opinion affirmed. On rehearing the court reversed: the officers had
no probable cause, the rule in force at trial governed admissibility, and the
evidence should have been excluded.

> "on mere suspicion, and without the semblance of right or authority"

## Formalization notes

- Governing date passed to `excludedOn`: the day of the search, 13 March 1923, as
  the block's docstring asks. The court applied the rule in force at trial.
- `consent := false`: silence when told the officers would like to look. The
  court found no consent and the State is not reported to have claimed one.
- No contraband was seen or smelled before the back was opened; the arrest came
  after the search.
- Probable cause is not a field of the block for a vehicle search. The court's
  contested question (suspicion or probable cause) is therefore not asked: the
  block excludes because none of its listed grounds is present. That agrees here,
  where the record showed suspicion only.
- **Block gap.** `excludedOn` has no first day. It answers `true` for this 1923
  search whenever tried, though before 7 June 1925 *Welchek v. State*, 93 Tex.
  Crim. 271, admitted such evidence (the opinion says so). The claim agrees with
  the court for a reason the block does not model (trial after the act took
  effect).

## Block change since the analysis above (December 2026)

`excludedOn` now starts on 7 June 1925, by the day of the search or of the trial.
`trialBegan` is a stand-in for a day after that, which the opinion says the trial
was. The claims hold.
