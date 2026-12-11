import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 13, Subchapter 13A: suspension of county operations

The *County Government Operations Status and Designation of Personnel Guide*
(Order of 1-20-2016): who may close the county or a department or delay its
schedule in severe weather or another emergency, who must tell whom, and what
each designated employee is expected to do. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – operating status, the incident, the employee's designation.
2. **The text, clause by clause** – scope (Scope), the two statuses (Terms and
   Definitions), who may order a closure or delay (Government Closure or
   Delay), notification (Notification of Office Closure or Delayed Schedule),
   and team designations (Designation of Personnel).
3. **Statements and proofs**, including where the guide is silent.

Findings stated as theorems rather than settled silently:
* The County Judge's power is tied to "a declaration of a local state of
  disaster"; under GV § 418.108(b) such a declaration lapses after seven days
  without Commissioners Court's consent, and with it the Judge's footing for a
  county-wide closure (`judge_closure_lapses_with_declaration`).
* The RED TEAM duty to report is stated only for a "temporary closure ...
  issued for Harris County"; for a Delayed Schedule, or a closure of the
  employee's own department, the guide says nothing (`red_team_silent_on_delay`).
* The notification duty covers only site-specific or localized closures
  ordered by a Department/Agency Head; a county-wide closure ordered by the
  County Judge carries no stated notification duty (`no_notice_duty_for_county_closure`).
  Notifying the County Judge, the Commissioners and the Joint Operations
  Center is only "recommended" even then.
* The RED/WHITE/BLUE designations are given "(for example)"; a department may
  classify its staff otherwise, and then the team duties say nothing
  (`teams_are_optional`).
* A RED TEAM employee "is expected to report ... even when a 'temporary
  closure' has been issued", while every employee "should exercise discretion
  to ensure their personal safety", and the Scope makes safety the "first
  priority"; the guide does not say which yields (`red_team_vs_safety`).
* The guide "does not supersede existing Harris County Personnel
  Regulations" (`personnel_regulations_prevail`).

Not modelled: the content of department continuity of operations plans (COOP)
and of department inclement-weather procedures, which the guide leaves to each
department. The Purpose section is recorded as narrative in
`data/harris/coverage/C13.csv`. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.EmergencyOperations

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Terms and Definitions: the operating status. -/
inductive Status where
  /-- "Harris County is open and normal operating procedures are in effect." -/
  | normal
  /-- "closed and normal operations suspended until further notice". -/
  | temporaryClosure
  /-- "will open and resume normal operations on a delayed timeframe". -/
  | delayedSchedule
  deriving DecidableEq, Repr

/-- Who ordered a closure or delay, and for what area. -/
inductive Scope where
  /-- For Harris County as a whole, by the County Judge. -/
  | countywide
  /-- For one department or facility, by its Head. -/
  | department
  deriving DecidableEq, Repr

/-- The facts behind an order. -/
structure Incident where
  /-- A state of emergency affecting Harris County. -/
  stateOfEmergency : Bool := false
  /-- A disaster affecting Harris County. -/
  disaster : Bool := false
  /-- A local state of disaster is declared and in effect (GV § 418.108). -/
  localDisasterDeclared : Bool := false
  /-- Days since the declaration. -/
  daysSinceDeclaration : Nat := 0
  /-- Commissioners Court consented to continue the declaration (GV § 418.108(b)). -/
  courtConsentedToContinue : Bool := false
  /-- A site specific or localized incident: "limited area weather conditions,
  power outage, hazardous material odor or spill, water line break, or loss of
  climate control to name a few". -/
  siteSpecific : Bool := false
  deriving DecidableEq, Repr

/-- Who gives an order. -/
inductive Issuer where
  | countyJudge
  /-- A Department/Agency Head "(or their designee)". -/
  | departmentHead
  | other
  deriving DecidableEq, Repr

/-- Designation of Personnel: the example teams; `unclassified` for an
employee the department has classified some other way or not at all. -/
inductive Team where
  | red | white | blue | unclassified
  deriving DecidableEq, Repr

