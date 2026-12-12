# Tucker v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 19 October 1977
- CourtListener cluster: 1794507
- Blocks: `TxLaw.Rules.Theft` (§ 31.09 aggregation), `TxLaw.Rules.CR.PleasAndWaivers` (art. 26.13)

## Facts (from the opinion)

The indictment alleged that Tucker took 40 sheets of plywood worth $150 from
Richard Mallett on 10 April 1976 and 47 sheets worth $176.25 on 17 April 1976, in
one scheme and continuing course of conduct, the aggregate being over $200 and
under $10,000. He pleaded guilty before the court on 25 October 1976 and got ten
years. The court had told him the range of punishment. He complained that it had
not warned him that if he persisted in the plea and the evidence showed guilt it
must find him guilty. He also attacked the indictment for not identifying the
sources or describing the scheme.

## What the court held

Affirmed. The warning complained of is not one art. 26.13 requires, and the
admonishment substantially complied. The indictment, read with § 31.09,
sufficiently alleged third degree felony theft.

> "We hold that the allegations in the indictment sufficiently allege the offense of third degree felony theft"

Results checked:

1. A plea on 25 October 1976 required the range and the "not binding"
   admonishments, not the warning complained of.
2. The range as given raises no error.
3. The two amounts aggregate to $326.25, over the $200 felony line of 1976.
4. Third degree felony under the text then in force (dated rule).

## Formalization notes

- Governing dates: the plea for art. 26.13; the first taking for the theft.
- The warning complained of is not an `Admonition` of the block, so it is tested
  by listing what was required (claim 1).
- The range was given (`delivery := .correct`), as the opinion recites.
- Sufficiency of the indictment (sources, scheme, "obtain" for "appropriate") is
  a pleading rule no block computes. The $200 line is written into claim 3 from
  the opinion; only the addition is the block's.

## Analysis

Claim 4 is not covered: the block has no version of § 31.03 before 1 September
2011. Under today's text $326.25 would be a Class B misdemeanor.

Not legal advice.
