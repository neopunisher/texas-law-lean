import TxLaw.Rules.Core

/-!
# Texas Constitution art. I §§ 14, 30 and art. V §§ 5, 11

Double jeopardy, the rights of crime victims, the jurisdiction of the Court of
Criminal Appeals, and the disqualification of judges. Written from the official
text as downloaded. The history notes read: § 14 "(Feb. 15, 1876.)"; § 30
"(Added Nov. 7, 1989.)"; § 5 last amended "Nov. 6, 2001"; § 11 "(Feb. 15, 1876.
Amended Aug. 11, 1891, and Nov. 6, 2001.)". §§ 5 and 11 carry a "TEMPORARY
TRANSITION PROVISION ... See Appendix, Note 3": Note 3(b)–(c) (a reenactment
does not revive an impliedly repealed provision; an amendment does not affect
vested rights) is modelled in `CN.CourtsAndJuries` (`note3_b`, `note3_c`) and
not repeated here. Only the current words are modelled. The official text of
§ 14 spells "offence".

**Modelled.**
* § 14: both clauses (twice in jeopardy; retrial after a verdict of not
  guilty), beside Code Crim. Proc. arts. 1.11, 27.05, 36.11, 36.31 and 37.14;
* § 30(a)–(e): each right, which need a request, the exception to presence, the
  Legislature's powers, who may enforce, what a defendant may not complain of,
  and standing, beside arts. 56A.051, 56A.053, 56A.054 and Tex. R. Evid. 614.
  The statutory bar and immunity of art. 56A.053 reach only the rights
  Subchapter B grants;
* § 5(a)–(c): final appellate jurisdiction, where a criminal appeal goes
  (with art. I § 11a), review on the court's own motion, and the writ powers,
  beside art. 4.03 and Tex. R. App. P. 67.1;
* § 11, every sentence: the three grounds, commissioning judges for the higher
  courts, trying a case when a district judge is disqualified, exchange of
  districts and the remedy for inferior courts, beside arts. 30.01, 30.02 and
  30.07, Gov't Code §§ 21.005, 22.005 and 22.105, Tex. R. Civ. P. 18b(a) and
  Tex. R. App. P. 41.1(a)–(c).

Court rules are not in the citation corpus, so they are not in `cites`.

**Left as findings.** What is the "same offence"; whether a person was "put in
jeopardy"; whether a court had jurisdiction; who is a "victim" (§ 30(c) leaves
that to the Legislature, and art. 56A.001(7) defines it only for ch. 56A);
whether testimony "would be materially affected"; whether a matter is a
"criminal law matter"; whether a writ is "necessary"; who is "learned in the
law", "proper" or "competent"; what a degree of relationship is (Gov't Code
ch. 573 computes it).

**Not modelled.** Collateral estoppel, multiple punishments, lesser included
offenses beyond art. 37.14, and the federal Double Jeopardy Clause; the case
law that can bar a new trial after an appeal (as for insufficient evidence) or
after a mistrial the State provoked, and the "manifest necessity" that decides
whether a mistrial was proper; the other
rights and duties of Code Crim. Proc. ch. 56A, and restitution procedure;
deadlines for petitions for discretionary review (art. 44.45, Tex. R. App. P.
68.2); the State's right of appeal (art. V § 26); recusal, as distinct from
disqualification, and the procedure for raising either (Tex. R. Civ. P. 18a,
Tex. R. App. P. 16); assignment of judges (`GV.AssignedJudges`); vacancies
(art. V § 28); earlier texts (before 1981 every criminal appeal went to the
Court of Criminal Appeals; before 1989 there was no § 30).

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CN.JeopardyVictimsAndAppellateCourts

/-! ## Art. I § 14: double jeopardy -/

/-- What the offense can be punished by, for "jeopardy of life or liberty". -/
inductive Exposure where
  | death | imprisonment | fineOrForfeitureOnly
  deriving DecidableEq, Repr

/-- "jeopardy of life or liberty". An offense punishable only by fine or
forfeiture puts neither at risk
(`CaseLaw.fineOnlyOutsideFirstClause`). Ex parte Kleinman (Tex. Crim. App.
2025) repeats in passing, while distinguishing it, that Ex parte Lewis, 219
S.W.3d 335, reads the clause this way; Kleinman did not decide it. -/
def Exposure.lifeOrLiberty : Exposure → Bool
  | .death | .imprisonment => true
  | .fineOrForfeitureOnly => false

/-- How the former prosecution ended. -/
inductive Ending where
  /-- A jury's "verdict of not guilty". -/
  | notGuiltyVerdict
  /-- The court itself found the defendant not guilty, or directed it. -/
  | courtAcquittal
  | conviction
  /-- A new trial or arrest of judgment the defendant obtained. -/
  | setAsideAtDefendantsRequest
  /-- Ended without verdict as the law allows, as when a jury that cannot agree
  is discharged (art. 36.31). -/
  | properlyTerminated
  /-- Ended without verdict and not as the law allows. -/
  | improperlyTerminated
  deriving DecidableEq, Repr

/-- The former prosecution, as § 14 asks about it. -/
structure Former where
  /-- "for the same offence". A finding. -/
  sameOffence : Bool := true
  exposure : Exposure := .imprisonment
  /-- "put in jeopardy". A finding: the text does not say when jeopardy begins. -/
  putInJeopardy : Bool := true
  /-- "in a court of competent jurisdiction" -/
  competentCourt : Bool := true
  ending : Ending
  deriving DecidableEq, Repr

/-- A verdict of not guilty. **A choice:** the court's own finding or directed
verdict of not guilty counts as a "verdict of not guilty"
(`CaseLaw.courtAcquittalIsAVerdict`). -/
def Ending.notGuilty (e : Ending) : Bool := e == .notGuiltyVerdict || e == .courtAcquittal

/-- § 14, first clause: "No person, for the same offence†, shall be twice put
in jeopardy of life or liberty". Is a second prosecution barred by it?
**Choices:** a trial ended as the law allows, or a conviction set aside at the
defendant's request, leaves the first jeopardy open, so trying again is not
"twice" (`CaseLaw.retrialAfterMistrialOrNewTrial`); and a court without
jurisdiction puts no one in jeopardy
(`CaseLaw.noJeopardyWithoutJurisdiction`). -/
def s14_twiceInJeopardy (f : Former) : Bool :=
  f.sameOffence && f.exposure.lifeOrLiberty && f.putInJeopardy && f.competentCourt
    && f.ending != .properlyTerminated && f.ending != .setAsideAtDefendantsRequest

/-- § 14, second clause: "nor shall a person be again put upon trial for the
same offence,† after a verdict of not guilty in a court of competent
jurisdiction." It does not ask what the punishment could be. -/
def s14_againAfterNotGuilty (f : Former) : Bool :=
  f.sameOffence && f.ending.notGuilty && f.competentCourt

/-- § 14: may the defendant not be tried again? Either clause suffices. -/
def s14_bars (f : Former) : Bool := s14_twiceInJeopardy f || s14_againAfterNotGuilty f

/-- Code Crim. Proc. art. 1.11: "An acquittal of the defendant exempts him from
a second trial or a second prosecution for the same offense, however irregular
the proceedings may have been; but if the defendant shall have been acquitted
upon trial in a court having no jurisdiction of the offense, he may be
prosecuted again". Is he exempt? -/
def art1_11 (f : Former) : Bool := f.sameOffence && f.ending.notGuilty && f.competentCourt

/-- Code Crim. Proc. art. 37.14: a defendant "convicted of an offense lower than
that for which he is indicted", granted a new trial or an arrest of judgment
"for any cause other than the want of jurisdiction":
"the verdict upon the first trial shall be considered an acquittal of the higher
offense". As worded, the jurisdiction exception goes with the arrest of
judgment. -/
def art37_14 (convictedOfLower newTrialGranted judgmentArrested arrestForWantOfJurisdiction : Bool) : Bool :=
  convictedOfLower && (newTrialGranted || (judgmentArrested && !arrestForWantOfJurisdiction))

/-- Code Crim. Proc. art. 27.05: the special plea is that the defendant was
already prosecuted "for the same or a different offense arising out of the same
criminal episode that was or should have been consolidated into one trial", and
that the former prosecution "(1) resulted in acquittal; (2) resulted in
conviction; (3) was improperly terminated". (Subdivision (4), a final order
necessarily inconsistent with a fact the State must now prove, is not
modelled.) -/
def art27_05 (f : Former) (sameEpisodeShouldHaveBeenConsolidated : Bool := false) : Bool :=
  (f.sameOffence || sameEpisodeShouldHaveBeenConsolidated)
    && (f.ending.notGuilty || f.ending == .conviction || f.ending == .improperlyTerminated)

/-- Code Crim. Proc. art. 36.11, first two sentences: "If it appears during a
trial that the court has no jurisdiction of the offense, or that the facts
charged in the indictment do not constitute an offense, the jury shall be
discharged. The accused shall also be discharged". Must they be? -/
def art36_11_mustDischarge (courtHasNoJurisdiction factsChargedAreNoOffense : Bool) : Bool :=
  courtHasNoJurisdiction || factsChargedAreNoOffense

/-- Art. 36.11, the rest: "but such discharge shall be no bar in any case to a
prosecution before the proper court for any offense unless termination of the
former prosecution was improper." Does the article say the discharge is no bar?
`false` on an improper termination means the article withholds that answer, not
that it creates a bar itself. -/
def art36_11_noBar (dischargedUnder36_11 beforeProperCourt terminationImproper : Bool) : Bool :=
  dischargedUnder36_11 && beforeProperCourt && !terminationImproper

