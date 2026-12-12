# Ex parte Miles

- Court: Court of Criminal Appeals of Texas
- Docket: AP-76,488 and AP-76,489
- Decided: 15 February 2012
- CourtListener cluster: 2947079
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Miles was convicted of murder and attempted murder (40 and 20 years); affirmed
2 July 1997. His first art. 11.07 applications, filed 13 October 2005, raised a
Brady claim and were denied on 4 April 2007. A records request made for him,
received by the Dallas police on 27 March 2007, later produced two police
reports naming other suspects that had not been disclosed. A witness then
recanted his identification, a fingerprint was identified, and on 27 July 2010
the State's gunshot-residue analyst said she would testify differently today.
On 18 September 2009 he filed these applications: (1) Brady (the reports), (2)
unreliable gunshot-residue testimony, (3) actual innocence.

## What the court decided

No § 4 bar on any of the three, under § 4(a)(1): "because Applicant's actual
innocence claim fulfills the requirements of Section 4(a)(1), it is not
procedurally barred. For the same reasons" the Brady and gunshot-residue claims
also meet it. Relief granted on actual innocence.

Results checked:

1. Brady ground: not barred, open on the merits.
2. Gunshot-residue ground: not barred.
3. Actual-innocence ground: not barred, open on the merits.

## Formalization notes

- The new-fact dates entered are when the evidence came to light: 27 March 2007
  for the police reports (the day the request that produced them was received;
  they arrived later) and 27 July 2010 for the analyst's affidavit. That these
  could not have been found sooner with reasonable diligence is the court's
  finding of fact, taken as given. What the claims test is the rest of § 4(a):
  that the 2005 applications count, and that the comparison is with their
  filing day (13 October 2005), not their denial (4 April 2007). The 27 March
  2007 date falls between the two.
- `presentedBefore := false`: the 2005 Brady claim was about other evidence; the
  court calls this one new.
- For the innocence ground the earliest of the new facts is used.
- The gunshot-residue ground is claimed only on the bar. Art. 11.073 did not
  yet exist, and the opinion does not decide that ground on its own, so no
  choice of `ground` is tested.
- Innocence exception (§ 4(a)(2)) not relied on, so not entered.
- The two cause numbers are alike for § 4; one application is formalized.
- Not legal advice.
