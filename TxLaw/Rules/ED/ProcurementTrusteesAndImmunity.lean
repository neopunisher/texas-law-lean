import TxLaw.Rules.Core

/-!
# Education Code §§ 11.151, 22.051, 22.0511, 44.031, 51.212: trustees, immunity, purchasing, campus police

From the official text as downloaded, current through the 89th Legislature.

**Modelled.**
* § 11.151(a)–(f), the powers of an independent school district's trustees, with
  the board-of-managers exception of §§ 39A.201 and 39A.202(a)(1).
* § 22.051(a)–(b), who is a "professional employee of a school district", and
  the common law immunity the statute leaves in place.
* § 22.0511(a)–(d), that employee's immunity, its two exceptions, the motor
  vehicle carve-out, and what a district may not require.
* § 44.031(a), (b), (b-1), (e)–(m), with § 44.0311(c): which school purchases
  must be competed, by what method, the factors, the notice and the exceptions.
* § 51.212(a)–(f), peace officers of private institutions of higher education,
  with the definition in § 61.003(15) and the authorization of § 51.2125(a)–(c).

**Which text.** S.B. 1173 (89th Leg., R.S., ch. 256) raised the figure in
§ 44.031(a) from $50,000 to $100,000. Its §§ 11–12 apply the change "only to a
purchase made on or after" September 1, 2025. `Purchasing.thresholdOn` is dated
accordingly; the $50,000 figure dates from June 19, 2009, and no figure is given
for an earlier purchase. The rest of § 44.031 is today's text, whatever the day.
§ 44.031(h) is printed twice, as amended by Acts 1999, 76th Leg., chs. 922 and
1225; both are modelled.

**Not modelled.** § 44.031(c) (the state auditor "may audit") and (d) (the board
"may adopt rules"), which are unconditional permissions; the Department of
Information Resources' duty to consult in (i); the procedures of §§ 44.0312
(delegation), 44.032 (offenses and injunctions), 44.0351 and 44.0352 and of
Gov't Code ch. 2269; how Local Gov't Code § 271.9051 weighs a bidder's place of
business. §§ 22.0512–22.0517 (discipline, notice of claim, exhaustion, damages
cap, fees) and § 22.053 (volunteers). § 11.051 (how a board acts) and § 11.1511.
§ 39A.202(a)(2) and (b). § 51.2125(d)–(g), and in (b) the annual review of an
agreement and the reasonable notice needed to end one. The text of § 51.212 does not say
whether the institution shares its officers' immunity; the Supreme Court held
it has no sovereign immunity (Univ. of the Incarnate Word v. Redus, Tex. 2020),
which this block does not model.

Terms the sections leave undefined (judgment or discretion, excessive force,
negligence, best value, one source, severely damaged, professional services) are
findings supplied by the caller. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.ED.ProcurementTrusteesAndImmunity

/-! ## 1. § 11.151: the trustees -/

namespace Trustees

/-- The acts (a) names: "may acquire and hold real and personal property, sue and
be sued, and receive bequests and donations or other moneys or funds coming
legally into their hands". -/
inductive CorporateAct where
  | acquireProperty
  | holdProperty
  | sue
  | beSued
  /-- Receive bequests, donations, moneys or funds. -/
  | receive (comingLegally : Bool)
  /-- Anything (a) does not name. -/
  | other
  deriving DecidableEq, Repr

/-- (a): what the trustees, as "a body corporate and in the name of the
district", may do under this subsection. -/
def a_corporatePower : CorporateAct → Bool
  | .acquireProperty | .holdProperty | .sue | .beSued => true
  | .receive legally => legally
  | .other => false

/-- To whom a statute "specifically delegated" a power or duty, as (b) asks. -/
inductive Delegation where
  | agency
  | stateBoardOfEducation
  /-- To neither. -/
  | neither
  deriving DecidableEq, Repr

/-- Who holds a power or duty over the district's public schools. -/
inductive Holder where
  | trustees
  | boardOfManagers
  | agency
  | stateBoardOfEducation
  deriving DecidableEq, Repr

/-- (b): "Except as provided by Sections 39A.201 and 39A.202 ... All powers and
duties not specifically delegated by statute to the agency or to the State Board
of Education are reserved for the trustees". While a board of managers is
appointed, "the powers of the board of trustees of the district are suspended"
(§ 39A.202(a)(1)) and the managers "may exercise all of the powers and duties
assigned to a board of trustees" (§ 39A.201(a)). -/
def b_holder (d : Delegation) (managersAppointed : Bool) : Holder :=
  match d with
  | .agency => .agency
  | .stateBoardOfEducation => .stateBoardOfEducation
  | .neither => if managersAppointed then .boardOfManagers else .trustees

/-- (b): "the agency may not substitute its judgment for the lawful exercise of
those powers and duties by the trustees". The sentence reaches reserved powers
lawfully exercised; it says nothing about an unlawful exercise. -/
def b_substitutionBarred (d : Delegation) (lawfulExercise : Bool) : Bool :=
  d == .neither && lawfulExercise

/-- (c), first sentence: "All rights and titles to the school property of the
district, whether real or personal, shall be vested in the trustees and their
successors in office." -/
inductive Property where
  | schoolRealProperty
  | schoolPersonalProperty
  | notSchoolPropertyOfDistrict
  deriving DecidableEq, Repr

def c_titleVestedInTrustees : Property → Bool
  | .schoolRealProperty | .schoolPersonalProperty => true
  | .notSchoolPropertyOfDistrict => false

/-- (c), second sentence: "The trustees may, in any appropriate manner, dispose
of property that is no longer necessary for the operation of the school
district." This is what this sentence authorizes; other law may allow more. -/
def c_disposalAuthorized (noLongerNecessary appropriateManner : Bool) : Bool :=
  noLongerNecessary && appropriateManner

/-- (d): "rules and bylaws necessary to carry out the powers and duties provided
by Subsection (b)". -/
def d_mayAdopt (necessaryToCarryOutB : Bool) : Bool := necessaryToCarryOutB

/-- (e): a district that requests the attorney general's assistance "must pay any
costs associated with the assistance". -/
def e_districtPays (requested : Bool) (costs : Cents) : Cents :=
  if requested then costs else 0

/-- The two county offices (f) names. -/
inductive CountyBody where
  /-- "a county board of education, as defined by a board of county school
  trustees" -/
  | countyBoardOfEducation
  | officeOfCountySchoolSuperintendent
  | other
  deriving DecidableEq, Repr

/-- (f): included "within the definition of a school district and subject to the
oversight of the agency" when in a county "with a population of 2.5 million or
more and that is adjacent to a county with a population of more than one
million". **A choice:** the population condition governs both bodies, not only
the superintendent's office (`CaseLaw.countyBoardPopulation`). -/
def f_includedAsDistrict (body : CountyBody) (countyPopulation : Nat)
    (adjacentPopulations : List Nat) : Bool :=
  body != .other && decide (2500000 ≤ countyPopulation) &&
    adjacentPopulations.any fun p => decide (1000000 < p)

example : a_corporatePower .beSued = true ∧ a_corporatePower (.receive false) = false := by decide
example : b_holder .neither false = .trustees ∧ b_holder .neither true = .boardOfManagers ∧
    b_holder .agency true = .agency := by decide
example : b_substitutionBarred .neither true = true ∧ b_substitutionBarred .neither false = false ∧
    b_substitutionBarred .agency true = false := by decide
example : c_titleVestedInTrustees .schoolPersonalProperty = true ∧
    c_titleVestedInTrustees .notSchoolPropertyOfDistrict = false := by decide
