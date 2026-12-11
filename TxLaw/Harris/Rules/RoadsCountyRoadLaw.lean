import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 41, Subchapter 41A: the Harris County Road Law, §§ 1–24

The Harris County Road Law (Act of March 5, 1913, 33rd Leg., ch. 17, as
amended), as compiled in the county code. This file covers §§ 1 through 24:
who controls the roads, the Commissioners Court's rule-making power and its
special quorum (§ 2), the precinct road supervisor and his bond (§§ 5–6),
easements across roads (§ 7a), purchases and accounting (§§ 9–12), taking road
material (§ 13), the ditch-cleaning order (§ 14), road petitions (§ 15),
control in contested annexations (§ 16-A), the clerk, auditor and employees
(§§ 17–20), railway crossings (§ 21), the 120-foot width (§ 22), heavy loads
(§ 23) and the County Engineer (§ 24). §§ 28–33 are in
`TxLaw.Harris.Rules.RoadsCountyRoadLaw2`. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – the facts the sections ask about.
2. **The text, clause by clause** – each section its own definitions.
3. **Statements and proofs**, and worked examples.

Money is in cents, widths in feet, periods in days, and calendar dates as
`yyyymmdd` numbers.

Findings stated as theorems rather than settled silently:
* § 13 sends disputed values to "the next preceding section of this Act",
  which is § 12, repealed in 1947 (`sec13_points_to_repealed_section`). The
  repealing Act (quoted under §§ 11 and 12) sends eminent domain to the
  general statutes instead.
* § 14 gives the owner 60 days to "supply proper and sufficient drainage" and
  "within sixty days thereafter to commence the work" (120 days in all), but
  then lets the county step in if the owner fails "to commence work within
  sixty days from the day of such service" (`sec14_commence_deadlines_disagree`).
* § 6 asks for "two (2) or more good and sufficient sureties, who shall be
  either owners of ... real estate ... or be a surety company"; read literally,
  one surety company is not enough (`one_surety_company_is_not_enough`).
* § 2(f) speaks of commissioners absent from the "regular weekly meeting ...
  for as long as two days in succession"; a weekly meeting does not sit on
  successive days. The absence is modelled as a count of consecutive days.
  The fallback quorum (two commissioners and the Judge) is three of the five
  members, still a majority (`fallback_quorum_is_majority`), but the County
  Judge can never be dispensed with (`judge_always_required`).
* § 2(b) says "Fees collected under Subsection (a) (b)"; the provision has no
  labelled (a), and the doubled reference is read as the fees of the last
  item of (a). § 2(c) reads "the power from to add to": a slip in the text.
* § 1-A refers to a permit of the "Texas Natural Resource Conservation
  Commission", an agency since renamed; the permit is a plain flag here.

Not modelled: the content of the rules the Court may adopt under § 2 (they
are separate orders), the general laws on budgets and warrants that §§ 9, 19
and the repealing Act bring in, and contempt procedure under § 23.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.RoadsCountyRoadLaw

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The kinds of works § 1 places under the Court's control. -/
inductive Work where
  | road | bridge | drain | ditch | culvert | incidental
  deriving DecidableEq, Repr

/-- A work and how it came to be. -/
structure Facility where
  kind : Work
  /-- Laid out or constructed by Harris County, or under its direction. -/
  byOrUnderCounty : Bool
  deriving DecidableEq, Repr

/-- The wastes § 1-A names, plus anything else. -/
inductive Waste where
  | sewage | municipal | recreational | agricultural | industrial | other
  deriving DecidableEq, Repr

/-- Who maintains a road (§ 1-B). -/
inductive Maintainer where
  | county | state | city | otherPublic
  deriving DecidableEq, Repr

/-- The subjects § 2(a) lets the Court regulate. -/
inductive RuleSubject where
  /-- "the proper construction and maintenance of its roads, bridges and drainage" -/
  | construction
  /-- driveways, culverts, bridges and other access structures in the right-of-way -/
  | accessStructures
  /-- pipelines, mains, cables and other public utility facilities in the right-of-way -/
  | utilities
  /-- "the drainage of land into a road, road right-of-way, or appurtenant drainage facility" -/
  | drainageIntoRoad
  /-- "the collection of reasonable fees" from those required to give notice -/
  | noticeFees
  /-- anything else -/
  | other
  deriving DecidableEq, Repr

