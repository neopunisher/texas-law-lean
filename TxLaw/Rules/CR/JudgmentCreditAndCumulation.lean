import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 42.01, 42.03, 42.08: the judgment, credit for time served, cumulative or concurrent sentences

Written from the official text as downloaded (current through the 89th
Legislature, 2nd Called Session, 2025).

**Modelled:**
* Art. 42.01: what makes a judgment (Sec. 1, first sentence); the 29 things it
  "shall reflect", each with the event that calls for it; who may prepare it
  (Sec. 2); felony and misdemeanor cases (Secs. 3-4); the affirmative findings
  of Secs. 5-17, which ones the judgment "should" and which it "must" reflect,
  and the start dates of the two sections numbered 17.
* Art. 42.03: sentence in the defendant's presence, with the exception of art.
  42.14(a)-(c); the victim's statement; credit for time served before sentence
  (Sec. 2(a)) and pending appeal (Sec. 3), counted in days; restitution on
  revocation (Sec. 2(b)); the conduct statement (Sec. 4) and the notice about
  nondisclosure (Sec. 5).
* Art. 42.08: concurrent or consecutive, with (b), (b-1), (c) and (d), the
  ceilings on cumulated suspended sentences, and Penal Code § 3.03 where it
  takes the choice away.

Offense grades and jail terms come from `TxLaw.Rules.Core`.

Four questions are answered by Texas courts (`namespace CaseLaw`): no order
may be part concurrent and part consecutive (Morris v. State); sentences with
no cumulation order run concurrently where stacking is "as permitted by" art.
42.08, and one cannot be added after sentence is pronounced (Moore v. State); the pronounced sentence prevails over a written
judgment that differs, although art. 42.01, § 1 says the sentence served "shall
be based on" the judgment (Hernandez-Faced v. State); and § 3.03(a) limits the
discretion of art. 42.08(a) (Drain v. State). The others are open.

**Transition.** Art. 42.08(d), and the reference to it in (a)'s "Except as
provided by Subsections (b), (c), and (d)", were added by S.B. 1610 (2025),
whose § 37 applies them "only to an offense committed on or
after" 1 September 2025. Sec. 17 of art. 42.01 was added twice in 2025, by S.B.
9 (§ 13) and H.B. 108 (§ 1); each act likewise reaches only an offense
committed on or after that day (S.B. 9, § 21; H.B. 108, § 4).

**Not modelled:** what follows when a judgment omits an item (reform on appeal,
judgment nunc pro tunc); the affirmative findings themselves (arts. 42.013 and
following) and the start dates of the findings added before 2025; the contents
of the standard felony judgment form; credit under any other provision (good
conduct time, credit the court may give for time served as a condition of
community supervision, art. 42A.559, Gov't Code ch. 499); parole and
mandatory supervision computation of stacked sentences (Gov't Code §§ 508.150,
508.151); sentences that begin on a commitment after an appeal on bail (art.
42.09, § 2); specificity a cumulation order needs; cumulation rules outside
these articles (Health and Safety Code § 481.134(h)) and the exceptions of
Penal Code § 3.03(b)-(e), given here as one fact about the joinder; remedies
for an unlawful order; art. 42.14(e). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.JudgmentCreditAndCumulation

/-- 1 September 2025: S.B. 1610, S.B. 9 and H.B. 108 take effect. -/
def sept2025 : Day := date 2025 9 1

/-! ## 1. Art. 42.01: the judgment -/

/-- What Sec. 1's first sentence asks of a paper. -/
structure Declaration where
  written : Bool := true
  /-- "the written declaration of the court" -/
  ofTheCourt : Bool := true
  signedByTrialJudge : Bool := true
  enteredOfRecord : Bool := true
  /-- "showing the conviction or acquittal of the defendant" -/
  showsConvictionOrAcquittal : Bool := true
  deriving DecidableEq, Repr

/-- Sec. 1: "A judgment is the written declaration of the court signed by the
trial judge and entered of record showing the conviction or acquittal of the
defendant." -/
def isJudgment (d : Declaration) : Bool :=
  d.written && d.ofTheCourt && d.signedByTrialJudge && d.enteredOfRecord &&
    d.showsConvictionOrAcquittal

#guard isJudgment {} && !isJudgment { signedByTrialJudge := false }

/-- Where restitution is to be paid. Item 25(A)-(B). -/
inductive Payee where
  /-- (A): "a person or agency that will accept and forward restitution payments
  to the victim". -/
  | forwarder
  /-- (B): "the court specifically elects to have payments made directly to the
  crime victim". -/
  | victimDirectly
  deriving DecidableEq, Repr

/-- The facts of a case that decide what its judgment must reflect. -/
structure Facts where
  grade : Grade := .third
  /-- Convicted; otherwise acquitted. -/
  convicted : Bool := true
  /-- The defendant is "represented by counsel". Item 2. -/
  represented : Bool := true
  /-- Waived the right to counsel "knowingly, intelligently, and voluntarily". -/
  waiverKnowing : Bool := false
  waiverIntelligent : Bool := false
  waiverVoluntary : Bool := false
  /-- Tried before a jury. Items 4 and 6. -/
  jury : Bool := true
  /-- "the imposition of sentence is suspended and the defendant is placed on
  community supervision". Item 10. -/
  suspendedOnSupervision : Bool := false
  /-- "there was a change of venue in the case". Item 12. -/
  changeOfVenue : Bool := false
  /-- An order "entered pursuant to Article 42.08". Item 19. -/
  cumulationOrder : Bool := false
  pleaBargain : Bool := false
  /-- An affirmative finding under art. 42A.054(c) (deadly weapon) or (d)
  (firearm). Item 21. -/
  weaponFinding : Bool := false
  /-- A fee payment ordered "under Article 42.151". Item 22. -/
  counselingFeeOrdered : Bool := false
  /-- The judge orders repayment of a reward or part of it. Item 24. -/
  rewardRepayment : Bool := false
  /-- Restitution ordered, and to whom it is paid. Item 25. -/
  restitution : Option Payee := none
  /-- "a presentence investigation is required by Subchapter F, Chapter 42A". Item 26. -/
  psiRequired : Bool := false
  /-- The offense is one "for which registration as a sex offender is required
  under Chapter 62". Item 27. -/
  sexRegistration : Bool := false
  /-- The day the offense was committed. -/
  offenseDate : Day := date 2025 10 1
  /-- The offense is one "under Section 42.01 or 49.02", Penal Code. -/
  under4201or4902 : Bool := false
  /-- An affirmative finding of bias or prejudice under art. 42.014 was made. -/
  biasFinding : Bool := false
  /-- The days on which the offenses were committed of which the defendant "has
  been before convicted under either of those sections". -/
  priorOffenseDates : List Day := []
  /-- The state identification number "has been assigned at the time of the judgment". Item 28. -/
  sidAssigned : Bool := false
  /-- The incident number "has been assigned at the time of the judgment". Item 29. -/
  incidentAssigned : Bool := false
  deriving DecidableEq, Repr

/-- The 29 items of Sec. 1, "The judgment shall reflect", in order. -/
inductive Item where
  | titleAndNumber | appearances | pleas | juryOrWaiver | evidence | juryCharge
  | verdictOrFindings | adjudication | punishmentImposed | supervisionTerms
  | dischargeOnAcquittal | countyAndCourt | offenses | offenseDateAndDegree
  | termOfSentence | dateEntered | dateImposed | commencementAndCredit
  | cumulationTerms | pleaBargainTerms | weaponFindings | feeTerms | thumbprint
  | rewardAmount | restitutionStatement | psiStatement | registrationStatement
  | stateIdNumber | incidentNumber
  deriving DecidableEq, Repr

def Item.all : List Item :=
  [.titleAndNumber, .appearances, .pleas, .juryOrWaiver, .evidence, .juryCharge,
   .verdictOrFindings, .adjudication, .punishmentImposed, .supervisionTerms,
   .dischargeOnAcquittal, .countyAndCourt, .offenses, .offenseDateAndDegree,
   .termOfSentence, .dateEntered, .dateImposed, .commencementAndCredit,
   .cumulationTerms, .pleaBargainTerms, .weaponFindings, .feeTerms, .thumbprint,
   .rewardAmount, .restitutionStatement, .psiStatement, .registrationStatement,
   .stateIdNumber, .incidentNumber]

#guard Item.all.length == 29 && Item.all.Nodup

/-- Penal Code § 12.43(c): "an offense punishable as a Class C misdemeanor under
Section 42.01 or 49.02" whose defendant "has been before convicted under either
of those sections three times ... and each prior offense was committed in the 24
months preceding the date of commission of the instant offense" is punishable by
"confinement in jail for a term not to exceed 180 days". -/
def jailUnder1243c (f : Facts) : Bool :=
  f.grade == .classC && f.under4201or4902 &&
    decide (3 ≤ (f.priorOffenseDates.filter fun d =>
      decide (minusMonths f.offenseDate 24 ≤ d) && decide (d < f.offenseDate)).length)

/-- Art. 38.33, Sec. 1, which item 23 points to: a thumbprint is ordered for a
defendant "convicted of a felony or a misdemeanor offense that is punishable by
confinement in jail". A Class C misdemeanor is punished by fine only (Penal Code
§ 12.23) unless § 12.43(c) adds jail, or a finding under art. 42.014 raises the
punishment to "the next highest category of offense" (§ 12.47(a)). -/
def thumbprintOrdered (f : Facts) : Bool :=
  f.convicted && (f.grade != .classC || jailUnder1243c f || f.biasFinding)

