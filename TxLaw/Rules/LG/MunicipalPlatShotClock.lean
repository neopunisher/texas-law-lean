import TxLaw.Rules.Core

/-!
# Local Government Code §§ 212.009, 212.0091, 212.0093: the municipal plat shot clock

How long a municipality has to act on a plat, and what happens when it does
not. § 212.009(a): the municipal authority responsible for approving plats acts
"within 30 days after the date the plat is filed", and the plat "is approved ...
unless it is disapproved within that period and in accordance with Section
212.0091". (b) gives the governing body, where an ordinance requires its
approval too, a second 30 days. (b-1) starts the clock on the groundwater
certification of § 212.0101; (b-2) extends it; (c) and (d) give the endorsement
and the certificate of failure to act. § 212.0091 says what the written
statement of conditions or reasons must contain; § 212.0093 lets the applicant
respond, with no deadline. § 212.0095(a) and (d), which give that response its
effect, are modelled only so far as § 212.0093 needs them.

A status is read at the close of a day. The Code Construction Act applies (LG § 1.002):
GV § 311.014(a) excludes the first day and includes the last, so a period of
30 days after day `s` ends on day `s.plus 30`; § 311.014(b) carries a last day
that is a Saturday, Sunday or legal holiday to the next day that is not. Which
days are closed is an input (`Plat.closed`): by default Saturdays and Sundays;
the caller adds the legal holidays (GV §§ 662.003, 662.021), without which a
date can come out too early.

Stated as theorems: inaction past the period is approval
(`approved_after_period`, `inaction_is_approval`); a required groundwater
certification never submitted means no clock (`no_certificate_no_clock`); each
extension adds at most 30 days (`extension_adds_at_most_30`) but their number is
not capped (`no_total_cap`), and after § 311.014(b) one extension can move the
last day by 32 (`rolled_extension_can_add_more_than_30`); without extensions,
groundwater or closed days the two stages end by day 60
(`two_stages_end_by_day_60`). Points the words leave open are stated with a
witness: (b-1) can run the governing body's period out before the commission
acts (`groundwater_clock_can_run_out_first`). Two narrower points concern only
(d)'s certificate "in place of the endorsement", never (c)'s endorsement duty,
which applies whenever (a) or (b) deems the plat approved "by" a body: (d)'s
certificate is not available against the governing body
(`governing_body_inaction_no_d_certificate`), and whether it is available after
a disapproval that fails § 212.0091 depends on a recorded choice
(`defective_disapproval_no_d_certificate`). Choices that shape results: a
conditional approval is not approval by law (`conditional_approval_reading`)
and does not start the governing body's period (`conditional_does_not_start_b`).

Not modelled: who the authority is and delegation (§§ 212.006, 212.0065); the
standards for approval; whether a condition is in fact "directly related" or
"arbitrary" (taken as facts); when Government Code chapter 2007 requires a
takings impact assessment (a fact); whether an extension agreed after the
period has run is effective (all are taken as made in time); more than one
action per stage; the record and certified reasons of (e); § 212.0095(b)–(c);
the alternative process of § 212.0096; the waiver ban of § 212.0097. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.LG.MunicipalPlatShotClock

/-! ## 1. Types -/

/-- What § 212.009(a) and (b) let a body do: "approve, approve with conditions,
or disapprove". -/
inductive Kind where
  | approve | approveWithConditions | disapprove
  deriving DecidableEq, Repr

/-- One condition for a conditional approval, or one reason for disapproval. -/
structure Item where
  /-- § 212.0091(a): the statement "clearly articulates" it as a "specific" condition or reason. -/
  specific : Bool := true
  /-- § 212.0091(b)(1)(A): "directly related to the requirements under this subchapter". -/
  related : Bool := true
  /-- § 212.0091(b)(1)(B): a citation to law is "applicable" to this item. -/
  citationApplicable : Bool := true
  /-- § 212.0091(b)(1)(B): the item cites the statute or ordinance that is its basis. -/
  citesLaw : Bool := true
  /-- § 212.0091(b)(2): the item is arbitrary. -/
  arbitrary : Bool := false
  deriving DecidableEq, Repr

/-- The statement § 212.0091(a) requires. -/
structure Statement where
  /-- § 212.0091(a): "a written statement" was provided to the applicant. -/
  written : Bool := true
  /-- § 212.0091(a)–(b): the conditions or reasons it lists. -/
  items : List Item := []
  deriving DecidableEq, Repr

/-- An action by the commission or governing body. § 212.009(a), (b) -/
structure Action where
  /-- The day the body acts. (a), (b) -/
  day : Day
  /-- What it does. (a), (b) -/
  kind : Kind
  /-- § 212.0091: the statement given with a conditional approval or disapproval. -/
  statement : Statement := {}
  deriving DecidableEq, Repr

