# Wang v. Whittenburg

- Court: Supreme Court of Texas, No. 25-0350
- Decided: 15 May 2026
- CourtListener cluster: 10861440
- Block: `TxLaw.Rules.CP.CommonClaims` § 4 (CPRC § 38.001(b)(8))

## Facts (from the opinion)

Descendants of the Whittenburgs ("Angela Kate") sued others ("John Burk") for
breaching settlement agreements about partitioning a ranch. The trial court
found a breach that caused $216,112 in extra fees in New Mexico litigation, but
rendered a take-nothing judgment because such fees were not damages; the court
of appeals affirmed. Angela Kate also sought fees for this suit under § 38.001.

## What the court held

The $216,112 is recoverable as contract damages, and Angela Kate, having
prevailed and recovered damages, is entitled to fees for this suit. The amount
was remanded.

> "Angela Kate is therefore entitled to her reasonable and necessary attorney’s
> fees incurred in this suit."

Results checked:

1. Fees are owed for this suit.
2. Without recovered damages they would not be (the rule the court applies).

## Formalization notes

- Whether prior-litigation fees are damages (the American Rule question) is not
  a block rule; `damages` takes the amount as found and held recoverable.
- `payer := .individual` (the defendants are family members; any trustee or
  entity among them is not separately discussed). Filing and presentment dates
  are not given; stand-ins (2022, 2021) are used and do not matter for an
  individual.