/-- Sec. 1, items 1-29: does this case's judgment have to reflect the item?
Items 13-15, 17 and 18 speak of the offense "for which the defendant was
convicted" or of a sentence, which an acquittal does not have. -/
def required (f : Facts) : Item → Bool
  -- 1. "The title and number of the case"
  | .titleAndNumber => true
  -- 2. "That the case was called and the parties appeared, naming ..."
  | .appearances => true
  -- 3. "The plea or pleas of the defendant to the offense charged"
  | .pleas => true
  -- 4. "Whether the case was tried before a jury or a jury was waived"
  | .juryOrWaiver => true
  -- 5. "The submission of the evidence, if any"
  | .evidence => true
  -- 6. "In cases tried before a jury that the jury was charged by the court"
  | .juryCharge => f.jury
  -- 7. "The verdict or verdicts of the jury or the finding or findings of the court"
  | .verdictOrFindings => true
  -- 8. "In the event of a conviction that the defendant is adjudged guilty ..."
  | .adjudication => f.convicted
  -- 9. "In the event of conviction where death or any punishment is assessed
  -- that the defendant be sentenced to death, a term of confinement or
  -- community supervision, or to pay a fine, as the case may be"
  | .punishmentImposed => f.convicted
  -- 10. "... where the imposition of sentence is suspended and the defendant is
  -- placed on community supervision, setting forth the punishment assessed, the
  -- length of community supervision, and the conditions"
  | .supervisionTerms => f.convicted && f.suspendedOnSupervision
  -- 11. "In the event of acquittal that the defendant be discharged"
  | .dischargeOnAcquittal => !f.convicted
  -- 12. "The county and court in which the case was tried and, if there was a
  -- change of venue ..., the name of the county in which the prosecution was originated"
  | .countyAndCourt => true
  -- 13. "The offense or offenses for which the defendant was convicted"
  | .offenses => f.convicted
  -- 14. "The date of the offense or offenses and degree of offense for which the
  -- defendant was convicted"
  | .offenseDateAndDegree => f.convicted
  -- 15. "The term of sentence"
  | .termOfSentence => f.convicted
  -- 16. "The date judgment is entered"
  | .dateEntered => true
  -- 17. "The date sentence is imposed"
  | .dateImposed => f.convicted
  -- 18. "The date sentence is to commence and any credit for time served"
  | .commencementAndCredit => f.convicted
  -- 19. "The terms of any order entered pursuant to Article 42.08"
  | .cumulationTerms => f.cumulationOrder
  -- 20. "The terms of any plea bargain"
  | .pleaBargainTerms => f.pleaBargain
  -- 21. "Affirmative findings entered pursuant to Article 42A.054(c) or (d)"
  | .weaponFindings => f.weaponFinding
  -- 22. "The terms of any fee payment ordered under Article 42.151"
  | .feeTerms => f.counselingFeeOrdered
  -- 23. "The defendant's thumbprint taken in accordance with Article 38.33"
  | .thumbprint => thumbprintOrdered f
  -- 24. "In the event that the judge orders the defendant to repay a reward ..."
  | .rewardAmount => f.rewardRepayment
  -- 25. "In the event that the court orders restitution to be paid to the victim"
  | .restitutionStatement => f.restitution.isSome
  -- 26. "In the event that a presentence investigation is required ..."
  | .psiStatement => f.psiRequired
  -- 27. "In the event of conviction of an offense for which registration as a
  -- sex offender is required"
  | .registrationStatement => f.convicted && f.sexRegistration
  -- 28. "... state identification number ..., if that number has been assigned"
  | .stateIdNumber => f.sidAssigned
  -- 29. "The incident number ..., if that number has been assigned"
  | .incidentNumber => f.incidentAssigned

/-- What the judgment of this case must reflect, in the order of Sec. 1. -/
def requiredItems (f : Facts) : List Item := Item.all.filter (required f)

/-- Does a judgment that reflects `shown` reflect all that Sec. 1 asks? -/
def complete (f : Facts) (shown : List Item) : Bool := (requiredItems f).all shown.contains

#guard (requiredItems {}).length == 17
#guard required {} .thumbprint && !required { grade := .classC } .thumbprint
#guard required { grade := .classC, biasFinding := true } .thumbprint
-- A fourth public intoxication within 24 months carries jail; with one prior too old it does not.
#guard thumbprintOrdered
  { grade := .classC, under4201or4902 := true,
    priorOffenseDates := [date 2023 10 1, date 2024 6 1, date 2025 1 1] }
#guard !thumbprintOrdered
  { grade := .classC, under4201or4902 := true,
    priorOffenseDates := [date 2023 9 30, date 2024 6 1, date 2025 1 1] }
#guard required { convicted := false } .dischargeOnAcquittal &&
  !required { convicted := false } .dateImposed
#guard complete {} Item.all && !complete {} [.titleAndNumber]

/-- Item 2's two forms. -/
inductive CounselRecital where
  | namesDefenseAttorney
  /-- "that the defendant knowingly, intelligently, and voluntarily waived the
  right to representation by counsel" -/
  | recitesWaiver
  deriving DecidableEq, Repr

/-- Item 2, "naming the attorney for the state, the defendant, and the attorney
for the defendant, or, where a defendant is not represented by counsel," the
waiver. `none`: an unrepresented defendant whose waiver lacks one of the three,
so neither recital would be true. -/
def counselRecital (f : Facts) : Option CounselRecital :=
  if f.represented then some .namesDefenseAttorney
  else if f.waiverKnowing && f.waiverIntelligent && f.waiverVoluntary then some .recitesWaiver
  else none

#guard counselRecital {} == some .namesDefenseAttorney
#guard counselRecital { represented := false, waiverKnowing := true, waiverVoluntary := true } == none

/-- Item 12: how many counties the judgment names. -/
def countiesNamed (f : Facts) : Nat := if f.changeOfVenue then 2 else 1

#guard countiesNamed {} == 1 && countiesNamed { changeOfVenue := true } == 2

/-- What item 25 has the statement of restitution give beside the amount. -/
inductive PayeeDetails where
  /-- (A): "the name and address of a person or agency that will accept and
  forward restitution payments to the victim". -/
  | forwarderNameAndAddress
  /-- (B): "the name and permanent address of the victim at the time of judgment". -/
  | victimNameAndPermanentAddress
  deriving DecidableEq, Repr

/-- Item 25(A)-(B). -/
def payeeDetails : Payee → PayeeDetails
  | .forwarder => .forwarderNameAndAddress
  | .victimDirectly => .victimNameAndPermanentAddress

#guard payeeDetails .victimDirectly == .victimNameAndPermanentAddress

/-- Who may be told to prepare the judgment. Sec. 2. -/
inductive Preparer where
  | prosecutor
  | defenseAttorney
  /-- "the court clerk under the supervision of an attorney" -/
  | clerk (attorneySupervised : Bool)
  | court
  | other
  deriving DecidableEq, Repr

/-- Sec. 2: the judge may order the prosecutor, a defense attorney, or the clerk
under an attorney's supervision to prepare the judgment, "or the court may
prepare the same". -/
def mayPrepare : Preparer → Bool
  | .prosecutor | .defenseAttorney | .court => true
  | .clerk supervised => supervised
  | .other => false

#guard mayPrepare (.clerk true) && !mayPrepare (.clerk false) && !mayPrepare .other

/-- Sec. 3: "The provisions of this article shall apply to both felony and
misdemeanor cases." -/
def art4201Applies (g : Grade) : Bool := g.isFelony || g.isMisdemeanor

/-- Sec. 4: "A court entering a felony judgment shall use the form promulgated
under this section." -/
def mustUseStandardForm (g : Grade) : Bool := g.isFelony

#guard art4201Applies .classC && mustUseStandardForm .stateJail && !mustUseStandardForm .classA

