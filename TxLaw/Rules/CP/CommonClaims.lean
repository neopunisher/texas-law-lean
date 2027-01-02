import TxLaw.Rules.Core

/-!
# Common civil claims: CPRC §§ 74.351, 101.021, 101.106, 38.001; Family Code § 161.001

From the official text (current through 2025), with earlier words taken from the
enrolled bills in `data/raw/session-laws/` or from opinions that quote them.

**What is computed.**
* § 74.351 (§ 1): whether a claim is a health care liability claim
  (§ 74.001(a)(13)); the day the expert report is due (dated: from the filing of
  the claim before September 1, 2013, from each defendant's answer after); what
  a motion under (b) must do (deny, extension allowed, dismiss with fees); the
  30-day cure; the discovery stay of (s); interlocutory appeal (§ 51.014(a)(9)).
* § 101.021 (§ 2): whether governmental immunity is waived, by the vehicle route
  or the property route, with premise defects (§ 101.022) and the school
  district, tax, emergency, police and fire, riot, intentional-tort and
  attractive-nuisance exclusions (§§ 101.051, 101.055, 101.057, 101.059).
* § 101.106 (§ 3): who is out of the suit, and whether the governmental unit can
  still be sued; the 1985 text for suits filed before September 1, 2003.
* § 38.001 (§ 4): whether attorney's fees are owed, against whom (dated:
  "individual or corporation" before September 1, 2021), with § 38.002, § 38.006
  and the evidence a fee award needs.
* FA § 161.001 (§ 5): each termination ground, its letter and whether it was in
  force, matters that are no evidence under (c), and whether the court may order
  termination.

Glosses that come from cases are named where they are used. They are cited for
the reader and were not machine-checked against the opinions.

**No computable rule.** Best interest (§ 161.001(b)(2)) has no formula in the
statute (the *Holley* factors are not exhaustive), so it is taken as the
factfinder's finding. Whether a report's deficiencies can be cured is a judgment:
§ 74.351(c) says the court "may" grant the extension, *Scoresby v. Santillan*,
346 S.W.3d 546, 549 (Tex. 2011), says it must when they are curable, and the
result here says only that an extension is available. The amount of a reasonable
fee is for the factfinder.

**Not modelled.** Former art. 4590i § 13.01 (actions commenced before
September 1, 2003); qualifications of experts under §§ 74.401–.403 beyond the
profession of a causation author; the preliminary determination of § 74.353 beyond the later
date it sets; damages caps (§ 101.023), notice (§ 101.101), discretionary acts
(§ 101.056), road signs (§ 101.060), legislative, judicial and state military
functions (§§ 101.052–101.054), 9-1-1 service (§ 101.062) and the other
exclusions of subchapter C not listed above; Transportation Code §§ 452.056(d) and
452.0561(c), which limit a transit contractor's liability to what the authority's
would be and which *Fort Worth Transportation Authority v. Rodriguez*, 547 S.W.3d
830 (Tex. 2018), read to give the contractor's employee the protection of
§ 101.106 (here `isEmployee` follows § 101.001(2), so a contractor's employee is
not one); fees under a contract's own clause or other statutes; sufficiency review on appeal; conservatorship, procedure and deadlines
in termination suits; how the pre-2005 lettering of § 161.001 read beyond the
grounds here. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.CommonClaims

def cites : List (Code × String) :=
  [(.CP, "74.351"), (.CP, "74.001"), (.CP, "74.353"), (.CP, "51.014"),
   (.CP, "101.001"), (.CP, "101.021"), (.CP, "101.022"), (.CP, "101.025"),
   (.CP, "101.051"), (.CP, "101.055"), (.CP, "101.057"), (.CP, "101.059"),
   (.CP, "101.106"),
   (.CP, "38.001"), (.CP, "38.002"), (.CP, "38.006"),
   (.FA, "161.001"), (.GV, "311.014")]

#guard citesExist cites

/-- Sections for which earlier words are applied by date. -/
def versioned : List (Code × String) :=
  [(.CP, "74.351"), (.CP, "74.001"), (.CP, "101.106"), (.CP, "38.001"), (.FA, "161.001")]

/-! ## 0. Counting days -/

/-- Gov't Code § 311.014(b): a period whose last day is "a Saturday, Sunday, or
legal holiday" runs to "the next day that is not". The holidays are a fact. -/
def rollForward (holidays : List Day) (d : Day) : Day :=
  d.rollPast fun x => isWeekend x || holidays.contains x

/-! ## 1. CPRC § 74.351: the expert report -/

inductive Defendant where
  /-- § 74.001(a)(23). -/
  | physician
  /-- § 74.001(a)(12): licensed or chartered to provide health care, with its
  officers, owners, and employees and agents acting in scope. -/
  | healthCareProvider
  | other
  deriving DecidableEq, Repr

/-- The seven considerations for a safety claim, *Ross v. St. Luke's Episcopal
Hospital*, 462 S.W.3d 496 (Tex. 2015). Not exclusive. -/
structure SafetyFacts where
  /-- The negligence occurred while the defendant performed tasks meant to protect patients. -/
  protectingPatients : Bool := false
  /-- The injury occurred where patients might be while receiving care. -/
  wherePatientsReceiveCare : Bool := false
  claimantSeekingOrReceivingCare : Bool := false
  claimantProvidingCare : Bool := false
  professionalSafetyStandard : Bool := false
  instrumentUsedInHealthCare : Bool := false
  requiredByAgencyOrAccreditor : Bool := false
  deriving DecidableEq, Repr

def SafetyFacts.count (s : SafetyFacts) : Nat :=
  [s.protectingPatients, s.wherePatientsReceiveCare, s.claimantSeekingOrReceivingCare,
   s.claimantProvidingCare, s.professionalSafetyStandard, s.instrumentUsedInHealthCare,
   s.requiredByAgencyOrAccreditor].countP (· == true)

/-- The facts a claim rests on. The theory pleaded (tort, contract, § 1983,
premises, battery) is deliberately not a field: the facts decide (*Yamada v.
Friend*, 335 S.W.3d 192 (Tex. 2010)). -/
structure ClaimFacts where
  defendant : Defendant
  /-- Proving or refuting the claim takes medical or health-care expert testimony
  (*Texas West Oaks v. Williams*, 2012). -/
  healthExpertNeeded : Bool := false
  /-- The acts complained of were done, or should have been done, to or for a
  patient during care, treatment or confinement (§ 74.001(a)(10)). -/
  duringPatientCare : Bool := false
  /-- A standard of medical or health care would bear on whether those acts were
  wrongful. `false`: an assault no care could involve, or a doctor's letter whose
  medicine has nothing to do with the injury (*Leibman v. Waldroup*, 2025). -/
  careStandardBears : Bool := true
  /-- A duty the license, accreditation or program certification requires (§ 74.001(a)(24)). -/
  professionalOrAdministrativeService : Bool := false
  safety : SafetyFacts := {}
  injuryOrDeath : Bool := true
  /-- An employee's (or surviving spouse's or heir's) suit against the employer
  under Labor Code § 406.033(a) or § 408.001(b). -/
  employeeAgainstEmployer : Bool := false
  /-- When the cause of action accrued, if before September 1, 2015; the employee
  exclusion (H.B. 1403) reaches only later ones. -/
  accrued : Option Day := none
  deriving DecidableEq, Repr

/-- § 74.001(a)(13): "a cause of action against a health care provider or
physician for treatment, lack of treatment, or other claimed departure from
accepted standards of medical care, or health care, or safety or professional or
administrative services directly related to health care, which proximately
results in injury to or death of a claimant". How many *Ross* factors make a
safety claim is `CaseLaw.rossWeight`. The exclusion of employee suits applies to
causes accruing on or after September 1, 2015. -/
def isHealthCareLiabilityClaim (c : ClaimFacts) : Bool :=
  c.defendant != .other && c.injuryOrDeath &&
  !(c.employeeAgainstEmployer &&
    (match c.accrued with | some a => decide (date 2015 9 1 ≤ a) | none => true)) &&
  (c.healthExpertNeeded || (c.duringPatientCare && c.careStandardBears) ||
   c.professionalOrAdministrativeService || decide (2 ≤ c.safety.count))

/-- A claim against someone who is neither physician nor provider is never one. -/
theorem nonprovider_not_hclc (c : ClaimFacts) (h : c.defendant = .other) :
    isHealthCareLiabilityClaim c = false := by
  simp [isHealthCareLiabilityClaim, h]

inductive Profession where
  | physician | dentist | podiatrist | chiropractor | nurse | other
  deriving DecidableEq, Repr

/-- One document served as a report. -/
structure Report where
  served : Day
  cvServed : Bool := true
  /-- It states an expert's opinion that the claim has merit. -/
  opinesClaimHasMerit : Bool := true
  implicatesDefendant : Bool := true
  /-- (r)(6): the applicable standard of care. -/
  statesStandard : Bool := true
  /-- (r)(6): how the care failed to meet it. -/
  statesBreach : Bool := true
  /-- (r)(6): how and why that failure caused the harm, not a bare conclusion. -/
  explainsCausation : Bool := true
  author : Profession := .physician
  /-- Qualified under § 74.401 or § 74.402 to speak to the standard of care. -/
  qualifiedOnStandard : Bool := true
  /-- Qualified under the Rules of Evidence to speak to causation. -/
  qualifiedOnCausation : Bool := true
  deriving DecidableEq, Repr

/-- (r)(5)(C)–(F): who may give the causation opinion. (F), chiropractors, was
added for actions commenced on or after September 1, 2023 (S.B. 2171). -/
def causationAuthorOk (defendantIs : Profession) (commenced : Day) (r : Report) : Bool :=
  r.qualifiedOnCausation &&
  (r.author == .physician ||
   (r.author == .dentist && defendantIs == .dentist) ||
   (r.author == .podiatrist && defendantIs == .podiatrist) ||
   (r.author == .chiropractor && defendantIs == .chiropractor &&
      decide (date 2023 9 1 ≤ commenced)))

