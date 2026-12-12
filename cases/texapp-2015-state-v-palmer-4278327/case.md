# State v. Palmer

- Court: Court of Appeals of Texas, Second District (Fort Worth)
- Docket: 02-14-00175-CR (PD-0880-15)
- Decided: 25 June 2015
- CourtListener cluster: 4278327
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01(d), (i))

The CourtListener document is the State's petition for discretionary review
(filed 17 July 2015, listed under court "tex"). The holding tested here is the
court of appeals opinion printed as Appendix A. What the Court of Criminal
Appeals did with the petition is not in the document.

## Facts (from the opinion)

The trial court signed an order suppressing evidence on 1 April 2014. On 7
April the State filed a notice of appeal signed by an assistant district
attorney; the district attorney's name appeared nowhere in it. On 5 May the
State filed an amended notice signed by the district attorney. On 13 May it
filed the district attorney's affidavit that he had authorized the first
notice.

## What the court held

The appeal was dismissed for want of jurisdiction: the first notice showed no
authorization, the amended notice was late, and the affidavit came too late to
cure it.

> "The State, therefore, had until April 21, 2014,"

(The sentence goes on to say this was the time to perfect the appeal; the
document is printed in two columns, so only this line is one run of text.)

## Formalization notes

- Claims test the deadline: the last day, the first notice inside it, the
  amended notice outside it.
- Not claimed: that the appeal fails for want of the district attorney's
  authority. Whether an affidavit filed after the deadline may prove that the
  authority was given in time is a rule of proof the block does not have.
  Choosing `signer := .assistantOnOwn` for the first notice would put the
  court's answer in the facts; `.expresslyAuthorized` (the affidavit believed)
  would make `mayAppeal` true. The block's notice has no field for when or how
  the authority is shown.

Not legal advice.
