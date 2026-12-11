import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 41: free passage on the county toll roads (Sections 3.1–3.3)

The free-passage policy of the Harris County Toll Road Authority (HCTRA)
(Order of 4-22-2008, § 3, as amended 9-29-2009 and 6-8-2021), written from the
text in `data/derived/harris/text.jsonl`:

1. **Types** – vehicle classes, persons, emergencies, officials.
2. **The text, clause by clause** – which vehicles pass free (§ 3.1), which
   individuals pass free or are reimbursed (§ 3.2), and who may open the toll
   roads in which circumstances (§ 3.3).
3. **Statements and proofs**.

**Placement.** In the code these sections follow an empty heading "PART 1
STANDARD SIGN REGULATION", inside Subchapter 41F (toll road signs), and there
are no §§ 1–2 of this policy in the data. The sections are read on their own.

**Units.** Times of day in minutes after midnight; durations in hours or days
as named.

Findings stated as theorems: § 3.1 makes a linked toll tag a condition of free
passage for the special license plates and in the next sentence says the plate
"is not required to be linked" (`plate_tag_conflict`); § 3.2 gives some HCTRA
employees free passage and also a reimbursement for the same toll
(`free_and_reimbursed`); § 3.3 requires Commissioners Court where there is
time to convene but authorizes the County Judge for any large-scale evacuation,
so a foreseen evacuation falls under both (`foreseen_evacuation_overlap`); the
45-day test period is only something the Executive Director "should" extend
through the Court (`test_period_soft_limit`). § 3.2 cites Auditor's Procedure
"1.1-2" three times and "I.1-2" once.

Not modelled: the bond indentures § 3.3 mentions, TranStar coordination, and
the "greatest extent practicable" qualification for military vehicles beyond a
flag. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.RoadsTollFreePassage

open TxLaw.Rules

/-! ## 1. Types -/

/-- A funeral procession's facts (§ 3.1). -/
structure Procession where
  /-- HCTRA's Executive Director determined routing onto the toll roads is in
  the interest of public safety. -/
  edDetermination : Bool
  /-- Hours of advance notice given to HCTRA. -/
  noticeHours : Nat
  /-- Escorted by commissioned peace officers. -/
  peaceOfficerEscort : Bool
  /-- A weekday (Monday–Friday) at entry and exit. -/
  weekday : Bool
  /-- Entry and exit times, minutes after midnight. -/
  entryMin : Nat
  exitMin : Nat
  deriving DecidableEq, Repr

/-- Special license plates (§ 3.1). -/
inductive Plate where
  | disabledVeteran | purpleHeart | medalOfHonor | legionOfValor | other
  deriving DecidableEq, Repr

/-- The vehicle classes of § 3.1. -/
inductive Vehicle where
  /-- Marked police, fire department vehicles and ambulances. -/
  | markedPoliceFireAmbulance
  /-- Authorized emergency vehicles under Transp. Code § 541.201. -/
  | authorizedEmergency
  /-- Designated by DPS as an emergency vehicle during a governor-declared
  disaster (Transp. Code § 546.006). -/
  | dpsDisaster (declaredDisaster : Bool)
  /-- Military vehicles and convoys (this state, another state, the United
  States), including unmarked ones in emergency operations or training. -/
  | military (clearlyIdentifiable tagged : Bool)
  | funeral (p : Procession)
  /-- Head-of-state / dignitary motorcade; escorted by the Secret Service, DPS
  or the responsible law enforcement agency. -/
  | dignitary (properEscort : Bool)
  /-- Harris County owned or leased vehicle. -/
  | county (onCountyBusiness : Bool)
  /-- METRO public transit vehicle. -/
  | metro (inService revenueVehicle vanpool ezTagOnMetroAccount deptHeadApproved : Bool)
  | specialPlate (plate : Plate) (tagLinked registered : Bool)
  | other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 3.1 Vehicles -/

/-- § 3.1 funeral processions: the weekday peak hours are 6:00–9:00 a.m.
(360–540) and 4:00–7:00 p.m. (960–1140). Whether the end minutes are inside is
not said; they are taken as inside. -/
def peak (weekday : Bool) (m : Nat) : Bool :=
  weekday && ((360 ≤ m && m ≤ 540) || (960 ≤ m && m ≤ 1140))

/-- § 3.1: the four funeral conditions — Executive Director's determination,
24 hours' notice, peace officer escort, entering and exiting outside peak. -/
def funeralFree (p : Procession) : Bool :=
  p.edDetermination && 24 ≤ p.noticeHours && p.peaceOfficerEscort &&
    !peak p.weekday p.entryMin && !peak p.weekday p.exitMin