example : c_disposalAuthorized true true = true ∧ c_disposalAuthorized false true = false := by decide
example : d_mayAdopt true = true ∧ d_mayAdopt false = false := by decide
example : e_districtPays true 500 = 500 ∧ e_districtPays false 500 = 0 := by decide
example : f_includedAsDistrict .officeOfCountySchoolSuperintendent 2500000 [1000001] = true := by decide
/-- "more than one million": exactly one million is not enough. -/
example : f_includedAsDistrict .countyBoardOfEducation 2500000 [1000000] = false := by decide
example : f_includedAsDistrict .countyBoardOfEducation 2499999 [3000000] = false := by decide

/-- **While managers are appointed the trustees hold no power.** -/
theorem trustees_suspended (d : Delegation) : b_holder d true ≠ .trustees := by
  cases d <;> decide

/-- **A power delegated to neither the agency nor the State Board never goes to
either**, with or without managers. -/
theorem reserved_stays_local (m : Bool) :
    b_holder .neither m = .trustees ∨ b_holder .neither m = .boardOfManagers := by
  cases m <;> simp [b_holder]

end Trustees

/-! ## 2. § 22.051: who is a professional employee -/

namespace Employee

/-- The positions of (a)(1)–(6). -/
inductive Position where
  | superintendent
  | principal
  | teacher
  | substituteTeacher
  | supervisor
  | socialWorker
  | schoolCounselor
  | nurse
  | teachersAide
  /-- (a)(2): "a teacher employed by a company that contracts with a school
  district to provide the teacher's services to the district". -/
  | contractedTeacher (companyContractsToProvideServices : Bool)
  /-- (a)(3): "a student in an education preparation program participating in a
  field experience or internship". -/
  | preparationStudent (inFieldExperienceOrInternship : Bool)
  /-- (a)(4): "a school bus driver certified in accordance with standards and
  qualifications adopted by the Department of Public Safety". -/
  | busDriver (certified : Bool)
  /-- (a)(5): "a member of the board of trustees of an independent school
  district". -/
  | trustee
  /-- (a)(6): any other person, with the two things the employment must require. -/
  | other (requiresCertification requiresDiscretion : Bool)
  deriving DecidableEq, Repr

structure Person where
  position : Position
  /-- "employed by a school district", which (a)(1) and (a)(6) require, and
  § 22.0511(d) requires of anyone it protects ("a district employee"). -/
  employedByDistrict : Bool := true
  deriving DecidableEq, Repr

/-- (a): is the person one the list names? The list "includes", so `false` means
not named, not necessarily excluded. -/
def a_listed (p : Person) : Bool :=
  match p.position with
  | .superintendent | .principal | .teacher | .substituteTeacher | .supervisor
  | .socialWorker | .schoolCounselor | .nurse | .teachersAide => p.employedByDistrict
  | .contractedTeacher c => c
  | .preparationStudent f => f
  | .busDriver c => c
  | .trustee => true
  | .other cert disc => p.employedByDistrict && cert && disc

/-- (b): the statutory immunity "is in addition to and does not preempt the
common law doctrine of official and governmental immunity". -/
def b_immune (statutory commonLaw : Bool) : Bool := statutory || commonLaw

example : a_listed { position := .substituteTeacher } = true := by decide
example : a_listed { position := .nurse, employedByDistrict := false } = false := by decide
example : a_listed { position := .contractedTeacher true, employedByDistrict := false } = true := by
  decide
example : a_listed { position := .preparationStudent false } = false := by decide
example : a_listed { position := .busDriver true } = true := by decide
example : a_listed { position := .trustee, employedByDistrict := false } = true := by decide
/-- (a)(6) needs certification and discretion both. -/
example : a_listed { position := .other true true } = true ∧
    a_listed { position := .other true false } = false ∧
    a_listed { position := .other false true } = false := by decide
example : b_immune false true = true ∧ b_immune false false = false := by decide

/-- **The statute never takes common law immunity away.** -/
theorem common_law_survives (statutory : Bool) : b_immune statutory true = true := by
  cases statutory <;> rfl

end Employee

/-! ## 3. § 22.0511: immunity from personal liability -/

namespace Immunity

open Employee

/-- What (b) asks about: "the operation, use, or maintenance of any motor
vehicle". -/
inductive VehicleUse where
  | none | operation | use | maintenance
  deriving DecidableEq, Repr

structure Act where
  /-- "incident to" the duties of the employee's position of employment. -/
  incidentToDuties : Bool := false
  /-- "within the scope of the duties". -/
  withinScope : Bool := true
  /-- "involves the exercise of judgment or discretion on the part of the
  employee". -/
  judgmentOrDiscretion : Bool := true
  vehicle : VehicleUse := .none
  /-- The act is discipline of students. -/
  discipline : Bool := false
  excessiveForce : Bool := false
  negligent : Bool := false
  /-- Bodily injury to a student resulted from the act. -/
  studentBodilyInjury : Bool := false
  deriving DecidableEq, Repr

/-- (a): "uses excessive force in the discipline of students". **A choice:** no
bodily injury is needed; "resulting in bodily injury" is read with "negligence"
only (`CaseLaw.forceWithoutInjury`). -/
def a_excessiveForce (x : Act) : Bool := x.discipline && x.excessiveForce

/-- (a): "or negligence resulting in bodily injury to students". **A choice:**
the negligence is negligence in disciplining students, as the words that go
before it are (`CaseLaw.negligenceOutsideDiscipline`). -/
def a_negligence (x : Act) : Bool := x.discipline && x.negligent && x.studentBodilyInjury

/-- (a): the two "circumstances" in which there is no immunity. -/
def a_exception (x : Act) : Bool := a_excessiveForce x || a_negligence x

/-- (b): "This section does not apply to the operation, use, or maintenance of any
motor vehicle." -/
def b_sectionApplies (x : Act) : Bool := x.vehicle == .none

/-- (a) with (b): is the person "not personally liable" under this section?
Computed for the persons § 22.051(a) names (`Employee.a_listed`). -/
def immune (p : Person) (x : Act) : Bool :=
  b_sectionApplies x && a_listed p && (x.incidentToDuties || x.withinScope) &&
    x.judgmentOrDiscretion && !a_exception x

/-- (c) and § 22.051(b): the section's immunity, the Coverdell Act's ("any
immunity and any other protections afforded" an individual, who may be a person
serving a private school "to the extent provided by federal law"), and common
law. Whether the last two apply is supplied; for a motor vehicle case the
Coverdell finding must come from the federal Act itself, since (b) takes this
section, (c) included, out. -/
def notPersonallyLiable (p : Person) (x : Act) (coverdell commonLaw : Bool) : Bool :=
  b_immune (immune p x || coverdell) commonLaw

/-- The instruments (d) names: "by policy, contract, or administrative
directive". -/
inductive Instrument where
  | policy | contract | administrativeDirective | other
  deriving DecidableEq, Repr

/-- (d)(1): may not "require a district employee to waive immunity from liability
for an act for which the employee is immune from liability under this section".
Not everyone § 22.051(a) names is a district employee (a contracted teacher, for
one), so `Person.employedByDistrict` is asked as well as `immune`. -/
def d1_barred (i : Instrument) (requiresWaiver : Bool) (p : Person) (x : Act) : Bool :=
  i != .other && requiresWaiver && p.employedByDistrict && immune p x

structure Repayment where
  /-- "require a district employee ... to pay for or replace property" -/
  requiresPayOrReplace : Bool := true
  /-- The employee "acts in good faith". -/
  goodFaith : Bool := true
  /-- The property belongs "to a student or other person". -/
  belongsToStudentOrOtherPerson : Bool := true
  /-- It "is or was in the possession of the employee because of an act". -/
  possessedBecauseOfAct : Bool := true
  /-- That act "is incident to or within the scope of the duties". -/
  actIncidentOrInScope : Bool := true
  /-- Whether that act is the "operation, use, or maintenance of any motor
  vehicle", to which (b) says the section does not apply. -/
  actVehicle : VehicleUse := .none
  deriving DecidableEq, Repr

