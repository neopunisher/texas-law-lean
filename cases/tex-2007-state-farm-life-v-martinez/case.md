# State Farm Life Insurance Co. v. Martinez

- Court: Supreme Court of Texas
- Docket: 05-0812
- Date: 9 February 2007
- CourtListener cluster: 894821
- Citation: 216 S.W.3d 799 (Tex. 2007)

## Facts (from the opinion)

Ed Martinez's $500,000 State Farm life policy named his ex-wife Linda as
beneficiary under their divorce agreement. On 1 August 2002 he asked to change
the beneficiary to his wife Toni; State Farm returned the request. Ed died on
25 August 2002. State Farm received three conflicting claims: Lisa (his
daughter) on 2 September, Linda on 5 September, and Toni on 10 September.
Toni sued on 20 November. On 22 November 2002 State Farm interpleaded
$506,061. Toni eventually got the proceeds (subject to a trust for Linda) and
sought prompt-payment penalties. The court of appeals awarded 18% penalty
interest for 274 days, up to the final judgment, plus fees.

## Holding

An interpleader does not make the prompt-payment statute inapplicable, but
penalties stop when the insurer interpleads in the face of rival claims.
"Here, the parties agree the prompt payment deadline was 60 days, and State
Farm's interpleader was filed 12 days later. ... the courts below erred in
awarding penalty interest and attorney's fees for more than those 12 days."
The court reversed and remanded.

## Formalization notes

- Block: `IN.InsurancePromptPayment` (§ 542.058).
- Governing date: receipt of the claims, September 2002 (the 1991 Act, later
  recodified as §§ 542.051–.061, then governed).
- `allItemsReceived`: not stated. Toni's claim on 10 September is used. The
  court's own arithmetic ("filed 12 days" after the 60-day deadline) implies
  about 11 September, and either date gives the same results.
- `lifeAdverseClaim := true`: State Farm had rival bona fide claims (Lisa's
  and Linda's) before the deadline. The court found the interpleader proper.
- `interpleaded`: 22 November 2002, with the full proceeds tendered.
- Calendar: real weekdays, less Veterans Day (11 November 2002).
- The court's result is "penalties for the 12 days" before interpleader,
  which the block's § 542.058 expresses as "not in compliance". The penalty
  amounts and the court of appeals' 274-day computation are not modelled. The
  reversed court of appeals result differs only in how long penalties run,
  which the block does not compute.

## Analysis

The first claim **fails under today's text, and it is stale**. Today's
§ 542.058(c) gives a life insurer that receives notice of an adverse, bona fide
claim 90 days to pay or to interplead and tender, and State Farm interpleaded
on day 73. The court applied the 1991 text, which had no such provision; the
parties agreed the deadline was 60 days. The checker attributes the
§ 542.058 change to S.B. 1812 (2009), which apparently codified the
interpleader rule this case announced and lengthened the period. A dated rule
for § 542.058 (before and after S.B. 1812) would let this claim be checked
against the 2002 text. The second claim (the 60-day period of (a) was missed)
holds.
