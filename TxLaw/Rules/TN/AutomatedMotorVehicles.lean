import TxLaw.Rules.Core

/-!
# Transportation Code ch. 545, subch. J: automated motor vehicles

Written from the official text as downloaded (current through the 89th
Legislature, 2025, so after S.B. 2807, eff. Sept. 1, 2025). Modelled:
§ 545.451 (definitions), § 545.452(b) read with § 545.458(b), § 545.454
(operator, citation, license), § 545.455 (requirements, commercial operation
without a human driver, the offense and its unit), § 545.456 (authorization:
application, approval, updates, immediate suspension), § 545.457 (collision
duties), § 545.458 (commercial motor vehicle law), and § 545.459 (enforcement
for safety: notice, cure, decision, review, later cure, hearing). Also read:
§ 541.001(1-a) and (4) ("operator", "person"), § 521.021 (license), § 1.002 and
Gov't Code § 311.014(a), (b) (counting days), Penal Code §§ 12.22 and 12.51 (punishment of an
individual and of a business entity).

Days are numbers. "Not later than the 10th day after" day `d` is day `d + 10`
or before: the first day is excluded and the last included (Gov't Code
§ 311.014(a), made applicable by § 1.002). A last day that is a Saturday, Sunday
or legal holiday carries the period to the next day that is not (§ 311.014(b)).
Each deadline takes `closed`, saying which day numbers are such days; left out,
none is, which gives the day the statute names. To use the calendar, number days
by `Day.n` and pass `calendar holiday`.

What the text leaves open is stated rather than settled quietly:
* § 545.454(a) makes the automated driving system "the operator of the
  vehicle", and § 541.001 defines an operator as "a person", but § 545.455(d)
  punishes "a person" who "operates" an automated motor vehicle without a human
  driver, when the system is the only thing operating it
  (`literal_454a_leaves_no_person_operating`);
* whether (c) of § 545.455, which applies "In addition to satisfying the
  requirements of Subsection (b)", makes a failure of (b) an offense under (d)
  (`c_readings_differ`);
* whether a person in the seat who only monitors the road is a "human driver"
  (`monitor_readings_differ`);
* the unit of prosecution under § 545.455(e) when several vehicles run on one
  day (`units_differ`);
* who is cited when a Level 3 system is engaged: § 545.454(a) makes it the
  operator, but § 545.454(b) and (c) speak only of automated motor vehicles
  (`level3_gap`);
* a political subdivision's commercial vehicle rule: § 545.458(b) applies it to
  an automated truck, § 545.452(b) forbids the subdivision to impose it
  (`local_cmv_rule_two_answers`);
* whether a holder who did not ask for review under § 545.459(h) may still ask
  for a hearing under (k) (`hearing_readings_differ`);
* whether a § 545.459 sanction "for the vehicle" stops one vehicle or the
  holder's authorization (`sanction_reach_differs`);
* when an unreviewed decision is final if the 10th day to ask for review is a
  weekend or holiday (`finality_before_extended_request`).

Recorded choices, each settled by the text:
* an authorization is granted on the applicant's written acknowledgment
  (§ 545.456(b)(2)), and the department "shall approve" an application that
  complies (§ 545.456(c)); approval does not test the vehicle;
* Penal Code § 12.51(b)(4) ($50,000) reaches only a felony or Class A
  misdemeanor, so serious bodily injury does not raise a business entity's
  maximum for this Class B offense (`sbi_does_not_raise_entity_cap`).

Not modelled: § 545.452(a) (discrimination by a state agency: the text gives no
test) and (c) (exemptions by Public Safety Commission rule; none are in the
corpus); § 545.453 and the board's rules under § 545.456(a), taken as a fact
(`boardRulesMet`); the form of the plan under § 545.455(c)(2) and what (D) asks
for, which is whatever the operator "considers necessary"; whether a system
meets SAE J3016 Level 3, 4 or 5 (a fact); whether a commercial vehicle law "by
its nature reasonably applies only to a human driver" (a fact); the duties of
Chapter 550 themselves; how long a "reasonable period" in a notice is; which
days are legal holidays (a fact supplied to `calendar`); what happens if the
department misses its own 10-day review deadline in § 545.459(h) (the text
says nothing, unlike (k)); offenses under other laws for a failure of
§ 545.455(b) (for example Chapter 601 for no insurance); and the text before
Sept. 1, 2025 (no dated versions). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.AutomatedMotorVehicles

/-! ## 1. Types -/

/-- The levels of SAE J3016 (April 2021), § 545.451(8)–(10). Which level a
system meets is a fact. -/
inductive Level where
  | l0 | l1 | l2 | l3 | l4 | l5
  deriving DecidableEq, Repr

/-- The level as a number. -/
def Level.rank : Level → Nat
  | .l0 => 0 | .l1 => 1 | .l2 => 2 | .l3 => 3 | .l4 => 4 | .l5 => 5

/-- A vehicle and the system installed on it. -/
structure Vehicle where
  /-- It is a "motor vehicle". § 545.451(2) -/
  motorVehicle : Bool := true
  /-- The highest level the installed system is "capable of" operating the
  vehicle with; `l0` if none. § 545.451(1)–(2) -/
  level : Level := .l4
  /-- The system performs "the entire dynamic driving task for the vehicle on a
  sustained basis". § 545.451(1) -/
  entireTaskSustained : Bool := true
  /-- The system is "engaged". §§ 545.454, 545.455 -/
  engaged : Bool := true
  /-- It runs "under an authorization issued by the department under Section
  545.456". § 545.454(b) -/
  underAuthorization : Bool := false
  deriving DecidableEq, Repr

/-- Functions in driving. § 545.451(6) -/
inductive Task where
  /-- Operational, (6)(A)(i). -/
  | steering | braking | accelerating | monitoring
  /-- Tactical, (6)(A)(ii). -/
  | respondingToEvents | changingLanes | turning | signaling
  /-- Strategic, (6)(B): "determining destinations or waypoints". -/
  | choosingDestination
  deriving DecidableEq, Repr

/-- Someone who may be a "human driver". § 545.451(7) -/
structure Occupant where
  /-- "a natural person" -/
  natural : Bool := true
  /-- "in an automated motor vehicle" -/
  inVehicle : Bool := true
  /-- The functions this person "controls". -/
  controls : List Task := []
  deriving DecidableEq, Repr

/-- The six conditions of § 545.455(b), each a fact about the vehicle. The same
six are what an applicant acknowledges in writing under § 545.456(b)(2)(A)–(F). -/
structure Readiness where
  /-- "capable of operating in compliance with applicable traffic and motor
  vehicle laws of this state, subject to this subchapter". (b)(1) -/
  lawful : Bool := true
  /-- "equipped with a recording device, as defined by Section 547.615(a),
  installed by the manufacturer". (b)(2) -/
  recordingDevice : Bool := true
  /-- "equipped with an automated driving system in compliance with applicable
  federal law, including federal motor vehicle safety standards". (b)(3) -/
  federalCompliance : Bool := true
  /-- "capable of achieving a minimal risk condition if a failure of the
  automated driving system occurs". (b)(4) -/
  minimalRiskCondition : Bool := true
  /-- "registered and titled in accordance with the laws of this state". (b)(5) -/
  registeredAndTitled : Bool := true
  /-- "covered by motor vehicle liability coverage or self-insurance" at least
  the required amount. (b)(6) -/
  insured : Bool := true
  deriving DecidableEq, Repr