/-- One defendant's motion under (b). -/
structure ReportCase where
  claim : ClaimFacts
  /-- The day this claim was first filed against this defendant. A later amended
  petition on the same facts does not restart it. -/
  filed : Day
  /-- This defendant's original answer, if filed. -/
  answered : Option Day := none
  /-- A date the affected parties agreed to in writing (a). -/
  agreedDeadline : Option Day := none
  /-- The later date set by § 74.353 (actions from September 1, 2021). -/
  preliminaryDeadline : Option Day := none
  /-- Days an appellate court stayed the report deadline (*In re LCS SP*, 2022). -/
  daysStayed : Nat := 0
  holidays : List Day := []
  defendantIs : Profession := .physician
  reports : List Report := []
  /-- The day this defendant objected to the report's sufficiency, if it did. -/
  objected : Option Day := none
  /-- If the court has already granted the one 30-day extension of (c), the day
  it ends (see `extensionEnds`). -/
  cureDeadline : Option Day := none
  /-- The day the motion is decided. -/
  decided : Day
  /-- The day the action (the suit) was commenced, when earlier than `filed`: a
  defendant added to a pending suit. H.B. 658, S.B. 232 and S.B. 2171 each apply
  "only to an action commenced on or after" their dates. H.B. 4 (2003) is read
  the same way; its enrolled words were not checked. -/
  commenced : Option Day := none

/-- The day that chooses the text of § 74.351. -/
def ReportCase.actionCommenced (c : ReportCase) : Day := c.commenced.getD c.filed

/-- The 120th day, (a). Dated:
* 2003 text: "after the date the claim was filed"; 2005 (H.B. 2645): "after the
  date the original petition was filed". Both count from `filed`.
* actions commenced on or after September 1, 2013 (H.B. 658): "after the date
  each defendant's original answer is filed". `none` while there is no answer. -/
def statutoryDeadline (c : ReportCase) : Option Day :=
  let anchor := if date 2013 9 1 ≤ c.actionCommenced then c.answered else some c.filed
  anchor.map fun a => rollForward c.holidays (a.plus (120 + c.daysStayed))

/-- The day the report is due: the statutory day, or a later agreed or
§ 74.353 date. -/
def reportDeadline (c : ReportCase) : Option Day :=
  (statutoryDeadline c).map fun d =>
    let later (a : Day) (b : Option Day) := match b with
      | some x => if a < x then x else a
      | none => a
    later (later d c.agreedDeadline)
      (if date 2021 9 1 ≤ c.actionCommenced then c.preliminaryDeadline else none)

def Report.qualifies (r : Report) : Bool := r.opinesClaimHasMerit && r.implicatesDefendant

/-- A document good enough to be cured: timely, an expert's opinion that the
claim has merit, implicating this defendant (*Scoresby v. Santillan*, 346 S.W.3d
546 (Tex. 2011)). Anything less counts as no report. -/
def curableReports (c : ReportCase) : List Report :=
  c.reports.filter fun r => r.qualifies && match reportDeadline c with
    | some d => decide (r.served ≤ d)
    | none => true

/-- The reports the motion is judged on: those timely served and, when such a one
earned the extension, those served by the day it ends. -/
def consideredReports (c : ReportCase) : List Report :=
  if (curableReports c).isEmpty then []
  else curableReports c ++ c.reports.filter fun r => r.qualifies &&
    match c.cureDeadline with
    | some d => decide (r.served ≤ d)
    | none => false

/-- (i), (r)(6), (l): the reports read together cover standard of care,
breach and causation, each from a qualified author, with a CV. Only reports
served with their CVs count toward this: (a) wants a CV "of each expert listed
in the report", and (i) lets separate reports satisfy "any requirement", so a
superseded report without one does not spoil a complete one. One adequately
reported theory is enough for the whole claim against the defendant (*Certified
EMS v. Potts*, 2013). For a claim that is only vicarious, "defendant" in the
report means the person whose conduct is complained of (*Gardner v. U.S.
Imaging*, 2008). -/
def isAdequate (c : ReportCase) : Bool :=
  let rs := (consideredReports c).filter (·.cvServed)
  rs.any (fun r => r.statesStandard && r.qualifiedOnStandard) &&
  rs.any (fun r => r.statesBreach && r.qualifiedOnStandard) &&
  rs.any (fun r => r.explainsCausation && causationAuthorOk c.defendantIs c.actionCommenced r)

/-- (a), last sentence: objections are due "not later than the later of the 21st
day after the date the report is served or the 21st day after the date the
defendant's answer is filed". `none` while there is no answer: the later of the
two days is not yet known. Before the 2013 text: 21 days after service. -/
def objectionDeadline (c : ReportCase) (r : Report) : Option Day :=
  let fromService := r.served.plus 21
  let day :=
    if date 2013 9 1 ≤ c.actionCommenced then
      c.answered.map fun a => fromService.later (a.plus 21)
    else some fromService
  day.map (rollForward c.holidays)

/-- "failing which all objections are waived": no objection by the deadline,
once the deadline has passed. -/
def objectionsWaived (c : ReportCase) : Bool :=
  (consideredReports c).all fun r => match objectionDeadline c r with
    | none => false
    | some d => match c.objected with
      | some o => decide (d < o)
      | none => decide (d < c.decided)

inductive Disposition where
  /-- § 74.351 does not reach the case: not a health care liability claim, or
  an action commenced before September 1, 2003 (art. 4590i governs). -/
  | notGoverned
  /-- The 120 days, or the extension already granted under (c), have not run out. -/
  | reportNotYetDue
  | motionDenied
  /-- The court "may grant one 30-day extension" or may dismiss. *Scoresby*:
  it must grant it if the deficiencies are curable, which is not computed. -/
  | extensionAvailable
  /-- (b): dismissal with prejudice, and fees and costs. -/
  | dismissedWithFees
  deriving DecidableEq, Repr

/-- What the court must or may do with a motion under (b), (c) and (l). -/
def dispose (c : ReportCase) : Disposition :=
  if c.actionCommenced < date 2003 9 1 ∨ isHealthCareLiabilityClaim c.claim = false
  then .notGoverned
  else if isAdequate c then .motionDenied
  else if !(curableReports c).isEmpty && objectionsWaived c then .motionDenied
  else match reportDeadline c with
    | none => .reportNotYetDue
    | some d =>
      if c.decided ≤ d then .reportNotYetDue
      else if (curableReports c).isEmpty then .dismissedWithFees
      else match c.cureDeadline with
        | some e => if c.decided ≤ e then .reportNotYetDue else .dismissedWithFees
        | none => .extensionAvailable

/-- (b): the court "shall, subject to Subsection (c), enter an order that" both
"awards ... reasonable attorney's fees and costs" (1) and "dismisses the claim"
with prejudice (2): fees are mandatory with dismissal. -/
def feesToDefendant (c : ReportCase) : Bool := dispose c == .dismissedWithFees

/-- (c): the day the one 30-day extension ends. If notice of the ruling comes
"after the applicable deadline has passed", the 30 days run from the notice. -/
def extensionEnds (deadline noticed : Day) (holidays : List Day := []) : Day :=
  rollForward holidays ((if deadline < noticed then noticed else deadline).plus 30)

inductive Discovery where
  | writtenDiscovery192 | depositionOnWrittenQuestions | nonpartyDiscovery205
  | oralDeposition | presuitDeposition
  deriving DecidableEq, Repr

/-- (s): until the report is served, "all discovery ... is stayed except for the
acquisition by the claimant of information" that is "related to the patient's
health care", by (1) written discovery,
(2) depositions on written questions, (3) discovery from nonparties. The stay
reaches a presuit deposition of a potential defendant (*In re Jorden*, 2008), and
(3) does not reach a provider against whom a health care claim is contemplated
and on whom no report has been served (*In re Turner*, 2019). Operating policies
are not "related to the patient's health care" (*In re LCS SP*, 2022). -/
def discoveryAllowed (method : Discovery) (reportServed : Bool)
    (aboutPatientsCare : Bool) (fromPotentialDefendantProvider : Bool := false)
    (byClaimant : Bool := true) : Bool :=
  reportServed ||
  (byClaimant && aboutPatientsCare && match method with
    | .writtenDiscovery192 | .depositionOnWrittenQuestions => true
    | .nonpartyDiscovery205 => !fromPotentialDefendantProvider
    | .oralDeposition | .presuitDeposition => false)

/-- (k), (t): may any party use the report? Only if the claimant has used it for
something besides meeting (a). -/
def reportUsable (claimantUsedItOtherwise : Bool) : Bool := claimantUsedItOtherwise

/-- § 51.014(a)(9): an order denying "all or part of the relief sought by a
motion under Section 74.351(b)" may be appealed, "except that an appeal may not
be taken from an order granting an extension". When no report at all was served
the denial may be appealed even though the order also grants an extension
(*Badiga v. Lopez*, 274 S.W.3d 681 (Tex. 2009)); when a deficient report was
served it may not (*Ogletree v. Matthews*, 2007). -/
def denialAppealable (deniesDismissal grantsExtension reportServed : Bool) : Bool :=
  deniesDismissal && !(grantsExtension && reportServed)

section Examples

/-- A nurse's negligence during a hospital stay; petition filed 2015, answered. -/
def noReportCase : ReportCase :=
  { claim := { defendant := .healthCareProvider, duringPatientCare := true },
    filed := date 2015 3 2, answered := some (date 2015 4 1), decided := date 2015 12 1 }