/-- Code Crim. Proc. art. 36.31: "After the cause is submitted to the jury, it
may be discharged when it cannot agree and both parties consent to its
discharge; or the court may in its discretion discharge it where it has been
kept together for such time as to render it altogether improbable that it can
agree." May the jury be discharged on either ground? The discretion is not
modelled. -/
def art36_31_mayDischarge (submitted cannotAgree stateConsents defendantConsents
    keptSoLongAgreementAltogetherImprobable : Bool) : Bool :=
  submitted && ((cannotAgree && stateConsents && defendantConsents)
    || keptSoLongAgreementAltogetherImprobable)

-- A jury acquits in a competent court: both clauses.
#guard s14_twiceInJeopardy { ending := .notGuiltyVerdict } && s14_againAfterNotGuilty { ending := .notGuiltyVerdict }
-- Convicted of an offense with jail time: the first clause only.
#guard s14_twiceInJeopardy { ending := .conviction } && !s14_againAfterNotGuilty { ending := .conviction }
-- Convicted of a fine-only offense: neither.
#guard !s14_bars { exposure := .fineOrForfeitureOnly, ending := .conviction }
#guard s14_bars { exposure := .fineOrForfeitureOnly, ending := .courtAcquittal }
-- A hung jury discharged, or a new trial the defendant won: he may be tried again.
#guard !s14_bars { ending := .properlyTerminated } && !s14_bars { ending := .setAsideAtDefendantsRequest }
#guard s14_bars { ending := .improperlyTerminated }
-- Acquitted by a court without jurisdiction: he may be tried in one that has it.
#guard !s14_bars { competentCourt := false, ending := .notGuiltyVerdict }
#guard !art1_11 { competentCourt := false, ending := .notGuiltyVerdict }
#guard !s14_bars { sameOffence := false, ending := .notGuiltyVerdict }
#guard art37_14 true true false false && art37_14 true false true false && !art37_14 true false true true
#guard !art37_14 true false false false && !art37_14 false true false false
#guard art27_05 { ending := .conviction } && !art27_05 { ending := .properlyTerminated }
#guard !art27_05 { sameOffence := false, ending := .conviction } && art27_05 { sameOffence := false, ending := .conviction } true
#guard art36_11_mustDischarge true false && art36_11_mustDischarge false true && !art36_11_mustDischarge false false
#guard art36_11_noBar true true false && !art36_11_noBar true true true && !art36_11_noBar true false false
-- Deadlock: both consents, or time enough that agreement is altogether improbable.
#guard art36_31_mayDischarge true true true true false && !art36_31_mayDischarge true true true false false
#guard art36_31_mayDischarge true false false false true && !art36_31_mayDischarge false true true true true

/-! ## Art. I § 30: rights of crime victims -/

/-- (a)(1): "the right to be treated with fairness and with respect for the
victim's dignity and privacy throughout the criminal justice process". No
request is needed. -/
def s30_a1 (isVictim inCriminalJusticeProcess : Bool) : Bool := isVictim && inCriminalJusticeProcess

/-- (a)(2): "the right to be reasonably protected from the accused throughout
the criminal justice process." -/
def s30_a2 (isVictim inCriminalJusticeProcess : Bool) : Bool := isVictim && inCriminalJusticeProcess

/-- (b)(1): "On the request of a crime victim ... the right to notification of
court proceedings". -/
def s30_b1 (isVictim requested : Bool) : Bool := isVictim && requested

/-- A court proceeding, as (b)(2) sorts it. -/
structure Proceeding where
  /-- "public court proceedings" -/
  isPublic : Bool := true
  /-- "related to the offense" -/
  related : Bool := true
  /-- The victim would hear other testimony "at the trial". -/
  atTrial : Bool := false
  deriving DecidableEq, Repr

/-- (b)(2): "the right to be present at all public court proceedings related to
the offense, unless the victim is to testify and the court determines that the
victim's testimony would be materially affected if the victim hears other
testimony at the trial". Both halves of the "unless" are needed. **A choice:**
the exception takes the victim out of the trial, where the other testimony is
heard, and leaves the right to attend other proceedings
(`CaseLaw.presenceExceptionReachesTrialOnly`). -/
def s30_b2 (isVictim requested : Bool) (p : Proceeding)
    (victimIsToTestify courtDeterminesMateriallyAffected : Bool) : Bool :=
  isVictim && requested && p.isPublic && p.related
    && !(p.atTrial && victimIsToTestify && courtDeterminesMateriallyAffected)

/-- (b)(3): "the right to confer with a representative of the prosecutor's
office". -/
def s30_b3 (isVictim requested : Bool) : Bool := isVictim && requested

/-- (b)(4): "the right to restitution". -/
def s30_b4 (isVictim requested : Bool) : Bool := isVictim && requested

/-- What (b)(5) gives information about. -/
inductive AccusedInfo where
  | conviction | sentence | imprisonment | release | other
  deriving DecidableEq, Repr

/-- (b)(5): "the right to information about the conviction, sentence,
imprisonment, and release of the accused." -/
def s30_b5 (isVictim requested : Bool) (about : AccusedInfo) : Bool :=
  isVictim && requested && about != .other

/-- What a law under (c) is for. -/
inductive LawPurpose where
  | defineVictim | enforceTheseRights | enforceOtherRights | other
  deriving DecidableEq, Repr

/-- (c): "The legislature may enact laws to define the term "victim" and to
enforce these and other rights of crime victims." Does (c) itself speak of such
a law? (`false` says only that (c) does not, not that the law is beyond the
Legislature.) -/
def s30_c (p : LawPurpose) : Bool := p != .other

/-- Who seeks to enforce, or to take part. -/
inductive Person where
  | stateThroughProsecutor | victim | guardianOfVictim | legalRepresentative
  | closeRelativeOfDeceased | defendant | other
  deriving DecidableEq, Repr

/-- (d): "The state, through its prosecuting attorney, has the right to enforce
the rights of crime victims." -/
def s30_d (who : Person) : Bool := who == .stateThroughProsecutor

/-- The officials (e) names, and anyone else. -/
inductive Official where
  | judge | attorneyForState | peaceOfficer | lawEnforcementAgency | otherPerson
  deriving DecidableEq, Repr

/-- (e), first sentence: "The legislature may enact laws to provide that a
judge, attorney for the state, peace officer, or law enforcement agency is not
liable for a failure or inability to provide a right enumerated in this
section." May a law under this sentence free this one of liability? Art.
56A.053(a) does so for the same four, as to the rights "granted by this
subchapter" (ch. 56A, Subchapter B). -/
def s30_e_immunityMayBeProvided (o : Official) : Bool := o != .otherPerson

/-- A way a defendant might use a failure to honor a victim's right. -/
inductive Ground where
  | appeal | setAsideConvictionOrSentence | postConvictionHabeas | pretrialHabeas | other
  deriving DecidableEq, Repr

/-- (e), second sentence: "The failure or inability of any person to provide a
right or service enumerated in this section may not be used by a defendant in a
criminal case as a ground for appeal or post-conviction writ of habeas corpus."
Does the sentence bar this use of a failure to provide this right? It names two
uses, and only rights and services "enumerated in this section". -/
def s30_e_barred (enumeratedInSection30 : Bool) (g : Ground) : Bool :=
  enumeratedInSection30 && (g == .appeal || g == .postConvictionHabeas)

/-- Art. 56A.053(b): "The failure or inability of any person to provide a right
or service granted by this subchapter may not be used by a defendant in a
criminal case as a ground for appeal, a ground to set aside the conviction or
sentence, or a ground in a habeas corpus petition." The subchapter is ch. 56A,
Subchapter B: it does not grant everything § 30 enumerates (no general right to
confer, which arts. 56A.052(a)(4) and 56A.0521(b)(3) give for certain offenses
only). Which grant covers the right at hand is a finding. -/
def art56A_053b (grantedBySubchapterB : Bool) (g : Ground) : Bool :=
  grantedBySubchapterB && g != .other

/-- (e), third sentence: "A victim or guardian or legal representative of a
victim has standing to enforce the rights enumerated in this section". -/
def s30_e_standingToEnforce (who : Person) : Bool :=
  who == .victim || who == .guardianOfVictim || who == .legalRepresentative

/-- (e), third sentence, the rest: "but does not have standing to participate as
a party in a criminal proceeding or to contest the disposition of any charge."
`some false`: no standing; `none`: the sentence does not speak of this one. -/
def s30_e_standingAsParty (who : Person) : Option Bool :=
  if s30_e_standingToEnforce who then some false else none

/-- (d) with (e): who may enforce the rights of § 30. -/
def s30_mayEnforce (who : Person) : Bool := s30_d who || s30_e_standingToEnforce who

/-- Art. 56A.051(b): "A victim, guardian of a victim, or close relative of a
deceased victim is entitled to the right to be present at all public court
proceedings related to the offense, subject to the approval of the judge in the
case." -/
def art56A_051b (who : Person) (p : Proceeding) (judgeApproves : Bool) : Bool :=
  (who == .victim || who == .guardianOfVictim || who == .closeRelativeOfDeceased)
    && p.isPublic && p.related && judgeApproves

/-- Art. 56A.054: "A victim, guardian of a victim, or close relative of a
deceased victim does not have standing to: (1) participate as a party in a
criminal proceeding; or (2) contest the disposition of any charge." As
`s30_e_standingAsParty`: `some false`, no standing; `none`, the article does not
speak of this one. It names the close relative and not the legal
representative, the reverse of § 30(e). -/
def art56A_054 (who : Person) : Option Bool :=
  if who == .victim || who == .guardianOfVictim || who == .closeRelativeOfDeceased
  then some false else none

/-- Tex. R. Evid. 614(d): the witness rule "does not authorize excluding ... the
victim in a criminal case, unless the court determines that the victim's
testimony would be materially affected by hearing other testimony". May the
court exclude the victim under the rule? -/
def tre614d (determinesMateriallyAffected : Bool) : Bool := determinesMateriallyAffected

