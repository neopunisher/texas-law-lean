import TxLaw.Rules.Core

/-!
# Property Code §§ 53.052, 53.056, 53.057, 53.158: mechanic's lien deadlines

When a mechanic's lien affidavit must be filed (§ 53.052(a)–(d)), when a
derivative claimant's notice of unpaid labor or materials must be sent
(§ 53.056(a-1)), when a notice of unpaid retainage must be sent (§ 53.057(a),
(a-1)), and when suit to foreclose must be brought (§ 53.158(a), (a-2)).
Weekends and holidays come from § 53.003(e), which reaches every deadline "to
take any action required under this chapter", suit to foreclose included;
definitions from § 53.001. Written from the official text as downloaded
(current through 2025).

Most deadlines are "the 15th day of the Nth month after" a month, so a date's
month is what counts (`Date.monthIdx`, months since year 0). The retainage
notice counts days ("the 30th day after the date"), so days are stepped one at
a time through a Gregorian calendar (`next`, `addDays`).

Stated as theorems rather than settled quietly:
* § 53.052(c) and (d) give two deadlines to a residential retainage claimant
  (`c_and_d_give_two_deadlines`); `S052.derivative` takes (d).
* § 53.057(a)'s "to the extent ... not included wholly or partly" reads two
  ways (`retainage_notice_readings_differ`).
* The anniversary of February 29 in a year without one (`anniv`).

Read from the text, not left open: § 53.003(e) moves "the last day a claimant
may file" and so the § 53.158(a) suit deadline
(`weekend_extension_moves_suit_deadline`); and an (a-2) agreement can only
"extend", never shorten, the (a) period (`extension_cannot_shorten`).

Not modelled: whether a lien exists at all (§§ 53.021–53.026); the place and
indexing of filing (§ 53.052(e)); notice forms and delivery (§ 53.056(a-2)–(a-4),
§ 53.057(a-2)–(a-3), § 53.003(b)–(d)); § 53.057(f) (lien on reserved funds);
§ 53.158(a-1) and recording under (a-2); which days are legal holidays (a
parameter here). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.MechanicsLienDeadlines

/-! ## 1. Types -/

/-! ### Calendar: arithmetic the deadlines need, not law -/

/-- A calendar date. Month 1–12, day 1–31 (see `Date.valid`). -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- Gregorian leap year. -/
def leap (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

/-- Days in month `m` of year `y`. -/
def daysIn (y m : Nat) : Nat :=
  if m == 2 then (if leap y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30 else 31

def Date.valid (d : Date) : Bool :=
  1 ≤ d.month && d.month ≤ 12 && 1 ≤ d.day && d.day ≤ daysIn d.year d.month

/-- Months since January of year 0: what "the month in which" a thing happened picks out. -/
def Date.monthIdx (d : Date) : Nat := d.year * 12 + (d.month - 1)

/-- Strictly earlier, in calendar order. -/
def Date.lt (a b : Date) : Bool :=
  a.year < b.year || (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day < b.day)))