/-- One extension of a 30-day period. § 212.009(b-2) -/
structure Extension where
  /-- Its length in days: "each not to exceed 30 days". (b-2) -/
  days : Nat
  /-- (b-2)(1)(A): the applicant requested it in writing. -/
  writtenRequest : Bool := false
  /-- (b-2)(1)(B): the authority or governing body approved the request. -/
  approvedByBody : Bool := false
  /-- (b-2)(2): Government Code chapter 2007 requires a takings impact assessment. -/
  takingsAssessment : Bool := false
  deriving DecidableEq, Repr

/-- One 30-day stage: the commission's under (a), or the governing body's under (b). -/
structure Stage where
  /-- The body's action, if any. (a), (b) -/
  action : Option Action := none
  /-- Extensions of this stage's period. (b-2) -/
  extensions : List Extension := []
  /-- (b-1): the day the applicant submitted the groundwater availability
  certification to this body, if it has. -/
  certDay : Option Day := none
  deriving DecidableEq, Repr

/-- A plat application and what happened to it. -/
structure Plat where
  /-- The day the plat is filed. (a); § 212.008 -/
  filed : Day
  /-- (b-1): "a groundwater availability certification is required under Section 212.0101". -/
  groundwater : Bool := false
  /-- (b): "an ordinance requires that a plat be approved by the governing body
  ... in addition to the planning commission". -/
  twoStage : Bool := false
  /-- The municipal authority responsible for approving plats. (a); § 212.006(a) -/
  commission : Stage := {}
  /-- The governing body, when (b) applies. -/
  governing : Stage := {}
  /-- GV § 311.014(b): the day is a Saturday, Sunday or legal holiday. The
  default knows the weekends only: the caller adds the legal holidays (GV
  §§ 662.003, 662.021). -/
  closed : Day → Bool := isWeekend

/-- Where a plat stands at the close of a day. `approvedByLaw` is approval
because a period ran out with no disapproval that counts. -/
inductive Status where
  | pending | approved | conditional | disapproved | approvedByLaw
  deriving DecidableEq, Repr

/-- Approved, by action or by law. -/
def Status.isApproval : Status → Bool
  | .approved | .approvedByLaw => true
  | _ => false

/-! ## 2. The text, clause by clause -/

/-! ### GV § 311.014 -/

/-- GV § 311.014(b): a last day that is closed "is extended to include the next
day that is not" (`Day.rollPast`). **A choice:** the search looks at most two
weeks ahead, longer than any run of weekends and holidays. -/
def rollFuel : Nat := 14

/-! ### § 212.0091 -/

/-- § 212.0091(a): "a written statement ... that clearly articulates each
specific condition ... or reason". -/
def s0091a (s : Statement) : Bool := s.written && s.items.all (·.specific)

/-- § 212.0091(b)(1)(A): "directly related to the requirements under this subchapter". -/
def s0091b1A (i : Item) : Bool := i.related

/-- § 212.0091(b)(1)(B): "include a citation to the law ..., if applicable". -/
def s0091b1B (i : Item) : Bool := !i.citationApplicable || i.citesLaw

/-- § 212.0091(b)(2): "may not be arbitrary". -/
def s0091b2 (i : Item) : Bool := !i.arbitrary

/-- (a) and (b) applied to "each condition or reason" the statement lists. -/
def eachItemComplies (s : Statement) : Bool :=
  s0091a s && s.items.all fun i => s0091b1A i && s0091b1B i && s0091b2 i

/-- § 212.0091: the statement complies. It must list at least one condition or
reason: (a) requires "a written statement of the conditions ... or reasons for
disapproval", and a statement that lists none is not a statement of reasons;
§ 212.0095(b)(2) ("only for a specific condition or reason provided") points
the same way. -/
def complies (s : Statement) : Bool := !s.items.isEmpty && eachItemComplies s

/-! ### § 212.009(b-2): extensions -/

/-- (b-2)(1): "(A) the applicant requests the extension in writing ... and (B)
the municipal authority or governing body ... approves the extension request". -/
def b2_1 (e : Extension) : Bool := e.writtenRequest && e.approvedByBody

/-- (b-2)(2): "Chapter 2007, Government Code, requires the municipality to
perform a takings impact assessment". -/
def b2_2 (e : Extension) : Bool := e.takingsAssessment

/-- (b-2): "one or more periods, each not to exceed 30 days", on (1) or (2). -/
def b2 (e : Extension) : Bool := decide (e.days ≤ 30) && (b2_1 e || b2_2 e)

/-- Days one extension adds. **A choice:** one that fails (b-2), including one
longer than 30 days, adds nothing; the text does not say what an over-long
extension does (`oversize_extension`). -/
def extensionDays (e : Extension) : Nat := if b2 e then e.days else 0

