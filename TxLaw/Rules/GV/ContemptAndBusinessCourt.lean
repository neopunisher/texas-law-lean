import TxLaw.Rules.Core

/-!
# Government Code §§ 21.002, 25A.004, 52.046: contempt, the business court, court reporters

Written from the official text, current through 2025.

**Modelled.**

* § 21.002(a)–(h): who may be punished for contempt, the fine and jail limits for
  justice and municipal courts and for all other courts, release of an officer of
  a court and the judge who then decides guilt, coercive confinement, child
  support, the bar for unfunded state programs, and the 18-month limits.
* § 25A.004(a)–(i): the business court's powers, its jurisdiction by amount and
  subject, arbitration, declaratory and injunctive relief, supplemental
  jurisdiction, the exclusions and the count of the amount in controversy, with
  the definitions of § 25A.001 they use ("governmental entity", "publicly traded
  company", "qualified transaction", "managerial official", "derivative
  proceeding").
* § 52.046(a)–(d): an official court reporter's duties and powers, the supreme
  court's rulemaking, and the reporter a county judge must appoint in a contested
  probate matter.

**Dates.** § 25A.004 is applied only to civil actions "commenced on or after
September 1, 2024" (Acts 2023, 88th Leg., ch. 380 (H.B. 19), § 8; Acts 2025,
89th Leg., ch. 912 (H.B. 40), § 72). The text modelled is as H.B. 40 left it.
Before September 1, 2025, when H.B. 40 took effect, courts applied the 2023 text
($10 million in (d), no (d-1) or (i)); that text is not modelled. § 52.046(d)
said "certified shorthand reporter" before September 1, 2021 (H.B. 3774,
§ 17.04). Earlier versions of § 21.002 are not modelled.

**Not modelled.** The limits on contempt that come from case law or the
constitutions (notice and hearing, jury trial for more than six months in the
aggregate, what conduct is contempt). What Code Crim. Proc. art. 42.033 and
Fam. Code ch. 157 then require (§ 21.002(f) only says they apply). Removal,
remand, transfer and venue in the business court (§§ 25A.006, 25A.015) and
appeals (§ 25A.007). Transcripts, fees and the deadline to furnish them
(§ 52.047), which § 52.046(a)(5) adopts with "as provided by this chapter".
Deposition certification is in `TxLaw/Rules/GV/DepositionReporting.lean`.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.ContemptAndBusinessCourt

open TxLaw.Rules

def cites : List (Code × String) :=
  [(.GV, "21.002"), (.GV, "25A.001"), (.GV, "25A.004"), (.GV, "52.001"), (.GV, "52.046"),
   (.GV, "311.005"), (.GV, "311.014"), (.CR, "42.033"), (.FA, "157.001"), (.BC, "15.50"),
   (.BC, "601.001")]

#guard citesExist cites

/-! ## § 21.002: contempt of court -/

/-- (b) and (c) divide courts into two: "a justice court or municipal court",
and every other. -/
inductive ContemptCourt where
  | justice | municipal | other
  deriving DecidableEq, Repr

def justiceOrMunicipal : ContemptCourt → Bool
  | .justice | .municipal => true
  | .other => false

inductive Jail where
  | county | city | otherPlace
  deriving DecidableEq, Repr

/-- (b): "a fine of not more than $500"; (c): "a fine of not more than $100". -/
def fineLimit (c : ContemptCourt) : Cents := if justiceOrMunicipal c then 100_00 else 500_00

/-- The last day a jail term begun on `start` may run to. (b): "not more than
six months"; (c): "not more than three days".

A choice: months are calendar months from the day confinement begins (§ 311.014(c)),
and a term that would end on a weekend or holiday is not extended: § 311.014(b)
extends time to act, and this is a limit on confinement
(`CaseLaw.confinementCounting`). -/
def jailLimitEnd (c : ContemptCourt) (start : Day) : Day :=
  if justiceOrMunicipal c then start.plus 3 else plusMonths start 6

/-- (b): "the county jail"; (c): "the county or city jail". -/
def jailPlaceAllowed (c : ContemptCourt) : Jail → Bool
  | .county => true
  | .city => justiceOrMunicipal c
  | .otherPlace => false

structure JailTerm where
  place : Jail := .county
  start : Day
  /-- The day the contemner is to be, or was, let go. -/
  release : Day
  deriving DecidableEq, Repr

def jailWithin (c : ContemptCourt) (j : JailTerm) : Bool :=
  jailPlaceAllowed c j.place && decide (j.release ≤ jailLimitEnd c j.start)

/-- One punishment for one act of contempt. -/
structure Punishment where
  court : ContemptCourt
  fine : Cents := 0
  jail : Option JailTerm := none
  deriving DecidableEq, Repr

/-- (b) and (c): fine, jail, "or both such a fine and confinement in jail",
each within its own limit.

A choice: the limits are for each act of contempt, not for a whole order that
punishes several (`CaseLaw.limitsPerAct`). -/
def s002bc (p : Punishment) : Bool :=
  decide (p.fine ≤ fineLimit p.court) && p.jail.all (jailWithin p.court)

/-- (b): a court that is neither a justice court nor a municipal court. -/
def s002b (p : Punishment) : Bool := !justiceOrMunicipal p.court && s002bc p

/-- (c): a justice court or municipal court. -/
def s002c (p : Punishment) : Bool := justiceOrMunicipal p.court && s002bc p

#guard s002b { court := .other, fine := 500_00
               jail := some { start := date 2026 1 15, release := date 2026 7 15 } }
#guard !s002b { court := .other, fine := 500_01 }
#guard !s002b { court := .other, jail := some { start := date 2026 1 15, release := date 2026 7 16 } }
#guard !s002b { court := .other, jail := some { place := .city, start := date 2026 1 15, release := date 2026 1 16 } }
#guard s002c { court := .justice, fine := 100_00
               jail := some { place := .city, start := date 2026 1 15, release := date 2026 1 18 } }
#guard !s002c { court := .municipal, fine := 100_01 }
#guard !s002c { court := .municipal, jail := some { start := date 2026 1 15, release := date 2026 1 19 } }

/-- (b) or (c), whichever fits the court. -/
theorem every_court_has_one_limit (p : Punishment) : s002bc p = (s002b p || s002c p) := by
  simp only [s002b, s002c]; cases justiceOrMunicipal p.court <;> simp

/-- A justice or municipal court never has the higher limit. -/
theorem lower_courts_lower_limits (start : Day) :
    fineLimit .justice ≤ fineLimit .other ∧
    jailLimitEnd .justice start ≤ jailLimitEnd .other start := by
  refine ⟨by decide, ?_⟩
  have h := (plusMonths_bounds start).2.2.1.1
  simp only [jailLimitEnd, justiceOrMunicipal, ite_true, Bool.false_eq_true, ite_false,
    Day.le_def, Day.plus] at *
  omega

/-! ### (g): unfunded state programs -/

/-- Who is to be punished. (g) names "an employee or an agency or institution of
this state". A county or city, or its employee, is `other`. -/
inductive Target where
  | stateEmployee | stateAgency | stateInstitution | other
  deriving DecidableEq, Repr

def ofThisState : Target → Bool
  | .stateEmployee | .stateAgency | .stateInstitution => true
  | .other => false

/-- What the person failed to do. -/
inductive Failure where
  /-- "failure to initiate any program" -/
  | initiateProgram
  /-- "or to perform a statutory duty related to that program" -/
  | statutoryDutyOfProgram
  | otherConduct
  deriving DecidableEq, Repr