/-- The affirmative findings of Secs. 5-17, by the article that calls for each. -/
inductive Finding where
  /-- Sec. 5, art. 42.013. -/
  | familyViolence
  /-- Sec. 6, art. 42.014. -/
  | biasOrPrejudice
  /-- Sec. 7, art. 42.015. -/
  | ageOfVictim
  /-- Sec. 8, art. 42.017. -/
  | ageBasedOffense
  /-- Sec. 9, art. 42.0197. -/
  | gangRelated
  /-- Sec. 10, art. 42.0198. -/
  | delayInArrest
  /-- Sec. 11: "whether a victim impact statement was returned", art. 56A.157(a). -/
  | victimImpactStatement
  /-- Sec. 12, art. 42.0192. -/
  | teacherPublicService
  /-- Sec. 13, art. 42.0196. -/
  | electedOfficialService
  /-- Sec. 14, art. 42.0175. -/
  | healthCareProfessional
  /-- Sec. 15, art. 42.0193. -/
  | correctionsEmployee
  /-- Sec. 16, art. 42.0194. -/
  | felonyConviction
  /-- Sec. 17 as added by S.B. 9, art. 42.0195. -/
  | failureToAppear
  /-- Sec. 17 as added by H.B. 108, art. 42.01992. -/
  | metalOrBodyArmor
  deriving DecidableEq, Repr

/-- The section of art. 42.01 that names the finding. Two sections are numbered 17. -/
def Finding.section_ : Finding → Nat
  | .familyViolence => 5 | .biasOrPrejudice => 6 | .ageOfVictim => 7 | .ageBasedOffense => 8
  | .gangRelated => 9 | .delayInArrest => 10 | .victimImpactStatement => 11
  | .teacherPublicService => 12 | .electedOfficialService => 13 | .healthCareProfessional => 14
  | .correctionsEmployee => 15 | .felonyConviction => 16
  | .failureToAppear | .metalOrBodyArmor => 17

/-- The verb of the section: "should reflect" or "must reflect". -/
inductive Verb where
  | should | must
  deriving DecidableEq, Repr

/-- Secs. 14 and both 17s say "must reflect"; Secs. 5-13, 15 and 16 "should reflect". -/
def Finding.verb : Finding → Verb
  | .healthCareProfessional | .failureToAppear | .metalOrBodyArmor => .must
  | _ => .should

/-- Does the article the section points to itself say the judge "shall ...
enter" the finding in the judgment? Each does, but for the victim impact
statement: art. 56A.157 tells the court to inquire and consider, not to enter
anything. -/
def Finding.ownArticleSaysEnter : Finding → Bool
  | .victimImpactStatement => false
  | _ => true

/-- Is Sec. 17 in force for an offense committed on `offense`? The other
sections' start dates are not modelled. -/
def Finding.reaches (x : Finding) (offense : Day) : Bool :=
  if x.section_ = 17 then decide (sept2025 ≤ offense) else true

#guard Finding.verb .familyViolence == .should && Finding.verb .metalOrBodyArmor == .must
#guard !Finding.reaches .failureToAppear (date 2025 8 31) &&
  Finding.reaches .failureToAppear (date 2025 9 1)

/-! ## 2. Art. 42.03: pronouncing sentence; credit for time served -/

/-- What art. 42.14 asks before sentence is rendered without the defendant. -/
structure Absence where
  grade : Grade := .classB
  /-- (c): "notified by the court of original jurisdiction of the right to counsel". -/
  notifiedOfRightToCounsel : Bool := true
  /-- (c): "the defendant requests counsel or waives the right to counsel". -/
  requestedOrWaivedCounsel : Bool := true
  /-- (b)(1): "confined in a penal institution". -/
  inPenalInstitution : Bool := false
  /-- (b)(2)(A): charged with a felony "listed in Article 42A.054(a)". -/
  listed42A054a : Bool := false
  /-- (b)(2)(B)(i): alleged that "a deadly weapon was used or exhibited". -/
  deadlyWeaponAlleged : Bool := false
  /-- (b)(2)(B)(ii): "the defendant used or exhibited the deadly weapon". -/
  usedWeaponHimself : Bool := false
  /-- (b)(2)(B)(ii): "was a party to the offense and knew that a deadly weapon
  would be used or exhibited". -/
  partyWhoKnew : Bool := false
  /-- (b)(3)(A)-(D): in writing before the court, waives presence, affirms there
  is nothing to say and no reason to prevent sentence, states that there is a
  written plea agreement, and requests sentence in accordance with it. -/
  writtenWaiver : Bool := false
  writtenAffirmation : Bool := false
  writtenStatesAgreement : Bool := false
  writtenRequest : Bool := false
  /-- (b)(4): a written plea agreement "made a part of the record". -/
  agreementInRecord : Bool := false
  /-- (b)(5): "sentence is pronounced in accordance with the plea agreement". -/
  perAgreement : Bool := false
  deriving DecidableEq, Repr

/-- Art. 42.14(b)(2): "not charged with a felony offense" of either kind. -/
def b2of4214 (a : Absence) : Bool :=
  !(a.listed42A054a || (a.deadlyWeaponAlleged && (a.usedWeaponHimself || a.partyWhoKnew)))

/-- Art. 42.14(a)-(c): a misdemeanor judgment may be rendered in absence (a); a
felony one only if all of (b)(1)-(5); and in either, only after (c). -/
def absentPermitted (a : Absence) : Bool :=
  (a.notifiedOfRightToCounsel && a.requestedOrWaivedCounsel) &&
    (if a.grade.isFelony then
      a.inPenalInstitution && b2of4214 a &&
        (a.writtenWaiver && a.writtenAffirmation && a.writtenStatesAgreement && a.writtenRequest) &&
        a.agreementInRecord && a.perAgreement
    else true)

/-- Sec. 1(a): "Except as provided in Article 42.14, sentence shall be
pronounced in the defendant's presence." -/
def presenceRequired (a : Absence) : Bool := !absentPermitted a

#guard !presenceRequired {} && presenceRequired { notifiedOfRightToCounsel := false }
#guard presenceRequired { grade := .third, inPenalInstitution := true }

/-- Who asks to make a statement. Sec. 1(b), with art. 56A.001. -/
inductive Speaker where
  /-- 56A.001(7): the victim of a listed offense, one who "has suffered personal
  injury or death as a result of the criminal conduct of another", or the victim
  of a violation under (7)(C). -/
  | victim (listedOffense injuredByCrime orderViolation : Bool)
  /-- 56A.001(3)(A): "the spouse of a deceased victim at the time of the victim's death". -/
  | spouseOfDeceased
  /-- (3)(B): "a parent ... of a deceased victim". -/
  | parentOfDeceased
  /-- (3)(B): "adult brother, sister, or child of a deceased victim". -/
  | siblingOrChildOfDeceased (adult : Bool)
  /-- 56A.001(5): "the legal guardian of the victim". -/
  | legalGuardian
  | other
  deriving DecidableEq, Repr

/-- Sec. 1(b): "The court shall permit a victim, close relative of a deceased
victim, or guardian of a victim ... to appear in person". -/
def mayMakeStatement : Speaker → Bool
  | .victim a b c => a || b || c
  | .spouseOfDeceased | .parentOfDeceased | .legalGuardian => true
  | .siblingOrChildOfDeceased adult => adult
  | .other => false

#guard mayMakeStatement (.victim false true false) && !mayMakeStatement (.siblingOrChildOfDeceased false)

/-- Where the sentencing stands. Sec. 1(b)(1)-(3). -/
structure Stage where
  punishmentAssessed : Bool
  /-- "the court has determined whether or not to grant community supervision". -/
  supervisionDecided : Bool
  termsAnnounced : Bool
  sentencePronounced : Bool
  deriving DecidableEq, Repr

/-- Sec. 1(b): "The statement must be made: (1) after punishment has been
assessed and the court has determined ...; (2) after the court has announced the
terms and conditions of the sentence; and (3) after sentence is pronounced." -/
def statementMayBeMade (s : Stage) : Bool :=
  s.punishmentAssessed && s.supervisionDecided && s.termsAnnounced && s.sentencePronounced

#guard statementMayBeMade ⟨true, true, true, true⟩ && !statementMayBeMade ⟨true, true, true, false⟩

/-- What is done in connection with a statement. -/
inductive StatementAct where
  /-- "present to the court and to the defendant a statement of the person's
  views about the offense, the defendant, and the effect of the offense on the victim" -/
  | presentViews
  /-- "may not direct questions to the defendant" -/
  | questionDefendant
  /-- "The court reporter may not transcribe the statement." -/
  | transcribe
  deriving DecidableEq, Repr

/-- Sec. 1(b), what is allowed. -/
def allowedAct : StatementAct → Bool
  | .presentViews => true
  | .questionDefendant | .transcribe => false

#guard allowedAct .presentViews && !allowedAct .transcribe

/-- Sec. 1(c): no limit on the number of speakers "unless the court finds that
additional statements would unreasonably delay the proceeding". -/
def mayLimitSpeakers (findsUnreasonableDelay : Bool) : Bool := findsUnreasonableDelay

#guard !mayLimitSpeakers false

/-! ### Sec. 2(a) and Sec. 3: days of credit -/

