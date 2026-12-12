# Ferrer v. Almanza

- Court: Supreme Court of Texas
- Docket: 21-0513
- Decided: 28 April 2023
- CourtListener cluster: 9395652
- Block: `TxLaw.Rules.CP.CivilLimitations` (Civ. Prac. & Rem. Code § 16.003(a))

## Facts (from the opinion)

Ferrer was a passenger injured in a collision with a car driven by Isabella
Almanza in February 2017. She sued in January 2019 but named Isabella's sister
as the driver. She amended to name Isabella in May 2019, "two years and three
months after the accident", and served her in July 2019. Isabella, a Texas
resident, attended college in Massachusetts for part of the period; Ferrer
claimed 225 days of absence tolled limitations under § 16.063.

## What the court held

§ 16.063 does not toll limitations for a defendant who remains subject to
personal jurisdiction and amenable to service; summary judgment for Isabella on
the two-year statute is affirmed.

> "Accordingly, Section 16.063 did not toll the running of
> the statute of limitations."

Results checked: the period is two years; the May 2019 amendment naming
Isabella came after its last day.

## Formalization notes

- Action `personalInjury`, no disability.
- Accrual: the day of the accident is not given. 28 February 2017, the latest
  day in the month and the one most favorable to Ferrer, is used. May 2019 is
  taken as 1 May, its earliest day.
- Not modelled: § 16.063 (the block cites it but has no field for the
  defendant's absence). The question the court decided, that § 16.063 did not
  toll, is therefore assumed by the block, not tested. Only the two-year
  computation is tested. Had tolling applied, 225 added days would have made the
  May 2019 amendment timely, which this block cannot express.
- Not legal advice.