example : reportDeadline noReportCase = some (date 2015 7 30) := by decide
example : dispose noReportCase = .dismissedWithFees := by decide
example : dispose { noReportCase with decided := date 2015 6 1 } = .reportNotYetDue := by decide

/-- A timely report that says nothing adequate about causation may be cured once. -/
def weakReport : Report := { served := date 2015 7 1, explainsCausation := false }

example : dispose { noReportCase with reports := [weakReport], objected := some (date 2015 7 10) }
    = .extensionAvailable := by decide
/-- With no timely objection the same report stands. -/
example : dispose { noReportCase with reports := [weakReport] } = .motionDenied := by decide
/-- A nurse cannot give the causation opinion. -/
def nurseCausation : Report := { served := date 2015 7 1, author := .nurse }
example : dispose { noReportCase with reports := [nurseCausation], objected := some (date 2015 7 10) }
    = .extensionAvailable := by decide
/-- A thank-you letter is no report: no extension, and no objection is needed. -/
example : dispose { noReportCase with
    reports := [{ served := date 2015 7 1, opinesClaimHasMerit := false }] }
    = .dismissedWithFees := by decide
/-- After the one extension, a cured report is judged; a still-deficient one is dismissed. -/
def cured : Report := { served := date 2015 9 1 }
def afterExtension : ReportCase :=
  { noReportCase with reports := [weakReport], objected := some (date 2015 7 10),
                      cureDeadline := some (date 2015 9 15) }
example : dispose { afterExtension with reports := [weakReport, cured] } = .motionDenied := by
  decide
example : dispose afterExtension = .dismissedWithFees := by decide
/-- While the 30 days are still running there is nothing to dismiss for. -/
example : dispose { afterExtension with decided := date 2015 9 15 } = .reportNotYetDue := by
  decide
/-- A first report without a CV does not spoil a complete one served in time. -/
example : dispose { afterExtension with
    reports := [{ served := date 2015 7 1, cvServed := false }, cured] } = .motionDenied := by
  decide
/-- Alone, it is a deficient report. -/
example : dispose { noReportCase with
    reports := [{ served := date 2015 7 1, cvServed := false }],
    objected := some (date 2015 7 10) } = .extensionAvailable := by decide
/-- With no answer filed, no objection is waived and no report is due. -/
example : dispose { noReportCase with answered := none, reports := [weakReport] }
    = .reportNotYetDue := by decide
/-- A doctor added in 2014 to a suit commenced in June 2013: the old text, so the
120 days run from filing. -/
example : dispose { noReportCase with
    commenced := some (date 2013 6 3), filed := date 2014 1 15,
    answered := some (date 2014 2 10), decided := date 2014 5 20 }
    = .dismissedWithFees := by decide
/-- The stay's exception is the claimant's alone. -/
example : discoveryAllowed .writtenDiscovery192 false true = true := by decide
example : discoveryAllowed .writtenDiscovery192 false true (byClaimant := false) = false := by
  decide
/-- Before 2013 the 120 days ran from filing. -/
example : reportDeadline { noReportCase with filed := date 2008 3 3 }
    = some (date 2008 7 1) := by decide

end Examples

/-- Outside § 74.001(a)(13), § 74.351 requires nothing. -/
theorem not_hclc_not_governed (c : ReportCase)
    (h : isHealthCareLiabilityClaim c.claim = false) : dispose c = .notGoverned := by
  simp [dispose, h]

/-! ## 2. CPRC § 101.021: waiver of governmental immunity

§ 101.025(a): "Sovereign immunity to suit is waived and abolished to the extent
of liability created by this chapter." -/

inductive Harm where
  | propertyDamage | personalInjury | death
  deriving DecidableEq, Repr

/-- How tangible personal property figures in the injury. -/
inductive PropertyRole where
  | none
  /-- An employee put it to use and that use did the harm. -/
  | usedByEmployee
  /-- The thing's own condition did the harm, including equipment lacking an
  integral safety part (*Lowe v. Texas Tech*, 1976). -/
  | defectiveCondition
  /-- The unit only provided it or let someone else use it (*San Antonio State
  Hospital v. Cowan*, 2004). -/
  | onlySupplied
  /-- The complaint is that it was not used (*Kerrville State Hospital v. Clark*, 1996). -/
  | notUsed
  /-- It was only the setting and did not cause the harm (*Dallas MHMR v. Bossley*, 1998). -/
  | onlySetting
  /-- Information or records: not tangible property. -/
  | information
  deriving DecidableEq, Repr

structure Premises where
  /-- The claimant paid to use the premises. -/
  paidForUse : Bool := false
  tollRoad : Bool := false
  /-- "excavations or obstructions on highways, roads, or streets" (§ 101.022(b)). -/
  specialDefect : Bool := false
  unreasonableRisk : Bool := true
  unitActuallyKnew : Bool
  unitShouldHaveKnown : Bool := false
  claimantKnew : Bool := false
  failedToWarnOrMakeSafe : Bool := true
  /-- Recreational use of the property (CPRC ch. 75). -/
  recreationalUse : Bool := false
  grossNegligenceOrMalice : Bool := false
  deriving DecidableEq, Repr

/-- § 101.022: a licensee's duty, unless the claimant paid (not on a toll road,
(c)) or the defect is special, when the unit also answers for what it should
have known. For recreational users, gross negligence or malice is needed (*State
v. Shumake*, 199 S.W.3d 279 (Tex. 2006)). -/
def premisesDutyBreached (p : Premises) : Bool :=
  p.unreasonableRisk && p.failedToWarnOrMakeSafe &&
  (if p.specialDefect || (p.paidForUse && !p.tollRoad)
   then p.unitActuallyKnew || p.unitShouldHaveKnown
   else p.unitActuallyKnew && !p.claimantKnew) &&
  (!p.recreationalUse || p.grossNegligenceOrMalice)

/-- § 101.055(2), when the employee was answering an emergency. -/
structure Emergency where
  /-- A law or ordinance governs the emergency action taken. -/
  governedByLaw : Bool
  compliedWithLaw : Bool := false
  consciousIndifferenceOrRecklessness : Bool := false
  deriving DecidableEq, Repr

/-- "if the action is in compliance with the laws and ordinances applicable to
emergency action, or in the absence of such a law or ordinance, if the action is
not taken with conscious indifference or reckless disregard". -/
def Emergency.excluded (e : Emergency) : Bool :=
  if e.governedByLaw then e.compliedWithLaw else !e.consciousIndifferenceOrRecklessness

structure TortFacts where
  harm : Harm
  /-- § 101.001(2): paid, not an independent contractor, and the unit has the
  right to control the details. -/
  paidEmployee : Bool := true
  independentContractor : Bool := false
  unitControlsDetails : Bool := true
  /-- § 101.001(5): performing the duties of the job or a lawfully assigned task. -/
  onAssignedWork : Bool := true
  /-- A wrongful or negligent act or omission of the employee, negligence per se
  included (*City of Houston v. Manning*, 2025). -/
  employeeAtFault : Bool
  proximateCause : Bool := true
  /-- A motor-driven vehicle or motor-driven equipment is involved. -/
  motorDriven : Bool := false
  /-- The employee was operating or using it (*LeLeaux v. Hamshire-Fannett ISD*, 1992). -/
  employeeOperatedIt : Bool := false
  /-- It did the harm and was not merely where the harm happened. -/
  itCausedHarm : Bool := false
  /-- § 101.001(4): river-authority floodgate equipment, or medical equipment in a hospital. -/
  excludedEquipment : Bool := false
  /-- Official immunity: the act was discretionary (not a matter of purely medical
  judgment, *Kassen v. Hatley*, 1994) ... It reaches the vehicle route and a claim
  for an employee's use of property (see `vehicleRoute`, `propertyRoute`). -/
  discretionaryAct : Bool := false
  /-- ... and a reasonably prudent official could have thought it justified. -/
  objectiveGoodFaith : Bool := false
  property : PropertyRole := .none
  premises : Option Premises := none
  /-- The factfinder found the unit in a joint enterprise with another (agreement,
  common purpose, community of pecuniary interest, equal right of control), and
  these are the facts of the other's duty as to the premises defect (*Tex. Dep't
  of Transp. v. Able*, 35 S.W.3d 608 (Tex. 2000)). -/
  jointVenturerDefect : Option Premises := none
  emergency : Option Emergency := none
  /-- The claim arises "from the failure to provide or the method of providing
  police or fire protection", § 101.055(3). -/
  policeOrFireMethod : Bool := false
  /-- "arising out of assault, battery, false imprisonment, or any other intentional tort". -/
  intentionalTort : Bool := false
  /-- The unit is a school district or a junior college district, § 101.051. -/
  schoolOrJuniorCollegeDistrict : Bool := false
  /-- What is motor-driven is a motor vehicle, not other motor-driven equipment
  (matters only under § 101.051). -/
  motorVehicle : Bool := true
  /-- "arising in connection with the assessment or collection of taxes", § 101.055(1). -/
  taxAssessmentOrCollection : Bool := false
  /-- "connected with any act or omission arising out of civil disobedience, riot,
  insurrection, or rebellion", § 101.057(1). -/
  civilDisobedienceOrRiot : Bool := false
  /-- "based on the theory of attractive nuisance", § 101.059. -/
  attractiveNuisance : Bool := false
  deriving DecidableEq, Repr

def TortFacts.actorIsEmployee (f : TortFacts) : Bool :=
  f.paidEmployee && !f.independentContractor && f.unitControlsDetails

def TortFacts.officiallyImmune (f : TortFacts) : Bool :=
  f.discretionaryAct && f.objectiveGoodFaith && f.onAssignedWork