/-- § 3.1, first sentence of the plate paragraph: free passage "if the vehicle
has an electronic toll tag linked to the qualifying license plate and the
vehicles are registered with HCTRA". -/
def plateFree (pl : Plate) (tagLinked registered : Bool) : Bool :=
  pl != .other && tagLinked && registered

/-- § 3.1, second sentence: "a qualified license plate is not required to be
linked to an electronic toll tag". -/
def plateLinkRequired : Bool := false

/-- § 3.1: is passage free? -/
def freePassage : Vehicle → Bool
  | .markedPoliceFireAmbulance | .authorizedEmergency => true
  | .dpsDisaster d => d
  | .military _ _ => true
  | .funeral p => funeralFree p
  | .dignitary e => e
  | .county b => b
  | .metro s r v t a => s && r && !v && t && a
  | .specialPlate pl t r => plateFree pl t r
  | .other => false

/-- § 3.1: an untagged military vehicle not clearly identifiable returns the
invoice with a Toll Declaration Form; an identifiable one may use the
electronic lanes with a transponder. -/
def militaryMustDeclare (clearlyIdentifiable tagged : Bool) : Bool := !clearlyIdentifiable && !tagged

/-- § 3.1: a County employee with a take-home vehicle reimburses HCTRA for
tolls when not on County business (commuting and de minimis personal use
included), unless the vehicle is an authorized emergency vehicle. -/
def employeeReimbursesHCTRA (takeHome onCountyBusiness authorizedEmergency : Bool) : Bool :=
  takeHome && !onCountyBusiness && !authorizedEmergency

/-! ### § 3.2 Individuals -/

/-- HCTRA duty stations named in § 3.2. -/
inductive Station where
  | hardySouth | samHoustonNorth | samHoustonSouth | tollBridge | samHoustonEast | other
  deriving DecidableEq, Repr

/-- § 3.2: the three duty stations where employees pass free. -/
def freeDutyStations : List Station := [.hardySouth, .samHoustonNorth, .samHoustonSouth]

/-- § 3.2 individuals. -/
inductive Person where
  /-- Active federal or state military member. -/
  | militaryMember (tagged : Bool)
  /-- HCTRA employee going to or from a duty station. -/
  | hctraCommute (s : Station) (bridgeMostPractical : Bool)
  /-- HCTRA employee on HCTRA business in a private vehicle. -/
  | hctraBusinessPrivateVehicle
  /-- Any Harris County employee on County business. -/
  | countyEmployeeOnBusiness
  deriving DecidableEq, Repr

/-- § 3.2: free passage. -/
def personFree : Person → Bool
  | .militaryMember _ => true
  | .hctraCommute s _ => freeDutyStations.contains s
  | _ => false

/-- § 3.2: may the person obtain a reimbursement through Auditor's Accounting
Procedure 1.1-2 (Mileage Reimbursement)? -/
def reimbursable : Person → Bool
  | .militaryMember _ => false
  | .hctraCommute s bridge =>
      freeDutyStations.contains s ||
      ((s == .tollBridge || s == .samHoustonEast) && bridge)
  | .hctraBusinessPrivateVehicle | .countyEmployeeOnBusiness => true

/-- § 3.2: an untagged military member returns invoices with a Toll Declaration Form. -/
def memberMustDeclare (tagged : Bool) : Bool := !tagged

/-! ### § 3.3 Circumstances -/

/-- Who may authorize free passage (§ 3.3). -/
inductive Authority where
  | commissionersCourt | countyJudge | incidentOfficer | executiveDirector
  deriving DecidableEq, Repr

/-- The circumstances of § 3.3. -/
inductive Circumstance where
  /-- A large-scale emergency or calamity requiring immediate evacuation or
  relocation of large numbers of people. -/
  | largeScale
  /-- A localized emergency (refinery explosion, gas leak, spill, flooding,
  accident, lane closure ...) substantially threatening safety and mobility. -/
  | localized
  /-- Construction or maintenance closures expected to substantially affect
  traffic or threaten safety. -/
  | closure
  /-- Testing toll collection on a newly opened road or segment. -/
  | newRoadTest
  deriving DecidableEq, Repr

/-- § 3.3 first paragraph: where sufficient notice of an impending
catastrophic event lets Commissioners Court convene, authority "must be
obtained from Commissioners Court". -/
def courtRequired (timeToConvene : Bool) : Bool := timeToConvene

/-- § 3.3: who the text authorizes for each circumstance, ignoring the
first-paragraph rule. A designee of the Executive Director counts for closures.
For localized emergencies the County Judge and Executive Director act by
extending the officer's first hour (`localizedOk`). -/
def authorized : Circumstance → Authority → Bool
  | .largeScale, .countyJudge => true
  | .localized, .incidentOfficer => true
  | .localized, .countyJudge | .localized, .executiveDirector => true
  | .closure, .executiveDirector => true
  | .newRoadTest, .executiveDirector => true
  | _, .commissionersCourt => true
  | _, _ => false

