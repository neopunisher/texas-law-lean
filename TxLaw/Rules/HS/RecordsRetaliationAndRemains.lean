import TxLaw.Rules.Core

/-!
# Health and Safety Code §§ 161.032, 161.134, 312.007, 711.002

Medical committee records, retaliation against facility employees who report,
the state-employee status of academic medical staff, and who controls the
disposition of a decedent's remains. From the official text as downloaded
(current through the 89th Legislature, 2nd Called Session, 2025).

**Modelled.**

* § 161.032(a)–(g): what is confidential, closed meetings, the Public
  Information Act exemption, use by the committee, compliance officer records,
  the regular-course-of-business exception and the federal-money exception.
  § 161.031 supplies "medical committee"; Occupations Code § 160.007(b) is read
  only for its anticompetitive and § 1983 exception.
* § 161.134(a)–(j): the prohibition, liability, remedies, the 60-day
  presumption, venue, the 180-day deadline and the posted statement.
* § 312.007(a)–(c), with the agreement § 312.003 requires (and its text before
  June 12, 2017) and the effectiveness of the contract (§ 312.005(a), (e)).
* § 711.002(a)–(l-2), with the text of (l) from June 17, 2011 to August 31,
  2023, and the sufficiency of appointments signed before September 1, 2015.

**Dates in § 711.002.**
* (a-1), added effective September 1, 2011 with no transition clause, is applied
  only to deaths from that day (a choice).
* The sentence making it a prohibited practice to allow a disqualified person
  control dates from June 16, 2015 (S.B. 988, then part of (l)); (l-2) from
  September 1, 2023.
* (c)'s revocation of a spouse's designation is applied in its 2019 words
  whatever the date of death (a choice; H.B. 2248 § 4(a)). The narrower text of
  2015 (divorce only) is not computed.

