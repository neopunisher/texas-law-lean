# Nelson v. Krusen

- Court: Supreme Court of Texas
- Docket: C-1429
- Decided: 17 October 1984, on rehearing (678 S.W.2d 918)
- CourtListener cluster: 2437131
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty`

## Facts (from the opinion, summary judgment record)

Dr. Krusen examined Mrs. Nelson between April and June 1976 and told her she was
not a carrier of Duchenne muscular dystrophy. Their son Mark was born on 24
November 1976. A neurologist diagnosed the disease on 20 February 1980; the
opinion says the earlier signs could be discounted as ordinary toddler
clumsiness. The parents sued for wrongful birth (and, for Mark, wrongful life).
Insurance Code art. 5.82 § 4 ran two years from the tort or the completion of
treatment, with no discovery rule. The trial court granted summary judgment on
limitations and the court of appeals affirmed.

## What the court decided

As applied, § 4 violates the open courts provision; the parents' wrongful birth
claim is not barred by limitations. Texas has no cause of action for wrongful
life.

> "to the extent it purports to cut off an injured person's right to sue before the person has a reasonable opportunity to discover the wrong and bring suit."

Results checked:

1. The parents' wrongful birth claim is not barred by limitations (on this
   record).
2. Rejected: the court of appeals' holding that limitations bars it.

## Formalization notes

- Governing date: the diagnosis, 20 February 1980 (the filing date is not
  stated).
- `deadline`: 24 November 1978, two years after the birth. The other candidate,
  two years after the last examination in June 1976, is earlier and gives the
  same result.
- `filed`: not stated. Set to the day of the diagnosis, the earliest it could
  have been; any later day gives the same result while `delayReasonable` is
  unknown.
- `discoverable`: 20 February 1980, taking the non-movants' evidence as true, as
  the court did.
- `delayReasonable := none`: the court made no finding on whether suit after the
  diagnosis was filed within a reasonable time. The block therefore returns
  `none`, so claim 1 is stated as "the block does not say it is barred".
- The wrongful life holding is not computed by any block and is not claimed.
- Not legal advice.
