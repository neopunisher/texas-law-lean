# Mehta v. Mehta

- Court: Supreme Court of Texas
- Docket: 23-0507
- Date: 20 June 2025
- CourtListener cluster: 10614293

## Facts (from the opinion)

Hannah and Manish Mehta married in 2000; their triplets were born seven years
later. One child, A.M., is "medically fragile" and needs hours of daily
treatment; Hannah quit her job to be the children's primary caregiver.
Manish filed for divorce in 2019. In December 2021 the trial court signed the
final decree, ordering $2,760 a month child support and $2,000 a month
spousal maintenance for 36 months, concluding Hannah "is eligible for
maintenance under the provisions of Texas Family Code chapter 8". The Fort
Worth court of appeals reversed the maintenance award, holding there was no
legally sufficient evidence that Hannah "will lack sufficient property ... to
provide for [her] minimum reasonable needs" (703 S.W.3d 100).

## Holding

"We hold that the court of appeals erred in reversing the spousal-maintenance
award." The evidence was legally sufficient on the property prong, and "the
record contains sufficient evidence to satisfy Section 8.051(2)(C)". The
court reinstated the trial court's judgment. Manish did not challenge the
amount or duration (fn. 2), and the Court expressed no opinion on them.

## Formalization notes

- Block: `FA.SpousalMaintenance` (§ 8.051 eligibility).
- Governing date: the final decree (December 2021; day not given, the 1st is used).
- `lacksSufficientProperty` is an input to the block, and it is the fact the
  courts disagreed about. The block cannot test the sufficiency question
  itself. It tests only that, on the Supreme Court's findings, § 8.051 makes
  Hannah eligible under (2)(C).
- `married`: 2000 to December 2021, taken as 21 years (exact dates not given).
  It does not affect (2)(C).
- `custodianOfDisabledChild`: the Court found the evidence sufficient that she
  is "the custodian of a child of the marriage ... who requires substantial
  care and personal supervision because of a physical or mental disability".
- The court of appeals' result is claimed twice. On the Supreme Court's facts
  it should fail. On the court of appeals' own view of the property evidence
  it should hold, which shows that the disagreement is about the input fact,
  not the statute's logic.
- Duration (36 months against § 8.054) was not decided and is not claimed.
  `#rules` shows the block's limit (§ 8.054(b), while eligible) for reference.

## Analysis

All three claims come out as expected: the Supreme Court's result holds, and
the reversed court of appeals' result fails on the Supreme Court's facts. They
are marked stale only because H.B. 2070 (2023) amended § 8.054, one of the
block's primary sections, after the December 2021 decree. The claims use only
§ 8.051, which the checker does not report as amended, so the staleness does
not affect them.