/-- Where the defendant was. -/
inductive Facility where
  | jail
  /-- "a mental health facility" -/
  | mentalHealth
  /-- "residential care facility" -/
  | residentialCare
  /-- "a substance abuse treatment facility operated by the Texas Department of
  Criminal Justice under Section 493.009, Government Code" -/
  | tdcjTreatment
  /-- "another court-ordered residential program or facility" -/
  | courtOrderedResidential
  | elsewhere
  deriving DecidableEq, Repr

/-- The periods of art. 46B.009. -/
inductive CompetencyPeriod where
  /-- (1): "pending a determination under Subchapter C as to the defendant's
  competency to stand trial". -/
  | pendingDetermination
  /-- (2): from an initial determination of incompetency to transport to jail
  "following a final judicial determination" of restored competency. -/
  | untilRestored
  deriving DecidableEq, Repr

/-- One stay. It holds every calendar day from `first` to `last`, both
included: a day any part of which was spent there. -/
structure Stay where
  facility : Facility := .jail
  first : Day
  last : Day
  /-- "in jail for the case" -/
  forThisCase : Bool := true
  /-- "confinement served as a condition of community supervision" -/
  supervisionCondition : Bool := false
  /-- "as a condition of deferred adjudication community supervision granted in
  the case". Deferred adjudication is community supervision (art.
  42A.001(1)(A)), so this is also a condition of community supervision for
  (a)(1). -/
  deferredCondition : Bool := false
  /-- "the defendant successfully completes the treatment program at that facility" -/
  completedProgram : Bool := false
  /-- Confinement "as described by Article 46B.009" in this case. -/
  competency : Option CompetencyPeriod := none
  deriving DecidableEq, Repr

/-- Sec. 2(a)(1): "in jail for the case, including confinement served as
described by Article 46B.009 and excluding confinement served as a condition of
community supervision". A condition of deferred adjudication community
supervision is excluded too: art. 42A.001(1)(A) counts the deferral of
proceedings as community supervision. -/
def a1 (s : Stay) : Bool :=
  s.facility == .jail && s.forThisCase && !s.supervisionCondition && !s.deferredCondition

/-- Sec. 2(a)(2): in a § 493.009 facility "or another court-ordered residential
program or facility as a condition of deferred adjudication community
supervision granted in the case if the defendant successfully completes the
treatment program". **A choice:** the deferred adjudication condition and the
completion proviso reach the TDCJ facility as well as the other programs
(`CaseLaw.conditionReachesTdcjFacility`). -/
def a2 (s : Stay) : Bool :=
  (s.facility == .tdcjTreatment || s.facility == .courtOrderedResidential) &&
    s.deferredCondition && s.completedProgram

/-- Sec. 2(a)(3): "confined in a mental health facility or residential care
facility as described by Article 46B.009". -/
def a3 (s : Stay) : Bool :=
  (s.facility == .mentalHealth || s.facility == .residentialCare) && s.competency.isSome

/-- Is the stay of a kind Sec. 2(a) credits? -/
def creditable (s : Stay) : Bool := a1 s || a2 s || a3 s

/-- Days from `start` up to but not including `stop` that some stay satisfying
`p` holds. A day in two stays counts once. -/
def daysHeld (p : Stay → Bool) (start stop : Day) (stays : List Stay) : Nat :=
  ((List.range (daysBetween start stop)).filter fun i =>
    stays.any fun s => p s && decide (s.first ≤ start.plus i) && decide (start.plus i ≤ s.last)).length

/-- Sec. 2(a): the credit "the judge ... shall give", "from the time of his
arrest and confinement until his sentence by the trial court". **A choice:**
each calendar day any part of which was spent counts once; the arrest day
counts, and the day of sentence does not, because the sentence "begins to run on
the day it is pronounced" (art. 42.09, § 1) (`CaseLaw.creditDayCounting`).
**A choice:** the words "from the time of his arrest and confinement until his
sentence" stand in subdivision (1) only; the stays of (a)(2) and (a)(3) are
counted in the same window all the same (`CaseLaw.creditWindowOtherPlaces`). -/
def creditDays (arrest sentenced : Day) (stays : List Stay) : Nat :=
  daysHeld creditable arrest sentenced stays

/-- Ten days in jail before release on bond, then sentence in March. -/
def bondedStay : Stay := { first := date 2025 1 1, last := date 2025 1 10 }

#guard creditDays (date 2025 1 1) (date 2025 3 1) [bondedStay] == 10
#guard creditDays (date 2025 1 1) (date 2025 3 1) [bondedStay, bondedStay] == 10
#guard creditDays (date 2025 1 1) (date 2025 3 1) [{ bondedStay with supervisionCondition := true }] == 0
#guard creditDays (date 2025 1 1) (date 2025 3 1) [{ bondedStay with deferredCondition := true }] == 0
#guard creditDays (date 2025 1 1) (date 2025 3 1) [{ bondedStay with forThisCase := false }] == 0
#guard creditDays (date 2025 1 1) (date 2025 3 1)
  [{ bondedStay with facility := .mentalHealth, competency := some .untilRestored }] == 10
#guard creditDays (date 2025 1 1) (date 2025 3 1)
  [{ bondedStay with facility := .tdcjTreatment, deferredCondition := true }] == 0
#guard creditDays (date 2025 1 1) (date 2025 1 1) [bondedStay] == 0
-- A competency commitment dated before the arrest falls outside the window.
#guard creditDays (date 2025 2 1) (date 2025 3 1)
  [{ bondedStay with facility := .mentalHealth, competency := some .untilRestored }] == 0

/-- What Sec. 3 asks of an appeal. -/
structure Appeal where
  appealsConviction : Bool := true
  releasedOnBail : Bool := false
  /-- "sentenced to a term of imprisonment in the Texas Department of Criminal
  Justice" (art. 42.09, § 7). -/
  sentencedToTdcj : Bool := true
  /-- Transferred to the department under art. 42.09, § 3 or 4. -/
  transferred : Bool := false
  deriving DecidableEq, Repr

/-- Sec. 3: "appeals his conviction, is not released on bail, and is retained in
a jail as provided in Section 7, Article 42.09". -/
def s3Applies (a : Appeal) : Bool :=
  a.appealsConviction && !a.releasedOnBail && (a.sentencedToTdcj && !a.transferred)

/-- Sec. 3: credit "for the time that the defendant has spent in jail pending
disposition of his appeal", from the day of sentence up to the day of disposition
(`CaseLaw.creditDayCounting`). -/
def appealCreditDays (a : Appeal) (sentenced disposed : Day) (stays : List Stay) : Nat :=
  if s3Applies a then
    daysHeld (fun s => s.facility == .jail && s.forThisCase) sentenced disposed stays
  else 0

/-- In jail from sentence on 1 March to the mandate on 11 March. -/
def appealStay : Stay := { first := date 2025 3 1, last := date 2025 3 11 }

#guard appealCreditDays {} (date 2025 3 1) (date 2025 3 11) [appealStay] == 10
#guard appealCreditDays { transferred := true } (date 2025 3 1) (date 2025 3 11) [appealStay] == 0
#guard appealCreditDays { releasedOnBail := true } (date 2025 3 1) (date 2025 3 11) [appealStay] == 0

/-- Where Sec. 3 has its credit written down: "on both the commitment and the
mandate from the appellate court". -/
inductive Paper where
  | commitment | mandate
  deriving DecidableEq, Repr

/-- Sec. 3, "The court shall endorse ...". -/
def s3Endorsed : List Paper := [.commitment, .mandate]

/-- What a credit may be counted toward. -/
inductive Purpose where
  | parole | discharge | other
  deriving DecidableEq, Repr

/-- Sec. 3: "the Texas Department of Criminal Justice shall grant the credit in
computing the defendant's eligibility for parole and discharge". `false` means
only that these words do not speak to it. -/
def s3GrantedFor : Purpose → Bool
  | .parole | .discharge => true
  | .other => false

#guard s3Endorsed.length == 2 && s3GrantedFor .discharge

/-- Sec. 2(b): "In all revocations of a suspension of the imposition of a
sentence the judge shall enter the restitution due and owing on the date of the
revocation." `dueAndOwing` is that amount on that date. -/
def s2b (revocation : Bool) (dueAndOwing : Cents) : Option Cents :=
  if revocation then some dueAndOwing else none

#guard s2b true 500_00 == some 500_00 && s2b false 500_00 == none

/-- Sec. 4: a defendant sentenced to TDCJ imprisonment who "has spent time in
jail pending trial and sentence or pending appeal": the judge "shall direct the
sheriff to attach to the commitment papers a statement assessing the
defendant's conduct while in jail". -/
def s4 (sentencedToTdcj jailPendingTrial jailPendingAppeal : Bool) : Bool :=
  sentencedToTdcj && (jailPendingTrial || jailPendingAppeal)

#guard s4 true false true && !s4 false true true

/-- Why a defendant cannot get an order of nondisclosure. Sec. 5 lists (1) and
(2) after "such as", so other requirements count too. -/
inductive Ineligibility where
  | natureOfOffense | criminalHistory | otherRequirement
  deriving DecidableEq, Repr