def extTotal : List Extension → Nat
  | [] => 0
  | e :: es => extensionDays e + extTotal es

/-- The last day of a period that starts on day `s`: 30 days after it (GV
§ 311.014(a)), plus extensions, carried past closed days (§ 311.014(b)).
**A choice:** only the final last day is carried, not the end of the
unextended period as well. -/
def lastDay (closed : Day → Bool) (s : Day) (es : List Extension) : Day :=
  (s.plus (30 + extTotal es)).rollPast closed rollFuel

/-! ### § 212.009(a), (b), (b-1): the two stages -/

/-- (a) with (b-1): the commission's period starts on filing, or, when a
groundwater certification is required, on the day it is submitted (`none`
until then). **A choice:** (b-1) says the period "begins on the date" of
submission; with GV § 311.014(a) excluding that day, it ends 30 days later, as
under (a), not 29. -/
def s009aStart (p : Plat) : Option Day :=
  if p.groundwater then p.commission.certDay else some p.filed

/-- (a), (b): "within that period", on or before the last day. **A choice:** an
action taken before the clock starts (before a required certification) counts. -/
def timely (last : Option Day) (a : Action) : Bool :=
  match last with
  | none => true
  | some l => decide (a.day ≤ l)

/-- (a), (b), second sentences: with no disapproval that counts, the plat "is
approved" when the period has run. **A choice:** the approval is dated the
period's last day (the period runs out at its close). Dated the day after, the
governing body's period under (b) would end one day later. -/
def byLaw (last : Option Day) : Option (Status × Day) :=
  last.map fun l => (.approvedByLaw, l)

/-- One stage's result and the day it takes effect; `none` while nothing has
happened and no clock runs. A timely approval or conditional approval takes
effect on its day; a timely disapproval stops approval only if it is "in
accordance with Section 212.0091". **A choice:** a timely conditional approval
stands as a conditional approval whether or not its statement complies; (a)'s
second sentence speaks only of disapproval (`conditional_approval_reading`). -/
def stageResult (closed : Day → Bool) (st : Stage) (start : Option Day) :
    Option (Status × Day) :=
  let last := start.map fun s => lastDay closed s st.extensions
  match st.action with
  | none => byLaw last
  | some a =>
    if timely last a then
      match a.kind with
      | .approve => some (.approved, a.day)
      | .approveWithConditions => some (.conditional, a.day)
      | .disapprove => if complies a.statement then some (.disapproved, a.day) else byLaw last
    else byLaw last

/-- The day a stage approves the plat, by action or by law, if it does. -/
def approvalDate : Option (Status × Day) → Option Day
  | some (s, c) => if s.isApproval then some c else none
  | none => none

def commissionResult (p : Plat) : Option (Status × Day) :=
  stageResult p.closed p.commission (s009aStart p)

/-- (b) with (b-1): the governing body's period starts "the date the plat is
approved by the planning commission or is approved by the inaction of the
commission", or, when a groundwater certification is required, "on the date
the applicant submits the groundwater availability certification to ... the
governing body". **A choice:** a conditional approval ("approve with
conditions") by the commission is not "approved by the planning commission"
for this purpose, so it does not start the governing body's period
(`conditional_does_not_start_b`); the text does not say whether it does. -/
def s009bStart (p : Plat) : Option Day :=
  if p.groundwater then p.governing.certDay else approvalDate (commissionResult p)

def governingResult (p : Plat) : Option (Status × Day) :=
  stageResult p.closed p.governing (s009bStart p)

/-- A stage's status at the close of day `d`. -/
def asOf (r : Option (Status × Day)) (d : Day) : Status :=
  match r with
  | some (s, c) => if c ≤ d then s else .pending
  | none => .pending

/-- The plat's status at the close of day `d`: the commission's, and, under
(b), the governing body's once the commission has approved. -/
def statusOn (p : Plat) (d : Day) : Status :=
  let c := asOf (commissionResult p) d
  if p.twoStage && c.isApproval then asOf (governingResult p) d else c

/-! ### § 212.009(c), (d) -/

/-- (c): the certificate "must be signed by: (1) the authority's presiding
officer and attested by the authority's secretary; or (2) a majority of the
members of the authority". -/
def s009c (presidingSigned secretaryAttested majoritySigned : Bool) : Bool :=
  (presidingSigned && secretaryAttested) || majoritySigned

