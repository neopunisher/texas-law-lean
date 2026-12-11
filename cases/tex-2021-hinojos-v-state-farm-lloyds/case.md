# Hinojos v. State Farm Lloyds

- Court: Supreme Court of Texas
- Docket: 19-0280
- Date: 19 March 2021
- CourtListener clusters: 4866177 (majority, Bland, J.) and 4866178 (dissent,
  Blacklock, J., joined by Guzman, J.)

## Facts (from the opinion)

After a 2013 wind and hail storm, Louis Hinojos reported a claim (about 3 June
2013). An adjuster inspected on 12 June, nine days after the report, and
valued the damage at $755.02, below the deductible. On 20 June State Farm said
it owed nothing. After a second inspection, State Farm's letter of 7 August
2013 agreed there was "covered damage" of $3,859.22 and enclosed $1,995.11.
Hinojos sued in February 2014. About two years after the claim State Farm
invoked appraisal. The appraisers found $38,269.95 replacement cost and
$26,259.86 actual cash value. Within a week, "about two-and-a-half years
after Hinojos submitted his claim", State Farm paid an additional $22,974.75.
The trial court granted State Farm summary judgment on the Chapter 542 claim.
The El Paso court of appeals affirmed "because State Farm made a reasonable
payment on Hinojos's claim within the sixty-day statutory limit".

## Holding

"[P]ayment of an appraisal award does not absolve the insurer of statutory
liability when an insurer accepts a claim but pays only part of the amount it
owes within the statutory deadline. Because the insurer in this case did not
pay the amount that 'must be paid' on the claim before the statutory deadline,
it was not entitled to summary judgment." The court reversed and remanded.
The court left open whether § 542.057(a) or § 542.058(a) was the deadline
missed (fn. 19), so both are claimed.

## Formalization notes

- Block: `IN.InsurancePromptPayment` (§§ 542.057, 542.058).
- Governing date: the claim was reported, about 3 June 2013 (nine days before
  the 12 June inspection).
- The block models a claim as paid on one day and has no amounts. "Paid" is
  therefore the day the amount owed was paid in full: the post-appraisal
  payment. Its exact date is not given; 1 December 2015 is used (about two and
  a half years after the claim), and any date after mid-August 2013 gives the
  same result. The Court's holding ("did not pay the amount that must be
  paid") is what justifies this choice.
- `decision`/`accepted`: the 7 August 2013 letter accepting the claim in part.
  `allItemsReceived` is not stated; 7 August 2013 at the latest is assumed.
- The court of appeals' result is claimed on the Supreme Court's facts (it
  should fail) and on its own view that the partial payment counts (it should
  hold). The disagreement is over what counts as "payment of the claim", an
  input to the block, not over the deadlines.
- § 542.055 and § 542.056 compliance, penalty interest, and § 542A (2017) are
  not claimed.

## Analysis

All four claims come out as expected, but all are marked stale: H.B. 1774
(2017) amended § 542.060 and added chapter 542A after the 2013 claim. That act
changed the interest computation and procedure for weather claims. The claims
here use only §§ 542.057–.058, which the checker does not list as amended
since 2013, so the staleness does not affect them.
