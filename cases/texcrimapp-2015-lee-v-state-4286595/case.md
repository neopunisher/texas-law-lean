# Lee v. State

- Court: Court of Appeals of Texas, Twelfth District (Tyler), memorandum opinion, not designated for publication (listed under the Court of Criminal Appeals in the sample)
- Docket: 12-15-00183-CR
- Decided: 12 November 2015
- CourtListener cluster: 4286595
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Two counts of aggravated assault on a public servant: bodily injury requiring
hospitalization and a deadly weapon, against public servants lawfully
discharging an official duty. The appellant moved to set aside the indictment
as barred by a two-year limitation, lost, and pleaded guilty.

## What the court held

Affirmed. Aggravated assault was not named in art. 12.01, so art. 12.03(d)
gave it the primary crime's period; the primary crime here was felony assault
(Penal Code § 22.01(b)(1)):

> "Because the primary crime of the aggravated assaults in this case is a
> felony, the limitation period for the aggravated assaults alleged in the
> indictment is three years."

Results checked:

1. Felony assault on a public servant: three years.
2. The aggravated assaults: three years.
3. Rejected: two years.

## Formalization notes

- Governing date: the offense dates are not in the opinion; the day of the
  decision, 12 November 2015, is used. The offense was earlier.
- Primary crime: `kind := .assault`, `grade := .third`.
- Aggravated assault on a public servant: `kind := .aggAssault`, `grade := .first`.

## Analysis

Claim 2 fails as a stale claim: art. 12.01(4)(I) now names aggravated assault
(five years), added after the decision. Claim 1, the court's reasoning about
the primary crime, holds. The block's `primaryOf` always takes the primary
crime of aggravated assault to be a Class A misdemeanor, not felony assault;
that has no effect now that (4)(I) names the offense, but a dated version of
the rule would have to follow this case (or *Fantich v. State*). Not legal
advice.

## Block change since the analysis above (December 2026)

The block now has dated texts and a field for the grade of the primary assault
(`assaultGrade`). `periodOn (date 2015 11 12)` with `assaultGrade := .third`
gives three years for the aggravated assault, as the court held; left at its
default the primary is still a Class A misdemeanor (two years). The claims here
use `periodOf` and were not changed, so claim 2 still shows as stale and
failing.