structure Program where
  target : Target
  failure : Failure
  /-- "a program specifically and adequately funded by the legislature", (g)(2);
  (g)(1) bars punishment "if the legislature has not specifically and adequately
  funded the program". -/
  specificallyAndAdequatelyFunded : Bool
  /-- "a reasonable time has passed to allow implementation" -/
  reasonableTimePassed : Bool
  deriving DecidableEq, Repr

/-- (g): "A court may not punish by contempt" if "(1) ... the legislature has
not specifically and adequately funded the program; or (2) until a reasonable
time has passed to allow implementation of a program specifically and adequately
funded by the legislature." -/
def s002g (g : Program) : Bool :=
  ofThisState g.target && g.failure != .otherConduct &&
    (!g.specificallyAndAdequatelyFunded || !g.reasonableTimePassed)

/-- (a): "Except as provided by Subsection (g), a court may punish for
contempt." `none`: the contempt is not about a program. -/
def s002a (g : Option Program) : Bool := !g.any s002g

def unfunded : Program :=
  { target := .stateAgency, failure := .initiateProgram
    specificallyAndAdequatelyFunded := false, reasonableTimePassed := true }

#guard s002g unfunded && !s002a (some unfunded) && s002a none
#guard s002g { unfunded with specificallyAndAdequatelyFunded := true, reasonableTimePassed := false }
#guard !s002g { unfunded with specificallyAndAdequatelyFunded := true }
#guard !s002g { unfunded with target := .other }
#guard !s002g { unfunded with failure := .otherConduct }

/-! ### (e), (f) and (h): how long a person may be confined -/

/-- (h) distinguishes "criminal contempt" (punishment) from "civil contempt"
(confinement to compel). The section does not say which is which for a given
order; that is a finding. -/
inductive ContemptKind where
  | criminal | civil
  deriving DecidableEq, Repr

structure Confinement where
  court : ContemptCourt := .other
  kind : ContemptKind
  place : Jail := .county
  start : Day
  release : Day
  /-- Days of each earlier period of confinement for criminal contempt "arising
  out of the same matter". -/
  priorCriminalSameMatter : List Nat := []
  /-- Days of each earlier period of confinement for civil contempt arising out
  of the same matter. -/
  priorCivilSameMatter : List Nat := []
  /-- The day the person complied with the order that was the basis of the
  finding, if the person has. -/
  complied : Option Day := none
  /-- The contempt is "disobedience of a court order to make periodic payments
  for the support of a child". -/
  childSupportPayments : Bool := false
  /-- The program, if the contempt is a failure (g) may concern. -/
  program : Option Program := none
  deriving DecidableEq, Repr

/-- (f): the person "is punished by confinement" for disobeying a child support
payment order: Code Crim. Proc. art. 42.033 and Fam. Code ch. 157 apply, and
(h) does not.

A choice: "punished" is confinement for criminal contempt; confinement to
compel payment is (e)'s "confine ... to compel", and (h)(2) still limits it
(`CaseLaw.supportCoercionPunishment`). -/
def s002f (c : Confinement) : Bool := c.childSupportPayments && c.kind == .criminal

/-- The other reading of (f): any confinement for disobeying the payment order,
to compel as well as to punish. -/
def s002f_anyConfinement (c : Confinement) : Bool := c.childSupportPayments

/-- (h)(1): "18 months, including three or more periods of confinement for
contempt arising out of the same matter that equal a cumulative total of 18
months", "if the confinement is for criminal contempt". The last day this period
may run to.

A choice: every earlier period for the same matter counts, two as well as three,
and its days come off the 18 calendar months counted from this period's start
(`CaseLaw.criminalPeriodsAdded`).

A choice: the earlier periods are those "of confinement for contempt", civil as
well as criminal; the words "criminal contempt" pick out the confinement being
limited (`CaseLaw.civilPeriodsCountTowardCriminal`). -/
def s002h1_lastDay (c : Confinement) : Day :=
  (plusMonths c.start 18).minus (c.priorCriminalSameMatter.sum + c.priorCivilSameMatter.sum)

/-- The other reading of (h)(1): only earlier criminal periods come off. -/
def s002h1_lastDay_criminalOnly (c : Confinement) : Day :=
  (plusMonths c.start 18).minus c.priorCriminalSameMatter.sum

/-- (h)(2): "the lesser of 18 months or the period from the date of confinement
to the date the person complies with the court order".

A choice: measured for this period of confinement alone; (h)(2), unlike (h)(1),
says nothing about adding periods (`CaseLaw.civilPeriodsNotAdded`). -/
def s002h2_lastDay (c : Confinement) : Day :=
  match c.complied with
  | some d => (d.later c.start).earlier (plusMonths c.start 18)
  | none => plusMonths c.start 18

/-- (h): "a person may not be confined for contempt of court longer than" (1)
for criminal contempt, (2) for civil contempt. (f) takes its persons out. -/
def s002h (c : Confinement) : Bool :=
  s002f c || decide (c.release ≤ match c.kind with
    | .criminal => s002h1_lastDay c
    | .civil => s002h2_lastDay c)

/-- (e): "Except as provided by Subsection (h), this section does not affect a
court's power to confine a contemner to compel the contemner to obey a court
order."

A choice: so coercive confinement meets no limit of this section but (h): not
(b), (c) or, on the words "does not affect", (g), which forbids only punishing
(`CaseLaw.coerceUnfunded`). -/
def s002e (c : Confinement) : Bool := c.kind == .civil && s002h c

/-- Is this confinement within § 21.002? Punishment must be allowed by (a),
which yields to (g), and meet (b) or (c) and (h); coercion need only meet (h),
by (e). -/
def confinementWithin (c : Confinement) : Bool :=
  match c.kind with
  | .criminal => s002a c.program && jailWithin c.court ⟨c.place, c.start, c.release⟩ && s002h c
  | .civil => s002e c

/-- Jailed to compel, from 15 January 2026. -/
def coercive : Confinement := { kind := .civil, start := date 2026 1 15, release := date 2027 7 15 }

#guard confinementWithin coercive
#guard !confinementWithin { coercive with release := date 2027 7 16 }
-- compliance ends it
#guard !confinementWithin { coercive with complied := some (date 2026 3 1) }
#guard confinementWithin { coercive with release := date 2026 3 1, complied := some (date 2026 3 1) }
#guard s002h2_lastDay { coercive with complied := some (date 2028 1 1) } == date 2027 7 15
-- (e): a justice court's coercive confinement may outlast (c)'s three days
#guard confinementWithin { coercive with court := .justice, release := date 2026 2 15 }

/-- Punishment, six months. -/
def punitive : Confinement := { kind := .criminal, start := date 2026 1 15, release := date 2026 7 15 }

#guard confinementWithin punitive
#guard !confinementWithin { punitive with release := date 2026 7 16 }
-- 17 months and more already served on the same matter leaves little
#guard s002h1_lastDay { punitive with priorCriminalSameMatter := [180, 180, 180] } == date 2026 1 21
#guard !confinementWithin { punitive with priorCriminalSameMatter := [180, 180, 180] }
#guard confinementWithin
  { punitive with release := date 2026 1 21, priorCriminalSameMatter := [180, 180, 180] }