/-- The plan given to the Department of Public Safety. § 545.455(c)(2) -/
structure Plan where
  /-- "the Department of Public Safety has been provided ... a plan" -/
  provided : Bool := true
  /-- "(A) how to communicate with a fleet support specialist" -/
  fleetSupportContact : Bool := true
  /-- "(B) how to safely remove the vehicle from the roadway and safely tow the
  vehicle" -/
  removalAndTowing : Bool := true
  /-- "(C) how to recognize whether the vehicle is being operated with the
  automated driving system engaged" -/
  recognizingEngagement : Bool := true
  deriving DecidableEq, Repr

/-- One operation of a vehicle on one day. -/
structure Operation where
  vehicle : Vehicle := {}
  /-- "on a highway or street in this state". § 545.455(b), (c) -/
  onHighwayOrStreet : Bool := true
  readiness : Readiness := {}
  /-- "to transport property or passengers in furtherance of a commercial
  enterprise". § 545.455(c) -/
  commercial : Bool := false
  /-- Everyone who might be a human driver. -/
  people : List Occupant := []
  /-- The person "receives and maintains authorization" under § 545.456.
  § 545.455(c)(1) -/
  authorizationActive : Bool := false
  plan : Plan := {}
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Gov't Code § 311.014(b): the last day of a period -/

/-- No day is a Saturday, Sunday or holiday: the day the statute names. -/
def noneClosed : Nat → Bool := fun _ => false

/-- The closed days of the calendar, a day number being `Day.n`. `holiday` marks
the legal holidays. -/
def calendar (holiday : Holidays) : Nat → Bool :=
  fun n => isWeekend ⟨n⟩ || holiday ⟨n⟩

/-- § 311.014(b): "If the last day of any period is a Saturday, Sunday, or legal
holiday, the period is extended to include the next day that is not". -/
def lastDay (closed : Nat → Bool) (d : Nat) : Nat :=
  ((⟨d⟩ : Day).rollPast fun x => closed x.n).n

theorem lastDay_noneClosed (d : Nat) : lastDay noneClosed d = d := rfl

theorem le_lastDay (closed : Nat → Bool) (d : Nat) : d ≤ lastDay closed d :=
  LawCore.Day.le_rollPast _ _ _

/-! ### § 545.451: definitions -/

/-- (6): the dynamic driving task "includes" the operational and tactical
functions and "does not include strategic aspects". -/
def Task.inDynamicTask : Task → Bool
  | .choosingDestination => false
  | _ => true

/-- (1): an "automated driving system" is capable of "Level 3 automation, Level
4 automation, or Level 5 automation by performing the entire dynamic driving
task for the vehicle on a sustained basis, regardless of whether the system is
limited to a specific operational design domain". -/
def ads (v : Vehicle) : Bool := 3 ≤ v.level.rank && v.entireTaskSustained

/-- (2): an "automated motor vehicle" is "a motor vehicle on which an automated
driving system is installed that is capable of being operated with Level 4
automation or Level 5 automation". A Level 3 system is an automated driving
system, but its vehicle is not an automated motor vehicle. -/
def amv (v : Vehicle) : Bool := v.motorVehicle && ads v && 4 ≤ v.level.rank

/-- (7): a "human driver" is "a natural person in an automated motor vehicle who
controls all or part of the dynamic driving task". A remote operator is not
"in" the vehicle; a passenger who only picks the destination controls no part
of the task. **A choice:** monitoring the roadway is part of the task by
(6)(A)(i), so a person who controls only that is a human driver; see
`humanDriverNarrow`. -/
def humanDriver (p : Occupant) : Bool :=
  p.natural && p.inVehicle && p.controls.any Task.inDynamicTask

/-- The other reading of (7): a person who only watches does not "control" any
part of the task; monitoring counts only with some other function. -/
def humanDriverNarrow (p : Occupant) : Bool :=
  p.natural && p.inVehicle &&
    p.controls.any (fun t => t.inDynamicTask && t != .monitoring)

/-- Some person in the vehicle is a human driver. -/
def hasHumanDriver (o : Operation) : Bool := o.people.any humanDriver

/-! ### § 545.454: operator, citation, license -/

/-- Who is the operator. -/
inductive Operator where
  /-- The automated driving system. -/
  | system
  /-- Not this subchapter: the "person who drives or has physical control of
  a vehicle" of § 541.001(1-a). -/
  | person
  deriving DecidableEq, Repr

/-- (a): "When an automated driving system installed on a motor vehicle is
engaged, the automated driving system is the operator of the vehicle, including
for purposes of assessing compliance with applicable traffic or motor vehicle
laws." This reaches every automated driving system, Level 3 included. -/
def operator454 (v : Vehicle) : Operator :=
  if v.motorVehicle && ads v && v.engaged then .system else .person

/-- Who is cited. -/
inductive Cited where
  | owner
  | authorizationHolder
  /-- This subchapter does not say. -/
  | notSaid
  deriving DecidableEq, Repr

/-- (b): when the system on an automated motor vehicle is engaged, "the owner
of, or if the vehicle is operating under an authorization issued by the
department under Section 545.456, the authorization holder for, the automated
motor vehicle shall be issued any citation". -/
def cited454 (v : Vehicle) : Cited :=
  if amv v && v.engaged then
    (if v.underAuthorization then .authorizationHolder else .owner)
  else .notSaid

/-- (c): "neither a licensed human driver nor a license issued under Chapter
521 or 522 is required to operate an automated motor vehicle if the automated
driving system installed on the vehicle is engaged". -/
def licenseExempt454 (v : Vehicle) : Bool := amv v && v.engaged

/-! ### § 545.455: operation and the offense -/

/-- (b) applies: an automated motor vehicle on "a highway or street in this
state with the automated driving system engaged". -/
def bApplies (o : Operation) : Bool :=
  amv o.vehicle && o.vehicle.engaged && o.onHighwayOrStreet

/-- (b)(1)–(6), all six. -/
def bMet (r : Readiness) : Bool :=
  r.lawful && r.recordingDevice && r.federalCompliance &&
    r.minimalRiskCondition && r.registeredAndTitled && r.insured

/-- An operation that (b) forbids. (b) has no penalty of its own in this
subchapter. -/
def violatesB (o : Operation) : Bool := bApplies o && !bMet o.readiness

