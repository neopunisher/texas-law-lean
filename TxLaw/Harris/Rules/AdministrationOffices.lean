import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 2: the Office of County Administration and the departments around it

The eight provisions of chapter 2 adopted by the Order of 8-10-2021 that set up
the Office of County Administration (OCA) and move functions out of the former
Budget Management Department (BMD): Office of Sustainability, Office of Boards
and Commissions, Agenda, Strategic Initiatives, Policy and Planning, Human
Resources and Risk Management, Office of Management and Budget and Universal
Services Department. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – organizational units, positions, functions.
2. **The text, clause by clause** – where each unit sits and to whom it
   reports, what moved out of BMD, each unit's duties, staffing numbers, and
   who counts as a Department Head.
3. **Statements and proofs** – every unit answers, directly or through OCA, to
   the County Administrator; BMD is fully dissolved; the duties line up with
   the agenda rules of Subchapter 2B (`TxLaw.Harris.Rules.AdministrationCourt`).

Most of these provisions are written as recommendations ("We recommend that
...") of a report adopted by the order; they are read here as the order adopted
them, i.e. as the structure in force.

Findings stated as theorems rather than settled silently:
* Policy and Planning refers to an "Organizational Chart - Office of County
  Administration" that is not in the data; the reporting lines here are only
  those the text states, and several OCA units (Sustainability, Boards and
  Commissions, Agenda) have no stated line below OCA
  (`units_without_stated_supervisor`).
* Office of Sustainability: "As approved on July 20, 2021", while the order
  cited is of 8-10-2021; the two dates differ (`sustainability_dates_differ`).
* Strategic Initiatives transfers a named BMD employee's position and retitles
  it Managing Director of Strategic Initiatives; the rule is about the
  position, and it is modelled that way.
* The Department Head clause covers the County Administrator, Deputy County
  Administrators and Managing Directors only; the heads of HRRM, OMB and
  Universal Services, who report straight to the County Administrator, are not
  named by it (`direct_reports_not_named_heads`).
* Sec IV.B of Subchapter 2B has OCA assess alignment "with the Strategic Plan",
  which the Managing Director for Policy and Planning is to develop; until it
  exists that assessment has nothing to measure against
  (`strategic_review_depends_on_plan`).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.AdministrationOffices

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Organizational units named in the provisions. -/
inductive OrgUnit where
  | countyAdministrator
  | oca
  | sustainability
  | boardsAndCommissions
  | agenda
  | strategicInitiatives
  | projectManagementOffice
  | policyAndPlanning
  | analystsOffice
  | intergovernmentalGlobalAffairs
  | hrrm
  | omb
  | universalServices
  /-- The former Budget Management Department. -/
  | bmd
  deriving DecidableEq, Repr

/-- Positions the provisions name. -/
inductive Position where
  | countyAdministrator
  | deputyCountyAdministrator
  | managingDirectorStrategicInitiatives
  | managingDirectorPolicyPlanning
  /-- The added position under the MD, Strategic Initiatives. -/
  | operationalImprovement
  | sustainabilityLead
  | hrrmHead | ombHead | universalServicesHead
  deriving DecidableEq, Repr

/-- Functions and duties the provisions assign. -/
inductive Function where
  /-- Sustainability: benchmark internal emissions. -/
  | benchmarkEmissions
  /-- Sustainability: set targets. -/
  | setEmissionTargets
  /-- Sustainability: launch preparation of a Climate Justice and Action Plan. -/
  | climateJusticePlan
  /-- Boards and Commissions: track and source candidates for boards and
  agencies whose members Commissioners Court appoints. -/
  | sourceBoardCandidates
  /-- Agenda: manage the Commissioners Court agenda. -/
  | manageAgenda
  /-- Strategic Initiatives: lead cross-cutting strategic initiatives. -/
  | leadStrategicInitiatives
  /-- PMO: ARPA (American Rescue Plan Act) funding projects. -/
  | arpaProjects
  /-- Operational improvement of business processes (purchasing, contracting, payment timing). -/
  | operationalImprovement
  /-- Policy and Planning: oversee the Analyst's Office and IGA. -/
  | overseeAnalystsAndIGA
  /-- Policy and Planning: develop an overall strategic plan for the County. -/
  | strategicPlan
  /-- Analyst's Office: policy reports requested by Commissioners Court. -/
  | policyReports
  /-- Analyst's Office: briefing materials and legislative research for IGA. -/
  | supportIGA
  /-- OMB's core disciplines. -/
  | budgeting | capitalPlanning | finance | performanceData
  /-- HRRM: workforce and talent. -/
  | humanResources
  /-- Universal Services: technical support to all departments. -/
  | technicalSupport
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Where each unit sits / to whom it reports after the order. `none` for the
County Administrator (the top) and for BMD (no longer exists). -/
def reportsTo : OrgUnit → Option OrgUnit
  /- Office of Sustainability: "located within the Office of County Administration". -/
  | .sustainability => some .oca
  /- Office of Boards and Commissions: "moved from the Budget Management Department to the Office of County Administration". -/
  | .boardsAndCommissions => some .oca
  /- Agenda: management of the agenda, "along with the associated staff", moved to OCA. -/
  | .agenda => some .oca
  /- Strategic Initiatives: "leadership should come from the Office of County Administration"; the MD's position moves to OCA. -/
  | .strategicInitiatives => some .oca
  /- Strategic Initiatives: "This includes the Project Management Office (PMO)". -/
  | .projectManagementOffice => some .strategicInitiatives
  /- Policy and Planning: a Managing Director within OCA (Department Head clause). -/
  | .policyAndPlanning => some .oca
  /- Policy and Planning: the MD "oversee[s] and manage[s] the Commissioners Court Analyst's Office and Intergovernmental and Global Affairs". -/
  | .analystsOffice => some .policyAndPlanning
  | .intergovernmentalGlobalAffairs => some .policyAndPlanning
  /- HRRM: "its own department ... should report directly to the County Administrator". -/
  | .hrrm => some .countyAdministrator
  /- OMB: "report directly to the County Administrator". -/
  | .omb => some .countyAdministrator
  /- Universal Services: "report directly to the County Administrator". -/
  | .universalServices => some .countyAdministrator
  /- OCA is the County Administrator's office. -/
  | .oca => some .countyAdministrator
  | .countyAdministrator => none
  | .bmd => none

/-- Where each unit sat before the order (for the "moved from BMD" clauses). -/
def formerlyIn : OrgUnit → Option OrgUnit
  | .boardsAndCommissions => some .bmd
  | .agenda => some .bmd
  | .hrrm => some .bmd
  /- Strategic Initiatives: "the Budget Management Department has historically managed"; the position moves "from BMD". -/
  | .strategicInitiatives => some .bmd
  /- OMB: "a simplified Budget Management Department ... be renamed". -/
  | .omb => some .bmd
  | _ => none

/-- Who carries each function. -/
def carries : Function → OrgUnit
  | .benchmarkEmissions | .setEmissionTargets | .climateJusticePlan => .sustainability
  | .sourceBoardCandidates => .boardsAndCommissions
  | .manageAgenda => .agenda
  | .leadStrategicInitiatives | .operationalImprovement => .strategicInitiatives
  | .arpaProjects => .projectManagementOffice
  | .overseeAnalystsAndIGA | .strategicPlan => .policyAndPlanning
  | .policyReports | .supportIGA => .analystsOffice
  | .budgeting | .capitalPlanning | .finance | .performanceData => .omb
  | .humanResources => .hrrm
  | .technicalSupport => .universalServices

/-- Strategic Initiatives: "the future Office of Management and Budget and the
Human Resources & Risk Management department should remain involved". -/
def strategicInitiativesParticipants : List OrgUnit := [.oca, .omb, .hrrm]

/-- Office of Sustainability: a "matrix" department that "will bring together
staff from different departments and Commissioner Precincts" rather than build
a large staff. -/
def sustainabilityIsMatrix : Bool := true

/-- Office of Sustainability: "Initially, the Office of Sustainability will
have a single staff member". -/
def sustainabilityInitialStaff : Nat := 1

/-- Strategic Initiatives: the MD (one transferred position) plus "one
position under the MD". -/
def strategicInitiativesPositions : List Position :=
  [.managingDirectorStrategicInitiatives, .operationalImprovement]

/-- The unit each named position sits in. -/
def positionUnit : Position → OrgUnit
  | .countyAdministrator | .deputyCountyAdministrator => .oca
  | .managingDirectorStrategicInitiatives | .operationalImprovement => .strategicInitiatives
  | .managingDirectorPolicyPlanning => .policyAndPlanning
  | .sustainabilityLead => .sustainability
  | .hrrmHead => .hrrm
  | .ombHead => .omb
  | .universalServicesHead => .universalServices

/-- Policy and Planning: "The County Administrator, Deputy County
Administrators, and Managing Directors will be considered Department Heads for
the purposes of Harris County Personnel Policies & Procedures." -/
def isDepartmentHeadForPersonnel : Position → Bool
  | .countyAdministrator | .deputyCountyAdministrator
  | .managingDirectorStrategicInitiatives | .managingDirectorPolicyPlanning => true
  | _ => false

/-- The chain of command from a unit up, with fuel to keep it total. -/
def chain : Nat → OrgUnit → List OrgUnit
  | 0, _ => []
  | n + 1, u => match reportsTo u with
    | none => [u]
    | some v => u :: chain n v

/-- Does a unit answer, ultimately, to the County Administrator? -/
def answersToAdministrator (u : OrgUnit) : Bool :=
  (chain 6 u).contains .countyAdministrator

/-- Units that the text places in OCA but gives no line below OCA. -/
def directlyUnderOCA : List OrgUnit :=
  [.sustainability, .boardsAndCommissions, .agenda, .strategicInitiatives, .policyAndPlanning].filter
    fun u => reportsTo u == some .oca

/-- Sustainability's two dates, `yyyymmdd`. -/
def sustainabilityApproved : Nat := 20210720
def sustainabilityOrder : Nat := 20210810

/-! ## 3. Statements and proofs -/

/-- All units that still exist answer to the County Administrator. -/
theorem all_answer_to_administrator (u : OrgUnit) (h : u ≠ .bmd) : answersToAdministrator u = true := by
  cases u <;> first | exact absurd rfl h | decide

/-- HRRM, OMB and Universal Services report directly, not through OCA. -/
theorem direct_reports :
    reportsTo .hrrm = some .countyAdministrator ∧ reportsTo .omb = some .countyAdministrator
    ∧ reportsTo .universalServices = some .countyAdministrator := ⟨rfl, rfl, rfl⟩

/-- **BMD is dissolved.** Nothing reports to BMD, and every unit that was in
BMD is now somewhere else. -/
theorem bmd_dissolved (u : OrgUnit) : reportsTo u ≠ some .bmd := by
  cases u <;> decide

theorem former_bmd_units_relocated (u : OrgUnit) (h : formerlyIn u = some .bmd) :
    ∃ v, reportsTo u = some v ∧ v ≠ .bmd := by
  cases u <;> simp [formerlyIn] at h <;> exact ⟨_, rfl, by decide⟩

/-- OMB is BMD without the agenda and HRRM functions: neither is carried by OMB. -/
theorem omb_has_no_agenda_or_hr : carries .manageAgenda ≠ .omb ∧ carries .humanResources ≠ .omb := by
  decide

/-- The agenda now sits in OCA, which matches Sec VII.E–F of the Court's rules
(the Agenda Director and Coordinator are OCA employees). -/
theorem agenda_in_oca : reportsTo (carries .manageAgenda) = some .oca := rfl

/-- The Analyst's Office sits two levels under OCA, through Policy and Planning. -/
theorem analysts_chain : chain 6 .analystsOffice = [.analystsOffice, .policyAndPlanning, .oca, .countyAdministrator] := by
  decide

/-- **No stated line below OCA** for five units: the organizational chart the
text refers to is not in the data. -/
theorem units_without_stated_supervisor : directlyUnderOCA.length = 5 := by decide

/-- **Department heads.** The heads of the three units reporting directly to
the County Administrator are not named Department Heads by this clause. -/
theorem direct_reports_not_named_heads :
    isDepartmentHeadForPersonnel .hrrmHead = false ∧ isDepartmentHeadForPersonnel .ombHead = false
    ∧ isDepartmentHeadForPersonnel .universalServicesHead = false := by decide

/-- Every Department Head the clause names sits in OCA or one of its units. -/
theorem named_heads_in_oca (p : Position) (h : isDepartmentHeadForPersonnel p = true) :
    reportsTo (positionUnit p) = some .countyAdministrator ∨ reportsTo (positionUnit p) = some .oca := by
  cases p <;> simp [isDepartmentHeadForPersonnel] at h <;> decide

/-- Strategic Initiatives starts with two positions; Sustainability with one. -/
theorem staffing_numbers :
    strategicInitiativesPositions.length = 2 ∧ sustainabilityInitialStaff = 1 := ⟨rfl, rfl⟩

/-- **Strategic plan.** The plan OCA's agenda review (Sec IV.B) measures
against is the Policy and Planning MD's duty to develop; the review and the plan
are both in OCA. -/
theorem strategic_review_depends_on_plan :
    carries .strategicPlan = .policyAndPlanning ∧ reportsTo .policyAndPlanning = some .oca := ⟨rfl, rfl⟩

/-- OMB and HRRM stay involved in strategic initiatives, but leadership is OCA's. -/
theorem strategic_initiatives_led_by_oca :
    reportsTo .strategicInitiatives = some .oca ∧ .omb ∈ strategicInitiativesParticipants
    ∧ .hrrm ∈ strategicInitiativesParticipants := by decide

/-- **Two dates.** Sustainability was "approved on July 20, 2021", the order is of August 10. -/
theorem sustainability_dates_differ : sustainabilityApproved ≠ sustainabilityOrder := by decide

/-- Each function is carried by exactly one unit, and none by BMD. -/
theorem no_function_in_bmd (f : Function) : carries f ≠ .bmd := by cases f <;> decide

/-! ### Worked cases -/

-- Universal Services' chain: straight to the County Administrator.
example : chain 6 .universalServices = [.universalServices, .countyAdministrator] := by decide
-- The PMO answers to the County Administrator through Strategic Initiatives and OCA.
example : chain 6 .projectManagementOffice
    = [.projectManagementOffice, .strategicInitiatives, .oca, .countyAdministrator] := by decide
-- A Managing Director is a Department Head for personnel purposes.
example : isDepartmentHeadForPersonnel .managingDirectorPolicyPlanning = true := rfl

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(2, "Office_Of_Sustainability"),
   (2, "Office_Of_Boards_And_Commissions"),
   (2, "Agenda"),
   (2, "Strategic_Initiatives"),
   (2, "Policy_And_Planning"),
   (2, "Human_Resources_And_Risk_Management"),
   (2, "Office_Of_Management_And_Budget"),
   (2, "Universal_Services_Department")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.AdministrationOffices