/-- Sec. 5: "Except as otherwise provided by Article 42A.106(b), the court after
pronouncing the sentence shall inform the defendant of the defendant's right to
petition ... unless the defendant is ineligible". Art. 42A.106(b) has the court
inform a defendant before placing him on deferred adjudication. -/
def informAfterSentence (deferred : Bool) (bar : Option Ineligibility) : Bool :=
  !deferred && bar.isNone

#guard informAfterSentence false none && !informAfterSentence false (some .criminalHistory)
  && !informAfterSentence true none

/-! ## 3. Art. 42.08: cumulative or concurrent -/

/-- How a later sentence sits on an earlier one. (a): "either ... begin when ...
the preceding conviction has ceased to operate, or ... run concurrently". There
is no third way (`CaseLaw.noPartialCumulation_ruling`). -/
inductive Relation where
  | concurrent | consecutive
  deriving DecidableEq, Repr

/-- What Penal Code § 3.03 says of the two convictions. -/
inductive Joinder303 where
  /-- Not offenses of one criminal episode prosecuted in a single criminal action. -/
  | notJoined
  /-- § 3.03(a): "the sentences shall run concurrently". -/
  | concurrent
  /-- An exception of § 3.03(b), (d) or (e) lets them "run concurrently or consecutively". -/
  | mayStack
  /-- § 3.03(c): "the sentences run consecutively". -/
  | mustStack
  deriving DecidableEq, Repr

/-- A later conviction set against a preceding one. -/
structure Pair where
  /-- Days the two offenses were committed (the first day any element occurred,
  S.B. 1610, § 37). -/
  precedingOffense : Day := date 2025 10 1
  laterOffense : Day := date 2025 11 1
  /-- The day of sentencing for the later offense. -/
  sentencingDay : Day := date 2026 6 1
  precedingSuspended : Bool := false
  laterSuspended : Bool := false
  /-- (b): the later offense was committed "while the defendant was an inmate in
  the Texas Department of Criminal Justice and serving" the preceding sentence. -/
  committedAsInmate : Bool := false
  /-- The grade of the offense of the preceding sentence. -/
  precedingGrade : Grade := .third
  /-- The day the preceding sentence was completed, if it has been. -/
  precedingCompleted : Option Day := none
  /-- (b-1): the later offense is "an offense under Section 38.112, Penal Code". -/
  offense38112 : Bool := false
  /-- (b-1): "committed while on parole or mandatory supervision", from the
  preceding sentence. -/
  onParoleOrSupervision : Bool := false
  /-- (b-1)(1)(B): "the defendant's parole or mandatory supervision has been revoked". -/
  paroleRevoked : Bool := false
  /-- (d): "civilly committed as a sexually violent predator under Chapter 841,
  Health and Safety Code, at the time" each offense was committed. -/
  svpAtPreceding : Bool := false
  svpAtLater : Bool := false
  joinder : Joinder303 := .notJoined
  deriving DecidableEq, Repr

/-- (a), first sentence: "judgment and sentence shall be pronounced in each case
in the same manner as if there had been but one conviction". -/
def judgmentsPronounced (cases : Nat) : Nat := cases

/-- (b): committed as a TDCJ inmate serving "a sentence for an offense other
than a state jail felony", which he "has not completed". -/
def bApplies (p : Pair) : Bool :=
  p.committedAsInmate && p.precedingGrade != .stateJail &&
    (match p.precedingCompleted with
     | none => true
     | some d => decide (p.sentencingDay < d))

/-- (b-1)(1): a § 38.112 offense "committed while on parole or mandatory supervision". -/
def b1Reaches (p : Pair) : Bool := p.offense38112 && p.onParoleOrSupervision

/-- (b-1)(1)(A)-(B): what the judge "may order". **A choice:** for this offense
(b-1), the special provision, is the whole choice: without a revocation the
sentence is not stacked, although (a) alone would allow it
(`CaseLaw.stackWithoutRevocation`). -/
def b1Options (p : Pair) : List Relation :=
  if p.paroleRevoked then [.concurrent, .consecutive] else [.concurrent]

/-- (b-1)(2): a judge who stacks under (1)(B) "shall ... order the defendant
transferred to the custody" of the department "if the defendant has not been
taken into custody by the department following the revocation". -/
def mustOrderTransfer (p : Pair) (r : Relation) (inDepartmentCustody : Bool) : Bool :=
  b1Reaches p && p.paroleRevoked && r == .consecutive && !inDepartmentCustody

/-- (c): "If ... the court suspends the imposition of the sentence in one of the
cases, the court may not order a sentence of confinement to commence on the
completion of a suspended sentence". -/
def cForbids (p : Pair) : Bool := p.precedingSuspended && !p.laterSuspended

/-- (d): civilly committed "at the time that any of the offenses were committed"
requires "those offenses to run consecutively". **A choice:** "those offenses"
are all the offenses of the cases, and both must be offenses committed on or
after 1 September 2025 (`CaseLaw.svpWhichOffenses`). -/
def dApplies (p : Pair) : Bool :=
  (p.svpAtPreceding || p.svpAtLater) &&
    decide (sept2025 ≤ p.precedingOffense) && decide (sept2025 ≤ p.laterOffense)

/-- (b), (d) or Penal Code § 3.03(c) leaves the court no choice but to stack. -/
def mustStack (p : Pair) : Bool := bApplies p || dApplies p || p.joinder == .mustStack

/-- The relations open before (c). **A choice:** where (d) says "consecutively"
and § 3.03(a) "concurrently", (d), the narrower and later text, is followed (Gov't
Code §§ 311.025, 311.026; `CaseLaw.svpVersusEpisode`). That § 3.03(a) otherwise
displaces the discretion of (a) is `CaseLaw.episodeLimitsDiscretion_ruling`. -/
def before_c (p : Pair) : List Relation :=
  if mustStack p then [.consecutive]
  else if p.joinder == .concurrent then [.concurrent]
  else if b1Reaches p then b1Options p
  else [.concurrent, .consecutive]

/-- (a): "Except as provided by Subsections (b), (c), and (d), in the discretion
of the court". The relations the judgment in the later case may order. -/
def allowed (p : Pair) : List Relation :=
  (before_c p).filter fun r => !(r == .consecutive && cForbids p)

#guard allowed {} == [.concurrent, .consecutive]
#guard allowed { committedAsInmate := true } == [.consecutive]
#guard allowed { committedAsInmate := true, precedingGrade := .stateJail } == [.concurrent, .consecutive]
#guard allowed { committedAsInmate := true, precedingCompleted := some (date 2026 5 1) }
  == [.concurrent, .consecutive]
#guard allowed { precedingSuspended := true } == [.concurrent]
#guard allowed { precedingSuspended := true, laterSuspended := true } == [.concurrent, .consecutive]
#guard allowed { laterSuspended := true } == [.concurrent, .consecutive]
#guard allowed { offense38112 := true, onParoleOrSupervision := true } == [.concurrent]
#guard allowed { offense38112 := true, onParoleOrSupervision := true, paroleRevoked := true }
  == [.concurrent, .consecutive]
#guard allowed { svpAtLater := true } == [.consecutive]
#guard allowed { svpAtLater := true, precedingOffense := date 2025 8 31 } == [.concurrent, .consecutive]
#guard allowed { joinder := .concurrent } == [.concurrent]
#guard allowed { joinder := .mustStack } == [.consecutive]
#guard mustOrderTransfer { offense38112 := true, onParoleOrSupervision := true, paroleRevoked := true }
  .consecutive false

/-- How the sentences run when sentence is pronounced with an order, or with no
word on it (`none`). Where the court "does not order" cumulation "as permitted
by Article 42.08", "the terms of imprisonment automatically run concurrently",
and a written judgment cannot add the order afterwards
(`CaseLaw.silentRunsConcurrently_ruling`, `CaseLaw.pronouncementControls_ruling`).
**A choice** where stacking is mandatory: Penal Code § 3.03(c), "the sentences
run consecutively", works by its own words, while (b) and (d) tell the judge to
"order", so silence there leaves the sentences concurrent
(`CaseLaw.silenceWhereMandatory`). Whether the result is lawful is `allowed`. -/
def sentenceRuns (p : Pair) (pronounced _written : Option Relation) : Relation :=
  pronounced.getD (if p.joinder == .mustStack then .consecutive else .concurrent)

#guard sentenceRuns {} none (some .consecutive) == .concurrent
#guard sentenceRuns {} (some .consecutive) none == .consecutive
#guard sentenceRuns { joinder := .mustStack } none none == .consecutive
#guard sentenceRuns { committedAsInmate := true } none none == .concurrent
#guard sentenceRuns { svpAtLater := true } none none == .concurrent

/-- The day the later sentence begins: "when the judgment and the sentence ...
in the preceding conviction has ceased to operate", or on the day pronounced
(art. 42.09, § 1). -/
def beginsOn (r : Relation) (pronounced precedingCeases : Day) : Day :=
  match r with
  | .concurrent => pronounced
  | .consecutive => pronounced.later precedingCeases