/-- §§ 101.055, 101.057, 101.059: "This chapter does not apply". § 101.057(1)
reaches a claim for "injury or death", not for property damage. -/
def excludedClaim (f : TortFacts) : Bool :=
  f.intentionalTort || f.policeOrFireMethod || f.taxAssessmentOrCollection ||
  f.attractiveNuisance || (f.civilDisobedienceOrRiot && f.harm != .propertyDamage) ||
  (match f.emergency with | some e => e.excluded | none => false)

/-- § 101.021(1): damage, injury or death proximately caused by an employee in
scope, arising "from the operation or use of a motor-driven vehicle or
motor-driven equipment", where "the employee would be personally liable to the
claimant" (so the employee's official immunity is the unit's too, *DeWitt v.
Harris County*, 1995). -/
def vehicleRoute (f : TortFacts) : Bool :=
  f.actorIsEmployee && f.onAssignedWork && f.employeeAtFault && f.proximateCause &&
  f.motorDriven && f.employeeOperatedIt && f.itCausedHarm && !f.excludedEquipment &&
  !f.officiallyImmune

/-- § 101.021(2): "personal injury and death so caused by a condition or use of
tangible personal or real property if the governmental unit would, were it a
private person, be liable to the claimant according to Texas law". Not property
damage.
* A claim for an employee's use of property is the employee's tort imputed to the
  unit, so the employee's official immunity defeats it (*DeWitt v. Harris
  County*, 904 S.W.2d 650, 654; *City of Mesquite v. Wagner* (Tex. 2025)). The
  words "personally liable" are only in (1)(B): this part rests on those cases'
  reading of liability "according to Texas law", not on words of (2).
* A premises defect rests on the unit's own duty, not on any employee's act or
  immunity (*Able*), and a private joint venturer answers for the other
  venturer's negligence, so the unit does too (*Able*).
* "so caused" is by the act or negligence "of an employee acting within his scope
  of employment", for a thing's defective condition as for its use (premises
  defects are treated as above). -/
def propertyRoute (f : TortFacts) : Bool :=
  f.harm != .propertyDamage && f.proximateCause &&
  ((f.actorIsEmployee && f.onAssignedWork && f.employeeAtFault &&
     ((f.property == .usedByEmployee && !f.officiallyImmune) ||
      f.property == .defectiveCondition)) ||
   (match f.premises with | some p => premisesDutyBreached p | none => false) ||
   (match f.jointVenturerDefect with | some p => premisesDutyBreached p | none => false))

/-- Is the governmental unit's immunity waived by § 101.021? § 101.051: "Except
as to motor vehicles, this chapter does not apply to a school district or to a
junior college district." A choice: what is left for such a district is the
vehicle route with a motor vehicle (`CaseLaw.schoolDistrictMotorVehicle`). -/
def immunityWaived (f : TortFacts) : Bool :=
  !excludedClaim f &&
  (if f.schoolOrJuniorCollegeDistrict then vehicleRoute f && f.motorVehicle
   else vehicleRoute f || propertyRoute f)

/-- Property damage is reached only through a vehicle or motor-driven equipment. -/
theorem property_damage_needs_vehicle (f : TortFacts) (h : f.harm = .propertyDamage)
    (w : immunityWaived f = true) : f.motorDriven = true := by
  simp [immunityWaived, vehicleRoute, propertyRoute, h] at w
  grind

theorem intentional_tort_not_waived (f : TortFacts) (h : f.intentionalTort = true) :
    immunityWaived f = false := by
  simp [immunityWaived, excludedClaim, h]

section Examples

def busCrash : TortFacts :=
  { harm := .personalInjury, employeeAtFault := true, motorDriven := true,
    employeeOperatedIt := true, itCausedHarm := true }

example : immunityWaived busCrash = true := by decide
/-- A parked bus nobody was operating (*LeLeaux*). -/
example : immunityWaived { busCrash with employeeOperatedIt := false } = false := by decide
/-- An officer in an emergency who obeyed the applicable laws. -/
example : immunityWaived { busCrash with
    emergency := some { governedByLaw := true, compliedWithLaw := true } } = false := by decide
/-- An extension cord treated as a premise defect the unit did not know of (*Sampson*, 2016). -/
def extensionCord : Premises := { unitActuallyKnew := false, unitShouldHaveKnown := true }
example : immunityWaived
    { harm := .personalInjury, employeeAtFault := true, premises := some extensionCord }
    = false := by decide
/-- A failure to give a drug is non-use. -/
example : immunityWaived { harm := .death, employeeAtFault := true, property := .notUsed }
    = false := by decide
/-- A police dog used in good faith (*Wagner*). -/
def dogBite : TortFacts :=
  { harm := .personalInjury, employeeAtFault := true, property := .usedByEmployee,
    discretionaryAct := true, objectiveGoodFaith := true }
example : immunityWaived dogBite = false := by decide
example : immunityWaived { dogBite with objectiveGoodFaith := false } = true := by decide
/-- The other venturer knew of the defect and the claimant did not (*Able*). -/
def ventureDefect : TortFacts :=
  { harm := .death, employeeAtFault := false,
    jointVenturerDefect := some { unitActuallyKnew := true } }
example : immunityWaived ventureDefect = true := by decide
/-- A contractor's fault, or an employee's off the job, causes nothing "so". -/
def badChair : TortFacts :=
  { harm := .personalInjury, employeeAtFault := true, property := .defectiveCondition }
example : immunityWaived badChair = true := by decide
example : immunityWaived { badChair with independentContractor := true } = false := by decide
example : immunityWaived { badChair with onAssignedWork := false } = false := by decide
/-- A school district answers for its bus, not for its premises or a mower. -/
example : immunityWaived { busCrash with schoolOrJuniorCollegeDistrict := true } = true := by
  decide
example : immunityWaived
    { harm := .personalInjury, employeeAtFault := true,
      premises := some { unitActuallyKnew := true }, schoolOrJuniorCollegeDistrict := true }
    = false := by decide
example : immunityWaived { busCrash with
    schoolOrJuniorCollegeDistrict := true, motorVehicle := false } = false := by decide
/-- Riot (injury, not property damage), taxes and attractive nuisance. -/
example : immunityWaived { busCrash with civilDisobedienceOrRiot := true } = false := by decide
example : immunityWaived { busCrash with
    harm := .propertyDamage, civilDisobedienceOrRiot := true } = true := by decide
example : immunityWaived { busCrash with taxAssessmentOrCollection := true } = false := by decide
example : immunityWaived { busCrash with attractiveNuisance := true } = false := by decide

end Examples

/-! ## 3. CPRC § 101.106: election of remedies -/