-- earlier coercion on the same matter counts too; the other reading leaves the six months whole
#guard s002h1_lastDay { punitive with priorCivilSameMatter := [540] } == date 2026 1 21
#guard !confinementWithin { punitive with priorCivilSameMatter := [540] }
#guard s002h1_lastDay_criminalOnly { punitive with priorCivilSameMatter := [540] } == date 2027 7 15
-- (f): (h) drops out, (b) does not
#guard s002f { punitive with childSupportPayments := true }
#guard confinementWithin
  { punitive with priorCriminalSameMatter := [600], childSupportPayments := true }
#guard !confinementWithin { punitive with release := date 2026 7 16, childSupportPayments := true }
#guard !s002f { coercive with childSupportPayments := true }

/-- Outside (f), no confinement this section allows runs past 18 calendar
months from its start. -/
theorem never_past_eighteen_months (c : Confinement) (hf : s002f c = false)
    (h : s002h c = true) : c.release ≤ plusMonths c.start 18 := by
  simp only [s002h, hf, Bool.false_or, decide_eq_true_eq] at h
  refine Nat.le_trans h ?_
  cases c.kind with
  | criminal =>
    show (plusMonths c.start 18).n -
      (c.priorCriminalSameMatter.sum + c.priorCivilSameMatter.sum) ≤ (plusMonths c.start 18).n
    omega
  | civil =>
    show (s002h2_lastDay c).n ≤ (plusMonths c.start 18).n
    unfold s002h2_lastDay
    cases c.complied with
    | none => exact Nat.le_refl _
    | some d => exact Day.earlier_le _ _

/-- The two readings of (f) differ on a person jailed two years to compel child
support: this file bars it under (h)(2); the other reading takes (h) away. -/
theorem support_readings_differ :
    let c := { coercive with release := date 2028 1 15, childSupportPayments := true }
    confinementWithin c = false ∧ s002f c = false ∧ s002f_anyConfinement c = true := by decide

/-- A state employee who has not started the unfunded program. An agency or
institution cannot itself be jailed. -/
def unfundedEmployee : Program := { unfunded with target := .stateEmployee }

#guard !confinementWithin { punitive with program := some unfundedEmployee }
#guard confinementWithin { coercive with program := some unfundedEmployee }

/-- **For one and the same program (g) and (e) give two answers**: where (g)
applies, no confinement to punish is allowed, while confinement to compel is
measured as if there were no program. -/
theorem unfunded_punishment_barred_coercion_untouched (c : Confinement) (g : Program)
    (hg : s002g g = true) :
    (c.kind = .criminal → confinementWithin { c with program := some g } = false) ∧
    (c.kind = .civil →
      confinementWithin { c with program := some g } =
        confinementWithin { c with program := none }) := by
  constructor
  · intro hk
    simp [confinementWithin, hk, s002a, hg]
  · intro hk
    simp only [confinementWithin, hk]
    rfl

/-! ### (d): an officer of the court -/

structure OfficerContempt where
  /-- "An officer of a court" (undefined here). -/
  officerOfCourt : Bool
  /-- "held in contempt by a trial court" -/
  heldByTrialCourt : Bool
  /-- "on proper motion" -/
  properMotion : Bool
  /-- "filed in the offended court" -/
  filedInOffendedCourt : Bool
  deriving DecidableEq, Repr

/-- (d), first sentence: released "on his own personal recognizance pending a
determination of his guilt or innocence". -/
def s002d_release (o : OfficerContempt) : Bool :=
  o.officerOfCourt && o.heldByTrialCourt && o.properMotion && o.filedInOffendedCourt

/-- (d), second sentence: another judge "to determine the guilt or innocence of
the officer of the court".

A choice: the sentence states no motion, so none is needed for it
(`CaseLaw.otherJudgeNoMotion`). -/
def s002d_otherJudge (o : OfficerContempt) : Bool := o.officerOfCourt && o.heldByTrialCourt

structure Assigned where
  /-- Assigned by "the presiding judge of the administrative judicial region in
  which the alleged contempt occurred". -/
  byPresidingJudgeOfThatRegion : Bool
  /-- "a judge who is subject to assignment by the presiding judge" -/
  subjectToAssignment : Bool
  judgeOfOffendedCourt : Bool
  deriving DecidableEq, Repr

/-- (d): may this judge determine the officer's guilt? -/
def s002d_mayDetermine (a : Assigned) : Bool :=
  a.byPresidingJudgeOfThatRegion && a.subjectToAssignment && !a.judgeOfOffendedCourt

def lawyer : OfficerContempt :=
  { officerOfCourt := true, heldByTrialCourt := true, properMotion := true, filedInOffendedCourt := true }

#guard s002d_release lawyer && s002d_otherJudge lawyer
#guard !s002d_release { lawyer with properMotion := false }
#guard s002d_otherJudge { lawyer with properMotion := false }
#guard !s002d_release { lawyer with officerOfCourt := false }
#guard s002d_mayDetermine ⟨true, true, false⟩ && !s002d_mayDetermine ⟨true, true, true⟩
#guard !s002d_mayDetermine ⟨false, true, false⟩ && !s002d_mayDetermine ⟨true, false, false⟩

/-! ## § 25A.004: the business court -/

/-- The date H.B. 19 (§ 8) and H.B. 40 (§ 72) apply from: civil actions
"commenced on or after September 1, 2024". -/
def reachesAction (commenced : Day) : Bool := decide (date 2024 9 1 ≤ commenced)

#guard reachesAction (date 2024 9 1) && !reachesAction (date 2024 8 31)

/-! ### Definitions of § 25A.001 -/

inductive GovKind where
  | thisState
  /-- "including a municipality, a county, or any kind of district" -/
  | politicalSubdivision
  | notGovernmental
  deriving DecidableEq, Repr

structure Party where
  gov : GovKind := .notGovernmental
  /-- "voting equity securities are listed on a national securities exchange
  registered with the United States Securities and Exchange Commission" -/
  listedOnNationalExchange : Bool := false
  /-- "majority owned or controlled by such an entity" -/
  majorityOwnedByListed : Bool := false
  deriving DecidableEq, Repr

/-- § 25A.001(6): "Governmental entity". -/
def s001_6 (p : Party) : Bool := p.gov == .thisState || p.gov == .politicalSubdivision

/-- § 25A.001(13): "Publicly traded company". -/
def s001_13 (p : Party) : Bool := p.listedOnNationalExchange || p.majorityOwnedByListed

#guard s001_6 { gov := .politicalSubdivision } && !s001_6 {}
#guard s001_13 { majorityOwnedByListed := true } && !s001_13 {}

structure Transaction where
  /-- "a transaction involving a loan or an advance of money or credit by a bank,
  credit union, or savings and loan institution" -/
  bankLoanOrAdvance : Bool := false
  /-- (A): aggregate value of consideration paid, received or owed. -/
  consideration : Cents := 0
  /-- (B): aggregate value of money or credit lent, advanced, borrowed or received. -/
  moneyOrCredit : Cents := 0
  deriving DecidableEq, Repr

/-- § 25A.001(14): "Qualified transaction": "at least $5 million" under (A) or (B). -/
def s001_14 (t : Transaction) : Bool :=
  !t.bankLoanOrAdvance &&
    (decide (5_000_000_00 ≤ t.consideration) || decide (5_000_000_00 ≤ t.moneyOrCredit))

#guard s001_14 { consideration := 5_000_000_00 } && !s001_14 { consideration := 4_999_999_99 }
#guard s001_14 { moneyOrCredit := 5_000_000_00 }
#guard !s001_14 { consideration := 9_000_000_00, bankLoanOrAdvance := true }

