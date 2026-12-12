# Sax v. Votteler

- Court: Supreme Court of Texas
- Decided: 6 April 1983 (648 S.W.2d 661)
- CourtListener cluster: 2407818
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty`

## Facts (from the opinion)

The Saxes alleged that on 10 May 1976 Dr. Votteler removed one of their
daughter Lori Beth's fallopian tubes instead of her appendix. He treated her
until 5 August 1976, when she was eleven. Suit was filed on 20 February 1979.
Insurance Code art. 5.82 § 4 required suit within two years of the tort or the
completion of treatment, tolled for minors only if under six (until the eighth
birthday). The doctor obtained summary judgment on limitations.

## What the court decided

As applied to the minor's own cause of action, § 4 violates art. I § 13. The
parents' own claims (medical costs and lost earnings before eighteen) are
barred.

> "This statute effectively abolishes a minor’s right to bring a well-established common law cause of action without providing a reasonable alternative."

Results checked:

1. Lori Beth's own malpractice claim is not barred.
2. The parents' claims are barred.
3. Rejected: the court of appeals' holding that the daughter's claim is barred.

## Formalization notes

- Governing date: suit filed, 20 February 1979.
- `deadline`: 5 August 1978, two years after treatment ended (the latest start
  the statute allows).
- `source := .commonLaw`: the claim is medical negligence.
- `minorAtDeadline := true` for the daughter (thirteen in August 1978), false
  for the parents. The parents are assumed to be adults; the opinion bars their
  claims without discussing disability.
- `discoverable`: not stated. Set to the day of the operation, the least
  favourable choice for the plaintiffs. It does not affect the daughter's claim.
- The court weighed the statute's purpose against the right of redress
  (`abrogationViolates` returns `none` for a weighing), but its ground was that
  the child could not sue for herself when the period ran, which
  `limitationsBars` takes as a fact.
- Not legal advice.