/-- (d): if "the municipal authority responsible for approving plats fails to
approve, approve with conditions, or disapprove a plat within the prescribed
period", it "on the applicant's request shall issue a certificate", on any day
after the period. **A choice:** read literally, any action within the period,
compliant with § 212.0091 or not, is not a failure to act. The other reading:
(a) counts only a disapproval "in accordance with Section 212.0091", so a
disapproval that fails § 212.0091 would be a failure to act and (d) would give
the certificate. The commission only: (d) names "the municipal authority
responsible for approving plats", which § 212.006(a) makes the planning
commission. -/
def s009d (p : Plat) (requested : Bool) (d : Day) : Bool :=
  requested && match (s009aStart p).map (lastDay p.closed · p.commission.extensions) with
    | none => false
    | some l => decide (l < d) && match p.commission.action with
      | none => true
      | some a => decide (l < a.day)

/-! ### §§ 212.0093 and 212.0095 -/

/-- § 212.0093: "After the conditional approval or disapproval of a plat under
Section 212.0091, the applicant may submit ... a written response", and the
body "may not establish a deadline". Given a stage's result, a response is
open only after a conditional approval or disapproval, on any day on or after
it. -/
def s0093 (r : Option (Status × Day)) (responseDay : Day) : Bool :=
  match r with
  | some (.conditional, c) | some (.disapproved, c) => decide (c ≤ responseDay)
  | _ => false

/-- § 212.0095(a): the body decides "not later than the 15th day after the date
the response was submitted". -/
def s0095a (closed : Day → Bool) (responseDay : Day) : Day :=
  (responseDay.plus 15).rollPast closed rollFuel

/-- § 212.0095(d): the plat is approved if (1) the response "meets the
requirements of Subsection (c)" (`adequate`) and (2) the body "does not
disapprove the plat on or before" the (a) date "and in accordance with Section
212.0091". Read at the close of day `d`. -/
def s0095d (closed : Day → Bool) (responseDay : Day) (adequate : Bool)
    (later : Option Action) (d : Day) : Bool :=
  let l := s0095a closed responseDay
  adequate && decide (l ≤ d) && match later with
    | some a => !(a.kind == .disapprove && decide (a.day ≤ l) && complies a.statement)
    | none => true

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.LG, "212.009"), (.LG, "212.0091"), (.LG, "212.0093"), (.LG, "212.0095"),
   (.LG, "212.0096"), (.LG, "212.0097"), (.LG, "212.0101"), (.LG, "212.001"),
   (.LG, "212.006"), (.LG, "212.0065"), (.LG, "212.008"), (.LG, "1.002"),
   (.GV, "311.014"), (.GV, "311.026"), (.GV, "662.003"), (.GV, "662.021")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

theorem roll_open (d : Day) : d.rollPast (fun _ => false) rollFuel = d := rfl

/-- **Inaction is approval.** In a one-stage municipality, from the last day of
the period on, the plat is approved by law if the commission did nothing,
acted too late, or disapproved without a statement that meets § 212.0091. -/
theorem approved_after_period (p : Plat) (s d : Day) (h1 : p.twoStage = false)
    (hs : s009aStart p = some s) (hd : lastDay p.closed s p.commission.extensions ≤ d)
    (ha : ∀ a, p.commission.action = some a →
      lastDay p.closed s p.commission.extensions < a.day ∨
      (a.kind = .disapprove ∧ complies a.statement = false)) :
    statusOn p d = .approvedByLaw := by
  have hb : asOf (byLaw (some (lastDay p.closed s p.commission.extensions))) d
      = .approvedByLaw := by simp [asOf, byLaw, hd]
  simp only [statusOn, h1, Bool.false_and, Bool.false_eq_true, ite_false,
    commissionResult, stageResult, hs, Option.map_some]
  cases hc : p.commission.action with
  | none => exact hb
  | some a =>
    simp only
    rcases ha a hc with hl | ⟨hk, hco⟩
    · have : timely (some (lastDay p.closed s p.commission.extensions)) a = false := by
        simpa [timely, Day.le_def, Day.lt_def] using hl
      simp only [this, Bool.false_eq_true, ite_false]; exact hb
    · cases timely (some (lastDay p.closed s p.commission.extensions)) a <;>
        simp [hk, hco, hb]

/-- The plain case: filed on day `f`, nothing else happens. The plat is approved
by law from the last day of the period on, and pending before it: the 30th day
after `f`, or, when that day is closed, the next day that is not
(§ 311.014(b), searched as far as `rollFuel` allows). -/
theorem inaction_is_approval (closed : Day → Bool) (f d : Day) :
    statusOn { filed := f, closed := closed } d = .approvedByLaw ↔
      (f.plus 30).rollPast closed rollFuel ≤ d := by
  simp only [statusOn, commissionResult, stageResult, s009aStart, lastDay, extTotal,
    Nat.add_zero, asOf, byLaw]
  by_cases h : (f.plus 30).rollPast closed rollFuel ≤ d <;> simp [h, Status.isApproval]