/-- (d)(2), with (b). It protects any "district employee", professional or not, so
only `Person.employedByDistrict` is asked about the person. -/
def d2_barred (i : Instrument) (p : Person) (r : Repayment) : Bool :=
  i != .other && p.employedByDistrict && r.actVehicle == .none && r.requiresPayOrReplace &&
    r.goodFaith && r.belongsToStudentOrOtherPerson && r.possessedBecauseOfAct &&
    r.actIncidentOrInScope

def teacher : Person := { position := .teacher }

example : immune teacher {} = true := by decide
example : immune teacher { judgmentOrDiscretion := false } = false := by decide
example : immune teacher { withinScope := false } = false ∧
    immune teacher { withinScope := false, incidentToDuties := true } = true := by decide
example : immune teacher { vehicle := .maintenance } = false := by decide
example : a_excessiveForce { discipline := true, excessiveForce := true } = true := by decide
example : a_negligence { discipline := true, negligent := true } = false ∧
    a_negligence { discipline := true, negligent := true, studentBodilyInjury := true } = true := by
  decide
example : a_exception { negligent := true, studentBodilyInjury := true } = false := by decide
example : b_sectionApplies { vehicle := .use } = false := by decide
example : notPersonallyLiable teacher { vehicle := .operation } false true = true := by decide
example : d1_barred .contract true teacher {} = true ∧
    d1_barred .contract true teacher { vehicle := .operation } = false := by decide
example : d1_barred .contract true
    { position := .contractedTeacher true, employedByDistrict := false } {} = false := by decide
example : d2_barred .policy teacher {} = true ∧
    d2_barred .policy teacher { goodFaith := false } = false ∧
    d2_barred .other teacher {} = false := by decide
example : d2_barred .policy { position := .busDriver true } { actVehicle := .operation } = false := by
  decide

/-- **No immunity under this section for anything done with a motor vehicle.** -/
theorem no_motor_vehicle (p : Person) (x : Act) (h : x.vehicle ≠ .none) : immune p x = false := by
  simp [immune, b_sectionApplies, h]

/-- **(d) protects district employees only.** -/
theorem d_needs_district_employee (i : Instrument) (w : Bool) (p : Person) (x : Act)
    (r : Repayment) (h : p.employedByDistrict = false) :
    d1_barred i w p x = false ∧ d2_barred i p r = false := by
  simp [d1_barred, d2_barred, h]