**Not modelled.** § 161.0315 (committees a governing body forms) and § 161.033
(members' immunity); waiver and the rest of Occupations Code § 160.007, which
governs medical peer review committees; § 161.132 (the duty to report) and
§ 161.135 (retaliation against people who are not employees); limits on
exemplary damages (CPRC ch. 41); § 312.006 (the unit's own limit of liability);
indemnification under CPRC ch. 104 beyond the status that opens it; how CPRC
§ 101.106 works (`TxLaw.Rules.CP.CommonClaims`); the optional form in
§ 711.002(b), which "may be in substantially the following form" and so states
no requirement; repealed § 711.002(j); § 711.004 (removal of remains); the
order of kinship in the Estates Code (a survivor's `degree` is given); the list
in § 711.002(a) before September 1, 2015, which had no executor class, and the
law before (a-3) was added that day (`s002_a3_liable` is the current rule). Who is a
hospital, mental health facility, treatment facility or health care system,
whether an employee acted "for reporting", and what a "proper committee
function" is are findings. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.RecordsRetaliationAndRemains

/-! ## 1. §§ 161.031–161.032: medical committee records -/

/-- The kinds of body a committee may belong to, as §§ 161.031(a) and
161.032(f) name them. -/
inductive EntityKind where
  | hospital | medicalOrganization
  | universityMedicalSchool | universityMedicalCenter | healthScienceCenter
  /-- "a health maintenance organization licensed under Chapter 843, Insurance Code" -/
  | licensedHmo
  /-- "an independent practice association or other physician association whose
  committee or joint committee is a condition of contract with the health
  maintenance organization" -/
  | hmoContractedPhysicianAssociation
  | extendedCareFacility | hospitalDistrict | hospitalAuthority
  | other
  deriving DecidableEq, Repr

/-- § 161.031(a)(1)–(7). -/
def s031_a_listed : EntityKind → Bool
  | .hospital | .medicalOrganization | .universityMedicalSchool | .healthScienceCenter
  | .licensedHmo | .hmoContractedPhysicianAssociation | .extendedCareFacility
  | .hospitalDistrict | .hospitalAuthority => true
  | .universityMedicalCenter | .other => false

/-- A committee, including a joint committee. A committee "appointed ad hoc to
conduct a specific investigation or established under state or federal law or
rule or under the bylaws or rules of the organization or institution" is one
too (§ 161.031(b)), so how it was formed is not a fact here. -/
structure Committee where
  /-- The body whose committee it is. -/
  entity : Option EntityKind := none
  /-- For a committee of health care systems: for each system, the entities it
  includes. -/
  systems : List (List EntityKind) := []
  deriving DecidableEq, Repr

/-- § 161.031(a) and (c): a committee of a listed entity, or "of one or more
health care systems if each health care system includes one or more of the
entities listed in Subsection (a)". "Includes" does not limit (Gov't Code
§ 311.005(13)), so `true` means the section reaches the committee and `false`
only that these subdivisions do not. -/
def s031_medicalCommittee (c : Committee) : Bool :=
  c.entity.any s031_a_listed
    || (!c.systems.isEmpty && c.systems.all fun sys => sys.any s031_a_listed)

/-- What is sought. -/
inductive MaterialKind where
  | proceeding
  | record
  /-- The bylaws, rules and regulations of a medical staff or governing board
  (`CaseLaw.staffBylawsAreRecords`). -/
  | bylawsRulesRegulations
  /-- An affidavit prepared to show a court that the privilege applies. -/
  | affidavitForCourt
  deriving DecidableEq, Repr

/-- What Occupations Code § 160.007(b) asks: what a judge preliminarily found
the item relevant to. -/
inductive RelevantTo where
  | anticompetitiveAction | civilRights1983 | otherClaim
  deriving DecidableEq, Repr

structure Material where
  committee : Committee
  kind : MaterialKind := .record
  /-- The entity that made or maintains it in the regular course of its business,
  if it does. -/
  regularCourseBy : Option EntityKind := none
  /-- The committee is also a medical peer review committee (Occ. Code
  § 151.002). -/
  alsoPeerReview : Bool := false
  /-- A judge's preliminary finding of relevance. -/
  judgeFoundRelevantTo : Option RelevantTo := none
  deriving DecidableEq, Repr

/-- § 161.032(f): the entities whose business records this section does not
reach: "a hospital, health maintenance organization, medical organization,
university medical center or health science center, hospital district, hospital
authority, or extended care facility". **A choice:** the words are read as they
stand, so "university medical center" is not "university medical school"
(`CaseLaw.medicalSchoolBusinessRecords`). -/
def s032_f_entity : EntityKind → Bool
  | .hospital | .licensedHmo | .medicalOrganization | .universityMedicalCenter
  | .healthScienceCenter | .hospitalDistrict | .hospitalAuthority | .extendedCareFacility => true
  | .universityMedicalSchool | .hmoContractedPhysicianAssociation | .other => false

/-- § 161.032(f): "This section and Subchapter A, Chapter 160, Occupations Code,
do not apply to records made or maintained in the regular course of business".
It takes out records, not a committee's proceedings. -/
def s032_f (m : Material) : Bool :=
  m.kind != .proceeding && m.regularCourseBy.any s032_f_entity

/-- Occupations Code § 160.007(b): a peer review committee's item "is not
confidential to the extent it is considered relevant" to an anticompetitive
action or a civil rights proceeding under 42 U.S.C. § 1983. § 161.032 has no
such exception; the Supreme Court applies this one to a committee that is both
(`CaseLaw.dualCommitteeException_ruling`). -/
def openedByPeerReviewException (m : Material) : Bool :=
  m.alsoPeerReview
    && (m.judgeFoundRelevantTo == some .anticompetitiveAction
        || m.judgeFoundRelevantTo == some .civilRights1983)

/-- § 161.032(a): "The records and proceedings of a medical committee are
confidential and are not subject to court subpoena." -/
def s032_a (m : Material) : Bool :=
  s031_medicalCommittee m.committee
    && (m.kind == .proceeding || m.kind == .record)
    && !s032_f m
    && !openedByPeerReviewException m

/-- Whose governing body is meeting, or receives a report. -/
inductive HmoOwner where
  | publicHospital | hospitalAuthority | hospitalDistrict | stateOwnedTeachingHospital | anyoneElse
  deriving DecidableEq, Repr

inductive GoverningBody where
  | publicHospital | hospitalDistrict | hospitalAuthority
  | hmo (of_ : HmoOwner)
  | other
  deriving DecidableEq, Repr

/-- Who a report, record or proceeding comes from. -/
inductive Source where
  | medicalCommittee | peerReviewCommittee | complianceOfficer | other
  deriving DecidableEq, Repr

inductive Meeting where
  /-- A proceeding of a committee. -/
  | proceedingOf (s : Source)
  /-- A governing body's meeting "at which the governing body receives records,
  information, or reports provided by" `received`. -/
  | governingBody (b : GoverningBody) (received : List Source)
  deriving DecidableEq, Repr

/-- § 161.032(b)(2)'s bodies: "a public hospital, hospital district, hospital
authority, or health maintenance organization of a public hospital, hospital
authority, hospital district, or state-owned teaching hospital". -/
def s032_b2_body : GoverningBody → Bool
  | .publicHospital | .hospitalDistrict | .hospitalAuthority => true
  | .hmo o => o != .anyoneElse
  | .other => false

/-- § 161.032(b): may be held closed, following Gov't Code ch. 551 subch. E.
**A choice:** (e) speaks of what records "retain", and is not applied to the
closing of a meeting (`CaseLaw.officerConditionReach`). -/
def s032_b : Meeting → Bool
  -- (1) "a proceeding of a medical peer review committee ... or medical committee"
  | .proceedingOf s => s == .medicalCommittee || s == .peerReviewCommittee
  -- (2)
  | .governingBody b received =>
    s032_b2_body b && received.any fun s =>
      s == .medicalCommittee || s == .peerReviewCommittee || s == .complianceOfficer

/-- The three sources of § 161.032(c). -/
def committeeOrOfficer (s : Source) : Bool := s != .other

/-- § 161.032(e): a compliance officer's records "retain the protection provided
by this section only if" received, created, or maintained in the exercise of a
proper function of the officer as the HHS Office of Inspector General provides. -/
def s032_e (receivedCreatedOrMaintainedInProperFunction : Bool) : Bool :=
  receivedCreatedOrMaintainedInProperFunction

structure Report where
  /-- "Records, information, or reports of" this source. -/
  of_ : Source
  /-- Who provided it, and to which governing body, if it was provided. -/
  providedBy : Option (Source × GoverningBody) := none
  /-- It is a record, and not other information. (f) reaches only records. -/
  isRecord : Bool := true
  /-- Made or maintained in the regular course of business by a (f) entity. -/
  regularCourse : Bool := false
  /-- (e): where a compliance officer is concerned, the item was "received,
  created, or maintained in the exercise of a proper function of the compliance
  officer". -/
  officerProperFunction : Bool := true
  deriving DecidableEq, Repr

/-- § 161.032(c): "not subject to disclosure under Chapter 552, Government
Code". The governing bodies named are those of "a public hospital, hospital
district, or hospital authority"; an HMO's is not among them. (f) takes
business records out of the whole section, and (e) conditions what rests on a
compliance officer. **A choice:** (e) does not strip a committee's item of the
protection it has as the committee's (`CaseLaw.officerConditionReach`). -/
def s032_c (r : Report) : Bool :=
  let protects (s : Source) : Bool :=
    committeeOrOfficer s && (s != .complianceOfficer || s032_e r.officerProperFunction)
  !(r.isRecord && r.regularCourse) &&
    (protects r.of_ ||
      r.providedBy.any fun p => protects p.1 &&
        (p.2 == .publicHospital || p.2 == .hospitalDistrict || p.2 == .hospitalAuthority))

/-- § 161.032(d): the records and proceedings "may be used by the committee and
the committee members only in the exercise of proper committee functions". -/
def s032_d (inProperCommitteeFunction : Bool) : Bool := inProperCommitteeFunction

/-- § 161.032(g): a medical school's or health science center's committee records
"may be disclosed to the extent required under federal law as a condition on the
receipt of federal money", notwithstanding the rest of the section. -/
def s032_g (e : EntityKind) (requiredByFederalLawForFederalMoney : Bool) : Bool :=
  (e == .universityMedicalSchool || e == .healthScienceCenter)
    && requiredByFederalLawForFederalMoney

def hospitalCommittee : Committee := { entity := some .hospital }

#guard s032_a { committee := hospitalCommittee }
#guard !s032_a { committee := hospitalCommittee, regularCourseBy := some .hospital }
#guard s032_a
  { committee := hospitalCommittee, kind := .proceeding, regularCourseBy := some .hospital }
#guard !s032_a { committee := hospitalCommittee, kind := .bylawsRulesRegulations }
#guard !s032_a { committee := hospitalCommittee, kind := .affidavitForCourt }
def dualRecord (r : RelevantTo) : Material :=
  { committee := hospitalCommittee, alsoPeerReview := true, judgeFoundRelevantTo := some r }

#guard !s032_a (dualRecord .anticompetitiveAction) && !s032_a (dualRecord .civilRights1983)
#guard s032_a (dualRecord .otherClaim)
#guard s032_a { committee := hospitalCommittee, judgeFoundRelevantTo := some .anticompetitiveAction }
#guard s031_medicalCommittee { systems := [[.hospital], [.extendedCareFacility, .other]] }
#guard !s031_medicalCommittee { systems := [[.hospital], [.other]] }
#guard !s031_medicalCommittee { entity := some .other }
#guard s032_b (.governingBody (.hmo .stateOwnedTeachingHospital) [.complianceOfficer])
#guard !s032_b (.governingBody (.hmo .anyoneElse) [.medicalCommittee])
#guard !s032_b (.proceedingOf .complianceOfficer)
#guard s032_c { of_ := .complianceOfficer }
#guard s032_c { of_ := .other, providedBy := some (.medicalCommittee, .hospitalDistrict) }
#guard !s032_c { of_ := .other, providedBy := some (.medicalCommittee, .hmo .publicHospital) }
#guard !s032_c { of_ := .medicalCommittee, regularCourse := true }
#guard s032_c { of_ := .medicalCommittee, isRecord := false, regularCourse := true }
#guard !s032_c { of_ := .complianceOfficer, officerProperFunction := false }
#guard !s032_c { of_ := .other, providedBy := some (.complianceOfficer, .hospitalDistrict),
                 officerProperFunction := false }
#guard s032_c { of_ := .medicalCommittee, officerProperFunction := false }
#guard !s032_d false
#guard !s032_e false
#guard s032_g .healthScienceCenter true && !s032_g .hospital true

/-! ## 2. § 161.134: retaliation against employees

§ 161.131(3), (7) and (10) give "hospital", "mental health facility" and
"treatment facility" the meanings of §§ 241.003, 571.003 and 464.001. -/

inductive Facility where
  | hospital | mentalHealthFacility | treatmentFacility | other
  deriving DecidableEq, Repr

/-- "suspend or terminate the employment of or discipline or otherwise
discriminate against" -/
inductive Adverse where
  | suspension | termination | discipline | otherDiscrimination
  deriving DecidableEq, Repr

/-- To whom the report went. (a) names four. -/
inductive Recipient where
  | supervisor | facilityAdministrator | stateRegulatoryAgency | lawEnforcementAgency | other
  deriving DecidableEq, Repr

/-- What was reported: "a violation of law, including a violation of this
chapter, a rule adopted under this chapter, or a rule of another agency".
`noViolation`: the conduct reported was not in fact a violation. -/
inductive Reported where
  | violationOfLaw | chapterViolation | chapterRuleViolation | otherAgencyRuleViolation
  | noViolation
  deriving DecidableEq, Repr

structure Claim where
  facility : Facility := .hospital
  /-- The claimant is an employee of the facility. -/
  employee : Bool := true
  action : Adverse := .termination
  actionOn : Day
  recipient : Recipient := .supervisor
  reported : Reported := .violationOfLaw
  reportedOn : Day
  /-- The report was made in good faith: the reporter believed that the conduct
  was a violation of law, and the belief was reasonable in light of the
  reporter's training and experience. (a) needs it where the conduct was no
  violation, and (f) presumes only from "a report in good faith". -/
  goodFaith : Bool := true
  /-- The plaintiff proves the action was "for reporting". -/
  provesForReporting : Bool := false
  /-- The facility rebuts the presumption. -/
  presumptionRebutted : Bool := false
  deriving DecidableEq, Repr

/-- The report is one (a) protects: made to one of the four, and either of
conduct that was a violation or made in good faith, though the conduct was none
(*El Paso Healthcare System, Ltd. v. Murphy*, 518 S.W.3d 412 (Tex. 2017),
reading § 161.135 together with this section;
`CaseLaw.goodFaithNotAnElement`). **A choice:** a report of an actual violation
is protected with or without good faith, which the case did not decide
(`CaseLaw.trueReportWithoutGoodFaith`). -/
def protectedReport (c : Claim) : Bool :=
  c.recipient != .other && (c.reported != .noViolation || c.goodFaith)

/-- § 161.134(f): the presumption, "if the suspension, termination, discipline,
or discrimination occurs before the 60th day after the date on which the
plaintiff made a report in good faith". The 59th day after is the last.
**Choices:** an action before the report raises no presumption
(`CaseLaw.actionBeforeReport`), and the window is not carried past a weekend,
since nobody has to act in it (`CaseLaw.presumptionWindowRollsOver`). -/
def s134_f_presumed (c : Claim) : Bool :=
  protectedReport c && c.goodFaith
    && decide (c.reportedOn ≤ c.actionOn) && decide (c.actionOn < c.reportedOn.plus 60)

/-- § 161.134(f): "A plaintiff suing under this section has the burden of proof,
except that it is a rebuttable presumption" that the action was for making a
report. -/
def s134_f_forReporting (c : Claim) : Bool :=
  (s134_f_presumed c && !c.presumptionRebutted) || c.provesForReporting

/-- § 161.134(a): the facility violates it. Good faith is an element of (f)'s
presumption, and of (a) where the conduct reported was no violation
(`protectedReport`). -/
def s134_a (c : Claim) : Bool :=
  c.facility != .other && c.employee && protectedReport c && s134_f_forReporting c

inductive Remedy where
  /-- (b) -/
  | injunction
  /-- (c): actual damages, "including damages for mental anguish even if an
  injury other than mental anguish is not shown" -/
  | actualDamagesWithMentalAnguish
  /-- (d) -/
  | exemplaryDamages | reasonableAttorneyFees
  /-- (e)(1)–(3) -/
  | reinstatement | lostWages | fringeBenefitsOrSeniority
  deriving DecidableEq, Repr

/-- § 161.134(b)–(e): what a plaintiff who prevails may have. (e)'s three are
"if applicable": `lostPosition`, `lostPay`, `lostBenefitsOrSeniority`. -/
def s134_remedies (c : Claim) (lostPosition lostPay lostBenefitsOrSeniority : Bool) :
    List Remedy :=
  if s134_a c then
    [.injunction, .actualDamagesWithMentalAnguish, .exemplaryDamages, .reasonableAttorneyFees]
      ++ (if lostPosition then [.reinstatement] else [])
      ++ (if lostPay then [.lostWages] else [])
      ++ (if lostBenefitsOrSeniority then [.fringeBenefitsOrSeniority] else [])
  else []

/-- § 161.134(g): the district court of the county in which "the plaintiff was
employed by the defendant" or "the defendant conducts business". -/
def s134_g (county employedIn : String) (defendantBusiness : List String) : Bool :=
  county == employedIn || defendantBusiness.contains county

/-- A day that does not end a period (Gov't Code § 311.014(b)). -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- § 161.134(h): the last day to sue, "before the 180th day after the date the
alleged violation occurred or was discovered by the employee through the use of
reasonable diligence". The 179th day is the last, carried past a weekend or
holiday (Gov't Code § 311.014(b), applied by § 1.002). **Choices:** the later
of the two dates starts the count (`CaseLaw.discoveryStartsTheCount`), and a
period the text ends "before" a day is extended like any other
(`CaseLaw.suitDayRollsOver`). -/
def s134_h_lastDay (holiday : Holidays) (occurred discoverable : Day) : Day :=
  ((occurred.later discoverable).plus 179).rollPast (closed holiday)

def s134_h (holiday : Holidays) (occurred discoverable sued : Day) : Bool :=
  decide (sued ≤ s134_h_lastDay holiday occurred discoverable)

/-- § 161.134(i): "This section does not abrogate any other right to sue or
interfere with any other cause of action." So missing (h) loses only this
suit. -/
def s134_i_otherActionsBarred : Bool := false

structure Posting where
  prominentAndConspicuous : Bool
  /-- "in a public area of the facility that is readily available to patients,
  residents, employees, and visitors" -/
  publicAreaReadilyAvailable : Bool
  saysEmployeesAndStaffProtected : Bool
  inEnglish : Bool
  inSecondLanguage : Bool
  deriving DecidableEq, Repr

/-- § 161.134(j). -/
def s134_j (p : Posting) : Bool :=
  p.prominentAndConspicuous && p.publicAreaReadilyAvailable
    && p.saysEmployeesAndStaffProtected && p.inEnglish && p.inSecondLanguage

/-- A nurse reports on Monday 4 January 2027 and is fired on 4 March, the 59th
day after: presumed. On 5 March, the 60th: not. -/
def nurse : Claim := { reportedOn := date 2027 1 4, actionOn := date 2027 3 4 }

#guard s134_f_presumed nurse && s134_a nurse
#guard !s134_f_presumed { nurse with actionOn := date 2027 3 5 }
#guard s134_a { nurse with actionOn := date 2027 3 5, provesForReporting := true }
#guard !s134_a { nurse with presumptionRebutted := true }
#guard s134_a { nurse with presumptionRebutted := true, provesForReporting := true }
#guard !s134_f_presumed { nurse with goodFaith := false }
#guard s134_a { nurse with goodFaith := false, provesForReporting := true }
-- The conduct reported was no violation: the report is protected if made in good
-- faith, and not otherwise, even with the motive proved (*Murphy*).
#guard s134_a { nurse with reported := .noViolation }
#guard s134_a { nurse with reported := .noViolation, provesForReporting := true }
#guard !s134_a
  { nurse with reported := .noViolation, goodFaith := false, provesForReporting := true }
#guard !s134_f_presumed { nurse with actionOn := date 2027 1 3 }
#guard !s134_a { nurse with recipient := .other, provesForReporting := true }
#guard !s134_a { nurse with employee := false }
#guard !s134_a { nurse with facility := .other }
#guard (s134_remedies nurse true true false).length == 6
#guard s134_g "Bexar" "Travis" ["Bexar"] && !s134_g "Harris" "Travis" ["Bexar"]
-- Violation 4 January 2027: the 179th day is Friday 2 July 2027.
#guard s134_h_lastDay noHolidays (date 2027 1 4) (date 2027 1 4) == date 2027 7 2
#guard s134_h noHolidays (date 2027 1 4) (date 2027 1 4) (date 2027 7 2)
#guard !s134_h noHolidays (date 2027 1 4) (date 2027 1 4) (date 2027 7 3)
-- The 179th day after 5 January is Saturday 3 July: Monday the 5th, or the 6th
-- when the 5th is a holiday.
#guard s134_h_lastDay noHolidays (date 2027 1 5) (date 2027 1 5) == date 2027 7 5
#guard s134_h_lastDay (· == date 2027 7 5) (date 2027 1 5) (date 2027 1 5) == date 2027 7 6
#guard s134_h noHolidays (date 2027 1 4) (date 2027 3 1) (date 2027 8 27)
#guard !s134_j ⟨true, true, true, true, false⟩

/-! ## 3. § 312.007: academic medical staff -/

inductive AcademicEntity where
  | medicalAndDentalUnit | supportedSchool | coordinatingEntity | other
  deriving DecidableEq, Repr

/-- "a director, trustee, officer, intern, resident, fellow, faculty member, or
other associated health care professional or employee" -/
inductive Role where
  | director | trustee | officer | intern | resident | fellow | facultyMember
  | otherAssociatedProfessional | employee | other
  deriving DecidableEq, Repr

/-- The hospital where the work is done. -/
inductive HospitalKind where
  | publicHospital | nonprofit | otherHospital
  deriving DecidableEq, Repr

/-- The § 312.004 contract, as § 312.005 needs it. -/
structure Contract where
  /-- The day it was filed with ("submitted to") the department. -/
  filed : Option Day := none
  /-- Who filed it. `other` is none of (e)(2)'s three, a public hospital for
  one. -/
  filedBy : AcademicEntity := .medicalAndDentalUnit
  /-- The one who filed is "a party to the contract". -/
  filerIsParty : Bool := true
  approved : Option Day := none
  disapproved : Option Day := none
  deriving DecidableEq, Repr

/-- § 312.005(a), (e): in effect on `d` when submitted and either (1) "approved
by the department" by then, or (2) on or after "the 31st day after the date on
which the contract is filed with the department by a medical and dental unit,
supported medical or dental school, or coordinating entity that is a party to the
contract", if the department "does not approve or disapprove the contract within
30 days after the date on which the contract is filed". -/
def s005_effective (d : Day) (c : Contract) : Bool :=
  match c.filed with
  | none => false
  | some f =>
    c.approved.any (fun a => decide (a ≤ d))
      || (c.filedBy != .other && c.filerIsParty
          && !c.approved.any (fun a => decide (a ≤ f.plus 30))
          && !c.disapproved.any (fun x => decide (x ≤ f.plus 30))
          && decide (f.plus 31 ≤ d))

structure Agreement where
  unitAgrees : Bool := false
  schoolAgrees : Bool := false
  hospital : HospitalKind := .publicHospital
  /-- To provide patient care, or to perform clinical education, training or
  research, "in a coordinated or cooperative manner". -/
  coordinatedCareOrTraining : Bool := true
  contract : Contract := {}
  deriving DecidableEq, Repr

inductive AgreementText where
  /-- 1989: "a medical and dental unit and a supported medical or dental school
  agree ... in a public hospital". -/
  | original
  /-- S.B. 1066 (2017): "the medical and dental unit or supported medical or
  dental school agrees ... in a public or nonprofit hospital". -/
  | from2017
  deriving DecidableEq, Repr

def AgreementText.since : AgreementText → Day
  | .original => date 1989 9 1
  | .from2017 => date 2017 6 12

/-- § 312.003 for an act or omission on `d`. In the original text "and" is read
as "or", so the agreement of the unit or of a supported school is enough
(*Bustillos v. Jacobs*, 190 S.W.3d 728, 735 (Tex. App.—San Antonio 2005, no
pet.), on a unit's agreement; `CaseLaw.oldTextUnitAlone`); the hospital must
still be a public one. The contract must also have
taken effect (`CaseLaw.contractMustTakeEffect_ruling`, decided on the
public-hospital text). **A choice:** the same is required for a nonprofit
hospital, which § 312.004(a) and (c) do not name as a contracting party. -/
def s003_applies (d : Day) (a : Agreement) : Bool :=
  a.coordinatedCareOrTraining && s005_effective d a.contract &&
    match inForceOn AgreementText.since [.original, .from2017] d with
    | some .original => (a.unitAgrees || a.schoolAgrees) && a.hospital == .publicHospital
    | some .from2017 => (a.unitAgrees || a.schoolAgrees) && a.hospital != .otherHospital
    | none => false

structure Staff where
  entity : AcademicEntity
  role : Role
  deriving DecidableEq, Repr

/-- A person § 312.007(a) and (b) name, of a unit, school or entity. -/
def s007_named (p : Staff) : Bool := p.entity != .other && p.role != .other

/-- For what purpose a status is claimed. -/
inductive Purpose where
  /-- Indemnification under CPRC ch. 104. -/
  | chapter104
  /-- "determining the liability, if any, of the person" -/
  | personLiability
  | other
  deriving DecidableEq, Repr

/-- § 312.007(a), first clause: "A medical and dental unit, supported medical or
dental school, or coordinating entity is a state agency". **A choice:** for the
two purposes the sentence goes on to name, as a majority of the Fourteenth Court
of Appeals is reported to have held (`CaseLaw.entityStateAgencyForAllPurposes`). -/
def s007_a_entityStateAgency (d : Day) (a : Agreement) (e : AcademicEntity) (p : Purpose) : Bool :=
  s003_applies d a && e != .other && p != .other

/-- § 312.007(a), second clause: the person "is an employee of a state agency for
purposes of Chapter 104, Civil Practice and Remedies Code, and for purposes of
determining the liability, if any, of the person for the person's acts or
omissions while engaged in the coordinated or cooperative activities". **A
choice:** "while engaged" limits the second purpose, the one whose words it
follows (`CaseLaw.whileEngagedLimitsChapter104`). -/
def s007_a_employee (d : Day) (a : Agreement) (p : Staff) (purpose : Purpose)
    (whileEngaged : Bool) : Bool :=
  s003_applies d a && s007_named p &&
    match purpose with
    | .chapter104 => true
    | .personLiability => whileEngaged
    | .other => false

/-- Dismissal under CPRC § 101.106(f) is part of determining liability
(`CaseLaw.statusReaches101106f_ruling`). -/
def s007_a_employeeFor101106f (d : Day) (a : Agreement) (p : Staff) (whileEngaged : Bool) : Bool :=
  s007_a_employee d a p .personLiability whileEngaged

/-- How the claim against the unit, school or entity stands. -/
inductive ClaimOutcome where
  | judgment | settlement
  /-- Filed and not yet decided, or only filed. -/
  | filedOnly
  | none_
  deriving DecidableEq, Repr

structure LaterAction where
  /-- The claim against the unit, school or entity was under CPRC ch. 101. -/
  underChapter101 : Bool := true
  outcome : ClaimOutcome
  sameSubjectMatter : Bool := true
  sameClaimant : Bool := true
  /-- The defendant belongs to that same unit, school or entity. -/
  ofThatEntity : Bool := true
  defendant : Staff
  /-- "whose act or omission gave rise to the claim" -/
  actGaveRise : Bool := true
  deriving DecidableEq, Repr

/-- § 312.007(b): "A judgment in an action or settlement of a claim ... under
Chapter 101 ... bars any action involving the same subject matter by the
claimant against" the individual. Filing alone is not in (b)
(`CaseLaw.filingAloneBars`). -/
def s007_b_bars (d : Day) (a : Agreement) (l : LaterAction) : Bool :=
  s003_applies d a && l.underChapter101
    && (l.outcome == .judgment || l.outcome == .settlement)
    && l.sameSubjectMatter && l.sameClaimant && l.ofThatEntity
    && s007_named l.defendant && l.actGaveRise

structure Resident where
  graduateMedicalEducation : Bool := true
  hospital : HospitalKind
  /-- "in association with a medical and dental unit" -/
  withMedicalAndDentalUnit : Bool := true
  /-- The unit pays a stipend or other payment. (c) says this does not matter. -/
  paidByUnit : Bool
  deriving DecidableEq, Repr

/-- § 312.007(c), added effective June 12, 2017: the resident "is an employee of
a state agency regardless of whether the resident receives a stipend or other
payment". It names no purpose and no "while engaged". **A choice:** the Act had
no transition clause; it is applied to acts on or after that day
(`CaseLaw.residentSubsectionForEarlierActs`). -/
def s007_c (d : Day) (a : Agreement) (r : Resident) : Bool :=
  decide (date 2017 6 12 ≤ d) && s003_applies d a && r.graduateMedicalEducation
    && r.hospital != .otherHospital && r.withMedicalAndDentalUnit

def approvedContract : Contract := { filed := some (date 2016 1 4), approved := some (date 2016 2 1) }
def unitOnly : Agreement := { unitAgrees := true, contract := approvedContract }
def schoolOnly : Agreement := { schoolAgrees := true, contract := approvedContract }
def faculty : Staff := { entity := .medicalAndDentalUnit, role := .facultyMember }

-- Filed 4 January 2016 and ignored: in effect on 4 February, the 31st day.
#guard !s005_effective (date 2016 2 3) { filed := some (date 2016 1 4) }
#guard s005_effective (date 2016 2 4) { filed := some (date 2016 1 4) }
-- Filed only by the public hospital: no effect by lapse, only by approval.
#guard !s005_effective (date 2016 2 4) { filed := some (date 2016 1 4), filedBy := .other }
#guard !s005_effective (date 2016 2 4) { filed := some (date 2016 1 4), filerIsParty := false }
#guard s005_effective (date 2016 2 4) { approvedContract with filedBy := .other }
#guard !s005_effective (date 2016 3 1)
  { filed := some (date 2016 1 4), disapproved := some (date 2016 2 1) }
#guard s005_effective (date 2016 2 1) approvedContract && !s005_effective (date 2016 1 31) approvedContract
-- Before June 12, 2017, either agreement alone is enough in a public hospital.
#guard s003_applies (date 2017 6 11) unitOnly && s003_applies (date 2017 6 11) schoolOnly
#guard !s003_applies (date 2017 6 11) { contract := approvedContract }
#guard !s003_applies (date 2017 6 11) { schoolOnly with hospital := .nonprofit }
#guard s003_applies (date 2017 6 12) schoolOnly
#guard !s003_applies (date 2017 6 11) { unitOnly with hospital := .nonprofit }
#guard s003_applies (date 2017 6 12) { unitOnly with hospital := .nonprofit }
#guard !s003_applies (date 2020 1 1) { unitAgrees := true }
#guard s007_a_employee (date 2020 1 1) unitOnly faculty .chapter104 false
#guard !s007_a_employee (date 2020 1 1) unitOnly faculty .personLiability false
#guard s007_a_employeeFor101106f (date 2020 1 1) unitOnly faculty true
#guard !s007_a_employee (date 2020 1 1) unitOnly { faculty with role := .other } .chapter104 true
#guard s007_a_entityStateAgency (date 2020 1 1) unitOnly .supportedSchool .chapter104
#guard !s007_a_entityStateAgency (date 2020 1 1) unitOnly .supportedSchool .other
#guard s007_b_bars (date 2020 1 1) unitOnly { outcome := .settlement, defendant := faculty }
#guard !s007_b_bars (date 2020 1 1) unitOnly { outcome := .filedOnly, defendant := faculty }
#guard s007_c (date 2020 1 1) unitOnly { hospital := .nonprofit, paidByUnit := false }
#guard !s007_c (date 2017 6 11) unitOnly { hospital := .publicHospital, paidByUnit := false }

/-! ## 4. § 711.002: disposition of remains -/

/-- The priority classes of § 711.002(a)(1)–(7). -/
inductive Priority where
  /-- (1) "the person designated in a written instrument signed by the decedent" -/
  | designated
  /-- (2) -/
  | spouse
  /-- (3) "any one of the decedent's surviving adult children" -/
  | adultChild
  /-- (4) "either one of the decedent's surviving parents" -/
  | parent
  /-- (5) "any one of the decedent's surviving adult siblings" -/
  | adultSibling
  /-- (6) "any one or more of the duly qualified executors or administrators" -/
  | executor
  /-- (7) "any adult person in the next degree of kinship in the order named by
  law to inherit" -/
  | nextOfKin
  deriving DecidableEq, Repr

def Priority.rank : Priority → Nat
  | .designated => 1 | .spouse => 2 | .adultChild => 3 | .parent => 4
  | .adultSibling => 5 | .executor => 6 | .nextOfKin => 7

/-- The classes the text limits to adults. -/
def Priority.adultsOnly : Priority → Bool
  | .adultChild | .adultSibling | .nextOfKin => true
  | _ => false

/-- The laws under which (l)(2)'s protective order is applied for or issued:
CCP ch. 7B subch. A, CCP art. 17.292, Family Code § 6.504, or Family Code
Title 4, Subtitle B. -/
inductive OrderLaw where
  | ccpChapter7BSubchapterA | ccpArticle17292 | familyCode6504 | familyCodeTitle4SubtitleB
  | other
  deriving DecidableEq, Repr

structure Accusation where
  /-- "in connection with the decedent's death" -/
  inConnectionWithDeath : Bool := true
  /-- "a crime under Chapter 19, Penal Code" -/
  chapter19Crime : Bool := true
  /-- "that involves family violence against the decedent" -/
  familyViolenceAgainstDecedent : Bool := true
  arrested : Bool := false
  warrantIssued : Bool := false
  indictmentFiled : Bool := false
  deriving DecidableEq, Repr

def Accusation.covered (a : Accusation) : Bool :=
  a.inConnectionWithDeath && a.chapter19Crime && a.familyViolenceAgainstDecedent

structure Survivor where
  name : String
  cls : Priority
  surviving : Bool := true
  age : Nat := 40
  /-- Within (7): a smaller number is a nearer degree. -/
  degree : Nat := 0
  /-- The day the person learned of the death, if ever. -/
  noticeOn : Option Day := none
  /-- The day the person made final arrangements or appointed someone to. -/
  arrangedOn : Option Day := none
  accusation : Option Accusation := none
  /-- The law of a protective order the decedent applied for against or with
  respect to this person. -/
  decedentAppliedUnder : Option OrderLaw := none
  /-- The law of a protective order issued against or with respect to this
  person, whoever it protects. -/
  orderIssuedUnder : Option OrderLaw := none
  deriving DecidableEq, Repr

/-- "adult": 18 or older (CPRC § 129.001). Removal of a minor's disabilities is
not modelled. -/
def isAdult (age : Nat) : Bool := 18 ≤ age

/-- The person is in the (a) list: surviving, and adult where the class says so. -/
def s002_a_listed (s : Survivor) : Bool :=
  s.surviving && (!s.cls.adultsOnly || isAdult s.age)

inductive DisqualificationText where
  /-- H.B. 549 (2011), kept by S.B. 988 (2015): an indictment. -/
  | indictment2011
  /-- H.B. 3161 (2023): an arrest or warrant, or a protective order. -/
  | current
  deriving DecidableEq, Repr

def DisqualificationText.since : DisqualificationText → Day
  | .indictment2011 => date 2011 6 17
  | .current => date 2023 9 1

def orderUnderListedLaw (o : Option OrderLaw) : Bool := o.any (· != .other)

/-- § 711.002(l) as each text has it. The current text: "(1) in connection with
the decedent's death, the person has been arrested or an arrest warrant has been
issued" for a Chapter 19 crime involving family violence against the decedent;
"or (2) the decedent had filed an application for a protective order against or
with respect to the person" under a listed law, "or an order has been issued
against or with respect to the person under one of those provisions". **A
choice:** the order need not concern the decedent
(`CaseLaw.orderProtectingSomeoneElse`). -/
def s002_l_under : DisqualificationText → Survivor → Bool
  | .indictment2011, s => s.accusation.any fun a => a.covered && a.indictmentFiled
  | .current, s =>
    (s.accusation.any fun a => a.covered && (a.arrested || a.warrantIssued))
      || orderUnderListedLaw s.decedentAppliedUnder || orderUnderListedLaw s.orderIssuedUnder

/-- (l): "A person listed in Subsection (a) may not control the disposition".
**A choice:** the text is chosen by the date of death
(`CaseLaw.disqualificationVersion`). -/
def s002_l (died : Day) (s : Survivor) : Bool :=
  match inForceOn DisqualificationText.since [.indictment2011, .current] died with
  | some v => s002_l_under v s
  | none => false

/-- (a-1): arrangements must be made "before the earlier of the 6th day after the
date the person received notice of the decedent's death or the 10th day after the
date the decedent died". A person with no notice has only the second. -/
def s002_a1_deadline (died : Day) (noticeOn : Option Day) : Day :=
  match noticeOn with
  | some n => (n.plus 6).earlier (died.plus 10)
  | none => died.plus 10

/-- The last day to act: the day before, carried past a weekend or holiday
(**a choice**, Gov't Code § 311.014(b); `CaseLaw.arrangementDayRollsOver`). -/
def s002_a1_lastDay (holiday : Holidays) (died : Day) (noticeOn : Option Day) : Day :=
  ((s002_a1_deadline died noticeOn).minus 1).rollPast (closed holiday)

/-- (a-1): "If the person with the right to control ... fails to make final
arrangements or appoint another person" in time, that person "is presumed to be
unable or unwilling" and the right "is terminated". `reached` is the day the
right came to the person. **Choices:** one whose last day had already run when
the right arrived never failed as "the person with the right", and gets no new
period (`CaseLaw.successorAfterTenthDay`); the presumption is not rebuttable
(`CaseLaw.unwillingnessRebuttable`); (a-1), effective September 1, 2011 (S.B.
1167 § 2, H.B. 2495 § 2), ends no right after an earlier death
(`CaseLaw.forfeitureForEarlierDeaths`). -/
def s002_a1_terminated (holiday : Holidays) (died asOf reached : Day) (s : Survivor) : Bool :=
  let last := s002_a1_lastDay holiday died s.noticeOn
  decide (date 2011 9 1 ≤ died) && decide (reached ≤ last) && !(s.arrangedOn.any fun a => decide (a ≤ last))
    && decide (last < asOf)

/-- In the list and not disqualified by (l). -/
def s002_eligible (died : Day) (s : Survivor) : Bool := s002_a_listed s && !s002_l died s

/-- Smaller comes first: (1) to (6), then the degrees of (7). -/
def Survivor.order (s : Survivor) : Nat :=
  if s.cls = .nextOfKin then s.cls.rank + s.degree else s.cls.rank

/-- Those of `pool` none comes before. -/
def firstInLine (pool : List Survivor) : List Survivor :=
  pool.filter fun s => pool.all fun t => decide (s.order ≤ t.order)

/-- The right goes down the line from `reached`: the first who have not lost it
keep it; when all of them have, it passes on the day after the last of them
lost it. `fuel` bounds the number of classes. -/
def passDown (holiday : Holidays) (died asOf : Day) :
    Nat → Day → List Survivor → List Survivor
  | 0, _, _ => []
  | fuel + 1, reached, pool =>
    let first := firstInLine pool
    let kept := first.filter fun s => !s002_a1_terminated holiday died asOf reached s
    if kept.isEmpty then
      let next := first.foldl
        (fun d s => d.later ((s002_a1_lastDay holiday died s.noticeOn).plus 1)) reached
      passDown holiday died asOf fuel next
        (pool.filter fun s => first.all fun t => decide (t.order < s.order))
    else kept

/-- (a), (a-1)(2) and (d): who has the right on `asOf`. "A person listed in
Subsection (a) has the right, duty, and liability ... only if there is no person
in a priority listed before the person." (a-1)(2) passes a terminated right
first to "any other person in the same priority class", then to the classes in
the order of (a). **A choice:** a person (l) disqualifies is not counted as one
ahead of anyone (`CaseLaw.disqualifiedStillPrecedes`). (a)'s "unless" clause,
on written directions, is taken up by `s002_a_entitlement`. -/
def s002_holders (holiday : Holidays) (died asOf : Day) (people : List Survivor) : List Survivor :=
  let pool := people.filter (s002_eligible died)
  passDown holiday died asOf pool.length died pool

/-- (a-2): the DD Form 93 "controls over any other written instrument described
by Subsection (a)(1) or (g) with respect to designating a person", when it was
in effect at death and the decedent "died in a manner described by 10 U.S.C.
Sections 1481(a)(1) through (8)". -/
def s002_a2_designee (dd93InEffect diedInCoveredManner : Bool)
    (dd93Designee instrumentDesignee : Option String) : Option String :=
  if dd93InEffect && diedInCoveredManner && dd93Designee.isSome then dd93Designee
  else instrumentDesignee

/-- (a-2), second sentence: "Notwithstanding Subsections (b) and (c), the form is
legally sufficient if it is properly completed, signed by the decedent, and
witnessed in the manner required by the form." -/
def s002_a2_sufficient (properlyCompleted signed witnessedAsFormRequires : Bool) : Bool :=
  properlyCompleted && signed && witnessedAsFormRequires

inductive Payer where
  | personExercising | estate
  deriving DecidableEq, Repr

/-- (a) and (a-3): who is "liable for the reasonable cost of interment".
`capacity` is the class under which the right is exercised. An executor or
administrator acting under (a)(6) binds the estate and "is not individually
liable". **A choice:** one who is also executor but acts under another class is
liable as that class (`CaseLaw.executorActingInAnotherClass`). -/
def s002_a3_liable (capacity : Priority) : Payer :=
  if capacity = .executor then .estate else .personExercising

/-- (a-3): the person "may seek reimbursement for that cost from the decedent's
estate". -/
def s002_a3_mayReimburse (capacity : Priority) : Bool :=
  s002_a3_liable capacity == .personExercising

structure Appointment where
  signedOn : Day
  /-- "designates a person to control the disposition" -/
  designates : Bool := true
  decedentSigned : Bool := true
  acknowledged : Bool := true
  /-- "the agent or successor agent signs the instrument before acting" -/
  agentSignedBeforeActing : Bool := true
  /-- Before September 1, 2015: "complies substantially with Subsection (b)". -/
  substantiallyInForm : Bool := true
  properlyCompleted : Bool := true
  /-- Before September 1, 2015: signed by "the agent, and each successor agent". -/
  everyAgentSigned : Bool := true
  deriving DecidableEq, Repr

/-- (c): "legally sufficient under Subsection (a)(1) if" the four things hold.
H.B. 3070 (2015) § 2 and H.B. 2248 (2019) § 3 leave the validity of an earlier
document to the law when it was executed, so one signed before September 1, 2015
is tested by the earlier words. **A choice:** the four are required, not merely
enough (`CaseLaw.insufficientInstrumentStillDesignates`). -/
def s002_c_sufficient (a : Appointment) : Bool :=
  if date 2015 9 1 ≤ a.signedOn then
    a.designates && a.decedentSigned && a.acknowledged && a.agentSignedBeforeActing
  else
    a.substantiallyInForm && a.properlyCompleted && a.decedentSigned && a.everyAgentSigned
      && a.acknowledged

inductive MarriageEnd where
  | divorce | annulment | declaredVoid
  deriving DecidableEq, Repr

/-- (c), second sentence: the spouse's designation "is revoked when the marriage
... is dissolved by divorce, annulled, or declared void before the decedent's
death", "Unless the instrument provides otherwise". H.B. 2248 (2019) § 4 applies
its changes to instruments whenever made (`CaseLaw.oldInstrumentAnnulment`).
**A choice:** these words are applied whatever the date of death, though before
September 1, 2019 (c) named only divorce, and before September 1, 2015 it
revoked nothing (`CaseLaw.spouseRevocationForEarlierDeaths`). -/
def s002_c_spouseRevoked (providesOtherwise : Bool) (ended : Option (MarriageEnd × Day))
    (died : Day) : Bool :=
  !providesOtherwise && ended.any fun e => decide (e.2 < died)

/-- (c), last sentence: "modified or revoked only by a subsequent written
instrument that complies with this subsection". `laterThatDay` says that of two
signed on one day `later` was signed after `original`. **A choice:** one that
names nobody cannot have an agent's signature, so a bare revocation complies
when signed and acknowledged (`CaseLaw.bareRevocation`). -/
def s002_c_changeEffective (original later : Appointment) (laterThatDay : Bool := false) :
    Bool :=
  (decide (original.signedOn < later.signedOn)
    || (original.signedOn == later.signedOn && laterThatDay)) &&
    (if later.designates then s002_c_sufficient later
     else later.decedentSigned && later.acknowledged)

/-- (e): who inters "If there is no person with the duty to inter under
Subsection (a)". -/
inductive PublicInterer where
  /-- (1) "the person conducting the inquest" -/
  | personConductingInquest
  /-- (2) "the county in which the death occurred" -/
  | countyOfDeath
  deriving DecidableEq, Repr

/-- (a) and (d): who has the duty to inter: the first in line of those listed.
**Choices:** (a-1) does not move it, for (a-1)(1) terminates only "the person's
right to control the disposition", and (a-1)(2) passes only "the right to
control". One (l) disqualifies is left out, since (a) opens "Except as provided
by Subsection (l)" before it names the duty, though (l) itself says only "may not
control" (`CaseLaw.dutyAfterRightEnds` records both). -/
def s002_a_dutyToInter (died : Day) (people : List Survivor) : List Survivor :=
  firstInLine (people.filter (s002_eligible died))

/-- (e): the public body that inters when "there is no person with the duty to
inter under Subsection (a)". `none` when there is such a person, whether or not
that person still has the right to control. -/
def s002_e (died : Day) (people : List Survivor) (inquestHeld : Bool) :
    Option PublicInterer :=
  if (s002_a_dutyToInter died people).isEmpty then
    some (if inquestHeld then .personConductingInquest else .countyOfDeath)
  else none

/-- (f): one who represents knowing the decedent's identity and, "to procure the
disposition", "signs an order or statement, other than a death certificate,
warrants the identity" and is liable for all damages that result "directly or
indirectly" from that warrant. -/
def s002_f_warrants (representsKnowsIdentity toProcureDisposition signsOrderOrStatement
    isDeathCertificate : Bool) : Bool :=
  representsKnowsIdentity && toProcureDisposition && signsOrderOrStatement && !isDeathCertificate

/-- (g): where written directions may be. -/
inductive DirectionsIn where
  | will | prepaidFuneralContract
  /-- "a written instrument signed and acknowledged by such person" -/
  | writtenInstrument (signed acknowledged : Bool)
  deriving DecidableEq, Repr

/-- (g), first sentence. -/
def s002_g_directions : DirectionsIn → Bool
  | .will | .prepaidFuneralContract => true
  | .writtenInstrument s a => s && a

/-- (g): "modified or revoked only by a subsequent writing signed and
acknowledged by such person". -/
def s002_g_changeEffective (subsequent signed acknowledged : Bool) : Bool :=
  subsequent && signed && acknowledged

/-- (g), second sentence: a party to the prepaid or funeral contract "who fails
to honor the contract is liable for the additional expenses" the breach causes. -/
def s002_g_breachLiability (failsToHonor : Bool) (additionalExpenses : Cents) : Cents :=
  if failsToHonor then additionalExpenses else 0

/-- (g), third sentence: the directions may govern the inscription on a marker
for a plot "in which the decedent had the right of sepulture at the time of death
and in which plot the decedent is subsequently interred". -/
def s002_g_inscription (hadRightOfSepultureAtDeath interredThere : Bool) : Bool :=
  hadRightOfSepultureAtDeath && interredThere

/-- (g), last sentence, and the "unless" clause of (a): the person otherwise
entitled "shall faithfully carry out the directions ... to the extent that the
decedent's estate or the person controlling the disposition are financially able
to do so". -/
def s002_g_mustCarryOut (d : DirectionsIn) (estateAble controllerAble : Bool) : Bool :=
  s002_g_directions d && (estateAble || controllerAble)

structure Entitlement where
  /-- "The person otherwise entitled to control the disposition". -/
  persons : List Survivor
  /-- Such a person "shall faithfully carry out the directions of the
  decedent". -/
  mustCarryOut : Bool
  deriving Repr

/-- (a) with its clause "unless a decedent has left directions in writing ... as
provided in Subsection (g)", and (g)'s last sentence. **A choice:** directions
do not displace the list. The same persons hold the place, as "The person
otherwise entitled", and are bound by the directions so far as the money allows.
On the other reading no listed person has the right, duty or liability under (a)
once directions are left (`CaseLaw.directionsDisplaceList`). `directions` are
ones still in force; whether a will's are, when it is not probated or is declared
invalid, is `s002_h`. -/
def s002_a_entitlement (holiday : Holidays) (died asOf : Day) (directions : Option DirectionsIn)
    (estateAble controllerAble : Bool) (people : List Survivor) : Entitlement where
  persons := s002_holders holiday died asOf people
  mustCarryOut := directions.any fun d => s002_g_mustCarryOut d estateAble controllerAble

inductive Probate where
  | notYet | probated
  /-- "the will is not probated" -/
  | neverProbated
  /-- "or is declared invalid for testamentary purposes" -/
  | declaredInvalid
  deriving DecidableEq, Repr

/-- (h): directions in a will "shall be carried out immediately without the
necessity of probate"; if it is not probated or is declared invalid they "are
valid to the extent to which they have been acted on in good faith". -/
def s002_h (p : Probate) (actedOnInGoodFaith : Bool) : Bool :=
  match p with
  | .notYet | .probated => true
  | .neverProbated | .declaredInvalid => actedOnInGoodFaith

inductive Business where
  | cemeteryOrganization | crematoryOrColumbariumBusiness | funeralDirector | embalmer
  | funeralEstablishment | other
  deriving DecidableEq, Repr

/-- (i): not liable "for carrying out the written directions of a decedent or the
directions of any person who represents that the person is entitled to control
the disposition". -/
def s002_i_immune (b : Business) (carriesOutDecedentsWrittenDirections
    carriesOutDirectionsOfOneClaimingEntitlement : Bool) : Bool :=
  b != .other &&
    (carriesOutDecedentsWrittenDirections || carriesOutDirectionsOfOneClaimingEntitlement)

/-- (k), second sentence: "A cemetery organization or funeral establishment shall
not be liable for refusing to accept the decedent's remains, or to inter or
otherwise dispose of" them until a court order "or other suitable confirmation"
that the dispute is resolved. Fewer businesses than (i) names. The dispute goes
to "a court with jurisdiction over probate proceedings for the decedent,
regardless of whether a probate proceeding has been initiated". -/
def s002_k_mayRefuse (b : Business) (disputeAmongListedPersons confirmed : Bool) : Bool :=
  (b == .cemeteryOrganization || b == .funeralEstablishment)
    && disputeAmongListedPersons && !confirmed

/-- (l-1): a person regulated under Occupations Code ch. 651 "who knowingly
allows" a person (l) describes to control the disposition commits a prohibited
practice (Occ. Code § 651.460), open to discipline or an administrative
penalty. S.B. 988 (2015) first enacted the sentence, as part of (l), effective
June 16, 2015; H.B. 3161 (2023) § 4 made it (l-1). It is asked of the day the
regulated person allows it. -/
def s002_l1_prohibitedPractice (regulatedUnderChapter651 knowinglyAllows : Bool)
    (died allowedOn : Day) (controller : Survivor) : Bool :=
  decide (date 2015 6 16 ≤ allowedOn) && regulatedUnderChapter651 && knowinglyAllows
    && s002_l died controller

/-- (l-2): the probate court "shall expedite" a dispute among (a) persons that
involves control by a prohibited person. H.B. 3161 (2023) § 4 added it, effective
September 1, 2023. **A choice:** it is asked of the day the court acts, so it
reaches a dispute over an earlier death then pending
(`CaseLaw.expediteEarlierDisputes`). -/
def s002_l2_expedite (died courtActsOn : Day) (disputants : List Survivor) : Bool :=
  decide (date 2023 9 1 ≤ courtActsOn) && decide (2 ≤ disputants.length)
    && disputants.any (s002_l died)

-- Died Monday 4 January 2027. The husband was told that day, so the 6th day
-- after notice is the 10th: he must act by the 9th, a Saturday, so by the 11th.
def died : Day := date 2027 1 4
def husband : Survivor := { name := "H", cls := .spouse, noticeOn := some died }
def daughter : Survivor := { name := "D", cls := .adultChild, noticeOn := some died }
def son : Survivor := { name := "S", cls := .adultChild, age := 16 }
def mother : Survivor := { name := "M", cls := .parent, noticeOn := some died }

def names (l : List Survivor) : List String := l.map (·.name)

#guard s002_a1_deadline died (some died) == date 2027 1 10
#guard s002_a1_lastDay noHolidays died (some died) == date 2027 1 11
#guard s002_a1_lastDay noHolidays died none == date 2027 1 13
#guard names (s002_holders noHolidays died (date 2027 1 11) [mother, daughter, husband]) == ["H"]
-- He does nothing: on the 12th it is the daughter's. Her own days had run when
-- it reached her, so she keeps it.
#guard names (s002_holders noHolidays died (date 2027 1 12) [mother, daughter, husband]) == ["D"]
#guard names (s002_holders noHolidays died (date 2027 3 1) [mother, daughter, husband]) == ["D"]
-- Never told, she has until the 13th, and loses it to the mother on the 14th.
#guard names (s002_holders noHolidays died (date 2027 1 13)
  [mother, { daughter with noticeOn := none }, husband]) == ["D"]
#guard names (s002_holders noHolidays died (date 2027 1 14)
  [mother, { daughter with noticeOn := none }, husband]) == ["M"]
-- Alone, he loses it and nobody has it. The duty to inter stays with him, so the
-- county has none.
#guard names (s002_holders noHolidays died (date 2027 1 12) [husband]) == []
#guard names (s002_a_dutyToInter died [husband]) == ["H"]
#guard s002_e died [husband] false == none
-- A death in 2010, before (a-1): silence costs nothing.
#guard names (s002_holders noHolidays (date 2010 1 4) (date 2010 3 1)
  [{ husband with noticeOn := some (date 2010 1 4) }]) == ["H"]
#guard names (s002_holders noHolidays died died [son, mother]) == ["M"]
-- Arrested for her murder, the husband is passed over.
def accused : Survivor := { husband with accusation := some { arrested := true } }
#guard names (s002_holders noHolidays died died [accused, daughter]) == ["D"]
#guard s002_l died accused && !s002_l (date 2023 8 31) accused
#guard s002_l (date 2023 8 31) { husband with accusation := some { indictmentFiled := true } }
#guard !s002_l (date 2011 6 16) { husband with accusation := some { indictmentFiled := true } }
#guard s002_l died { husband with orderIssuedUnder := some .familyCode6504 }
#guard !s002_l died { husband with orderIssuedUnder := some .other }
#guard !s002_l (date 2023 8 31) { husband with decedentAppliedUnder := some .ccpArticle17292 }
#guard names (s002_holders noHolidays died died
  [{ name := "cousin", cls := .nextOfKin, degree := 1 }, { name := "aunt", cls := .nextOfKin }])
  == ["aunt"]
#guard s002_a2_designee true true (some "sergeant") (some "agent") == some "sergeant"
#guard s002_a2_designee true false (some "sergeant") (some "agent") == some "agent"
#guard s002_a3_liable .executor == .estate && !s002_a3_mayReimburse .executor
#guard s002_a3_mayReimburse .spouse
#guard s002_c_sufficient { signedOn := date 2020 1 1, substantiallyInForm := false }
#guard !s002_c_sufficient { signedOn := date 2020 1 1, acknowledged := false }
#guard !s002_c_sufficient { signedOn := date 2015 8 31, everyAgentSigned := false }
#guard s002_c_sufficient { signedOn := date 2015 9 1, everyAgentSigned := false }
#guard s002_c_spouseRevoked false (some (.annulment, date 2026 5 1)) died
#guard !s002_c_spouseRevoked true (some (.divorce, date 2026 5 1)) died
#guard !s002_c_spouseRevoked false (some (.divorce, died)) died
#guard s002_c_changeEffective { signedOn := date 2020 1 1 }
  { signedOn := date 2021 1 1, designates := false, agentSignedBeforeActing := false }
#guard !s002_c_changeEffective { signedOn := date 2020 1 1 }
  { signedOn := date 2021 1 1, designates := false, acknowledged := false }
#guard s002_e died [] false == some .countyOfDeath && s002_e died [husband] true == none
#guard s002_e died [] true == some .personConductingInquest
#guard s002_e died [son] false == some .countyOfDeath
#guard s002_e died [accused] false == some .countyOfDeath
#guard s002_c_changeEffective { signedOn := date 2020 1 1 } { signedOn := date 2020 1 1 } true
#guard !s002_c_changeEffective { signedOn := date 2020 1 1 } { signedOn := date 2020 1 1 }
#guard s002_f_warrants true true true false && !s002_f_warrants true true true true
#guard !s002_g_directions (.writtenInstrument true false) && s002_g_directions .will
#guard !s002_g_changeEffective true true false
#guard s002_g_breachLiability true 150000 == 150000 && s002_g_breachLiability false 150000 == 0
#guard !s002_g_inscription true false
#guard s002_g_mustCarryOut .will false true && !s002_g_mustCarryOut .will false false
#guard (s002_a_entitlement noHolidays died died (some .will) true false [husband]).mustCarryOut
#guard !(s002_a_entitlement noHolidays died died none true true [husband]).mustCarryOut
#guard !(s002_a_entitlement noHolidays died died (some (.writtenInstrument true false)) true true
  [husband]).mustCarryOut