-- Filed Thursday, 8 January 2026: day 30 is Saturday, 7 February, so the plat is
-- still pending then and is approved at the close of Monday the 9th.
#guard statusOn { filed := date 2026 1 8 } (date 2026 2 7) = .pending
#guard statusOn { filed := date 2026 1 8 } (date 2026 2 9) = .approvedByLaw

/-- A required groundwater certification never submitted means the commission's
clock never starts: no approval by inaction, and no (d) certificate, on any day. -/
theorem no_certificate_no_clock (p : Plat) (d : Day) (req : Bool)
    (hg : p.groundwater = true) (hc : p.commission.certDay = none)
    (hn : p.commission.action = none) :
    statusOn p d = .pending ∧ s009d p req d = false := by
  have h0 : s009aStart p = none := by simp [s009aStart, hg, hc]
  simp [statusOn, commissionResult, stageResult, s009d, h0, hn, byLaw, asOf,
    Status.isApproval]

/-- Each extension adds at most 30 days to the last day (no closed days). -/
theorem extension_adds_at_most_30 (s : Day) (e : Extension) (es : List Extension) :
    lastDay (fun _ => false) s (e :: es) ≤ (lastDay (fun _ => false) s es).plus 30 := by
  simp only [lastDay, roll_open, extTotal, extensionDays, Day.le_def, Day.plus]
  by_cases h : b2 e = true
  · simp only [b2, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [b2, h.1, decide_true, Bool.true_and]
    split <;> omega
  · simp only [h, Bool.false_eq_true, ite_false]; omega

/-- A standard extension: 30 days on the applicant's written, approved request. -/
def stdExt : Extension := { days := 30, writtenRequest := true, approvedByBody := true }

theorem extTotal_replicate (n : Nat) : extTotal (List.replicate n stdExt) = 30 * n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [List.replicate, extTotal, ih]
    simp [extensionDays, b2, b2_1, stdExt]
    omega

/-- **The 30-day cap is per extension, not in total.** (b-2) allows "one or
more periods", so extensions that each meet (b-2) can push the last day past
any bound. -/
theorem no_total_cap (s : Day) (N : Nat) :
    ∃ es : List Extension, es.all b2 = true ∧ s.plus N ≤ lastDay (fun _ => false) s es := by
  refine ⟨List.replicate N stdExt, ?_, ?_⟩
  · simp [List.all_replicate, b2, b2_1, stdExt]
  · simp only [lastDay, roll_open, extTotal_replicate, Day.le_def, Day.plus]; omega

/-- After GV § 311.014(b), one 30-day extension can move the last day by 32:
filed on Tuesday, 6 January 2026, the period ends Thursday, 5 February; with the
extension it ends Saturday, 7 March, carried to Monday, 9 March. -/
theorem rolled_extension_can_add_more_than_30 :
    b2 stdExt = true ∧ lastDay isWeekend (date 2026 1 6) [] = date 2026 2 5 ∧
    lastDay isWeekend (date 2026 1 6) [stdExt] = date 2026 3 9 := by
  decide

/-- An extension longer than 30 days has no stated effect. Here it counts for
nothing, so 45 days agreed as one period add 0, while the same 45 days agreed
as two periods add 45. -/
theorem oversize_extension :
    extTotal [{ days := 45, writtenRequest := true, approvedByBody := true }] = 0 ∧
    extTotal [stdExt, { days := 15, writtenRequest := true, approvedByBody := true }] = 45 := by
  decide

theorem approvalDate_le (closed : Day → Bool) (st : Stage) (s c : Day)
    (h : approvalDate (stageResult closed st (some s)) = some c) :
    c ≤ lastDay closed s st.extensions := by
  simp only [stageResult, Option.map_some] at h
  cases ha : st.action with
  | none =>
    simp [ha, byLaw, approvalDate, Status.isApproval] at h
    exact h ▸ Nat.le_refl _
  | some a =>
    simp only [ha] at h
    cases ht : timely (some (lastDay closed s st.extensions)) a
    · simp [ht, byLaw, approvalDate, Status.isApproval] at h
      exact h ▸ Nat.le_refl _
    · simp only [timely, decide_eq_true_eq] at ht
      cases hk : a.kind <;> cases hco : complies a.statement <;>
        simp [timely, ht, hk, hco, byLaw, approvalDate, Status.isApproval] at h <;>
        first | exact h ▸ ht | exact h ▸ Nat.le_refl _

/-- **Two stages end by day 60.** With no groundwater certification, no
extensions and no closed days, the governing body's period ends no later than
60 days after filing, whenever and however the commission approves. This rests
on the choice in `byLaw` to date approval by inaction on the last day; dated
the day after, the bound is 61. -/
theorem two_stages_end_by_day_60 (p : Plat) (c : Day) (hg : p.groundwater = false)
    (hc : p.closed = fun _ => false) (he : p.commission.extensions = [])
    (hb : p.governing.extensions = []) (h : s009bStart p = some c) :
    lastDay p.closed c p.governing.extensions ≤ p.filed.plus 60 := by
  simp only [s009bStart, hg, Bool.false_eq_true, ite_false, commissionResult, s009aStart] at h
  have := approvalDate_le _ _ _ _ h
  simp only [lastDay, hc, roll_open, he, hb, extTotal, Day.le_def, Day.plus] at this ⊢
  omega

/-- The bound is reached: neither body acts, and the plat filed on Monday,
5 January 2026 is approved by the governing body's inaction at the close of the
60th day after, 6 March. -/
theorem two_stage_inaction :
    statusOn { filed := date 2026 1 5, twoStage := true } (date 2026 3 5) = .pending ∧
    statusOn { filed := date 2026 1 5, twoStage := true } (date 2026 3 6) = .approvedByLaw := by
  decide

/-- A conditional approval on 15 January 2026 with one compliant condition. -/
def condApproval : Action :=
  { day := date 2026 1 15, kind := .approveWithConditions, statement := { items := [{}] } }

/-- **How a conditional approval stands under (a): a recorded choice.** (a)'s
first sentence lets the authority "approve with conditions"; its second
sentence approves a plat "unless it is disapproved" and is silent on
conditional approval, which is not a disapproval. § 212.0095(d), by saying a
"previously conditionally approved ... plat is approved if" a response is made,
treats such a plat as not yet approved. Reading the two together (much as GV
§ 311.026(a) asks of conflicting provisions), the encoding holds the plat
conditionally approved, and never approved by law, whatever day it is read.
This shows what the encoding chose, not what the text compels. -/
theorem conditional_approval_reading (d : Day) :
    statusOn { filed := date 2026 1 5, commission := { action := some condApproval } } d
      ≠ .approvedByLaw := by
  simp only [statusOn, commissionResult, stageResult, s009aStart, timely, asOf]
  have ht : date 2026 1 15 ≤ lastDay isWeekend (date 2026 1 5) [] := by decide
  by_cases h : date 2026 1 15 ≤ d <;>
    simp [h, ht, condApproval, Status.isApproval]

/-- An approval on 24 February 2026, 50 days after 5 January. -/
def approveOnDay50 : Action := { day := date 2026 2 24, kind := .approve }

/-- **(b-1) can run the governing body's period out before the commission
acts.** The certification reaches both bodies on 5 January 2026; the commission
takes a 30-day extension and approves on 24 February. Read literally, the governing body's
period "begins on the date the applicant submits the groundwater availability
certification to ... the governing body", 5 January, and ended on 4 February, so the
plat stands approved by the governing body's inaction as soon as the
commission approves. The text does not say when the certification goes to the
governing body. -/
theorem groundwater_clock_can_run_out_first :
    let p : Plat :=
      { filed := date 2026 1 5
        groundwater := true
        twoStage := true
        commission := { certDay := some (date 2026 1 5), extensions := [stdExt],
                        action := some approveOnDay50 }
        governing := { certDay := some (date 2026 1 5) } }
    s009bStart p = some (date 2026 1 5) ∧ statusOn p (date 2026 2 24) = .approvedByLaw := by
  decide

/-- A disapproval on 15 January 2026 giving two reasons, one of them arbitrary. -/
def arbitraryDisapproval : Action :=
  { day := date 2026 1 15, kind := .disapprove, statement := { items := [{}, { arbitrary := true }] } }

/-- **A defective disapproval, under the literal reading of (d).** A timely
disapproval with an arbitrary reason does not stop approval: (a) deems the
plat "approved by the municipal authority", so (c)'s duty on "the municipal
authority giving the approval" to endorse it applies. What the choice in
`s009d` decides is only whether (d)'s substitute certificate is also
available: read literally the commission did "disapprove" within the period,
so it is not; on the other reading it would be. -/
theorem defective_disapproval_no_d_certificate :
    let p : Plat :=
      { filed := date 2026 1 5
        commission := { action := some arbitraryDisapproval } }
    statusOn p (date 2026 2 4) = .approvedByLaw ∧ s009d p true (date 2026 2 5) = false := by
  decide

/-- **(d)'s certificate does not reach the governing body.** The commission
approves on 15 January 2026; the governing body never acts. Day 30 after is
Saturday, 14 February, the 15th is a Sunday and Monday the 16th is Presidents'
Day, a legal holiday (GV §§ 662.003(a)(3), 662.021), so the plat is approved
by (b) at the close of Tuesday the 17th (GV § 311.014(b)), and since (b) deems
it approved "by the governing body", (c)'s endorsement duty applies to that
body. But (d)'s certificate "in place of the endorsement" is given only by "the
municipal authority responsible for approving plats", which § 212.006(a) makes
the planning commission, so it is not available against the governing body. -/
theorem governing_body_inaction_no_d_certificate :
    let p : Plat :=
      { filed := date 2026 1 5
        twoStage := true
        commission := { action := some { day := date 2026 1 15, kind := .approve } }
        closed := fun d => isWeekend d || d == date 2026 2 16 }
    statusOn p (date 2026 2 14) = .pending ∧ statusOn p (date 2026 2 16) = .pending ∧
    statusOn p (date 2026 2 17) = .approvedByLaw ∧ s009d p true (date 2026 2 18) = false := by
  decide

/-- **No response is too late.** After a conditional approval or disapproval on
day `c`, a response on any later day `c.plus n` is open under § 212.0093, and
however late it comes, if it is adequate and the body's later action, if any,
is not a disapproval that complies with § 212.0091, the plat is approved 15
days after the response under § 212.0095(d) (no closed days). -/
theorem no_response_is_too_late (st : Status) (c : Day) (n : Nat)
    (hst : st = .conditional ∨ st = .disapproved) (later : Option Action)
    (hl : ∀ a, later = some a → a.kind = .disapprove → complies a.statement = false) :
    s0093 (some (st, c)) (c.plus n) = true ∧
    s0095d (fun _ => false) (c.plus n) true later ((c.plus n).plus 15) = true := by
  constructor
  · rcases hst with h | h <;> subst h <;> simp [s0093, Day.le_def, Day.plus]
  · simp only [s0095d, s0095a, roll_open, Day.le_def, Nat.le_refl, decide_true, Bool.true_and]
    cases later with
    | none => rfl
    | some a =>
      simp only
      by_cases hk : a.kind = .disapprove
      · simp [hl a rfl hk]
      · simp [hk]

/-- § 212.0093 opens a response only after a conditional approval or
disapproval: none to a plat the commission approved, or approved by law. -/
example : s0093 (commissionResult
      { filed := date 2026 1 5, commission := { action := some condApproval } }) (date 2028 10 1)
    = true ∧ s0093 (commissionResult { filed := date 2026 1 5 }) (date 2028 10 1) = false := by decide

/-- **A conditional approval does not start (b)'s period** (the choice in
`s009bStart`). In a two-stage municipality the commission approves with
conditions on 15 January 2026 and the governing body never acts: the governing body's
clock never runs, and the plat stays conditionally approved. -/
theorem conditional_does_not_start_b :
    let p : Plat := { filed := date 2026 1 5, twoStage := true,
                      commission := { action := some condApproval } }
    s009bStart p = none ∧ statusOn p (date 2028 10 1) = .conditional := by
  decide