#guard s30_a1 true true && !s30_a1 false true && s30_a2 true true && !s30_a2 true false
#guard s30_b1 true true && !s30_b1 true false && s30_b3 true true && s30_b4 true true && !s30_b4 true false
#guard s30_b2 true true { atTrial := true } false true
#guard s30_b2 true true { atTrial := true } true false
#guard !s30_b2 true true { atTrial := true } true true
#guard s30_b2 true true {} true true && !s30_b2 true false {} false false
#guard !s30_b2 true true { isPublic := false } false false && !s30_b2 true true { related := false } false false
#guard s30_b5 true true .release && !s30_b5 true true .other && !s30_b5 true false .sentence
#guard s30_c .defineVictim && s30_c .enforceOtherRights && !s30_c .other
#guard s30_d .stateThroughProsecutor && !s30_d .victim
#guard s30_e_immunityMayBeProvided .peaceOfficer && !s30_e_immunityMayBeProvided .otherPerson
#guard s30_e_barred true .appeal && s30_e_barred true .postConvictionHabeas && !s30_e_barred true .pretrialHabeas
#guard !s30_e_barred false .appeal && art56A_053b true .pretrialHabeas && !art56A_053b false .appeal
#guard art56A_054 .closeRelativeOfDeceased == some false && art56A_054 .legalRepresentative == none
#guard s30_mayEnforce .legalRepresentative && !s30_mayEnforce .closeRelativeOfDeceased && !s30_mayEnforce .defendant
#guard s30_e_standingAsParty .victim == some false && s30_e_standingAsParty .defendant == none
#guard art56A_051b .closeRelativeOfDeceased {} true && !art56A_051b .victim {} false
#guard tre614d true && !tre614d false

/-! ## Art. V § 5: the Court of Criminal Appeals -/

/-- The court a criminal appeal goes to. -/
inductive AppealCourt where
  | courtOfCriminalAppeals | courtOfAppeals
  deriving DecidableEq, Repr

/-- § 5(a): "final appellate jurisdiction coextensive with the limits of the
state, and its determinations shall be final, in all criminal cases of whatever
grade, with such exceptions and under such regulations as may be provided in
this Constitution or as prescribed by law." The grade of the offense is not
asked. -/
def s5_a (criminalCase exceptedByConstitutionOrLaw : Bool) : Bool :=
  criminalCase && !exceptedByConstitutionOrLaw

/-- A criminal appeal, as § 5(b) and art. I § 11a sort it. -/
structure CriminalAppeal where
  /-- "the death penalty has been assessed" -/
  deathAssessed : Bool := false
  /-- An appeal from "any judgment or order made" under art. I § 11a, denying
  bail. -/
  bailDeniedUnder11a : Bool := false
  deriving DecidableEq, Repr

/-- § 5(b), first sentence: "The appeal of all cases in which the death penalty
has been assessed shall be to the Court of Criminal Appeals." -/
def s5_b_death (a : CriminalAppeal) : Bool := a.deathAssessed

/-- § 5(b), second sentence: "The appeal of all other criminal cases shall be to
the Courts of Appeal as prescribed by law." -/
def s5_b_others (a : CriminalAppeal) : Bool := !a.deathAssessed

/-- Art. I § 11a(a): "the right of appeal to the Court of Criminal Appeals of
this State is expressly accorded the accused for a review of any judgment or
order made hereunder". -/
def s11a (a : CriminalAppeal) : Bool := a.bailDeniedUnder11a

/-- Where the appeal goes. **A choice:** the particular grant of art. I § 11a
controls over "all other criminal cases" (`CaseLaw.bailDenialAppealGoesToCCA`). -/
def appealLiesTo (a : CriminalAppeal) : AppealCourt :=
  if s5_b_death a || s11a a then .courtOfCriminalAppeals else .courtOfAppeals

/-- The facts art. 4.03 asks about an appeal to a court of appeals. -/
structure Intermediate where
  deathAssessed : Bool := false
  /-- The court is the Fifteenth Court of Appeals. -/
  fifteenthCourt : Bool := false
  /-- The case "has been appealed from any inferior court to the county court,
  the county criminal court, or county court at law". -/
  appealedFromInferiorCourt : Bool := false
  /-- "the fine imposed or affirmed by" that county-level court -/
  fine : Cents := 0
  /-- "the sole issue is the constitutionality of the statute or ordinance" -/
  soleIssueConstitutionality : Bool := false
  deriving DecidableEq, Repr

/-- Art. 4.03, what "as prescribed by law" gives the courts of appeals: "all
criminal cases except those in which the death penalty has been assessed", but
not a case appealed to a county-level court whose fine "does not exceed one
hundred dollars, unless the sole issue is the constitutionality". The Fifteenth
Court of Appeals has none. -/
def art4_03 (x : Intermediate) : Bool :=
  !x.fifteenthCourt && !x.deathAssessed
    && !(x.appealedFromInferiorCourt && x.fine ≤ 100_00 && !x.soleIssueConstitutionality)

/-- § 5(b), third sentence: "the Court of Criminal Appeals may, on its own
motion, review a decision of a Court of Appeals in a criminal case as provided
by law." -/
def s5_b_ownMotion (criminalCase decisionOfCourtOfAppeals asProvidedByLaw : Bool) : Bool :=
  criminalCase && decisionOfCourtOfAppeals && asProvidedByLaw

/-- Tex. R. App. P. 67.1, one thing "provided by law": "By a vote of at least
four judges" review may be granted "at any time before the mandate of the court
of appeals issues." `mandate` is the day it issued, if it has. -/
def trap67_1 (votes : Nat) (today : Day) (mandate : Option Day) : Bool :=
  4 ≤ votes && mandate.all (today < ·)

/-- § 5(b), last sentence: "Discretionary review by the Court of Criminal
Appeals is not a matter of right, but of sound judicial discretion." Has this
appellant a right to have the Court of Criminal Appeals hear the case? A direct
appeal yes; otherwise only discretionary review. -/
def s5_b_ccaReviewOfRight (a : CriminalAppeal) : Bool := appealLiesTo a == .courtOfCriminalAppeals

/-- A writ. -/
inductive Writ where
  | habeasCorpus | mandamus | procedendo | prohibition | certiorari | other
  deriving DecidableEq, Repr

/-- § 5(c), first sentence: "Subject to such regulations as may be prescribed by
law, the Court of Criminal Appeals and the Judges thereof shall have the power
to issue the writ of habeas corpus, and, in criminal law matters, the writs of
mandamus, procedendo, prohibition, and certiorari." "In criminal law matters"
limits the four writs and not habeas corpus
(`CaseLaw.habeasReachesCivilMatters_ruling`). -/
def s5_c_named (w : Writ) (criminalLawMatter followsRegulations : Bool) : Bool :=
  followsRegulations && match w with
    | .habeasCorpus => true
    | .mandamus | .procedendo | .prohibition | .certiorari => criminalLawMatter
    | .other => false

/-- § 5(c), second sentence: "the power to issue such other writs as may be
necessary to protect its jurisdiction or enforce its judgments." **A choice:**
"other" means a writ the first sentence does not name, so this is no way round
"in criminal law matters" (`CaseLaw.otherWritsAreUnnamedWrits`). -/
def s5_c_other (w : Writ) (necessaryToProtectJurisdiction necessaryToEnforceJudgments : Bool) : Bool :=
  w == .other && (necessaryToProtectJurisdiction || necessaryToEnforceJudgments)

/-- § 5(c), third sentence: "the power upon affidavit or otherwise to ascertain
such matters of fact as may be necessary to the exercise of its jurisdiction."
The means is not limited. -/
def s5_c_facts (necessaryToExerciseJurisdiction : Bool) : Bool := necessaryToExerciseJurisdiction

#guard s5_a true false && !s5_a true true && !s5_a false false
#guard appealLiesTo { deathAssessed := true } == .courtOfCriminalAppeals
#guard appealLiesTo {} == .courtOfAppeals
#guard appealLiesTo { bailDeniedUnder11a := true } == .courtOfCriminalAppeals
-- A $100 fine on appeal from justice court ends in county court; $100.01 does not.
#guard !art4_03 { appealedFromInferiorCourt := true, fine := 100_00 }
#guard art4_03 { appealedFromInferiorCourt := true, fine := 100_01 }
#guard art4_03 { appealedFromInferiorCourt := true, fine := 50_00, soleIssueConstitutionality := true }
#guard art4_03 { fine := 50_00 } && !art4_03 { fifteenthCourt := true } && !art4_03 { deathAssessed := true }
#guard s5_b_ownMotion true true true && !s5_b_ownMotion false true true
-- Four votes, the day before the mandate: in time; the day it issues: too late.
#guard trap67_1 4 (date 2026 3 1) (some (date 2026 3 2)) && !trap67_1 4 (date 2026 3 2) (some (date 2026 3 2))
#guard trap67_1 4 (date 2026 3 2) none && !trap67_1 3 (date 2026 3 1) none
#guard s5_b_ccaReviewOfRight { deathAssessed := true } && !s5_b_ccaReviewOfRight {}
#guard s5_c_named .habeasCorpus false true && !s5_c_named .mandamus false true && s5_c_named .mandamus true true
#guard !s5_c_named .certiorari true false && !s5_c_named .other true true
#guard s5_c_other .other true false && s5_c_other .other false true && !s5_c_other .other false false
#guard !s5_c_other .mandamus true true && s5_c_facts true && !s5_c_facts false

/-! ## Art. V § 11: disqualification of judges -/

/-- "either by affinity or consanguinity" -/
inductive KinKind where
  | affinity | consanguinity
  deriving DecidableEq, Repr

structure Kin where
  kind : KinKind
  /-- The degree, computed as Gov't Code ch. 573 says. -/
  degree : Nat
  deriving DecidableEq, Repr

