# Ex parte Bodden

- Court: Court of Criminal Appeals of Texas
- Docket: WR-90,536-02
- Decided: 11 December 2024
- CourtListener cluster: 10302958
- Block: `TxLaw.Rules.PE.IdentityAndCardFraud`

## Facts (from the opinion)

On 5 March 2014 police searching Bodden's car found documents with personal
information of many people. The indictment listed, for named individuals
without their consent: names of 10, dates of birth of the same 10,
driver's license numbers of 4, financial account numbers of 10, social security
numbers of 8 and addresses of 12. Four account numbers, one social security
number and one address were not in the evidence. He pleaded guilty to the first
degree felony (50 or more items) and was later sentenced to 18 years.

## What the court decided

Name and date of birth together are one item. Properly counted the indictment
alleged 38 items (10 name and birth date, 4 license numbers, 6 account numbers,
7 social security numbers, 11 names with addresses). The offense is a second
degree felony; the judgment is reformed and remanded for punishment.

> "we conclude that the indicted
> offense is a second-degree felony on its face."

The Court also notes that correcting the name and birth date double count alone
leaves 44.

Results checked:

1. 38 items: second degree felony.
2. 44 items (before removing items not in evidence): second degree felony.
3. Not a first degree felony (the conviction).

## Formalization notes

- Governing date: the offense, 5 March 2014.
- **What is and is not tested.** The holding is mostly about counting: name and
  date of birth are one item (§ 32.51(a)(1)(A)). The block does not model the
  definition of an item; the counts 38 and 44 are the court's and are entered as
  facts. The claims test only the step from a count to a grade (§ 32.51(c)),
  and that (c-1) does not apply without its findings.
- (c-1) (elderly victim, Art. 62.102) is not at issue: both findings false.
- The presumption of intent (b-1) is not decided by the Court.
- Not legal advice.
