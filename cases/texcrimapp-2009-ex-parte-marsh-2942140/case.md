# Ex parte Marsh

- Court: Court of Criminal Appeals of Texas
- Docket: AP-76,138 and AP-76,139
- Decided: 22 April 2009 (not designated for publication)
- CourtListener cluster: 2942140
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Marsh was convicted of aggravated robbery and attempted capital murder (causes
of 1986) and sentenced to 45 and 30 years. His art. 11.07 applications raised
four grounds: (1) credit for juvenile detention, 1 March to 23 May 1986; (2)
and (3) that TDCJ wrongly reclassified him as ineligible for mandatory
supervision and did not restore good time when supervision was revoked in 2005;
(4) that he was denied a jury in the juvenile certification proceeding.

## What the court decided

Ground 1 granted; grounds 2 and 3 denied on the merits; ground 4 dismissed.
"The trial judge found that this claim is procedurally barred from review under
Section 4 of Article 11.07 of the Texas Code of Criminal Procedure." The court
agreed.

Results checked:

1. Ground 1 (time credit) is open to a decision on the merits. **Disputed**,
   see below.
2. Grounds 2 and 3 (mandatory supervision, good time) are open to a decision on
   the merits.

## Formalization notes

- **Assumption.** The opinion does not describe an earlier application. § 4 can
  apply to ground 4 only if an earlier application challenging the convictions
  was decided on the merits, so one is entered (filed 1 January 2000, a
  placeholder). The claims for grounds 1 to 3 then test § 4 for time-credit and
  parole grounds in that later application (`laterAdministrationClaim`). *Ex
  parte Whiteside*, 12 S.W.3d 819 (2000), holds that such a later application is
  barred unless it meets an exception.
- Grounds 2 and 3 meet § 4(a)(1): their facts arose with the 2005 revocation,
  after the earlier application.
- **Disagreement on ground 1.** Its facts date from 1986, so on the assumption
  above Whiteside bars it, yet this unpublished opinion granted it. Either the
  earlier application did not challenge the convictions (and ground 4's dismissal
  rests on something else) or the court did not apply the bar. The opinion does
  not say which.
- Ground 4 is not claimed. With the earlier application inferred from its
  dismissal, claiming that it is barred would test nothing.
- The filing date of these applications is not given; 1 January 2008 is used
  (after the 2005 revocation, before decision).
- Ground 1 is entered as `sentenceAdministration` (the block's docstring puts
  time credit there), though it is credit for time before sentence.
- Exhaustion of time-credit claims (Gov't Code § 501.0081) is not modelled.
- Not legal advice.