/-- "within such a degree as may be prescribed by law": the third, Gov't Code
§ 21.005, "within the third degree, as determined under Chapter 573". -/
def Kin.within (k : Kin) : Bool := k.degree ≤ 3

/-- What the judge did in the case as a lawyer. -/
inductive Participation where
  | none
  /-- A perfunctory act, as a name rubber-stamped on an announcement of ready. -/
  | perfunctory
  /-- Investigated, advised or took part, however briefly. -/
  | active
  deriving DecidableEq, Repr

/-- The judge and the case, as § 11 asks. -/
structure Sitting where
  /-- The order or judgment will directly, in the Supreme Court's words, "affect
  him to his personal or pecuniary loss or gain": what "interested" means
  (`CaseLaw.interestIsPersonalOrPecuniary_ruling`). A finding. -/
  gainsOrLosesByTheResult : Bool := false
  /-- The judge's relationships to the parties. -/
  partyKin : List Kin := []
  /-- The judge's own part as counsel. -/
  ownPart : Participation := .none
  /-- A lawyer with whom the judge then practiced law served as a lawyer in the
  matter during the association. A colleague in a prosecutor's office is not
  counted: there the judge's own part decides. -/
  associateServed : Bool := false
  deriving DecidableEq, Repr

/-- "wherein the judge may be interested" -/
def s11_interested (s : Sitting) : Bool := s.gainsOrLosesByTheResult

/-- "where either of the parties may be connected with the judge, either by
affinity or consanguinity, within such a degree as may be prescribed by law" -/
def s11_connected (s : Sitting) : Bool := s.partyKin.any Kin.within

/-- "when the judge shall have been counsel in the case". The judge's own part
must be active (`CaseLaw.counselNeedsActiveParticipation_ruling`). **A
choice:** a former law partner's service during the association counts too, as
Tex. R. Civ. P. 18b(a)(1) has it (`CaseLaw.formerAssociateIsCounsel`). -/
def s11_wasCounsel (s : Sitting) : Bool := s.ownPart == .active || s.associateServed

/-- § 11, first sentence: "No judge shall sit in any case" on any of the three
grounds. Is the judge disqualified? -/
def s11_disqualified (s : Sitting) : Bool := s11_interested s || s11_connected s || s11_wasCounsel s

/-- The Supreme Court: "A disqualified judge has no power to act in the case."
Is this discretionary act void?
(`CaseLaw.disqualificationCannotBeWaived_ruling`). -/
def s11_actVoid (s : Sitting) (discretionary : Bool) : Bool := s11_disqualified s && discretionary

/-- Where a disqualification is first raised. -/
inductive Stage where
  | trialCourt | directAppeal | postConvictionHabeas
  deriving DecidableEq, Repr

/-- Is the objection lost because the party did not raise it sooner, or agreed?
Not in a civil case (`CaseLaw.disqualificationCannotBeWaived_ruling`). In a
criminal case a defendant who knew of the ground at trial and did not object
may not raise it for the first time on post-conviction habeas corpus
(`CaseLaw.notFirstOnHabeas_ruling`). **Choices** for a criminal case: one who
did not know of the ground may still raise it there
(`CaseLaw.unknowingFirstOnHabeas`), and silence in the trial court does not
lose it on direct appeal (`CaseLaw.notForfeitedInCriminalCase`). -/
def s11_lostByWaiver (criminalCase : Bool) (firstRaised : Stage)
    (knewOfGround : Bool := true) : Bool :=
  criminalCase && firstRaised == .postConvictionHabeas && knewOfGround

/-- What Code Crim. Proc. art. 30.01 asks. -/
structure CriminalSitting where
  /-- "where he may be the party injured" -/
  judgeIsPartyInjured : Bool := false
  /-- "where he has been of counsel for the State or the accused" -/
  counselForStateOrAccused : Bool := false
  accusedKin : List Kin := []
  injuredKin : List Kin := []
  deriving DecidableEq, Repr

/-- Art. 30.01: "No judge or justice of the peace shall sit" in these. -/
def art30_01 (s : CriminalSitting) : Bool :=
  s.judgeIsPartyInjured || s.counselForStateOrAccused || (s.accusedKin ++ s.injuredKin).any Kin.within

/-- Rule 18b(a)(2): "individually or as a fiduciary". -/
inductive Capacity where
  | individually | asFiduciary
  deriving DecidableEq, Repr

/-- Tex. R. Civ. P. 18b(a), a judge "must disqualify" where: (1) the judge or a
former associate, during the association, served as a lawyer in the matter; (2)
"the judge knows that, individually or as a fiduciary, the judge has an interest
in the subject matter in controversy"; (3) a party is related within the third
degree. `interestInSubjectMatter` is (2)'s own fact, `none` if the judge has no
such interest: it is not the gain-or-loss test of `s11_interested`. (3) is
computed by `s11_connected`. **A choice:** (1) is computed by § 11's test
`s11_wasCounsel`, so a perfunctory act is not service "as a lawyer"
(`CaseLaw.perfunctoryServiceUnderRule18b`). -/
def trcp18b_a (s : Sitting) (interestInSubjectMatter : Option Capacity) (knowsOfIt : Bool) : Bool :=
  s11_wasCounsel s || (interestInSubjectMatter.isSome && knowsOfIt) || s11_connected s

/-- Whether an act is a duty, a power, or not given by the words asked. -/
inductive Duty where
  | must | may | notGiven
  deriving DecidableEq, Repr

/-- The courts of § 11's second sentence. -/
inductive HigherCourt where
  | supremeCourt | courtOfCriminalAppeals | courtOfAppeals
  deriving DecidableEq, Repr

/-- A higher court with a judge disqualified. -/
structure Bench where
  court : HigherCourt
  /-- Members "thus disqualified" in the case. -/
  disqualified : Nat
  /-- Members left who may sit. -/
  qualified : Nat
  /-- The number that makes a quorum. -/
  quorum : Nat
  /-- Those left can reach the concurrence a decision needs. -/
  qualifiedCanDecide : Bool := true
  deriving DecidableEq, Repr

/-- § 11, second sentence: when a higher court or any member of it is "thus
disqualified ... the same shall be certified to the Governor of the State". Is
the fact to be certified? **A choice:** every disqualification is certified, as
the words read, even where those left can decide and no one need be
commissioned (`CaseLaw.certifyWhenNoCommissionNeeded`). -/
def s11_certify (b : Bench) : Duty := if 0 < b.disqualified then .must else .notGiven

/-- § 11, second sentence: "When the Supreme Court, the Court of Criminal
Appeals, the Court of Appeals, or any member of any of those courts shall be
thus disqualified ... the same shall be certified to the Governor of the State,
who shall immediately commission the requisite number of persons learned in the
law". Must the Governor commission anyone? Only when someone more is needed to
decide: not where those left are a quorum and able to agree
(`CaseLaw.commissionOnlyWhenRequisite_ruling`). -/
def s11_commissionRequisite (b : Bench) : Bool :=
  0 < b.disqualified && !(b.quorum ≤ b.qualified && b.qualifiedCanDecide)

/-- A person the Governor might commission. -/
structure Appointee where
  learnedInTheLaw : Bool := true
  activeAppellateOrDistrictJudge : Bool := false
  qualifiedForSupremeCourt : Bool := false
  deriving DecidableEq, Repr

/-- § 11: "persons learned in the law". -/
def s11_mayCommission (p : Appointee) : Bool := p.learnedInTheLaw

/-- Gov't Code § 22.005(b), Supreme Court: "active appellate or district court
justices or judges ... who possess the qualifications prescribed for justices of
the supreme court". -/
def gv22_005b (p : Appointee) : Bool := p.activeAppellateOrDistrictJudge && p.qualifiedForSupremeCourt

/-- Gov't Code § 22.005(a): the chief justice "may certify to the governor when
one or more justices of the supreme court have recused themselves ... or are
disqualified". "May", where § 11 says "shall be certified". -/
def gv22_005a (recused disqualified : Nat) : Duty :=
  if 0 < recused + disqualified then .may else .notGiven

/-- Gov't Code § 22.105, Court of Criminal Appeals: a judge's disqualification
"shall be certified to the governor" and the governor "immediately shall
commission a person who is learned in the law". It asks nothing about a
quorum. -/
def gv22_105 (disqualified : Nat) : Bool := 0 < disqualified

/-- Who may be brought in under Tex. R. App. P. 41.1. The Governor is not among
them. -/
inductive Substitute where
  | anotherJusticeDesignated | assignedByChiefJustice | enBanc
  deriving DecidableEq, Repr

/-- What Rule 41.1 has happen when one of three justices cannot participate. -/
inductive PanelStep where
  /-- The two remaining justices decide the case. -/
  | twoDecide
  /-- (a): the two may not: "three justices must participate". -/
  | threeMustParticipate
  /-- The two cannot agree: the routes to another member. -/
  | bringInAnother (routes : List Substitute)
  deriving DecidableEq, Repr

/-- Tex. R. App. P. 41.1(a)–(c). (a): "If the case is decided without argument,
three justices must participate in the decision." (b) and (c): "After argument,
if for any reason a member of the panel" (or of "a court consisting of only
three justices") "cannot participate in deciding a case, the case may be decided
by the two remaining justices." If they cannot agree, the chief justice
designates another justice, asks for an assignment or convenes the court en
banc; on a court of only three, the Chief Justice of the Supreme Court may
assign one. -/
def trap41_1 (afterArgument remainingTwoAgree courtOfOnlyThree : Bool) : PanelStep :=
  if !afterArgument then .threeMustParticipate
  else if remainingTwoAgree then .twoDecide
  else if courtOfOnlyThree then .bringInAnother [.assignedByChiefJustice]
  else .bringInAnother [.anotherJusticeDesignated, .assignedByChiefJustice, .enBanc]