/-- A person's position in an organization. -/
inductive Role where
  | owner | controllingPerson | governingPerson | officer | otherPerson
  deriving DecidableEq, Repr

/-- § 25A.001(8): "a governing person or officer". -/
def s001_8 : Role → Bool
  | .governingPerson | .officer => true
  | _ => false

/-- "an owner, controlling person, or managerial official", (b)(4) and (5). -/
def insider (r : Role) : Bool := r == .owner || r == .controllingPerson || s001_8 r

#guard insider .officer && insider .owner && !insider .otherPerson

inductive EntityForm where
  | corporation | limitedLiabilityCompany | limitedPartnership | otherForm
  deriving DecidableEq, Repr

/-- § 25A.001(2): a civil action "brought in the right of" a corporation, LLC or
limited partnership, "to the extent provided by the Business Organizations
Code". -/
def s001_2 (inRightOf : EntityForm) (providedByBOC : Bool) : Bool :=
  inRightOf != .otherForm && providedByBOC

#guard s001_2 .corporation true && !s001_2 .otherForm true && !s001_2 .corporation false

/-! ### (b): the organization actions -/

/-- (b)(3): against whom the securities or trade regulation claim is asserted. -/
inductive SecuritiesTarget where
  | organization
  /-- (B): with whether the act or omission was the organization's, and whether
  it was the person's own in the capacity of controlling person or official. -/
  | person (role : Role) (actOfOrganization inThatCapacity : Bool)
  | underwriterOfItsSecurities
  | auditorOfOrganization
  | someoneElse
  deriving DecidableEq, Repr

def s004b3 : SecuritiesTarget → Bool
  | .organization | .underwriterOfItsSecurities | .auditorOfOrganization => true
  | .person r act own => (r == .controllingPerson || s001_8 r) && (act || own)
  | .someoneElse => false

/-- A way an action may fall in (b). -/
inductive BClaim where
  /-- (1) -/
  | derivative (inRightOf : EntityForm) (providedByBOC : Bool)
  /-- (2): "governance, governing documents, or internal affairs" -/
  | governance
  /-- (3): "a claim under a state or federal securities or trade regulation law" -/
  | securities (against : SecuritiesTarget)
  /-- (4) -/
  | byOrganizationOrOwner (plaintiffIsOrganizationOrOwner : Bool) (against : Role) (inThatCapacity : Bool)
  /-- (5) -/
  | breachOfDuty (by_ : Role) (owedToOrganizationOrOwner byReasonOfStatus : Bool)
  /-- (6) -/
  | liabilityForObligation (target : Role) (ownContractInOtherCapacity : Bool)
  /-- (7): "arising out of the Business Organizations Code" -/
  | businessOrganizationsCode
  | noneOfThese
  deriving DecidableEq, Repr

/-- (b)(1)–(7). -/
def s004b_list : BClaim → Bool
  | .derivative f boc => s001_2 f boc
  | .governance => true
  | .securities t => s004b3 t
  -- (4): "(A) is brought against ...; and (B) alleges an act or omission ... in ... capacity"
  | .byOrganizationOrOwner p r own => p && insider r && own
  -- (5): "including the breach of a duty of loyalty or good faith"
  | .breachOfDuty r owed status => insider r && owed && status
  -- (6): "owner or governing person", "other than on account of a written contract signed ..."
  | .liabilityForObligation r contract => (r == .owner || r == .governingPerson) && !contract
  | .businessOrganizationsCode => true
  | .noneOfThese => false

#guard s004b_list (.securities (.person .officer true false))
#guard !s004b_list (.securities (.person .owner true true))
#guard s004b_list (.byOrganizationOrOwner true .officer true)
#guard !s004b_list (.byOrganizationOrOwner true .officer false)
#guard s004b_list (.breachOfDuty .controllingPerson true true)
#guard s004b_list (.liabilityForObligation .owner false)
#guard !s004b_list (.liabilityForObligation .owner true)
#guard !s004b_list (.liabilityForObligation .officer false)

/-! ### (d): the transaction actions -/

inductive OrgKind where
  | bank | creditUnion | savingsAndLoan | otherOrganization
  deriving DecidableEq, Repr

/-- Who violated the code. -/
inductive Violator where
  | organization (k : OrgKind)
  /-- "an officer or governing person acting on behalf of an organization" -/
  | officialActingFor (k : OrgKind)
  | someoneElse
  deriving DecidableEq, Repr

/-- (d)(3): "by an organization or an officer or governing person acting on
behalf of an organization other than a bank, credit union, or savings and loan
association".

A choice: "other than ..." describes the organization in both limbs, so a
bank's own violation is out, not only its officer's (`CaseLaw.bankException`). -/
def s004d3 : Violator → Bool
  | .organization k | .officialActingFor k => k == .otherOrganization
  | .someoneElse => false

inductive DClaim where
  /-- (1) -/
  | outOfTransaction (t : Transaction)
  /-- (2): a business, commercial, or investment contract or transaction. -/
  | agreedForum (agreedInContractOrLater : Bool) (arisesOutOfInsuranceContract : Bool)
  /-- (3): a violation of the Finance Code or Business & Commerce Code. -/
  | codeViolation (by_ : Violator)
  /-- (4): ownership, use, licensing, lease, installation, or performance of
  intellectual property; the list after "including" is not closed. -/
  | intellectualProperty
  /-- (5): Civ. Prac. & Rem. Code ch. 134A (trade secrets). -/
  | chapter134A
  | noneOfThese
  deriving DecidableEq, Repr

/-- (d)(1)–(5). -/
def s004d_list : DClaim → Bool
  | .outOfTransaction t => s001_14 t
  | .agreedForum agreed insurance => agreed && !insurance
  | .codeViolation v => s004d3 v
  | .intellectualProperty | .chapter134A => true
  | .noneOfThese => false

#guard s004d_list (.agreedForum true false) && !s004d_list (.agreedForum true true)
#guard !s004d_list (.agreedForum false false)
#guard s004d_list (.codeViolation (.officialActingFor .otherOrganization))
#guard !s004d_list (.codeViolation (.organization .bank))

/-- What a claim or controversy is about. It may fall under more than one item. -/
structure Matter where
  b : List BClaim := []
  d : List DClaim := []
  deriving DecidableEq, Repr

/-! ### (i): the amount in controversy -/

inductive AmountKind where
  /-- Anything the exclusions do not name. -/
  | actualOrOther
  | interest | statutoryDamages | exemplaryDamages | penalty | attorneysFees | courtCosts
  deriving DecidableEq, Repr

/-- (b) and (d): "excluding interest, statutory damages, exemplary damages,
penalties, attorney's fees, and court costs". -/
def counted : AmountKind → Bool
  | .actualOrOther => true
  | _ => false

/-- (i): "the total amount of all joined parties' claims", less the exclusions.

A choice: "all joined parties' claims" takes in claims the court could not
itself hear under (g) or (h) (`CaseLaw.amountCountsExcluded`). -/
def s004i (amounts : List (AmountKind × Cents)) : Cents :=
  ((amounts.filter fun a => counted a.1).map (·.2)).foldl (· + ·) 0

#guard s004i [(.actualOrOther, 3_000_000_00), (.actualOrOther, 2_500_000_00),
  (.exemplaryDamages, 9_000_000_00), (.attorneysFees, 1_00)] == 5_500_000_00