/-! ### Worked timeline

A plat is filed on Monday, 5 January 2026; the period would end on Wednesday,
4 February. The applicant asks in writing for 20 more days and the commission
agrees, so the period ends on Tuesday, 24 February. -/

/-- A disapproval on day `d` whose one reason meets § 212.0091. -/
def disapproveOn (d : Day) : Action :=
  { day := d, kind := .disapprove, statement := { items := [{}] } }

def timeline (action : Option Action) : Plat :=
  { filed := date 2026 1 5
    closed := isWeekend
    commission := { action := action,
                    extensions := [{ days := 20, writtenRequest := true, approvedByBody := true }] } }

-- No action: pending through 23 February, approved by law at the close of the 24th;
-- a (d) certificate on request from the 25th.
example : statusOn (timeline none) (date 2026 2 23) = .pending := by decide
example : statusOn (timeline none) (date 2026 2 24) = .approvedByLaw ∧
    s009d (timeline none) true (date 2026 2 25) = true := by
  decide
-- A disapproval on 19 February that cites the ordinance it rests on: disapproved.
example : statusOn (timeline (some (disapproveOn (date 2026 2 19)))) (date 2026 3 6)
    = .disapproved := by decide
-- The same disapproval on 25 February is too late: the plat was already approved.
example : statusOn (timeline (some (disapproveOn (date 2026 2 25)))) (date 2026 3 6)
    = .approvedByLaw := by decide