/-- § 3.3 localized emergencies: the on-site Incident Management certified
peace officer may open the road "for a period of no more than one hour";
beyond that the County Judge or HCTRA's Executive Director must approve. -/
def localizedOk (hours : Nat) (extensionApproved : Bool) : Bool :=
  hours ≤ 1 || extensionApproved

/-- § 3.3 new roads: "If the test period needs to exceed 45 days, HCTRA's
Executive Director should obtain authorization from Commissioners Court". The
word is "should", so the model records it as advisory: returns whether the
recommendation is engaged, not whether free passage is lawful. -/
def courtAuthorizationAdvised (testDays : Nat) : Bool := 45 < testDays

/-- Lawfulness of a test period under § 3.3 as written: the Executive Director
"may designate a time period", with no hard cap. -/
def testPeriodLawful (_testDays : Nat) : Bool := true

/-! ## 3. Statements and proofs -/

/-- The county provisions this block encodes. -/
def countyCites : List (Nat × String) :=
  [(41, "Section_3.1_Vehicles"), (41, "Section_3.2_Individuals"), (41, "Section_3.3_Circumstances")]

#guard countyCitesExist countyCites

/-- State law the text relies on. -/
def cites : List (Code × String) := [(.TN, "541.201"), (.TN, "546.006"), (.TN, "362.901")]

#guard citesExist cites

/-- **The plate paragraph contradicts itself.** A Purple Heart plate vehicle
registered with HCTRA but with no linked tag fails the first sentence's
condition, while the second says no link is required. -/
theorem plate_tag_conflict :
    plateFree .purpleHeart false true = false ∧ plateLinkRequired = false := by decide

/-- **Free and reimbursed.** An HCTRA employee commuting to Hardy South passes
free and may also obtain a reimbursement for "the incurred toll". -/
theorem free_and_reimbursed :
    personFree (.hctraCommute .hardySouth false) = true ∧
    reimbursable (.hctraCommute .hardySouth false) = true := by decide

/-- Toll Bridge and Sam Houston East employees are reimbursed, not free, and
only when the bridge is their most practical route. -/
theorem bridge_reimbursed_not_free :
    personFree (.hctraCommute .tollBridge true) = false ∧
    reimbursable (.hctraCommute .tollBridge true) = true ∧
    reimbursable (.hctraCommute .tollBridge false) = false := by decide

/-- **A foreseen evacuation is under two rules.** With time to convene, the
first paragraph requires the Court; the second authorizes the County Judge for
every large-scale evacuation, foreseen or not. -/
theorem foreseen_evacuation_overlap :
    courtRequired true = true ∧ authorized .largeScale .countyJudge = true := by decide

/-- Commissioners Court may authorize free passage in every circumstance. -/
theorem court_always (c : Circumstance) : authorized c .commissionersCourt = true := by
  cases c <;> rfl

/-- The incident officer alone never covers more than an hour. -/
theorem officer_one_hour (h : Nat) (hh : localizedOk h false = true) : h ≤ 1 := by
  simp [localizedOk] at hh; exact hh

/-- **The 45-day test limit binds nothing.** A 90-day test without Court
authorization engages the "should" yet remains lawful as written. -/
theorem test_period_soft_limit : courtAuthorizationAdvised 90 = true ∧ testPeriodLawful 90 = true := by
  decide

/-- METRO vanpools never pass free. -/
theorem vanpool_pays (s r t a : Bool) : freePassage (.metro s r true t a) = false := by
  cases s <;> cases r <;> cases t <;> cases a <;> rfl

/-- A County vehicle off County business pays; on it, it is free. -/
example : freePassage (.county false) = false ∧ freePassage (.county true) = true := by decide

/-- Funeral: a 10:00 a.m. weekday procession with 24 hours' notice passes; one
entering at 8:30 a.m., or with 23 hours' notice, does not; any time on a weekend. -/
example :
    funeralFree ⟨true, 24, true, true, 600, 660⟩ = true ∧
    funeralFree ⟨true, 24, true, true, 510, 660⟩ = false ∧
    funeralFree ⟨true, 23, true, true, 600, 660⟩ = false ∧
    funeralFree ⟨true, 24, true, false, 480, 1020⟩ = true := by decide

/-- A procession that enters at 3:30 p.m. but exits at 4:15 p.m. is not free. -/
example : funeralFree ⟨true, 48, true, true, 930, 975⟩ = false := by decide

/-- A take-home County employee commuting reimburses HCTRA, unless driving an
authorized emergency vehicle. -/
example : employeeReimbursesHCTRA true false false = true ∧
    employeeReimbursesHCTRA true false true = false := by decide

end TxLaw.Harris.Rules.RoadsTollFreePassage