structure Suit where
  commenced : Day
  /-- "civil jurisdiction" -/
  civil : Bool := true
  /-- Every joined party's claims, by kind of money sought. -/
  amounts : List (AmountKind × Cents) := []
  /-- The parties to the action. -/
  parties : List Party := []
  deriving DecidableEq, Repr

/-- (b) and (d): "the amount in controversy exceeds $5 million". -/
def exceeds5M (s : Suit) : Bool := decide (5_000_000_00 < s004i s.amounts)

def publiclyTradedParty (s : Suit) : Bool := s.parties.any s001_13

/-- (c): an action described by (b), "regardless of the amount in controversy if
a party to the action is a publicly traded company". -/
def s004c (s : Suit) (m : Matter) : Bool := m.b.any s004b_list && publiclyTradedParty s

/-- (b), "Subject to Subsection (c)". -/
def s004b (s : Suit) (m : Matter) : Bool :=
  (m.b.any s004b_list && exceeds5M s) || s004c s m

/-- (d): (c) does not lift this amount. -/
def s004d (s : Suit) (m : Matter) : Bool := m.d.any s004d_list && exceeds5M s

/-- A claim "described by Subsection (b) or (d)". -/
def describedBorD (s : Suit) (m : Matter) : Bool := s004b s m || s004d s m

/-! ### (d-1) and (e) -/

inductive ArbitrationStep where
  | enforceAgreement | appointArbitrator | reviewAward
  /-- Another judicial action authorized by an arbitration agreement, Civ. Prac.
  & Rem. Code ch. 171 or 172, or 9 U.S.C. §§ 1–16. -/
  | otherAuthorized
  | notAuthorized
  deriving DecidableEq, Repr

inductive ReliefSought where
  | injunction
  /-- A declaratory judgment under Civ. Prac. & Rem. Code ch. 37. -/
  | declarationUnderChapter37
  | otherDeclaration
  | otherRelief
  deriving DecidableEq, Repr

/-- (g)(2)–(4): what a claim arises out of or relates to. Each item of a list
joined by "and" stands alone. -/
inductive Excluded where
  /-- (2)(A): Bus. & Com. Code ch. 15, subch. E (covenants not to compete). -/
  | covenantNotToCompete
  /-- (2)(A): Bus. & Com. Code ch. 17 (deceptive trade practices). -/
  | chapter17
  | estatesCode | familyCode | insuranceCode
  /-- (2)(E): Prop. Code ch. 53. -/
  | propertyChapter53
  /-- (2)(E): Prop. Code title 9. -/
  | propertyTitle9
  /-- (3): production or sale of a farm product (Bus. & Com. Code § 9.102). -/
  | farmProduct
  /-- (4): "the duties and obligations under an insurance policy" -/
  | insurancePolicyDuties
  deriving DecidableEq, Repr

/-- (h)(1)–(4), by the facts each asks for. -/
inductive Barred where
  /-- (1): "arising under Chapter 74, Civil Practice and Remedies Code" -/
  | chapter74
  /-- (2) -/
  | bodilyInjuryOrDeath (seeksMoneyDamages : Bool)
  /-- (3) -/
  | legalMalpractice
  /-- (4): related to a consumer transaction (Bus. & Com. Code § 601.001) -/
  | consumer (relatedToConsumerTransaction consumerInThisStateIsParty
      arisesOutOfViolationOfLaw : Bool)
  deriving DecidableEq, Repr

def s004h_bars : Barred → Bool
  | .chapter74 | .legalMalpractice => true
  | .bodilyInjuryOrDeath money => money
  | .consumer t party violation => t && party && violation

#guard s004h_bars (.bodilyInjuryOrDeath true) && !s004h_bars (.bodilyInjuryOrDeath false)
#guard s004h_bars (.consumer true true true) && !s004h_bars (.consumer true false true)
#guard !s004h_bars (.consumer true true false)

structure Claim where
  matter : Matter := {}
  /-- The claim is a step in arbitration, with "a claim included in the
  controversy in arbitration". -/
  arbitration : Option (ArbitrationStep × Matter) := none
  /-- The relief sought, with the claim the dispute is "based on". -/
  relief : Option (ReliefSought × Matter) := none
  /-- Those who bring the claim and those it is brought against. -/
  parties : List Party := []
  /-- (g)(1)(B): the claim seeks "to foreclose on a lien on real or personal
  property an individual owns at the time the action is filed". -/
  foreclosesLienOnIndividualsProperty : Bool := false
  excluded : List Excluded := []
  barred : List Barred := []
  /-- "forms part of the same case or controversy" -/
  sameCaseOrControversy : Bool := false
  /-- "the agreement of all parties to the claim" -/
  allPartiesAgree : Bool := false
  /-- and of "a judge of the division of the court" -/
  judgeAgrees : Bool := false
  deriving DecidableEq, Repr

/-- (d-1): an arbitration step, "if a claim included in the controversy in
arbitration is described by Subsection (b) or (d)".

A choice: a claim is not "described by" (b) or (d) unless it meets the amount
too, which (c) lifts for (b) (`CaseLaw.arbitrationCarriesAmount`). -/
def s004d1 (s : Suit) (c : Claim) : Bool :=
  c.arbitration.any fun (step, m) => step != .notAuthorized && describedBorD s m

/-- (e): "injunctive relief or a declaratory judgment under Chapter 37",
"involving a dispute based on a claim within the court's jurisdiction under
Subsection (b), (c), or (d)".

A choice: "under Chapter 37" goes with the declaratory judgment only
(`CaseLaw.injunctionNeedNotBeChapter37`). -/
def s004e (s : Suit) (c : Claim) : Bool :=
  c.relief.any fun (r, m) =>
    (r == .injunction || r == .declarationUnderChapter37) && describedBorD s m

/-- (g)(1)–(4): outside the court's jurisdiction "Unless the claim falls within
the business court's supplemental jurisdiction".

A choice: in (1), "brought by or against a governmental entity" and "seeking to
foreclose" are read of the claim, not of every claim in its civil action. Read
of the action, no claim in it could anchor supplemental jurisdiction, and the
"Unless" clause would never apply to (1) (`CaseLaw.governmentalClaim`). -/
def s004g (c : Claim) : Bool :=
  c.parties.any s001_6 || c.foreclosesLienOnIndividualsProperty || !c.excluded.isEmpty

/-- (h): no jurisdiction "regardless of whether the claim is otherwise within
the court's supplemental jurisdiction". -/
def s004h (c : Claim) : Bool := c.barred.any s004h_bars

/-- A claim (f) counts toward supplemental jurisdiction: under (b), (c), (d) or
(e), not (d-1), which (f) does not name. -/
def anchors (s : Suit) (c : Claim) : Bool :=
  reachesAction s.commenced && s.civil && !s004g c && !s004h c &&
    (s004b s c.matter || s004d s c.matter || s004e s c)

/-- Original jurisdiction over a claim, (b) through (e), less (g) and (h). -/
def original (s : Suit) (c : Claim) : Bool :=
  anchors s c ||
    (reachesAction s.commenced && s.civil && !s004g c && !s004h c && s004d1 s c)

/-- (f): "supplemental jurisdiction over any other claim so related to the
action that the claim forms part of the same case or controversy", "Except as
provided by Subsection (h)". `claims` are the claims in the action. -/
def s004f (s : Suit) (claims : List Claim) (c : Claim) : Bool :=
  !original s c && !s004h c && claims.any (anchors s) && c.sameCaseOrControversy

