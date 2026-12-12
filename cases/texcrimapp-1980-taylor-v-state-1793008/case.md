# Taylor v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 61443 · Decided: 19 September 1979; on rehearing 9 January 1980
- CourtListener cluster: 1793008
- Blocks: `TxLaw.Rules.CR.PleasAndWaivers`, `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Aggravated robbery, indicted 15 February 1977 with two prior felony convictions.
On 14 March 1978 the appellant pleaded guilty before the court. The judge asked
whether he knew the penalty "could be up to life imprisonment" and whether the
lowest was five years; the prosecutor answered that with two previous convictions
it would be automatic life; the judge asked whether the appellant understood all
about that. He stipulated that he was the person previously convicted and that the
second previous conviction was for an offense after the first had become final.
The court assessed life under Penal Code § 12.42(d).

## What the court held

On original submission the judgment was reversed: the court had not admonished on
the mandatory life sentence, and the prosecutor's words did not cure it. On the
State's motion for rehearing the reversal was set aside and the judgment affirmed:

> "On reconsideration we conclude that in this case the basic essentials of substantial compliance were present"

No attempt had been made to show that the appellant was unaware of the
consequences of his plea or misled or harmed.

Results checked:

1. The priors are in sequence.
2. Punishment on the two priors is life.
3. The admonishment substantially complied; the plea stands.
4. Rejected: the original panel's reversal.

## Formalization notes

- Art. 26.13 is read for the day of the plea; § 12.42 for the offense, whose date
  is not in the opinion (the indictment date is used as the latest possible).
- `delivery := .inaccurate`: the range was stated, but not as "life only". The
  judge's own words are used (5 years to life); adding the prosecutor's "automatic
  life", which the rehearing court treated as adopted by the judge, would only make
  the statement more accurate.
- The block reads substantial compliance for a misstated range as the sentence
  lying within both the true and the stated range (*Martinez*, 1998). With a
  mandatory life sentence and a stated range ending at life that test is always
  met, so the block agrees with the rehearing without needing the adoption theory
  the court relied on.
- `didNotKnow := false` follows the rehearing opinion. The original panel noted a
  sworn statement, attached to the motion to withdraw the plea, that the appellant
  did not understand the range; if that were taken as shown, with reliance, the
  block would give `reversible`.
- Priors' dates are not given; 1965 and 1970 stand for "second after the first
  became final".

## Analysis

The admonishment claims are computed by the dated art. 26.13 rules and agree with
the court on rehearing.

"Life" fails and is stale: the block's text of § 12.42(d) gives life or 25 to 99
years. The court applied the 1974 text, which fixed life; the range was added in
the 1980s (see *State v. Allen*). The block has no version before 1 September
1994, so this is not a finding.
