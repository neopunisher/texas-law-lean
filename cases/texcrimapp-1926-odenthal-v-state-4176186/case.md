# Odenthal v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 24 March 1926 as listed (original opinion; reversed on rehearing)
- Reporter: 106 Tex. Crim. 1
- CourtListener cluster: 4176186
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23; then art. 727a, C.C.P. 1925)

## Facts (from the opinion)

In March 1925 peace officers saw appellant driving a car on a public road.
Their suspicions were aroused; they followed him a mile or two, stopped him and
told him they would like to look in his car. He made no reply. They opened the
back of the car, found bottles of whisky, and took him and the car into custody.
The record showed no information they had about him or the car beforehand. The
statutes excluding illegally obtained evidence and forbidding search without a
warrant took effect on 7 June 1925, after the search and before the trial in
October 1925.

The opinions conflict on the year: the original says "13th of March, 1923", and
a later passage says the search "took place in March, 1925" with the trial in
October "of the same year". 1925 is used.

## What the court decided

The original opinion affirmed: the search seemed authorized by state and federal
law, so it expressly did not decide whether the law at the time of trial governed.
On rehearing the court reversed: the officers had no probable cause, the rule in
force at trial governed admissibility, and the evidence should have been
excluded.

> "on mere suspicion, and without the semblance of right or authority"

## Formalization notes

- Governing date passed to `excludedOn`: the day of the search, 13 March 1925 (the
  13th from the original opinion), as the block's docstring asks. The court applied
  the rule in force at trial; 1 October 1925 stands in for the trial day.
- `consent := false`: silence when told the officers would like to look. The
  court found no consent and the State is not reported to have claimed one.
- No contraband was seen or smelled before the back was opened; the arrest came
  after the search.
- Probable cause is not a field of the block for a vehicle search. The court's
  contested question (suspicion or probable cause) is therefore not asked: the
  block excludes because none of its listed grounds is present. That agrees here,
  where the record showed suspicion only.
- `excludedOn` starts on 7 June 1925, by the day of the search or of the trial;
  before that, *Welchek v. State*, 93 Tex. Crim. 271, admitted such evidence. The
  claim holds because the trial came after.
- The rejected result is only the other side of the claim. The original opinion's
  ground (that the search was authorized) is not tested.