def hasJurisdiction (s : Suit) (claims : List Claim) (c : Claim) : Bool :=
  original s c || s004f s claims c

/-- (f): a supplemental claim "may proceed in the business court only on the
agreement of all parties to the claim and a judge of the division". -/
def mayProceed (s : Suit) (claims : List Claim) (c : Claim) : Bool :=
  original s c || (s004f s claims c && c.allPartiesAgree && c.judgeAgrees)

/-- (f): "If the parties ... do not agree", the claim "may proceed in a court of
original jurisdiction concurrently".

A choice: only the parties' disagreement sends it there; the sentence does not
speak of the judge's (`CaseLaw.judgeRefusesSupplemental`). -/
def mayProceedElsewhere (s : Suit) (claims : List Claim) (c : Claim) : Bool :=
  s004f s claims c && !c.allPartiesAgree

inductive Writ where
  | injunction | mandamus | sequestration | attachment | garnishment | supersedeas
  deriving DecidableEq, Repr

inductive Power where
  /-- (a)(1) -/
  | writ (w : Writ)
  /-- (a)(2): "grant any relief that may be granted by a district court" -/
  | relief (districtCourtMayGrant : Bool)
  deriving DecidableEq, Repr

/-- (a): the powers of district courts, "Subject to Subsections (b) ... (f)":
in a matter the court has jurisdiction of. -/
def s004a (withinJurisdiction : Bool) : Power → Bool
  | .writ _ => withinJurisdiction
  | .relief d => withinJurisdiction && d

#guard s004a true (.writ .garnishment) && !s004a false (.writ .mandamus)
#guard s004a true (.relief true) && !s004a true (.relief false)

/-- A contract suit for $6 million, filed in 2026. -/
def sixMillion : Suit :=
  { commenced := date 2026 3 2, amounts := [(.actualOrOther, 6_000_000_00)] }

def agreed : Claim := { matter := { d := [.agreedForum true false] } }

#guard original sixMillion agreed
-- exactly $5 million does not exceed it
#guard !original { sixMillion with amounts := [(.actualOrOther, 5_000_000_00)] } agreed
#guard original { sixMillion with amounts := [(.actualOrOther, 5_000_000_01)] } agreed
#guard !original { sixMillion with amounts := [(.actualOrOther, 4_000_000_00), (.exemplaryDamages, 2_000_000_00)] } agreed
#guard !original { sixMillion with commenced := date 2024 8 31 } agreed
#guard !original { sixMillion with civil := false } agreed
#guard !original sixMillion { agreed with parties := [{ gov := .thisState }] }
#guard !original sixMillion { agreed with foreclosesLienOnIndividualsProperty := true }
-- a city's claim in the same controversy comes in only as a supplemental claim
#guard hasJurisdiction sixMillion [agreed]
  { parties := [{ gov := .politicalSubdivision }], sameCaseOrControversy := true }

/-- A $100 derivative suit against a listed company. -/
def listed : Suit :=
  { commenced := date 2026 3 2, amounts := [(.actualOrOther, 100_00)]
    parties := [{ listedOnNationalExchange := true }] }

#guard original listed { matter := { b := [.derivative .corporation true] } }
#guard !original { listed with parties := [] } { matter := { b := [.derivative .corporation true] } }
#guard !original listed agreed

-- (d-1) and (e)
#guard original sixMillion { arbitration := some (.reviewAward, { d := [.intellectualProperty] }) }
#guard !original sixMillion { arbitration := some (.reviewAward, {}) }
#guard original sixMillion { relief := some (.injunction, { b := [.governance] }) }
#guard !original sixMillion { relief := some (.otherDeclaration, { b := [.governance] }) }

/-- A deceptive trade practices counterclaim in the same controversy. -/
def dtpa : Claim := { excluded := [.chapter17], sameCaseOrControversy := true }

#guard !original sixMillion dtpa
#guard hasJurisdiction sixMillion [agreed, dtpa] dtpa
#guard !mayProceed sixMillion [agreed, dtpa] dtpa
#guard mayProceedElsewhere sixMillion [agreed, dtpa] dtpa
#guard mayProceed sixMillion [agreed, dtpa] { dtpa with allPartiesAgree := true, judgeAgrees := true }
#guard !hasJurisdiction sixMillion [dtpa] dtpa
-- (d-1) gives no supplemental jurisdiction
#guard !hasJurisdiction sixMillion
  [{ arbitration := some (.reviewAward, { d := [.intellectualProperty] }) }, dtpa] dtpa

/-- (h): a barred claim is outside both kinds of jurisdiction. -/
theorem barred_never (s : Suit) (claims : List Claim) (c : Claim) (h : s004h c = true) :
    hasJurisdiction s claims c = false := by
  simp [hasJurisdiction, original, anchors, s004f, h]

/-- (g): an excluded claim comes in only through supplemental jurisdiction, so
it proceeds only with everyone's agreement. -/
theorem excluded_needs_agreement (s : Suit) (claims : List Claim) (c : Claim)
    (h : s004g c = true) (hp : mayProceed s claims c = true) :
    c.allPartiesAgree = true ∧ c.judgeAgrees = true := by
  have ho : original s c = false := by simp [original, anchors, h]
  simp only [mayProceed, ho, Bool.false_or, Bool.and_eq_true] at hp
  exact ⟨hp.1.2, hp.2⟩

/-- Nothing commenced before September 1, 2024 comes in. -/
theorem nothing_before_september_2024 (s : Suit) (claims : List Claim) (c : Claim)
    (h : reachesAction s.commenced = false) : hasJurisdiction s claims c = false := by
  have ha : claims.any (anchors s) = false := by
    simp only [List.any_eq_false]
    intro x _
    simp [anchors, h]
  simp [hasJurisdiction, original, anchors, s004f, h, ha]

/-- (c) lifts the amount for (b) only: without a (b) item a listed party
changes nothing in (d). -/
theorem listed_party_does_not_lift_d (s : Suit) (m : Matter) (hb : m.b = [])
    (h : exceeds5M s = false) : describedBorD s m = false := by
  simp [describedBorD, s004b, s004c, s004d, hb, h]

/-- (f) leaves a gap: every party agrees and the judge does not. The claim may
not proceed in the business court, and the sentence sending it elsewhere speaks
only of the parties. -/
theorem judge_refusal_gap :
    let c := { dtpa with allPartiesAgree := true }
    mayProceed sixMillion [agreed, dtpa] c = false ∧
    mayProceedElsewhere sixMillion [agreed, dtpa] c = false ∧
    s004f sixMillion [agreed, dtpa] c = true := by decide

/-! ## § 52.046: official court reporters -/

structure Request where
  /-- The reporter is the official court reporter (§ 52.001(a)(3)). -/
  officialReporter : Bool := true
  /-- "On request" -/
  requested : Bool := false
  /-- (a)(3): "requested to do so by the attorney of a party to the case" -/
  closingRequestedByPartyAttorney : Bool := false
  deriving DecidableEq, Repr

inductive Duty where
  | attendSessions | notesOfTestimony | notesOfClosingArguments | preserveNotes
  | furnishTranscript
  deriving DecidableEq, Repr

/-- (a): "On request, an official court reporter shall". Every duty waits on a
request; (3) on one by a party's attorney. Notes taken on either are to be
preserved and transcribed.