/-- How the district judge's case is tried. -/
inductive TrialRoute where
  /-- "the parties may, by consent, appoint a proper person" -/
  | byConsentOfParties
  /-- "or upon their failing to do so, a competent person may be appointed" -/
  | appointedAsPrescribedByLaw
  deriving DecidableEq, Repr

/-- § 11, third sentence: which appointment is open once a district judge is
disqualified. -/
def s11_districtRoute (partiesConsent : Bool) : TrialRoute :=
  if partiesConsent then .byConsentOfParties else .appointedAsPrescribedByLaw

structure SpecialJudge where
  proper : Bool := true
  competent : Bool := true
  /-- Tries the case "in the county where it is pending". -/
  triesInPendingCounty : Bool := true
  /-- Appointed "in such manner as may be prescribed by law". -/
  appointedAsPrescribed : Bool := true
  deriving DecidableEq, Repr

/-- § 11, third sentence: "the parties may, by consent, appoint a proper person
to try said case; or upon their failing to do so, a competent person may be
appointed to try the same in the county where it is pending, in such manner as
may be prescribed by law." **A choice:** the county and the manner are asked
only of the second appointment, where the words stand
(`CaseLaw.countyAndMannerOnlyForFallback`). -/
def s11_mayTry (partiesConsent : Bool) (j : SpecialJudge) : Bool :=
  match s11_districtRoute partiesConsent with
  | .byConsentOfParties => j.proper
  | .appointedAsPrescribedByLaw => j.competent && j.triesInPendingCounty && j.appointedAsPrescribed

/-- Art. 30.02: "the judge presiding shall certify that fact to the presiding
judge of the administrative judicial district ... and the presiding judge ...
shall assign a judge to try such case". Must the case go that way? -/
def art30_02_assignment (districtJudgeDisqualified criminalCase : Bool) : Bool :=
  districtJudgeDisqualified && criminalCase

/-- § 11, second paragraph: "the District Judges may exchange districts, or hold
courts for each other when they may deem it expedient, and shall do so when
required by law." -/
def s11_exchange (deemExpedient requiredByLaw : Bool) : Duty :=
  if requiredByLaw then .must else if deemExpedient then .may else .notGiven

/-- The courts below the district court for which the last sentence provides,
as art. 30.07 does for a justice of the peace: "he shall transfer the same to
any justice of the peace in the county who is not disqualified". -/
def art30_07 (justiceDisqualified sameCounty receiverDisqualified : Bool) : Bool :=
  justiceDisqualified && sameCounty && !receiverDisqualified

/-- § 11, last sentence: "This disqualification of judges of inferior tribunals
shall be remedied and vacancies in their offices filled as may be prescribed by
law." Is the remedy used the one the law prescribes? -/
def s11_inferiorRemedied (prescribedByLaw : Bool) : Bool := prescribedByLaw

#guard s11_disqualified { gainsOrLosesByTheResult := true }
#guard s11_disqualified { partyKin := [⟨.affinity, 3⟩] } && !s11_disqualified { partyKin := [⟨.consanguinity, 4⟩] }
#guard s11_disqualified { ownPart := .active } && !s11_disqualified { ownPart := .perfunctory }
#guard s11_disqualified { associateServed := true } && !s11_disqualified {}
#guard s11_actVoid { ownPart := .active } true && !s11_actVoid { ownPart := .active } false && !s11_actVoid {} true
#guard !s11_lostByWaiver false .directAppeal && !s11_lostByWaiver false .postConvictionHabeas
#guard !s11_lostByWaiver true .trialCourt && !s11_lostByWaiver true .directAppeal
#guard s11_lostByWaiver true .postConvictionHabeas
#guard !s11_lostByWaiver true .postConvictionHabeas false
#guard art30_01 { injuredKin := [⟨.consanguinity, 2⟩] } && !art30_01 { injuredKin := [⟨.consanguinity, 4⟩] }
#guard art30_01 { judgeIsPartyInjured := true } && art30_01 { counselForStateOrAccused := true }
#guard trcp18b_a { associateServed := true } none false
#guard !trcp18b_a { gainsOrLosesByTheResult := true } (some .individually) false
#guard trcp18b_a {} (some .asFiduciary) true && !trcp18b_a {} none true
-- Nine on the Supreme Court, one out, quorum five: no commission. Five out: one is needed.
#guard !s11_commissionRequisite ⟨.supremeCourt, 1, 8, 5, true⟩
#guard s11_commissionRequisite ⟨.supremeCourt, 5, 4, 5, true⟩
-- A panel of three with one out: none while the two agree.
#guard !s11_commissionRequisite ⟨.courtOfAppeals, 1, 2, 2, true⟩
#guard s11_commissionRequisite ⟨.courtOfAppeals, 1, 2, 2, false⟩
#guard !s11_commissionRequisite ⟨.courtOfCriminalAppeals, 0, 9, 5, false⟩
#guard s11_mayCommission {} && !gv22_005b {} && gv22_005b { activeAppellateOrDistrictJudge := true, qualifiedForSupremeCourt := true }
#guard gv22_005a 1 0 == .may && gv22_005a 0 0 == .notGiven && gv22_105 1 && !gv22_105 0
#guard s11_certify ⟨.supremeCourt, 1, 8, 5, true⟩ == .must && s11_certify ⟨.supremeCourt, 0, 9, 5, true⟩ == .notGiven
#guard trap41_1 true true false == .twoDecide && trap41_1 false true false == .threeMustParticipate
#guard trap41_1 true false true == .bringInAnother [.assignedByChiefJustice]
#guard trap41_1 true false false == .bringInAnother [.anotherJusticeDesignated, .assignedByChiefJustice, .enBanc]
#guard s11_mayTry true { competent := false, triesInPendingCounty := false }
#guard !s11_mayTry false { triesInPendingCounty := false } && s11_mayTry false {}
#guard !s11_mayTry true { proper := false } && !s11_mayTry false { appointedAsPrescribed := false }
#guard art30_02_assignment true true && !art30_02_assignment true false
#guard s11_exchange true false == .may && s11_exchange false true == .must && s11_exchange false false == .notGiven
#guard art30_07 true true false && !art30_07 true true true && s11_inferiorRemedied true

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CN, "1.14"), (.CN, "1.30"), (.CN, "5.5"), (.CN, "5.6"), (.CN, "5.11"), (.CN, "1.11a"),
   (.CN, "AP.3"),
   (.CR, "1.10"), (.CR, "1.11"), (.CR, "4.03"), (.CR, "4.04"), (.CR, "27.05"), (.CR, "30.01"),
   (.CR, "30.02"), (.CR, "30.07"), (.CR, "36.11"), (.CR, "36.31"), (.CR, "37.071"), (.CR, "37.14"),
   (.CR, "56A.001"), (.CR, "56A.051"), (.CR, "56A.052"), (.CR, "56A.0521"), (.CR, "56A.053"),
   (.CR, "56A.054"),
   (.GV, "21.005"), (.GV, "22.005"), (.GV, "22.105")]

#guard citesExist cites

/-! ### § 14 -/

/-- **An acquittal in a competent court ends it**, whatever the punishment could
have been and whatever else the facts say. -/
theorem acquittal_bars (f : Former) (h1 : f.sameOffence = true) (h2 : f.ending.notGuilty = true)
    (h3 : f.competentCourt = true) : s14_bars f = true := by
  simp [s14_bars, s14_againAfterNotGuilty, h1, h2, h3]

/-- **Art. 1.11 and the second clause agree** on every set of facts. -/
theorem art1_11_is_second_clause (f : Former) : art1_11 f = s14_againAfterNotGuilty f := rfl

/-- **A court without jurisdiction bars nothing**, by either clause of § 14 as
read here. Art. 36.11's exception is taken up below. -/
theorem incompetent_court_no_bar (f : Former) (h : f.competentCourt = false) :
    s14_bars f = false := by
  simp [s14_bars, s14_twiceInJeopardy, s14_againAfterNotGuilty, h]

/-- **A fine-only offense is protected only by an acquittal.** -/
theorem fine_only (f : Former) (h : f.exposure = .fineOrForfeitureOnly) :
    s14_bars f = s14_againAfterNotGuilty f := by
  simp [s14_bars, s14_twiceInJeopardy, h, Exposure.lifeOrLiberty]

/-- **Whatever § 14 bars, art. 27.05's plea reaches.** -/
theorem bar_has_a_plea (f : Former) (h : s14_bars f = true) : art27_05 f = true := by
  obtain ⟨so, ex, pj, cc, en⟩ := f
  have hso : so = true := by
    cases so
    · simp [s14_bars, s14_twiceInJeopardy, s14_againAfterNotGuilty] at h
    · rfl
  subst hso
  cases en <;>
    simp_all [s14_bars, s14_twiceInJeopardy, s14_againAfterNotGuilty, art27_05, Ending.notGuilty]

/-- **The statute gives a plea where § 14 gives no bar**: a second prosecution
after conviction of a fine-only offense. -/
theorem fine_only_conviction_two_answers :
    s14_bars { exposure := .fineOrForfeitureOnly, ending := .conviction } = false ∧
    art27_05 { exposure := .fineOrForfeitureOnly, ending := .conviction } = true := by decide

/-- **Two answers on an improper termination for want of jurisdiction**: § 14 as
read here gives no bar where the court lacked jurisdiction, art. 36.11 does not
say the discharge is no bar when the termination was improper, and art. 27.05(3)
gives the plea. -/
theorem improper_termination_without_jurisdiction :
    s14_bars { competentCourt := false, ending := .improperlyTerminated } = false ∧
    art36_11_noBar true true true = false ∧
    art27_05 { competentCourt := false, ending := .improperlyTerminated } = true := by decide