/-- **Neither bar of (d) reaches a motor vehicle case.** -/
theorem d_no_motor_vehicle (i : Instrument) (w : Bool) (p : Person) (x : Act) (r : Repayment)
    (h : x.vehicle ≠ .none) (h' : r.actVehicle ≠ .none) :
    d1_barred i w p x = false ∧ d2_barred i p r = false := by
  simp [d1_barred, d2_barred, immune, b_sectionApplies, h, h']

/-- **Either exception defeats the section's immunity**, whatever else is true. -/
theorem exception_defeats (p : Person) (x : Act) (h : a_exception x = true) :
    immune p x = false := by
  simp [immune, h]

/-- **Common law immunity remains when the statute gives none.** -/
theorem common_law_remains (p : Person) (x : Act) (c : Bool) :
    notPersonallyLiable p x c true = true := by
  simp [notPersonallyLiable, b_immune]

end Immunity

/-! ## 4. § 44.031: school district purchasing -/

namespace Purchasing

/-- The services of (f). -/
inductive Professional where
  | architect | attorney | certifiedPublicAccountant | engineer | fiscalAgent
  | financialConsultant | technologyConsultant
  /-- Another professional service: (f) says "including". -/
  | otherProfessional
  deriving DecidableEq, Repr

/-- What is bought, as far as the section distinguishes. -/
inductive Subject where
  /-- Goods not otherwise listed. -/
  | goods
  | produce
  | vehicleFuel
  /-- Services other than construction and professional services. -/
  | services
  | constructionServices
  /-- (l): "the purchase or lease of one or more school buses, including a lease
  with an option to purchase". -/
  | schoolBuses
  | professionalServices (kind : Professional)
  deriving DecidableEq, Repr

/-- The four listed items of (j), and anything else. -/
inductive Item where
  /-- (j)(1): "competition is precluded because of the existence of a patent,
  copyright, secret process, or monopoly". -/
  | competitionPrecluded
  /-- (j)(2): "a film, manuscript, or book". -/
  | filmManuscriptOrBook
  /-- (j)(3): "a utility service, including electricity, gas, or water". -/
  | utilityService
  /-- (j)(4): "a captive replacement part or component for equipment". -/
  | captiveReplacementPart
  | other (availableFromOnlyOneSource : Bool)
  deriving DecidableEq, Repr

/-- (h): what was harmed. -/
inductive Damaged where
  | schoolEquipment | schoolFacility | partOfSchoolFacility
  /-- Personal property that is not school equipment. -/
  | personalProperty
  deriving DecidableEq, Repr

/-- (h): how. -/
inductive Harm where
  | destroyed
  | severelyDamaged
  /-- A major operational or structural failure: was it "unforeseen", and was it
  "a result of an unforeseen catastrophe or emergency"? -/
  | majorFailure (unforeseen fromCatastropheOrEmergency : Bool)
  | lesser
  deriving DecidableEq, Repr

structure Emergency where
  property : Damaged
  harm : Harm
  /-- "the board of trustees determines that the delay ... would prevent or
  substantially impair the conduct of classes or other essential school
  activities" -/
  boardDeterminesImpairment : Bool := true
  deriving DecidableEq, Repr

/-- (h) as amended by Acts 1999, 76th Leg., ch. 922: "school equipment, a school
facility, or a portion of a school facility is destroyed, severely damaged, or
experiences a major unforeseen operational or structural failure". -/
def h_ch922 (e : Emergency) : Bool :=
  e.boardDeterminesImpairment && e.property != .personalProperty &&
    match e.harm with
    | .destroyed | .severelyDamaged => true
    | .majorFailure unforeseen _ => unforeseen
    | .lesser => false

/-- (h) as amended by Acts 1999, 76th Leg., ch. 1225: "school equipment or a part
of a school facility or personal property is destroyed or severely damaged or, as
a result of an unforeseen catastrophe or emergency, undergoes major operational
or structural failure". The contracts it frees are those "for the replacement or
repair of the equipment or the part of the school facility". **A choice:** so
other personal property gets nothing from this version, though it is named
(`CaseLaw.personalPropertyRepair`). **A choice:** a facility destroyed or damaged
as a whole has had its parts destroyed or damaged, so it is within "a part of a
school facility" (`CaseLaw.wholeFacilityUnderCh1225`). -/
def h_ch1225 (e : Emergency) : Bool :=
  e.boardDeterminesImpairment && e.property != .personalProperty &&
    match e.harm with
    | .destroyed | .severelyDamaged => true
    | .majorFailure _ fromCatastrophe => fromCatastrophe
    | .lesser => false

/-- (h): may the replacement or repair be contracted "by a method other than"
those the section requires? **A choice:** both 1999 versions are given effect, so
either suffices (Gov't Code § 311.025(b); `CaseLaw.twoVersionsOfH`). -/
def h_emergency (e : Emergency) : Bool := h_ch922 e || h_ch1225 e

/-- (m): a purchase at the campus level. -/
structure Campus where
  madeAtCampusLevel : Bool
  districtEnrollment : Nat
  /-- The district "has formally adopted a site-based decision-making plan under
  Subchapter F, Chapter 11, that delegates purchasing decisions to the campus
  level". -/
  adoptedDelegatingPlan : Bool
  /-- The campus's own 12-month aggregate. -/
  campusAggregate : Cents
  deriving DecidableEq, Repr

structure Contract where
  subject : Subject
  /-- The contract's own value, which (l) asks about. -/
  value : Cents
  /-- Value "in the aggregate for each 12-month period", district-wide. -/
  aggregate : Cents
  /-- The day the purchase is made (S.B. 1173 §§ 11–12). -/
  made : Day := date 2025 9 1
  /-- (j): the item, if the district relies on one source. -/
  item : Item := .other false
  /-- (k): "mainframe data-processing equipment and peripheral attachments". -/
  mainframeOrPeripheral : Bool := false
  singleItemPrice : Cents := 0
  /-- (h): what happened, if this contract is to replace or repair what was
  damaged. -/
  emergency : Option Emergency := none
  campus : Option Campus := none
  /-- § 44.0311(c): "library goods and services for a library operated as a part
  of a junior college district". -/
  juniorCollegeLibrary : Bool := false

/-- (f), first sentence, and § 44.0311(c): "This section does not apply". -/
def f_inapplicable (c : Contract) : Bool :=
  (match c.subject with
   | .professionalServices _ => true
   | _ => false) || c.juniorCollegeLibrary

/-- (f), second sentence: a district "may, at its option" use Gov't Code
§ 2254.003 for a financial or technology consultant. -/
def f_mayUse2254 : Professional → Bool
  | .financialConsultant | .technologyConsultant => true
  | _ => false

/-- The figure of (a) for a purchase made on a day: $100,000 from September 1,
2025; $50,000 before that, back to June 19, 2009. `none`: not modelled. -/
def thresholdOn (d : Day) : Option Cents :=
  if date 2025 9 1 ≤ d then some 100_000_00
  else if date 2009 6 19 ≤ d then some 50_000_00
  else none

/-- (m): the section "applies only to the campus and does not require the district
to aggregate". -/
def m_campusOnly (k : Campus) : Bool :=
  k.madeAtCampusLevel && decide (180000 ≤ k.districtEnrollment) && k.adoptedDelegatingPlan

/-- The policy of (m), second sentence. -/
structure CampusPolicy where
  /-- "to ensure that campus purchases achieve the best value to the district" -/
  ensuresBestValue : Bool
  /-- to ensure they "are not intended or used to avoid the requirement that a
  district aggregate purchases under Subsection (a)" -/
  guardsAgainstAvoidingAggregation : Bool
  deriving DecidableEq, Repr

/-- (m), second sentence: "A district that adopts site-based purchasing under this
subsection shall adopt a policy". Is the duty met? The text states no consequence
of failing it. **A choice:** `m_campusOnly` does not depend on the policy
(`CaseLaw.campusPolicyCondition`). -/
def m_policyDutyMet (adoptsSiteBasedPurchasing : Bool) (policy : Option CampusPolicy) : Bool :=
  !adoptsSiteBasedPurchasing ||
    policy.any fun p => p.ensuresBestValue && p.guardsAgainstAvoidingAggregation

/-- The aggregate that is measured against the figure in (a). -/
def m_aggregate (c : Contract) : Cents :=
  match c.campus with
  | some k => if m_campusOnly k then k.campusAggregate else c.aggregate
  | none => c.aggregate

/-- (j): is the item "available from only one source"? **A choice:** the four
listed kinds count as such without a further finding, the text saying the phrase
includes them (`CaseLaw.listedItemsPerSe`). -/
def j_oneSource : Item → Bool
  | .other only => only
  | _ => true

/-- (k): the (j) exceptions "do not apply to mainframe data-processing equipment
and peripheral attachments with a single-item purchase price in excess of
$15,000". -/
def k_excluded (c : Contract) : Bool :=
  c.mainframeOrPeripheral && decide (15_000_00 < c.singleItemPrice)

/-- (j) with (k): may the item be bought "Without complying with Subsection (a)"? -/
def j_exempt (c : Contract) : Bool := j_oneSource c.item && !k_excluded c

/-- (l): a school bus contract "valued at $20,000 or more" "must be submitted to
competitive bidding". -/
def l_busBidding (c : Contract) : Bool :=
  c.subject == .schoolBuses && decide (20_000_00 ≤ c.value)

/-- What the section asks of a contract. -/
inductive Regime where
  /-- (f) or § 44.0311(c). -/
  | notApplicable
  /-- (h): any method. -/
  | emergency
  /-- (l): competitive bidding. -/
  | busBidding
  /-- (a): "contracts for the purchase of produce or vehicle fuel". -/
  | produceOrFuel
  /-- (j): one source. -/
  | oneSource
  /-- (a): the best-value method of the seven. -/
  | bestValueMethod
  /-- Under the figure in (a). -/
  | belowThreshold
  /-- A purchase older than the figures given here. -/
  | notModelled
  deriving DecidableEq, Repr

/-- The exceptions in the order they take a contract out. (j) excuses only
Subsection (a), so it does not reach a bus under (l); (h) excuses every method
"required by this section", so it does. -/
def regime (c : Contract) : Regime :=
  if f_inapplicable c then .notApplicable
  else if c.emergency.any h_emergency then .emergency
  else if l_busBidding c then .busBidding
  else if c.subject == .produce || c.subject == .vehicleFuel then .produceOrFuel
  else if j_exempt c then .oneSource
  else match thresholdOn c.made with
    | some t => if t ≤ m_aggregate c then .bestValueMethod else .belowThreshold
    | none => .notModelled

/-- The methods of (a)(1)–(7). -/
inductive Method where
  | competitiveBidding
  | competitiveSealedProposals
  | requestForProposals
  | interlocalContract
  | chapter2269
  | reverseAuction
  | politicalSubdivisionCorporation
  /-- None of the seven. -/
  | other
  deriving DecidableEq, Repr

/-- (a)(1)–(7): is the method on the list for what is bought? (1)–(3) are "for
services other than construction services", (5) "for construction services".
**A choice:** (1)–(3) are also open for goods; read to the letter, goods could
only be bought by (4), (6) or (7) (`CaseLaw.goodsByBidding`). -/
def a_methodListed (m : Method) (s : Subject) : Bool :=
  match m with
  | .competitiveBidding | .competitiveSealedProposals | .requestForProposals =>
    s != .constructionServices
  | .chapter2269 => s == .constructionServices
  | .interlocalContract | .reverseAuction | .politicalSubdivisionCorporation => true
  | .other => false

/-- Does a method satisfy the section? Where the regime asks for no method (an
exception, or a contract under the figure) any does. `providesBestValue` is the
finding that it is the listed method "that provides the best value for the
district". For a bus, **a choice:** an interlocal purchase also satisfies (l),
since it "satisfies the requirement ... to seek competitive bids" (Gov't Code
§ 791.025(c); `CaseLaw.busByInterlocal`). **A choice:** for a bus (l) fixes the
method, "Except as provided by this subchapter" in (a) giving way to it, so
`providesBestValue` is not asked, even at or above the figure in (a)
(`CaseLaw.busBestValue`). `none`: not modelled. -/
def complies (c : Contract) (m : Method) (providesBestValue : Bool) : Option Bool :=
  match regime c with
  | .busBidding => some (m == .competitiveBidding || m == .interlocalContract)
  | .bestValueMethod => some (a_methodListed m c.subject && providesBestValue)
  | .notModelled => none
  | _ => some true

/-- What kind of goods and services an award is for, as (b)(8) asks. -/
inductive AwardCategory where
  | telecommunicationsAndInformationServices
  | buildingConstructionAndMaintenance
  | instructionalMaterials
  | otherGoodsAndServices
  deriving DecidableEq, Repr

/-- The factors of (b)(1)–(9). -/
inductive Factor where
  | purchasePrice
  | reputation
  | quality
  | meetsNeeds
  | pastRelationship
  | historicallyUnderutilizedBusinessImpact
  | totalLongTermCost
  | texasPresence
  /-- (b)(9): "any other relevant factor specifically listed in the request for
  bids or proposals". -/
  | otherFactor (relevant specificallyListedInRequest : Bool)
  deriving DecidableEq, Repr

/-- (b): "in determining to whom to award a contract, the district shall
consider". -/
def b_mustConsider (f : Factor) (cat : AwardCategory) : Bool :=
  match f with
  | .texasPresence => cat == .otherGoodsAndServices
  | .otherFactor relevant listed => relevant && listed
  | _ => true

/-- The vendor, its ultimate parent company or its majority owner. -/
structure Firm where
  principalPlaceInTexas : Bool := false
  employeesInTexas : Nat := 0
  deriving DecidableEq, Repr

/-- (b)(8)(A)–(B): "whether the vendor or the vendor's ultimate parent company or
majority owner" has its principal place of business in Texas "or ... employs at
least 500 persons in this state". -/
def b8_texasPresence (firms : List Firm) : Bool :=
  firms.any fun f => f.principalPlaceInTexas || decide (500 ≤ f.employeesInTexas)

/-- (b-1): a district "that has its central administrative office located in a
municipality with a population of less than 250,000 may consider a bidder's
principal place of business" in a competitive sealed bid, but not for
telecommunications or information services. `none`: the office is in no
municipality. -/
def b1_mayConsiderPlace (competitiveSealedBid : Bool) (officeMunicipality : Option Nat)
    (telecomOrInformationServices : Bool) : Bool :=
  competitiveSealedBid && officeMunicipality.any (fun p => decide (p < 250000)) &&
    !telecomOrInformationServices

/-- (e): the subchapter prevails over a conflicting purchasing law "except a law
relating to contracting with historically underutilized businesses". -/
def e_subchapterPrevails (conflicts historicallyUnderutilizedBusinessLaw : Bool) : Bool :=
  conflicts && !historicallyUnderutilizedBusinessLaw

/-- (g): where the notice is published. -/
inductive NoticePlace where
  /-- "in the county in which the district's central administrative office is
  located" -/
  | officeCounty
  /-- "a newspaper in the county nearest the county seat of the county in which
  the district's central administrative office is located" -/
  | nearestCountyToCountySeat
  deriving DecidableEq, Repr

def g_noticePlace (newspaperInOfficeCounty : Bool) : NoticePlace :=
  if newspaperInOfficeCounty then .officeCounty else .nearestCountyToCountySeat

/-- (g): "once a week for at least two weeks before the deadline". **A choice:**
one publication at least 14 days before the deadline and another in the following
week, 7 to 13 days after it (`CaseLaw.noticeWeeks`). The period is counted back
from the deadline; nothing is rolled past a weekend. -/
def g_noticeTimely (publications : List Day) (deadline : Day) : Bool :=
  publications.any fun p => decide (p.plus 14 ≤ deadline) &&
    publications.any fun q => decide (p.plus 7 ≤ q) && decide (q < p.plus 14)

/-- (g), last sentence: in a two-step process the second step's time and place
"are not required to be published separately". -/
def g_separateNoticeRequired (secondStepOfTwoStep : Bool) : Bool := !secondStepOfTwoStep

/-- (i): computers, computer-related equipment and software may be acquired
"through the Department of Information Resources under contracts entered into in
accordance with Chapter 2054 or 2157, Government Code". -/
def i_mayUseDir (computerRelated contractUnder2054or2157 : Bool) : Bool :=
  computerRelated && contractUnder2054or2157

def goodsAt (v : Cents) : Contract := { subject := .goods, value := v, aggregate := v }

example : f_inapplicable { subject := .professionalServices .engineer, value := 0, aggregate := 0 } =
    true := by decide
example : f_inapplicable { goodsAt 0 with juniorCollegeLibrary := true } = true := by decide
example : f_mayUse2254 .technologyConsultant = true ∧ f_mayUse2254 .architect = false := by decide
example : thresholdOn (date 2025 9 1) = some 100_000_00 ∧
    thresholdOn (date 2025 8 31) = some 50_000_00 ∧ thresholdOn (date 2008 1 1) = none := by decide
/-- "$100,000 or more". -/
example : regime (goodsAt 100_000_00) = .bestValueMethod ∧
    regime (goodsAt 9999999) = .belowThreshold := by decide
example : regime { goodsAt 60_000_00 with made := date 2025 8 31 } = .bestValueMethod := by decide
example : regime { subject := .vehicleFuel, value := 200_000_00, aggregate := 200_000_00 } =
    .produceOrFuel := by decide
def bigCampus : Campus :=
  { madeAtCampusLevel := true, districtEnrollment := 180000, adoptedDelegatingPlan := true,
    campusAggregate := 40_000_00 }

example : m_campusOnly bigCampus = true ∧
    m_campusOnly { bigCampus with districtEnrollment := 179999 } = false := by decide
example : m_policyDutyMet true none = false ∧ m_policyDutyMet true (some ⟨true, false⟩) = false ∧
    m_policyDutyMet true (some ⟨true, true⟩) = true ∧ m_policyDutyMet false none = true := by decide
example : m_aggregate { goodsAt 300_000_00 with campus := some bigCampus } = 40_000_00 ∧
    m_aggregate (goodsAt 300_000_00) = 300_000_00 := by decide
example : j_oneSource .utilityService = true ∧ j_oneSource (.other false) = false := by decide
/-- "in excess of $15,000": exactly $15,000 is still exempt. -/
example : j_exempt { goodsAt 200_000_00 with
      item := .captiveReplacementPart, mainframeOrPeripheral := true, singleItemPrice := 15_000_00 } =
    true := by decide
example : k_excluded { goodsAt 200_000_00 with
    mainframeOrPeripheral := true, singleItemPrice := 1500001 } = true := by decide
def busContract : Contract :=
  { subject := .schoolBuses, value := 20_000_00, aggregate := 20_000_00 }

example : l_busBidding busContract = true ∧ regime busContract = .busBidding ∧
    l_busBidding { busContract with value := 1999999 } = false := by decide
example : h_ch922 { property := .schoolFacility, harm := .destroyed } = true ∧
    h_ch1225 { property := .schoolFacility, harm := .destroyed } = true := by decide
example : h_ch1225 { property := .personalProperty, harm := .destroyed } = false := by decide
example : h_ch1225 { property := .schoolEquipment, harm := .majorFailure false true } = true := by
  decide
example : h_emergency
    { property := .schoolEquipment, harm := .destroyed, boardDeterminesImpairment := false } =
    false := by decide
example : a_methodListed .chapter2269 .constructionServices = true ∧
    a_methodListed .competitiveBidding .constructionServices = false ∧
    a_methodListed .competitiveBidding .goods = true := by decide
example : complies (goodsAt 100_000_00) .reverseAuction true = some true ∧
    complies (goodsAt 100_000_00) .reverseAuction false = some false ∧
    complies (goodsAt 100_000_00) .other true = some false := by decide
example : complies busContract .competitiveSealedProposals true = some false := by decide
example : complies { busContract with value := 200_000_00, aggregate := 200_000_00 }
    .interlocalContract false = some true := by decide
example : b_mustConsider .texasPresence .instructionalMaterials = false ∧
    b_mustConsider .texasPresence .otherGoodsAndServices = true ∧
    b_mustConsider (.otherFactor true false) .otherGoodsAndServices = false ∧
    b_mustConsider (.otherFactor false true) .otherGoodsAndServices = false ∧
    b_mustConsider (.otherFactor true true) .otherGoodsAndServices = true := by decide
example : b8_texasPresence [{}, { employeesInTexas := 500 }] = true ∧
    b8_texasPresence [{ employeesInTexas := 499 }] = false := by decide
example : b1_mayConsiderPlace true (some 249999) false = true ∧
    b1_mayConsiderPlace true (some 250000) false = false ∧
    b1_mayConsiderPlace true none false = false := by decide
example : e_subchapterPrevails true false = true ∧ e_subchapterPrevails true true = false := by
  decide
example : g_noticePlace false = .nearestCountyToCountySeat := by decide
example : g_noticeTimely [date 2026 3 2, date 2026 3 9] (date 2026 3 16) = true ∧
    g_noticeTimely [date 2026 3 3, date 2026 3 10] (date 2026 3 16) = false ∧
    g_noticeTimely [date 2026 3 2] (date 2026 3 16) = false := by decide
example : g_separateNoticeRequired true = false := by decide
example : i_mayUseDir true true = true ∧ i_mayUseDir false true = false := by decide

/-- **Professional services are never under the section**, whatever their value. -/
theorem professional_outside (p : Professional) (v a : Cents) :
    regime { subject := .professionalServices p, value := v, aggregate := a } = .notApplicable := by
  simp [regime, f_inapplicable]

/-- **One source does not excuse bidding for school buses**: (j) reaches only
Subsection (a). -/
theorem one_source_bus_still_bid (c : Contract) (hf : f_inapplicable c = false)
    (he : c.emergency = none) (hl : l_busBidding c = true) (i : Item) :
    regime { c with item := i } = .busBidding := by
  have hf' : f_inapplicable { c with item := i } = false := hf
  have hl' : l_busBidding { c with item := i } = true := hl
  have he' : ({ c with item := i } : Contract).emergency.any h_emergency = false := by
    show c.emergency.any h_emergency = false
    rw [he]; rfl
  unfold regime
  rw [hf', he', hl']
  rfl

/-- **The two printed versions of (h) disagree** about a major unforeseen failure
that results from no catastrophe or emergency, and about a failure that results
from an unforeseen catastrophe but is not found to be "unforeseen" itself. -/
theorem two_versions_differ :
    h_ch922 { property := .schoolEquipment, harm := .majorFailure true false } ≠
      h_ch1225 { property := .schoolEquipment, harm := .majorFailure true false } ∧
    h_ch922 { property := .schoolEquipment, harm := .majorFailure false true } ≠
      h_ch1225 { property := .schoolEquipment, harm := .majorFailure false true } := by
  decide

/-- **Personal property that is not equipment gets no emergency exception** from
either version as read here. -/
theorem personal_property_none (h : Harm) (b : Bool) :
    h_emergency { property := .personalProperty, harm := h, boardDeterminesImpairment := b } =
      false := by
  simp [h_emergency, h_ch922, h_ch1225]

end Purchasing

/-! ## 5. § 51.212: peace officers of private institutions -/

namespace Officers

/-- The accreditors of § 61.003(15)(C). -/
inductive Accreditor where
  | southernAssociationCommissionOnColleges
  | liaisonCommitteeOnMedicalEducation
  | americanBarAssociation
  | other
  deriving DecidableEq, Repr

structure Institution where
  /-- A "private or independent college or university". -/
  privateCollegeOrUniversity : Bool := true
  /-- (15)(A): organized under the Texas Non-Profit Corporation Act. -/
  nonProfitCorporation : Bool := true
  /-- (15)(B): exempt under Article VIII, Section 2, of the Texas Constitution. -/
  exemptUnderConstitution : Bool := true
  /-- (15)(B): and under Section 501(c)(3) of the Internal Revenue Code. -/
  exempt501c3 : Bool := true
  accreditors : List Accreditor := [.southernAssociationCommissionOnColleges]
  deriving Repr

/-- (e), by § 61.003(15). -/
def e_privateInstitution (i : Institution) : Bool :=
  i.privateCollegeOrUniversity && i.nonProfitCorporation && i.exemptUnderConstitution &&
    i.exempt501c3 && i.accreditors.any (· != .other)

/-- (a): the governing boards that may "employ and commission peace officers". A
private junior college is among them if it meets the definition. -/
def a_mayCommission (i : Institution) : Bool := e_privateInstitution i

inductive LawKind where
  | stateLaw
  /-- "local law, including applicable municipal ordinances" -/
  | localLaw
  deriving DecidableEq, Repr

/-- (a)(1)–(2): is enforcing this law here a purpose the section names?
`permittedThere` is that (b) or § 51.2125 permits it at the other location.
**A choice:** (a)(1) names only "state law on the campuses", so local law on
campus is not one of the named purposes (`CaseLaw.localLawOnCampus`). -/
def a_namedPurpose (law : LawKind) (onCampus permittedThere : Bool) : Bool :=
  if onCampus then law == .stateLaw else permittedThere

/-- A municipality touching the institution's property. -/
structure Municipality where
  homeRule : Bool
  population : Nat
  /-- Total area, in square miles, of the county in which it is predominantly
  located. -/
  mainCountySquareMiles : Nat
  deriving DecidableEq, Repr

/-- A "municipality described by Subsection (a)": "a home-rule municipality that
has a population of 1.18 million or more and is located predominantly in a county
that has a total area of less than 1,000 square miles". -/
def s2125a_describes (m : Municipality) : Bool :=
  m.homeRule && decide (1180000 ≤ m.population) && decide (m.mainCountySquareMiles < 1000)

/-- § 51.2125(a): the institution has property "contiguous to, or located in any
part within the boundaries of," such a municipality. -/
def s2125a_applies (touching : List Municipality) : Bool := touching.any s2125a_describes

structure MutualAssistance where
  /-- The municipalities contiguous to, or containing part of, the property. -/
  touching : List Municipality
  /-- The municipality the agreement is with. -/
  party : Municipality
  /-- § 51.2125(b): "a written mutual assistance agreement". -/
  written : Bool := true
  /-- Its municipal party is one of those touching the property, of any
  population. -/
  partyTouchesProperty : Bool := true
  terminated : Bool := false
  /-- (b): the assisting is to be "without any form of additional compensation or
  other financial benefit"; `true`: there is some. -/
  additionalCompensationOrBenefit : Bool := false
  /-- (c): the place is within any geographic area the agreement designates;
  `true` also if it designates none. -/
  withinDesignatedArea : Bool := true
  /-- (c): the party "elects all or part of the municipality's governing body from
  election districts". -/
  partyElectsFromDistricts : Bool := false
  /-- (c): the place is in an election district of the party "that contains any
  part of the campus of the institution". -/
  inDistrictContainingCampus : Bool := false
  /-- (c): the place is in an election district of the party "that is contiguous
  to another municipality that contains any part of the campus". -/
  inDistrictContiguousToCampusMunicipality : Bool := false
  deriving Repr

/-- (c): is the place within the area in which the campus officers may assist?
"may designate the geographic area ... except that" for a municipality described
by (a) that elects from districts, the area "consists of" the districts the
statute names, whatever the agreement says. -/
def s2125c_withinArea (a : MutualAssistance) : Bool :=
  if s2125a_describes a.party && a.partyElectsFromDistricts then
    a.inDistrictContainingCampus || a.inDistrictContiguousToCampusMunicipality
  else a.withinDesignatedArea

/-- "to the extent authorized by Section 51.2125", by its (a)-(c). -/
def s2125_authorized (a : MutualAssistance) : Bool :=
  s2125a_applies a.touching && a.written && a.partyTouchesProperty && !a.terminated &&
    !a.additionalCompensationOrBenefit && s2125c_withinArea a

/-- (b)(2)(A)–(B). -/
inductive Assisting where
  | no
  /-- (A): requested by another law enforcement agency, "and is acting in
  response to that request". -/
  | respondingToRequest
  /-- (B): "otherwise assisting another law enforcement agency". -/
  | otherwise
  deriving DecidableEq, Repr

/-- An officer commissioned under the section, at a given moment. -/
structure Moment where
  /-- "on the property under the control and jurisdiction of the respective
  private institution" -/
  onInstitutionProperty : Bool
  /-- "performing duties assigned to the officer by the institution" -/
  performingAssignedDuties : Bool := false
  /-- "within a county in which the institution has land" -/
  inCountyWithInstitutionLand : Bool := true
  assisting : Assisting := .no
  /-- The mutual assistance agreement, if any, with the municipality whose
  agency the officer is assisting. -/
  agreement : Option MutualAssistance := none

/-- (b)(1). **A choice:** "provided these duties are being performed within a
county in which the institution has land" limits the assigned-duties branch only,
not the officer on the institution's property (`CaseLaw.onPropertyCounty`). -/
def b1_vested (m : Moment) : Bool :=
  m.onInstitutionProperty || (m.performingAssignedDuties && m.inCountyWithInstitutionLand)

/-- (b)(2). No county limit is stated here. -/
def b2_vested (m : Moment) : Bool :=
  m.assisting != .no && m.agreement.any s2125_authorized

/-- (b): is the officer "vested with all the powers, privileges, and immunities of
peace officers"? -/
def b_vested (m : Moment) : Bool := b1_vested m || b2_vested m

structure Qualification where
  oathTaken : Bool := true
  oathFiled : Bool := true
  bondExecuted : Bool := true
  bondFiled : Bool := true
  /-- "a good and sufficient bond in the sum of $1,000": the sum of the bond
  given. -/
  bondSum : Cents := 1_000_00
  payableToGovernor : Bool := true
  /-- "two or more good and sufficient sureties" -/
  sureties : Nat := 2
  /-- Conditioned on performing duties "fairly, impartially, and faithfully". -/
  conditionedOnFaithfulPerformance : Bool := true
  deriving DecidableEq, Repr

/-- (c): has the officer done what (c) requires? The text does not say what
follows for (b) if not. **A choice:** a bond for more than $1,000 contains a bond
in that sum, so $1,000 is a minimum (`CaseLaw.largerBond`). -/
def c_qualified (q : Qualification) : Bool :=
  q.oathTaken && q.oathFiled && q.bondExecuted && q.bondFiled && decide (1_000_00 ≤ q.bondSum) &&
    q.payableToGovernor && decide (2 ≤ q.sureties) && q.conditionedOnFaithfulPerformance

/-- (c): the bond "may be sued on from time to time in the name of the person
injured until the whole amount is recovered": what is left of the bond's sum. -/
def c_bondRemaining (bondSum : Cents) (recovered : List Cents) : Cents := bondSum - recovered.sum

/-- (d): who does what to a city's officer hired by the institution. -/
inductive Actor where
  | hiringInstitution | city
  deriving DecidableEq, Repr

/-- (d): "under the supervision of the hiring institution". -/
def d_supervisor : Actor := .hiringInstitution

/-- (d): "subject to dismissal and disciplinary action by the city". -/
def d_disciplinedBy : Actor := .city

/-- (d): a city may contract "in any manner agreed to, provided that there is no
expense incurred by the city". -/
def d_cityMayContract (agreed : Bool) (expenseToCity : Cents) : Bool :=
  agreed && expenseToCity == 0

/-- (f): a campus police department is "a law enforcement agency and a
governmental body for purposes of Chapter 552, Government Code, only with respect
to information relating solely to law enforcement activities". -/
def f_subjectToChapter552 (relatesSolelyToLawEnforcement : Bool) : Bool :=
  relatesSolelyToLawEnforcement

def bigCity : Municipality :=
  { homeRule := true, population := 1180000, mainCountySquareMiles := 999 }

example : e_privateInstitution {} = true ∧ e_privateInstitution { accreditors := [.other] } = false ∧
    e_privateInstitution { exempt501c3 := false } = false := by decide
example : a_mayCommission { nonProfitCorporation := false } = false := by decide
example : a_namedPurpose .localLaw true true = false ∧ a_namedPurpose .localLaw false true = true ∧
    a_namedPurpose .stateLaw true false = true := by decide
example : s2125a_applies [bigCity] = true ∧
    s2125a_applies [{ bigCity with population := 1179999 }] = false ∧
    s2125a_applies [{ bigCity with mainCountySquareMiles := 1000 }] = false := by decide
def cityAgreement : MutualAssistance := { touching := [bigCity], party := bigCity }

example : s2125_authorized cityAgreement = true ∧
    s2125_authorized { cityAgreement with written := false } = false := by decide
example : s2125_authorized { cityAgreement with additionalCompensationOrBenefit := true } = false := by
  decide
/-- The city elects from districts: the agreement's designation does not count. -/
example : s2125_authorized { cityAgreement with partyElectsFromDistricts := true } = false ∧
    s2125_authorized
      { cityAgreement with
        partyElectsFromDistricts := true, withinDesignatedArea := false,
        inDistrictContainingCampus := true } = true ∧
    s2125_authorized
      { cityAgreement with
        partyElectsFromDistricts := true,
        inDistrictContiguousToCampusMunicipality := true } = true := by decide
def offCampus : Moment := { onInstitutionProperty := false, performingAssignedDuties := true }

example : b1_vested offCampus = true ∧
    b1_vested { offCampus with inCountyWithInstitutionLand := false } = false := by decide
example : b2_vested
    { offCampus with
      assisting := .respondingToRequest, agreement := some cityAgreement } = true := by
  decide
example : b_vested { onInstitutionProperty := false, assisting := .otherwise } = false := by decide
example : c_qualified {} = true ∧ c_qualified { sureties := 1 } = false ∧
    c_qualified { bondSum := 999_00 } = false ∧ c_qualified { bondSum := 2000_00 } = true := by
  decide
example : c_bondRemaining 1_000_00 [400_00, 300_00] = 300_00 ∧
    c_bondRemaining 1_000_00 [900_00, 200_00] = 0 := by decide
example : d_supervisor = .hiringInstitution ∧ d_disciplinedBy = .city := by decide
example : d_cityMayContract true 0 = true ∧ d_cityMayContract true 1 = false := by decide
example : f_subjectToChapter552 false = false := by decide

/-- **On the institution's own property the officer always has the powers.** -/
theorem on_property (m : Moment) (h : m.onInstitutionProperty = true) : b_vested m = true := by
  simp [b_vested, b1_vested, h]

/-- **Off the property, without a § 51.2125 agreement, an officer outside every
county where the institution has land has none from this section**, even when
another agency asks for help. -/
theorem outside_counties (m : Moment) (h₁ : m.onInstitutionProperty = false)
    (h₂ : m.inCountyWithInstitutionLand = false) (h₃ : m.agreement = none) :
    b_vested m = false := by
  simp [b_vested, b1_vested, b2_vested, h₁, h₂, h₃]

end Officers

def cites : List (Code × String) :=
  [(.ED, "11.151"), (.ED, "39A.201"), (.ED, "39A.202"), (.ED, "22.051"), (.ED, "22.0511"),
   (.ED, "44.031"), (.ED, "44.0311"), (.GV, "311.025"), (.GV, "791.025"), (.ED, "51.212"),
   (.ED, "51.2125"), (.ED, "61.003")]

#guard citesExist cites

namespace CaseLaw

/-- `Trustees.f_includedAsDistrict`. -/
def countyBoardPopulation : OpenQuestion where
  sections := [(.ED, "11.151")]
  question := "In § 11.151(f), does 'in a county with a population of 2.5 million or more and that \
    is adjacent to a county with a population of more than one million' limit the county board of \
    education, or only the office of county school superintendent?"
  assumed := "It limits both."

theorem countyBoardPopulation_settled : Settled countyBoardPopulation := sorry

/-- `Immunity.a_negligence`. -/
def negligenceOutsideDiscipline : OpenQuestion where
  sections := [(.ED, "22.0511")]
  question := "Does the exception in § 22.0511(a) for 'negligence resulting in bodily injury to \
    students' reach negligence that is not part of disciplining a student?"
  assumed := "No: only negligence in the discipline of students (`Immunity.a_negligence`)."

def negligenceOutsideDiscipline_ruling : Ruling negligenceOutsideDiscipline where
  citation := "Fike ex rel. Bodine v. Miller, 437 S.W.3d 640 (Tex. App.--Tyler 2014)"
  opinion := 3071521
  court := .appeals
  words := "To allege a negligent discipline claim, a plaintiff must assert (1) the school district \
    employee was negligent, (2) the circumstances involved student discipline ... Here, there \
    is no discipline by a school district employee that resulted in injury to Bodine ... Thus, \
    Fike did not state a cause of action to which Section 22.0511(a) would apply"
  holding := "The negligence exception in § 22.0511(a) reaches only negligent discipline. An injury not \
    caused by punishment by a district employee is outside it."
  changed := false
  currency := "§ 22.0511 was added in 1995, renumbered and amended in 2003 and last amended in 2007, all \
    before the 2014 opinion, which applies the current text."

/-- `Immunity.a_excessiveForce`. -/
def forceWithoutInjury : OpenQuestion where
  sections := [(.ED, "22.0511")]
  question := "Does 'uses excessive force in the discipline of students' remove immunity under \
    § 22.0511(a) when no bodily injury results?"
  assumed := "Yes: 'resulting in bodily injury' goes with negligence only."

theorem forceWithoutInjury_settled : Settled forceWithoutInjury := sorry

/-- `Purchasing.h_emergency`. -/
def twoVersionsOfH : OpenQuestion where
  sections := [(.ED, "44.031"), (.GV, "311.025")]
  question := "§ 44.031(h) was amended twice in 1999 (chs. 922 and 1225) in different words. Are \
    both versions in effect together, or does one prevail?"
  assumed := "Both are given effect: either suffices (`Purchasing.two_versions_differ`)."

theorem twoVersionsOfH_settled : Settled twoVersionsOfH := sorry

/-- `Purchasing.h_ch1225`. -/
def personalPropertyRepair : OpenQuestion where
  sections := [(.ED, "44.031")]
  question := "One version of § 44.031(h) is triggered by damage to 'personal property' but frees \
    only contracts to replace or repair 'the equipment or the part of the school facility'. May \
    other personal property be replaced without the section's methods?"
  assumed := "No (`Purchasing.personal_property_none`)."

theorem personalPropertyRepair_settled : Settled personalPropertyRepair := sorry

/-- `Purchasing.h_ch1225`: a whole facility. -/
def wholeFacilityUnderCh1225 : OpenQuestion where
  sections := [(.ED, "44.031")]
  question := "The ch. 1225 version of § 44.031(h) names 'a part of a school facility', not a \
    school facility. Does it reach a facility destroyed or damaged as a whole?"
  assumed := "Yes: destroying or damaging the whole does so to its parts."

theorem wholeFacilityUnderCh1225_settled : Settled wholeFacilityUnderCh1225 := sorry

/-- `Purchasing.m_policyDutyMet`. -/
def campusPolicyCondition : OpenQuestion where
  sections := [(.ED, "44.031")]
  question := "§ 44.031(m) requires a district that adopts site-based purchasing to adopt a policy. \
    Is the campus-only application of the section conditional on having adopted it?"
  assumed := "No: the first sentence's own conditions suffice (`Purchasing.m_campusOnly`)."

theorem campusPolicyCondition_settled : Settled campusPolicyCondition := sorry

/-- `Purchasing.complies`, the bus case and (a). -/
def busBestValue : OpenQuestion where
  sections := [(.ED, "44.031")]
  question := "For a school bus contract valued at or above the figure in § 44.031(a), must the \
    method that satisfies (l) also be the one that provides the best value under (a)?"
  assumed := "No: (l) fixes the method and (a)'s best-value requirement gives way."

theorem busBestValue_settled : Settled busBestValue := sorry

/-- `Purchasing.j_oneSource`. -/
def listedItemsPerSe : OpenQuestion where
  sections := [(.ED, "44.031")]
  question := "Must an item listed in § 44.031(j)(1)-(4), such as a book or electricity, in fact \
    be available from only one source to be bought under (j)?"
  assumed := "No: the listed kinds are within (j) as they stand."

theorem listedItemsPerSe_settled : Settled listedItemsPerSe := sorry

/-- `Purchasing.a_methodListed`. -/
def goodsByBidding : OpenQuestion where
  sections := [(.ED, "44.031")]
  question := "§ 44.031(a)(1)-(3) name competitive bidding, sealed proposals and requests for \
    proposals 'for services other than construction services'. May goods be bought by them?"
  assumed := "Yes."

theorem goodsByBidding_settled : Settled goodsByBidding := sorry

/-- `Purchasing.complies`, the bus case. -/
def busByInterlocal : OpenQuestion where
  sections := [(.ED, "44.031"), (.GV, "791.025")]
  question := "§ 44.031(l) requires a school bus contract of $20,000 or more to be submitted to \
    competitive bidding. Does buying through an interlocal contract satisfy it, or does \
    § 44.031(e) give (l) priority over Gov't Code § 791.025(c)?"
  assumed := "Yes, by Gov't Code § 791.025(c)."

theorem busByInterlocal_settled : Settled busByInterlocal := sorry

/-- `Purchasing.g_noticeTimely`. -/
def noticeWeeks : OpenQuestion where
  sections := [(.ED, "44.031")]
  question := "What publications satisfy 'once a week for at least two weeks before the deadline' \
    in § 44.031(g)?"
  assumed := "One at least 14 days before the deadline and another 7 to 13 days after it."

theorem noticeWeeks_settled : Settled noticeWeeks := sorry

/-- `Officers.a_namedPurpose`. -/
def localLawOnCampus : OpenQuestion where
  sections := [(.ED, "51.212")]
  question := "§ 51.212(a)(1) names enforcement of 'state law' on campus and (a)(2) 'state and \
    local law' at other locations. Is enforcing a municipal ordinance on campus within the \
    purpose for which the officers are commissioned?"
  assumed := "It is not among the named purposes (`Officers.a_namedPurpose`); § 51.212(b) vests \
    the officer's powers without regard to it."

theorem localLawOnCampus_settled : Settled localLawOnCampus := sorry

/-- `Officers.b1_vested`. -/
def onPropertyCounty : OpenQuestion where
  sections := [(.ED, "51.212")]
  question := "Does the proviso of § 51.212(b)(1), 'within a county in which the institution has \
    land', also limit an officer on property under the institution's control?"
  assumed := "No: it limits only the assigned-duties branch."

theorem onPropertyCounty_settled : Settled onPropertyCounty := sorry

/-- `Officers.c_qualified`. -/
def largerBond : OpenQuestion where
  sections := [(.ED, "51.212")]
  question := "§ 51.212(c) asks for a bond 'in the sum of $1,000'. Does a bond for a larger sum \
    satisfy it?"
  assumed := "Yes: $1,000 is the least sum."

theorem largerBond_settled : Settled largerBond := sorry

end CaseLaw

end TxLaw.Rules.ED.ProcurementTrusteesAndImmunity
