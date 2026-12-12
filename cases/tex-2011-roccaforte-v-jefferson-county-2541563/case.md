# Roccaforte v. Jefferson County

- Court: Supreme Court of Texas
- Docket: 09-0326
- Decided: 29 April 2011 (341 S.W.3d 919)
- CourtListener cluster: 2541563
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

CourtListener cluster 2829327 is a second copy of the same opinion; it is
covered here.

## Facts (from the opinion)

Roccaforte sued Jefferson County and a constable. He served the county judge
with the suit personally; he did not send the post-suit notice by certified or
registered mail that Local Government Code § 89.0041 calls for (due by the 30th
business day after filing). The County filed a plea to the jurisdiction. After a
jury trial on the claims against the constable, the trial court signed an order
granting the plea. Roccaforte took an interlocutory appeal; the trial court went
on to final judgment despite the stay. The court of appeals affirmed dismissal
(not for want of jurisdiction), modified to be without prejudice.

## What the court decided

Reversed and remanded. The trial court's judgment entered during the § 51.014(b)
stay was voidable, not void, and the error was waived. The post-suit notice
requirement is not jurisdictional, and notice that reached the officials by
another means sufficed.

> "Section 311.034 applies to prerequisites to suit, not notice requirements
> that can be satisfied only after suit is filed."

Results checked:

1. The order granting the County's plea was appealable under § 51.014(a)(8).
2. The appeal stayed all other proceedings (§ 51.014(b)).
3. The § 89.0041 notice is not jurisdictional.
4. Rejected: the County's reading that § 311.034 makes it jurisdictional.

## Formalization notes

- Filing and signing dates are not in the opinion. Stand-ins: filed 1 January
  2005, order signed 1 January 2008. § 89.0041 applied to the suit, so it was
  filed after that section took effect in 2003, which is what the (b) "all other
  proceedings" stay needs.
- `dueBeforeSuit := false`: the statute gives 30 business days after filing and
  the notice must state the cause number and filing date.
- Not modelled: voidness and waiver of the stay, substantial compliance with
  § 89.0041, the appeal being treated as one from the final judgment.
- Not legal advice.
