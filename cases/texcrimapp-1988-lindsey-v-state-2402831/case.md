# Lindsey v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 960-86
- Decided: 20 April 1988; rehearing 23 November 1988 (760 S.W.2d 649)
- CourtListener cluster: 2402831
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Aggravated rape (former Penal Code § 21.03) alleged committed 25 August 1981.
Indictments were returned on 3 January 1983 and 4 February 1983; the conviction
on the second was reversed. The appellant was indicted again on 23 May 1985.
The limitation period was three years when the offense was committed. Acts 1983,
ch. 85, made it five years for rape and aggravated rape from 1 September 1983,
except for prosecutions already barred on 31 August 1983. The State proved no
tolling.

## What the court held

Affirmed. The offense was not barred on 31 August 1983, so the 1983 extension
applied, and the 1985 indictment was within five years:

> "Consequently, the indictment here in question shows on its face that it was
> returned within the applicable period of limitation"

Results checked:

1. Three years on the date of the offense.
2. Not barred as of 31 August 1983.
3. The indictment of 23 May 1985 is within limitations on its face.

## Formalization notes

- Governing date: the offense, 25 August 1981.
- `kind := .other`: aggravated rape was repealed in 1983 and today's art. 12.01
  does not name it. It is not entered as aggravated sexual assault: the court
  held the two "conceptually and legally different".
- No tolling is entered: the court decided the question on the face of the
  indictment. (On the dates the opinion gives, the pendency of the earlier
  indictments would also have kept the 1985 one in time under art. 12.05(b),
  even with three years; the court did not use that.)

## Analysis

Claim 3 fails, as a stale claim: the five years came from a 1983 act adding
rape and aggravated rape to art. 12.01, which the 1985 Legislature effectively
repealed (Acts 1985, ch. 330). The block holds only today's article, which leaves the
offense to the three-year residual, and has no dated version or savings clause.
This is a gap in coverage, not a disagreement with the court. Claims 1 and 2
hold on the residual and art. 12.04 counting. Not legal advice.

## Block change since the analysis above (December 2026)

`CR.CriminalLimitations` now dates art. 12.01. `periodOn` gives three years on
25 August 1981 and, from 1 September 1983, five for a former sex offense
(`formerSexOffense`); `extended` carries the savings clause, and with these the
23 May 1985 indictment is timely, as the court held. The claims here still use
`periodOf` without `formerSexOffense`, so claim 3 still shows as stale and
failing.