#guard names (s002_a_entitlement noHolidays died died (some .will) true true [husband]).persons
  == ["H"]
#guard !s002_h .declaredInvalid false && s002_h .declaredInvalid true && s002_h .notYet false
#guard s002_i_immune .embalmer false true && !s002_i_immune .other true true
#guard s002_k_mayRefuse .funeralEstablishment true false
#guard !s002_k_mayRefuse .crematoryOrColumbariumBusiness true false
#guard s002_l1_prohibitedPractice true true died died accused
def indicted : Survivor := { husband with accusation := some { indictmentFiled := true } }
#guard !s002_l1_prohibitedPractice true true (date 2012 1 1) (date 2012 1 1) indicted
#guard !s002_l1_prohibitedPractice true true (date 2015 6 1) (date 2015 6 15) indicted
#guard s002_l1_prohibitedPractice true true (date 2015 6 1) (date 2015 6 16) indicted
#guard s002_l2_expedite died died [accused, daughter]
  && !s002_l2_expedite died died [husband, daughter]
#guard !s002_l2_expedite (date 2012 1 1) (date 2012 2 1) [indicted, daughter]
#guard s002_l2_expedite (date 2012 1 1) (date 2023 9 1) [indicted, daughter]

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.HS, "1.002"), (.HS, "161.031"), (.HS, "161.032"), (.HS, "161.131"), (.HS, "161.134"),
   (.HS, "312.002"), (.HS, "312.003"), (.HS, "312.004"), (.HS, "312.005"), (.HS, "312.007"),
   (.HS, "711.002"), (.OC, "160.007"), (.CP, "101.106"), (.CP, "104.001"), (.CP, "129.001"),
   (.GV, "311.005"), (.GV, "311.014")]