-- The applicant responds on Wednesday, 15 April; the decision is due Thursday, 30 April,
-- and with no disapproval the plat is approved at its close.
example : s0095a isWeekend (date 2026 4 15) = date 2026 4 30 ∧
    s0095d isWeekend (date 2026 4 15) true none (date 2026 4 30) = true := by decide
-- (c): presiding officer with secretary's attestation, or a majority.
example : s009c true true false = true ∧ s009c true false false = false := by decide

namespace CaseLaw

/-- `extensionDays`, `extTotal`, `lastDay` (`oversize_extension`). -/
def failedExtension : OpenQuestion where
  sections := [(.LG, "212.009")]
  question := "What does an extension that does not meet § 212.009(b-2) do, in particular one \
    agreed for more than 30 days: nothing, or 30 days, or the full agreed term?"
  assumed := "Nothing: `extensionDays` counts an extension only if `b2` holds, so one over 30 \
    days, or one without (b-2)(1) or (2), adds 0 days."

/-- `lastDay`. -/
def rollOnlyFinalDay : OpenQuestion where
  sections := [(.LG, "212.009"), (.GV, "311.014")]
  question := "When § 212.009(b-2) extends the 30-day period, does GV § 311.014(b) carry only \
    the final last day past a closed day, or first the end of the unextended period and then \
    the extension's end as well?"
  assumed := "Only the final last day (`lastDay` rolls the day `30 + extTotal es` after `s` once)."

