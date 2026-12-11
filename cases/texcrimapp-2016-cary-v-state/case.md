# Cary v. State

- Court: Texas Court of Criminal Appeals
- Docket: PD-1341-14
- Date: 14 December 2016
- CourtListener cluster: 5447648
- Citation: 505 S.W.3d 750 (Tex. Crim. App. 2016)

## Facts (from the opinion)

Stacy Cary was convicted of bribery, money laundering and organized criminal
activity on the State's theory that $150,000 she wired to political consultant
James Spencer between 4 January and 14 March 2008 was a bribe to Suzanne
Wooten to run against Judge Charles Sandoval of the 380th District Court of
Collin County. The Court of Criminal Appeals reversed and rendered acquittals
(insufficient evidence; the transfers were not shown to be other than
political contributions, which § 36.02(d) excepts).

## What the court said that the rules compute

Footnote: "During the relevant time period, the maximum contribution by an
individual in a judicial campaign in Collin County was $2,500. Tex. Elec.
Code § 253.155(b)."

The holding itself (bribery, the definition of "political contribution" in
§ 251.001) is not something the block computes.

## Formalization notes

- Block: `EL.JudicialContributionLimits` (§ 253.155(b) limit).
- Governing date: the contributions, 4 January–14 March 2008 (the first
  transfer is used as the `#date`).
- Office: district court (§ 253.151(4)); the judicial district is Collin County.
- Population is not in the opinion. Collin County had 491,675 people in the
  2000 census (the figure certified in 2008) and 782,341 in 2010; both fall in
  the $2,500 tier (250,000 to one million), so the choice does not matter.
- Only the § 253.155(b) individual limit is tested; the $150,000 was not
  found to be a contribution to Wooten's campaign, so no violation claim is made.

## Analysis

The claim holds under today's text but is marked stale: H.B. 3233 (2019)
amended § 253.155 after the 2008 contributions. That act added the law-firm
group rule (d-1) and other changes. As far as the opinion shows, the (b)(2)
tier of $2,500 for a district of 250,000 to one million people was the same in
2008, so a dated rule for the block should give the same answer here.