#guard beginsOn .consecutive (date 2026 1 1) (date 2030 1 1) == date 2030 1 1
#guard beginsOn .concurrent (date 2026 1 1) (date 2030 1 1) == date 2026 1 1

/-! ### (a): the ceilings on cumulated suspended sentences -/

/-- One suspended sentence in a stack of consecutive ones. -/
structure Suspended where
  grade : Grade
  /-- The suspended term of confinement, in days. -/
  term : Nat
  /-- The period of community supervision first set, in days. -/
  supervision : Nat
  /-- "extensions of periods of community supervision under Article
  42A.752(a)(2)", in days. -/
  extension : Nat := 0
  /-- An offense "under Chapter 49, Penal Code". -/
  ch49 : Bool := false
  deriving DecidableEq, Repr

/-- A year in days. The proviso fixes no day to count from
(`CaseLaw.cumulativeTotalMeasure`). -/
def year : Nat := 365

/-- The felony sentences of a stack. -/
def felonies (stack : List Suspended) : List Suspended := stack.filter (·.grade.isFelony)

/-- The misdemeanor sentences of a stack. -/
def misdemeanors (stack : List Suspended) : List Suspended := stack.filter (·.grade.isMisdemeanor)

/-- "the cumulative total of suspended sentences in felony cases shall not
exceed 10 years". **A choice:** the total is over the suspended sentences ordered
to run one after another; concurrent ones do not add
(`CaseLaw.cumulativeTotalMeasure`). **A choice:** what is totalled here is the
suspended terms of confinement, not the supervision periods
(`CaseLaw.suspendedTotalQuantity`). -/
def felonyProviso (stack : List Suspended) : Bool :=
  decide (((felonies stack).map (·.term)).sum ≤ 10 * year)

/-- The longest jail term of a misdemeanor grade, in days (Core's
`maxConfinement`, Penal Code §§ 12.21-12.23). It reads the grade alone: a Class C
punishable by jail under § 12.43(c), or a category raised under § 12.47, is to be
entered as the category whose maximum applies (`.classB` has § 12.43(c)'s 180
days). -/
def jailMax (g : Grade) : Nat :=
  match maxConfinement g with
  | .days n => n
  | .years n => n * year
  | _ => 0

/-- "the maximum period of confinement in jail applicable to the misdemeanor
offenses". **A choice:** the maxima of the offenses added together
(`CaseLaw.misdemeanorCapAggregation`). -/
def applicableJail (stack : List Suspended) : Nat :=
  ((misdemeanors stack).map fun s => jailMax s.grade).sum

/-- "no event more than three years ... if none of the offenses are offenses
under Chapter 49, Penal Code, or four years ... if any of the offenses are". -/
def ceiling (stack : List Suspended) : Nat :=
  if (misdemeanors stack).any (·.ch49) then 4 * year else 3 * year

/-- The stacked suspended terms of confinement in misdemeanor cases. -/
def confinementTotal (stack : List Suspended) : Nat := ((misdemeanors stack).map (·.term)).sum

/-- The stacked periods of community supervision in misdemeanor cases, each with
its extensions. -/
def supervisionTotal (stack : List Suspended) : Nat :=
  ((misdemeanors stack).map fun s => s.supervision + s.extension).sum

/-- The misdemeanor limb: "shall not exceed the maximum period of confinement in
jail ..., though in no event more than three years, including extensions of
periods of community supervision". **A choice:** the "suspended sentences" are
the terms of confinement, held to the jail maximum and to the three or four
years; "including extensions of periods of community supervision" speaks of
supervision time, so the supervision periods with their extensions are held to
the three or four years as well, each total by itself
(`CaseLaw.suspendedTotalQuantity`). -/
def misdemeanorProviso (stack : List Suspended) : Bool :=
  decide (confinementTotal stack ≤ min (applicableJail stack) (ceiling stack)) &&
    decide (supervisionTotal stack ≤ ceiling stack)

/-- (a), "provided, however": both ceilings. -/
def provisoMet (stack : List Suspended) : Bool := felonyProviso stack && misdemeanorProviso stack

def classASuspended : Suspended := { grade := .classA, term := 365, supervision := 365 }

#guard provisoMet [classASuspended, classASuspended, classASuspended]
#guard !provisoMet [classASuspended, classASuspended, classASuspended, classASuspended]
#guard provisoMet (List.replicate 4 { classASuspended with ch49 := true })
#guard !provisoMet [{ classASuspended with extension := 3 * 365 }]
-- Short jail terms, long supervision: 300 days of confinement, six years of supervision.
#guard !provisoMet (List.replicate 3 { classASuspended with term := 100, supervision := 2 * 365 })
#guard felonyProviso (List.replicate 2 { grade := .third, term := 5 * 365, supervision := 5 * 365 })
#guard !felonyProviso [{ grade := .second, term := 6 * 365, supervision := 6 * 365 },
  { grade := .third, term := 5 * 365, supervision := 5 * 365 }]

/-! ## 4. Sections read -/

def cites : List (Code × String) :=
  [(.CR, "42.01"), (.CR, "42.03"), (.CR, "42.08"), (.CR, "38.33"), (.CR, "42.013"),
   (.CR, "42.014"), (.CR, "42.015"), (.CR, "42.017"), (.CR, "42.0175"), (.CR, "42.0192"),
   (.CR, "42.0193"), (.CR, "42.0194"), (.CR, "42.0195"), (.CR, "42.0196"), (.CR, "42.0197"),
   (.CR, "42.0198"), (.CR, "42.01992"), (.CR, "42.02"), (.CR, "42.09"), (.CR, "42.14"),
   (.CR, "42.151"), (.CR, "42A.054"), (.CR, "42A.106"), (.CR, "46B.009"), (.CR, "56A.001"),
   (.CR, "56A.157"), (.PE, "3.01"), (.PE, "3.03"), (.PE, "12.23"), (.PE, "12.43"), (.PE, "12.47"), (.PE, "38.112"),
   (.PE, "42.01"), (.PE, "49.02"), (.CR, "42A.001"), (.CR, "42A.752"),
   (.GV, "493.009"), (.GV, "311.025"), (.GV, "311.026")]

#guard citesExist cites

/-! ## 5. Statements and proofs -/

/-- **Every grade of case is within art. 42.01.** -/
theorem felony_and_misdemeanor (g : Grade) : art4201Applies g = true := by
  cases g <;> decide

/-- **An acquittal calls for a discharge and no sentence**, and a conviction for
no discharge. -/
theorem discharge_iff_acquitted (f : Facts) :
    required f .dischargeOnAcquittal = !f.convicted ∧
    (f.convicted = false → required f .punishmentImposed = false ∧ required f .dateImposed = false
      ∧ required f .thumbprint = false) := by
  refine ⟨rfl, fun h => ?_⟩
  simp [required, thumbprintOrdered, h]

/-- **Item 2 can be filled unless an unrepresented defendant's waiver is
defective.** -/
theorem recital_missing_iff (f : Facts) : counselRecital f = none ↔
    f.represented = false ∧
      (f.waiverKnowing && f.waiverIntelligent && f.waiverVoluntary) = false := by
  unfold counselRecital
  cases f.represented <;>
    cases (f.waiverKnowing && f.waiverIntelligent && f.waiverVoluntary) <;> simp

/-- **Only Sec. 11 leaves entry to "should".** Every other finding that art.
42.01 says the judgment "should" reflect has its own article saying the judge
"shall" enter it. -/
theorem only_sec11_is_merely_should (x : Finding) :
    (x.verb = .must ∨ x.ownArticleSaysEnter = true) ↔ x ≠ .victimImpactStatement := by
  cases x <;> decide

/-- **A misdemeanor may always be sentenced in absence once (c) is met; a felony
never without a plea agreement in the record.** -/
theorem felony_absence_needs_agreement (a : Absence) (hf : a.grade.isFelony = true)
    (h : a.agreementInRecord = false) : presenceRequired a = true := by
  simp [presenceRequired, absentPermitted, hf, h]

theorem misdemeanor_absence (a : Absence) (hf : a.grade.isFelony = false) :
    absentPermitted a = (a.notifiedOfRightToCounsel && a.requestedOrWaivedCounsel) := by
  simp [absentPermitted, hf]

/-- **Credit never exceeds the days between arrest and sentence.** -/
theorem credit_le_elapsed (arrest sentenced : Day) (stays : List Stay) :
    creditDays arrest sentenced stays ≤ daysBetween arrest sentenced := by
  unfold creditDays daysHeld
  exact Nat.le_trans (List.length_filter_le _ _) (by simp)

