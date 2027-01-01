import TxLaw.Rules.Core

/-!
# Natural Resources Code §§ 81.0531–81.0534: Railroad Commission safety and pollution penalties

Written from the official text as downloaded (current through 2025), in three passes:

1. **Types** – the violation, how the penalty was assessed, what the person
   charged did after the order became final.
2. **The text, clause by clause** – each subdivision under its own name, in a
   namespace per section (`S0531.b1` is § 81.0531(b)(1)).
3. **Statements and proofs** – what follows from the text as written.

What is modelled: who may be penalized (§ 81.0531(a)); the daily caps of (b)
($10,000 a day for a violation not related to pipeline safety, $200,000 a day
for one that is); the day-by-day counting of (b-1) and its $2 million cap on a
related series of pipeline-safety violations, giving a computable maximum
exposure; the two assessment routes of § 81.0532 (hearing held, or opportunity
not taken); the deadlines of § 81.0533(a)–(c), counted under the Code
Construction Act (NR § 1.002; Gov't Code § 311.014); the waiver of (d); what
(c) requires after a court reduces or sets aside the penalty.

What the text leaves open is stated, not settled quietly: (d) speaks only of a
failure "to forward the money", so a person who posts the supersedeas bond that
(b)(2)(B) allows "in lieu of payment" has, on the words of (d), waived
(`d_bond_two_answers`); "related series" is not defined, and the grouping alone
can double the cap (`relatedness_decides_exposure`); a payment made on or
before the day the order becomes final is outside "the 30-day period
immediately following" that day (`early_payment_outside_literal_window`).
Choices are marked "**A choice:**".

**Held unconstitutional.** *EnRe Corp. v. Railroad Commission*, 852 S.W.2d 661
(Tex. App.—Austin, March 31, 1993), declares § 81.0533(d), the forfeiture
provision, unconstitutional under Tex. Const. art. I, § 13 (open courts), and
(b) too "insofar as it requires a supersedeas bond or cash deposit as a
prerequisite to judicial review". The only later amendment (Acts 1995, ch. 76)
conforms the references to the Administrative Procedure Act. So the definitions
of (b) and (d) here say what the words say, not what may be enforced: do not
read `S0533.dWaiver` as a waiver a court will apply. Its writ history has not
been checked, and it is a court of appeals decision.

Not modelled: the amount the commission actually sets (the factors of
§ 81.0531(c) and the guidelines of (d)); the deposit to the oil-field cleanup
fund (§ 81.0531(e)); consolidation of hearings (§ 81.0532(c)); the substantial
evidence review of § 81.0533(e); the rate of the "accrued interest" in
§ 81.0533(c), which the section does not give; which days are legal holidays
(an input); when an order is final under Gov't Code § 2001.144 (the final day
is an input); the order to pay that the commission "shall then issue" under
§ 81.0532(e); whether the provision violated is "of this title" or the
instrument "issued under this title" (§ 81.0531(a), assumed); the separate
natural-gas penalty of § 81.058; the civil action of § 81.0534 (penalties owed
"may be recovered in a civil action brought by the attorney general at the
request of the commission"), which sets no condition this file computes. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.NR.RailroadCommissionPenalties

/-! ## 1. Types -/

/-- One violation the commission charges. -/
structure Violation where
  /-- § 81.0531(a): the provision of the title, or the rule, order, license,
  permit or certificate violated, "pertain[s] to safety or the prevention or
  control of pollution". The further condition of (a), that the provision is
  "of this title" or the instrument is "issued under this title", is assumed. -/
  safetyOrPollution : Bool := true
  /-- § 81.0531(b)(1)–(2): the violation "is related to pipeline safety". -/
  pipelineSafety : Bool := false
  /-- § 81.0531(b-1): the days the violation continues. -/
  days : Nat := 1
  deriving DecidableEq, Repr

/-- § 81.0532: which way the assessment went. -/
inductive Route where
  /-- (b): "a public hearing has been held". -/
  | heard
  /-- (d): the person "fails to avail himself of the opportunity for a public hearing". -/
  | defaulted
  deriving DecidableEq, Repr

/-- What § 81.0532 asks about the assessment. -/
structure Assessment where
  /-- (a): the person charged "has been given an opportunity for a public hearing". -/
  opportunity : Bool := true
  /-- (b), (d): hearing held, or opportunity not taken. -/
  route : Route := .heard
  /-- (b): the commission made findings of fact and issued a written decision
  "as to the occurrence of the violation and the amount of the penalty". -/
  findingsAndDecision : Bool := false
  /-- (d): the commission "has determined that a violation did occur and the
  amount of the penalty that is warranted". -/
  determined : Bool := false
  deriving DecidableEq, Repr

/-- § 81.0533(b): what the person charged did with the penalty. -/
inductive Act where
  /-- (b)(1): "pay the penalty in full". -/
  | payInFull
  /-- (b)(2)(A): "forward the amount to the commission for placement in an escrow account". -/
  | escrow
  /-- (b)(2)(B): "post with the commission a supersedeas bond". -/
  | bond
  deriving DecidableEq, Repr

/-- What § 81.0533(b) and (d) ask about the person charged. -/
structure Response where
  /-- (b): "the day on which the decision or order is final as provided in
  Subchapter F, Chapter 2001, Government Code" (Gov't Code § 2001.144). -/
  final : Day
  /-- (b)(2): the person "seeks judicial review of either the amount of the
  penalty or the fact of the violation, or both". -/
  seeksReview : Bool := false
  /-- (b): what was done, and on which day; `none` if nothing was done. -/
  act : Option (Act × Day) := none
  /-- Gov't Code § 311.014(b): days that are a Saturday, Sunday or legal holiday. -/
  closed : Day → Bool := fun _ => false

/-- § 81.0533(c): what the commission must do after the court's determination. -/
inductive Remedy where
  /-- "remit the appropriate amount to the person, with accrued interest";
  the principal only, since the section gives no rate. -/
  | remit (principal : Cents)
  /-- "execute a release of such bond". -/
  | releaseBond
  /-- (c) is not triggered: the penalty stands in full. -/
  | nothing
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! The deadlines below end under Gov't Code § 311.014(b), applied by NR § 1.002:
"If the last day of any period is a Saturday, Sunday, or legal holiday, the
period is extended to include the next day that is not". That is Core's
`Day.rollPast` over the closed days. -/

namespace S0531

/-- (a): the person "may be assessed a civil penalty by the commission" only for
a violation that pertains "to safety or the prevention or control of pollution". -/
def a (v : Violation) : Bool := v.safetyOrPollution

/-- (b)(1): "$10,000 a day for each violation that is not related to pipeline safety". -/
def b1 : Cents := 10_000_00

/-- (b)(2): "$200,000 a day for each violation that is related to pipeline safety". -/
def b2 : Cents := 200_000_00

/-- (b): the daily cap for one violation. -/
def b (v : Violation) : Cents := if v.pipelineSafety then b2 else b1

/-- (b-1): "the maximum penalty that may be assessed for any related series of
violations related to pipeline safety may not exceed $2 million". -/
def b_1Cap : Cents := 2_000_000_00

/-- (b-1): "Each day a violation continues may be considered a separate
violation", so one violation's cap is the daily cap times its days.
**A choice:** "may be considered" leaves the commission free to count fewer
days; this is the most it may count. Nothing for a violation outside (a). -/
def b_1Uncapped (v : Violation) : Cents := if a v then b v * v.days else 0

/-- The pipeline-safety violations of a series, before the (b-1) cap. -/
def pipelineTotal (s : List Violation) : Cents :=
  ((s.filter (·.pipelineSafety)).map b_1Uncapped).sum

/-- The other violations of a series. (b-1) caps none of them. -/
def otherTotal (s : List Violation) : Cents :=
  ((s.filter (fun v => !v.pipelineSafety)).map b_1Uncapped).sum

/-- Maximum penalty for one "related series of violations": the
pipeline-safety part capped at $2 million under (b-1), the rest under (b)(1)
alone. Whether violations form a "related series" is an input: the text does
not define it (`relatedness_decides_exposure`).
**A choice:** (1) in a mixed series the $2 million cap covers only the
violations related to pipeline safety, and the others are added uncapped;
(b-1)'s "any related series of violations related to pipeline safety" could
also be read to cap the whole series. (2) The day-by-day violations of one
continuing violation always form one related series (`oneContinuing`, and each
inner list of `exposure`); the text does not say so. -/
def seriesMax (s : List Violation) : Cents :=
  min (pipelineTotal s) b_1Cap + otherTotal s

/-- Maximum exposure over several series that are not related to each other. -/
def exposure (series : List (List Violation)) : Cents :=
  (series.map seriesMax).sum

/-- One violation of the given kind continuing `n` days, alone in its series. -/
def oneContinuing (pipeline : Bool) (n : Nat) : Cents :=
  seriesMax [{ pipelineSafety := pipeline, days := n }]

end S0531

namespace S0532

/-- (a): "may be assessed only after the person charged ... has been given an
opportunity for a public hearing". -/
def a (x : Assessment) : Bool := x.opportunity

/-- (b): after a hearing, "the commission shall make findings of fact, and it
shall issue a written decision". -/
def b (x : Assessment) : Bool := x.route == .heard && x.findingsAndDecision

/-- (d): if the person fails to take the hearing, a penalty "may be assessed by
the commission after it has determined that a violation did occur and the
amount of the penalty that is warranted". -/
def d (x : Assessment) : Bool := x.route == .defaulted && x.determined

/-- A penalty may be assessed: (a), and (b) or (d) for the route taken.
**A choice:** (b)'s duty to "make findings of fact" and "issue a written
decision" is read as a condition of assessment on the hearing route; (b) states
a duty after the hearing, not in terms a precondition. -/
def mayAssess (x : Assessment) : Bool := a x && (b x || d x)

end S0532

namespace S0533

/-- (a): "On the issuance of an order finding that a violation has occurred, the
commission shall inform the person charged within 30 days of the amount". -/
def aDeadline (closed : Day → Bool) (issued : Day) : Day := (issued.plus 30).rollPast closed

/-- (b): the last day of "the 30-day period immediately following the day on
which the decision or order is final", counted under Gov't Code § 311.014. -/
def bDeadline (closed : Day → Bool) (final : Day) : Day := (final.plus 30).rollPast closed

/-- (b), read literally: a day inside "the 30-day period immediately following
the day" the order is final. Excludes that day and any day before it. -/
def bWindowLiteral (r : Response) (d : Day) : Bool :=
  r.final < d && d ≤ bDeadline r.closed r.final

/-- In time for (b). **A choice:** any day up to the deadline, including the day
the order becomes final and earlier; acting early is read as acting "within"
the period. The literal window is `bWindowLiteral`
(`early_payment_outside_literal_window`). -/
def timely (r : Response) (d : Day) : Bool := d ≤ bDeadline r.closed r.final

/-- (b)(1): "pay the penalty in full" in time. -/
def b1 (r : Response) : Bool :=
  match r.act with
  | some (.payInFull, d) => timely r d
  | _ => false

/-- (b)(2)(A): seeking review, "forward the amount to the commission for
placement in an escrow account" in time. -/
def b2A (r : Response) : Bool :=
  r.seeksReview && match r.act with
    | some (.escrow, d) => timely r d
    | _ => false

/-- (b)(2)(B): seeking review, "in lieu of payment into escrow, post with the
commission a supersedeas bond" in time. -/
def b2B (r : Response) : Bool :=
  r.seeksReview && match r.act with
    | some (.bond, d) => timely r d
    | _ => false

/-- (b): the person did one of the things (b) requires. -/
def b (r : Response) : Bool := b1 r || b2A r || b2B r

/-- (d)'s condition: money forwarded to the commission "within the time
provided by Subsection (b)", by paying it or placing it in escrow. -/
def forwardedMoney (r : Response) : Bool :=
  match r.act with
  | some (.payInFull, d) | some (.escrow, d) => timely r d
  | _ => false

/-- (d), word for word: "Failure to forward the money to the commission within
the time provided by Subsection (b) ... results in a waiver of all legal rights
to contest the violation or the amount of the penalty." A bond is not money
forwarded. -/
def dLiteral (r : Response) : Bool := !forwardedMoney r

/-- (d), read together with (b)(2)(B). **A choice:** a bond posted in time
"in lieu of payment into escrow" stands in for forwarding the money, so it
avoids the waiver. This is the reading that gives (b)(2)(B) effect for a
person who seeks review (Gov't Code § 311.021(2): "the entire statute is
intended to be effective"); see `d_bond_two_answers`. Held unconstitutional in
*EnRe* (1993); see the module header. -/
def dWaiver (r : Response) : Bool := !(forwardedMoney r || b2B r)

/-- (c): the commission acts "within the 30-day period immediately following
that determination". -/
def cDeadline (closed : Day → Bool) (determination : Day) : Day :=
  (determination.plus 30).rollPast closed

/-- (c) is triggered when the court determines "that no violation occurred or
that the amount of the penalty should be reduced or not assessed": the amount
left standing (`upheld`, 0 if none) is below the penalty. -/
def cTriggered (penalty upheld : Cents) : Bool := upheld < penalty

/-- (c): "if the penalty has been paid to the commission, remit the appropriate
amount ... or where a supersedeas bond has been posted, ... execute a release of
such bond". Escrowed money is paid to the commission: (b)(2)(A) forwards it
"to the commission" and (b)(2)(B) calls it "payment into escrow". The
appropriate amount is the part of the penalty not left standing. -/
def c (act : Act) (penalty upheld : Cents) : Remedy :=
  if cTriggered penalty upheld then
    match act with
    | .payInFull | .escrow => .remit (penalty - upheld)
    | .bond => .releaseBond
  else .nothing

end S0533

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.NR, "81.0531"), (.NR, "81.0532"), (.NR, "81.0533"), (.NR, "81.0534"),
   (.NR, "81.001"), (.NR, "81.054"), (.NR, "1.002"),
   (.GV, "311.002"), (.GV, "311.014"), (.GV, "311.021"), (.GV, "2001.144"),
   (.GV, "2001.145"), (.GV, "2001.146"), (.GV, "2001.171"), (.GV, "2001.174"),
   (.GV, "2001.176")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

open S0531 in
/-- One continuing violation, in closed form: a pipeline-safety violation is
capped at the lesser of $200,000 times the days and $2 million; any other at
$10,000 times the days, with no ceiling. -/
theorem oneContinuing_eq (p : Bool) (n : Nat) :
    oneContinuing p n = if p then min (200_000_00 * n) 2_000_000_00 else 10_000_00 * n := by
  cases p <;> simp [oneContinuing, seriesMax, pipelineTotal, otherTotal, b_1Uncapped, a, b,
    b1, b2, b_1Cap]

open S0531 in
/-- **The pipeline series cap binds from day 11 on.** A continuing
pipeline-safety violation's maximum falls below $200,000 times its days exactly
when it runs 11 days or more: ten days at $200,000 is exactly $2 million. -/
theorem pipeline_cap_binds_iff (n : Nat) :
    oneContinuing true n < 200_000_00 * n ↔ 11 ≤ n := by
  rw [oneContinuing_eq]
  unfold Cents
  simp only [Nat.min_def, ↓reduceIte]
  split <;> omega

open S0531 in
/-- From the tenth day on, a continuing pipeline-safety violation's maximum is
flat at $2 million; before it, it grows by $200,000 a day. -/
theorem pipeline_flat_from_day_10 (n : Nat) :
    (10 ≤ n → oneContinuing true n = 2_000_000_00) ∧
    (n ≤ 10 → oneContinuing true n = 200_000_00 * n) := by
  rw [oneContinuing_eq]
  unfold Cents
  simp only [Nat.min_def, ↓reduceIte]
  constructor <;> intro h <;> split <;> omega

open S0531 in
/-- **No series cap for other violations.** A continuing violation not related
to pipeline safety can draw more than any given amount: (b-1)'s $2 million
proviso is limited to pipeline safety. -/
theorem non_pipeline_unbounded (B : Cents) : ∃ n, B < oneContinuing false n :=
  ⟨B + 1, by rw [oneContinuing_eq]; unfold Cents at *; simp only [Bool.false_eq_true, ↓reduceIte]; omega⟩

open S0531 in
/-- The lower daily cap can give the higher total. From day 201 on, a continuing
violation not related to pipeline safety ($10,000 a day, no ceiling) can draw a
larger penalty than the same days of a pipeline-safety violation ($200,000 a
day, capped at $2 million). -/
theorem non_pipeline_overtakes (n : Nat) :
    oneContinuing true n < oneContinuing false n ↔ 201 ≤ n := by
  rw [oneContinuing_eq, oneContinuing_eq]
  unfold Cents
  simp only [Nat.min_def, Bool.false_eq_true, ↓reduceIte]
  split <;> omega

open S0531 in
/-- More days never lower the maximum. -/
theorem oneContinuing_mono (p : Bool) (m n : Nat) (h : m ≤ n) :
    oneContinuing p m ≤ oneContinuing p n := by
  rw [oneContinuing_eq, oneContinuing_eq]
  unfold Cents
  cases p <;> simp only [Nat.min_def, Bool.false_eq_true, ↓reduceIte] <;>
    (repeat' split) <;> omega

open S0531 in
/-- **"Related series" decides the cap, and the text does not define it.** Two
pipeline-safety violations continuing 11 days each: treated as one related
series the maximum is $2 million; treated as two unrelated series it is
$4 million. -/
theorem relatedness_decides_exposure :
    let v : Violation := { pipelineSafety := true, days := 11 }
    exposure [[v, v]] = 2_000_000_00 ∧ exposure [[v], [v]] = 4_000_000_00 := by
  simp [exposure, seriesMax, pipelineTotal, otherTotal, b_1Uncapped, a, b, b2, b_1Cap]

open S0531 in
/-- The (b-1) cap reaches violations that are separate on one day, not only days
of one violation ("any related series of violations"): fifteen related one-day
pipeline-safety violations would be $3 million under (b)(2) alone, and are
capped at $2 million. -/
theorem fifteen_same_day_pipeline_violations :
    seriesMax (List.replicate 15 { pipelineSafety := true }) = 2_000_000_00 := by
  simp [seriesMax, pipelineTotal, otherTotal, b_1Uncapped, a, b, b2, b_1Cap, List.replicate]

/-- § 81.0532(d): when the person did not take the hearing, findings of fact
play no part; the penalty may be assessed exactly when there was an opportunity
for a hearing ((a)) and the commission "has determined that a violation did
occur and the amount of the penalty that is warranted". -/
theorem default_route_needs_no_findings (x : Assessment) (h : x.route = .defaulted) :
    S0532.mayAssess x = (x.opportunity && x.determined) := by
  have hne : (Route.defaulted == Route.heard) = false := by decide
  simp only [S0532.mayAssess, S0532.a, S0532.b, S0532.d, h, hne]
  cases x.opportunity <;> cases x.determined <;> rfl

/-- Gov't Code § 311.014(b) leaves a last day that is open alone. -/
theorem rollPast_open (closed : Day → Bool) (d : Day) (fuel : Nat) (h : closed d = false) :
    d.rollPast closed fuel = d := by
  cases fuel <;> simp [Day.rollPast, h]

/-- With no weekend or holiday at the end, the literal (b) window,
"the 30-day period immediately following the day" of finality, is days 1 to 30
after it. -/
theorem window_is_days_1_to_30 (r : Response) (hc : r.closed (r.final.plus 30) = false) (d : Day) :
    S0533.bWindowLiteral r d = true ↔ ∃ k, 1 ≤ k ∧ k ≤ 30 ∧ d = r.final.plus k := by
  have h := rollPast_open r.closed (r.final.plus 30) 31 hc
  simp only [S0533.bWindowLiteral, S0533.bDeadline, h, Bool.and_eq_true, decide_eq_true_eq]
  simp only [Day.lt_def, Day.le_def, Day.plus]
  constructor
  · intro ⟨h1, h2⟩
    exact ⟨d.n - r.final.n, by omega, by omega, congrArg LawCore.Day.mk (by omega)⟩
  · rintro ⟨k, h1, h2, rfl⟩
    dsimp only
    omega

/-- **The waiver follows from a missed deadline**, on either reading of (d):
whatever was done, if it was done after the (b) deadline, all rights to contest
are waived. -/
theorem waiver_of_late_act (r : Response) (k : Act) (d : Day) (hact : r.act = some (k, d))
    (hlate : S0533.bDeadline r.closed r.final < d) :
    S0533.dLiteral r = true ∧ S0533.dWaiver r = true := by
  have ht : S0533.timely r d = false := by
    simp only [S0533.timely, decide_eq_false_iff_not, Day.le_def, Day.lt_def] at *
    omega
  cases k <;> simp [S0533.dLiteral, S0533.dWaiver, S0533.forwardedMoney, S0533.b2B, hact, ht]

/-- Doing nothing is a waiver on either reading. -/
theorem waiver_of_nothing (r : Response) (hact : r.act = none) :
    S0533.dLiteral r = true ∧ S0533.dWaiver r = true := by
  simp [S0533.dLiteral, S0533.dWaiver, S0533.forwardedMoney, S0533.b2B, hact]

/-- Paying in full or escrowing in time, as (b)(1) and (b)(2)(A) ask, avoids
the waiver on either reading. -/
theorem money_in_time_avoids_waiver (r : Response) (h : S0533.b1 r || S0533.b2A r) :
    S0533.dLiteral r = false ∧ S0533.dWaiver r = false := by
  simp only [S0533.b1, S0533.b2A, Bool.or_eq_true, Bool.and_eq_true] at h
  simp only [S0533.dLiteral, S0533.dWaiver, S0533.forwardedMoney]
  split at h <;> simp_all <;> split <;> simp_all

/-- The reading chosen for (d) is narrower than its words: every waiver under
`dWaiver` is a waiver under `dLiteral`. -/
theorem dWaiver_narrower (r : Response) (h : S0533.dWaiver r = true) :
    S0533.dLiteral r = true := by
  simp only [S0533.dWaiver, S0533.dLiteral, Bool.not_eq_true', Bool.or_eq_false_iff] at *
  exact h.1

/-- **(b) and (d) give two answers for a bond.** A person seeking review posts a
supersedeas bond ten days after the order is final, as (b)(2)(B) allows "in lieu
of payment into escrow". That complies with (b); but no money was forwarded, and
(d) on its words makes "failure to forward the money" a waiver. Reading the
section as a whole, so that (b)(2)(B) has effect (Gov't Code § 311.021(2)),
avoids the waiver: `dWaiver`. -/
theorem d_bond_two_answers :
    let r : Response := { final := date 2026 1 1, seeksReview := true, act := some (.bond, date 2026 1 11) }
    S0533.b r = true ∧ S0533.dLiteral r = true ∧ S0533.dWaiver r = false := by decide

/-- **A payment made early is outside the literal window.** Paying in full on the
day the order becomes final is not "within the 30-day period immediately
following" that day; `timely` (the choice made here) counts it. -/
theorem early_payment_outside_literal_window :
    let r : Response := { final := date 2026 1 1, act := some (.payInFull, date 2026 1 1) }
    S0533.bWindowLiteral r (date 2026 1 1) = false ∧ S0533.b1 r = true := by decide

/-- **(c) orders the same bond release on any reduction.** Where money was
paid, what is remitted depends on how far the court reduced the penalty; where a
bond was posted, (c) says only "execute a release of such bond" and provides
no partial release, so the remedy is the same however much of the penalty
stands. (The bond is in any case "effective until all judicial review of the
order or decision is final", (b)(2)(B).) -/
theorem c_bond_release_unconditional (penalty u v : Cents) (hu : u < penalty) (hv : v < penalty) :
    S0533.c .bond penalty u = S0533.c .bond penalty v ∧
    (u ≠ v → S0533.c .escrow penalty u ≠ S0533.c .escrow penalty v) := by
  simp only [S0533.c, S0533.cTriggered, decide_eq_true hu, decide_eq_true hv, ↓reduceIte,
    true_and, ne_eq, Remedy.remit.injEq]
  unfold Cents at *
  omega

/-- (c) never remits more than the penalty, and remits all of it when the court
finds no violation. -/
theorem refund_bounds (act : Act) (penalty upheld x : Cents)
    (h : S0533.c act penalty upheld = .remit x) :
    x ≤ penalty ∧ (upheld = 0 → x = penalty) := by
  unfold S0533.c at h
  split at h
  · cases act <;> simp at h <;> subst h <;>
      exact ⟨Nat.sub_le _ _, fun h0 => by subst h0; exact Nat.sub_zero _⟩
  · simp at h

/-! ### Worked cases -/

open S0531 in
-- A gas-line leak not reported for 30 days, related to pipeline safety: $2 million at most.
example : oneContinuing true 30 = 2_000_000_00 := by rw [oneContinuing_eq]; decide
open S0531 in
-- An unplugged well leaking for 30 days, not pipeline safety: $300,000 at most.
example : oneContinuing false 30 = 300_000_00 := by rw [oneContinuing_eq]; decide
-- Final January 1, 2026; the 30th day after, January 31, is a Saturday: a payment on
-- Monday, February 2 (day 32) is in time.
example :
    S0533.b1 { final := date 2026 1 1, act := some (.payInFull, date 2026 2 2),
               closed := isWeekend } = true := by decide
-- An order issued that day: notice of the amount by the same Monday.
example : S0533.aDeadline isWeekend (date 2026 1 1) = date 2026 2 2 := by decide

namespace CaseLaw

/-- `S0531.seriesMax`, `exposure`: which violations of a mixed series the (b-1) cap covers. -/
def mixedSeriesCapScope : OpenQuestion where
  sections := [(.NR, "81.0531")]
  question := "In a related series that mixes violations related to pipeline safety with \
    others, does the $2 million cap of § 81.0531(b-1) on 'any related series of violations \
    related to pipeline safety' cover only the pipeline-safety violations, or the whole series?"
  assumed := "Only the pipeline-safety violations; the others are added uncapped under \
    (b)(1) (`S0531.seriesMax`)."

/-- `S0531.oneContinuing`, `exposure`, `pipeline_cap_binds_iff`, `pipeline_flat_from_day_10`. -/
def continuingIsOneSeries : OpenQuestion where
  sections := [(.NR, "81.0531")]
  question := "When each day of a continuing pipeline-safety violation is considered a \
    separate violation under § 81.0531(b-1), do those daily violations always form one \
    'related series' subject to the $2 million cap?"
  assumed := "Yes: the days of one continuing violation are one related series \
    (`S0531.oneContinuing`, and each inner list of `S0531.exposure`)."

/-- `S0532.mayAssess`, `S0532.b`. -/
def findingsConditionAssessment : OpenQuestion where
  sections := [(.NR, "81.0532")]
  question := "After a public hearing, are the findings of fact and written decision that \
    § 81.0532(b) says the commission 'shall' make a condition of a valid assessment, or only \
    a duty whose breach does not by itself bar the penalty?"
  assumed := "A condition: on the hearing route a penalty may be assessed only with findings \
    and a written decision (`S0532.mayAssess`)."

/-- `S0533.timely`, `S0533.b1`, `S0533.b2A`, `S0533.b2B`, `early_payment_outside_literal_window`. -/
def earlyActIsWithinPeriod : OpenQuestion where
  sections := [(.NR, "81.0533")]
  question := "Does paying, escrowing or bonding on or before the day the order is final \
    satisfy § 81.0533(b), which speaks of acting 'within the 30-day period immediately \
    following' that day?"
  assumed := "Yes: any day up to the end of the period counts (`S0533.timely`), not only the \
    literal window (`S0533.bWindowLiteral`)."

/-- `S0533.dWaiver`, `d_bond_two_answers`, `dWaiver_narrower`. -/
def bondAvoidsWaiver : OpenQuestion where
  sections := [(.NR, "81.0533"), (.GV, "311.021")]
  question := "Does a person seeking review who posts a supersedeas bond in time under \
    § 81.0533(b)(2)(B) avoid the waiver of (d), which is triggered by 'failure to forward the \
    money to the commission'?"
  assumed := "Yes: a timely bond avoids the waiver (`S0533.dWaiver`), giving (b)(2)(B) effect \
    under Gov't Code § 311.021(2); the literal reading is kept as `S0533.dLiteral`."

theorem mixedSeriesCapScope_settled : Settled mixedSeriesCapScope := sorry
theorem continuingIsOneSeries_settled : Settled continuingIsOneSeries := sorry
theorem findingsConditionAssessment_settled : Settled findingsConditionAssessment := sorry
theorem earlyActIsWithinPeriod_settled : Settled earlyActIsWithinPeriod := sorry
theorem bondAvoidsWaiver_settled : Settled bondAvoidsWaiver := sorry

end CaseLaw

end TxLaw.Rules.NR.RailroadCommissionPenalties
