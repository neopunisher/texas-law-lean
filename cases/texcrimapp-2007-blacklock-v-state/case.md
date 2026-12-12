# Blacklock v. State

- Court: Court of Criminal Appeals of Texas, Nos. PD-1639-06 and PD-1640-06, delivered 26 September 2007, 235 S.W.3d 231 (unanimous)
- CourtListener cluster and opinion id: 1441646
- Block: `TxLaw.Rules.CR.DnaTesting`

## Facts

From the opinion. The appellant was convicted in 1995 of aggravated robbery and
aggravated sexual assault and received two stacked life sentences. The victim
knew him and identified him at trial. DNA testing of semen from vaginal smears
had been inconclusive on identity. In 2005 he moved to test that semen again,
and semen left on the victim's pants and panties, with improved techniques. The
convicting court and the court of appeals denied testing.

## What the court held (results checked)

1. Testing must be available: exculpatory results excluding him "would establish
   appellant's innocence", the material being the lone attacker's.
2. The victim's knowing him does not remove the issue of identity: that
   testimony "is irrelevant to whether appellant's motion for DNA testing makes
   his identity an issue".
3. Rejected: the court of appeals' view that identity was not an issue.

## Formalization notes

- Governing date: the motion's filing, in 2005. The opinion gives no day; 1 June
  2005 is used, and any day in 2005 picks `v2003`.
- `percentNotConvicted := 51`: the court held a preponderance shown and gave no
  figure.
- `existsAndTestable` and `chainOfCustody` are `true`: the court read the State
  to say the material was available, and neither was decided (the case was
  remanded).
- The semen on the pants and panties may not have been tested before; either
  way it qualifies, since improved techniques were alleged.
- `newerTechniqueMoreProbative := true` is the motion's allegation, which the
  court did not question.
- This case is why `identityIssue` asks whether exculpatory results would prove
  innocence: an earlier draft of the block let the victim's identification
  settle identity.

Not legal advice.