inductive Theory where
  /-- Any common-law tort, intentional ones and ones for which immunity is not
  waived included: all are "under this chapter" and "could have been brought
  under" it (*Mission Consolidated ISD v. Garcia*, 2008; *Franka v. Velasco*, 2011). -/
  | commonLawTort
  /-- A statute with its own waiver of immunity. -/
  | statutoryWithOwnWaiver
  /-- A federal claim such as 42 U.S.C. § 1983 (*Tex. Dep't of Aging v. Cannon*, 2015). -/
  | federalClaim
  deriving DecidableEq, Repr

/-- Whom the plaintiff sued on this subject matter, and in what order. -/
inductive Sued where
  | unitOnly | employeeOnly | unitThenEmployee | employeeThenUnit | bothAtOnce
  deriving DecidableEq, Repr

structure ElectionFacts where
  filed : Day
  theory : Theory := .commonLawTort
  sued : Sued
  /-- The individual is a paid employee of the unit, not an independent contractor. -/
  isEmployee : Bool := true
  /-- The conduct was done performing job duties or an assigned task. The test is
  objective; motive does not matter (*Laverie v. Wetherbe*, 2017). -/
  withinScope : Bool := true
  unitSettled : Bool := false
  judgmentForOrAgainstUnit : Bool := false
  judgmentAgainstEmployee : Bool := false
  /-- The unit consents to suit, apart from this chapter. -/
  unitConsents : Bool := false
  unitMovedToDismiss : Bool := false
  /-- The day the employee moved to dismiss under (f). -/
  employeeMoved : Option Day := none
  /-- The day amended pleadings named the unit. -/
  unitNamed : Option Day := none
  holidays : List Day := []

/-- Is the employee entitled out of the suit?

Suits filed before September 1, 2003 (1985 text, quoted in *Kassen v. Hatley*):
"A judgment in an action or a settlement of a claim under this chapter bars any
action involving the same subject matter by the claimant against the employee of
the governmental unit whose act or omission gave rise to the claim." It bars even
a judgment rendered together with the one against the unit (*Thomas v. Oldham*,
895 S.W.2d 352 (Tex. 1995)).

Current text: (a) suing the unit first bars the employee, in any capacity
(*Molina v. Alvarado*, 2015); (c) settlement; (e) both sued, at once or the
unit added later, on the unit's motion; (f) employee sued for conduct in scope,
on the employee's motion (whether or not the unit is then substituted). Adding
the unit later does not by itself bring (a) against an employee sued first for
conduct in scope (*Stinson v. Fontenot*, 2014); for conduct outside it, a
choice: the same (`CaseLaw.unitAddedAfterEmployee`). -/
def employeeDismissed (f : ElectionFacts) : Bool :=
  f.theory == .commonLawTort && f.isEmployee &&
  (if f.filed < date 2003 9 1 then f.unitSettled || f.judgmentForOrAgainstUnit
   else f.unitSettled || f.judgmentForOrAgainstUnit ||
     match f.sued with
     | .unitOnly => false
     | .unitThenEmployee => true
     | .bothAtOnce | .employeeThenUnit =>
       f.unitMovedToDismiss || (f.withinScope && f.employeeMoved.isSome)
     | .employeeOnly => f.withinScope && f.employeeMoved.isSome)

/-- (f): the unit was substituted in time: named "on or before the 30th day after
the date the motion is filed" (or before any motion). It does not decide whether
suit against the unit is barred (see `unitBarred`). -/
def substitutedInTime (f : ElectionFacts) : Bool :=
  match f.unitNamed, f.employeeMoved with
  | some n, some m => decide (n ≤ rollForward f.holidays (m.plus 30))
  | some _, none => true
  | none, _ => false

/-- Is suit against the governmental unit barred by § 101.106? Before the 2003
text the section barred only suits against employees. Now: (d) a judgment against
the employee; (b) suing the employee first, "unless the governmental unit
consents". A suit for conduct within scope that could have been brought under the
chapter "is considered to be against the employee in the employee's official
capacity only" (f), so it does not trigger (b), whether or not the unit is ever
substituted: the one consequence (f) states for not substituting is that the
employee is dismissed (*Tex. Adjutant General's Office v. Ngakoue*, 408 S.W.3d
350 (Tex. 2013), four justices dissenting). A bar lifted here says nothing about
immunity, which § 2 decides, or limitations. -/
def unitBarred (f : ElectionFacts) : Bool :=
  decide (date 2003 9 1 ≤ f.filed) && f.theory == .commonLawTort && f.isEmployee &&
  (f.judgmentAgainstEmployee ||
   match f.sued with
   | .employeeOnly | .employeeThenUnit => !f.unitConsents && !f.withinScope
   | _ => false)

section Examples

def sueDriver : ElectionFacts :=
  { filed := date 2012 5 1, sued := .employeeOnly, employeeMoved := some (date 2012 6 1),
    unitNamed := some (date 2012 6 20) }

example : employeeDismissed sueDriver = true := by decide
example : unitBarred sueDriver = false := by decide
/-- Amending too late, or never, does not bar the unit (*Ngakoue*). -/
example : substitutedInTime { sueDriver with unitNamed := some (date 2012 8 1) } = false := by
  decide
example : unitBarred { sueDriver with unitNamed := none } = false := by decide
/-- Suing an employee first for conduct outside the job does. -/
example : unitBarred { sueDriver with withinScope := false } = true := by decide
/-- Suing the city first: the employee is out even if alleged to act for himself. -/
example : employeeDismissed
    { filed := date 2012 5 1, sued := .unitThenEmployee, withinScope := false } = true := by decide
/-- (e) reaches a suit against both however it came to be one. -/
example : employeeDismissed
    { filed := date 2012 5 1, sued := .employeeThenUnit, withinScope := false,
      unitMovedToDismiss := true } = true := by decide
/-- Before 2003, only a judgment or settlement barred the employee. -/
example : employeeDismissed
    { filed := date 1996 5 1, sued := .bothAtOnce, unitMovedToDismiss := true }
    = false := by decide

end Examples

/-- A federal or separately waived statutory claim is untouched. -/
theorem only_torts_elected (f : ElectionFacts) (h : f.theory ≠ .commonLawTort) :
    employeeDismissed f = false ∧ unitBarred f = false := by
  have : (f.theory == Theory.commonLawTort) = false := by
    cases ht : f.theory <;> simp_all <;> decide
  simp [employeeDismissed, unitBarred, this]

/-! ## 4. CPRC § 38.001: attorney's fees -/

/-- (b)(1)–(8), and claims not on the list. -/
inductive ClaimKind where
  | renderedServices | performedLabor | furnishedMaterial | freightOvercharge
  | lostOrDamagedFreight | killedOrInjuredStock | swornAccount | contract
  /-- Tort, or a statute that gives no fees of its own, such as the Construction
  Trust Fund Act (*Dudley Construction v. Act Pipe*, 545 S.W.3d 532 (Tex. 2018)). -/
  | other
  deriving DecidableEq, Repr

inductive Payer where
  | individual | corporation | llc | partnership | otherOrganization
  | religiousOrganization | charitableOrganization | charitableTrust
  | quasiGovernmental
  /-- A governmental body: chapter 38 does not waive its immunity. -/
  | government
  deriving DecidableEq, Repr

/-- Against whom (b) allows fees. Dated by the day the action was commenced:
* before September 1, 2021: "from an individual or corporation" (charitable,
  religious and quasi-governmental payers are reached when incorporated, see
  `feesOwed`); LLCs and partnerships are not named (`CaseLaw.oldCorporation`);
* from then (H.B. 1578): "from an individual or organization other than a
  quasi-governmental entity ..., a religious organization, a charitable
  organization, or a charitable trust". -/
def reachesPayer (commenced : Day) (p : Payer) : Bool :=
  if date 2021 9 1 ≤ commenced then
    match p with
    | .individual | .corporation | .llc | .partnership | .otherOrganization => true
    | _ => false
  else
    match p with
    | .individual | .corporation => true
    | .religiousOrganization | .charitableOrganization | .quasiGovernmental => true
    | _ => false

structure FeeClaim where
  kind : ClaimKind
  payer : Payer
  /-- For religious, charitable and quasi-governmental payers before the 2021
  text: it is incorporated. -/
  payerIncorporated : Bool := true
  commenced : Day
  /-- The fee seeker is the one asserting the claim, not defending it. -/
  isClaimant : Bool := true
  wonOnClaim : Bool
  /-- Money damages recovered on that claim. -/
  damages : Cents := 0
  /-- Other relief of value, such as specific performance or an offset. -/
  otherReliefOfValue : Bool := false
  hasAttorney : Bool := true
  presented : Option Day
  /-- The day the just amount owed was tendered, if it was. -/
  tendered : Option Day := none
  /-- A contract issued by an insurer subject to the provisions in § 38.006. -/
  insurerContract : Bool := false
  /-- The insurer is liable to this claimant for fees under another statutory
  scheme (see `insurerException`). That a listed provision has a fee clause for
  some other kind of claim is not enough. -/
  insuranceStatuteGivesFees : Bool := false
  holidays : List Day := []

/-- § 38.002: a lawyer, presentment, and no tender "before the expiration of the
30th day after the claim is presented". A 30th day that is a weekend or holiday
is carried forward (Gov't Code § 311.014(b)). -/
def procedureMet (c : FeeClaim) : Bool :=
  c.hasAttorney &&
  match c.presented with
  | none => false
  | some p => match c.tendered with
    | none => true
    | some t => decide (rollForward c.holidays (p.plus 30) < t)

/-- § 38.006 says "This chapter does not apply" to a contract of an insurer
subject to the listed provisions, with no further condition. The block does not
apply those words alone: it follows *Grapevine Excavation v. Maryland Lloyds*, 35
S.W.3d 1 (Tex. 2000), which adhered to precedent and held the insurer liable
under § 38.001 "unless the insurer is liable for attorney's fees under another
statutory scheme". *Travelers v. Mayfield*, 923 S.W.2d 590 (Tex. 1996), had
applied the words outright. -/
def insurerException (c : FeeClaim) : Bool := c.insurerContract && c.insuranceStatuteGivesFees

/-- Are fees owed? "in addition to the amount of a valid claim": the claimant must
prevail and recover something (*Green Int'l v. Solis*, 1997; *Intercontinental
Group v. KB Home*, 295 S.W.3d 650 (Tex. 2009); *MBM Financial v. Woodlands*,
2009). When all is met an award of reasonable fees is mandatory (*Bocquet v.
Herring*, 1998). -/
def feesOwed (c : FeeClaim) : Bool :=
  c.kind != .other && c.isClaimant && c.wonOnClaim &&
  (decide (0 < c.damages) || c.otherReliefOfValue) &&
  reachesPayer c.commenced c.payer &&
  (c.payerIncorporated || decide (date 2021 9 1 ≤ c.commenced) ||
    !(c.payer == .religiousOrganization || c.payer == .charitableOrganization ||
      c.payer == .quasiGovernmental)) &&
  procedureMet c && !insurerException c

/-- A defendant who defeats the claim gets nothing under § 38.001. -/
theorem defender_gets_no_fees (c : FeeClaim) (h : c.isClaimant = false) : feesOwed c = false := by
  simp [feesOwed, h]

/-- No recovery, no fees. -/
theorem no_recovery_no_fees (c : FeeClaim) (h : c.damages = 0)
    (g : c.otherReliefOfValue = false) : feesOwed c = false := by
  simp [feesOwed, h, g]

/-- What the proof of a fee shows. *Rohrmoos Venture v. UTSW DVA Healthcare*, 578
S.W.3d 469 (Tex. 2019): at least the services, who did them, when, the time they
reasonably took, and a reasonable hourly rate. -/
structure FeeProof where
  services : Bool
  who : Bool
  whenDone : Bool
  timeSpent : Bool
  hourlyRate : Bool
  /-- The fees also cover claims that carry no fees ... -/
  coversUnrecoverableClaims : Bool := false
  /-- ... and were separated, except services that advance both (*Tony Gullo
  Motors v. Chapa*, 212 S.W.3d 299 (Tex. 2006)). -/
  segregated : Bool := false
  /-- The award is stated as a percentage of the recovery, not in dollars, which a
  jury may not do (*Arthur Andersen v. Perry Equipment*, 1997). -/
  statedAsPercentage : Bool := false
  deriving DecidableEq, Repr

def feeProofSufficient (p : FeeProof) : Bool :=
  p.services && p.who && p.whenDone && p.timeSpent && p.hourlyRate &&
  (!p.coversUnrecoverableClaims || p.segregated) && !p.statedAsPercentage

section Examples

def breach : FeeClaim :=
  { kind := .contract, payer := .corporation, commenced := date 2015 1 5,
    wonOnClaim := true, damages := 50_000_00, presented := some (date 2014 10 1) }

example : feesOwed breach = true := by decide
example : feesOwed { breach with payer := .llc } = false := by decide
example : feesOwed { breach with payer := .llc, commenced := date 2022 1 5 } = true := by decide
example : feesOwed { breach with damages := 0 } = false := by decide
example : feesOwed { breach with tendered := some (date 2014 10 20) } = false := by decide
example : feesOwed { breach with kind := .other } = false := by decide
example : feesOwed { breach with insurerContract := true } = true := by decide
/-- Before 2021 an incorporated quasi-governmental payer is a corporation. -/
example : feesOwed { breach with payer := .quasiGovernmental } = true := by decide
example : feesOwed { breach with payer := .quasiGovernmental, payerIncorporated := false }
    = false := by decide
example : feesOwed { breach with payer := .quasiGovernmental, commenced := date 2022 1 5 }
    = false := by decide
/-- The 30th day is Saturday, January 31: a Monday tender is in time. -/
example : feesOwed { breach with
    commenced := date 2015 3 2, presented := some (date 2015 1 1),
    tendered := some (date 2015 2 2) } = false := by decide
example : feesOwed { breach with
    commenced := date 2015 3 2, presented := some (date 2015 1 1),
    tendered := some (date 2015 2 3) } = true := by decide

end Examples

/-! ## 5. Family Code § 161.001: involuntary termination

Every fact here is one the factfinder found by clear and convincing evidence. -/

/-- The grounds of (b)(1), named by what they describe: the letters moved. -/
inductive Ground where
  | leftIntendingNotToReturn | leftThreeMonths | leftSixMonths | endangeringSurroundings
  | endangeringConduct | failedToSupport | unidentifiedAbandonment | abandonedPregnantMother
  | refusedCourtOrder261 | schoolOrAbsence | relinquishment | childDeathOrInjuryCrime
  | priorTerminationDE | constructiveAbandonment | courtOrderNoncompliance | drugUse
  | imprisonment | bornAddicted | safeHaven | crimeAgainstOtherParent
  | supervisionForAssaultOnOtherParent | solicitationOfMinor
  deriving DecidableEq, Repr

/-- The dates that choose the text. Most amendments apply to suits filed on or
after their date; (d-1) to orders rendered then (H.B. 2924); H.B. 116 (2025) to
suits then pending in the trial court or filed later. -/
structure SuitDates where
  filed : Day
  /-- The day of the trial court's order. -/
  ordered : Day

/-- H.B. 116, September 1, 2025, repealed former (O) and moved (P)–(V) up one. -/
def relettered (s : SuitDates) : Bool := decide (date 2025 9 1 ≤ s.ordered)

/-- The letter the ground bore in the suit. -/
def letter (s : SuitDates) (g : Ground) : String :=
  let after (now before : String) := if relettered s then now else before
  match g with
  | .leftIntendingNotToReturn => "A" | .leftThreeMonths => "B" | .leftSixMonths => "C"
  | .endangeringSurroundings => "D" | .endangeringConduct => "E" | .failedToSupport => "F"
  | .unidentifiedAbandonment => "G" | .abandonedPregnantMother => "H"
  | .refusedCourtOrder261 => "I" | .schoolOrAbsence => "J" | .relinquishment => "K"
  | .childDeathOrInjuryCrime => "L" | .priorTerminationDE => "M"
  | .constructiveAbandonment => "N" | .courtOrderNoncompliance => "O"
  | .drugUse => after "O" "P" | .imprisonment => after "P" "Q"
  | .bornAddicted => after "Q" "R" | .safeHaven => after "R" "S"
  | .crimeAgainstOtherParent => after "S" "T"
  | .supervisionForAssaultOnOtherParent => after "T" "U"
  | .solicitationOfMinor => after "U" "V"

/-- Was the ground law for this suit? Former (Q), imprisonment, took effect
September 1, 1997 (as recited in *In re A.V.*, 113 S.W.3d 355, 358); the 1997
act's words and transition clause were not checked, so only orders rendered before
that day are excluded. Other grounds added between 1995 and 2005 are not dated
here. -/
def inForce (s : SuitDates) : Ground → Bool
  | .courtOrderNoncompliance => !relettered s
  | .imprisonment => decide (date 1997 9 1 ≤ s.ordered)
  | .crimeAgainstOtherParent => decide (date 2005 9 1 ≤ s.filed)
  | .supervisionForAssaultOnOtherParent => decide (date 2017 9 1 ≤ s.filed)
  | .solicitationOfMinor => decide (date 2023 9 1 ≤ s.filed)
  | _ => true

/-- Matters (c) names. -/
inductive Protected where
  | homeschooling | poverty
  /-- A charge of a nonviolent misdemeanor, not under Penal Code Title 5 or 6 and
  not involving family violence. -/
  | nonviolentMisdemeanorCharge
  | prescribedLowTHC | declinedImmunization | otherMedicalOpinion
  | ageAppropriateIndependence | refusedPsychiatricTreatment | alternativeTreatment
  deriving DecidableEq, Repr

/-- From when each is no basis for termination: (c)(1)–(5) 2017 (H.B. 7); second
opinions May 15, 2021; independence September 1, 2021; (c)(8)–(9) 2025. -/
def Protected.since : Protected → Day
  | .homeschooling | .poverty | .nonviolentMisdemeanorCharge | .prescribedLowTHC
  | .declinedImmunization => date 2017 9 1
  | .otherMedicalOpinion => date 2021 5 15
  | .ageAppropriateIndependence => date 2021 9 1
  | .refusedPsychiatricTreatment | .alternativeTreatment => date 2025 9 1

/-- One act or omission offered to show endangerment. -/
inductive Act where
  | drugUse | domesticViolence | criminalConduct | abuseOrNeglect | unsafeHome
  | otherEndangering
  /-- A matter named in (c). `seriousRisk`: it presented a substantial risk of
  death, disfigurement or bodily injury, or visibly impaired the child, which
  takes (c)(8) and (9) out. -/
  | named (p : Protected) (seriousRisk : Bool := false)
  deriving DecidableEq, Repr

/-- (c)(7) (H.B. 567) and (c)(8)–(9) (H.B. 1151): "apply only to a suit filed
by the Department of Family and Protective Services". A choice: those words are
followed, so they protect nothing in a private suit
(`CaseLaw.privateSuitExclusions`). -/
def Protected.departmentOnly : Protected → Bool
  | .ageAppropriateIndependence | .refusedPsychiatricTreatment | .alternativeTreatment => true
  | _ => false

/-- (c): "does not constitute clear and convincing evidence sufficient".
`departmentSuit`: the Department of Family and Protective Services filed. -/
def Act.counts (s : SuitDates) (a : Act) (departmentSuit : Bool := true) : Bool :=
  match a with
  | .named p risk =>
    decide (s.filed < p.since) || (p.departmentOnly && !departmentSuit) ||
    (risk && (p == .refusedPsychiatricTreatment || p == .alternativeTreatment))
  | _ => true

inductive ListedOffense where
  /-- §§ 19.02, 19.03, 19.04, 21.11, 22.01, 22.011, 22.02, 22.021, 22.04, 22.041,
  25.02, 43.25, 43.26. -/
  | original
  /-- § 21.02, added 2007. -/
  | continuousSexualAbuse
  /-- §§ 20A.02(a)(7)–(8), 43.05(a)(2), added 2011. -/
  | traffickingOrCompelledProstitution
  deriving DecidableEq, Repr

inductive OtherParentCrime where
  | murder | attemptedMurder | solicitedMurder | sexualAssault
  deriving DecidableEq, Repr

structure ParentFacts where
  /-- The parent voluntarily left the child alone or with someone. -/
  leftChild : Bool := false
  /-- That someone was not the other parent (or the child was alone). -/
  leftWithNonParent : Bool := true
  saidWouldNotReturn : Bool := false
  saidWouldReturn : Bool := false
  adequateSupportProvided : Bool := true
  monthsAway : Nat := 0
  surroundingsEndangered : Bool := false
  knewOfSurroundings : Bool := false
  /-- Acts by the parent, or by persons the parent knowingly placed the child with. -/
  acts : List Act := []
  /-- Months in a row without support in accordance with ability. -/
  monthsUnsupported : Nat := 0
  /-- The last day of that period. -/
  nonsupportEnded : Option Day := none
  /-- Used when that day is not given: months from the end of the period to the
  filing of the petition, a part of a month counted as a whole one. -/
  monthsFromNonsupportToPetition : Nat := 0
  abandonedUnidentified : Bool := false
  identityDiscoverable : Bool := false
  /-- Knew of the pregnancy, left the mother through the birth, gave no adequate
  support or medical care, and since the birth stayed away or did not support. -/
  abandonedMotherAndChild : Bool := false
  defiedOrderUnder261D : Bool := false
  majorCauseOfTruancyOrRunaway : Bool := false
  signedRelinquishment : Bool := false
  affidavitRevoked : Bool := false
  /-- Convicted, put on community supervision (deferred included) or adjudicated,
  as criminally responsible for a child's death or serious injury. -/
  childHarmOffense : Option ListedOffense := none
  /-- The day that offense was committed (its first element, S.B. 24 § 7.01). If
  not given, the day the suit was filed stands in for it. -/
  offenseCommitted : Option Day := none
  priorTerminationOnDE : Bool := false
  /-- The day the department was granted managing conservatorship in that earlier case. -/
  earlierConservatorshipGranted : Option Day := none
  /-- Used when that day is not given: months from it to this petition, a part of
  a month counted as a whole one. -/
  monthsSinceEarlierConservatorship : Nat := 0
  /-- Months the child has been in the department's managing conservatorship. -/
  monthsInConservatorship : Nat := 0
  departmentMadeReasonableEfforts : Bool := false
  regularContact : Bool := true
  unableToProvideSafeHome : Bool := false
  /-- Did not do what a court order required to get the child back. -/
  missedCourtOrderedTasks : Bool := false
  /-- Former (O): the order "specifically established the actions necessary for
  the parent to obtain the return of the child". -/
  orderSpecificallyEstablished : Bool := true
  /-- What was missed was trivial or immaterial in light of the whole plan (*In re
  R.J.G.* (Tex. 2023)). -/
  noncomplianceTrivial : Bool := false
  removedForAbuseOrNeglectUnder262 : Bool := false
  /-- (d): proved by a preponderance. -/
  unableToComply : Bool := false
  goodFaithAndNotAtFault : Bool := false
  drugUseEndangeredChild : Bool := false
  failedDrugProgram : Bool := false
  usedAfterDrugProgram : Bool := false
  convictedForKnowingCrime : Bool := false
  /-- Months of confinement and inability to care, counted forward from the filing
  of the petition (*In re A.V.*, 113 S.W.3d 355 (Tex. 2003)). -/
  monthsConfinedFromPetition : Nat := 0
  /-- The mother used alcohol or a controlled substance (not by prescription) in pregnancy. -/
  usedDuringPregnancy : Bool := false
  /-- (a)(2): withdrawal, harmful effects, or the substance in the child's body. -/
  newbornShowedEffects : Bool := false
  /-- This parent was "the cause of the child being born addicted": a mother by
  her own use; the other parent only if something he did brought it about. -/
  causedBornAddicted : Bool := false
  /-- Holidays, for the (d-1) filing date. -/
  holidays : List Day := []
  leftAtEmergencyInfantProvider : Bool := false
  convictedAgainstOtherParent : Option OtherParentCrime := none
  supervisedForAssaultOnOtherParent : Bool := false
  convictedOfSolicitingMinor : Bool := false
  deriving DecidableEq, Repr

/-- The text of each paragraph of (b)(1), applied to the facts. For (E), courts
require a course of conduct, not one act (`CaseLaw.singleActEndangers`); the
conduct need not be aimed at the child or injure it (*Tex. Dep't of Human Servs.
v. Boyd*, 727 S.W.2d 531 (Tex. 1987)). -/
def established (s : SuitDates) (f : ParentFacts) (g : Ground)
    (departmentSuit : Bool := true) : Bool :=
  match g with
  | .leftIntendingNotToReturn => f.leftChild && f.leftWithNonParent && f.saidWouldNotReturn
  | .leftThreeMonths =>
    f.leftChild && f.leftWithNonParent && !f.saidWouldReturn &&
    !f.adequateSupportProvided && decide (3 ≤ f.monthsAway)
  | .leftSixMonths => f.leftChild && !f.adequateSupportProvided && decide (6 ≤ f.monthsAway)
  | .endangeringSurroundings => f.surroundingsEndangered && f.knewOfSurroundings
  | .endangeringConduct =>
    decide (2 ≤ (f.acts.filter fun a => a.counts s departmentSuit).length)
  | .failedToSupport =>
    -- "a period of one year ending within six months of the date of the filing"
    decide (12 ≤ f.monthsUnsupported) &&
    (match f.nonsupportEnded with
     | some e => decide (minusMonths s.filed 6 ≤ e)
     | none => decide (f.monthsFromNonsupportToPetition ≤ 6))
  | .unidentifiedAbandonment => f.abandonedUnidentified && !f.identityDiscoverable
  | .abandonedPregnantMother => f.abandonedMotherAndChild
  | .refusedCourtOrder261 => f.defiedOrderUnder261D
  | .schoolOrAbsence => f.majorCauseOfTruancyOrRunaway
  | .relinquishment => f.signedRelinquishment && !f.affidavitRevoked
  | .childDeathOrInjuryCrime =>
    -- H.B. 8 § 4.01 and S.B. 24 § 7.01 date the additions by the offense
    let committed := f.offenseCommitted.getD s.filed
    match f.childHarmOffense with
    | some .original => true
    | some .continuousSexualAbuse => decide (date 2007 9 1 ≤ committed)
    | some .traffickingOrCompelledProstitution => decide (date 2011 9 1 ≤ committed)
    | none => false
  | .priorTerminationDE =>
    -- (d-1), orders rendered from September 1, 2021: petition "not later than
    -- the first anniversary" (a weekend or holiday carries it, § 311.014(b))
    f.priorTerminationOnDE &&
    (decide (s.ordered < date 2021 9 1) ||
     match f.earlierConservatorshipGranted with
     | some d => decide (s.filed ≤ rollForward f.holidays (plusYears d 1))
     | none => decide (f.monthsSinceEarlierConservatorship ≤ 12))
  | .constructiveAbandonment =>
    decide (6 ≤ f.monthsInConservatorship) && f.departmentMadeReasonableEfforts &&
    !f.regularContact && f.unableToProvideSafeHome
  | .courtOrderNoncompliance =>
    -- former (O): "failed to comply with the provisions of a court order that
    -- specifically established the actions necessary"; trivial or immaterial
    -- failures are not enough (*In re R.J.G.*); "not less than nine months";
    -- removal for risk of abuse counts (*In re E.C.R.*, 402 S.W.3d 239 (Tex.
    -- 2013)); (d) defense from 2017
    f.missedCourtOrderedTasks && f.orderSpecificallyEstablished && !f.noncomplianceTrivial &&
    decide (9 ≤ f.monthsInConservatorship) &&
    f.removedForAbuseOrNeglectUnder262 &&
    !(decide (date 2017 9 1 ≤ s.filed) && f.unableToComply && f.goodFaithAndNotAtFault)
  | .drugUse => f.drugUseEndangeredChild && (f.failedDrugProgram || f.usedAfterDrugProgram)
  | .imprisonment => f.convictedForKnowingCrime && decide (24 ≤ f.monthsConfinedFromPetition)
  | .bornAddicted => f.usedDuringPregnancy && f.newbornShowedEffects && f.causedBornAddicted
  | .safeHaven => f.leftAtEmergencyInfantProvider && !f.saidWouldReturn
  | .crimeAgainstOtherParent =>
    match f.convictedAgainstOtherParent with
    | some .murder => true
    | some .attemptedMurder | some .solicitedMurder => decide (date 2009 9 1 ≤ s.filed)
    | some .sexualAssault => decide (date 2017 9 1 ≤ s.filed)
    | none => false
  | .supervisionForAssaultOnOtherParent => f.supervisedForAssaultOnOtherParent
  | .solicitationOfMinor => f.convictedOfSolicitingMinor

/-- A ground that was law for the suit and that the facts establish. -/
def groundProved (s : SuitDates) (f : ParentFacts) (g : Ground)
    (departmentSuit : Bool := true) : Bool :=
  inForce s g && established s f g departmentSuit

def allGrounds : List Ground :=
  [.leftIntendingNotToReturn, .leftThreeMonths, .leftSixMonths, .endangeringSurroundings,
   .endangeringConduct, .failedToSupport, .unidentifiedAbandonment, .abandonedPregnantMother,
   .refusedCourtOrder261, .schoolOrAbsence, .relinquishment, .childDeathOrInjuryCrime,
   .priorTerminationDE, .constructiveAbandonment, .courtOrderNoncompliance, .drugUse,
   .imprisonment, .bornAddicted, .safeHaven, .crimeAgainstOtherParent,
   .supervisionForAssaultOnOtherParent, .solicitationOfMinor]

structure Termination where
  dates : SuitDates
  parent : ParentFacts
  /-- (b)(2), the finding that termination is in the child's best interest. -/
  bestInterestFound : Bool
  /-- The Department of Family and Protective Services filed the suit. -/
  departmentSuit : Bool := true
  /-- (f)(1), found and written: reasonable efforts to return, yet a continuing danger. -/
  effortsAndContinuingDanger : Bool := false
  /-- (f)(2): efforts waived under § 262.2015. -/
  effortsWaived : Bool := false

/-- (f), department suits filed from September 1, 2023. -/
def effortsFindingMet (t : Termination) : Bool :=
  !t.departmentSuit || decide (t.dates.filed < date 2023 9 1) ||
  t.effortsAndContinuingDanger || t.effortsWaived

/-- (b): at least one ground and best interest, both; with (f). One ground is
enough (*In re A.V.*). -/
def mayTerminate (t : Termination) : Bool :=
  allGrounds.any (fun g => groundProved t.dates t.parent g t.departmentSuit) &&
  t.bestInterestFound && effortsFindingMet t

/-- A court of appeals must still review a challenged (D) or (E) finding when
another ground would support the judgment, because of (M) (*In re N.G.*, 577
S.W.3d 230 (Tex. 2019)). -/
def appealsMustReview (g : Ground) (challenged : Bool) : Bool :=
  challenged && (g == .endangeringSurroundings || g == .endangeringConduct)

theorem best_interest_required (t : Termination) (h : t.bestInterestFound = false) :
    mayTerminate t = false := by
  simp [mayTerminate, h]

/-- Best interest alone never suffices. -/
theorem ground_required (t : Termination)
    (h : ∀ g ∈ allGrounds, groundProved t.dates t.parent g t.departmentSuit = false) :
    mayTerminate t = false := by
  have : allGrounds.any (fun g => groundProved t.dates t.parent g t.departmentSuit) = false := by
    simpa [List.any_eq_false] using h
  simp [mayTerminate, this]

section Examples

def dates2019 : SuitDates := { filed := date 2019 3 1, ordered := date 2020 2 1 }

def missedPlan : ParentFacts :=
  { missedCourtOrderedTasks := true, monthsInConservatorship := 11,
    removedForAbuseOrNeglectUnder262 := true }

example : mayTerminate { dates := dates2019, parent := missedPlan, bestInterestFound := true }
    = true := by decide
example : letter dates2019 .courtOrderNoncompliance = "O" := by decide
/-- The (d) defense. -/
example : groundProved dates2019
    { missedPlan with unableToComply := true, goodFaithAndNotAtFault := true }
    .courtOrderNoncompliance = false := by decide
/-- A trivial failure, or an order that did not say what to do, is no (O) ground. -/
example : groundProved dates2019 { missedPlan with noncomplianceTrivial := true }
    .courtOrderNoncompliance = false := by decide
example : groundProved dates2019 { missedPlan with orderSpecificallyEstablished := false }
    .courtOrderNoncompliance = false := by decide
/-- No imprisonment ground in an order rendered before it took effect. -/
example : groundProved { filed := date 1996 3 1, ordered := date 1997 2 1 }
    { convictedForKnowingCrime := true, monthsConfinedFromPetition := 62 } .imprisonment
    = false := by decide
/-- Former (O) is gone in an order rendered after September 1, 2025. -/
example : groundProved { filed := date 2025 1 2, ordered := date 2025 12 1 } missedPlan
    .courtOrderNoncompliance = false := by decide
example : letter dates2019 .imprisonment = "Q" := by decide
example : groundProved dates2019 { acts := [.drugUse, .criminalConduct] } .endangeringConduct
    = true := by decide
/-- Poverty and homeschooling are no evidence. -/
example : groundProved dates2019 { acts := [.named .poverty, .named .homeschooling] }
    .endangeringConduct = false := by decide
example : groundProved dates2019
    { convictedForKnowingCrime := true, monthsConfinedFromPetition := 18 } .imprisonment
    = false := by decide
/-- The mother's use does not make the father the cause. -/
example : groundProved dates2019 { usedDuringPregnancy := true, newbornShowedEffects := true }
    .bornAddicted = false := by decide
example : groundProved dates2019
    { usedDuringPregnancy := true, newbornShowedEffects := true, causedBornAddicted := true }
    .bornAddicted = true := by decide
/-- (d-1): a petition two weeks after the first anniversary is late. -/
def priorDE : ParentFacts :=
  { priorTerminationOnDE := true, earlierConservatorshipGranted := some (date 2022 1 10) }
example : groundProved { filed := date 2023 1 25, ordered := date 2023 9 1 } priorDE
    .priorTerminationDE = false := by decide
example : groundProved { filed := date 2023 1 10, ordered := date 2023 9 1 } priorDE
    .priorTerminationDE = true := by decide
/-- (F): a year of nonsupport ending more than six months before the petition. -/
def unsupported : ParentFacts :=
  { monthsUnsupported := 12, nonsupportEnded := some (date 2021 1 10) }
example : groundProved { filed := date 2021 7 25, ordered := date 2022 1 1 } unsupported
    .failedToSupport = false := by decide
example : groundProved { filed := date 2021 7 10, ordered := date 2022 1 1 } unsupported
    .failedToSupport = true := by decide
/-- (L): compelling prostitution committed before S.B. 24 is not listed. -/
example : groundProved { filed := date 2012 3 1, ordered := date 2013 1 1 }
    { childHarmOffense := some .traffickingOrCompelledProstitution,
      offenseCommitted := some (date 2010 5 1) } .childDeathOrInjuryCrime = false := by decide
example : groundProved { filed := date 2012 3 1, ordered := date 2013 1 1 }
    { childHarmOffense := some .traffickingOrCompelledProstitution,
      offenseCommitted := some (date 2011 10 1) } .childDeathOrInjuryCrime = true := by decide
/-- (c)(8)–(9) reach the department's suits only. -/
def refusals : ParentFacts :=
  { acts := [.named .refusedPsychiatricTreatment, .named .alternativeTreatment] }
example : groundProved { filed := date 2025 10 1, ordered := date 2026 6 1 } refusals
    .endangeringConduct = false := by decide
example : mayTerminate
    { dates := { filed := date 2025 10 1, ordered := date 2026 6 1 }, parent := refusals,
      bestInterestFound := true, departmentSuit := false } = true := by decide

end Examples

/-! ## 6. Questions for case law -/

namespace CaseLaw

def rossWeight : OpenQuestion where
  sections := [(.CP, "74.001"), (.CP, "74.351")]
  question := "How many of the non-exclusive Ross factors make a safety claim a health \
    care liability claim?"
  assumed := "Two or more; one alone, such as the place of injury, is not enough."

theorem rossWeight_settled : Settled rossWeight := sorry

def preReportDepositions : OpenQuestion where
  sections := [(.CP, "74.351")]
  question := "Does (u), 'not more than two depositions' notwithstanding the rest of the \
    section, allow oral depositions that the stay of (s) does not?"
  assumed := "No: (u) limits number and adds no kind of deposition."

def preReportDepositions_ruling : Ruling preReportDepositions where
  citation := "In re Huag, 175 S.W.3d 449, 456 (Tex. App.—Houston [1st Dist.] 2005, orig. proceeding)"
  opinion := 1369661
  court := .appeals
  words := "accordingly, we hold that subsection 74.351(s) of the TMLA defines the types of permissible \
    discovery excepted from the stay imposed prior to service of the expert's report and that \
    subsection 74.351(u) restricts all claimants collectively to taking not more than two \
    depositions of the types permitted by subsection 74.351(s) during the stay."
  holding := "No. Subsection (u) caps the number of depositions of the kinds (s) already permits; it does \
    not allow an oral deposition that the stay forbids."
  changed := false
  currency := "§ 74.351(s) and (u) read today as the opinion quotes them; the amendments to § 74.351 since \
    2005 did not change them."

def oldCorporation : OpenQuestion where
  sections := [(.CP, "38.001")]
  question := "Before September 1, 2021, did 'individual or corporation' reach a limited \
    liability company or a partnership?"
  assumed := "No; several courts of appeals so held. Bohatch v. Butler & Binion, 977 \
    S.W.2d 543 (Tex. 1998), affirmed a § 38.001(8) award against a law firm \
    partnership without discussing the point."

def oldCorporation_ruling : Ruling oldCorporation where
  citation := "Alta Mesa Holdings, L.P. v. Ives, 488 S.W.3d 438, 452-55 (Tex. App.—Houston [14th Dist.] \
    2016, pet. denied)"
  opinion := 3195052
  court := .appeals
  words := "Appellants contend that as limited liability companies, TMRX and Acquisition Sub are \
    excluded from the entities against which attorney’s fees may be recovered under section \
    38.001: individuals and corporations. We agree."
  holding := "No. Before September 1, 2021, § 38.001 did not allow fees against a limited liability \
    company; the court had already held the same for a limited liability partnership (Fleming & \
    Assocs. v. Barton, 425 S.W.3d 560) and says so. Bohatch v. Butler & Binion, 977 S.W.2d 543 \
    (Tex. 1998), affirmed an award against a law firm partnership without discussing the point."
  changed := false
  currency := "The question is about the words in force before H.B. 1578 (2021), which the opinion \
    construed; that Act added other kinds of organizations for actions commenced on or after \
    September 1, 2021."

def singleActEndangers : OpenQuestion where
  sections := [(.FA, "161.001")]
  question := "Can a single act or omission be 'conduct' that endangers under (b)(1)(E)?"
  assumed := "No: a course of conduct, at least two acts, is required. The words \
    'engaged in conduct' state no number; this is a gloss. In re C.E. (Tex. 2024) upheld \
    (E) on an inflicted skull fracture with surrounding evidence, including later rough \
    handling, and did not say that one act is enough."

def singleActEndangers_ruling : Ruling singleActEndangers where
  citation := "In re A.S., 261 S.W.3d 76 (Tex. App.—Houston [14th Dist.] 2008)"
  opinion := 2934600
  court := .appeals
  words := "We agree. While unquestionably, an exercise of poor judgment, Veronica’s use of marijuana \
    on a single occasion, standing alone, does not rise to the level of a conscious course of \
    conduct."
  holding := "A single act standing alone is not the conscious course of conduct that (E) requires: one \
    use of marijuana during pregnancy was legally and factually insufficient. The court also \
    found no course of conduct in a single unexplained altercation or in two incidents on that \
    record, so two acts are not necessarily enough. Opinions of other courts of appeals state \
    the same single-act rule."
  changed := false
  currency := "Sec. 161.001 has been amended many times since, including in 2025, and the ground is now \
    (b)(1)(E). Its operative words ('engaged in conduct ... which endangers') are the same. A \
    later opinion cites In re A.S. as pet. denied."

def unitAddedAfterEmployee : OpenQuestion where
  sections := [(.CP, "101.106")]
  question := "An employee is sued first for conduct outside the scope of employment and \
    the unit is added later: does (a) bar recovery from the employee without any motion?"
  assumed := "No: the employee leaves on the unit's motion under (e). Stinson v. Fontenot \
    (Tex. 2014, No. 11-1015) rejected the (a) route for conduct in scope only."

theorem unitAddedAfterEmployee_settled : Settled unitAddedAfterEmployee := sorry

def schoolDistrictMotorVehicle : OpenQuestion where
  sections := [(.CP, "101.051"), (.CP, "101.021")]
  question := "Does 'Except as to motor vehicles' leave a school or junior college district \
    exposed to anything but a claim for the operation or use of a motor vehicle under \
    § 101.021(1), such as a claim under (2) for a vehicle's condition?"
  assumed := "No: only the § 101.021(1) route, with a motor vehicle."

theorem schoolDistrictMotorVehicle_settled : Settled schoolDistrictMotorVehicle := sorry

def privateSuitExclusions : OpenQuestion where
  sections := [(.FA, "161.001")]
  question := "Do (c)(7)–(9) apply in a termination suit not filed by the department? The \
    acts that added them say their changes 'apply only to a suit filed by the Department of \
    Family and Protective Services' on or after the effective date."
  assumed := "No: in a private suit those three matters may count."

theorem privateSuitExclusions_settled : Settled privateSuitExclusions := sorry

end CaseLaw

end TxLaw.Rules.CP.CommonClaims