A choice: the words "On request" are followed as written although Tex. R. App.
P. 13.1(a) asks for a full record unless the parties excuse it
(`CaseLaw.requestNeededDespiteRule131`). -/
def s046a (r : Request) : Duty → Bool
  | .attendSessions => r.officialReporter && r.requested
  | .notesOfTestimony => r.officialReporter && r.requested
  | .notesOfClosingArguments => r.officialReporter && r.closingRequestedByPartyAttorney
  | .preserveNotes | .furnishTranscript =>
    r.officialReporter && (r.requested || r.closingRequestedByPartyAttorney)

#guard s046a { requested := true } .attendSessions && s046a { requested := true } .preserveNotes
#guard !s046a { requested := true } .notesOfClosingArguments
#guard s046a { closingRequestedByPartyAttorney := true } .notesOfClosingArguments
#guard !s046a {} .attendSessions && !s046a {} .furnishTranscript
#guard !s046a { officialReporter := false, requested := true } .attendSessions

/-- Without any request, (a) imposes nothing. -/
theorem no_request_no_duty (r : Request) (h : r.requested = false)
    (hc : r.closingRequestedByPartyAttorney = false) (d : Duty) : s046a r d = false := by
  cases d <;> simp [s046a, h, hc]

/-- What is said in court. -/
inductive Said where
  | oralTestimony | objectionToEvidence | rulingOrRemarkOnEvidenceObjection
  | exceptionToEvidenceRuling
  | closingArgument | objectionToArgument | rulingOrRemarkOnArgumentObjection
  | exceptionToArgumentRuling
  /-- Anything (2) and (3) do not name, such as an opening statement. -/
  | otherStatement
  deriving DecidableEq, Repr

/-- (a)(2) and (3): must it be in the full shorthand notes? -/
def s046a_mustNote (r : Request) : Said → Bool
  | .oralTestimony | .objectionToEvidence | .rulingOrRemarkOnEvidenceObjection
  | .exceptionToEvidenceRuling => s046a r .notesOfTestimony
  | .closingArgument | .objectionToArgument | .rulingOrRemarkOnArgumentObjection
  | .exceptionToArgumentRuling => s046a r .notesOfClosingArguments
  | .otherStatement => false

#guard s046a_mustNote { requested := true } .objectionToEvidence
#guard !s046a_mustNote { requested := true } .closingArgument
#guard s046a_mustNote { closingRequestedByPartyAttorney := true } .exceptionToArgumentRuling
#guard !s046a_mustNote { requested := true } .otherStatement

/-- (a)(4): "three years from the date on which they were taken". The last day
the notes must be kept. A "year" is 12 consecutive months (§ 311.005(12)), so
the period is 36 months counted from that date, and by § 311.014(c) it ends on
the same numerical day in the concluding month, or on that month's last day if
there is no such day: the third anniversary.

A choice: § 311.014(b), "the last day of any period", carries it past a
weekend or legal holiday (`CaseLaw.retentionRollsOver`). -/
def s046a4_lastDay (holiday : Holidays) (taken : Day) : Day :=
  (plusYears taken 3).rollPast fun d => isWeekend d || holiday d

/-- (a)(4): is the duty to preserve over on `today`? -/
def s046a4_periodOver (holiday : Holidays) (taken today : Day) : Bool :=
  decide (s046a4_lastDay holiday taken < today)

-- Monday 15 March 2027 is the third anniversary
#guard s046a4_lastDay noHolidays (date 2024 3 15) == date 2027 3 15
#guard !s046a4_periodOver noHolidays (date 2024 3 15) (date 2027 3 15)
#guard s046a4_periodOver noHolidays (date 2024 3 15) (date 2027 3 16)
-- Saturday 12 December 2026 rolls to Monday the 14th
#guard s046a4_lastDay noHolidays (date 2023 12 12) == date 2026 12 14

/-- The notes are never free to go before the third anniversary has passed. -/
theorem kept_through_third_anniversary (holiday : Holidays) (taken today : Day)
    (h : s046a4_periodOver holiday taken today = true) : plusYears taken 3 < today := by
  simp only [s046a4_periodOver, decide_eq_true_eq] at h
  exact Nat.lt_of_le_of_lt (Day.le_rollPast _ _ _) h

inductive ReporterAct where
  | conductDeposition
  /-- "receive, execute, and return commissions" -/
  | commission
  /-- "make a certificate of the proceedings" -/
  | certificate
  deriving DecidableEq, Repr

structure DistrictReporter where
  officialReporterOfDistrictCourt : Bool
  /-- The counties "included in the judicial district of that court". -/
  districtCounties : List String
  deriving DecidableEq, Repr

/-- (b): does (b) authorize the act in `county`? It is a grant: it does not say
what a certified reporter may not do elsewhere. -/
def s046b (r : DistrictReporter) (_ : ReporterAct) (county : String) : Bool :=
  r.officialReporterOfDistrictCourt && r.districtCounties.contains county

#guard s046b ⟨true, ["Bastrop", "Burleson"]⟩ .conductDeposition "Bastrop"
#guard !s046b ⟨true, ["Bastrop"]⟩ .commission "Travis"
#guard !s046b ⟨false, ["Bastrop"]⟩ .certificate "Bastrop"

structure ReporterRule where
  /-- "the duties and fees of official court reporters" -/
  onDutiesOrFees : Bool
  /-- "in all civil judicial proceedings" -/
  civilProceedings : Bool
  /-- "consistent with the relevant statutes" -/
  consistentWithStatutes : Bool
  deriving DecidableEq, Repr

/-- (c): "The supreme court may adopt rules". -/
def s046c (r : ReporterRule) : Bool :=
  r.onDutiesOrFees && r.civilProceedings && r.consistentWithStatutes

#guard s046c ⟨true, true, true⟩ && !s046c ⟨true, false, true⟩ && !s046c ⟨true, true, false⟩

inductive ProbateJudgeOf where
  | countyCourt | countyCourtAtLaw
  /-- A statutory probate court, a district court or any other: (d) does not name it. -/
  | otherCourt
  deriving DecidableEq, Repr

/-- (d): "shall appoint a shorthand reporter to report the oral testimony given
in any contested probate matter in that judge's court". No request is needed.
"Contested" is not defined here. -/
def s046d (court : ProbateJudgeOf) (probateMatter contested : Bool) : Bool :=
  (court == .countyCourt || court == .countyCourtAtLaw) && probateMatter && contested

/-- What § 52.001(a)(4) asks of a "shorthand reporter". -/
inductive Certification where
  | courtReporter | apprentice | provisional | none_
  deriving DecidableEq, Repr

def isShorthandReporter : Certification → Bool
  | .none_ => false
  | _ => true

#guard s046d .countyCourtAtLaw true true && !s046d .countyCourt true false
#guard !s046d .otherCourt true true
#guard isShorthandReporter .provisional && !isShorthandReporter .none_

namespace CaseLaw

def confinementCounting : OpenQuestion where
  sections := [(.GV, "21.002"), (.GV, "311.014")]
  question := "How are § 21.002's three days, six months and 18 months counted, and is a \
    term that would end on a weekend or holiday extended?"
  assumed := "Calendar days and calendar months from the day confinement begins; no extension \
    (`jailLimitEnd`)."

theorem confinementCounting_settled : Settled confinementCounting := sorry

def limitsPerAct : OpenQuestion where
  sections := [(.GV, "21.002")]
  question := "Do the fine and jail limits of § 21.002(b)-(c) apply to each act of contempt, \
    so that an order punishing several acts may exceed them in total?"
  assumed := "Each act of contempt has its own limit (`s002bc`)."