#guard citesExist cites

/-- **Business records are never confidential under the section**, whatever the
committee. -/
theorem business_records_open (m : Material) (h : s032_f m = true) : s032_a m = false := by
  simp [s032_a, h]

/-- **A committee that is not a peer review committee keeps its privilege** even
in an anticompetitive suit: § 161.032 itself has no such exception. -/
theorem no_exception_of_its_own (m : Material) (h : m.alsoPeerReview = false)
    (hc : s031_medicalCommittee m.committee = true) (hk : m.kind = .record)
    (hf : s032_f m = false) : s032_a m = true := by
  simp [s032_a, openedByPeerReviewException, h, hc, hk, hf]

/-- **The two lists of entities differ**: a medical school's committee is a
medical committee, but (f) does not name the school, so its business records are
not excepted. -/
theorem medical_school_gap :
    s032_a { committee := { entity := some .universityMedicalSchool },
             regularCourseBy := some .universityMedicalSchool } = true := by decide

/-- **No violation without a listed recipient**, however strong the proof of
motive. -/
theorem unlisted_recipient (c : Claim) (h : c.recipient = .other) : s134_a c = false := by
  simp [s134_a, protectedReport, h]

/-- **The presumption only shifts the proof**: a plaintiff who proves the reason
needs no presumption, rebutted or not. -/
theorem proof_suffices (c : Claim) (h : c.provesForReporting = true) :
    s134_f_forReporting c = true := by
  simp [s134_f_forReporting, h]

