# Quantum Plus v. Hospital Internists of Austin

- Court: Supreme Court of Texas
- Docket: 25-0579
- Date: 4 December 2026
- Author: Young, J.
- Opinion text: `data/raw/scotx/2026-12-04/txt/250579.txt`

## Facts (from the opinion)

Hospital Internists staffed hospitals for Quantum under a services agreement
effective 1 February 2015: three years, then one-year renewals; after the first
year either party could terminate without cause on 120 days' notice. A 2016
amendment removed the early-termination penalty. On 8 February 2018 Hospital
Internists gave notice and served through 8 June. It sued for breach of § 24
(interference with medical judgment) and § 8 (non-solicitation), tortious
interference and conspiracy. The jury gave $4,517,623 on § 24, lost profits
from about 8 June 2018 to 1 February 2019, and other sums. The trial court
rendered judgment on § 24 and conspiracy with all fees. The court of appeals
affirmed the lost profits and fees and replaced conspiracy with tortious
interference.

## What was decided

1. Lost profits after the notice period are not recoverable for breach of such
   a contract; § 24 fails for legally insufficient evidence of damages.
2. Guidance: a charge telling the jury that any direction or control of medical
   decisions is a violation is deficient.
3. The fee award and interest fall with the damages.
4. § 8 and tortious interference go back to the trial court.

## Formalization notes

- Blocks: `Precedent.LostProfits` (*Horizon Health*, *Signature*, and the rule
  of this case), `Precedent.CorporateControl` (*Bush*).
- The Court assumes only the *amount* (the expert's figure) and holds that the
  *fact* of future profits cannot be reasonably certain under such a clause.
  `factCertain := true` is not the Court's assumption: it stands for the best
  the other evidence could show, so that the result comes from the notice
  clause alone.
- Two claims are close to their inputs. `inAnyWay` is defined so that mere
  influence is a violation, which is the reading of the charge's words; and the
  fee claim asks whether any of three entries is `true`, two of them entered as
  `false` (no judgment on § 8; conspiracy carries no fees). The notice bar is
  this opinion's own rule, so the lost-profit claim applies it.
- The notice bar is applied only where notice was given under a mutual,
  penalty-free clause. The opinion's first paragraph states it for any contract
  so terminable; its reasoning speaks of provisions "that are invoked and notice
  periods that are followed". Where no one gave notice, it does not say from
  what day the period would run. The block leaves that case to the ordinary
  test.
- Contracts with a termination penalty, or terminable by one side only, are not
  decided.
- The interest awards falling with the damages, and the remand on § 8 and
  tortious interference (election of remedies, new trial), are not computed.
  The § 8 damages ran to 31 January 2019; under the holding the part after
  8 June 2018 would seem barred too, but the departure dates are not given and
  the Court leaves it open.
- The opinion calls the agreement one "between Quantum and St. David's" and
  then describes the Quantum–Hospital Internists terms. The renewal year ends on
  1 February 2019 in Part I and 31 January 2019 in Part III.
- Part V renders judgment "dismissing" the § 24 claim, though the ground, no
  legally sufficient evidence of damages, ordinarily yields a take-nothing
  judgment.
- *Pura-Flo* (both opinions) is not on disk.
- Governing date: the notice of termination.

Not legal advice.