/-- (c)(2): the plan was provided and covers (A)–(C). (D) is "any additional
information the person ... considers necessary", so nothing is tested for it. -/
def planMeets (p : Plan) : Bool :=
  p.provided && p.fleetSupportContact && p.removalAndTowing && p.recognizingEngagement

/-- (c) applies: a person operates "an automated motor vehicle to transport
property or passengers in furtherance of a commercial enterprise on a highway or
street in this state without a human driver". Engagement is not a condition:
a vehicle driven remotely, with no one in it, has no human driver. -/
def cApplies (o : Operation) : Bool :=
  amv o.vehicle && o.onHighwayOrStreet && o.commercial && !hasHumanDriver o

/-- (c)(1) and (2): authorization received and maintained, and the plan given. -/
def cSatisfied (o : Operation) : Bool := o.authorizationActive && planMeets o.plan

/-- An operation "in violation of Subsection (c)". **A choice:** only the
conditions (c) itself lists; (b) is a separate requirement that (c) is "in
addition to". See `violatesCWithB`. -/
def violatesC (o : Operation) : Bool := cApplies o && !cSatisfied o

/-- The other reading: "In addition to satisfying the requirements of
Subsection (b)" makes (b) part of what (c) requires, so a commercial
driverless vehicle that fails (b) is operated in violation of (c). -/
def violatesCWithB (o : Operation) : Bool := cApplies o && (!cSatisfied o || violatesB o)

/-- (d): "A person commits an offense if the person operates an automated motor
vehicle in violation of Subsection (c)." **A choice:** the person is the one who
conducts the commercial operation, the one (c)(1) requires to hold the
authorization; § 545.454(a) does not make the system the only one who
"operates" for (d). See `literal_454a_leaves_no_person_operating`. -/
def commits (o : Operation) : Bool := violatesC o

/-- (d): "An offense under this subsection is a Class B misdemeanor." -/
def grade : Grade := .classB

/-- Who is convicted. (d) -/
inductive Defendant where
  | individual
  /-- "a corporation, an association, a limited liability company, or another
  business entity" (Penal Code § 12.51; § 7.21). -/
  | entity
  deriving DecidableEq, Repr

/-- Penal Code § 12.51(b), for an offense "that provides a penalty including
imprisonment": (1) $20,000 for a felony, (2) $10,000 for a Class A or Class B
misdemeanor, (3) $2,000 for Class C, (4) $50,000 "if, as a result of an offense
classified as a felony or Class A misdemeanor, an individual suffers serious
bodily injury or death". In cents. -/
def entityCap1251 (g : Grade) (seriousInjuryOrDeath : Bool) : Cents :=
  if seriousInjuryOrDeath && (g.isFelony || g == .classA) then 50_000_00
  else if g.isFelony then 20_000_00
  else if g == .classA || g == .classB then 10_000_00
  else 2_000_00

/-- The highest fine for one offense under (d), in cents. An individual: Class
B, § 12.22, $2,000 (and up to 180 days in jail). A business entity: "shall be
punished in accordance with Section 12.51": § 12.51(b)(2), or "in lieu of" it,
under § 12.51(c), "double the amount gained or caused ... to be lost or
damaged, whichever is greater" (`gainOrLoss` is that greater amount). -/
def maxFinePerOffense (d : Defendant) (gainOrLoss : Cents) : Cents :=
  match d with
  | .individual => maxFine grade * 100
  | .entity => max (entityCap1251 grade false) (2 * gainOrLoss)

/-- (e): "each day the person operates an automated motor vehicle in violation
of Subsection (c) constitutes a separate offense". Operations are
(vehicle, day) pairs. **A choice:** one offense per day, however many vehicles
ran that day: the day is the only unit (e) names, and the narrower count is the
lenient one. See `offensesByVehicleDay`. -/
def offensesByDay (ops : List (Nat × Nat)) : Nat := (ops.map Prod.snd).eraseDups.length

/-- The other count: each vehicle each day, since (d) punishes operating "an
automated motor vehicle". -/
def offensesByVehicleDay (ops : List (Nat × Nat)) : Nat := ops.eraseDups.length

/-! ### § 545.456: authorization -/

/-- An application under § 545.456. -/
structure Application where
  /-- "(1) a written statement ... (A) the person's contact information" -/
  contactInfo : Bool := true
  /-- "(B) vehicle descriptive information as prescribed by the department" -/
  vehicleInfo : Bool := true
  /-- "(2) a written statement ... acknowledging that each automated motor
  vehicle is" (A)–(F), the six conditions of § 545.455(b). What is stated, not
  what is so. -/
  acknowledged : Readiness := {}
  /-- "(3) a certification acknowledging that the Department of Public Safety
  has been provided the plan required by Section 545.455(c)(2)" -/
  planCertified : Bool := true
  /-- The application is in the "form and manner" the board prescribes by rule.
  (a) -/
  boardRulesMet : Bool := true
  deriving DecidableEq, Repr

/-- (b): everything the rules "must require". -/
def b456 (a : Application) : Bool :=
  a.contactInfo && a.vehicleInfo && bMet a.acknowledged && a.planCertified

/-- (c): on "verifying that the application complies with the rules ...
including satisfying the requirements described by Subsection (b), the
department shall approve the application". No discretion, and nothing about
the vehicle beyond what the application says. -/
def approves (a : Application) : Bool := a.boardRulesMet && b456 a

/-- (e): an update "not later than the 30th day after the date material
information in the document changes". -/
def updateTimely (changedOn updatedOn : Nat) (closed : Nat → Bool := noneClosed) : Bool :=
  updatedOn ≤ lastDay closed (changedOn + 30)

/-- (f): the department "may immediately suspend, revoke, or cancel the
authorization" if the holder fails to comply with (e) or with "department
requests for an updated or current document". -/
def mayActImmediately (updateLate requestIgnored : Bool) : Bool := updateLate || requestIgnored

/-- (g): "The department shall promptly rescind a suspension, revocation, or
cancellation imposed under Subsection (f) upon receiving the updated or current
document". (d): otherwise the authorization "does not expire". -/
def active456 (sanctioned documentReceived : Bool) : Bool := !sanctioned || documentReceived

/-! ### § 545.457: collisions -/

/-- Who must comply with Chapter 550 after a collision: "the automated motor
vehicle, a person on behalf of the automated motor vehicle, or any human driver
of the automated motor vehicle". -/
inductive Bearer where
  | vehicle | personOnBehalf | humanDriver
  deriving DecidableEq, Repr

/-- The bearers present: the vehicle and a person on its behalf always, a human
driver only if there is one. -/
def bearers457 (o : Operation) : List Bearer :=
  [.vehicle, .personOnBehalf] ++ (if hasHumanDriver o then [.humanDriver] else [])

/-! ### §§ 545.452(b) and 545.458: local and commercial vehicle law -/

