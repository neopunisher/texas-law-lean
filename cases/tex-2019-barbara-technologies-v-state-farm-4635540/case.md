# Barbara Technologies Corp. v. State Farm Lloyds

- Court: Supreme Court of Texas
- Docket: 17-0640
- Decided: 28 June 2019 (589 S.W.3d 806)
- CourtListener cluster: 4635540
- Block: `TxLaw.Rules.IN.InsurancePromptPayment`

## Facts (from the opinion)

A wind and hail storm damaged Barbara Tech's property on 31 March 2013. It
filed a claim on 17 October 2013. State Farm inspected about two weeks later
and on 4 November 2013 denied the claim: the damage, $3,153.57, was under the
$5,000 deductible. A second inspection on 4 March 2014 changed nothing. Barbara
Tech sued on 14 July 2014. State Farm invoked appraisal on 9 January 2015; the
appraisers agreed on $195,345.63 on 18 August 2015; State Farm received the
award on 19 August and paid $178,845.25 on 25 August 2015. State Farm had
neither accepted liability nor been adjudicated liable.

The trial court gave State Farm summary judgment; the court of appeals
affirmed.

## What the court decided

Reversed and remanded: neither side was entitled to summary judgment.

> "We hold that neither State Farm’s invocation of the policy’s appraisal
> process for resolution of a dispute as to the amount of loss, nor State
> Farm’s payment based on the appraisal amount, exempts State Farm from TPPCA
> damages as a matter of law."

Barbara Tech was also not entitled to damages as a matter of law, because State
Farm had not accepted liability or been adjudicated liable.

Results checked:

1. Payment came after the 60-day period of § 542.058(a).
2. § 542.060 damages turn on liability, which the record does not settle.
3. Rejected (State Farm): paying the appraisal award forecloses damages.
4. Rejected (Barbara Tech): payment past 60 days is enough by itself.

## Formalization notes

- Governing date: the claim was filed, 17 October 2013.
- `allItemsReceived`: not stated. 4 November 2013, the day of the denial, is the
  latest day it can sensibly be; any earlier day gives the same results.
- `acknowledged`, `itemsBelievedRequired := false`: not stated. The court
  records no remaining allegation that State Farm failed to request
  information, investigate or evaluate the claim, so § 542.055 is treated as
  met. No claim turns on it.
- `investigationBegun`: "about two weeks later", taken as 31 October 2013.
- `liableForClaim` is unsettled on this record, so both values are formalized.
  The block takes liability as an input: it cannot test the court's holding
  that paying an appraisal award does not itself establish liability. Claim 2
  and rejected result 4 test only that § 542.060 damages require liability.
- Claim 1 does not depend on liability. The court expressly did not decide
  whether § 542.058 damages need liability under § 542.060.
- Calendar: real weekdays, no holidays; none matters.
- Not modelled: appraisal, attorney's fees, § 541.

## Analysis

All four results are proved by the kernel and agree with the court. All are
marked stale because H.B. 1774 (2017) amended § 542.060 and added chapter 542A
after the claim was filed. The claim on § 542.058 rests only on the 60-day
period, which that act is not listed as amending.
