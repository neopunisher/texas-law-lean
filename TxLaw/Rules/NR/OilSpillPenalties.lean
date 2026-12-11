import TxLaw.Rules.Core

/-!
# Natural Resources Code § 40.251: coastal oil spill penalties

Written from the official text as downloaded (current through 2025), in three passes:

1. **Types** – the facts § 40.251 asks about: who failed to notify, how long and
   how much oil was discharged, what the fund spent, the violations of
   Subchapters C–E and how many days each lasted, the false statement.
2. **The text, clause by clause** – one definition per subdivision, named after it.
3. **Statements and proofs** – what follows from the text as written.

Money is in cents (`100_00` is $100). Time is in whole days. A barrel is
42 United States gallons at 60 degrees Fahrenheit (§ 40.003(1)), counted here in
whole barrels.

What is modelled: the Class A misdemeanors of (a)(1)–(6) and (b)(2) and the third
degree felony of (e); the civil penalty ranges of (b)(1) (by kind of person), (c)
(per day or per barrel), (d) (per day or three times the fund's costs) and (f)
(per violation per day, with the $125,000 maximum); the defense of (g) and the
§ 40.204 defenses brought in by (h).

What the text leaves open is stated, not settled quietly:
* (c) and (d) each give two measures joined by "or", and neither measure is
  always the larger (`c_or_gives_two_maximums`, `d_or_gives_two_maximums`). Nor
  does the text say who picks the measure. The chosen reading (either measure,
  floor with the per-day measure only) leaves (c)'s $250 floor with no effect
  (`c_floor_never_binds`) and the allowed amounts with a hole (`c_allowed_has_gap`),
  which sits uneasily with Gov't Code § 311.021(2).
* (f) does not say whether "a maximum of $125,000" caps each violation or the
  whole of a person's (f) exposure (`f_cap_readings_differ`).
* (f)'s floor of $100 for each day can exceed its $125,000 maximum, leaving no
  amount that satisfies both (`f_floor_can_exceed_cap`).
* (a)(4) and (e) overlap: one fraudulent discharge report can be a Class A
  misdemeanor under (a)(4) and a third degree felony under (e)
  (`a4_and_e_overlap`).
* (g) speaks of "a criminal offense under Subchapter C, D, or E", but § 40.251
  sits in Subchapter F and no section of Subchapters C–E creates an offense. The
  (b) notice duty is itself imposed by § 40.101(a)(1), in Subchapter C, so (b)(2)
  has as good a claim to (g) as (a) does (`CaseLaw.gScope`).
Each choice a definition makes is marked "**A choice:**" and listed in `CaseLaw`.

Not modelled: whether a discharge is "unauthorized" or a "harmful quantity"
(§ 40.003(8), (12), (26)); who is a "person responsible" or "person in charge"
(§ 40.003(19)–(20)), which are inputs; what "immediate" notification means; the
content of the provisions of Subchapters C–E whose violation (a) and (f) punish;
fractions of a barrel or of a day; the factors the commissioner weighs under
§ 40.252; whether penalties under (b)(1), (c), (d) and (f) stack for the same
conduct (§ 40.253 makes the subchapter cumulative only "of all other" penalties);
punishment of an organization for an offense (Penal Code § 12.51). This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.NR.OilSpillPenalties

/-! ## 1. Types -/

/-- The two kinds of person (b)(1) prices differently. -/
inductive PersonKind where
  /-- "an individual" -/
  | individual
  /-- "a corporation, partnership, association, or other entity" -/
  | entity
  deriving DecidableEq, Repr

/-- What (b) asks about a failure to notify. -/
structure Notice where
  /-- (b): "a person responsible for an unauthorized discharge of oil or the person
  in charge of any vessel or terminal facility from or at which" it emanates. -/
  responsibleOrInCharge : Bool := true
  /-- (b): "who knows or has reason to know of the discharge". -/
  knewOrHadReasonToKnow : Bool := true
  /-- (b): gave "immediate notification of the discharge to the commissioner". -/
  notifiedImmediately : Bool := false
  /-- (b)(1): individual or entity. -/
  kind : PersonKind := .individual
  deriving DecidableEq, Repr

/-- What (c), (d) and (h) ask about a discharge and the person responsible for it. -/
structure Discharge where
  /-- (c): "each day of the discharge". -/
  days : Nat := 0
  /-- (c): barrels "of oil discharged" (42 gallons each, § 40.003(1)). -/
  barrels : Nat := 0
  /-- (d): "without sufficient cause fails to abate, contain, and remove pollution". -/
  failedToAbate : Bool := false
  /-- (d): "each day the pollution is not abated, contained, and removed". -/
  daysNotAbated : Nat := 0
  /-- (d): "the costs incurred by the fund as a result of the discharge", in cents. -/
  fundCosts : Nat := 0
  /-- (h): the person proves a defense under § 40.204 (the discharge resulted
  solely from war or terrorism, an act of government, an unforeseeable natural
  occurrence, or a qualifying third party's act). -/
  defense40204 : Bool := false
  deriving DecidableEq, Repr

/-- A false statement, for (a)(4) and (e). -/
structure Statement where
  /-- (a)(4), (e): "material". -/
  material : Bool := true
  /-- (a)(4), (e): "with a fraudulent intent". -/
  fraudulentIntent : Bool := true
  /-- (a)(4): "in an application". -/
  inApplication : Bool := false
  /-- (a)(4) "report"; (e) "reporting any information". -/
  inReport : Bool := false
  /-- (e): "in filing a claim". -/
  inClaim : Bool := false
  /-- (e): the information concerns "an actual or threatened unauthorized discharge of oil". -/
  concernsDischarge : Bool := false
  /-- (e): made "in response to the requirements of this chapter". -/
  requiredByChapter : Bool := false
  deriving DecidableEq, Repr

/-- What (a), (e) and (g) ask about the conduct charged. -/
structure Conduct where
  /-- (a): the person "intentionally" commits the act. -/
  intentional : Bool := true
  /-- (a): the act is "in violation of Subchapter C, D, or E". -/
  violatesCDE : Bool := true
  /-- (a)(1): operating a terminal facility or vessel without a discharge prevention and response plan. -/
  noPlan : Bool := false
  /-- (a)(2): operating without establishing and maintaining financial responsibility. -/
  noFinancialResponsibility : Bool := false
  /-- (a)(3): "causing, allowing, or permitting an unauthorized discharge of oil". -/
  causedDischarge : Bool := false
  /-- (a)(4), (e): the false statement, if any. -/
  statement : Option Statement := none
  /-- (a)(5): the person in charge took the vessel from the commissioner's
  jurisdiction "prior to proving financial responsibility". -/
  tookVesselAway : Bool := false
  /-- (a)(6): leaving, abandoning or maintaining a wrecked, derelict, or
  substantially dismantled structure or vessel. -/
  derelict : Bool := false
  /-- (g): "committed pursuant to response or cleanup operations". -/
  responseOperation : Bool := false
  /-- (g): "authorized by the national contingency plan, by a discharge response
  plan required under this chapter, or by an authorized federal or state official". -/
  authorized : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (a), opening words: "intentionally commits any of the following acts in
violation of Subchapter C, D, or E". -/
def a (c : Conduct) (act : Bool) : Bool := c.intentional && c.violatesCDE && act

/-- (a)(1): "operating a terminal facility or vessel without a discharge
prevention and response plan". -/
def a1 (c : Conduct) : Bool := a c c.noPlan

/-- (a)(2): operating "without establishing and maintaining financial responsibility". -/
def a2 (c : Conduct) : Bool := a c c.noFinancialResponsibility

/-- (a)(3): "causing, allowing, or permitting an unauthorized discharge of oil". -/
def a3 (c : Conduct) : Bool := a c c.causedDischarge

/-- (a)(4): "making a material false statement with a fraudulent intent in an
application or report". -/
def a4 (c : Conduct) : Bool :=
  match c.statement with
  | some s => a c (s.material && s.fraudulentIntent && (s.inApplication || s.inReport))
  | none => false

/-- (a)(5): the person in charge "taking the vessel from the jurisdiction of the
commissioner prior to proving financial responsibility". -/
def a5 (c : Conduct) : Bool := a c c.tookVesselAway

/-- (a)(6): "leaving, abandoning, or maintaining" a wrecked, derelict, or
substantially dismantled structure or vessel in a listed place. -/
def a6 (c : Conduct) : Bool := a c c.derelict

/-- (b), opening words: knows or has reason to know of the discharge "and who
fails to give immediate notification of the discharge to the commissioner". -/
def b (n : Notice) : Bool :=
  n.responsibleOrInCharge && n.knewOrHadReasonToKnow && !n.notifiedImmediately

/-- (b)(1): "not less than $500". -/
def b1Min : Nat := 500_00

/-- (b)(1): "nor more than $250,000 for an individual or $500,000 for a
corporation, partnership, association, or other entity". -/
def b1Max : PersonKind → Nat
  | .individual => 250_000_00
  | .entity => 500_000_00

/-- (b)(1): may a civil penalty of `p` cents be imposed? **A choice:** the
§ 40.204 defenses brought in by (h) bar this penalty too; see `CaseLaw.hScope`. -/
def b1Allows (n : Notice) (defense40204 : Bool) (p : Nat) : Bool :=
  b n && !defense40204 && b1Min ≤ p && p ≤ b1Max n.kind

/-- (c), first measure: "not less than $250 nor more than $25,000 for each day of
the discharge" — the floor. -/
def cDayMin (d : Discharge) : Nat := 250_00 * d.days

/-- (c), first measure — the ceiling. -/
def cDayMax (d : Discharge) : Nat := 25_000_00 * d.days

/-- (c), second measure: "or not more than $1,000 per barrel of oil discharged". -/
def cBarrelMax (d : Discharge) : Nat := 1_000_00 * d.barrels

/-- `p` fits the per-day measure of (c). -/
def cPerDay (d : Discharge) (p : Nat) : Bool := cDayMin d ≤ p && p ≤ cDayMax d

/-- `p` fits the per-barrel measure of (c), which states no floor. -/
def cPerBarrel (d : Discharge) (p : Nat) : Bool := p ≤ cBarrelMax d

/-- (c), with (h). **A choice:** "or" lets the assessor use either measure, so a
penalty is allowed if it fits one of them; the $250 floor goes with the per-day
measure only, since the per-barrel words state none. Consequence: the floor never
binds — $0 always fits the per-barrel measure, so any discharge without a
§ 40.204 defense may be fined nothing (`c_floor_never_binds`) — and the allowed
amounts can have a hole (`c_allowed_has_gap`). Gov't Code § 311.021(2) presumes
"the entire statute is intended to be effective", which weighs against a reading
that gives the floor no work to do. See `CaseLaw.orMeasures`. -/
def cAllows (d : Discharge) (p : Nat) : Bool :=
  !d.defense40204 && (cPerDay d p || cPerBarrel d p)

/-- The largest (c) penalty under the chosen reading: the greater measure. -/
def cMax (d : Discharge) : Nat :=
  if d.defense40204 then 0 else max (cDayMax d) (cBarrelMax d)

/-- The other reading of (c)'s "or": both ceilings bind, so the lesser governs.
This treats "or" conjunctively, departing from its ordinary disjunctive sense; it
is recorded for comparison, not adopted. See `CaseLaw.orMeasures`. -/
def cMaxLesser (d : Discharge) : Nat :=
  if d.defense40204 then 0 else min (cDayMax d) (cBarrelMax d)

/-- (d), first measure: "not more than $25,000 for each day the pollution is not
abated, contained, and removed". -/
def dDayMax (d : Discharge) : Nat := 25_000_00 * d.daysNotAbated

/-- (d), second measure: "or not more than three times the costs incurred by the fund". -/
def dTreble (d : Discharge) : Nat := 3 * d.fundCosts

/-- The largest (d) penalty. **A choice:** as in (c), the greater measure. -/
def dMax (d : Discharge) : Nat :=
  if d.failedToAbate && !d.defense40204 then max (dDayMax d) (dTreble d) else 0

/-- The other reading of (d)'s "or": both ceilings bind, so the lesser governs.
Like `cMaxLesser`, this treats "or" conjunctively, departing from its ordinary
disjunctive sense; recorded for comparison, not adopted. -/
def dMaxLesser (d : Discharge) : Nat :=
  if d.failedToAbate && !d.defense40204 then min (dDayMax d) (dTreble d) else 0

/-- (e): "with a fraudulent intent makes or causes to be made any material false
statement in filing a claim or reporting any information concerning an actual or
threatened unauthorized discharge of oil in response to the requirements of this
chapter". **A choice:** "concerning ... discharge" and "in response to the
requirements" are read as qualifying the reporting branch only; a claim is
caught whatever it concerns. -/
def e (c : Conduct) : Bool :=
  match c.statement with
  | some s => s.material && s.fraudulentIntent &&
      (s.inClaim || (s.inReport && s.concernsDischarge && s.requiredByChapter))
  | none => false

/-- Days of violation, added over a list of violations (one entry per violation). -/
def totalDays : List Nat → Nat
  | [] => 0
  | n :: ns => n + totalDays ns

/-- (f): "a maximum of $125,000". -/
def fCap : Nat := 125_000_00

/-- (f): "not less than $100 ... per violation for each day of violation". -/
def fFloor (vs : List Nat) : Nat := 100_00 * totalDays vs

/-- (f): "nor more than $10,000 per violation for each day of violation", before the cap. -/
def fUncapped (vs : List Nat) : Nat := 10_000_00 * totalDays vs

/-- (f), cap on the whole: "not to exceed a maximum of $125,000" limits all of a
person's (f) penalties together. -/
def fMaxAggregate (vs : List Nat) : Nat := min fCap (fUncapped vs)

/-- (f), cap per violation: each violation's days are capped separately, then added. -/
def fMaxPerViolation : List Nat → Nat
  | [] => 0
  | n :: ns => min fCap (10_000_00 * n) + fMaxPerViolation ns

/-- The largest (f) penalty. **A choice:** the aggregate reading; it is the one
under which "a maximum of $125,000" is the most a person faces under (f). See
`CaseLaw.fCapScope` and `f_cap_readings_differ`. -/
def fMax (vs : List Nat) : Nat := fMaxAggregate vs

/-- (f): may a penalty of `p` cents be imposed? **A choice:** where the $100 daily
floor would exceed the maximum, the maximum controls and the floor gives way to
it. See `CaseLaw.fFloorAboveCap` and `f_floor_can_exceed_cap`. -/
def fAllows (vs : List Nat) (p : Nat) : Bool :=
  min (fFloor vs) (fMax vs) ≤ p && p ≤ fMax vs

/-- (g): "a defense to prosecution ... that the conduct complained of was
committed pursuant to response or cleanup operations and was authorized" by the
national contingency plan, a required plan, or an authorized official. -/
def g (c : Conduct) : Bool := c.responseOperation && c.authorized

/-- (a)(1)–(6): any of them. -/
def aAny (c : Conduct) : Bool := a1 c || a2 c || a3 c || a4 c || a5 c || a6 c

/-- Offenses the conduct makes out, each with its grade: (a) and (b)(2) Class A
misdemeanors, (e) a third degree felony. **A choice:** the (g) defense is applied
to the (a) offenses, which are expressly "in violation of Subchapter C, D, or E",
and not to (b)(2) or (e). See `CaseLaw.gScope`. -/
def offenses (c : Conduct) (n : Notice) : List Grade :=
  (if aAny c && !g c then [.classA] else []) ++
  (if b n then [.classA] else []) ++
  (if e c then [.third] else [])

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.NR, "40.251"), (.NR, "40.003"), (.NR, "40.101"), (.NR, "40.204"), (.NR, "40.252"),
   (.NR, "40.253"), (.PE, "12.21"), (.PE, "12.34"), (.GV, "311.021"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### (b)(1): failure to notify -/

/-- The $500 floor applies to both kinds of person, and an entity can be fined
an amount an individual cannot. -/
theorem b1_entity_band_wider :
    b1Allows {} false 300_000_00 = false ∧
    b1Allows { kind := .entity } false 300_000_00 = true ∧
    b1Allows { kind := .entity } false 400_00 = false := by decide

/-! ### (c): discharge, per day or per barrel -/

/-- The per-day ceiling is the larger exactly when the average is at most 25
barrels a day. -/
theorem c_per_day_larger_iff (d : Discharge) :
    cBarrelMax d ≤ cDayMax d ↔ d.barrels ≤ 25 * d.days := by
  simp only [cBarrelMax, cDayMax]
  omega

/-- **(c)'s "or" gives two maximums.** A 10-day discharge of 100 barrels: the
greater measure allows $250,000, the lesser $100,000. -/
theorem c_or_gives_two_maximums :
    ∃ d : Discharge, cMax d = 250_000_00 ∧ cMaxLesser d = 100_000_00 :=
  ⟨{ days := 10, barrels := 100 }, by simp [cMax, cMaxLesser, cDayMax, cBarrelMax]⟩

/-- Neither measure is always the larger: one day, 100 barrels puts the
per-barrel ceiling ($100,000) above the per-day ($25,000). -/
theorem c_neither_measure_dominates :
    (∃ d : Discharge, cBarrelMax d < cDayMax d) ∧ (∃ d : Discharge, cDayMax d < cBarrelMax d) :=
  ⟨⟨{ days := 10, barrels := 100 }, by simp [cDayMax, cBarrelMax]⟩,
   ⟨{ days := 1, barrels := 100 }, by simp [cDayMax, cBarrelMax]⟩⟩

/-- **Under the chosen reading (c)'s $250 floor never binds.** However long or
large the discharge, $0 fits the per-barrel measure, so unless a § 40.204 defense
is proved a penalty of nothing is allowed: a 30-day, 10,000-barrel spill included.
This is a consequence of the choice in `cAllows`, not of the words alone; see
`CaseLaw.orMeasures` and Gov't Code § 311.021(2). -/
theorem c_floor_never_binds (d : Discharge) (h : d.defense40204 = false) :
    cAllows d 0 = true := by
  simp [cAllows, cPerBarrel, h]

/-- **Under the chosen reading the allowed (c) amounts have a hole.** For a
10-day, 1-barrel discharge, $0 to $1,000 fits the per-barrel measure and $2,500 to
$250,000 the per-day measure, but $1,500 fits neither. -/
theorem c_allowed_has_gap :
    cAllows { days := 10, barrels := 1 } 0 = true ∧
    cAllows { days := 10, barrels := 1 } 1_500_00 = false ∧
    cAllows { days := 10, barrels := 1 } 2_500_00 = true := by decide

/-- Under the chosen reading nothing above `cMax` is allowed, and `cMax` itself
is allowed unless a § 40.204 defense is proved. -/
theorem cMax_is_greatest (d : Discharge) :
    (∀ p, cAllows d p = true → p ≤ cMax d) ∧
    (d.defense40204 = false → cAllows d (cMax d) = true) := by
  cases hd : d.defense40204 <;>
    simp [cAllows, cPerDay, cPerBarrel, cMax, cDayMin, cDayMax, cBarrelMax, hd]
  · constructor
    · intro p h
      rcases h with ⟨_, h2⟩ | h3
      · have := of_decide_eq_true h2
        omega
      · have := of_decide_eq_true h3
        omega
    · omega

/-! ### (d): failure to abate -/

/-- **(d)'s "or" gives two maximums.** Two days unabated and $1,000,000 of fund
costs: $3,000,000 under the greater measure, $50,000 under the lesser. -/
theorem d_or_gives_two_maximums :
    ∃ d : Discharge, dMax d = 3_000_000_00 ∧ dMaxLesser d = 50_000_00 :=
  ⟨{ failedToAbate := true, daysNotAbated := 2, fundCosts := 1_000_000_00 },
   by simp [dMax, dMaxLesser, dDayMax, dTreble]⟩

/-- Neither (d) measure is always the larger: one day unabated with $1,000 of
fund costs puts the per-day ceiling ($25,000) above treble costs ($3,000). -/
theorem d_neither_measure_dominates :
    (∃ d : Discharge, dTreble d < dDayMax d) ∧ (∃ d : Discharge, dDayMax d < dTreble d) :=
  ⟨⟨{ daysNotAbated := 1, fundCosts := 1_000_00 }, by simp [dDayMax, dTreble]⟩,
   ⟨{ daysNotAbated := 2, fundCosts := 1_000_000_00 }, by simp [dDayMax, dTreble]⟩⟩

/-! ### (f): violations of Subchapters C–E -/

/-- **Under the aggregate reading (`CaseLaw.fCapScope`), the $125,000 maximum
binds from the 13th day of violation.** At 13 days or more in total the per-day
ceilings add to more than $125,000 and the cap is the answer. (Under the
per-violation reading, violations of 6 and 7 days total 13 days and reach
$130,000.) -/
theorem f_cap_binds (vs : List Nat) (h : 13 ≤ totalDays vs) :
    fMax vs = 125_000_00 ∧ 125_000_00 < fUncapped vs := by
  simp only [fMax, fMaxAggregate, fCap, fUncapped]
  omega

/-- Under the aggregate reading (`CaseLaw.fCapScope`), up to 12 days of
violation in total the cap does not bind. -/
theorem f_cap_idle (vs : List Nat) (h : totalDays vs ≤ 12) :
    fMax vs = 10_000_00 * totalDays vs := by
  simp only [fMax, fMaxAggregate, fCap, fUncapped]
  omega

/-- **(f) does not say what the $125,000 caps.** Two violations of 10 days each:
$125,000 if the cap is on the whole, $200,000 if it is on each violation. -/
theorem f_cap_readings_differ :
    fMaxAggregate [10, 10] = 125_000_00 ∧ fMaxPerViolation [10, 10] = 200_000_00 := by
  simp [fMaxAggregate, fMaxPerViolation, fCap, fUncapped, totalDays]

/-- The aggregate reading is never the higher one. -/
theorem f_aggregate_le_perViolation (vs : List Nat) : fMaxAggregate vs ≤ fMaxPerViolation vs := by
  induction vs with
  | nil => simp [fMaxAggregate, fMaxPerViolation, fUncapped, totalDays]
  | cons n ns ih =>
    simp only [fMaxAggregate, fUncapped, fCap, totalDays, fMaxPerViolation] at *
    omega

/-- With one violation the two readings agree. -/
theorem f_one_violation_agrees (n : Nat) : fMaxAggregate [n] = fMaxPerViolation [n] := by
  simp [fMaxAggregate, fMaxPerViolation, fUncapped, totalDays]

/-- **(f)'s floor can exceed its maximum.** A single violation lasting 1,251 days
has a floor of $125,100 ($100 a day), above the $125,000 maximum under either
reading of the cap: no amount satisfies both words. At 1,250 days they meet. -/
theorem f_floor_can_exceed_cap :
    (∀ p, ¬ (fFloor [1251] ≤ p ∧ p ≤ fMaxPerViolation [1251])) ∧
    fFloor [1250] = fMaxAggregate [1250] := by
  simp [fFloor, fMaxPerViolation, fMaxAggregate, fCap, fUncapped, totalDays]
  omega

/-- Under the chosen reading (cap controls) there is always a lawful amount:
the maximum itself. -/
theorem f_always_some_amount (vs : List Nat) : fAllows vs (fMax vs) = true := by
  simp [fAllows, Nat.min_le_right]

/-! ### Criminal offenses -/

/-- A fraudulent report of a discharge, made as the chapter requires, intentionally
and in violation of Subchapter C, D, or E. -/
def dischargeReport : Conduct :=
  { statement := some { inReport := true, concernsDischarge := true, requiredByChapter := true } }

/-- **(a)(4) and (e) overlap.** The same fraudulent discharge report is a Class A
misdemeanor under (a)(4) and a third degree felony under (e). Section 40.251 does
not say which governs. Penal statutes that overlap may both be charged; if a
court found them irreconcilable, Gov't Code § 311.026(b) would favor the more
special provision, and which of the two that is the text does not make plain. -/
theorem a4_and_e_overlap :
    a4 dischargeReport = true ∧ e dischargeReport = true ∧
    offenses dischargeReport {notifiedImmediately := true} = [.classA, .third] := by decide

/-- Neither of (a)(4) and (e) contains the other: a false permit application is
(a)(4) only; a false claim made without any violation of Subchapters C–E is (e) only. -/
theorem a4_e_neither_contains :
    (∃ c : Conduct, a4 c = true ∧ e c = false) ∧ (∃ c : Conduct, e c = true ∧ a4 c = false) :=
  ⟨⟨{ statement := some { inApplication := true } }, by decide⟩,
   ⟨{ violatesCDE := false, statement := some { inClaim := true } }, by decide⟩⟩

/-- An illustration of the choice recorded in `CaseLaw.gScope`, not a finding
about the law: in `offenses` the (g) defense removes an (a) offense but not the
(b)(2) failure to notify. -/
theorem g_chosen_scope_example :
    offenses { causedDischarge := true, responseOperation := true, authorized := true } {} =
      [.classA] ∧
    offenses { causedDischarge := true, responseOperation := true, authorized := true }
      { notifiedImmediately := true } = [] := by decide

/-! ### Worked cases -/

-- A 2-day spill of 300 barrels: per-day ceiling $50,000, per-barrel $300,000.
example : cMax { days := 2, barrels := 300 } = 300_000_00 := by
  simp [cMax, cDayMax, cBarrelMax]
-- The same spill with a § 40.204 defense proved: nothing under (c).
example : cMax { days := 2, barrels := 300, defense40204 := true } = 0 := by simp [cMax]
-- Three violations of 2, 3 and 4 days: 9 days, so $90,000; the cap is idle.
example : fMax [2, 3, 4] = 90_000_00 := by simp [fMax, fMaxAggregate, fCap, fUncapped, totalDays]
-- An entity that never notified: $500 to $500,000.
example : b1Allows { kind := .entity } false 500_00 = true := by decide
-- Failing to notify is Class A whether or not anything else is charged.
example : offenses {} {} = [.classA] := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `cAllows`, `cMax`, `dMax` depend on this (`c_or_gives_two_maximums`,
`d_or_gives_two_maximums`, `c_floor_never_binds`, `c_allowed_has_gap`). -/
def orMeasures : OpenQuestion where
  sections := [(.NR, "40.251"), (.GV, "311.021")]
  question := "In § 40.251(c) ('$25,000 for each day ... or not more than $1,000 per barrel') and \
    (d) ('$25,000 for each day ... or not more than three times the costs incurred by the fund'), \
    does 'or' let the assessor use whichever measure gives the larger maximum, or do both ceilings \
    bind (reading 'or' as 'and')? Which measure applies to a given discharge, and who picks it: \
    the assessor, or the facts (for example, whether the barrels discharged can be measured)? \
    Does (c)'s $250 daily floor apply when the per-barrel measure is used? If it does not, $0 \
    always fits the per-barrel measure and the floor never has effect, which Gov't Code \
    § 311.021(2) ('the entire statute is intended to be effective') weighs against."
  assumed := "Either measure may be used at the assessor's option, so the greater ceiling governs \
    (`cMax`, `dMax`), and (c)'s $250 floor applies only to the per-day measure (`cAllows`); \
    consequently the floor never binds (`c_floor_never_binds`) and the allowed amounts can have \
    a hole (`c_allowed_has_gap`)."

/-- `fMax` and `f_cap_binds` depend on this (`f_cap_readings_differ`). -/
def fCapScope : OpenQuestion where
  sections := [(.NR, "40.251")]
  question := "Does § 40.251(f)'s 'not to exceed a maximum of $125,000' cap each violation's \
    accumulated daily penalties, or all of a person's (f) penalties together?"
  assumed := "All together (`fMaxAggregate`), not per violation (`fMaxPerViolation`)."

/-- `fAllows` depends on this (`f_floor_can_exceed_cap`). -/
def fFloorAboveCap : OpenQuestion where
  sections := [(.NR, "40.251")]
  question := "When § 40.251(f)'s floor of $100 per violation for each day of violation adds \
    up to more than the $125,000 maximum (1,251 or more days), which yields?"
  assumed := "The maximum controls; the floor gives way to it (`fAllows`)."

/-- `b1Allows`, `cAllows`, `cMax`, `dMax` depend on this. -/
def hScope : OpenQuestion where
  sections := [(.NR, "40.251"), (.NR, "40.204")]
  question := "Do the § 40.204 defenses, made by § 40.251(h) defenses 'to the assessment of \
    penalties under this chapter for any unauthorized discharge of oil', bar the (b)(1) \
    failure-to-notify penalty as well as the (c) and (d) penalties, and do they reach the \
    criminal offenses?"
  assumed := "They bar the civil penalties of (b)(1), (c) and (d) (`b1Allows`, `cAllows`, \
    `dMax`) and not the (f) penalties or the criminal offenses (`offenses`)."

/-- `offenses` depends on this (`g_chosen_scope_example`). -/
def gScope : OpenQuestion where
  sections := [(.NR, "40.251"), (.NR, "40.101")]
  question := "§ 40.251(g) is a defense to 'a criminal offense under Subchapter C, D, or E', but \
    the offenses are set out in § 40.251, in Subchapter F. Which offenses does (g) reach? \
    (a)(1)-(6) are expressly acts 'in violation of Subchapter C, D, or E'; but the duty whose \
    breach is the (b)(2) offense, to 'immediately notify the commissioner', is imposed by \
    § 40.101(a)(1), in Subchapter C, so (b)(2) is as arguably an offense arising under \
    Subchapter C."
  assumed := "The offenses of (a)(1)-(6) only; not (b)(2) or (e) (`offenses`)."

/-- `e` depends on this. -/
def eClaimScope : OpenQuestion where
  sections := [(.NR, "40.251")]
  question := "In § 40.251(e), do 'concerning an actual or threatened unauthorized discharge of \
    oil' and 'in response to the requirements of this chapter' qualify 'filing a claim' as well as \
    'reporting any information'?"
  assumed := "They qualify only the reporting branch; any material false statement in filing a \
    claim, with fraudulent intent, is caught (`e`)."

theorem orMeasures_settled : Settled orMeasures := sorry
theorem fCapScope_settled : Settled fCapScope := sorry
theorem fFloorAboveCap_settled : Settled fFloorAboveCap := sorry
theorem hScope_settled : Settled hScope := sorry
theorem gScope_settled : Settled gScope := sorry
theorem eClaimScope_settled : Settled eClaimScope := sorry

end CaseLaw

end TxLaw.Rules.NR.OilSpillPenalties