/-- A law of a political subdivision, as applied to an automated motor vehicle. -/
structure LocalRule where
  /-- One "governing the operation of a commercial motor vehicle". § 545.458(b) -/
  governsCmvOperation : Bool := true
  /-- Written for automated vehicles or automated driving systems. -/
  targetsAutomation : Bool := false
  /-- "a franchise". § 545.452(b) -/
  franchise : Bool := false
  deriving DecidableEq, Repr

/-- § 545.458(b): an automated motor vehicle that is a commercial motor vehicle
"shall operate in accordance with Subtitle F and any other applicable laws or
regulations of this state or a political subdivision of this state governing
the operation of a commercial motor vehicle". -/
def applies458 (isCmv : Bool) (r : LocalRule) : Bool := isCmv && r.governsCmvOperation

/-- § 545.452(b): "A political subdivision of this state may not impose a
franchise or other regulation related to the operation of an automated motor
vehicle". **A choice:** "impose" reaches a rule written for automated vehicles,
not a general commercial vehicle rule that § 545.458(b) applies to them. See
`barred452Literal`. -/
def barred452 (r : LocalRule) : Bool := r.franchise || r.targetsAutomation

/-- The literal reading: any rule, as applied to an automated motor vehicle,
is a "regulation related to the operation" of one. -/
def barred452Literal (_r : LocalRule) : Bool := true

/-- § 545.458(b): "any provision of a commercial motor vehicle law that by its
nature reasonably applies only to a human driver does not apply to an automated
motor vehicle operating with the automated driving system engaged". Whether a
provision is of that nature is a fact. -/
def provisionApplies458 (humanOnly engaged : Bool) : Bool := !(humanOnly && engaged)

/-! ### § 545.459: enforcement for safety -/

/-- (a)–(b): the department acts if "an automated motor vehicle operating under
an authorization issued by the department under Section 545.456" "is not in safe
operational condition" and its operation "on a highway or street in this state
endangers the public", which is when it "has resulted in or is likely to result
in serious bodily injury". -/
def triggers459 (v : Vehicle) (onHighwayOrStreet notSafe resultedInSBI likelySBI : Bool) : Bool :=
  amv v && v.underAuthorization && onHighwayOrStreet && notSafe && (resultedInSBI || likelySBI)

/-- A notice of intent. (c), (e) -/
structure Notice where
  issuedOn : Nat
  /-- "a reasonable period" to correct and certify. (c)(2) -/
  period : Nat
  /-- An extension granted under (e). -/
  extension : Nat := 0
  deriving DecidableEq, Repr

/-- The last day of the period the notice names, extensions included. -/
def periodEnds (n : Notice) : Nat := n.issuedOn + n.period + n.extension

/-- What the holder did about a notice. (d), (f) -/
structure Response where
  /-- The day "the issues identified by the department in the notice" were
  "corrected", if they were. (d)(1) -/
  correctedOn : Option Nat := none
  /-- The day the certification was provided to the department, "in the form and
  manner prescribed", if it was. (d)(2) -/
  certifiedOn : Option Nat := none
  /-- The certification includes "an explanation of how the issues ... have been
  corrected". (f) -/
  explained : Bool := true
  deriving DecidableEq, Repr

/-- "the actions required by Subsections (d)(1) and (2)", whenever taken: the
issues corrected, and a certification that they "have been corrected", with the
explanation (f) requires. A certification given before the correction does not
say what (d)(2) asks. -/
def actionsTaken (r : Response) : Bool :=
  match r.correctedOn, r.certifiedOn with
  | some c, some d => c ≤ d && r.explained
  | _, _ => false

/-- (d): "Before the expiration of the period", the holder corrected the issues
and certified it. The period expires at the end of its last day. -/
def cured (n : Notice) (r : Response) (closed : Nat → Bool := noneClosed) : Bool :=
  actionsTaken r && r.certifiedOn.any (fun d => d ≤ lastDay closed (periodEnds n))

/-- (g): "If the authorization holder fails to comply with Subsection (d), the
department shall issue a decision". It can be issued only once the period has
run without a cure. -/
def decisionValid (n : Notice) (r : Response) (decidedOn : Nat)
    (closed : Nat → Bool := noneClosed) : Bool :=
  !cured n r closed && lastDay closed (periodEnds n) < decidedOn

/-- A decision and what follows it. (h) -/
structure Review where
  decidedOn : Nat
  /-- The day the holder asked for review, if it did. -/
  requestedOn : Option Nat := none
  /-- Days the department took to decide the review; (h) allows 10. -/
  reviewDays : Nat := 10
  /-- The department's review came out "rescinding the decision" rather than
  "upholding" it. -/
  rescinded : Bool := false
  deriving DecidableEq, Repr

/-- (h): a request "not later than the 10th day after the date the department
issued the decision". -/
def reviewRequestTimely (r : Review) (closed : Nat → Bool := noneClosed) : Bool :=
  r.requestedOn.any fun q => r.decidedOn ≤ q && q ≤ lastDay closed (r.decidedOn + 10)

/-- (h): a timely request is reviewed and decided "not later than the 10th day
after the date the department receives" it; without one, "the decision becomes a
final determination on the 11th day after the date the department issued the
decision". The department is taken to meet its deadline. **A choice:** the 11th
day is a day the text names, not the last day of a period, so § 311.014(b) does
not move it, even when the time to ask for review runs past it. See
`finality_before_extended_request`. -/
def finalOn (r : Review) (closed : Nat → Bool := noneClosed) : Nat :=
  match r.requestedOn with
  | some q => if reviewRequestTimely r closed then q + min r.reviewDays (lastDay closed (q + 10) - q)
              else r.decidedOn + 11
  | none => r.decidedOn + 11

/-- (i): a sanction "takes effect on the date of the final determination". `none`:
the review rescinded the decision, so no sanction takes effect. -/
def effectiveOn (r : Review) (closed : Nat → Bool := noneClosed) : Option Nat :=
  if reviewRequestTimely r closed && r.rescinded then none else some (finalOn r closed)

/-- (j): "The department shall promptly rescind a suspension, revocation, or
cancellation under this section or remove a restriction under this section at any
time if the authorization holder subsequently takes the actions required by
Subsections (d)(1) and (2)." No period limits it. -/
def mustLift459 (r : Response) : Bool := actionsTaken r

/-- (k): a hearing request "not later than the 10th day after the date of the
department's final determination". -/
def hearingRequestTimely (finalDay requestedOn : Nat) (closed : Nat → Bool := noneClosed) : Bool :=
  finalDay ≤ requestedOn && requestedOn ≤ lastDay closed (finalDay + 10)

/-- (k): the department files with the State Office of Administrative Hearings
"not later than the 10th day after the date the authorization holder requests
the hearing". -/
def soahFilingDeadline (requestedOn : Nat) (closed : Nat → Bool := noneClosed) : Nat :=
  lastDay closed (requestedOn + 10)

/-- (k): the hearing is held "not later than the 60th day after the date of the
department's final determination". -/
def hearingDeadline (finalDay : Nat) (closed : Nat → Bool := noneClosed) : Nat :=
  lastDay closed (finalDay + 60)