/-- **Jail served as a condition of community supervision, deferred adjudication
included, earns nothing under Sec. 2(a)**, however long. -/
theorem no_credit_for_condition_jail (arrest sentenced : Day) (stays : List Stay)
    (h : ∀ s ∈ stays, s.facility = .jail ∧
      (s.supervisionCondition = true ∨ s.deferredCondition = true)) :
    creditDays arrest sentenced stays = 0 := by
  have hc : ∀ s ∈ stays, creditable s = false := by
    intro s hs
    obtain ⟨h1, h2 | h2⟩ := h s hs <;> simp [creditable, a1, a2, a3, h1, h2]
  unfold creditDays daysHeld
  rw [List.length_eq_zero_iff, List.filter_eq_nil_iff]
  intro i _
  simp only [Bool.not_eq_true, List.any_eq_false]
  intro s hs
  simp [hc s hs]

/-- **A jail sentence gets no appeal credit from Sec. 3**, whose words reach only
a TDCJ sentence held in jail; and Sec. 2(a)(1) stops at "his sentence by the
trial court". -/
theorem jail_sentence_no_appeal_credit (a : Appeal) (h : a.sentencedToTdcj = false)
    (sentenced disposed : Day) (stays : List Stay) :
    appealCreditDays a sentenced disposed stays = 0 := by
  simp [appealCreditDays, s3Applies, h]

/-- **A confinement sentence is never stacked on a suspended one** (c), whatever
else applies. -/
theorem never_stack_on_suspended (p : Pair) (h₁ : p.precedingSuspended = true)
    (h₂ : p.laterSuspended = false) : Relation.consecutive ∉ allowed p := by
  simp [allowed, List.mem_filter, cForbids, h₁, h₂]

/-- **(b) and (d) take concurrency away.** -/
theorem mandatory_excludes_concurrent (p : Pair) (h : mustStack p = true) :
    Relation.concurrent ∉ allowed p := by
  simp [allowed, before_c, h, List.mem_filter]

/-- **Without a mandate to stack, concurrent is always open.** -/
theorem concurrent_open (p : Pair) (h : mustStack p = false) : Relation.concurrent ∈ allowed p := by
  unfold allowed before_c b1Options
  rw [h]
  cases p.joinder == .concurrent <;> cases b1Reaches p <;> cases p.paroleRevoked <;> simp

/-- **The court is left with nothing only when it must stack and (c) forbids
it**: a suspended preceding sentence and a later one of confinement. -/
theorem allowed_empty_iff (p : Pair) : allowed p = [] ↔ mustStack p = true ∧ cForbids p = true := by
  unfold allowed before_c b1Options
  cases mustStack p <;> cases cForbids p <;> cases p.joinder == .concurrent <;>
    cases b1Reaches p <;> cases p.paroleRevoked <;> decide

/-- **Silence can leave a relation the court could not have ordered**: under (b)
and (d), as read here, unpronounced stacking leaves the sentences concurrent
although `allowed` gives only consecutive. -/
theorem silence_may_be_unlawful :
    (allowed { committedAsInmate := true } = [.consecutive] ∧
      sentenceRuns { committedAsInmate := true } none none = .concurrent) ∧
    (allowed { svpAtLater := true } = [.consecutive] ∧
      sentenceRuns { svpAtLater := true } none none = .concurrent) := by
  decide

/-- Taking the cases in the other order satisfies both (c) and (d): the
confinement first, the suspended sentence after it. -/
theorem order_can_satisfy_c_and_d :
    allowed { precedingSuspended := true, svpAtLater := true } = [] ∧
    allowed { laterSuspended := true, svpAtPreceding := true } = [.consecutive] := by
  decide

/-- **(d) and the 10-year ceiling can give two answers.** Two 8-year suspended
felony sentences of a civilly committed predator "shall" run consecutively, and
their cumulative total "shall not exceed 10 years". -/
theorem d_and_ceiling_collide :
    allowed { precedingSuspended := true, laterSuspended := true, svpAtLater := true }
        = [.consecutive] ∧
    felonyProviso (List.replicate 2 { grade := .second, term := 8 * year, supervision := 8 * year })
        = false := by
  decide

/-- **(d) and Penal Code § 3.03(a) give two answers** for two offenses of one
episode tried together: § 3.03(a) alone allows only concurrent sentences, (d)
alone only consecutive ones, and with both (d) is followed here. -/
theorem d_and_303_collide :
    allowed { joinder := .concurrent } = [.concurrent] ∧
    allowed { svpAtLater := true } = [.consecutive] ∧
    allowed { joinder := .concurrent, svpAtLater := true } = [.consecutive] := by
  decide

/-- The other reading of "the maximum period of confinement in jail applicable
to the misdemeanor offenses": the longest that any one of them carries. -/
def highestJail (stack : List Suspended) : Nat :=
  ((misdemeanors stack).map fun s => jailMax s.grade).foldl max 0

/-- **Under that reading the three years would never limit the confinement
terms**: no misdemeanor carries more than a year (Penal Code §§ 12.21, 12.43), so
the jail maximum is always the lower limit. The three years could still limit the
supervision periods and extensions, which the words count (the `#guard` below).
With the maxima added, as here, they can limit the confinement terms too; that
is a reason for the sum, not proof of it. -/
theorem highest_reading_never_reaches_ceiling (stack : List Suspended) :
    highestJail stack < 3 * year := by
  have hg : ∀ g : Grade, g.isMisdemeanor = true → jailMax g ≤ 365 := by
    intro g; cases g <;> decide
  have hf : ∀ (l : List Nat) (b : Nat), b ≤ 365 → (∀ n ∈ l, n ≤ 365) → l.foldl max b ≤ 365 := by
    intro l
    induction l with
    | nil => intro b hb _; exact hb
    | cons x xs ih =>
      intro b hb h
      exact ih (max b x) (Nat.max_le.mpr ⟨hb, h x (by simp)⟩) fun n hn => h n (by simp [hn])
  have : highestJail stack ≤ 365 := by
    refine hf _ 0 (by omega) fun n hn => ?_
    obtain ⟨s, hs, rfl⟩ := List.mem_map.mp hn
    exact hg _ (List.mem_filter.mp hs).2
  unfold year; omega

-- One Class A sentence with a three-year extension: within the highest single
-- maximum, and over the three years all the same.
#guard
  let s := [{ classASuspended with extension := 3 * 365 }]
  decide (confinementTotal s ≤ highestJail s) && decide (ceiling s < supervisionTotal s)

/-- **What is totalled changes the answer**: three stacked Class A sentences of
100 days each, with two years of supervision each, are well within both limits as
terms of confinement and twice the three years as periods of supervision. -/
theorem confinement_and_supervision_differ :
    let s := List.replicate 3 { classASuspended with term := 100, supervision := 2 * year }
    confinementTotal s ≤ min (applicableJail s) (ceiling s) ∧
      supervisionTotal s = 2 * ceiling s := by
  decide

/-! ## 6. Questions for case law -/

namespace CaseLaw

/-- `Relation`. -/
def noPartialCumulation : OpenQuestion where
  sections := [(.CR, "42.08")]
  question := "May a cumulation order run part of a sentence concurrently with another and \
    the rest consecutively?"
  assumed := "No: a later sentence is either concurrent or consecutive (`Relation`)."

def noPartialCumulation_ruling : Ruling noPartialCumulation where
  citation := "Morris v. State, 301 S.W.3d 281, 295-96 (Tex. Crim. App. 2009)"
  opinion := 1637756
  court := .highest
  words := "In that case, we had held the that a trial court was without authority to partially \
    cumulate two twenty-five-year sentences to fashion a thirty-five-year sentence ... In this \
    case, as in Beedy, the trial judge simply did not have the authority to enter the order he did."
  holding := "A trial court has no authority to cumulate part of a sentence; the unlawful part of \
    the order is deleted."
  changed := false
  currency := "Art. 42.08(a) was amended in 2025 only to add (d) to its exceptions; its 'either \
    ... or' words are unchanged."

/-- `sentenceRuns`. -/
def silentRunsConcurrently : OpenQuestion where
  sections := [(.CR, "42.08"), (.CR, "42.09")]
  question := "Art. 42.08(a) says the later judgment 'may either be' consecutive or concurrent. \
    How do the sentences run if none is ordered, and may stacking be added after sentence is \
    pronounced?"
  assumed := "Concurrently where stacking is discretionary, and no (`sentenceRuns`)."

def silentRunsConcurrently_ruling : Ruling silentRunsConcurrently where
  citation := "Moore v. State, 371 S.W.3d 221, 228 (Tex. Crim. App. 2012)"
  opinion := 9812112
  court := .highest
  words := "[w]here the court does not order that two or more sentences in different prosecutions \
    shall be cumulative as permitted by Article 42.08 [ ], the terms of imprisonment \
    automatically run concurrently."
  holding := "With no cumulation order the sentences run concurrently; because a sentence begins \
    when pronounced, an order cannot be added after a sentence pronounced without one."
  changed := false
  currency := "Arts. 42.08(a) and 42.09, Sec. 1 say the same on this; the 2025 amendment added the \
    exception of (d). The words quoted concern cumulation 'as permitted by Article 42.08'; what \
    silence does where stacking is mandatory is `silenceWhereMandatory`."