/-- What an employee is expected to do. -/
inductive Expected where
  /-- "report to work according to normal work hours". -/
  | normalHours
  /-- "arrive according to the schedule established by their department/agency". -/
  | departmentSchedule
  /-- Report to the appropriate work location despite the closure. -/
  | report
  /-- Check with the supervisor before going to a work location. -/
  | checkBeforeGoing
  /-- Remain at home; check with the supervisor for a duty assignment. -/
  | stayHomeAndCheck
  /-- Report as scheduled or as requested by the Department Head. -/
  | reportAsRequested
  /-- The guide does not say. -/
  | unstated
  deriving DecidableEq, Repr

/-- An employee during an order. -/
structure Employee where
  team : Team := .unclassified
  /-- The employee's role "is critical to emergency operations/response" or the
  employee is otherwise "required" by the Department Head. -/
  critical : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Scope: "This guide applies to all Harris County employees." -/
def guideApplies (_isCountyEmployee : Bool) : Bool := _isCountyEmployee

/-- Scope: "This guide does not supersede existing Harris County Personnel
Regulations." Where the two conflict, the Personnel Regulations rule; the
regulations' answer is a parameter. -/
def governingAnswer {α : Type} (personnelRegulation : Option α) (guide : α) : α :=
  personnelRegulation.getD guide

/-- GV § 418.108(b): a local disaster declaration "may not be continued or
renewed for a period of more than seven days except with the consent of the
governing body". -/
def declarationDays : Nat := 7

def declarationInForce (i : Incident) : Bool :=
  i.localDisasterDeclared && (i.daysSinceDeclaration ≤ declarationDays || i.courtConsentedToContinue)

/-- Government Closure or Delay: "Due to a state of emergency, and/or a
disaster affecting Harris County, in conjunction with a declaration of a local
state of disaster the Harris County Judge may order a 'Temporary Closure' or
'Delayed Schedule' for Harris County." -/
def judgeMayOrder (i : Incident) : Bool :=
  (i.stateOfEmergency || i.disaster) && declarationInForce i

/-- Government Closure or Delay: a Department/Agency Head (or designee) may
order a closure or delay "for their department/facility" in "a site specific or
localized incident", with normal operations "to resume at a designated time". -/
def headMayOrder (i : Incident) (resumeTimeDesignated : Bool) : Bool :=
  i.siteSpecific && resumeTimeDesignated

/-- Who may order what. -/
def mayOrder (who : Issuer) (scope : Scope) (s : Status) (i : Incident) (resumeTimeDesignated : Bool) : Bool :=
  s != .normal &&
    match who, scope with
    | .countyJudge, .countywide => judgeMayOrder i
    | .departmentHead, .department => headMayOrder i resumeTimeDesignated
    | _, _ => false

/-- Notification: who must or should be told of a closure or delay. -/
structure Notice where
  employees : Bool
  public_ : Bool
  countyJudgeAndCommissioners : Bool := false
  /-- The Joint Operations Center of the Office of Homeland Security and Emergency Management. -/
  jointOperationsCenter : Bool := false
  deriving DecidableEq, Repr

/-- Notification: "Department/Agency Heads are responsible for communicating
with both their employees and the public in the event of a site specific or
localized incident necessitating a temporary closure or delayed schedule". The
required part; `none` where the guide imposes no duty. -/
def requiredNotice (scope : Scope) : Option (Notice → Bool) :=
  match scope with
  | .department => some fun n => n.employees && n.public_
  | .countywide => none

/-- Notification: "It is recommended that communication include notification
to the County Judge and Commissioners and (if mobilized) to the Joint
Operations Center". A recommendation, not a requirement. -/
def recommendedNotice (jocMobilized : Bool) (n : Notice) : Bool :=
  n.countyJudgeAndCommissioners && (!jocMobilized || n.jointOperationsCenter)