/-- **There is always time to sue**: the last day is at least 179 days after the
violation, and after its discovery. -/
theorem at_least_179_days (holiday : Holidays) (occurred discoverable : Day) :
    occurred.plus 179 ≤ s134_h_lastDay holiday occurred discoverable := by
  refine Nat.le_trans ?_ (Day.le_rollPast _ _ _)
  have := Day.le_later occurred discoverable
  simp only [Day.le_def, Day.plus] at *
  omega

/-- **Every person § 312.007(a) names is covered for Chapter 104** once the
chapter applies, engaged or not, on the reading chosen here that "while engaged"
limits only the liability purpose. The text does not settle it
(`CaseLaw.whileEngagedLimitsChapter104`). -/
theorem chapter104_status (d : Day) (a : Agreement) (p : Staff) (w : Bool)
    (ha : s003_applies d a = true) (hp : s007_named p = true) :
    s007_a_employee d a p .chapter104 w = true := by
  simp [s007_a_employee, ha, hp]

/-- **Nothing in § 312.007 applies without the § 312.003 agreement.** -/
theorem no_agreement_no_status (d : Day) (a : Agreement) (p : Staff) (u : Purpose) (w : Bool)
    (l : LaterAction) (r : Resident) (h : s003_applies d a = false) :
    s007_a_employee d a p u w = false ∧ s007_b_bars d a l = false ∧ s007_c d a r = false := by
  simp [s007_a_employee, s007_b_bars, s007_c, h]

