# Empy v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 55957 · Decided: 20 September 1978
- Citation: 571 S.W.2d 526
- CourtListener cluster: 2443866
- Block: `TxLaw.Rules.CR.PleasAndWaivers` (art. 26.13)

## Facts (from the opinion)

Empy pleaded guilty without counsel to theft of more than $20 and less than
$200, a Class A misdemeanor, and was fined $300. On appeal he said the judgment
was void for want of counsel, and that he had not been admonished about the
consequences of his plea under art. 26.13.

## What the court held

Affirmed. Counsel need not be appointed when only a fine is assessed in a
misdemeanor case. The admonishment of art. 26.13 need not come before a
misdemeanor plea of guilty.

> "such admonishment need not precede the acceptance of a plea of guilty to a misdemeanor"

Result checked: the admonishment holding. No block computes the right to
appointed counsel (art. 26.04, *Argersinger*).

## Formalization notes

- The plea date is not given; 1 January 1976 is assumed. For a misdemeanor the
  block requires no admonishment on any day, so it does not change the result.
- `charge := .misdemeanor`: theft of $20 to $200 (1974 § 31.03(d)(3)).
- The court did not decide whether Empy was in fact admonished, and nothing
  about that is entered.