/-- Terms and Definitions with Government Closure or Delay and Designation of
Personnel: what an employee is expected to do. -/
def expected (status : Status) (scope : Scope) (e : Employee) : Expected :=
  match status with
  | .normal => .normalHours
  | _ =>
    if e.critical then .reportAsRequested
    else match e.team, status, scope with
      | .red, .temporaryClosure, .countywide => .report
      | .white, _, _ => .checkBeforeGoing
      | .blue, _, _ => .stayHomeAndCheck
      | _, .delayedSchedule, _ => .departmentSchedule
      | _, _, _ => .unstated

/-- Designation of Personnel: departments "should determine, in advance, the
work requirements of personnel" and outline designations in their continuity of
operations plans; heads (or designees) classify "based on the employee's duties
as it relates to the Department/Agency's essential functions". -/
structure DepartmentPlan where
  designationsInAdvance : Bool
  inCOOP : Bool
  /-- Classified by duties relative to essential functions. -/
  byEssentialFunctions : Bool
  /-- "encouraged to plan in advance for in home work, training or professional development". -/
  plansHomeWork : Bool := false
  deriving DecidableEq, Repr

/-- The "should" items of Designation of Personnel (the encouragement to plan
home work is left out: it is only encouraged). -/
def planFollowsGuide (p : DepartmentPlan) : Bool :=
  p.designationsInAdvance && p.inCOOP && p.byEssentialFunctions