/-- (k): "The State Office of Administrative Hearings shall hold a hearing
requested under this subsection" within that time, and "If a hearing is not held
during the period required by this subsection, the authorization ... shall be
automatically reinstated or the restriction imposed automatically removed". No
hearing is required, so nothing is reinstated, unless the holder asked for one in
time. -/
def reinstated (finalDay : Nat) (requestedOn heldOn : Option Nat)
    (closed : Nat → Bool := noneClosed) : Bool :=
  requestedOn.any (fun q => hearingRequestTimely finalDay q closed) &&
    match heldOn with
    | some h => hearingDeadline finalDay closed < h
    | none => true

/-- (k): who may ask for a hearing: "An authorization holder aggrieved by an
action of the department under Subsection (h)". **A choice:** a holder who did
not ask for review may, since (h) calls the unreviewed decision a "final
determination" and (k) counts from "the department's final determination under
that subsection". See `hearingAvailableNarrow`. -/
def hearingAvailable (_reviewRequested : Bool) : Bool := true

/-- The other reading: only a review the department decided is "an action of
the department under Subsection (h)"; a decision that became final by lapse of
time is not. -/
def hearingAvailableNarrow (reviewRequested : Bool) : Bool := reviewRequested

/-- (a), (g): a sanction of "the authorization issued under this subchapter for
the vehicle". Vehicles are numbered. **A choice:** it stops only the vehicle
named, since § 545.459 speaks throughout of "the vehicle"; see `reaches456`. -/
def reaches459 (sanctionedVehicle v : Nat) : Bool := sanctionedVehicle == v

/-- § 545.456(f) suspends "the authorization", which § 545.456(c) issues to the
applicant for "automated motor vehicles": every vehicle under it. -/
def reaches456 (_sanctionedVehicle _v : Nat) : Bool := true

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TN, "545.451"), (.TN, "545.452"), (.TN, "545.453"), (.TN, "545.454"),
   (.TN, "545.455"), (.TN, "545.456"), (.TN, "545.457"), (.TN, "545.458"),
   (.TN, "545.459"), (.TN, "541.001"), (.TN, "541.002"), (.TN, "547.615"),
   (.TN, "644.001"), (.TN, "521.021"), (.TN, "550.021"), (.TN, "1.002"),
   (.PE, "1.07"), (.PE, "7.21"), (.PE, "12.22"), (.PE, "12.51"),
   (.GV, "311.014"), (.GV, "2001.003")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- Every automated motor vehicle has an automated driving system. -/
theorem ads_of_amv (v : Vehicle) (h : amv v = true) : ads v = true := by
  simp only [amv, Bool.and_eq_true] at h
  exact h.1.2

/-- With the system engaged on an automated motor vehicle, the operator is the
system and § 545.454(b) always names someone to cite. -/
theorem engaged_amv_operator_and_citation (v : Vehicle) (h : amv v = true)
    (he : v.engaged = true) : operator454 v = .system ∧ cited454 v ≠ .notSaid := by
  have hads := ads_of_amv v h
  have hm : v.motorVehicle = true := by
    simp only [amv, Bool.and_eq_true] at h
    exact h.1.1
  constructor
  · simp [operator454, hads, he, hm]
  · cases hu : v.underAuthorization <;> simp [cited454, h, he, hu]

/-- A Level 3 car. -/
def level3Car : Vehicle := { level := .l3 }

/-- **The Level 3 gap.** A Level 3 system is an automated driving system, so
when engaged § 545.454(a) makes it the operator; but the car is not an
automated motor vehicle, so § 545.454(b) names no one to cite and (c) does not
excuse a license. -/
theorem level3_gap :
    ads level3Car = true ∧ amv level3Car = false ∧ operator454 level3Car = .system ∧
      cited454 level3Car = .notSaid ∧ licenseExempt454 level3Car = false := by
  decide

/-- § 545.455(a) lets "Any motor vehicle equipped with an automated driving
system" operate, and (b)–(d) never reach a Level 3 vehicle. -/
theorem level3_outside_b_and_c (o : Operation) (h : o.vehicle.level = .l3) :
    violatesB o = false ∧ violatesC o = false := by
  have hn : amv o.vehicle = false := by simp [amv, h, Level.rank]
  simp [violatesB, bApplies, violatesC, cApplies, hn]

