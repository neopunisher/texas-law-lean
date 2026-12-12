# Tony Gullo Motors I, L.P. v. Chapa

- Court: Supreme Court of Texas
- Docket: 04-0961 (212 S.W.3d 299)
- Decided: 22 December 2006
- CourtListener cluster: 2833630
- Blocks: `TxLaw.Rules.BC.DtpaDamagesAndNotice`,
  `TxLaw.Rules.CP.ExemplaryDamagesCap`,
  `TxLaw.Rules.BC.DtpaStateEnforcementPenalties`

## Facts (from the opinion)

Nury Chapa bought a Toyota Highlander for $30,207.38 and received the base
model instead of the Limited. The jury found breach of contract, fraud and
knowing DTPA violations; a difference in value of $7,213; mental anguish of
$21,639; exemplary damages of $250,000; and attorney's fees of $20,000. No
intentional DTPA finding was requested.

## What the court decided

Reversed and remanded. Only one recovery for one injury. Under the DTPA Chapa
could have economic damages, mental anguish and fees, with additional damages
capped at $21,639; the fraud exemplary award was capped at $200,000 and the
court of appeals' $125,000 was constitutionally excessive.

> "the DTPA caps those damages at $21,639 (three times Chapa’s economic loss of $7,213)"

> "while the fraud award is capped at $200,000."

It also wrote that "the attorney general could collect not more than $20,000 as
a civil penalty under the DTPA in a case like this."

Results checked:

1. DTPA actual damages: $7,213 plus $21,639 mental anguish.
2. DTPA additional damages capped at $21,639.
3. Fraud exemplary damages capped at $200,000.
4. State civil penalty under § 17.47(c) not more than $20,000.

## Formalization notes

- Governing date: the sale of a 2002 Highlander (the day is not stated;
  1 January 2002 stands in).
- DTPA findings: `economic := 7_213_00`, `mentalAnguish := 21_639_00`,
  `state := .knowing`.
- Fraud cap: economic $7,213, noneconomic $21,639, found by a jury. No item of
  § 41.008(c) is in the facts (`conduct := none`).
- § 17.47(c): one violation. The consumer's age is not stated, so only (c)(1)
  is claimed.
- Not modelled: the one-satisfaction rule, election of remedies, the federal
  constitutional limit on exemplary damages, segregation of attorney's fees.

## Analysis

Claims 1 and 3 hold.

**Claim 2 is disputed.** The block gives $14,426:
it reads "not more than three times the amount of economic damages" as a
ceiling on the total, so the additional damages on a knowing finding are at
most twice economic damages (`knowing_additional`). The court put the cap on
the additional damages themselves at three times economic damages, and said on
remand that the most Chapa could recover under the DTPA would be "additional
damages of $21,639 (three times her economic damages) plus attorney's fees", on
top of the economic and mental anguish damages. That is the reading the block
calls rejected (`maxAwardAdditive`): $50,491 in all against the block's $43,278.
The statute (b)(1) says the consumer may obtain "the amount of economic damages"
found and, on a knowing finding, mental anguish, and "the trier of fact may
award not more than three times the amount of economic damages". § 17.50(h),
which calls (b)(1) "a total of not more than three times actual damages",
supports the block. The court's sentences are brief, were not the point in
dispute (the appeal turned on the fraud award) and did not discuss (h). The
block now records the other reading as the open question
`multipleIsTotalOrAdditional`, citing this case. The claim is `#disputed`, and
reads the dated rule `additionalOn` (claim accrued 2002, so today's (b)(1)).

Claim 4 holds under the text then in force. § 17.47(c)(1) now says $10,000 per
violation; S.B. 2140 (Acts 2019, 86th Leg., ch. 237) struck "$20,000", and
keeps the old limit for an action the State filed before 1 September 2019
(`c1MaxOn`). The claim is dated by the decision day, 22 December 2006, since no
State action was filed.

The checker marks claims on §§ 17.50 and 41.008 stale because of later
amendments. The 2005 change to § 17.50 (H.B. 2018 § 11.102, in
`data/raw/session-laws/79R/HB02018F.htm`) amended only subsection (a), so
claim 2's disagreement is not explained by it.
