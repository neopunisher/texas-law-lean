# Ector County v. Stringer

- Court: Supreme Court of Texas
- Decided: 20 January 1993 (843 S.W.2d 477)
- CourtListener cluster: 2364492
- Block: `TxLaw.Rules.CP.CommonClaims` § 4 (CPRC § 38.001)

## Facts (from the opinion)

Constables Stringer and Hill sued Ector County in August 1989 for additional
salary for past years, plus expenses and attorney's fees. The trial court held
it had no jurisdiction to set a salary and rendered take-nothing judgments. The
court of appeals reversed and awarded past salary and fees under § 38.001(1).

## What the court held

A trial court may not set a constable's salary; the take-nothing judgments were
affirmed. On fees (footnote 6):

> "This issue is irrelevant because a party must be successful in the suit to
> recover attorney's fees."

Results checked:

1. No attorney's fees for the constables.
2. The same even against a payer § 38.001 names, because they lost.
3. (rejected) The court of appeals' fee award.

## Formalization notes

- `kind := .renderedServices` (§ 38.001(1), as the court of appeals applied it).
- `payer := .government`: a county is neither an individual nor a corporation
  in the block, so the block's answer is over-determined on these facts. Claim 2
  sets the payer to `.individual` to isolate the rule the court relied on
  (success is required).
- `presented` is a stand-in (1 July 1989); the opinion does not mention
  presentment, and the result does not depend on it.
