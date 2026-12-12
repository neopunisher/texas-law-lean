# Ex parte Perry

Texas Court of Criminal Appeals. 483 S.W.3d 884, PD-1067-15, decided February 24, 2016.
Contested because it ordered dismissed, before trial, an indictment of a governor arising from a veto threat and a veto made in office, with concurrences and two dissents.

## Facts

From the lead opinion (CourtListener cluster 3180638).

- Governor James Richard "Rick" Perry was indicted in Travis County on two counts.
- Count II (June 10–14, 2013): by threatening to veto funding for the Public Integrity Unit of the Travis County District Attorney's Office unless District Attorney Rosemary Lehmberg resigned, he influenced or attempted to influence a public servant in the performance of her official duty (§ 36.03).
- Count I (on or about June 14, 2013): with intent to harm, he misused government property, the funds for that unit (§ 39.02(a)(2)). The State's bill of particulars identified the veto as the act of misuse.

## What the court held (results checked)

1. § 36.03(c) does not reach an office held by one person: a "governing body" is a unit "that consists of more than one individual".
2. "Official action" includes a member's threat to act as a member, whether or not the recipient sits on the same body.
3. The State's narrower reading, that both must be on the same body, was rejected.
4. Claim 4 states the premise the overbreadth question arises from: on the indictment's theory, Count II is within § 36.03(a)(1) with § 1.07(a)(9)(F). The court did not decide that theory.
5. "the portion of Penal Code § 36.03(a)(1) at issue here, as it incorporates § 1.07(a)(9)(F)", is unconstitutionally overbroad. The court of appeals is affirmed as to Count II.
6. "When the only act that is being prosecuted is a veto, then the prosecution itself violates separation of powers." Count I is dismissed (court of appeals reversed).

Parts III and IV (Count II) are the opinion of the court; so is Part II.B.3 of Count I's analysis. The rest of Part II was joined by fewer judges.

## Formalization notes

- `sought := .resignation` is what was demanded. Whether that is "a specific performance of his official duty" the court expressly did not decide ("Nor are we called upon to address the substantial question..."). The block counts it, as the indictment did (`s3603a1`'s `resignation` argument; open question `resignationDemand`). With `resignation := false`, the words would not reach Count II at all, and claim 4 would fail.
- `actorOnMultiMemberBody := false` is the observable fact behind the court's construction: the Governor's office is held by one person.
- `misusedGovernmentThing := true` is the State's allegation, never tried. `punishable3902a2` is false whatever it is, when the only act is the veto; that part of the claim tests only the recorded holding, which rests on the separation of powers under the Texas Constitution, not on any words of § 39.02.
- The § 36.03 holding is facial but partial. The block records the portion (`perryPortion`) rather than barring the section, so threats to commit crimes, to accuse, and the voter clause (a)(2) remain.
- **Open edges.** The holding names "a specific performance of his official duty". The same official threat aimed at "a specific exercise of his official power" is not named, and `punishable3603On` answers from the words. The second half of (F), "to cause a public servant to take or withhold action", was not before the court.
- **Not modelled.** Cognizability of as-applied claims on pretrial habeas; the sufficiency of the State's negation of the exception.

## Analysis

All claims follow. The one that depends on a choice is claim 4, through the undecided question about resignation demands. Not legal advice.
