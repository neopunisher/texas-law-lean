# Phillips v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1402-09
- Decided: 15 June 2011
- CourtListener cluster: 2944896
- Block: `TxLaw.Rules.CR.CriminalLimitations`

The sample's cluster 2944894 is the dissent in the same appeal and has no
separate case.

## Facts (from the opinion)

Twelve counts of sexual offenses against the appellant's daughter, then two to
four years old, alleged "on or about" dates from 30 September 1982 to
1 November 1983: aggravated sexual abuse, indecency with a child by contact and
by exposure, aggravated rape of a child, and aggravated sexual assault (count
12, the latest, 1 November 1983). The indictment was filed on 10 January 2007.
Limitations was three years until 1 September 1983; later acts made it five,
then ten, and in 1997 ten years from the victim's 18th birthday, none reviving
a prosecution already barred.

## What the court held

Reversed. Every count was barred by 1993, the 1997 statute could not revive
them, and the bar was not forfeited:

> "prosecution under the 2007 indictment charging appellant was absolutely
> barred by the statute of limitations in 1993."

Results checked:

1. The former offenses (not named in art. 12.01): three years.
2. A count of former aggravated rape of a child is barred.
3. Count 12, aggravated sexual assault of a child, is barred.
4. A count of indecency with a child is barred.

## Formalization notes

- Governing date: the latest count, 1 November 1983.
- The victim's age: the opinion says "two to four years old" across the dates
  alleged and gives no birth date. The counts dated 1 November 1983, the latest,
  are given 4; the count dated 31 August 1983 is given 3. Either is "younger than
  17" and a "child", so no result here turns on the choice.
- The former offenses are `kind := .other`. The last day used for them is
  31 August 1983, the day before the 1983 code change.
- Count 12 is `kind := .aggSexualAssault`, `childVictim := true`. Which date
  each indecency count alleged is not stated; 1 November 1983, the latest of
  any count, is used (if it is barred, earlier ones are).
- The court's later five- and ten-year extensions are not entered as periods:
  the claims read today's article through `periodOf`.

## Analysis

Claims 3 and 4 fail as stale claims. Today's art. 12.01(1)(B) and (E) give
these offenses no limitation (2007 amendment and earlier), and the block applies
that to 1983 conduct. It has no dated version of art. 12.01 and does not model
the savings clauses (an amendment does not revive a barred prosecution) on
which the case turns. A block gap, not a disagreement about the 1983 text. Not
legal advice.

## Block change since the analysis above (December 2026)

`CR.CriminalLimitations` now states the 1975 and 1983 texts of art. 12.01
(`periodOn`) and the savings clauses (`barredBefore`, `extended`). On the day of
each count `periodOn` gives three years for the former offense and for
indecency and five for count 12 (through its primary crime), and `timely` with
those periods is false on the dates entered, as the court held. The claims here
still use `periodOf`, so claims 3 and 4 still show as stale and failing.