/-- `s009aStart`, `s009bStart`. -/
def groundwaterPeriodLength : OpenQuestion where
  sections := [(.LG, "212.009"), (.GV, "311.014")]
  question := "Under § 212.009(b-1) the 30-day period 'begins on the date' the groundwater \
    certification is submitted. Is that day the first of the 30 (ending 29 days later), or \
    excluded under GV § 311.014(a) (ending 30 days later)?"
  assumed := "Excluded: the period ends 30 days after submission, as under (a) (`s009aStart` \
    feeds `lastDay`, which adds 30)."

/-- `timely`. -/
def actionBeforeClock : OpenQuestion where
  sections := [(.LG, "212.009")]
  question := "Under § 212.009(a), (b) and (b-1), is an action taken before the period begins \
    (before a required groundwater certification is submitted) an action 'within that period'?"
  assumed := "Yes: `timely` treats any action as in time while no clock runs."

/-- `byLaw`, `two_stages_end_by_day_60`, and the start of (b)'s period. -/
def approvalByLawDate : OpenQuestion where
  sections := [(.LG, "212.009")]
  question := "On what date is a plat 'approved by the inaction of the commission' under \
    § 212.009(a) and (b): the last day of the period, or the day after it?"
  assumed := "The last day of the period (`byLaw`), so the governing body's period under (b) \
    starts then."

/-- `stageResult`, `conditional_approval_reading`, `s0093`. -/
def defectiveConditionalApproval : OpenQuestion where
  sections := [(.LG, "212.009"), (.LG, "212.0091")]
  question := "If a body approves with conditions in time but its written statement does not \
    meet § 212.0091, is the plat conditionally approved, or approved by law under the second \
    sentence of § 212.009(a) or (b), which speaks only of disapproval?"
  assumed := "Conditionally approved: `stageResult` gives `.conditional` for a timely \
    conditional approval whether or not `complies` holds."

/-- `s009bStart`, `conditional_does_not_start_b`, `statusOn`. -/
def conditionalStartsGoverningPeriod : OpenQuestion where
  sections := [(.LG, "212.009")]
  question := "Does a conditional approval by the planning commission make the plat 'approved \
    by the planning commission' under § 212.009(b), starting the governing body's 30 days?"
  assumed := "No: `s009bStart` starts (b)'s period only on approval by action or by law \
    (`approvalDate`), not on a conditional approval."

/-- `s009d`, `defective_disapproval_no_d_certificate`. -/
def defectiveDisapprovalIsFailureToAct : OpenQuestion where
  sections := [(.LG, "212.009"), (.LG, "212.0091")]
  question := "Is a timely disapproval whose statement fails § 212.0091 a failure to 'approve, \
    approve with conditions, or disapprove a plat within the prescribed period' under \
    § 212.009(d), so that the certificate of failure to act must issue on request?"
  assumed := "No: `s009d` treats any action within the period, compliant or not, as acting, \
    so no (d) certificate issues (approval by law under (a) still follows)."

theorem failedExtension_settled : Settled failedExtension := sorry
theorem rollOnlyFinalDay_settled : Settled rollOnlyFinalDay := sorry
theorem groundwaterPeriodLength_settled : Settled groundwaterPeriodLength := sorry
theorem actionBeforeClock_settled : Settled actionBeforeClock := sorry
theorem approvalByLawDate_settled : Settled approvalByLawDate := sorry
theorem defectiveConditionalApproval_settled : Settled defectiveConditionalApproval := sorry
theorem conditionalStartsGoverningPeriod_settled : Settled conditionalStartsGoverningPeriod := sorry
theorem defectiveDisapprovalIsFailureToAct_settled : Settled defectiveDisapprovalIsFailureToAct := sorry

end CaseLaw

end TxLaw.Rules.LG.MunicipalPlatShotClock
