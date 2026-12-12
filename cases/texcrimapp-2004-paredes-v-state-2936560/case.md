# Paredes v. State

- Court: Court of Criminal Appeals of Texas
- Docket: AP-74,293
- Decided: 14 January 2004 (129 S.W.3d 530)
- CourtListener cluster: 2936560
- Also in the sample as cluster 1466713 (the reporter text of the same opinion).
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14),
  `TxLaw.Rules.PE.CulpabilityAndParties` (§§ 7.01, 7.02)

## Facts (from the opinion)

Three people were killed at John Saenz's house on 17 September 2000, and
Paredes was charged with capital murder. His defense was that he was only
present after the killings. Appellant asked for accomplice-witness
instructions for four people:

- John Saenz, a co-defendant, whose statements came in through others. He did
  not testify.
- Priscilla Saenz, John's wife. John told her to leave before the victim
  arrived; she came home after the killings, learned the bodies were in the
  truck, and bought gas and cigarettes at John's request.
- Thomas Ayala, who arrived after the killings and helped dispose of the
  bodies.
- Julio Gonzalez, summoned to the house after the killings, who helped load
  the bodies, drove the truck and helped wash out the vehicles.

The last three testified.

## What the court decided

No accomplice-witness instruction was owed for any of the four. The rule
reaches only accomplices who are witnesses (so not John). Ayala "assisted
after the fact" and was not an accomplice, and the same went for Priscilla and
Gonzalez. As to § 7.02(b):

> "There is no evidence that the three conspired or attempted to carry out the
> murders."

Affirmed.

Results checked:

1. No accomplice instruction for John, Priscilla, Ayala or Gonzalez.
2. Helping only afterward does not make a party (§ 7.01(a)).
3. § 7.02(b) does not reach the three.

## Formalization notes

- Governing date: the killings, 17 September 2000.
- `chargedSameOrLesser` for the three witnesses is `false`: the opinion does not
  say any was charged. The court's "not susceptible to prosecution" is its
  conclusion and is not entered. `affirmativeAct` and `sharedIntent` are
  `false`: nothing shows any of them did something before or during the
  killings or wanted them.
- John: `chargedSameOrLesser := true` (the opinion calls him a co-defendant).
  The result for him turns only on `testifiesAtTrial := false`.
- The § 7.02(b) facts assume, in appellant's favor, that each agreed to the
  disposal and that it was a felony. The decisive fact is timing: the murders
  came before the agreement, so they were not committed in an attempt to carry
  it out.
- The claims for Priscilla, Ayala and Gonzalez are weak tests: they turn on the
  act and intent fields being empty. The John claim tests a rule the block
  computes (no testimony, no instruction).
- Not modelled: the hearsay rulings on John's statements, the photographs and
  the other points of error.

## Analysis

All claims hold. The five `accompliceCharge` claims are marked stale only
because H.B. 2090 (2001) amended art. 38.22, one of the block's primary
sections. They rest on art. 38.14, which that act did not touch, so the
staleness is formal.
