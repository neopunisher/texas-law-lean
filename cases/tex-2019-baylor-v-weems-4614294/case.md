# Baylor Scott & White, Hillcrest Medical Center v. Weems

- Court: Supreme Court of Texas
- Docket: 17-0563
- Decided: 26 April 2019
- CourtListener cluster: 4614294
- Block: `TxLaw.Rules.CP.CommonClaims` (§§ 74.001(a)(13), 74.351)

## Facts (from the opinion)

Weems was indicted for aggravated assault of Bradshaw. He sued the Hospital for
intentional infliction of emotional distress (later also argued as fraud),
alleging that the nurse who examined Bradshaw had falsified Bradshaw's medical
record by describing a head injury as a gunshot wound, and that he was indicted
only because of that record. Weems was not the patient. The Hospital and the
nurse are health care providers. The record was made in the course of
Bradshaw's examination and treatment; hospital licensing and Medical Board
rules require accurate medical records. The Hospital answered with a general
denial and invoked chapter 74. Weems served no expert report at all. The trial
court dismissed with prejudice and awarded fees; the court of appeals reversed,
holding that claims of altered or fabricated records are not health care
liability claims.

## What the court decided

Reversed and rendered for the Hospital: the claim is a health care liability
claim (a claimed departure from standards of professional or administrative
services directly related to health care), and the failure to serve a report
requires dismissal with prejudice.

> "We hold
> that dismissal of the lawsuit is required because this falsified-medical-records claim is a health care
> liability claim subject to the Act’s expert-report requirements."

Results checked:

1. The claim is a health care liability claim.
2. With no report served, it is dismissed with fees.
3. Rejected: the court of appeals' result, that § 74.351 does not reach the claim.

## Formalization notes

- Governing date: the filing of the suit. The opinion gives neither the filing
  date nor the answer date. It applies the answer-based deadline (actions
  commenced on or after 1 September 2013), so 4 January 2016 (filed),
  1 February 2016 (answer) and 1 June 2017 (decision on the motion) stand in.
  Any dates after the 120th day give the same result.
- `duringPatientCare`: the record was made while Bradshaw was being treated.
  `professionalOrAdministrativeService`: the court found that licensing rules
  require hospitals and physicians to keep accurate records; this is taken as
  the fact the field asks for. `healthExpertNeeded` is left false, although the
  court also held an expert would be needed; the result does not depend on it.
- That Weems is a "claimant" without being the patient has no field: the block
  does not require the claimant to be the patient, which matches the holding.
- The court did not require bodily injury; `injuryOrDeath` is true on the
  emotional and reputational injury pleaded.
- Not modelled: the rebuttable presumption of *Loaisiga v. Cerda*.
