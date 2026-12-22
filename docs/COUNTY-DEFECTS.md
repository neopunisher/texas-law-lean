# Defects found in the Harris County Code

Found by reading the norm layer's recorded conflicts against the county text and the state text in this repo's
corpus (see `results/` and `TxLaw/Harris/Norms/`). Each item below was checked against the printed text.
The state text is the corpus snapshot of the Texas Legislative Council's HTML, so check current law before relying on one.
Chapters checked so far: 11 (nuisance abatement) and 28 (permits and regulated businesses, a sample).

## Confirmed

- **Chapter 11D Sec 6.4**: after a notice comes back undelivered, abatement is continued "not less than 10 days after the date of return". Transportation Code 683.075(d) says not earlier than the 11th day.
- **Chapter 11D Sec 2, "Antique auto"**: exempt only if made in 1925 or before or at least 35 years old. Transportation Code 683.077(b)(1) exempts an antique vehicle at least 25 years old, so a 25 to 34 year old collector car is exposed under the county text.
- **Chapter 11C Sec 6.1**: one 31-day clock for every notice. Health and Safety Code 343.022(c) gives 10 business days to a person who already had a notice, and "business day" appears nowhere in Chapter 11.
- **Chapter 11C Sec 2, rubbish clause (b)**: omits "or within 300 feet of a public street", which Health and Safety Code 343.011(c)(2) includes.
- **Chapter 11C Sec 4.6**: serves only the owner. Health and Safety Code 343.022(b) also requires notice to the lessee, occupant, agent and person in charge.
- **Chapter 11C Secs 6.1(g) and 7.1**: the hearing request is due "before the 31st day after ... served" in one place and "within 31 days of receipt" in the other.
- **Chapter 11D Secs 5(f) and 8.1**: the same split, 10 days after service against 10 days from receipt.
- **Chapter 11C Sec 6.1(f)**: the repeat-offense fine reads "not less than $200 or more than or more than $1,000".
- **Chapter 28A Secs 2.2 and 2.6**: a Class 1 Boarding Home renewal "shall be denied" for unpaid fines in Sec 2.2, but "may be denied" in Sec 2.6.
- **Chapter 28D Secs 4.06 and 5.04**: the County Engineer "may issue" a junkyard renewal license in Sec 4.06 and "shall renew" it in Sec 5.04.
