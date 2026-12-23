# Defects found in the Harris County Code

Found by reading the norm layer's recorded conflicts against the county text and the state text in this repo's
corpus (see `results/` and `TxLaw/Harris/Norms/`). Each item below was checked against the printed text.
The state text is the corpus snapshot of the Texas Legislative Council's HTML, so check current law before relying on one.
Re-checked item by item on 2026-12-22, trying to refute each one. On the points cited, sections 343.011, 343.022, 683.075
and 683.077 agree with the Legislative Council's own copies retrieved on 2026-11-27 (Health and Safety Code 343) and
2026-12-21 (Transportation Code 683).
The re-check corrected the service item (343.022(b)(1) joins its list with "or", so owner-only service is not itself a
conflict) and narrowed the antique auto item (the county separately exempts a special interest vehicle "of any age").
Chapters checked so far: 11 (nuisance abatement) and 28 (permits and regulated businesses, a sample).

## Confirmed

- **Chapter 11D Sec 6.4**: after a notice comes back undelivered, abatement is continued "not less than 10 days after the date of return". Transportation Code 683.075(d) says not earlier than the 11th day. Counted the ordinary way (Government Code 311.014) the county text allows day 10 and the state text does not. The gap is one day, and the county wording follows the 1993 bill on the older statute (73R H.B. 1279).
- **Chapter 11D Sec 2, "Antique auto"**: exempt only if made in 1925 or before or at least 35 years old. Transportation Code 683.077(b)(1) has said at least 25 years since 2001 (77R H.B. 495 changed it from 35). A collector's screened 25 to 34 year old car is exposed under the county text unless it also qualifies as a special interest vehicle, which the county exempts at any age if it is unmodified and preserved for its historic interest.
- **Chapter 11C Sec 6.1**: one 31-day clock for every notice. Health and Safety Code 343.022(c) requires the notice to say "10th business day", for both abating and requesting a hearing, when the person already had a notice about the premises. "Business day" appears nowhere in Chapter 11.
- **Chapter 11C Sec 2, rubbish clause (b)**: omits "or within 300 feet of a public street", which Health and Safety Code 343.011(c)(2) includes. The state prohibition still applies there on its own; the county's abatement procedure does not reach it.
- **Chapter 11C Sec 4.6**: serves only the owner. Health and Safety Code 343.022(b)(2) also requires notice to the person responsible for causing the nuisance, when that is someone other than the owner, lessee, occupant, agent or person in charge and can be identified.
- **Chapter 11C Secs 6.1(g) and 7.1**: the hearing request is due "before the 31st day after ... served" in one place and "within 31 days of receipt" in the other. Even when service and receipt fall on the same day, the last day is day 30 under one and day 31 under the other. The state rule is the first one (Health and Safety Code 343.022(c)(5)).
- **Chapter 11D Secs 5(f) and 8.1**: the hearing request is due within 10 days after service in one place and 10 days from receipt in the other. They differ when the notice is mailed. Transportation Code 683.075(b) counts from personal delivery or mailing.
- **Chapter 11C Sec 6.1(f)**: the repeat-offense fine reads "not less than $200 or more than or more than $1,000". Health and Safety Code 343.012(c) has "or more than" once.
- **Chapter 28A Secs 2.2 and 2.6**: a Class 1 Boarding Home renewal "shall be denied" for unpaid fines in Sec 2.2, but "may be denied" in Sec 2.6. Both allow for an approved payment plan.
- **Chapter 28D Secs 4.06 and 5.04**: the County Engineer "may issue" a junkyard renewal license in Sec 4.06 and "shall renew" it in Sec 5.04, each on condition that the license requirements are met.