def limitsPerAct_ruling : Ruling limitsPerAct where
  citation := "In re Long, 984 S.W.2d 623, 625 (Tex. 1999) (orig. proceeding) (per curiam)"
  opinion := 2387416
  court := .highest
  words := "Each contemptuous act subjects the contemner to a fine of up to $500, to confinement for \
    up to six months, or to both ... Section 21.002 allows a court to impose a $500 fine per \
    violation or contemptuous act."
  holding := "The § 21.002(b) limits are for each contemptuous act. The Court held that one judgment may \
    fine each separate violation, and stated that each act may also carry up to six months' \
    confinement, though no confinement was before it. Aggregate confinement remains subject to \
    the (h) cap and to jury-trial rules."
  changed := false
  currency := "§ 21.002 was amended in 2001 and 2003. The per-contempt limits in (b) and (c) are \
    unchanged."

def supportCoercionPunishment : OpenQuestion where
  sections := [(.GV, "21.002")]
  question := "Is a person confined to compel child support payments 'punished by confinement' \
    under § 21.002(f), so that the limits of (h) do not apply?"
  assumed := "No: (f) reaches criminal contempt only, and (h)(2) limits coercive confinement \
    (`s002f`)."

theorem supportCoercionPunishment_settled : Settled supportCoercionPunishment := sorry

def criminalPeriodsAdded : OpenQuestion where
  sections := [(.GV, "21.002")]
  question := "§ 21.002(h)(1) names 'three or more periods' that add to 18 months. Do two \
    periods add too, and how is a partly served 18 months measured?"
  assumed := "Every earlier period for the same matter counts; its days come off 18 calendar \
    months from the new start (`s002h1_lastDay`)."

theorem criminalPeriodsAdded_settled : Settled criminalPeriodsAdded := sorry

def civilPeriodsCountTowardCriminal : OpenQuestion where
  sections := [(.GV, "21.002")]
  question := "Do earlier periods of civil contempt confinement over the same matter count \
    toward the 18 months of § 21.002(h)(1) that limit a later confinement for criminal contempt?"
  assumed := "Yes: (h)(1) speaks of 'periods of confinement for contempt' (`s002h1_lastDay`)."

theorem civilPeriodsCountTowardCriminal_settled :
    Settled civilPeriodsCountTowardCriminal := sorry

def civilPeriodsNotAdded : OpenQuestion where
  sections := [(.GV, "21.002")]
  question := "Do separate periods of civil contempt confinement over the same matter add up \
    toward the 18 months of § 21.002(h)(2)?"
  assumed := "No: each period is measured from its own date of confinement (`s002h2_lastDay`)."

theorem civilPeriodsNotAdded_settled : Settled civilPeriodsNotAdded := sorry

def otherJudgeNoMotion : OpenQuestion where
  sections := [(.GV, "21.002")]
  question := "Under § 21.002(d), must an officer of the court ask for another judge, or is one \
    assigned without a motion?"
  assumed := "No motion is needed for the assignment; the motion is for release \
    (`s002d_otherJudge`)."

theorem otherJudgeNoMotion_settled : Settled otherJudgeNoMotion := sorry

def coerceUnfunded : OpenQuestion where
  sections := [(.GV, "21.002")]
  question := "§ 21.002(g) forbids punishing by contempt for an unfunded program; (e) says the \
    section does not affect coercive confinement. May a court confine a state employee to \
    compel what (g) protects?"
  assumed := "(g) bars punishment only (`s002a`, `s002e`)."

theorem coerceUnfunded_settled : Settled coerceUnfunded := sorry

def amountCountsExcluded : OpenQuestion where
  sections := [(.GV, "25A.004")]
  question := "Does 'the total amount of all joined parties' claims' in § 25A.004(i) include \
    claims the business court cannot hear under (g) or (h)?"
  assumed := "Yes: all joined claims are counted (`s004i`)."

theorem amountCountsExcluded_settled : Settled amountCountsExcluded := sorry

def arbitrationCarriesAmount : OpenQuestion where
  sections := [(.GV, "25A.004")]
  question := "Must the claim in arbitration meet the $5 million amount to be 'described by \
    Subsection (b) or (d)' for § 25A.004(d-1)?"
  assumed := "Yes, unless (c) lifts it (`s004d1`)."

theorem arbitrationCarriesAmount_settled : Settled arbitrationCarriesAmount := sorry

def injunctionNeedNotBeChapter37 : OpenQuestion where
  sections := [(.GV, "25A.004")]
  question := "In § 25A.004(e), does 'under Chapter 37' qualify the injunctive relief as well \
    as the declaratory judgment?"
  assumed := "Only the declaratory judgment (`s004e`)."

theorem injunctionNeedNotBeChapter37_settled : Settled injunctionNeedNotBeChapter37 := sorry

def governmentalClaim : OpenQuestion where
  sections := [(.GV, "25A.004")]
  question := "Does § 25A.004(g)(1) shut out only the claims brought by or against a \
    governmental entity, or seeking foreclosure, or every claim in a civil action that has \
    such a claim or party?"
  assumed := "Only the claim itself (`s004g`)."

theorem governmentalClaim_settled : Settled governmentalClaim := sorry

def bankException : OpenQuestion where
  sections := [(.GV, "25A.004")]
  question := "In § 25A.004(d)(3), does 'other than a bank, credit union, or savings and loan \
    association' qualify an organization's own violation, or only the organization on whose \
    behalf an officer or governing person acted?"
  assumed := "Both (`s004d3`)."

theorem bankException_settled : Settled bankException := sorry

def judgeRefusesSupplemental : OpenQuestion where
  sections := [(.GV, "25A.004")]
  question := "If all parties agree to a supplemental claim and the judge does not, may it \
    proceed in another court of original jurisdiction under § 25A.004(f)?"
  assumed := "The third sentence does not reach it (`mayProceedElsewhere`)."

theorem judgeRefusesSupplemental_settled : Settled judgeRefusesSupplemental := sorry

/- The Court of Criminal Appeals noted the conflict and left it: *Davis v. State*,
345 S.W.3d 71 (Tex. Crim. App. 2011), "This Court has yet to weigh in on this
question". Courts of appeals have gone different ways. -/
def requestNeededDespiteRule131 : OpenQuestion where
  sections := [(.GV, "52.046")]
  question := "Must an official court reporter attend and make a record without a request, as \
    Tex. R. App. P. 13.1(a) says, although § 52.046(a) says 'On request'?"
  assumed := "The duties under the statute arise on request (`s046a`)."

theorem requestNeededDespiteRule131_settled : Settled requestNeededDespiteRule131 := sorry

def retentionRollsOver : OpenQuestion where
  sections := [(.GV, "52.046"), (.GV, "311.014")]
  question := "Does § 311.014(b) extend the three years of § 52.046(a)(4) past a weekend or \
    legal holiday?"
  assumed := "Yes (`s046a4_lastDay`)."

def retentionRollsOver_statute : StatuteAnswer retentionRollsOver where
  citation := "Tex. Gov't Code §§ 311.014(b), 52.046(a)(4)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. § 52.046(a)(4) sets a period ('for three years from the date on which they were \
    taken') in a code to which chapter 311 applies (§ 311.002), and (b) reaches 'any period'. \
    Nothing in § 52.046 supplies a different computation rule."
  changed := false

end CaseLaw

end TxLaw.Rules.GV.ContemptAndBusinessCourt