/-- **On § 545.454(a)'s literal words, no person operates.** Every operation
that § 545.455(c) reaches with the system engaged has the system as its
operator, and no human driver. If "operates" in (d) meant what § 545.454(a)
says, with § 541.001(1-a)'s "operator" being "a person", no person could commit
the offense while the system drives; hence the choice in `commits`. -/
theorem literal_454a_leaves_no_person_operating (o : Operation) (hc : cApplies o = true)
    (he : o.vehicle.engaged = true) :
    operator454 o.vehicle = .system ∧ hasHumanDriver o = false := by
  simp only [cApplies, Bool.and_eq_true, Bool.not_eq_true'] at hc
  have h := hc.1.1.1
  have hads := ads_of_amv _ h
  have hm : o.vehicle.motorVehicle = true := by
    simp only [amv, Bool.and_eq_true] at h
    exact h.1.1
  exact ⟨by simp [operator454, hads, he, hm], hc.2⟩

/-- **A failure of (b) alone is no offense under (d).** A private owner's
automated vehicle, uninsured, violates (b), but (c) reaches only commercial
operation without a human driver, on either reading of (c). -/
theorem b_alone_is_no_offense :
    ∃ o : Operation, violatesB o = true ∧ violatesC o = false ∧ violatesCWithB o = false :=
  ⟨{ readiness := { insured := false } }, by decide⟩

/-- **(c) gives two answers.** An authorized robotaxi with its plan on file but
no recording device: no offense if (d) reaches only what (c) lists, an offense
if (c) takes in (b). -/
theorem c_readings_differ :
    ∃ o : Operation, violatesC o = false ∧ violatesCWithB o = true :=
  ⟨{ commercial := true, authorizationActive := true,
     readiness := { recordingDevice := false } }, by decide⟩

/-- The narrow reading of (c) is contained in the broad one. -/
theorem violatesC_le_withB (o : Operation) (h : violatesC o = true) : violatesCWithB o = true := by
  simp only [violatesC, Bool.and_eq_true] at h
  simp [violatesCWithB, h.1, h.2]

/-- **The safety monitor.** A person in the seat who only monitors the road is a
human driver on the reading taken, so (c) does not reach the operation; on the
other reading it does. -/
theorem monitor_readings_differ :
    humanDriver { controls := [.monitoring] } = true ∧
      humanDriverNarrow { controls := [.monitoring] } = false := by
  decide

/-- A remote operator is never a human driver, and a passenger who only picks
the destination is not one either. -/
theorem remote_and_destination_not_drivers :
    humanDriver { inVehicle := false, controls := [.steering, .braking] } = false ∧
      humanDriver { controls := [.choosingDestination] } = false := by
  decide

/-- **Serious bodily injury does not raise an entity's maximum.** § 12.51(b)(4)
reaches only a felony or a Class A misdemeanor; this offense is Class B. -/
theorem sbi_does_not_raise_entity_cap :
    entityCap1251 grade true = entityCap1251 grade false ∧
      entityCap1251 grade false = 10_000_00 := by
  decide

-- Transcription check: the individual's maximum is § 12.22's, as `Core` records it.
example : maxFinePerOffense .individual 0 = maxFine .classB * 100 ∧
    maxConfinement grade = .days 180 := by decide

/-- § 12.51(c) only raises the entity's ceiling: never below $10,000. -/
theorem entity_cap_floor (g : Cents) : 10_000_00 ≤ maxFinePerOffense .entity g := by
  have : entityCap1251 grade false = 10_000_00 := by decide
  simp only [maxFinePerOffense, this]
  exact Nat.le_max_left _ _

/-- **The unit of prosecution gives two answers.** Three driverless vehicles run
without authorization on one day: one offense counted by day, three counted by
vehicle and day. -/
theorem units_differ :
    offensesByDay [(1, 0), (2, 0), (3, 0)] = 1 ∧
      offensesByVehicleDay [(1, 0), (2, 0), (3, 0)] = 3 := by
  decide

/-- Counting by day never gives more offenses than counting by vehicle and day. -/
theorem byDay_le_byVehicleDay_example :
    offensesByDay [(1, 0), (1, 1), (2, 1)] ≤ offensesByVehicleDay [(1, 0), (1, 1), (2, 1)] := by
  decide

/-- **Approval rests on paper.** An application that acknowledges all six
conditions is approved, and the vehicle actually run under the authorization can
still fail § 545.455(b); on the reading taken, that is no offense under (d). -/
theorem approval_rests_on_paper :
    approves {} = true ∧
      ∃ o : Operation, o.authorizationActive = true ∧ violatesB o = true ∧ violatesC o = false :=
  ⟨by decide, ⟨{ commercial := true, authorizationActive := true,
                 readiness := { minimalRiskCondition := false } }, by decide⟩⟩

/-- An application that leaves out any one acknowledgment is not approved. -/
theorem missing_ack_refused :
    approves { acknowledged := { insured := false } } = false ∧
      approves { planCertified := false } = false := by
  decide

/-- **A paperwork suspension is always curable.** Once the document is in,
§ 545.456(g) leaves the authorization active, whatever the sanction. -/
theorem paperwork_sanction_cured (s : Bool) : active456 s true = true := by
  cases s <;> rfl

/-- **The review windows meet** when the 10th day is not a weekend or holiday.
For every day on or after a decision, either a request for review is still timely
or the decision has become final, never both and never neither. See
`finality_before_extended_request` for the other case. -/
theorem review_windows_meet (d t : Nat) :
    (t ≤ d + 10 ∨ d + 11 ≤ t) ∧ ¬ (t ≤ d + 10 ∧ d + 11 ≤ t) := by
  omega

/-- A final determination never comes before the decision. -/
theorem decided_le_final (r : Review) (closed : Nat → Bool := noneClosed) :
    r.decidedOn ≤ finalOn r closed := by
  unfold finalOn
  split
  · rename_i q hq
    split
    · rename_i ht
      simp only [reviewRequestTimely, hq, Option.any_some, Bool.and_eq_true,
        decide_eq_true_eq] at ht
      omega
    · omega
  · omega

/-- With no day closed, a final determination comes at most 20 days after the
decision. Weekends and holidays can carry it later (§ 311.014(b)). -/
theorem final_within_20 (r : Review) : finalOn r ≤ r.decidedOn + 20 := by
  unfold finalOn
  split
  · rename_i q hq
    have := Nat.min_le_right r.reviewDays (q + 10 - q)
    split
    · rename_i ht
      unfold reviewRequestTimely at ht
      rw [hq, Option.any_some, lastDay_noneClosed, Bool.and_eq_true, decide_eq_true_eq,
        decide_eq_true_eq] at ht
      simp only [lastDay_noneClosed]
      omega
    · omega
  · omega

/-- **Asking for review can make the sanction take effect sooner.** Without a
request it takes effect on day 11; a request on the decision day, decided that
day, makes it final on day 0; a request on day 10, decided on the last day,
puts it off to day 20. -/
theorem review_can_hasten_or_delay :
    effectiveOn { decidedOn := 0 } = some 11 ∧
      effectiveOn { decidedOn := 0, requestedOn := some 0, reviewDays := 0 } = some 0 ∧
      effectiveOn { decidedOn := 0, requestedOn := some 10, reviewDays := 10 } = some 20 := by
  decide

/-- **No safety sanction is immediate.** Unlike § 545.456(f), a § 545.459
sanction takes effect only after the whole notice period has run uncured. -/
theorem safety_sanction_waits (n : Notice) (resp : Response) (r : Review)
    (closed : Nat → Bool) (d : Nat) (hv : decisionValid n resp r.decidedOn closed = true)
    (hd : effectiveOn r closed = some d) : periodEnds n < d := by
  simp only [decisionValid, Bool.and_eq_true, decide_eq_true_eq] at hv
  have := decided_le_final r closed
  have := le_lastDay closed (periodEnds n)
  unfold effectiveOn at hd
  split at hd
  · cases hd
  · simp only [Option.some.injEq] at hd
    omega

/-- A decision the review rescinds never takes effect; a request made too late
for review rescinds nothing. -/
theorem rescinded_never_takes_effect :
    effectiveOn { decidedOn := 0, requestedOn := some 5, reviewDays := 3, rescinded := true }
        = none ∧
      effectiveOn { decidedOn := 0, requestedOn := some 11, rescinded := true } = some 11 := by
  decide

/-- A certification on the last day of the period, extensions included, cures;
one the day after does not, and a decision may follow. -/
theorem cure_on_last_day :
    cured { issuedOn := 0, period := 30, extension := 15 }
        { correctedOn := some 45, certifiedOn := some 45 } = true ∧
      cured { issuedOn := 0, period := 30, extension := 15 }
        { correctedOn := some 45, certifiedOn := some 46 } = false ∧
      decisionValid { issuedOn := 0, period := 30, extension := 15 }
        { correctedOn := some 45, certifiedOn := some 46 } 46 = true := by
  decide

/-- **A certification alone is no cure.** With the problem uncorrected, or the
certification given before the correction or without the explanation of (f), the
holder has not complied with (d), and the decision of (g) is valid. -/
theorem certification_alone_no_cure :
    cured { issuedOn := 0, period := 30 } { certifiedOn := some 20 } = false ∧
      decisionValid { issuedOn := 0, period := 30 } { certifiedOn := some 20 } 31 = true ∧
      cured { issuedOn := 0, period := 30 }
        { correctedOn := some 25, certifiedOn := some 20 } = false ∧
      cured { issuedOn := 0, period := 30 }
        { correctedOn := some 20, certifiedOn := some 20, explained := false } = false := by
  decide

/-- **A late cure lifts the sanction.** Corrected and certified on day 100, long
after the period ended on day 30: no cure under (d), but (j) requires the
department to rescind. -/
theorem late_cure_lifts :
    cured { issuedOn := 0, period := 30 }
        { correctedOn := some 100, certifiedOn := some 100 } = false ∧
      mustLift459 { correctedOn := some 100, certifiedOn := some 100 } = true ∧
      mustLift459 { certifiedOn := some 100 } = false := by
  decide

/-- **The hearing windows fit.** With no day closed, a timely hearing request
leaves the department a filing deadline at least 40 days before the hearing
deadline. Weekends and holidays can narrow the margin. -/
theorem filing_before_hearing (f q : Nat) (h : hearingRequestTimely f q = true) :
    soahFilingDeadline q + 40 ≤ hearingDeadline f := by
  unfold hearingRequestTimely at h
  rw [lastDay_noneClosed, Bool.and_eq_true, decide_eq_true_eq, decide_eq_true_eq] at h
  simp only [soahFilingDeadline, hearingDeadline, lastDay_noneClosed]
  omega

/-- A requested hearing held on day 60 after the final determination keeps the
sanction; one held on day 61, or never, reinstates. -/
theorem reinstatement_at_61 :
    reinstated 0 (some 5) (some 60) = false ∧ reinstated 0 (some 5) (some 61) = true ∧
      reinstated 0 (some 5) none = true := by
  decide

/-- **No request, no reinstatement.** A holder who asks for no hearing, or asks
after the 10th day, stays sanctioned however long none is held. -/
theorem unrequested_not_reinstated :
    reinstated 0 none none = false ∧ reinstated 0 (some 11) none = false := by
  decide

/-- **A weekend carries the deadline.** The final determination is Tuesday 10
March 2026, so day 60 is Saturday 9 May: a hearing on Monday the 11th is in
time. -/
theorem hearing_on_the_monday :
    let f := (date 2026 3 10).n
    let held := some (date 2026 5 11).n
    reinstated f (some f) held = true ∧
      reinstated f (some f) held (calendar noHolidays) = false := by
  decide

/-- **The 11th day comes before the time to ask has run.** The decision is issued
on day 0 and days 10 and 11 are closed: a request on day 12 is timely, yet a
decision nobody asks about is final on day 11. -/
theorem finality_before_extended_request :
    let closed : Nat → Bool := fun n => n == 10 || n == 11
    reviewRequestTimely { decidedOn := 0, requestedOn := some 12 } closed = true ∧
      finalOn { decidedOn := 0 } closed = 11 := by
  decide

/-- **(k) gives two answers** for a holder who let the decision become final
without asking for review. -/
theorem hearing_readings_differ :
    hearingAvailable false = true ∧ hearingAvailableNarrow false = false := by
  decide

/-- **What a sanction stops.** A § 545.456(f) suspension stops every vehicle of
the holder; a § 545.459 sanction, on the reading taken, only the vehicle named. -/
theorem sanction_reach_differs :
    reaches456 1 2 = true ∧ reaches459 1 2 = false ∧ reaches459 1 1 = true := by
  decide

/-- **§§ 545.452(b) and 545.458(b) give two answers** for a city's truck-route
rule: § 545.458(b) applies it to an automated truck; on the literal reading of
§ 545.452(b) the city may not impose it; on the reading taken, it may. -/
theorem local_cmv_rule_two_answers :
    applies458 true {} = true ∧ barred452Literal {} = true ∧ barred452 {} = false := by
  decide

/-- A franchise, or a rule written for automated vehicles, is barred on either
reading. -/
theorem franchise_barred :
    barred452 { franchise := true } = true ∧ barred452 { targetsAutomation := true } = true := by
  decide

/-- After a collision, someone always bears the Chapter 550 duties, even with
no human aboard. -/
theorem collision_duty_never_empty (o : Operation) : Bearer.vehicle ∈ bearers457 o := by
  simp [bearers457]

/-! ### Worked cases -/

-- A robotaxi carrying a paying passenger who picks the destination, no
-- authorization: an offense, Class B; the company faces up to $10,000 a day.
example : commits { commercial := true, people := [{ controls := [.choosingDestination] }] } = true := by
  decide
example : maxFinePerOffense .entity 0 = 10_000_00 := by decide
-- Thirty days of it: thirty offenses, up to $300,000 for a company.
example : offensesByDay ((List.range 30).map fun d => (1, d)) * maxFinePerOffense .entity 0
    = 300_000_00 := by decide
-- The company gained $8,000 a day in fares: § 12.51(c) lets the court fine up to $16,000.
example : maxFinePerOffense .entity 8_000_00 = 16_000_00 := by decide
-- The same robotaxi, authorized and with its plan on file: no offense.
example : commits { commercial := true, authorizationActive := true } = false := by decide
-- Authorized, but no plan given to DPS: an offense.
example :
    commits { commercial := true, authorizationActive := true, plan := { provided := false } }
      = true := by decide
-- A driverless delivery van steered by a remote operator: still "without a human driver".
example :
    commits { commercial := true, vehicle := { engaged := false },
              people := [{ inVehicle := false, controls := [.steering] }] } = true := by
  decide
-- A private Level 4 car, owner asleep in back, ADS engaged, speeding: the owner is
-- cited, and no license is needed.
example : cited454 {} = .owner ∧ licenseExempt454 {} = true := by decide
-- The same under an authorization: the holder is cited.
example : cited454 { underAuthorization := true } = .authorizationHolder := by decide
-- A material change on day 10: an update on day 40 is timely, on day 41 it is not.
example : updateTimely 10 40 = true ∧ updateTimely 10 41 = false := by decide
-- An automated truck under hours-of-service rules for drivers, ADS engaged: not applied.
example : provisionApplies458 true true = false ∧ provisionApplies458 false true = true := by decide
-- A near miss with no injury, but serious bodily injury likely: § 545.459 is triggered.
example : triggers459 { underAuthorization := true } true true false true = true ∧
    triggers459 { underAuthorization := true } true false true true = false := by decide
-- The same vehicle under no authorization, or an authorized one off the public
-- highways: (a) does not apply.
example : triggers459 {} true true false true = false ∧
    triggers459 { underAuthorization := true } false true false true = false := by decide
-- Notice on Friday 13 March 2026 with a 15-day period: it ends Saturday the 28th,
-- so correction and certification on Monday the 30th are in time.
example :
    let n : Notice := { issuedOn := (date 2026 3 13).n, period := 15 }
    let resp : Response :=
      { correctedOn := some (date 2026 3 30).n, certifiedOn := some (date 2026 3 30).n }
    cured n resp = false ∧ cured n resp (calendar noHolidays) = true := by decide
-- An update due on Saturday 14 March 2026 may be made on Monday the 16th.
example : updateTimely (date 2026 2 12).n (date 2026 3 16).n = false ∧
    updateTimely (date 2026 2 12).n (date 2026 3 16).n (calendar noHolidays) = true := by decide

/-! ### Questions for case law

Recorded as `OpenQuestion`s (see `TxLaw.Rules.Core`), each with a `Settled`
stub proved by `sorry`; nothing else in this file depends on them. -/

namespace CaseLaw

/-- Who "operates" under § 545.455(d) (`commits`,
`literal_454a_leaves_no_person_operating`). -/
def whoOperates : OpenQuestion where
  sections := [(.TN, "545.455"), (.TN, "545.454"), (.TN, "541.001")]
  question := "§ 545.454(a) makes the automated driving system, when engaged, \"the operator of \
    the vehicle, including for purposes of assessing compliance with applicable traffic or motor \
    vehicle laws\". Does a person \"operate\" an automated motor vehicle under § 545.455(c)-(d) \
    when it runs without a human driver, and if so who: the authorization holder, the owner, \
    or the person conducting the commercial enterprise?"
  assumed := "Yes: (d) reaches the person who conducts the commercial operation, the one \
    (c)(1) requires to hold the authorization; § 545.454(a) governs traffic-law compliance, not \
    (c) and (d) (`commits`)."

/-- Whether (c) takes in (b) (`violatesC`, `violatesCWithB`, `c_readings_differ`). -/
def cIncorporatesB : OpenQuestion where
  sections := [(.TN, "545.455")]
  question := "§ 545.455(c) applies \"In addition to satisfying the requirements of Subsection \
    (b)\". Is a commercial driverless operation that meets (c)(1)-(2) but fails a condition of \
    (b) operated \"in violation of Subsection (c)\" under (d)?"
  assumed := "No: (d) reaches only a failure of (c)(1) or (c)(2) (`violatesC`)."

/-- Whether a monitor is a human driver (`humanDriver`, `monitor_readings_differ`). -/
def monitorIsHumanDriver : OpenQuestion where
  sections := [(.TN, "545.451"), (.TN, "545.455")]
  question := "Under § 545.451(7), is a natural person in the vehicle who only monitors the \
    vehicle and roadway, without steering, braking or accelerating, one who \"controls all or \
    part of the dynamic driving task\", so that the operation is not \"without a human driver\" \
    under § 545.455(c)?"
  assumed := "Yes: monitoring is part of the task by § 545.451(6)(A)(i), so such a person is a \
    human driver (`humanDriver`)."

/-- The unit of prosecution (`offensesByDay`, `units_differ`). -/
def unitOfProsecution : OpenQuestion where
  sections := [(.TN, "545.455")]
  question := "Under § 545.455(d)-(e), when a person runs several automated motor vehicles in \
    violation of (c) on one day, is that one offense or one per vehicle?"
  assumed := "One per day (`offensesByDay`)."

/-- Level 3 (`level3_gap`). -/
def level3Citation : OpenQuestion where
  sections := [(.TN, "545.454"), (.TN, "521.021")]
  question := "When a Level 3 automated driving system is engaged, § 545.454(a) makes it the \
    operator, but § 545.454(b) and (c) speak only of automated motor vehicles (Level 4 or 5). \
    Who is cited for a traffic violation, and must the person in the driver's seat be licensed?"
  assumed := "This subchapter does not say (`cited454` gives `notSaid`); the license \
    exemption of (c) does not apply (`licenseExempt454`)."

/-- Local commercial vehicle rules (`barred452`, `local_cmv_rule_two_answers`). -/
def localCmvRules : OpenQuestion where
  sections := [(.TN, "545.452"), (.TN, "545.458")]
  question := "§ 545.458(b) requires an automated commercial motor vehicle to operate in \
    accordance with laws \"of this state or a political subdivision of this state governing the \
    operation of a commercial motor vehicle\"; § 545.452(b) forbids a political subdivision to \
    \"impose a franchise or other regulation related to the operation of an automated motor \
    vehicle\". May a city enforce a general commercial vehicle rule, such as a truck route, \
    against an automated truck?"
  assumed := "Yes: § 545.452(b) bars franchises and rules aimed at automated vehicles; general \
    commercial vehicle rules apply through § 545.458(b) (`barred452`)."

/-- A hearing without review (`hearingAvailable`, `hearing_readings_differ`). -/
def hearingWithoutReview : OpenQuestion where
  sections := [(.TN, "545.459"), (.GV, "2001.003")]
  question := "Under § 545.459(k), may an authorization holder who did not ask for review under \
    (h), so that the decision \"becomes a final determination on the 11th day\", still request a \
    contested-case hearing as one \"aggrieved by an action of the department under Subsection \
    (h)\"?"
  assumed := "Yes (`hearingAvailable`)."

/-- The 11th day when the time to ask for review runs past it (`finalOn`,
`finality_before_extended_request`). -/
def finalityAfterExtension : OpenQuestion where
  sections := [(.TN, "545.459"), (.GV, "311.014")]
  question := "§ 545.459(h) gives 10 days to ask for review and makes an unreviewed decision a \
    \"final determination on the 11th day\". When the 10th day is a Saturday, Sunday or legal \
    holiday, Gov't Code § 311.014(b) carries the time to ask past the 11th day. Is an unreviewed \
    decision then final on the 11th day, or on the day after the extended time ends?"
  assumed := "On the 11th day: it is a day the text names, not the last day of a period (`finalOn`)."

/-- What a § 545.459 sanction stops (`reaches459`, `sanction_reach_differs`). -/
def sanctionScope : OpenQuestion where
  sections := [(.TN, "545.459"), (.TN, "545.456")]
  question := "A § 545.459 sanction suspends, revokes or cancels \"the authorization issued under \
    this subchapter for the vehicle\". § 545.456(c) issues one authorization to an applicant for \
    its automated motor vehicles. Does a § 545.459 sanction stop only the vehicle found not in safe condition, \
    or the holder's whole authorization?"
  assumed := "Only the vehicle named (`reaches459`)."

theorem whoOperates_settled : Settled whoOperates := sorry
theorem cIncorporatesB_settled : Settled cIncorporatesB := sorry
theorem monitorIsHumanDriver_settled : Settled monitorIsHumanDriver := sorry
theorem unitOfProsecution_settled : Settled unitOfProsecution := sorry
theorem level3Citation_settled : Settled level3Citation := sorry
theorem localCmvRules_settled : Settled localCmvRules := sorry
theorem hearingWithoutReview_settled : Settled hearingWithoutReview := sorry
theorem sanctionScope_settled : Settled sanctionScope := sorry
theorem finalityAfterExtension_settled : Settled finalityAfterExtension := sorry

end CaseLaw

end TxLaw.Rules.TN.AutomatedMotorVehicles