/-- **Pay does not matter to (c).** -/
theorem stipend_irrelevant (d : Day) (a : Agreement) (r : Resident) (paid : Bool) :
    s007_c d a { r with paidByUnit := paid } = s007_c d a r := rfl

/-- A non-empty list has a member no other comes before. -/
theorem exists_first (l : List Survivor) (h : l ≠ []) :
    ∃ s ∈ l, ∀ t ∈ l, s.order ≤ t.order := by
  induction l with
  | nil => exact absurd rfl h
  | cons a l ih =>
    cases l with
    | nil =>
      refine ⟨a, List.mem_cons_self .., fun t ht => ?_⟩
      have : t = a := by simpa using ht
      subst this; exact Nat.le_refl _
    | cons b l =>
      obtain ⟨s, hs, hmin⟩ := ih (by simp)
      rcases Nat.le_total a.order s.order with hle | hle
      · refine ⟨a, List.mem_cons_self .., fun t ht => ?_⟩
        rcases List.mem_cons.mp ht with rfl | ht
        · exact Nat.le_refl _
        · exact Nat.le_trans hle (hmin t ht)
      · refine ⟨s, List.mem_cons_of_mem _ hs, fun t ht => ?_⟩
        rcases List.mem_cons.mp ht with rfl | ht
        · exact hle
        · exact hmin t ht

/-- **Until a deadline has run, someone holds the right** whenever anyone is
eligible: the priorities leave no deadlock. -/
theorem holder_exists (holiday : Holidays) (died asOf : Day) (people : List Survivor)
    (s : Survivor) (hs : s ∈ people) (he : s002_eligible died s = true)
    (ht : ∀ t ∈ people, asOf ≤ s002_a1_lastDay holiday died t.noticeOn) :
    s002_holders holiday died asOf people ≠ [] := by
  have hne : people.filter (s002_eligible died) ≠ [] :=
    List.ne_nil_of_mem (List.mem_filter.mpr ⟨hs, he⟩)
  obtain ⟨x, hx, hmin⟩ := exists_first _ hne
  have hfirst : x ∈ firstInLine (people.filter (s002_eligible died)) :=
    List.mem_filter.mpr ⟨hx, List.all_eq_true.mpr fun t ht => decide_eq_true (hmin t ht)⟩
  have hkept : x ∈ (firstInLine (people.filter (s002_eligible died))).filter
      fun s => !s002_a1_terminated holiday died asOf died s := by
    refine List.mem_filter.mpr ⟨hfirst, ?_⟩
    have hlast := ht x (List.mem_filter.mp hx).1
    have : ¬ s002_a1_lastDay holiday died x.noticeOn < asOf := by
      simp only [Day.lt_def, Day.le_def] at *; omega
    simp [s002_a1_terminated, this]
  have hlen : (people.filter (s002_eligible died)).length ≠ 0 :=
    fun h => hne (List.length_eq_zero_iff.mp h)
  obtain ⟨n, hn⟩ := Nat.exists_eq_succ_of_ne_zero hlen
  have hemp : ((firstInLine (people.filter (s002_eligible died))).filter
      fun s => !s002_a1_terminated holiday died asOf died s).isEmpty = false :=
    List.isEmpty_eq_false_iff.mpr (List.ne_nil_of_mem hkept)
  simp only [s002_holders, hn, passDown, hemp]
  exact List.ne_nil_of_mem hkept