/-! ### § 30 -/

/-- **Without a request, (b) gives nothing.** -/
theorem b_needs_request (v t d : Bool) (p : Proceeding) (a : AccusedInfo) :
    s30_b1 v false = false ∧ s30_b2 v false p t d = false ∧ s30_b3 v false = false ∧
    s30_b4 v false = false ∧ s30_b5 v false a = false := by
  simp [s30_b1, s30_b2, s30_b3, s30_b4, s30_b5]

/-- **A victim who is not to testify is never shut out** of a public, related
proceeding, whatever the court thinks of the testimony. -/
theorem nontestifying_victim_present (p : Proceeding) (d : Bool) (hp : p.isPublic = true)
    (hr : p.related = true) : s30_b2 true true p false d = true := by
  simp [s30_b2, hp, hr]

/-- **At trial, § 30(b)(2) and Rule 614(d) draw the same line** for a victim who
asked and is to testify. -/
theorem b2_agrees_with_rule_614 (d : Bool) :
    s30_b2 true true { atTrial := true } true d = !tre614d d := by
  cases d <;> rfl

/-- **Two answers on presence.** A victim who asked, and is not to testify, has
the constitutional right though the judge does not approve; art. 56A.051(b)
makes the statutory one depend on approval. -/
theorem presence_two_answers :
    s30_b2 true true {} false false = true ∧ art56A_051b .victim {} false = false := by decide

/-- **The statute's bar names more uses**: for a right both texts cover,
whatever § 30(e) bars, art. 56A.053(b) bars, and it bars two uses § 30(e) does
not name. -/
theorem statute_bars_more_uses :
    (∀ g, s30_e_barred true g = true → art56A_053b true g = true) ∧
    (s30_e_barred true .setAsideConvictionOrSentence = false ∧
      art56A_053b true .setAsideConvictionOrSentence = true) ∧
    (s30_e_barred true .pretrialHabeas = false ∧ art56A_053b true .pretrialHabeas = true) := by
  refine ⟨?_, by decide, by decide⟩
  intro g h
  cases g <;> simp_all [s30_e_barred, art56A_053b]

/-- **And fewer rights**: a right § 30 enumerates that Subchapter B does not
grant (a conference in a case outside arts. 56A.052 and 56A.0521) is barred as a
ground of appeal by § 30(e) alone; a right only Subchapter B grants is barred by
art. 56A.053(b) alone. -/
theorem bars_differ_in_subject :
    (s30_e_barred true .appeal = true ∧ art56A_053b false .appeal = false) ∧
    (s30_e_barred false .appeal = false ∧ art56A_053b true .appeal = true) := by decide

/-- **Two answers on standing**: § 30(e) and art. 56A.054 deny party standing to
different people beside the victim and guardian. -/
theorem party_standing_named_differently :
    s30_e_standingAsParty .closeRelativeOfDeceased = none ∧
    art56A_054 .closeRelativeOfDeceased = some false ∧
    s30_e_standingAsParty .legalRepresentative = some false ∧
    art56A_054 .legalRepresentative = none := by decide

/-- **No one who may enforce under (e) may take part as a party.** -/
theorem enforcer_not_party (who : Person) (h : s30_e_standingToEnforce who = true) :
    s30_e_standingAsParty who = some false := by
  simp [s30_e_standingAsParty, h]

/-! ### § 5 -/

/-- **A death sentence never goes to a court of appeals**, by either text. -/
theorem death_to_cca (a : CriminalAppeal) (h : a.deathAssessed = true) :
    appealLiesTo a = .courtOfCriminalAppeals ∧
    ∀ x : Intermediate, x.deathAssessed = true → art4_03 x = false := by
  refine ⟨by simp [appealLiesTo, s5_b_death, h], fun x hx => ?_⟩
  simp [art4_03, hx]

/-- **Two answers in the Constitution**: an appeal of bail denied under art. I
§ 11a is among "all other criminal cases" of § 5(b), and § 11a sends it to the
Court of Criminal Appeals. -/
theorem bail_appeal_two_answers :
    s5_b_others { bailDeniedUnder11a := true } = true ∧ s11a { bailDeniedUnder11a := true } = true := by
  decide

/-- **Some criminal cases reach no court of appeals**: a fine of $100 or less
appealed to a county-level court, on any issue but the law's constitutionality
alone. -/
theorem small_fine_ends (fine : Cents) (h : fine ≤ 100_00) (b : Bool) :
    art4_03 { fifteenthCourt := b, appealedFromInferiorCourt := true, fine := fine } = false := by
  simp [art4_03, h]

/-- **The four writs need a criminal law matter; habeas does not.** -/
theorem only_habeas_outside_criminal_law (w : Writ) (r : Bool)
    (h : s5_c_named w false r = true) : w = .habeasCorpus := by
  cases w <;> simp_all [s5_c_named]

/-! ### § 11 -/

/-- **Each ground suffices alone.** -/
theorem any_ground (s : Sitting)
    (h : s11_interested s = true ∨ s11_connected s = true ∨ s11_wasCounsel s = true) :
    s11_disqualified s = true := by
  rcases h with h | h | h <;> simp [s11_disqualified, h]

/-- **Whom the rule disqualifies for service or kinship, or for an interest by
which the judge also gains or loses, the Constitution does** (as read here). -/
theorem rule_within_constitution (s : Sitting) (i : Option Capacity) (k : Bool)
    (h : trcp18b_a s i k = true) (hi : i = none ∨ s.gainsOrLosesByTheResult = true) :
    s11_disqualified s = true := by
  simp [trcp18b_a] at h
  rcases h with (h | h) | h
  · simp [s11_disqualified, h]
  · rcases hi with hi | hi
    · simp [hi] at h
    · simp [s11_disqualified, s11_interested, hi]
  · simp [s11_disqualified, h]

/-- **Two answers for a trustee**: a known interest held as a fiduciary, with no
personal gain or loss, disqualifies under Rule 18b(a)(2) and not under § 11 as
read here. -/
theorem fiduciary_interest_two_answers :
    s11_disqualified {} = false ∧ trcp18b_a {} (some .asFiduciary) true = true := by decide

/-- **Two answers for an unknown interest**: § 11 disqualifies; Rule 18b(a)(2)
asks that the judge know. -/
theorem unknown_interest_two_answers :
    s11_disqualified { gainsOrLosesByTheResult := true } = true ∧
    trcp18b_a { gainsOrLosesByTheResult := true } (some .individually) false = false := by decide

/-- **Art. 30.01 reaches kin of the injured person**, who is not one of the
"parties" when the facts list only the State and the accused. -/
theorem injured_kin_two_answers :
    s11_disqualified {} = false ∧ art30_01 { injuredKin := [⟨.consanguinity, 1⟩] } = true := by
  decide

/-- **§ 22.005(b) is narrower than § 11**: a person learned in the law who is
not an active judge. -/
theorem governor_choice_two_answers :
    s11_mayCommission {} = true ∧ gv22_005b {} = false := by decide

/-- **§ 22.105 asks the Governor to act where § 11, as the Supreme Court read
it, does not require it**: one judge of nine out. -/
theorem cca_statute_goes_further :
    s11_commissionRequisite ⟨.courtOfCriminalAppeals, 1, 8, 5, true⟩ = false ∧ gv22_105 1 = true := by
  decide

/-- **Two answers for a divided panel**: § 11 calls for the Governor; Rule 41.1
fills the seat another way. -/
theorem divided_panel_two_answers :
    s11_commissionRequisite ⟨.courtOfAppeals, 1, 2, 2, false⟩ = true ∧
    trap41_1 true false true = .bringInAnother [.assignedByChiefJustice] := by
  decide

/-- **Two answers without argument**: two qualified justices who agree need no
commission under § 11 as the Supreme Court read it, and may not decide the case
under Rule 41.1(a). -/
theorem no_argument_two_answers :
    s11_commissionRequisite ⟨.courtOfAppeals, 1, 2, 2, true⟩ = false ∧
    trap41_1 false true true = .threeMustParticipate := by decide

/-- **Shall or may**: § 11 says the disqualification shall be certified, and
§ 22.005(a) says the chief justice may certify it. -/
theorem certify_shall_or_may :
    s11_certify ⟨.supremeCourt, 1, 8, 5, true⟩ = .must ∧ gv22_005a 0 1 = .may := by decide

/-- **Two answers in a criminal case with consent**: § 11 lets the parties
appoint; art. 30.02 has the presiding judge assign. -/
theorem criminal_consent_two_answers :
    s11_districtRoute true = .byConsentOfParties ∧ art30_02_assignment true true = true := by decide

/-- A duty to hold another's court does not depend on finding it expedient. -/
theorem required_exchange (e : Bool) : s11_exchange e true = .must := rfl

/-! ### Questions for case law -/

namespace CaseLaw

/-- `Exposure.lifeOrLiberty`, `fine_only`. -/
def fineOnlyOutsideFirstClause : OpenQuestion where
  sections := [(.CN, "1.14")]
  question := "Art. I § 14 forbids putting a person twice 'in jeopardy of life or liberty' and \
    also retrial after a verdict of not guilty. Does the first clause protect one prosecuted for \
    an offense punishable only by fine or forfeiture?"
  assumed := "No: a fine-only offense is protected only by the second clause, after an acquittal. \
    Ex parte Kleinman (Tex. Crim. App. 2025) repeats in passing, while distinguishing it, that Ex \
    parte Lewis, 219 S.W.3d 335, reads the clause this way; Kleinman did not decide it, and Lewis \
    is not among the opinions on disk."

theorem fineOnlyOutsideFirstClause_settled : Settled fineOnlyOutsideFirstClause := sorry

