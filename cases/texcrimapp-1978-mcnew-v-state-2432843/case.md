# McNew v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 56669 · Decided: 15 February 1978 (rehearing denied 23 December 1980)
- Citation: 608 S.W.2d 166
- CourtListener cluster: 2432843
- Block: `TxLaw.Rules.Theft` (Penal Code § 31.03(e))

## Facts (from the opinion)

McNew pleaded guilty on 20 May 1976 to theft of one head of cattle. The court
deferred adjudication and placed him on probation for five years; on a motion
to revoke it adjudicated him guilty and assessed ten years' confinement.

## What the court held

Affirmed. On the sixth ground (ten years for one head of cattle as an abuse of
discretion and cruel and unusual punishment) the court held that the offense is
a third degree felony, punishable by two to ten years, and that a sentence
within the limits is permissible.

> "provides that the offense of theft of one or more head of cattle is a third degree felony"

Results checked: third degree felony; ten years is within the range.

The other grounds (Pearce, the constitutionality of deferred adjudication,
admonishments on deferred adjudication, the two-hearing complaint, the
affidavit behind the information) are not things a block computes.

## Formalization notes

- The offense date is not given; the plea date, 20 May 1976, stands for it.
- The court applied the 1974 § 31.03(d)(4), under which theft of cattle was a
  third degree felony whatever its value. The theft block has no text before
  1 September 2011, so the claims read today's § 31.03(e)(5)(A) and are
  reported as stale. They show that today's words give the same grade on these
  facts, not that the block holds the 1974 text.
- `value` is not stated. Today's (e)(5)(A) asks only that the aggregate value be
  under $150,000, which one head of cattle in 1976 was. $500 is entered; a
  second claim at $149,999.99 shows the grade does not turn on the figure chosen.
- `singleTransaction := true`: one head can be stolen only once.
- The fine limit the court recited ($5,000) is not claimed: `maxFine` is today's
  figure ($10,000) and no fine was assessed.