/-- Designation of Personnel: the teams are examples ("could, (for example),
be designated"); any classification by essential functions is allowed. -/
def classificationAllowed (_t : Team) : Bool := true

/-- Designation of Personnel: the role of each team with respect to essential functions. -/
def sustainsEssential : Team → Bool
  | .red => true
  | _ => false

def supportsEssential : Team → Bool
  | .white => true
  | .blue => true  -- "may be called upon at a later time to support essential functions"
  | _ => false

/-- Scope and Designation of Personnel: "Safety of employees remains first
priority"; "Employees should exercise discretion to ensure their personal
safety". Modelled as a standing permission to stay safe. -/
def mayStaySafe (_e : Employee) : Bool := true

/-! ## 3. Statements and proofs -/

/-- Without a local disaster declaration the County Judge cannot order a
county-wide closure under this guide, however bad the emergency. -/
theorem judge_needs_declaration (i : Incident) (h : i.localDisasterDeclared = false) :
    judgeMayOrder i = false := by
  simp [judgeMayOrder, declarationInForce, h]

/-- **Lapse.** On day 8 without Commissioners Court's consent the declaration
is no longer in force (GV § 418.108(b)), and the guide's ground for a
county-wide closure goes with it. -/
theorem judge_closure_lapses_with_declaration :
    judgeMayOrder { stateOfEmergency := true, localDisasterDeclared := true, daysSinceDeclaration := 7 } = true
    ∧ judgeMayOrder { stateOfEmergency := true, localDisasterDeclared := true, daysSinceDeclaration := 8 } = false
    ∧ judgeMayOrder { stateOfEmergency := true, localDisasterDeclared := true,
                      daysSinceDeclaration := 8, courtConsentedToContinue := true } = true := by decide

/-- A Department Head cannot close the county; the County Judge's power is only county-wide. -/
theorem head_cannot_close_county (s : Status) (i : Incident) (r : Bool) :
    mayOrder .departmentHead .countywide s i r = false := by
  simp [mayOrder]

/-- A Department Head's order needs a site-specific incident and a designated resumption time. -/
theorem head_order_needs_site_and_time (s : Status) (i : Incident) (r : Bool)
    (h : mayOrder .departmentHead .department s i r = true) : i.siteSpecific = true ∧ r = true := by
  simp [mayOrder, headMayOrder] at h
  exact ⟨h.2.1, h.2.2⟩

/-- No one "orders" normal operations under this guide. -/
theorem normal_not_ordered (w : Issuer) (sc : Scope) (i : Incident) (r : Bool) :
    mayOrder w sc .normal i r = false := by
  simp [mayOrder]

/-- **Notification gap.** A department closure requires telling employees and
the public; a county-wide closure carries no stated duty. -/
theorem no_notice_duty_for_county_closure :
    (requiredNotice .countywide).isNone = true ∧ (requiredNotice .department).isSome = true := by decide

/-- Telling only employees does not discharge the department duty. -/
theorem employees_alone_insufficient :
    (requiredNotice .department).map (· { employees := true, public_ := false }) = some false := by decide

/-- The recommendation is independent of the duty: a notice can meet the duty
without the recommendation. -/
theorem duty_without_recommendation :
    (requiredNotice .department).map (· { employees := true, public_ := true }) = some true
    ∧ recommendedNotice true { employees := true, public_ := true } = false := by decide

/-- **RED TEAM silent on delays.** A RED TEAM employee must report during a
county-wide temporary closure, but for a delayed schedule the guide falls back
on the department's schedule, and for a department closure it says nothing. -/
theorem red_team_silent_on_delay :
    expected .temporaryClosure .countywide { team := .red } = .report
    ∧ expected .delayedSchedule .countywide { team := .red } = .departmentSchedule
    ∧ expected .temporaryClosure .department { team := .red } = .unstated := by decide

/-- Critical or required employees report as requested, whatever their team. -/
theorem critical_reports (s : Status) (sc : Scope) (e : Employee) (hs : s ≠ .normal)
    (h : e.critical = true) : expected s sc e = .reportAsRequested := by
  cases s <;> simp_all [expected]

/-- WHITE and BLUE TEAM employees always check with a supervisor first. -/
theorem white_blue_check (s : Status) (sc : Scope) (hs : s ≠ .normal) :
    expected s sc { team := .white } = .checkBeforeGoing
    ∧ expected s sc { team := .blue } = .stayHomeAndCheck := by
  cases s <;> cases sc <;> simp_all [expected]

/-- In normal operations everyone works normal hours, whatever the designation. -/
theorem normal_hours (sc : Scope) (e : Employee) : expected .normal sc e = .normalHours := rfl

/-- **Teams are optional.** Any classification is allowed; an employee left
unclassified in a county-wide closure has no stated expectation. -/
theorem teams_are_optional :
    classificationAllowed .unclassified = true
    ∧ expected .temporaryClosure .countywide {} = .unstated := by decide

/-- **RED TEAM against safety.** A RED TEAM employee is expected to report in a
closure and is at the same time free to put personal safety first; the guide
does not rank the two. -/
theorem red_team_vs_safety :
    expected .temporaryClosure .countywide { team := .red } = .report ∧ mayStaySafe { team := .red } = true := by
  decide

/-- **Personnel Regulations prevail** wherever they give an answer. -/
theorem personnel_regulations_prevail {α : Type} (r g : α) : governingAnswer (some r) g = r := rfl

theorem guide_fills_gaps {α : Type} (g : α) : governingAnswer none g = g := rfl

/-- Only RED TEAM sustains essential functions; WHITE and BLUE support them. -/
theorem team_roles (t : Team) : sustainsEssential t = true → supportsEssential t = false := by
  cases t <;> decide

/-! ### Worked cases -/

-- Hurricane, disaster declared two days ago: the Judge may close the county.
example : mayOrder .countyJudge .countywide .temporaryClosure
    { disaster := true, localDisasterDeclared := true, daysSinceDeclaration := 2 } true = true := by decide
-- A water line break at one building: its Head may delay opening to 10 am (a designated time).
example : mayOrder .departmentHead .department .delayedSchedule { siteSpecific := true } true = true := by
  decide
-- The same Head without naming a resumption time: not within the guide.
example : mayOrder .departmentHead .department .delayedSchedule { siteSpecific := true } false = false := by
  decide
-- A department plan with designations in its COOP, made in advance by essential functions.
example : planFollowsGuide { designationsInAdvance := true, inCOOP := true, byEssentialFunctions := true }
    = true := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(13, "Scope"),
   (13, "Terms_And_Definitions"),
   (13, "Government_Closure_Or_Delay"),
   (13, "Notification_Of_Office_Closure_Or_Delayed_Schedule"),
   (13, "Designation_Of_Personnel")]

#guard countyCitesExist countyCites

/-- State law the guide rests on. -/
def cites : List (Code × String) := [(.GV, "418.108")]

#guard citesExist cites

end TxLaw.Harris.Rules.EmergencyOperations