/-- `Ending.notGuilty`. -/
def courtAcquittalIsAVerdict : OpenQuestion where
  sections := [(.CN, "1.14"), (.CR, "1.11")]
  question := "Is a finding or directed judgment of not guilty by the court a 'verdict of not \
    guilty' under art. I § 14?"
  assumed := "Yes: an acquittal by the court is treated as a verdict of not guilty."

theorem courtAcquittalIsAVerdict_settled : Settled courtAcquittalIsAVerdict := sorry

/-- `s14_twiceInJeopardy`. -/
def retrialAfterMistrialOrNewTrial : OpenQuestion where
  sections := [(.CN, "1.14"), (.CR, "36.31"), (.CR, "37.14"), (.CR, "27.05")]
  question := "Is a second trial after a lawful mistrial, or after a conviction set aside at the \
    defendant's request, a second jeopardy under art. I § 14?"
  assumed := "No: the first jeopardy has not ended, so the first clause does not bar retrial."

def retrialAfterMistrialOrNewTrial_ruling : Ruling retrialAfterMistrialOrNewTrial where
  citation := "Ex parte Lewis, 219 S.W.3d 335 (Tex. Crim. App. 2007)"
  opinion := 1423685
  court := .highest
  words := "we decline to overturn Powell 's holding that the Texas double jeopardy provision, with \
    exceptions, protects a defendant against the premature termination of trial ... As a \
    matter of state constitutional law, we adopt the standard articulated by the United States \
    Supreme Court in Oregon v. Kennedy for determining when to grant double jeopardy relief \
    after a defense-requested mistrial, and we reaffirm the holdings in Davis and Mitchell"
  holding := "Section 14 protects against premature termination of a trial, subject to consent and \
    manifest necessity. After a defense-requested mistrial, retrial is barred only if the \
    State intended to provoke the request (the Oregon v. Kennedy standard, adopted as state \
    law). Lewis reaffirmed Davis and Mitchell, under which retrial is not barred by the Texas \
    clause when a case went to verdict and is overturned later on appeal. It did not rest on a \
    theory that the first jeopardy has not ended."
  changed := false
  currency := "CN 1.14 and CR 36.31 and 37.14 are unchanged since enactment, and CR 27.05 since 1973, all \
    before the 2007 opinion."

/-- `s14_twiceInJeopardy`, `incompetent_court_no_bar`. -/
def noJeopardyWithoutJurisdiction : OpenQuestion where
  sections := [(.CN, "1.14"), (.CR, "1.11"), (.CR, "36.11")]
  question := "The words 'in a court of competent jurisdiction' stand in the second clause of \
    art. I § 14. Can a court without jurisdiction put a person in jeopardy under the first? \
    (Art. 36.11 says a discharge for want of jurisdiction is no bar unless termination of the \
    former prosecution was improper.)"
  assumed := "No: a proceeding in a court without jurisdiction bars nothing under § 14."

theorem noJeopardyWithoutJurisdiction_settled : Settled noJeopardyWithoutJurisdiction := sorry

/-- `s30_b2`. -/
def presenceExceptionReachesTrialOnly : OpenQuestion where
  sections := [(.CN, "1.30")]
  question := "When the court determines that a testifying victim's testimony would be \
    materially affected by hearing other testimony at the trial, does § 30(b)(2) still give the \
    right to attend other public proceedings in the case?"
  assumed := "Yes: the exception reaches only the trial."

theorem presenceExceptionReachesTrialOnly_settled : Settled presenceExceptionReachesTrialOnly :=
  sorry

/-- `appealLiesTo`, `bail_appeal_two_answers`. -/
def bailDenialAppealGoesToCCA : OpenQuestion where
  sections := [(.CN, "5.5"), (.CN, "1.11a")]
  question := "Art. V § 5(b) sends all criminal appeals but death cases to the courts of appeals. \
    Does the appeal of an order denying bail under art. I § 11a still go to the Court of Criminal \
    Appeals?"
  assumed := "Yes: art. I § 11a controls."

def bailDenialAppealGoesToCCA_ruling : Ruling bailDenialAppealGoesToCCA where
  citation := "Beck v. State, 648 S.W.2d 7 (Tex. Crim. App. 1983) (following Clapp v. State, 639 S.W.2d \
    949 (Tex. Crim. App. 1982))"
  opinion := 2407882
  court := .highest
  words := "It is these categories over which the Court of Criminal Appeals has exclusive \
    jurisdiction. Clapp v. State, supra. The Court of Appeals misinterpreted the \
    constitutional provision and the holding in Clapp"
  holding := "An appeal from an order denying bail under art. I, § 11a goes to the Court of Criminal \
    Appeals: Clapp v. State (1982) held that § 11a is an exception to art. V, §§ 5 and 6, and \
    Beck restated and applied it. The exclusive jurisdiction over denial-of-bail appeals \
    extends only to the § 11a categories, so Beck held that a capital-case bail appeal belongs \
    to the court of appeals."
  changed := false
  currency := "CN 1.11a was amended in 1993, adding a fourth category; the clause giving the appeal to \
    the Court of Criminal Appeals is unchanged. CN 5.5 was amended in 2001 without changing \
    the split of appeals in (b) on this point."

/-- `s5_c_named`. -/
def habeasReachesCivilMatters : OpenQuestion where
  sections := [(.CN, "5.5")]
  question := "Does 'in criminal law matters' in art. V § 5(c) limit the Court of Criminal \
    Appeals' writ of habeas corpus, or only the four writs named after it?"
  assumed := "Only the four: the habeas power reaches restraint arising from civil cases too."

def habeasReachesCivilMatters_ruling : Ruling habeasReachesCivilMatters where
  citation := "In re Reece, 341 S.W.3d 360, 373 (Tex. 2011)"
  opinion := 9513166
  court := .highest
  words := "Despite its general original habeas jurisdiction, the Court of Criminal Appeals has \
    deferred to this Court in cases where the two courts clearly have concurrent habeas \
    jurisdiction over civil matters."
  holding := "Only the four. The Court of Criminal Appeals' original habeas jurisdiction is \
    general and reaches civil contempt, though that court may decline to use it."
  changed := false
  currency := "Art. V § 5 was last amended November 6, 2001, before the opinion."

/-- `s5_c_other`. -/
def otherWritsAreUnnamedWrits : OpenQuestion where
  sections := [(.CN, "5.5"), (.CR, "4.04")]
  question := "May the Court of Criminal Appeals issue mandamus, procedendo, prohibition or \
    certiorari outside a criminal law matter as an 'other' writ necessary to protect its \
    jurisdiction or enforce its judgments?"
  assumed := "No: 'such other writs' are writs the first sentence does not name."

theorem otherWritsAreUnnamedWrits_settled : Settled otherWritsAreUnnamedWrits := sorry

/-- `Sitting.gainsOrLosesByTheResult`, `s11_interested`. -/
def interestIsPersonalOrPecuniary : OpenQuestion where
  sections := [(.CN, "5.11")]
  question := "Art. V § 11 bars a judge who 'may be interested' in the case. What interest?"
  assumed := "One by which the order or judgment will directly affect the judge to his personal \
    or pecuniary loss or gain."

def interestIsPersonalOrPecuniary_ruling : Ruling interestIsPersonalOrPecuniary where
  citation := "Freedom Commc'ns, Inc. v. Coronado, 372 S.W.3d 621, 624 (Tex. 2012) (per curiam)"
  opinion := 5110268
  court := .highest
  words := "A judge is \"interested\" in a case — and thus disqualified under Article V, Section \
    11 — if an order or judgment in the case will directly \"affect him to his personal or \
    pecuniary loss or gain.\""
  holding := "A direct personal or pecuniary stake in the order or judgment. A judge who took \
    money for his rulings was interested."
  changed := false
  currency := "Art. V § 11 was last amended November 6, 2001, before the opinion."

/-- `s11_lostByWaiver`, `s11_actVoid`. -/
def disqualificationCannotBeWaived : OpenQuestion where
  sections := [(.CN, "5.11")]
  question := "§ 11 says 'No judge shall sit' but not what follows if one does. Can a party \
    waive the disqualification in a civil case, and what are the judge's rulings worth?"
  assumed := "It cannot be waived, and the judge's discretionary acts are void."

def disqualificationCannotBeWaived_ruling : Ruling disqualificationCannotBeWaived where
  citation := "Freedom Commc'ns, Inc. v. Coronado, 372 S.W.3d 621, 624 (Tex. 2012) (per curiam)"
  opinion := 5110268
  court := .highest
  words := "Discretionary judicial acts by a disqualified judge are void. Tesco Am., Inc. v. \
    Strong Indus., Inc., 221 S.W.3d 550, 555 (Tex.2006); Buckholts Indep. Sch. Dist. v. Glaser, \
    632 S.W.2d 146, 148 (Tex.1982). Thus, the disqualification of a judge is a jurisdictional \
    issue that cannot be waived."
  holding := "It cannot be waived; a disqualified judge's discretionary acts are void."
  changed := false
  currency := "Art. V § 11 was last amended November 6, 2001, before the opinion."

/-- `s11_lostByWaiver` in a criminal case. -/
def notForfeitedInCriminalCase : OpenQuestion where
  sections := [(.CN, "5.11"), (.CR, "30.01")]
  question := "In a criminal case, may a defendant who did not object in the trial court raise \
    the judge's constitutional disqualification on direct appeal? (Metts v. State (Tex. Crim. \
    App. 2016) noted earlier statements that it may be raised first on appeal, and the caveat \
    that under some circumstances it may not be raised if not objected to at trial; it had \
    never classified the right, and left forfeiture to the court of appeals on remand.)"
  assumed := "Yes: silence does not forfeit it on direct appeal."

theorem notForfeitedInCriminalCase_settled : Settled notForfeitedInCriminalCase := sorry