/-- `sentenceRuns`, `silence_may_be_unlawful`. -/
def silenceWhereMandatory : OpenQuestion where
  sections := [(.CR, "42.08"), (.PE, "3.03")]
  question := "How do the sentences run when nothing is pronounced although art. 42.08(b) or (d) \
    says the judge 'shall order' stacking, or Penal Code § 3.03(c) says the sentences 'run \
    consecutively'?"
  assumed := "Consecutively under § 3.03(c), by its own words; concurrently under (b) and (d), \
    which need an order (`sentenceRuns`)."

theorem silenceWhereMandatory_settled : Settled silenceWhereMandatory := sorry

/-- `sentenceRuns`. -/
def pronouncementControls : OpenQuestion where
  sections := [(.CR, "42.01"), (.CR, "42.03")]
  question := "Art. 42.01, Sec. 1 says the sentence served 'shall be based on the information \
    contained in the judgment'. Which governs when the written judgment differs from the \
    sentence pronounced in the defendant's presence?"
  assumed := "The pronouncement (`sentenceRuns`)."

def pronouncementControls_ruling : Ruling pronouncementControls where
  citation := "Hernandez-Faced v. State, No. 14-21-00658-CR, slip op. at 11 (Tex. \
    App.—Houston [14th Dist.] Feb. 14, 2023)"
  opinion := 9372216
  court := .appeals
  words := "To the extent the written judgment varies from the oral pronouncement of sentence and \
    fine, the oral pronouncement controls."
  holding := "The oral pronouncement controls; the written judgment is modified to match it \
    (following Coffey v. State, 979 S.W.2d 326, 328 (Tex. Crim. App. 1998))."
  changed := false
  currency := "The opinion is from 2023; the 2025 amendments to art. 42.01 added only a Sec. 17 \
    on affirmative findings."

/-- `before_c`. -/
def episodeLimitsDiscretion : OpenQuestion where
  sections := [(.CR, "42.08"), (.PE, "3.03")]
  question := "Art. 42.08(a)'s exceptions name only its own subsections. Does its discretion to \
    stack yield to Penal Code § 3.03(a), under which the sentences 'shall run concurrently'?"
  assumed := "Yes (`before_c`, `Joinder303.concurrent`)."

def episodeLimitsDiscretion_ruling : Ruling episodeLimitsDiscretion where
  citation := "Drain v. State, 540 S.W.3d 637, 641 (Tex. App.—Amarillo 2018)"
  opinion := 6107994
  court := .appeals
  words := "In so mandating, the section limits the trial court's otherwise general authority to \
    dictate whether sentences run concurrently or consecutively ... when sentences must run concurrently under § 3.03(a), a trial court \
    may not order them to operate consecutively."
  holding := "Where § 3.03(a) applies the sentences must run concurrently and may not be stacked."
  changed := false
  currency := "Later amendments to § 3.03 added offenses to its exceptions and left (a)'s rule; \
    art. 42.08(d) (2025) is a separate question (`svpVersusEpisode`)."

/-- `b1Options`. -/
def stackWithoutRevocation : OpenQuestion where
  sections := [(.CR, "42.08"), (.PE, "38.112")]
  question := "For a § 38.112 offense committed on parole that has not been revoked, may the \
    court still stack under art. 42.08(a), or does (b-1)(1) leave only concurrency?"
  assumed := "Only concurrency (`b1Options`)."

theorem stackWithoutRevocation_settled : Settled stackWithoutRevocation := sorry

/-- `before_c`, `d_and_303_collide`. -/
def svpVersusEpisode : OpenQuestion where
  sections := [(.CR, "42.08"), (.PE, "3.03")]
  question := "A civilly committed predator is convicted in one action of two offenses of one \
    episode. Art. 42.08(d) says the sentences run consecutively and Penal Code § 3.03(a) \
    concurrently. Which governs?"
  assumed := "Art. 42.08(d) (`mustStack`)."

theorem svpVersusEpisode_settled : Settled svpVersusEpisode := sorry

/-- `d_and_ceiling_collide`. -/
def svpVersusTenYearCeiling : OpenQuestion where
  sections := [(.CR, "42.08")]
  question := "When (d) requires suspended felony sentences to run consecutively and their total \
    exceeds 10 years, does the ceiling of (a) still bind?"
  assumed := "Both are stated and neither is overridden (`allowed`, `felonyProviso`)."

theorem svpVersusTenYearCeiling_settled : Settled svpVersusTenYearCeiling := sorry

/-- `dApplies`. -/
def svpWhichOffenses : OpenQuestion where
  sections := [(.CR, "42.08")]
  question := "Under (d), with the defendant committed at the time of only one of the offenses, \
    are all 'those offenses' stacked; and must each have been committed on or after 1 September \
    2025?"
  assumed := "All are stacked, and each must be that late (`dApplies`)."

theorem svpWhichOffenses_settled : Settled svpWhichOffenses := sorry

/-- `felonyProviso`, `year`. -/
def cumulativeTotalMeasure : OpenQuestion where
  sections := [(.CR, "42.08")]
  question := "Is 'the cumulative total of suspended sentences' the total of the sentences \
    stacked one after another, or of all suspended together; and how long is a year of it?"
  assumed := "The stacked ones, at 365 days a year (`felonyProviso`, `year`)."

theorem cumulativeTotalMeasure_settled : Settled cumulativeTotalMeasure := sorry

/-- `felonyProviso`, `misdemeanorProviso`, `confinement_and_supervision_differ`. -/
def suspendedTotalQuantity : OpenQuestion where
  sections := [(.CR, "42.08"), (.CR, "42A.752")]
  question := "Is 'the cumulative total of suspended sentences' a total of the suspended terms of \
    confinement or of the periods of community supervision? The words 'including extensions of \
    periods of community supervision' speak of the second."
  assumed := "Terms of confinement against the 10 years and the jail maximum; for misdemeanors the \
    three or four years against the confinement terms and, separately, against the supervision \
    periods with their extensions (`felonyProviso`, `misdemeanorProviso`)."

theorem suspendedTotalQuantity_settled : Settled suspendedTotalQuantity := sorry

/-- `applicableJail`, `highest_reading_never_reaches_ceiling`. -/
def misdemeanorCapAggregation : OpenQuestion where
  sections := [(.CR, "42.08")]
  question := "Is 'the maximum period of confinement in jail applicable to the misdemeanor \
    offenses' the sum of their maxima or the highest single one?"
  assumed := "The sum (`applicableJail`)."

theorem misdemeanorCapAggregation_settled : Settled misdemeanorCapAggregation := sorry

/-- `creditDays`, `appealCreditDays`. -/
def creditDayCounting : OpenQuestion where
  sections := [(.CR, "42.03"), (.CR, "42.09")]
  question := "How are days of credit counted: does a part day count, and is the day of sentence \
    (or of the appeal's disposition) part of the credit?"
  assumed := "Each day any part of which was spent counts once, from the arrest day up to but \
    not including the day of sentence; on appeal, from the day of sentence up to but not \
    including the disposition (`creditDays`, `appealCreditDays`)."

theorem creditDayCounting_settled : Settled creditDayCounting := sorry

/-- `creditDays`. -/
def creditWindowOtherPlaces : OpenQuestion where
  sections := [(.CR, "42.03")]
  question := "Sec. 2(a) puts 'from the time of his arrest and confinement until his sentence by \
    the trial court' in subdivision (1) only. Is time under (a)(2) or (a)(3) credited when it \
    falls outside that window?"
  assumed := "No: it is counted in the same window (`creditDays`)."

theorem creditWindowOtherPlaces_settled : Settled creditWindowOtherPlaces := sorry

/-- `a2`. -/
def conditionReachesTdcjFacility : OpenQuestion where
  sections := [(.CR, "42.03"), (.GV, "493.009")]
  question := "In Sec. 2(a)(2), do 'as a condition of deferred adjudication' and 'if the \
    defendant successfully completes' limit credit for the § 493.009 facility, or only for \
    'another court-ordered residential program'?"
  assumed := "Both (`a2`)."

theorem conditionReachesTdcjFacility_settled : Settled conditionReachesTdcjFacility := sorry

/-- `jail_sentence_no_appeal_credit`. -/
def jailSentenceAppealCredit : OpenQuestion where
  sections := [(.CR, "42.03"), (.CR, "42.09")]
  question := "Sec. 3 reaches a defendant retained in jail under art. 42.09, Sec. 7, who has a \
    TDCJ sentence. Is a defendant with a jail sentence, held in jail pending appeal, owed that \
    credit?"
  assumed := "Not under art. 42.03 (`appealCreditDays`)."

theorem jailSentenceAppealCredit_settled : Settled jailSentenceAppealCredit := sorry

end CaseLaw

end TxLaw.Rules.CR.JudgmentCreditAndCumulation
