# Ex parte White

- Court: Court of Criminal Appeals of Texas
- Docket: AP-75,308 and AP-75,309 (211 S.W.3d 316)
- Decided: 10 January 2007
- CourtListener cluster: 2939532
- Blocks: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

A jury convicted White of one count of indecency with a child by contact and
two counts of aggravated sexual assault of a child under 14. The judgments put
the offenses on 6 January 2001 and 1 June 2001. An enhancement paragraph
alleged a 1994 Delaware conviction for unlawful sexual contact in the second
degree; the sentence had been partly suspended and never revoked. The jury
found the allegation true and White received life on each count. On habeas he
argued that the Delaware conviction was not final and could not be used, and
that counsel was ineffective.

## What the court decided

Relief denied. The Delaware offense has elements substantially similar to
indecency with a child, so White had been "previously convicted" of a
(c)(2)(B) offense, and finality was not required (§ 12.42(g)). The court's
account of the trial:

> "a finding that mandated a life sentence on each of the charged offenses."

Result checked:

1. Life under § 12.42(c)(2) on the indecency by contact count (and so on "each
   of the charged offenses").

## Analysis

**Recorded as disputed: the text in force in 2001 does not give a mandatory life
sentence on the indecency count.** Section 12.42(c)(2) asks both that the offense
on trial be listed in (A) and that the previous one be listed in (B). S.B. 46
(75th Leg., 1997), which created (c)(2), listed in (A)(i) only "Section 22.021
or 22.011". Section 21.11(a)(1) was added to (A)(i) by H.B. 8 (80th Leg.),
effective 1 September 2007, after both offense dates and after this decision.
Both enrolled bills were read (`data/raw/session-laws/75R/SB00046F.htm`,
`80R/HB00008F.htm`). Section 21.11 appears in the 1997 text in (B)(ii), the
list of *previous* offenses, which is the list the opinion discusses.

On these facts the dated rule gives a first degree punishment on the indecency
count (§ 12.42(b), one previous felony), not mandatory life. The two
aggravated sexual assault counts are within (A)(i) and the text does give life
there, taking the court's similarity holding as given.

What limits the finding:

- Neither side raised whether § 21.11(a)(1) was on the (A) list in 2001. The
  court did not decide it; the quoted words are its account of the effect of
  the jury's finding.
- The opinion does not say which counts the two writ numbers attack.
- The indictment had a second enhancement paragraph that the opinion does not
  describe. If it alleged a second felony in sequence, § 12.42(d) would allow
  life or 25 to 99 years on the indecency count, still not mandatory life.
- This is worth checking against the judgment and the direct appeal (*White v.
  State*, No. 2-02-143-CR) before anyone relies on it.

## Formalization notes

- Governing date: the earlier offense date, 6 January 2001; 1 June 2001 gives
  the same answer. The opinion does not say which date is which count.
- `grade := .second`: § 21.11(d), indecency by contact.
- `c2AListedSince := date 2007 9 1` is the statutory listing date of
  § 21.11(a)(1), as the field's docstring asks.
- `c2B := true` takes the court's substantial-similarity holding as given. No
  block computes similarity of another state's offense, so that holding (the
  main one) is not tested. `c2BListedSince := date 1997 9 1`: (B)(v).
- The Delaware conviction is the one previous felony (`kind := .other`,
  § 12.41(1)); no unnamed second prior is assumed.