/-- `s11_lostByWaiver` on post-conviction habeas, the ground known at trial. -/
def notFirstOnHabeas : OpenQuestion where
  sections := [(.CN, "5.11"), (.CR, "30.01")]
  question := "May a defendant who knew of the ground at trial and did not object raise the \
    judge's disqualification for the first time in a post-conviction application for habeas \
    corpus?"
  assumed := "No."

def notFirstOnHabeas_ruling : Ruling notFirstOnHabeas where
  citation := "Metts v. State (Tex. Crim. App. Oct. 19, 2016)"
  opinion := 5286419
  court := .highest
  words := "under some circumstances, the claim may not be raised if no objection was made at \
    trial. See Richardson, 201 S.W.3d at 714 (disqualification may not be raised for the first \
    time in a post-conviction application for habeas corpus review)."
  holding := "No, at least where the defendant knew of the ground at trial and did not object. \
    Metts reports Ex parte Richardson, 201 S.W.3d 712 (Tex. Crim. App. 2006), as barring the \
    claim for the first time on post-conviction habeas; Lackey v. State (Tex. Crim. App. Mar. 7, \
    2012) explains that Richardson knew of the judge's earlier role. Neither decides the case of \
    a defendant who did not know. Richardson itself was not read."
  changed := true
  currency := "Art. V § 11 was last amended November 6, 2001, before both opinions."

/-- `s11_lostByWaiver` on post-conviction habeas, the ground unknown at trial. -/
def unknowingFirstOnHabeas : OpenQuestion where
  sections := [(.CN, "5.11"), (.CR, "30.01")]
  question := "May a defendant who did not know of the ground at trial raise the judge's \
    disqualification for the first time in a post-conviction application for habeas corpus?"
  assumed := "Yes. Metts v. State (Tex. Crim. App. 2016) reports the bar of Ex parte Richardson, \
    201 S.W.3d 712, without mentioning knowledge; Lackey v. State (Tex. Crim. App. Mar. 7, 2012) \
    explains that Richardson knew of the judge's earlier role. Richardson itself was not read."

theorem unknowingFirstOnHabeas_settled : Settled unknowingFirstOnHabeas := sorry

/-- `trcp18b_a`, `fiduciary_interest_two_answers`. -/
def fiduciaryInterestUnderSection11 : OpenQuestion where
  sections := [(.CN, "5.11")]
  question := "Is a judge 'interested' under art. V § 11 by an interest in the subject matter \
    held only as a fiduciary, as Tex. R. Civ. P. 18b(a)(2) has it, with no personal gain or loss?"
  assumed := "No: § 11 reaches a personal or pecuniary loss or gain, and the rule's fiduciary \
    interest is counted by the rule alone."

theorem fiduciaryInterestUnderSection11_settled : Settled fiduciaryInterestUnderSection11 := sorry

/-- `trcp18b_a`, ground (1). -/
def perfunctoryServiceUnderRule18b : OpenQuestion where
  sections := [(.CN, "5.11")]
  question := "Has a judge 'served as a lawyer in the matter' under Tex. R. Civ. P. 18b(a)(1) by a \
    perfunctory act, such as a name stamped on a paper, that is not the active participation art. V \
    § 11 asks of counsel?"
  assumed := "No: the rule's service is read as § 11's counsel is."

theorem perfunctoryServiceUnderRule18b_settled : Settled perfunctoryServiceUnderRule18b := sorry

/-- `s11_certify`, `certify_shall_or_may`. -/
def certifyWhenNoCommissionNeeded : OpenQuestion where
  sections := [(.CN, "5.11"), (.GV, "22.005")]
  question := "Must a justice's disqualification be certified to the Governor when those left \
    can decide the case, given § 11's 'shall be certified' and § 22.005(a)'s 'may certify'?"
  assumed := "Yes: the Constitution's words reach every disqualification."

theorem certifyWhenNoCommissionNeeded_settled : Settled certifyWhenNoCommissionNeeded := sorry

/-- `s11_wasCounsel`, the judge's own part. -/
def counselNeedsActiveParticipation : OpenQuestion where
  sections := [(.CN, "5.11"), (.CR, "30.01")]
  question := "Is a former prosecutor 'counsel in the case' because her name appears on a paper \
    in it, or only if she took part?"
  assumed := "Only if she actively participated, however briefly; a perfunctory act is not enough."

def counselNeedsActiveParticipation_ruling : Ruling counselNeedsActiveParticipation where
  citation := "Metts v. State (Tex. Crim. App. Oct. 19, 2016)"
  opinion := 5286419
  court := .highest
  words := "Stated another way, the judge’s involvement must have arisen to a level of active \
    participation."
  holding := "Active participation is needed, and a brief appearance for the State that took \
    discretion, consenting to a jury waiver, is enough."
  changed := false
  currency := "Art. V § 11 was last amended November 6, 2001, before the opinion."

/-- `s11_wasCounsel`, the former associate. -/
def formerAssociateIsCounsel : OpenQuestion where
  sections := [(.CN, "5.11")]
  question := "Is a judge 'counsel in the case' under art. V § 11 because a lawyer with whom the \
    judge then practiced served as a lawyer in the matter?"
  assumed := "Yes, as Tex. R. Civ. P. 18b(a)(1) states the ground. (In re O'Connor, 92 S.W.3d \
    446, and Tesco Am. v. Strong Indus., 221 S.W.3d 550, are understood to bear on this; \
    neither opinion is on disk and neither was read.)"

def formerAssociateIsCounsel_ruling : Ruling formerAssociateIsCounsel where
  citation := "Tesco American, Inc. v. Strong Industries, Inc., 221 S.W.3d 550, 553-54 (Tex. 2006)"
  opinion := 894708
  court := .highest
  words := "we must decide whether the Constitution, or just Rule 18b(1)(a), requires vicarious \
    disqualification. For several reasons, we hold that both do ... As it is undisputed \
    Justice Higley was an attorney at Baker Botts at the same time another attorney with the \
    firm served as counsel in this appeal, we hold she was disqualified under the Texas \
    Constitution"
  holding := "A judge is 'counsel in the case' under art. V, § 11 when another lawyer at the private law \
    firm where the judge then practiced served as counsel in the matter during that time \
    (following In re O'Connor). Tesco reserved lawyers entering or leaving government service \
    (footnote 14). For a former prosecutor, the Court of Criminal Appeals looks to the judge's \
    own active participation."
  changed := false
  currency := "CN 5.11 was last amended in 2001, before the 2006 opinion."

/-- `s11_commissionRequisite`. -/
def commissionOnlyWhenRequisite : OpenQuestion where
  sections := [(.CN, "5.11")]
  question := "§ 11 speaks of disqualification of 'any member' of a higher court and of \
    commissioning 'the requisite number'. Must a judge be commissioned when those left are a \
    quorum and agree?"
  assumed := "No: only as many as are needed to decide the case."

def commissionOnlyWhenRequisite_ruling : Ruling commissionOnlyWhenRequisite where
  citation := "City of Austin v. Nalle, 85 Tex. 520, 538 (1893)"
  opinion := 3960584
  court := .highest
  words := "But if two be a quorum, and two be qualified and able to agree, no additional judge, \
    is requisite to a decision of the case, although the third member of the court be recused."
  holding := "No. One justice of three being disqualified, the other two were a lawful court; a \
    special judge is requisite only if they disagree or are not a quorum."
  changed := false
  currency := "Nalle read § 11 as amended in 1891. The 1980 amendment renamed the Courts of \
    Civil Appeals (see art. V § 6(c)); the 2001 amendment conformed the wording of § 11 and \
    left this sentence's terms ('any member', 'thus disqualified', 'the requisite number') in \
    substance the same. The sizes and quorums of the courts have changed since, which the \
    reasoning takes as given."

/-- `divided_panel_two_answers`. -/
def dividedPanelGoesToGovernor : OpenQuestion where
  sections := [(.CN, "5.11"), (.GV, "22.005")]
  question := "When a court of appeals justice is disqualified and the other two disagree, may \
    the seat be filled by designation or assignment under Tex. R. App. P. 41.1 rather than by \
    the Governor's commission under art. V § 11?"
  assumed := "The Constitution's words call for the Governor's commission."

theorem dividedPanelGoesToGovernor_settled : Settled dividedPanelGoesToGovernor := sorry

/-- `s11_mayTry`. -/
def countyAndMannerOnlyForFallback : OpenQuestion where
  sections := [(.CN, "5.11")]
  question := "Do 'in the county where it is pending' and 'in such manner as may be prescribed \
    by law' also govern the person the parties appoint by consent?"
  assumed := "No: the words are read with the appointment made when the parties fail to agree."

theorem countyAndMannerOnlyForFallback_settled : Settled countyAndMannerOnlyForFallback := sorry

/-- `criminal_consent_two_answers`. -/
def criminalConsentAppointment : OpenQuestion where
  sections := [(.CN, "5.11"), (.CR, "30.02")]
  question := "In a criminal case, may the State and the accused appoint a person by consent to \
    try it under art. V § 11, notwithstanding art. 30.02's assignment?"
  assumed := "Yes: § 11 gives the parties the power in every case in the district court."

theorem criminalConsentAppointment_settled : Settled criminalConsentAppointment := sorry

/-- `injured_kin_two_answers`. -/
def injuredPersonIsNotAParty : OpenQuestion where
  sections := [(.CN, "5.11"), (.CR, "30.01")]
  question := "Is the person injured by the offense one of the 'parties' to a criminal case \
    under art. V § 11, so that the judge's kinship to him disqualifies under the Constitution \
    and not only under art. 30.01?"
  assumed := "No: the parties are the State and the accused; art. 30.01 adds the injured person."

theorem injuredPersonIsNotAParty_settled : Settled injuredPersonIsNotAParty := sorry

end CaseLaw

end TxLaw.Rules.CN.JeopardyVictimsAndAppellateCourts