/-- On or before. -/
def Date.le (a b : Date) : Bool :=
  a.year < b.year || (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

def earlier (a b : Date) : Date := if a.le b then a else b
def later (a b : Date) : Date := if a.le b then b else a

/-- The 15th day of the month with index `mi`. -/
def fifteenth (mi : Nat) : Date := ⟨mi / 12, mi % 12 + 1, 15⟩

/-- "the 15th day of the `n`th month after the month in which" `d` falls. -/
def fifteenthAfter (n : Nat) (d : Date) : Date := fifteenth (d.monthIdx + n)

/-- The next calendar day. -/
def next (d : Date) : Date :=
  if d.day < daysIn d.year d.month then { d with day := d.day + 1 }
  else if d.month < 12 then ⟨d.year, d.month + 1, 1⟩
  else ⟨d.year + 1, 1, 1⟩

/-- "the `n`th day after the date" `d`. -/
def addDays (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => next (addDays d n)

/-- The `k`th anniversary of `d`. **A choice:** the anniversary of February 29
in a year without one is February 28. If an anniversary is a count of `12 * k`
months from `d`, Gov't Code § 311.014(c) (applied to this code by Prop. Code
§ 1.002) ends it on "the last day of that month", February 28; § 53.158 does
not say whether it is such a count (see `CaseLaw.leapDayAnniversary`). -/
def anniv (k : Nat) (d : Date) : Date :=
  ⟨d.year + k, d.month, min d.day (daysIn (d.year + k) d.month)⟩

/-- Day of the week, 0 = Sunday … 6 = Saturday (Sakamoto's method). -/
def weekday (d : Date) : Nat :=
  let t : Nat := match d.month with
    | 1 => 0 | 2 => 3 | 3 => 2 | 4 => 5 | 5 => 0 | 6 => 3
    | 7 => 5 | 8 => 1 | 9 => 4 | 10 => 6 | 11 => 2 | _ => 4
  let y := if d.month < 3 then d.year - 1 else d.year
  (y + y / 4 - y / 100 + y / 400 + t + d.day) % 7

/-- Which days are legal holidays. § 53.003(e) does not list them; a parameter. -/
abbrev Holidays := Date → Bool

def noHolidays : Holidays := fun _ => false

/-- "a Saturday, Sunday, or legal holiday" (§ 53.003(e)). -/
def closed (hol : Holidays) (d : Date) : Bool := weekday d == 0 || weekday d == 6 || hol d

/-- Step forward past closed days, at most `fuel` of them. -/
def rollForward (hol : Holidays) : Nat → Date → Date
  | 0, d => d
  | n + 1, d => if closed hol d then rollForward hol n (next d) else d

/-! ### Facts the sections ask about -/

/-- § 53.001(10): a "residential construction project" is one for a residence
under a residential construction contract; anything else is `other`. -/
inductive Project where
  | residential | other
  deriving DecidableEq, Repr

/-- An original contractor's claim. § 53.052(a). -/
structure OriginalFacts where
  /-- (a)(1) "projects other than residential" / (a)(2) "residential construction projects" -/
  project : Project := .other
  /-- (a): a day in "the month in which the original contractor's work was
  completed, terminated, or abandoned" -/
  workEnded : Date
  deriving DecidableEq, Repr

/-- A claimant other than an original contractor. § 53.052(b)–(d). -/
structure DerivFacts where
  /-- (c): "a lien arising from a residential construction project" -/
  project : Project := .other
  /-- (b)(1), (c)(1): a day in "the month the claimant last provided labor or materials" -/
  lastLabor : Date
  /-- (b)(2), (c)(2): a day in the month the last undelivered specially
  fabricated materials "would normally have been required" to be delivered -/
  fabDue : Option Date := none
  /-- (d): "claiming a lien for retainage": true when the lien claimed is for
  retainage only. A claim for both retainage and other unpaid amounts is two
  `DerivFacts`, one for each part (see `S052.derivative`). -/
  retainage : Bool := false
  /-- (d): a day in the month "the original contract under which the claimant
  performed was completed, terminated, or abandoned" -/
  originalEnded : Date
  deriving DecidableEq, Repr

/-- A claim for unpaid retainage. § 53.057. -/
structure RetainageFacts where
  /-- (a): "whose contract provides for retainage" -/
  providesRetainage : Bool := true
  /-- (a): the claim for unpaid retainage, in cents -/
  claimed : Cents := 0
  /-- (a): the part of it "included ... in a notice provided under Section 53.056", in cents -/
  includedIn056 : Cents := 0
  /-- (a-1)(1): "the date the claimant's contract is completed, terminated, or abandoned" -/
  claimantContractEnded : Date
  /-- (a-1)(2): "the date the original contract is terminated or abandoned";
  `none` if it was completed, or has not ended -/
  originalTerminatedOrAbandoned : Option Date := none
  deriving DecidableEq, Repr

/-- § 53.158(a-2): an agreement to extend the limitations period. -/
structure Agreement where
  /-- "a written agreement" -/
  written : Bool := true
  /-- "with the then-current record owner of the property" -/
  withRecordOwner : Bool := true
  /-- when the claimant "enters into" it -/
  enteredOn : Date
  /-- the date it extends the period to -/
  extendsTo : Date
  deriving DecidableEq, Repr

/-- § 53.158. -/
structure SuitFacts where
  /-- (a): "the last day a claimant may file the lien affidavit under Section
  53.052", that is the § 53.052 deadline as moved by § 53.003(e)
  (compute it with `S158.lastFilingDay`) -/
  lastFilingDay : Date
  /-- (a-2): "the date the claimant filed the lien affidavit" -/
  filedOn : Date
  /-- (a-2) -/
  agreement : Option Agreement := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

namespace S003
/-- § 53.003(e): if "the deadline or the last day of the period is a Saturday,
Sunday, or legal holiday, the period is extended to include the next day" that
is not. Fourteen closed days in a row are assumed not to occur. -/
def e (hol : Holidays) (d : Date) : Date := rollForward hol 14 d
end S003

namespace S052
/-- (a)(1): other than residential, "not later than the 15th day of the fourth month after" -/
def a1 (f : OriginalFacts) : Date := fifteenthAfter 4 f.workEnded
/-- (a)(2): residential, "the 15th day of the third month after" -/
def a2 (f : OriginalFacts) : Date := fifteenthAfter 3 f.workEnded
/-- (a): the original contractor's deadline. -/
def a (f : OriginalFacts) : Date :=
  match f.project with | .residential => a2 f | .other => a1 f

/-- (b), (c): "the later of" the last-labor month and the fabricated-materials month. -/
def trigger (f : DerivFacts) : Nat :=
  max f.lastLabor.monthIdx ((f.fabDue.map Date.monthIdx).getD 0)
/-- (b): "the 15th day of the fourth month after the later of" -/
def b (f : DerivFacts) : Date := fifteenth (trigger f + 4)
/-- (c): residential, "the 15th day of the third month after the later of" -/
def c (f : DerivFacts) : Date := fifteenth (trigger f + 3)
/-- (d): retainage, "the 15th day of the third month after the month in which
the original contract ... was completed, terminated, or abandoned" -/
def d (f : DerivFacts) : Date := fifteenthAfter 3 f.originalEnded
/-- Who (c) reaches. -/
def cApplies (f : DerivFacts) : Bool := f.project == .residential
/-- Who (d) reaches. -/
def dApplies (f : DerivFacts) : Bool := f.retainage

/-- A derivative claimant's deadline. (b) yields to (c) and (d) by its own
words ("Except as provided by Subsection (c) or (d)"). **A choice:** when both
(c) and (d) reach a claim, (d) is taken, as the provision addressed to
retainage; the text gives no order between them (`c_and_d_give_two_deadlines`).
(d) reaches only "a lien for retainage": a claim mixing retainage with other
unpaid amounts is split, the retainage part computed here with `retainage :=
true` and the rest with `retainage := false` under (b) or (c). -/
def derivative (f : DerivFacts) : Date :=
  if dApplies f then d f else if cApplies f then c f else b f
end S052

namespace S056
/-- (a-1)(1): other than residential, "not later than the 15th day of the third
month after the month during which" the labor or materials were provided (A) or
undelivered fabricated materials would normally have been delivered (B). -/
def a1_1 (m : Date) : Date := fifteenthAfter 3 m
/-- (a-1)(2): residential, "the 15th day of the second month after". -/
def a1_2 (m : Date) : Date := fifteenthAfter 2 m
/-- (a-1): the notice deadline for labor or materials of the month containing `m`. -/
def a1 (p : Project) (m : Date) : Date :=
  match p with | .residential => a1_2 m | .other => a1_1 m
end S056

namespace S057
/-- (a): how much retainage needs a notice under this section, reading "to the
extent that a claim ... is not included wholly or partly in a notice provided
under Section 53.056" as the part not so included. **A choice**; see
`aWhollyOrPartly` and `retainage_notice_readings_differ`. -/
def a (r : RetainageFacts) : Cents :=
  if r.providesRetainage then r.claimed - r.includedIn056 else 0
/-- (a), the other reading: a claim included even partly in a § 53.056 notice
needs no notice here; one not included at all needs it in full. -/
def aWhollyOrPartly (r : RetainageFacts) : Cents :=
  if r.providesRetainage && r.includedIn056 == 0 then r.claimed else 0
/-- (a-1)(1): "the 30th day after the date the claimant's contract is completed,
terminated, or abandoned" -/
def a1_1 (r : RetainageFacts) : Date := addDays r.claimantContractEnded 30
/-- (a-1)(2): "the 30th day after the date the original contract is terminated
or abandoned"; no date when it was not. -/
def a1_2 (r : RetainageFacts) : Option Date :=
  r.originalTerminatedOrAbandoned.map (addDays · 30)
/-- (a-1): "not later than the earlier of" (1) and (2). When (2) names no date,
(1) alone is the deadline. If the original contract was completed, (2) is
never triggered. If it had not ended when the claimant's contract did, a later
termination or abandonment gives a (2) date after the (1) date, so (1) governs
either way. -/
def a1 (r : RetainageFacts) : Date :=
  match a1_2 r with | none => a1_1 r | some t => earlier (a1_1 r) t
end S057

namespace S158
/-- The "last day a claimant may file the lien affidavit under Section 53.052":
the § 53.052 deadline as moved by § 53.003(e), which applies "In determining the
deadline ... to take any action required under this chapter". Filing the
affidavit is such an action, so on the moved day the claimant still may file;
"under Section 53.052" says which affidavit, not which date. -/
def lastFilingDay (hol : Holidays) (deadline052 : Date) : Date := S003.e hol deadline052
/-- (a): "not later than the first anniversary of the last day a claimant may
file the lien affidavit", before § 53.003(e) is applied to the anniversary. -/
def a (s : SuitFacts) : Date := anniv 1 s.lastFilingDay
/-- (a) with § 53.003(e): bringing suit is an "action required under this
chapter", so a suit deadline on a Saturday, Sunday or legal holiday moves to the
next day that is not. This is the last day of "the limitations period
established under Subsection (a)". -/
def aDue (hol : Holidays) (s : SuitFacts) : Date := S003.e hol (a s)
/-- (a-2): the cap, "the second anniversary of the date the claimant filed the lien affidavit". -/
def a2cap (s : SuitFacts) : Date := anniv 2 s.filedOn
/-- (a-2): does the agreement extend the period? It must be "a written
agreement with the then-current record owner" entered "before the expiration of
the limitations period established under Subsection (a)", read as on or before
`aDue`, the last day of that period. -/
def a2ok (hol : Holidays) (s : SuitFacts) (g : Agreement) : Bool :=
  g.written && g.withRecordOwner && g.enteredOn.le (aDue hol s)
/-- The last day of the period before § 53.003(e) is applied to it. Under (a-2)
the period "may be extended to not later than" the cap. The period can only be
"extended": an agreed date or cap earlier than the (a) date does not shorten
it, so the (a) date stands (`extension_cannot_shorten`). This is the plain
meaning of "extended", not a gap. -/
def period (hol : Holidays) (s : SuitFacts) : Date :=
  match s.agreement with
  | some g => if a2ok hol s g then later (a s) (earlier g.extendsTo (a2cap s)) else a s
  | none => a s
/-- The suit deadline, (a) or (a-2), moved by § 53.003(e) if it falls on a
Saturday, Sunday or legal holiday. -/
def a2 (hol : Holidays) (s : SuitFacts) : Date := S003.e hol (period hol s)
end S158

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PR, "1.002"), (.PR, "53.001"), (.PR, "53.003"), (.PR, "53.052"), (.PR, "53.055"),
   (.PR, "53.056"), (.PR, "53.057"), (.PR, "53.158"), (.GV, "311.014"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Calendar facts used below -/

theorem Date.lt_iff (a b : Date) : a.lt b = true ↔
    (a.year < b.year ∨ a.year = b.year ∧ (a.month < b.month ∨ a.month = b.month ∧ a.day < b.day)) := by
  simp [Date.lt]

theorem Date.le_iff (a b : Date) : a.le b = true ↔
    (a.year < b.year ∨ a.year = b.year ∧ (a.month < b.month ∨ a.month = b.month ∧ a.day ≤ b.day)) := by
  simp [Date.le]

theorem Date.valid_iff (d : Date) : d.valid = true ↔
    1 ≤ d.month ∧ d.month ≤ 12 ∧ 1 ≤ d.day ∧ d.day ≤ daysIn d.year d.month := by
  simp [Date.valid, and_assoc]

theorem fifteenth_lt {i j : Nat} (h : i < j) : (fifteenth i).lt (fifteenth j) = true := by
  rw [Date.lt_iff]; simp only [fifteenth]; omega

theorem le_trans' {a b c : Date} (h₁ : a.le b = true) (h₂ : b.le c = true) : a.le c = true := by
  simp only [Date.le_iff] at *; omega

theorem le_lt_trans {a b c : Date} (h₁ : a.le b = true) (h₂ : b.lt c = true) : a.lt c = true := by
  simp only [Date.le_iff, Date.lt_iff] at *; omega

theorem earlier_le_right (a b : Date) : (earlier a b).le b = true := by
  unfold earlier; split
  · assumption
  · simp [Date.le_iff]

theorem later_le {a b c : Date} (ha : a.le c = true) (hb : b.le c = true) :
    (later a b).le c = true := by
  unfold later; split <;> assumption

theorem daysIn_bounds (y m : Nat) : 28 ≤ daysIn y m ∧ daysIn y m ≤ 31 := by
  unfold daysIn; split <;> (try split) <;> omega

/-- Anniversaries keep calendar order. -/
theorem anniv_mono (k : Nat) {a b : Date} (h : a.le b = true) : (anniv k a).le (anniv k b) = true := by
  obtain ⟨y₁, m₁, d₁⟩ := a
  obtain ⟨y₂, m₂, d₂⟩ := b
  rw [Date.le_iff] at *
  simp only [anniv] at *
  rcases h with h | ⟨rfl, h | ⟨rfl, h⟩⟩
  · omega
  · omega
  · right; refine ⟨rfl, Or.inr ⟨rfl, ?_⟩⟩; omega

/-- Days in the month with index `mi`. -/
def dimIdx (mi : Nat) : Nat := daysIn (mi / 12) (mi % 12 + 1)

/-- Proof device, never evaluated: days from year 0 to the first of month `mi`. -/
def firstDay : Nat → Nat
  | 0 => 0
  | m + 1 => firstDay m + dimIdx m

theorem firstDay_grows (m k : Nat) : firstDay m + 28 * k ≤ firstDay (m + k) := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [← Nat.add_assoc]; simp only [firstDay]
    have := (daysIn_bounds ((m + k) / 12) ((m + k) % 12 + 1)).1
    simp only [dimIdx]; omega

/-- A day's position on the calendar line. -/
def phi (d : Date) : Nat := firstDay d.monthIdx + d.day

theorem next_step (e : Date) (h : e.valid = true) :
    (next e).valid = true ∧ phi (next e) = phi e + 1 := by
  obtain ⟨y, m, d⟩ := e
  rw [Date.valid_iff] at h
  dsimp only at h
  obtain ⟨h1, h2, h3, h4⟩ := h
  unfold next
  dsimp only
  rw [Date.valid_iff]
  have hq : (y * 12 + (m - 1)) / 12 = y := by omega
  have hr : (y * 12 + (m - 1)) % 12 + 1 = m := by omega
  split
  · simp only [phi, Date.monthIdx]; omega
  · have hb := daysIn_bounds y (m + 1)
    have hb1 := daysIn_bounds (y + 1) 1
    split
    · simp only [phi, Date.monthIdx]
      refine ⟨by omega, ?_⟩
      have hi : y * 12 + (m + 1 - 1) = (y * 12 + (m - 1)) + 1 := by omega
      rw [hi]; simp only [firstDay, dimIdx, hq, hr]; omega
    · simp only [phi, Date.monthIdx]
      refine ⟨by omega, ?_⟩
      have hm : m = 12 := by omega
      subst hm
      have hi : (y + 1) * 12 + (1 - 1) = (y * 12 + (12 - 1)) + 1 := by omega
      rw [hi]; simp only [firstDay, dimIdx, hq, hr]; omega

theorem addDays_step (d : Date) (h : d.valid = true) (k : Nat) :
    (addDays d k).valid = true ∧ phi (addDays d k) = phi d + k := by
  induction k with
  | zero => exact ⟨h, rfl⟩
  | succ k ih =>
    have := next_step _ ih.1
    exact ⟨this.1, by simp only [addDays]; omega⟩

/-- Thirty days after any day of a month fall no later than two months on. -/
theorem addDays30_month (d : Date) (h : d.valid = true) :
    (addDays d 30).monthIdx ≤ d.monthIdx + 2 := by
  have ⟨hv, hp⟩ := addDays_step d h 30
  generalize addDays d 30 = e at hv hp
  rw [Date.valid_iff] at h hv
  simp only [phi] at hp
  apply Classical.byContradiction; intro hlt
  have g1 := firstDay_grows d.monthIdx 3
  have g2 := firstDay_grows (d.monthIdx + 3) (e.monthIdx - (d.monthIdx + 3))
  have he : d.monthIdx + 3 + (e.monthIdx - (d.monthIdx + 3)) = e.monthIdx := by omega
  rw [he] at g2
  have hb := daysIn_bounds d.year d.month
  omega

/-! ### What the sections say -/

/-- **Residential is never later.** For the same month, each residential
deadline is a month before its nonresidential counterpart: § 53.052(a)(2)
before (a)(1), (c) before (b), and § 53.056(a-1)(2) before (a-1)(1). -/
theorem residential_never_later (e m : Date) (f : DerivFacts) :
    (S052.a { project := .residential, workEnded := e }).lt
      (S052.a { project := .other, workEnded := e }) = true ∧
    (S052.c f).lt (S052.b f) = true ∧
    (S056.a1 .residential m).lt (S056.a1 .other m) = true :=
  ⟨fifteenth_lt (by simp only; omega), fifteenth_lt (by omega),
    fifteenth_lt (by omega)⟩

/-- **Notice precedes the affidavit.** For every month in which a derivative
claimant provided labor or materials up to the last, the § 53.056 notice for
that month is due strictly before the § 53.052(b) or (c) affidavit, on either
kind of project (claims other than retainage). -/
theorem notice_precedes_affidavit (f : DerivFacts) (m : Date) (hr : f.retainage = false)
    (hm : m.monthIdx ≤ S052.trigger f) :
    (S056.a1 f.project m).lt (S052.derivative f) = true := by
  cases hp : f.project <;>
    simp only [S052.derivative, S052.dApplies, S052.cApplies, hr, hp, S056.a1, S056.a1_1,
      S056.a1_2, S052.b, S052.c, fifteenthAfter] <;> simp <;> exact fifteenth_lt (by omega)

/-- For a nonresidential claimant whose work ends in the month the original
contract is completed, the retainage affidavit under (d) is due a month before
an affidavit under (b) would be. -/
theorem retainage_affidavit_sooner (f : DerivFacts) (hf : f.fabDue = none)
    (h : f.lastLabor.monthIdx = f.originalEnded.monthIdx) : (S052.d f).lt (S052.b f) = true := by
  simp only [S052.d, S052.b, S052.trigger, fifteenthAfter, hf, Option.map_none, Option.getD_none, h]
  exact fifteenth_lt (by omega)

/-- **(c) and (d) give two deadlines.** A residential subcontractor who last
worked in January 2026 claims retainage on an original contract completed in
June 2026. (c) requires filing by April 15, 2026; (d) allows until
September 15, 2026. Both say "must file ... not later than"; neither yields to
the other, each is special in its own way, so § 311.026 does not choose; and
whether the claimant must meet both is not said. -/
theorem c_and_d_give_two_deadlines :
    let f : DerivFacts := { project := .residential, lastLabor := ⟨2026, 1, 20⟩,
                            retainage := true, originalEnded := ⟨2026, 6, 10⟩ }
    S052.cApplies f = true ∧ S052.dApplies f = true ∧
      S052.c f = ⟨2026, 4, 15⟩ ∧ S052.d f = ⟨2026, 9, 15⟩ := by decide

/-- **The retainage notice comes first.** When the original contract is
terminated or abandoned on a day `t`, the § 53.057(a-1) notice deadline falls
before the § 53.052(d) affidavit deadline counted from the same day, whatever
the claimant's own contract dates. Rests on `addDays30_month`. (When the
original contract is completed instead, (a-1)(2) names no date and the notice
turns on the claimant's own contract alone.) -/
theorem retainage_notice_before_affidavit_on_termination (r : RetainageFacts) (f : DerivFacts)
    (t : Date) (ht : r.originalTerminatedOrAbandoned = some t) (hf : f.originalEnded = t)
    (hv : t.valid = true) : (S057.a1 r).lt (S052.d f) = true := by
  simp only [S057.a1, S057.a1_2, ht, Option.map_some, S052.d, hf, fifteenthAfter]
  apply le_lt_trans (earlier_le_right _ _)
  have hm := addDays30_month t hv
  have hv' := (addDays_step t hv 30).1
  generalize addDays t 30 = e at hm hv'
  rw [Date.valid_iff] at hv'
  rw [Date.lt_iff]
  simp only [fifteenth, Date.monthIdx] at *
  omega

/-- **§ 53.057(a) reads two ways.** $10,000 of retainage, $4,000 of it in a
§ 53.056 notice: "to the extent" leaves $6,000 needing notice; "not included
wholly or partly" leaves none, since the claim is partly included. -/
theorem retainage_notice_readings_differ :
    let r : RetainageFacts := { claimed := 10_000_00, includedIn056 := 4_000_00,
                                claimantContractEnded := ⟨2026, 3, 1⟩ }
    S057.a r = 6_000_00 ∧ S057.aWhollyOrPartly r = 0 := by
  simp [S057.a, S057.aWhollyOrPartly]

/-- A timely filer's agreed extension reaches at most one year past the (a)
date: before § 53.003(e) is applied, the period ends no later than the second
anniversary of the last filing day. Rests on the filing being on or before the
last filing day (`hF`), which § 53.052 requires but the structure does not. -/
theorem extension_at_most_one_more_year (hol : Holidays) (s : SuitFacts)
    (hF : s.filedOn.le s.lastFilingDay = true) :
    (S158.period hol s).le (anniv 2 s.lastFilingDay) = true := by
  have base : (S158.a s).le (anniv 2 s.lastFilingDay) = true := by
    simp [S158.a, anniv, Date.le]
  unfold S158.period
  split
  · split
    · exact later_le base (le_trans' (earlier_le_right _ _) (anniv_mono 2 hF))
    · exact base
  · exact base

/-- **(a-2) never shortens (a).** Whatever the agreement says, the period it
leaves ends no earlier than the (a) date. -/
theorem extension_cannot_shorten (hol : Holidays) (s : SuitFacts) :
    (S158.a s).le (S158.period hol s) = true := by
  have hrefl : (S158.a s).le (S158.a s) = true := by simp [Date.le]
  unfold S158.period
  split
  · split
    · unfold later; split
      · assumption
      · exact hrefl
    · exact hrefl
  · exact hrefl

/-- **When the (a-2) cap comes before the (a) date.** A subcontractor claims a
lien for retainage only. Its subcontract was finished, and it filed the
affidavit, on January 10, 2024; the original contract was completed in January
2026, so the § 53.052(d) deadline, and the last filing day, is Wednesday,
April 15, 2026. (a) runs to Thursday, April 15, 2027. The (a-2) cap, the second
anniversary of filing, is January 10, 2026, earlier still. An agreement entered
January 5, 2026 to extend to that cap would end the period before (a) does; as
it can only "extend", the period stays at April 15, 2027
(`extension_cannot_shorten`). -/
theorem extension_cap_can_precede_base :
    let f : DerivFacts := { lastLabor := ⟨2024, 1, 10⟩, retainage := true,
                            originalEnded := ⟨2026, 1, 20⟩ }
    let s : SuitFacts := { lastFilingDay := S158.lastFilingDay noHolidays (S052.derivative f),
                           filedOn := ⟨2024, 1, 10⟩,
                           agreement := some { enteredOn := ⟨2026, 1, 5⟩,
                                               extendsTo := ⟨2026, 1, 10⟩ } }
    S052.derivative f = ⟨2026, 4, 15⟩ ∧ S158.a2cap s = ⟨2026, 1, 10⟩ ∧
      (S158.a2cap s).lt (S158.a s) = true ∧ S158.a2 noHolidays s = ⟨2027, 4, 15⟩ := by
  decide

/-- **§ 53.003(e) moves the suit deadline.** Nonresidential work completed in
July 2025: the § 53.052(a)(1) deadline is Saturday, November 15, 2025, so the
last day the claimant may file is Monday the 17th (`S158.lastFilingDay`), and
suit under § 53.158(a) is due Tuesday, November 17, 2026. -/
theorem weekend_extension_moves_suit_deadline :
    let f : OriginalFacts := { workEnded := ⟨2025, 7, 20⟩ }
    let s : SuitFacts := { lastFilingDay := S158.lastFilingDay noHolidays (S052.a f),
                           filedOn := ⟨2025, 9, 1⟩ }
    S052.a f = ⟨2025, 11, 15⟩ ∧ s.lastFilingDay = ⟨2025, 11, 17⟩ ∧
      S158.a2 noHolidays s = ⟨2026, 11, 17⟩ := by
  decide

/-- **An agreement made in the weekend extension counts.** The last filing day
is Friday, August 15, 2025, so (a) is Saturday, August 15, 2026, and under
§ 53.003(e) the (a) period runs through Monday, August 17. An agreement entered
that Monday is "before the expiration of the limitations period established
under Subsection (a)" though it is after the bare anniversary, and it extends
suit to Friday, August 13, 2027. -/
theorem agreement_in_weekend_extension :
    let g : Agreement := { enteredOn := ⟨2026, 8, 17⟩, extendsTo := ⟨2027, 8, 13⟩ }
    let s : SuitFacts := { lastFilingDay := ⟨2025, 8, 15⟩, filedOn := ⟨2025, 8, 14⟩,
                           agreement := some g }
    g.enteredOn.le (S158.a s) = false ∧ S158.aDue noHolidays s = ⟨2026, 8, 17⟩ ∧
      S158.a2ok noHolidays s g = true ∧ S158.a2 noHolidays s = ⟨2027, 8, 13⟩ := by
  decide

/-! ### Worked cases -/

-- December to March across a year: residential work completed December 10, 2025.
-- The affidavit is due March 15, 2026, a Sunday, so Monday March 16 under § 53.003(e).
example : S052.a { project := .residential, workEnded := ⟨2025, 12, 10⟩ } = ⟨2026, 3, 15⟩ := by decide
example : S003.e noHolidays ⟨2026, 3, 15⟩ = ⟨2026, 3, 16⟩ := by decide
-- The same work on a nonresidential project: April 15, 2026.
example : S052.a { workEnded := ⟨2025, 12, 10⟩ } = ⟨2026, 4, 15⟩ := by decide
-- Labor in December 2025: residential notice by February 15, 2026; otherwise March 15.
example : S056.a1 .residential ⟨2025, 12, 3⟩ = ⟨2026, 2, 15⟩ := by decide
example : S056.a1 .other ⟨2025, 12, 3⟩ = ⟨2026, 3, 15⟩ := by decide
-- Retainage: original contract terminated January 31, 2026, claimant's contract
-- completed March 20: the earlier is March 2, 2026 (30 days after January 31).
example : S057.a1 { claimantContractEnded := ⟨2026, 3, 20⟩,
                    originalTerminatedOrAbandoned := some ⟨2026, 1, 31⟩ } = ⟨2026, 3, 2⟩ := by
  decide
-- An affidavit filed February 29, 2028: the (a-2) cap is February 28, 2030 (`anniv`'s choice).
example : S158.a2cap { lastFilingDay := ⟨2028, 3, 15⟩, filedOn := ⟨2028, 2, 29⟩ } = ⟨2030, 2, 28⟩ := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `S052.derivative` and `c_and_d_give_two_deadlines`. -/
def residentialRetainage : OpenQuestion where
  sections := [(.PR, "53.052")]
  question := "When a claimant other than an original contractor claims a lien for retainage \
    arising from a residential construction project, does § 53.052(c) or (d) set the affidavit deadline?"
  assumed := "Subsection (d) (`S052.derivative`)."

/-- `anniv`, used by `S158.a` and `S158.a2cap`. -/
def leapDayAnniversary : OpenQuestion where
  sections := [(.PR, "53.158"), (.PR, "1.002"), (.GV, "311.014")]
  question := "What is the anniversary under § 53.158(a) or (a-2) of February 29 in a year \
    that has none?"
  assumed := "February 28 (`anniv`): an anniversary read as a count of 12 months per year, \
    which Gov't Code § 311.014(c), applied by Prop. Code § 1.002, ends on the month's last day."

/-- `S057.a` and `retainage_notice_readings_differ`. -/
def retainagePartlyNoticed : OpenQuestion where
  sections := [(.PR, "53.057")]
  question := "Under § 53.057(a), when unpaid retainage is partly included in a § 53.056 notice, \
    is a § 53.057 notice needed for the rest?"
  assumed := "Yes, for the part not included (`S057.a`)."

theorem residentialRetainage_settled : Settled residentialRetainage := sorry
theorem leapDayAnniversary_settled : Settled leapDayAnniversary := sorry
theorem retainagePartlyNoticed_settled : Settled retainagePartlyNoticed := sorry

end CaseLaw

end TxLaw.Rules.PR.MechanicsLienDeadlines