/-- Passing down adds nobody to the pool. -/
theorem passDown_subset (holiday : Holidays) (died asOf : Day) (fuel : Nat) (reached : Day)
    (pool : List Survivor) (s : Survivor) (h : s ∈ passDown holiday died asOf fuel reached pool) :
    s ∈ pool := by
  induction fuel generalizing reached pool with
  | zero => simp [passDown] at h
  | succ n ih =>
    simp only [passDown] at h
    split at h
    · exact (List.mem_filter.mp (ih _ _ h)).1
    · exact (List.mem_filter.mp (List.mem_filter.mp h).1).1

/-- **A disqualified person never holds the right.** -/
theorem disqualified_never_holds (holiday : Holidays) (died asOf : Day) (people : List Survivor)
    (s : Survivor) (h : s002_l died s = true) : s ∉ s002_holders holiday died asOf people := by
  intro hs
  have := (List.mem_filter.mp (passDown_subset _ _ _ _ _ _ _ hs)).2
  simp [s002_eligible, h] at this

/-- **No one's time runs past the 10th day after death** (before any weekend is
added), whenever the right reaches them. -/
theorem deadline_by_tenth (died : Day) (notice : Option Day) :
    s002_a1_deadline died notice ≤ died.plus 10 := by
  cases notice with
  | none => exact Nat.le_refl _
  | some n => exact Day.earlier_le _ _

/-- **Directions bind whoever holds the right**, on the reading chosen for (a)'s
"unless" clause (`CaseLaw.directionsDisplaceList`): valid directions leave the
right where the list puts it, and its holders must carry them out if the estate
or the person controlling can pay. -/
theorem holder_bound_by_directions (holiday : Holidays) (died asOf : Day) (d : DirectionsIn)
    (estateAble controllerAble : Bool) (people : List Survivor)
    (hd : s002_g_directions d = true) (ha : (estateAble || controllerAble) = true) :
    (s002_a_entitlement holiday died asOf (some d) estateAble controllerAble people).persons
        = s002_holders holiday died asOf people ∧
      (s002_a_entitlement holiday died asOf (some d) estateAble controllerAble
        people).mustCarryOut = true := by
  refine ⟨rfl, ?_⟩
  simp only [s002_a_entitlement, Option.any_some, s002_g_mustCarryOut, hd, ha, Bool.and_self]

/-- **Immunity and a prohibited practice for one act**: an embalmer who knowingly
follows a disqualified person who claims to be entitled is within (i)'s words and
(l-1)'s. (i) speaks of liability; (l-1) of discipline. -/
theorem immune_yet_disciplined :
    s002_i_immune .embalmer false true = true ∧
      s002_l1_prohibitedPractice true true died died accused = true := by decide

/-! ## Open questions -/

namespace CaseLaw

def staffBylawsAreRecords : OpenQuestion where
  sections := [(.HS, "161.032")]
  question := "Are a hospital's medical staff or board bylaws, rules and regulations records or \
    proceedings of a medical committee under § 161.032(a)?"
  assumed := "No (`MaterialKind.bylawsRulesRegulations`)."

def staffBylawsAreRecords_ruling : Ruling staffBylawsAreRecords where
  citation := "Brownwood Regional Hospital v. Eleventh Court of Appeals, 927 S.W.2d 24, 27 \
    (Tex. 1996) (per curiam)"
  opinion := 1686904
  court := .highest
  words := "However, the bylaws, rules, and regulations of Brownwood Hospital’s medical staff or \
    Board of Trustees are not protected from discovery under these statutes. These documents are \
    not records, reports, or proceedings of a hospital or medical peer review committee, nor do \
    they reveal communications to such a committee."
  holding := "Medical staff and board bylaws, rules and regulations are discoverable; they are not \
    protected by § 161.032 or the peer review statute."
  changed := false
  currency := "§ 161.032 was amended in 1999, 2001 and 2013. In re Memorial Hermann Hospital \
    System, 464 S.W.3d 686 (Tex. 2015), decided after the last of these, cites this holding."

def dualCommitteeException : OpenQuestion where
  sections := [(.HS, "161.032"), (.OC, "160.007")]
  question := "§ 161.032(a) has no exception for anticompetitive or civil rights suits. Does it \
    still shield a record of a committee that is both a medical committee and a medical peer review \
    committee, when Occupations Code § 160.007(b) says the record is not confidential?"
  assumed := "No: it gets no more confidentiality than § 160.007(b) leaves it \
    (`openedByPeerReviewException`)."

def dualCommitteeException_ruling : Ruling dualCommitteeException where
  citation := "In re Memorial Hermann Hospital System, 464 S.W.3d 686 (Tex. 2015)"
  opinion := 2831513
  court := .highest
  words := "We therefore hold that the records and proceedings of a dual medical committee and \
    medical peer review committee do not enjoy any greater confidentiality under section \
    161.032(a) than they do under section 160.007(b)."
  holding := "Where a record belongs to a committee that is both, § 160.007(b)'s anticompetitive \
    action exception opens it despite § 161.032(a)."
  changed := false
  currency := "Neither § 161.032 nor Occupations Code § 160.007 has been amended since the opinion."

def medicalSchoolBusinessRecords : OpenQuestion where
  sections := [(.HS, "161.031"), (.HS, "161.032")]
  question := "§ 161.032(f) names a \"university medical center or health science center\"; \
    § 161.031(a)(3) names a \"university medical school or health science center\". Are a medical \
    school's regular business records outside the section?"
  assumed := "Not by (f)'s words: the school is not named there (`medical_school_gap`)."

theorem medicalSchoolBusinessRecords_settled : Settled medicalSchoolBusinessRecords := sorry

/-- *El Paso Healthcare System, Ltd. v. Murphy*, 518 S.W.3d 412 (Tex. 2017):
`protectedReport`. -/
def goodFaithNotAnElement : OpenQuestion where
  sections := [(.HS, "161.134")]
  question := "§ 161.134(a) protects reporting \"a violation of law\" and says nothing of good \
    faith, which only (f)'s presumption mentions. Must the report be in good faith, and of what \
    must actually be a violation?"
  assumed := "Good faith matters where what was reported was no violation: such a report is protected if \
    made in good faith (`protectedReport`); first written as good faith being no element."

def goodFaithNotAnElement_ruling : Ruling goodFaithNotAnElement where
  citation := "El Paso Healthcare System, Ltd. v. Murphy, 518 S.W.3d 412 (Tex. 2017)"
  opinion := 4164819
  court := .highest
  words := "we conclude that sections 161.134 and 161.135 promote reporting such conduct by protecting \
    those who make such reports as section 161.132 requires ... we conclude that the statute \
    does not require the plaintiff to prove that the reported conduct in fact violated the \
    law, but instead permits the plaintiff to sue for retaliation if the plaintiff reported a \
    violation of law in good faith"
  holding := "A report made in good faith is protected even if the conduct was not in fact a violation \
    (El Paso Healthcare System, Ltd. v. Murphy, 518 S.W.3d 412 (Tex. 2017))."
  changed := true
  currency := "§ 161.134 was last amended in 2015 (S.B. 219), before the decision."

def trueReportWithoutGoodFaith : OpenQuestion where
  sections := [(.HS, "161.134")]
  question := "§ 161.134(a) protects reporting \"a violation of law\". Is an employee protected who \
    reports conduct that in fact violated the law, but without a good-faith belief that it did?"
  assumed := "Yes (`protectedReport`): (a) does not mention good faith; (f)'s presumption still \
    requires it (`s134_f_presumed`), so the employee must prove the reason for the action."

theorem trueReportWithoutGoodFaith_settled : Settled trueReportWithoutGoodFaith := sorry

def actionBeforeReport : OpenQuestion where
  sections := [(.HS, "161.134")]
  question := "An action before the report also \"occurs before the 60th day after\" it. Does it \
    raise § 161.134(f)'s presumption?"
  assumed := "No: one cannot act for the making of a report not yet made."

theorem actionBeforeReport_settled : Settled actionBeforeReport := sorry

def presumptionWindowRollsOver : OpenQuestion where
  sections := [(.HS, "161.134"), (.GV, "311.014")]
  question := "When § 161.134(f)'s window ends on a weekend or holiday, is it extended under \
    Government Code § 311.014(b)?"
  assumed := "No: it limits when a presumption arises, not when someone must act."

theorem presumptionWindowRollsOver_settled : Settled presumptionWindowRollsOver := sorry

def discoveryStartsTheCount : OpenQuestion where
  sections := [(.HS, "161.134")]
  question := "§ 161.134(h) counts from the day the violation \"occurred or was discovered\". \
    Which, when they differ?"
  assumed := "The later, the day of discovery through reasonable diligence (`s134_h_lastDay`)."

theorem discoveryStartsTheCount_settled : Settled discoveryStartsTheCount := sorry

def suitDayRollsOver : OpenQuestion where
  sections := [(.HS, "161.134"), (.GV, "311.014")]
  question := "§ 161.134(h) asks for suit \"before the 180th day\". When the 179th day is a \
    Saturday, Sunday or legal holiday, does Government Code § 311.014(b) give the next business \
    day?"
  assumed := "Yes (`s134_h_lastDay`)."

def suitDayRollsOver_statute : StatuteAnswer suitDayRollsOver where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "The period for suing 'before the 180th day' has the 179th day as its last day. If that day \
    is a weekend or legal holiday, suit may be brought on the next business day. Health & \
    Safety Code § 1.002 applies ch. 311 unless the code expressly provides otherwise, and § \
    161.134 does not. Civ. Prac. & Rem. Code § 16.072 gives a like extension for any \
    limitations period (to the next day county offices are open)."
  changed := false

def officerConditionReach : OpenQuestion where
  sections := [(.HS, "161.032")]
  question := "§ 161.032(e) keeps protection for what a compliance officer receives or maintains \
    \"only if\" it is held in a proper function of the officer. Does an item that is also a \
    committee's lose the committee's protection when that fails, and does the condition reach the \
    closed meeting of (b)?"
  assumed := "No to both: (e) is applied in (c) to what rests on the officer (`s032_c`)."

theorem officerConditionReach_settled : Settled officerConditionReach := sorry

def oldTextUnitAlone : OpenQuestion where
  sections := [(.HS, "312.003")]
  question := "Before June 12, 2017, § 312.003 asked that a medical and dental unit \"and\" a \
    supported school agree. Is a unit's agreement without a school enough?"
  assumed := "Yes: \"and\" is read as \"or\", so the unit's or a supported school's agreement \
    alone is enough (`s003_applies`); first written as the unit's agreement alone sufficing but \
    not a school's."