/-- Who attends when § 2 rules are adopted, amended or repealed. -/
structure Attendance where
  /-- Commissioners present (Harris County has four). -/
  commissioners : Nat
  /-- The County Judge is present. -/
  judge : Bool
  /-- Consecutive days two commissioners have been absent, counting today
  (§ 2(f): "absent ... for as long as two days in succession, then upon the
  third day"). -/
  absenceDay : Nat := 0
  deriving DecidableEq, Repr

/-- What a § 2(e) court may order. Penalties in cents. -/
inductive CivilRelief where
  | injunction
  | penalty (cents : Nat)
  | both (cents : Nat)
  deriving DecidableEq, Repr

/-- A surety on the § 6 bond. Values in cents. -/
inductive Surety where
  /-- An owner of real estate in Harris County, with the value of the
  unencumbered real estate. -/
  | landowner (unencumberedValue : Nat)
  /-- A surety company. -/
  | company (agentInCounty authorized : Bool) (capitalStock : Nat)
  deriving DecidableEq, Repr

/-- A precinct road supervisor's bond, § 6. -/
structure SupervisorBond where
  /-- Amount, cents. -/
  amount : Nat
  /-- Payable to the County Judge and successors, for the Road and Bridge Fund. -/
  payableToJudgeForRoadFund : Bool
  /-- In addition to the bond as County Commissioner. -/
  additional : Bool
  /-- Conditioned on faithful performance and accounting for county property. -/
  conditioned : Bool
  sureties : List Surety
  deriving DecidableEq, Repr

/-- An easement over a public road, § 7a. -/
structure Easement where
  /-- The road is in Harris County and under the Court's jurisdiction. -/
  underCourtJurisdiction : Bool
  /-- Outside the limits of any incorporated city or town. -/
  outsideCities : Bool
  /-- It "impedes or seriously interferes with the use and occupancy" of the road. -/
  impedes : Bool
  /-- The grantee gave a suitable bond for the protection and repair of the road. -/
  repairBond : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### §§ 1, 1-A, 1-B: control, discharges, fatality markers -/

/-- § 1: subject to the Act, the Court "shall have control" of the roads,
bridges, drains, ditches, culverts and incident works "laid out or
constructed by Harris County, or under its direction". -/
def courtControls (f : Facility) : Bool := f.byOrUnderCounty

/-- § 1-A: the Court "may prohibit the discharge of sewage and municipal,
recreational, agricultural, or industrial waste into drainage ditches in the
right-of-way of county roads" when the discharge is not under a state permit.
The Court may adopt rules to administer this (`mayAdoptDischargeRules`). -/
def mayProhibitDischarge (w : Waste) (intoCountyRoadDitch permitted : Bool) : Bool :=
  w != .other && intoCountyRoadDitch && !permitted

/-- § 1-A, last sentence. -/
def mayAdoptDischargeRules : Bool := true

/-- § 1-B: the Court may place a marker for a fatal traffic accident in the
right-of-way of a county road, or of another public road with the written
permission of the entity primarily responsible for maintaining it. -/
def mayPlaceMarker (fatality : Bool) (m : Maintainer) (writtenPermission : Bool) : Bool :=
  fatality && (m == .county || writtenPermission)

/-! ### § 2: rules, fees, penalties, quorum -/

/-- § 2(a): may the Court adopt rules on this subject? -/
def mayRegulate : RuleSubject → Bool
  | .other => false
  | _ => true

/-- § 2(a): access-structure and utility rules "may include" requiring notice
before the work and setting requirements for it. -/
def mayRequireNotice : RuleSubject → Bool
  | .accessStructures | .utilities => true
  | _ => false

/-- § 2(a), last item: fees may be collected only from those the rules require
to give notice, and must be "reasonable" and "set by the Commissioners Court". -/
def mayChargeFee (requiredToGiveNotice reasonable setByCourt : Bool) : Bool :=
  requiredToGiveNotice && reasonable && setByCourt

/-- Uses of fee money. -/
inductive FeeUse where
  | administration | other
  deriving DecidableEq, Repr

/-- § 2(b): fees "may be used only to defray the expense of administration of
such rules and regulations". -/
def feeUseAllowed : FeeUse → Bool
  | .administration => true
  | .other => false

/-- § 2(c): the Court may add to, alter, repeal or amend its rules. -/
def mayAmendRules : Bool := true

/-- § 2(d): violating a § 2 rule is a Class C misdemeanor. -/
def violationGrade : Grade := .classC

/-- § 2(e): the civil penalty, payable to the county, is "not more than $200". -/
def civilPenaltyCap : Nat := 200_00

/-- § 2(e): a civil suit lies in district court on a finding that the person
"has violated, is violating, or is threatening to violate". -/
def civilSuitLies (violated violating threatening : Bool) : Bool :=
  violated || violating || threatening

/-- § 2(e)(1)–(3): is this relief within the court's power? -/
def reliefAllowed : CivilRelief → Bool
  | .injunction => true
  | .penalty c => c ≤ civilPenaltyCap
  | .both c => c ≤ civilPenaltyCap

/-- § 2(f): rules are adopted, amended or repealed with at least three
commissioners and the County Judge present; or, once two commissioners have
been absent two days in succession, on the third day with two commissioners
and the Judge. -/
def mayActOnRules (a : Attendance) : Bool :=
  a.judge && (3 ≤ a.commissioners || (2 ≤ a.commissioners && 3 ≤ a.absenceDay))

/-- Members of the Commissioners Court: the County Judge and four commissioners. -/
def courtMembers : Nat := 5

/-! ### § 3: rules binding when written, approved and recorded -/

/-- § 3: rules "shall thereupon be reduced to writing, approved by the County
Judge and recorded by the clerk in the minutes ... and shall thereafter be
binding". Read as: binding once all three have happened. -/
def ruleBinding (written approvedByJudge recordedInMinutes : Bool) : Bool :=
  written && approvedByJudge && recordedInMinutes

/-! ### §§ 4–6, 8: commissioners as road supervisors -/

/-- § 4: the ex-officio Road Commissioner's bond is void, "except for their
official acts prior to the date of final passage". Days as `yyyymmdd`. -/
def oldBondCovers (actDate passageDate : Nat) : Bool := actDate < passageDate

/-- § 5: each commissioner is ex-officio road supervisor of his own precinct. -/
def isPrecinctRoadSupervisor (isCommissioner : Bool) (hisPrecinct workPrecinct : Nat) : Bool :=
  isCommissioner && hisPrecinct == workPrecinct

/-- § 6: the bond is Three Thousand Dollars. -/
def supervisorBondAmount : Nat := 3_000_00

/-- § 6: a surety company must have a capital stock "of at least One Hundred
Thousand Dollars". -/
def suretyCapitalMin : Nat := 100_000_00

/-- § 6: one surety qualifies if a landowner with unencumbered Harris County
real estate worth at least the full bond, or an authorized surety company with
a Harris County agent and enough capital. -/
def suretyQualifies (bond : Nat) : Surety → Bool
  | .landowner v => bond ≤ v
  | .company agent auth cap => agent && auth && suretyCapitalMin ≤ cap

/-- § 6, whole: the bond in full. "Two (2) or more ... sureties" applies to
every bond, of either kind of surety (the literal reading). -/
def bondSufficient (b : SupervisorBond) : Bool :=
  b.amount == supervisorBondAmount && b.payableToJudgeForRoadFund && b.additional &&
    b.conditioned && 2 ≤ b.sureties.length && b.sureties.all (suretyQualifies b.amount)

/-- § 8: another occupation is lawful; removal lies for neglect of the duties
of commissioner or road supervisor caused by it, or for failing to attend
meetings regularly. -/
def removalGround (neglectFromOtherBusiness failsToAttendRegularly : Bool) : Bool :=
  neglectFromOtherBusiness || failsToAttendRegularly

/-- § 8: "it shall not be unlawful for any County Commissioner to engage in any
other occupation or business". -/
def otherOccupationLawful : Bool := true

/-! ### § 7, 7a: meetings and easements -/

/-- § 7: meetings must comply with the laws on convening the Court, including
the open meetings law, Government Code ch. 551. -/
def meetingLawful (compliesConveningLaws compliesOpenMeetings : Bool) : Bool :=
  compliesConveningLaws && compliesOpenMeetings

/-- § 7a: an easement may be granted only over a road in the county, under the
Court's jurisdiction and outside cities, when it does not impede the road and
the grantee gives a repair bond. "Any grant made without such bond shall be
void." -/
def easementValid (e : Easement) : Bool :=
  e.underCourtJurisdiction && e.outsideCities && !e.impedes && e.repairBond

/-- § 7a: a term of the agreement binds only if "specifically set forth in the
minutes"; others "shall be void". -/
def easementTermBinds (inMinutes : Bool) : Bool := inMinutes

/-- § 7a: the bond continues during the use and occupancy and is not released
by a change in the personnel of either party. -/
def easementBondInForce (stillInUse _personnelChanged : Bool) : Bool := stillInUse

/-! ### §§ 9–12: purchases and accounting -/

/-- § 9: purchases must comply with the general laws on budget, accounting,
warrants and depositories. -/
def purchaseLawful (necessaryForRoadLaw compliesGeneralLaws : Bool) : Bool :=
  necessaryForRoadLaw && compliesGeneralLaws

/-- § 10: on an officer's or employee's death, resignation or retirement, the
Auditor "shall not approve the payment of any sums" until the accounting is
made. -/
def auditorMayPay (separated accountingMade : Bool) : Bool :=
  !separated || accountingMade

/-- Which law governs a matter, per the Act repealing §§ 11 and 12 (quoted
under both). -/
inductive Governing where
  | generalLaws | roadLaw | generalEminentDomainStatutes
  deriving DecidableEq, Repr

/-- Matters the repealing Act speaks to. -/
inductive Matter where
  | purchaseOrContract | eminentDomain
  deriving DecidableEq, Repr

/-- Repealing Act of 1947, quoted at §§ 11 and 12: general laws on
depositories, budgets, accounting and warrants govern purchases and contracts
"except as herein otherwise expressly provided"; eminent domain follows "the
General Statutes authorizing counties". -/
def governingLaw (m : Matter) (roadLawExpresslyProvides : Bool) : Governing :=
  match m with
  | .purchaseOrContract => if roadLawExpresslyProvides then .roadLaw else .generalLaws
  | .eminentDomain => .generalEminentDomainStatutes

/-! ### § 13: taking road material -/

/-- Materials § 13 mentions. -/
inductive Material where
  | earth | stone | gravel | otherSuitable | fuel | wood
  deriving DecidableEq, Repr

/-- § 13: the Court may take earth, stone, gravel or other suitable material
from adjacent or convenient land, "excepting fuel and wood". -/
def mayTakeMaterial : Material → Bool
  | .fuel | .wood => false
  | _ => true

/-- § 13: the owner is paid the value of the material and the damages, if any
(cents). -/
def paymentForMaterial (value damages : Nat) : Nat := value + damages

/-- The sections of the Act, in order, as compiled (§§ 1–33 with their
lettered insertions). -/
def sectionOrder : List String :=
  ["1", "1-A", "1-B", "2", "3", "4", "5", "5-A", "6", "7", "7a", "8", "9", "10", "11", "12",
   "13", "14", "15", "16", "16-A", "17", "18", "19", "20", "21", "22", "23", "24", "25",
   "26", "27", "28", "28-A", "28-B", "29", "30", "30-A", "31", "31-A", "31-B", "31-C",
   "31-D", "31-E", "32", "33"]

/-- Sections shown as repealed. -/
def repealedSections : List String := ["5-A", "11", "12", "25", "26", "27", "28-B"]

/-- The section just before `s` among the original numbered sections (lettered
insertions skipped, as § 13 dates from 1913 when they did not exist). -/
def precedingNumbered (n : Nat) : String := toString (n - 1)

/-- § 13: if the owner and the Court cannot agree, value and damages are found
"under the next preceding section of this Act". -/
def sec13Reference : String := precedingNumbered 13

/-! ### § 14: ditch-cleaning orders -/

/-- § 14: periods in days, counted from delivery of the certified copy of the
order. -/
def drainageDays : Nat := 60

/-- § 14: "within sixty days thereafter to commence the work". -/
def commenceDaysAfterDrainage : Nat := 60

/-- § 14, the duty: commencing on day `d` after service is timely under the
first clause. -/
def commenceTimelyDuty (d : Nat) : Bool := d ≤ drainageDays + commenceDaysAfterDrainage

/-- § 14, the remedy: the County performs the work if the owner fails "to
commence work within sixty days from the day of such service", or to finish
in reasonable time. -/
def countyMayPerform (commenceDay : Nat) (finishedInReasonableTime : Bool) : Bool :=
  drainageDays < commenceDay || !finishedInReasonableTime

/-- § 14: the County recovers "the value of said work and material" for the
road and bridge fund (cents). -/
def recoverable (moneyExpended : Nat) : Nat := moneyExpended

/-- § 14: an order needs the Court's satisfaction that cleaning is necessary for
road drainage, entry on the minutes at a regular or special term, and an owner
whose ditches or bar pits impede the flow of water. -/
def mayOrderCleaning (necessaryForRoadDrainage enteredOnMinutes impedesFlow : Bool) : Bool :=
  necessaryForRoadDrainage && enteredOnMinutes && impedesFlow

/-! ### §§ 15, 16, 16-A: petitions and control -/

/-- § 15: "no jury of view shall ever be appointed to lay out any road until
such report by the precinct road supervisor has been made, either in writing
or in open court and a minute made of same". -/
def mayAppointJuryOfView (reportInWriting reportInOpenCourtMinuted : Bool) : Bool :=
  reportInWriting || reportInOpenCourtMinuted

/-- Who has control of a road matter, § 16. -/
inductive Controller where
  | court | supervisor
  deriving DecidableEq, Repr

/-- § 16: the Court controls, except what it delegates by resolution to the
road supervisor and has not recalled. -/
def controller (delegatedByResolution recalled : Bool) : Controller :=
  if delegatedByResolution && !recalled then .supervisor else .court

/-- § 16-A: the Court keeps control of works formerly outside a city and taken
in by an annexation whose legality is contested, until the litigation is
finally disposed of. -/
def controlsAnnexedWork (formerlyOutsideCity annexationContested finallyDisposed : Bool) : Bool :=
  formerlyOutsideCity && annexationContested && !finallyDisposed

/-! ### §§ 17–20: clerk, auditor, employees, tools -/

/-- Funds the county may pay from. -/
inductive Fund where
  | general | roadAndBridge | otherAvailable
  deriving DecidableEq, Repr

/-- § 17: the clerk's allowance for clerical help is paid "out of the general
fund of the County, or any other available fund", and "shall not be
considered a fee of office". -/
def clerkAllowanceFund (_ : Fund) : Bool := true

/-- § 17. -/
def clerkAllowanceIsFeeOfOffice : Bool := false

/-- § 18: the Auditor's monthly report. -/
structure MonthlyReport where
  receiptsAndDisbursements : Bool
  budgetStatus : Bool
  bondAndSpecialFunds : Bool
  certifiedByAuditor : Bool
  /-- Times published in a daily newspaper published in Harris County. -/
  publications : Nat
  deriving DecidableEq, Repr

/-- § 18: contents, certification, and publication "once". -/
def monthlyReportComplies (r : MonthlyReport) : Bool :=
  r.receiptsAndDisbursements && r.budgetStatus && r.bondAndSpecialFunds &&
    r.certifiedByAuditor && r.publications == 1

/-- § 19: employment of foremen and others is subject to the general laws on
budgets, accounting, depositories, warrants and certification of funds. -/
def employmentLawful (compliesGeneralLaws : Bool) : Bool := compliesGeneralLaws

/-- § 20: a supervisor or employee given tools or supplies is charged with
them and reports monthly on their disposition. Months reported against months
held. -/
def toolReportsComplete (monthsHeld monthsReported : Nat) : Bool := monthsHeld ≤ monthsReported

/-! ### §§ 21–24 -/

/-- § 21: a road, ditch or drain may cross a railway, canal or levee
"whenever and wherever same shall be necessary, regardless of the distance to
the next crossing". -/
def mayCross (necessary : Bool) (_distanceToNextCrossing : Nat) : Bool := necessary

/-- Who fixes crossing damages under § 21. -/
inductive DamagesBy where
  | agreement | juryOfView
  deriving DecidableEq, Repr

/-- § 21: damages by agreement, else by a jury of view. -/
def crossingDamagesBy (agreed : Bool) : DamagesBy := if agreed then .agreement else .juryOfView

/-- § 22: the widest road, in feet. -/
def maxRoadWidth : Nat := 120

/-- § 22: the Court may lay out roads "to a width of not more than one hundred
and twenty feet, provided same shall connect with main roads leading into the
city of Houston". The proviso is read as a condition of the grant. -/
def mayLayOutWidth (width : Nat) (connectsToHoustonMainRoad : Bool) : Bool :=
  connectsToHoustonMainRoad && width ≤ maxRoadWidth

/-- What the Court does about damaging loads, § 23. -/
inductive LoadResponse where
  | prohibit | bond | cashDeposit | nothing
  deriving DecidableEq, Repr

/-- § 23: where hauling is calculated to damage a paved or graded road beyond
ordinary wear, it is the Court's "duty, to prohibit the said use of the road,
or to require a bond or a cash deposit". -/
def loadResponseOK (damagingBeyondOrdinary : Bool) (r : LoadResponse) : Bool :=
  !damagingBeyondOrdinary || r != .nothing

/-- § 23: a violator of the order is guilty of contempt and liable in damages
for all damages caused (cents). -/
def haulerLiability (damagesCaused : Nat) : Nat := damagesCaused

/-- § 24: the County Engineer's contract. -/
structure EngineerContract where
  signedByEngineer : Bool
  signedByJudge : Bool
  recordedInMinutes : Bool
  deriving DecidableEq, Repr

/-- § 24: the contract is signed by the engineer and the County Judge and
recorded in the minutes. -/
def engineerContractComplies (c : EngineerContract) : Bool :=
  c.signedByEngineer && c.signedByJudge && c.recordedInMinutes

/-- § 24: the engineer "shall hold office during the tenure of office of the
Court by which he was elected": in office iff that Court still sits. -/
def engineerInOffice (electingCourtStillSitting : Bool) : Bool := electingCourtStillSitting

/-! ## 3. Statements and proofs -/

/-- § 2(f): no rule action without the County Judge. -/
theorem judge_always_required (a : Attendance) (h : a.judge = false) :
    mayActOnRules a = false := by
  simp [mayActOnRules, h]

/-- § 2(f): the ordinary quorum (three commissioners and the Judge) is four of
five members; the fallback (two and the Judge) is three of five, still a
majority. -/
theorem fallback_quorum_is_majority :
    courtMembers < 2 * (3 + 1) ∧ courtMembers < 2 * (2 + 1) := by decide

/-- § 2(f): two commissioners and the Judge suffice only from the third day of
absence. -/
theorem fallback_needs_third_day :
    mayActOnRules { commissioners := 2, judge := true, absenceDay := 2 } = false ∧
    mayActOnRules { commissioners := 2, judge := true, absenceDay := 3 } = true := by decide

/-- § 2(f): one commissioner and the Judge never suffice. -/
theorem one_commissioner_never (j : Bool) (d : Nat) :
    mayActOnRules { commissioners := 1, judge := j, absenceDay := d } = false := by
  simp [mayActOnRules]

/-- § 2(e): any civil penalty allowed is at most $200. -/
theorem penalty_within_cap (c : Nat) (h : reliefAllowed (.penalty c) = true) : c ≤ 200_00 := by
  simp only [reliefAllowed, civilPenaltyCap] at h
  exact of_decide_eq_true h

/-- § 2(d)–(e): the civil penalty cap ($200) is below the Class C fine cap ($500). -/
theorem civil_cap_below_class_c : civilPenaltyCap < maxFine violationGrade * 100 := by decide

/-- § 2(b): fee money may not go to anything but administration. -/
theorem fees_only_for_administration (u : FeeUse) (h : feeUseAllowed u = true) :
    u = .administration := by
  cases u <;> simp_all [feeUseAllowed]

/-- § 6: one surety company, however large, is not enough on the literal
reading of "two (2) or more ... sureties". -/
theorem one_surety_company_is_not_enough (cap : Nat) :
    bondSufficient { amount := 3_000_00, payableToJudgeForRoadFund := true, additional := true
                     conditioned := true, sureties := [.company true true cap] } = false := by
  simp [bondSufficient]

/-- § 6: a landowner surety must hold at least $3,000 of unencumbered real estate. -/
theorem landowner_needs_3000 (v : Nat) (h : suretyQualifies supervisorBondAmount (.landowner v) = true) :
    3_000_00 ≤ v := by
  simp only [suretyQualifies, supervisorBondAmount] at h
  exact of_decide_eq_true h

/-- § 6: any sufficient bond is for exactly $3,000 and has at least two sureties. -/
theorem sufficient_bond_shape (b : SupervisorBond) (h : bondSufficient b = true) :
    b.amount = 3_000_00 ∧ 2 ≤ b.sureties.length := by
  simp [bondSufficient, supervisorBondAmount] at h
  exact ⟨h.1.1.1.1.1, h.1.2⟩

/-- § 7a: a grant without the repair bond is void. -/
theorem easement_without_bond_void (e : Easement) (h : e.repairBond = false) :
    easementValid e = false := by
  simp [easementValid, h]

/-- § 7a: an easement that impedes the road can never be granted. -/
theorem impeding_easement_void (e : Easement) (h : e.impedes = true) :
    easementValid e = false := by
  simp [easementValid, h]

/-- § 7a: a change in personnel does not release the bond while the easement
is used. -/
theorem bond_survives_personnel_change (p : Bool) : easementBondInForce true p = true := rfl

/-- § 10: no payment to a departed officer before the accounting. -/
theorem no_pay_before_accounting : auditorMayPay true false = false := by decide

/-- § 13 points to the "next preceding section", which is § 12, and § 12 is
repealed. -/
theorem sec13_points_to_repealed_section :
    sec13Reference = "12" ∧ sec13Reference ∈ repealedSections := by decide

/-- The repealing Act sends eminent domain to the general statutes, whatever the
Road Law says. -/
theorem eminent_domain_general (b : Bool) :
    governingLaw .eminentDomain b = .generalEminentDomainStatutes := rfl

/-- § 13: fuel and wood are never taken. -/
theorem no_fuel_or_wood : mayTakeMaterial .fuel = false ∧ mayTakeMaterial .wood = false := by
  decide

/-- § 14: commencing between day 61 and day 120 is timely under the duty
clause but lets the County step in under the remedy clause. -/
theorem sec14_commence_deadlines_disagree (d : Nat) (h1 : 60 < d) (h2 : d ≤ 120) :
    commenceTimelyDuty d = true ∧ countyMayPerform d true = true := by
  refine ⟨decide_eq_true (by simp [drainageDays, commenceDaysAfterDrainage]; omega), ?_⟩
  simp only [countyMayPerform, drainageDays, Bool.or_eq_true]
  exact Or.inl (decide_eq_true h1)

/-- § 14: commencing within 60 days and finishing in reasonable time keeps the
County out. -/
theorem prompt_owner_safe (d : Nat) (h : d ≤ 60) : countyMayPerform d true = false := by
  simp only [countyMayPerform, drainageDays, Bool.not_true, Bool.or_false]
  exact decide_eq_false (by omega)

/-- § 15: without a report, no jury of view. -/
theorem no_jury_without_report : mayAppointJuryOfView false false = false := rfl

/-- § 16: a recalled delegation returns control to the Court. -/
theorem recall_restores_court (d : Bool) : controller d true = .court := by
  cases d <;> rfl

/-- § 16-A: once the annexation litigation ends, the Court's control ends. -/
theorem annexation_control_ends (a b : Bool) : controlsAnnexedWork a b true = false := by
  simp [controlsAnnexedWork]

/-- § 18: a report published twice does not follow "published by him once". -/
theorem report_published_once (r : MonthlyReport) (h : monthlyReportComplies r = true) :
    r.publications = 1 := by
  simp [monthlyReportComplies] at h
  exact h.2

/-- § 21: distance to the next crossing never matters. -/
theorem crossing_distance_irrelevant (n m : Nat) : mayCross true n = mayCross true m := rfl

/-- § 22: no road wider than 120 feet; and no width at all under § 22 for a road
that does not connect with a main road into Houston. -/
theorem width_cap (w : Nat) (c : Bool) (h : mayLayOutWidth w c = true) : w ≤ 120 ∧ c = true := by
  simp only [mayLayOutWidth, maxRoadWidth, Bool.and_eq_true] at h
  exact ⟨of_decide_eq_true h.2, h.1⟩

/-- § 23: doing nothing about a damaging load breaches the Court's duty. -/
theorem must_respond_to_damaging_load : loadResponseOK true .nothing = false := rfl

/-- § 4: acts before passage remain covered by the old bond; later acts are not. -/
theorem old_bond_only_before (a p : Nat) (h : p ≤ a) : oldBondCovers a p = false := by
  simp [oldBondCovers]
  omega

/-! ### Worked cases -/

-- A marker on a state highway needs TxDOT's written permission.
example : mayPlaceMarker true .state false = false ∧ mayPlaceMarker true .state true = true := by
  decide
-- Industrial waste discharged under a permit cannot be prohibited under § 1-A.
example : mayProhibitDischarge .industrial true true = false := by decide
-- Two landowners each with $5,000 of clear land: a sufficient bond.
example : bondSufficient { amount := 3_000_00, payableToJudgeForRoadFund := true, additional := true
                           conditioned := true
                           sureties := [.landowner 5_000_00, .landowner 5_000_00] } = true := by
  decide
-- A $250 civil penalty exceeds § 2(e).
example : reliefAllowed (.both 250_00) = false := by decide
-- A 100-foot road connecting into Houston: allowed; a 150-foot one: not.
example : mayLayOutWidth 100 true = true ∧ mayLayOutWidth 150 true = false := by decide
-- Owner served, commences on day 90: duty met, but the County may already act.
example : commenceTimelyDuty 90 = true ∧ countyMayPerform 90 true = true := by decide

/-! ## Citations -/

/-- County provisions encoded here (chapter 41, Subchapter 41A). -/
def countyCites : List (Nat × String) :=
  [(41, "Sec_1_General_Purpose"),
   (41, "Sec_1-A_Discharge_Into_Drainage_Ditches"),
   (41, "Section_1-B_Fatality_Markers"),
   (41, "Sec_2_Regulations_By_Commissioners_Court"),
   (41, "Sec_3_Regulations_Recorded_In_Minutes_Of_Commissioners_Court"),
   (41, "Sec_4_Office_Of_Ex-Officio_Road_Commissioner_Abolished"),
   (41, "Sec_5_County_Commissioner_To_Be_Ex-Officio_Precinct_Road_Supervisor"),
   (41, "Sec_6_Additional_Bond_By_Precinct_Road_Supervisor"),
   (41, "Sec_7_Meetings_Of_Commissioners_Court"),
   (41, "Section_7a_Grants_Of_Easements_By_Commissioners_Court"),
   (41, "Sec_8_Failure_To_Perform_Duties_Of_A_County_Commissioner"),
   (41, "Sec_9_Purchases"),
   (41, "Sec_10_Final_Accounting"),
   (41, "Sec_11_Repealed"),
   (41, "Sec_12_Repealed"),
   (41, "Sec_13_Taking_Of_Material_For_Road"),
   (41, "Sec_14_Cleaning_Ditches,_Suit_To_Recover_Costs"),
   (41, "Sec_15_Petition_For_Proposed_Road"),
   (41, "Sec_16_Control_Of_County_Roads"),
   (41, "Sec_16-A_In_Areas_Annexed_By_Municipalities"),
   (41, "Sec_17_Clerk_Of_Commissioners_Court"),
   (41, "Sec_18_Auditor's_Monthly_Report"),
   (41, "Sec_19_Foremen,_Superintendents_And_Other_Employees"),
   (41, "Sec_20_Reports:_Tools_And_Supplies"),
   (41, "Sec_21_Road,_Ditch_Or_Drain_Crossing_Railways"),
   (41, "Sec_22_Maximum_Road_Width"),
   (41, "Sec_23_Weight_Limits"),
   (41, "Sec_24_County_Engineer")]

#guard countyCitesExist countyCites

/-- State law the sections rest on or cite: Tex. Const. art. VIII, § 9 (the
Road Law's authority, per the explanatory note), Penal Code § 12.23 (Class C),
Government Code ch. 551 (§ 7), Transportation Code ch. 621 (note to § 23). -/
def cites : List (Code × String) :=
  [(.CN, "8.9"), (.PE, "12.23"), (.GV, "551.001"), (.TN, "621.001")]

#guard citesExist cites

end TxLaw.Harris.Rules.RoadsCountyRoadLaw