def oldTextUnitAlone_ruling : Ruling oldTextUnitAlone where
  citation := "Bustillos v. Jacobs, 190 S.W.3d 728, 735 (Tex. App.—San Antonio 2005, no pet.)"
  opinion := 1617074
  court := .appeals
  words := "We hold that this is an instance in which the word “and” should be construed as a \
    disjunctive instead of a conjunctive ... section 312.003 requires evidence of an agreement \
    by UTHSC to provide medical training or patient care in a “public hospital,”"
  holding := "Under the text before June 12, 2017, 'and' in § 312.003 is read as 'or', so a unit's \
    agreement without a school's is enough (Bustillos v. Jacobs, 190 S.W.3d 728 (Tex. App.—San \
    Antonio 2005, no pet.)). On that reading a school's agreement alone also suffices, though the \
    case concerned a unit's."
  changed := true
  currency := "S.B. 1066 (2017), effective June 12, 2017, changed the text to 'or' and added nonprofit \
    hospitals; the holding concerns the former text only. Franka v. Velasquez, 332 S.W.3d 367 \
    (Tex. 2011), expressly did not decide the point."

def contractMustTakeEffect : OpenQuestion where
  sections := [(.HS, "312.003"), (.HS, "312.005"), (.HS, "312.007")]
  question := "§ 312.003 asks only that the institutions \"agree\". Must the agreement be a \
    § 312.004 contract that has taken effect under § 312.005?"
  assumed := "Yes (`s003_applies` asks `s005_effective`)."

def contractMustTakeEffect_ruling : Ruling contractMustTakeEffect where
  citation := "Franka v. Velasquez, 332 S.W.3d 367, 375 (Tex. 2011)"
  opinion := 895288
  court := .highest
  words := "Reddy argues that an agreement that satisfies section 312.003 need not be made under \
    section 312.004, and therefore need not be approved by the Texas Board of Health, but she \
    cites no authority, and nothing in the statutory text supports her argument."
  holding := "A resident relying on § 312.007(a) had to show that the agreement had been approved \
    as § 312.005 requires; the argument that it need not be was rejected. `s005_effective` also \
    counts a contract in effect by lapse of 30 days (§ 312.005(e)(2)) when a unit, school or \
    coordinating entity that is a party filed it; the court did not discuss lapse."
  changed := false
  currency := "§ 312.005 was amended in 2015 to name the department in place of the Board of \
    Health. The 2017 amendment of § 312.003 changed who must agree and where, not §§ 312.004 or \
    312.005. Franka read the public-hospital text, and § 312.004(a) and (c) still name no \
    nonprofit hospital as a contracting party, so the opinion does not decide whether an \
    agreement about a nonprofit hospital must be a § 312.004 contract. Requiring one there is \
    this file's choice."

def statusReaches101106f : OpenQuestion where
  sections := [(.HS, "312.007"), (.CP, "101.106")]
  question := "Does § 312.007(a)'s status \"for purposes of determining the liability\" make a \
    covered person a government employee for dismissal under CPRC § 101.106(f)?"
  assumed := "Yes, when chapter 312 applies (`s007_a_employeeFor101106f`)."

def statusReaches101106f_ruling : Ruling statusReaches101106f where
  citation := "Franka v. Velasquez, 332 S.W.3d 367, 374 (Tex. 2011)"
  opinion := 895288
  court := .highest
  words := "Since a liability determination may depend on whether the defendant is immune, we \
    agree with Reddy that section 312.007(a), if applicable, would make her a government employee \
    under section 101.106(f)."
  holding := "A person § 312.007(a) covers is a government employee under § 101.106(f), if \
    chapter 312 applies."
  changed := false
  currency := "The 2017 amendment added § 312.007(c) and changed § 312.003; (a) and CPRC \
    § 101.106(f) are as the court read them."

def entityStateAgencyForAllPurposes : OpenQuestion where
  sections := [(.HS, "312.007")]
  question := "Is a supported school, unit or coordinating entity a state agency for every \
    purpose, or only for Chapter 104 and for determining a person's liability?"
  assumed := "Only for those two, as the concurrence in Saade v. Villarreal (Tex. App.—Houston \
    [14th Dist.] 2009) reports the majority held (the majority opinion is not on disk)."

theorem entityStateAgencyForAllPurposes_settled : Settled entityStateAgencyForAllPurposes := sorry

def whileEngagedLimitsChapter104 : OpenQuestion where
  sections := [(.HS, "312.007")]
  question := "Does \"while engaged in the coordinated or cooperative activities\" limit \
    employee status for Chapter 104 as well as for determining liability?"
  assumed := "No: it limits the liability purpose only (Chapter 104 has its own course-and-scope \
    condition)."

theorem whileEngagedLimitsChapter104_settled : Settled whileEngagedLimitsChapter104 := sorry

def filingAloneBars : OpenQuestion where
  sections := [(.HS, "312.007"), (.CP, "101.106")]
  question := "§ 312.007(b) bars an action against a covered person after a judgment or \
    settlement, \"as provided under Section 101.106\". Does merely filing against the unit bar it?"
  assumed := "(b) does not; what filing does is left to § 101.106 (`s007_b_bars`)."

theorem filingAloneBars_settled : Settled filingAloneBars := sorry

def residentSubsectionForEarlierActs : OpenQuestion where
  sections := [(.HS, "312.007")]
  question := "Does § 312.007(c), added in 2017 with no transition clause, reach a resident's \
    acts before June 12, 2017?"
  assumed := "No (`s007_c`; a statute is presumed prospective)."

theorem residentSubsectionForEarlierActs_settled : Settled residentSubsectionForEarlierActs :=
  sorry

def disqualificationVersion : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "The 2023 amendment of § 711.002(l) has no transition clause. Which day picks the \
    text: the death, or the day control is exercised?"
  assumed := "The date of death (`s002_l`)."

theorem disqualificationVersion_settled : Settled disqualificationVersion := sorry

def orderProtectingSomeoneElse : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "§ 711.002(l)(2) ends \"or an order has been issued against or with respect to the \
    person under one of those provisions\". Must the order protect the decedent?"
  assumed := "No: any such order disqualifies."

theorem orderProtectingSomeoneElse_settled : Settled orderProtectingSomeoneElse := sorry

def disqualifiedStillPrecedes : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "(l) says only that a person \"may not control\"; (d) gives a lower class the right \
    only if there is no person in a higher one. Does a disqualified spouse still shut out the \
    children?"
  assumed := "No: the disqualified person is passed over (`s002_holders`)."

theorem disqualifiedStillPrecedes_settled : Settled disqualifiedStillPrecedes := sorry

def dutyAfterRightEnds : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "(a-1) terminates a silent person's \"right to control\" and (l) says a person \
    \"may not control\"; neither speaks of the duty to inter. Does the duty stay with such a \
    person, and may (e) put it on the county or the person conducting an inquest?"
  assumed := "It stays after (a-1). It does not reach one (l) disqualifies, because (a) opens \
    \"Except as provided by Subsection (l)\". (e) applies only when (a) and (d) name nobody \
    (`s002_a_dutyToInter`)."

theorem dutyAfterRightEnds_settled : Settled dutyAfterRightEnds := sorry

def directionsDisplaceList : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "(a) gives the listed persons the right, duty and liability \"unless a decedent has \
    left directions in writing\", while (g) speaks of \"The person otherwise entitled to control\". \
    Do directions take the right, duty and liability away from the list, or only bind the holder?"
  assumed := "They only bind the holder (`s002_a_entitlement`)."

theorem directionsDisplaceList_settled : Settled directionsDisplaceList := sorry

def forfeitureForEarlierDeaths : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "(a-1) took effect September 1, 2011, with no transition clause. Does it end the \
    right of a person who failed to act after an earlier death?"
  assumed := "No (`s002_a1_terminated`; a statute is presumed prospective)."

theorem forfeitureForEarlierDeaths_settled : Settled forfeitureForEarlierDeaths := sorry

def spouseRevocationForEarlierDeaths : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "(c) first revoked a spouse's designation in 2015, on divorce, and added annulment \
    and voidness in 2019. Do the 2019 words govern when the decedent died before they took effect?"
  assumed := "Yes: H.B. 2248 § 4(a) applies the changes to instruments whenever made and to \
    proceedings begun on or after, or pending on, September 1, 2019 (`s002_c_spouseRevoked`)."

theorem spouseRevocationForEarlierDeaths_settled : Settled spouseRevocationForEarlierDeaths := sorry

def expediteEarlierDisputes : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "(l-2) took effect September 1, 2023, with no transition clause. Must a court \
    expedite a dispute over a death before that day?"
  assumed := "Yes, if the court acts on or after it (`s002_l2_expedite`)."

theorem expediteEarlierDisputes_settled : Settled expediteEarlierDisputes := sorry

def arrangementDayRollsOver : OpenQuestion where
  sections := [(.HS, "711.002"), (.GV, "311.014")]
  question := "When the last day before (a-1)'s deadline is a weekend or holiday, does Government \
    Code § 311.014(b) give the next business day?"
  assumed := "Yes (`s002_a1_lastDay`)."

def arrangementDayRollsOver_statute : StatuteAnswer arrangementDayRollsOver where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "§ 711.002(a-1) gives a period in which to act, ending the day before the earlier of the \
    6th day after notice or the 10th day after death. When that last day is a weekend or legal \
    holiday, the period runs to the next business day. Health & Safety Code § 1.002 applies \
    ch. 311 unless the code expressly provides otherwise, and § 711.002 does not."
  changed := false

def unwillingnessRebuttable : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "A person who misses (a-1)'s deadline \"is presumed to be unable or unwilling\" and \
    the right \"is terminated\". May the person rebut the presumption?"
  assumed := "No: the termination follows from the missed deadline."

theorem unwillingnessRebuttable_settled : Settled unwillingnessRebuttable := sorry

def successorAfterTenthDay : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "(a-1) gives no new period to the person the right passes to, and its two days are \
    at latest the 10th after death. Is a successor whose days have already run also out?"
  assumed := "No: one whose last day had run when the right arrived keeps it, with no deadline \
    of their own (`s002_a1_terminated`)."

theorem successorAfterTenthDay_settled : Settled successorAfterTenthDay := sorry

def executorActingInAnotherClass : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "(a-3) excepts \"a duly qualified executor or administrator\" from personal \
    liability and shifts it to the estate only when acting under (a)(6). Who pays when the \
    executor is also the spouse and acts as spouse?"
  assumed := "The person, with reimbursement from the estate (`s002_a3_liable`)."

theorem executorActingInAnotherClass_settled : Settled executorActingInAnotherClass := sorry

def insufficientInstrumentStillDesignates : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "(c) says when an instrument \"is legally sufficient\". Can one that lacks an \
    acknowledgment still designate a person under (a)(1), which asks only a signed writing?"
  assumed := "No: (c)'s four things are required (`s002_c_sufficient`)."

theorem insufficientInstrumentStillDesignates_settled :
    Settled insufficientInstrumentStillDesignates := sorry

def oldInstrumentAnnulment : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "From 2015 to 2019 (c) revoked a spouse's designation only \"on the divorce\". Does \
    the 2019 text (annulment and voidness too) govern an instrument signed then?"
  assumed := "Yes: H.B. 2248 § 4 applies the changes to instruments whenever made; § 3 reserves \
    only validity to the old law."

theorem oldInstrumentAnnulment_settled : Settled oldInstrumentAnnulment := sorry

def bareRevocation : OpenQuestion where
  sections := [(.HS, "711.002")]
  question := "A revocation naming no new agent cannot meet all of (c). Can an appointment be \
    revoked without appointing someone else?"
  assumed := "Yes, by a later writing signed and acknowledged (`s002_c_changeEffective`)."

theorem bareRevocation_settled : Settled bareRevocation := sorry

end CaseLaw

end TxLaw.Rules.HS.RecordsRetaliationAndRemains
