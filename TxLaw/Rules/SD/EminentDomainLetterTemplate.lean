import TxLaw.Rules.Core

/-!
# Special District Local Laws Code § 7937.051 and Government Code § 2206.101:
# eminent domain revived by a letter to the comptroller

Government Code § 2206.101 (2011) made every entity with eminent domain power
write to the comptroller "not later than December 31, 2012"; under (c) the
authority of an entity that did not "expires on September 1, 2013". In 2015
(Acts 2015, 84th Leg., ch. 984, H.B. 4175, eff. September 1, 2015) the
legislature gave a set of districts a second chance, in words repeated section
after section. This file reads § 7937.051 (Harris County Municipal Utility
District No. 5 of Harris County, § 7937.001). The same two subsections, word for
word, were read at §§ 7940.051, 8002.057 (transferred from § 7939.051 in 2025),
8112.103, 8161.102 and 9066.051, and at § 8119.103(b)–(c), where they are
lettered one later; what is proved here holds for each of them.

* (a): the district may exercise the power "as provided by this section only if
  the district submits a letter to the comptroller not later than December 31,
  2015, in accordance with the requirements of Section 2206.101(b)", "other
  than" its 2012 date;
* (b): "Notwithstanding the expiration" under § 2206.101(c), the district may
  exercise the power "on or after the 90th day after the date the district
  submits a letter in accordance with Subsection (a)".

Dates are day numbers, day 0 being Sunday, January 1, 2012. The Code
Construction Act applies "to the construction of each provision in this code
except as otherwise expressly provided" (SD § 1.002), and § 7937.051 provides
nothing otherwise. So "the 90th day after" counts under GV § 311.014(a) (first
day excluded, last included), and under § 311.014(b), which reaches "any
period", a 90th day that is a Saturday, Sunday or legal holiday is extended to
the next day that is not. Legal holidays are an input (a list of day numbers).

Modelled: the content and mailing requirements of § 2206.101(b); who § 2206.101
reaches under (a); expiry under (c); the 2015 deadline and 90-day wait of
§ 7937.051, with § 311.014(a)–(b); the section's effective date, September 1,
2015 (source note; GV § 311.022, statutes presumed prospective); how the 2012
and 2015 deadlines relate; the gap in authority that a 2013–2015 letter leaves.

Choices recorded rather than made quietly (see `CaseLaw` at the end): which day
a mailed letter is "submitted" (`letter_in_the_mail`); whether authority that
"expires on September 1, 2013" survives that day (`expiry_day_differs`);
whether a court would decline § 311.014(b) for a waiting period
(`weekend_moves_the_day`); and whether a letter sent before the section took
effect counts under (a).

(a)'s "only if" is read as conditioning the power "as provided by this
section". (b) presupposes a district whose authority expired under
§ 2206.101(c); for every such district, after expiry, any authority it has rests
on a letter meeting (a) (`only_if_holds_after_expiry`), so reading "only if" as
covering all its eminent domain gives the same answers.

(b) overrides § 2206.101(c) in terms ("Notwithstanding the expiration"), so
there is no conflict left for GV § 311.026 (special prevails over general) to
resolve; the two are read together as written.

Not modelled: whether the district had eminent domain power to begin with
("as provided by law applicable to the district"); what the power may be used
for (§ 8119.103(a) limits it for that district; chapter 2206 and the Property
Code generally); which days are legal holidays; § 2206.101(e). Leap years are
in the calendar below. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.SD.EminentDomainLetterTemplate

/-! ## 1. Types -/

/-! ### Calendar (not Texas text) -/

def leapYear (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

def monthLength (leap : Bool) (m : Nat) : Nat :=
  if m = 2 then (if leap then 29 else 28)
  else if m = 4 ∨ m = 6 ∨ m = 9 ∨ m = 11 then 30
  else 31

/-- Day number of a Gregorian date in 2012 or later; January 1, 2012 is day 0. -/
def dayOf (y m d : Nat) : Nat :=
  (List.range (y - 2012)).foldl (fun acc i => acc + if leapYear (2012 + i) then 366 else 365) 0
    + (List.range (m - 1)).foldl (fun acc i => acc + monthLength (leapYear y) (i + 1)) 0
    + (d - 1)

/-- Saturday or Sunday. Day 0, January 1, 2012, was a Sunday. -/
def weekend (n : Nat) : Bool := n % 7 == 0 || n % 7 == 6

/-! ### Facts -/

/-- A letter to the comptroller. -/
structure Letter where
  /-- Day the letter was sent. GV § 2206.101(b): "must send the letter by certified mail". -/
  mailedOn : Nat
  /-- Day the comptroller received it. Read only by the `received` reading of
  "submits"; theorems that need it assume `mailedOn ≤ receivedOn`. -/
  receivedOn : Nat := mailedOn
  /-- GV § 2206.101(b): "stating that the entity is authorized by the state to
  exercise the power of eminent domain". -/
  statesAuthority : Bool := true
  /-- GV § 2206.101(b): "identifying each provision of law that grants the entity
  that authority". -/
  identifiesEachProvision : Bool := true
  /-- GV § 2206.101(b): "by certified mail, return receipt requested". -/
  certifiedMailReturnReceipt : Bool := true
  deriving DecidableEq, Repr

/-- An entity with eminent domain power, and the letters it sent. -/
structure Entity where
  /-- GV § 2206.101(a): the day the entity "was created". -/
  createdOn : Nat := 0
  /-- GV § 2206.101(a): the day it "acquired the power of eminent domain".
  Not constrained to follow `createdOn`; nothing below needs it to. -/
  powerAcquiredOn : Nat := 0
  /-- Every letter the entity sent to the comptroller. -/
  letters : List Letter := []
  deriving DecidableEq, Repr

/-- Which day counts as the day a letter is "submit[ted]" (GV § 2206.101(b);
§ 7937.051(a), (b)). Neither text says. -/
inductive Submitted where
  | mailed | received
  deriving DecidableEq, Repr

/-- The day a letter counts as submitted, under reading `r`. -/
def Submitted.day : Submitted → Letter → Nat
  | .mailed, l => l.mailedOn
  | .received, l => l.receivedOn

/-! ## 2. The text, clause by clause -/

/-- GV § 2206.101(a) and (b): "December 31, 2012". -/
def dec31of2012 : Nat := dayOf 2012 12 31
/-- GV § 2206.101(c): "September 1, 2013". -/
def sep1of2013 : Nat := dayOf 2013 9 1
/-- § 7937.051(a): "December 31, 2015". -/
def dec31of2015 : Nat := dayOf 2015 12 31
/-- § 7937.051's source note: "eff. September 1, 2015". -/
def effective : Nat := dayOf 2015 9 1

/-- GV § 2206.101(a): the section reaches an entity unless it "was created or
... acquired the power of eminent domain on or after December 31, 2012". -/
def gvA (e : Entity) : Bool := e.createdOn < dec31of2012 && e.powerAcquiredOn < dec31of2012

/-- GV § 2206.101(b) without its date: what the letter says and how it is sent. -/
def gvBContent (l : Letter) : Bool :=
  l.statesAuthority && l.identifiesEachProvision && l.certifiedMailReturnReceipt

/-- GV § 2206.101(b) in full: the content, and "Not later than December 31, 2012". -/
def gvB (r : Submitted) (l : Letter) : Bool := gvBContent l && r.day l ≤ dec31of2012

/-- GV § 2206.101(c): the authority "expires on September 1, 2013, unless the
entity submits a letter in accordance with Subsection (b)". True while the
authority has not expired under (c). An entity outside (a) never loses it here.
**A choice:** authority that "expires on" September 1, 2013 is gone on that day;
see `gvCInclusive` and `expiry_day_differs`. -/
def gvC (r : Submitted) (e : Entity) (t : Nat) : Bool :=
  !gvA e || e.letters.any (gvB r) || t < sep1of2013

/-- The other reading of GV § 2206.101(c): the authority still exists on
September 1, 2013 and is gone from the next day. -/
def gvCInclusive (r : Submitted) (e : Entity) (t : Nat) : Bool :=
  !gvA e || e.letters.any (gvB r) || t ≤ sep1of2013

/-- § 7937.051(a): a letter "not later than December 31, 2015, in accordance with
the requirements of Section 2206.101(b) ... other than the requirement that the
letter be submitted by the date specified by that section".
**A choice:** (a) sets no earliest date, so a letter sent before the section
took effect on September 1, 2015 counts. -/
def a (r : Submitted) (l : Letter) : Bool := gvBContent l && r.day l ≤ dec31of2015

/-- "The 90th day after" day `d`, counted under GV § 311.014(a): "the first day
is excluded and the last day is included". -/
def day90 (d : Nat) : Nat := d + 90

/-- A day on which a period cannot end under GV § 311.014(b): "a Saturday,
Sunday, or legal holiday". Legal holidays are given as day numbers. -/
def closed (holidays : List Nat) (n : Nat) : Bool := weekend n || holidays.contains n

/-- The first day from `n` on that is not closed, looking at most `fuel` days ahead. -/
def nextOpen (holidays : List Nat) : (fuel : Nat) → Nat → Nat
  | 0, n => n
  | k + 1, n => if closed holidays n then nextOpen holidays k (n + 1) else n

/-- GV § 311.014(b): "If the last day of any period is a Saturday, Sunday, or
legal holiday, the period is extended to include the next day that is not."
The fuel, `3 * holidays.length + 2`, is more than any run of closed days: each
weekend in a run after the first needs five holidays before it. -/
def lastDay (holidays : List Nat) (d : Nat) : Nat :=
  nextOpen holidays (3 * holidays.length + 2) (day90 d)

/-- § 7937.051(b): the district may exercise the power "on or after the 90th day
after the date the district submits a letter in accordance with Subsection (a)".
The 90-day period is counted under § 311.014(a) and extended under § 311.014(b)
(SD § 1.002: chapter 311 applies "except as otherwise expressly provided", and
§ 311.014(b) reaches "any period"). Nothing is revived before the section took
effect, September 1, 2015 (source note; GV § 311.022). -/
def b (holidays : List Nat) (r : Submitted) (e : Entity) (t : Nat) : Bool :=
  effective ≤ t && e.letters.any fun l => a r l && lastDay holidays (r.day l) ≤ t

/-- (b) counted without § 311.014(b), for comparison: the power on the 90th day
itself even when that is a weekend or holiday. -/
def bUnextended (r : Submitted) (e : Entity) (t : Nat) : Bool :=
  effective ≤ t && e.letters.any fun l => a r l && day90 (r.day l) ≤ t

/-- May the entity exercise eminent domain on day `t`, as far as these two
sections go? It may if its authority has not expired under GV § 2206.101(c), or
if § 7937.051(b) has revived it. -/
def mayExercise (holidays : List Nat) (r : Submitted) (e : Entity) (t : Nat) : Bool :=
  gvC r e t || b holidays r e t

/-- The first day a single qualifying letter lets the district use the power under (b). -/
def earliest (holidays : List Nat) (r : Submitted) (l : Letter) : Nat :=
  max effective (lastDay holidays (r.day l))

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.SD, "7937.051"), (.SD, "7937.001"), (.GV, "2206.101"), (.SD, "1.002"),
   (.GV, "311.003"), (.GV, "311.014"), (.GV, "311.022"), (.GV, "311.026"),
   (.SD, "7940.051"), (.SD, "8002.057"), (.SD, "8112.103"), (.SD, "8119.103"),
   (.SD, "8161.102"), (.SD, "9066.051")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The calendar the theorems rely on -/

theorem dates :
    dec31of2012 = 365 ∧ sep1of2013 = 609 ∧ dec31of2015 = 1460 ∧ dayOf 2016 1 1 = 1461 ∧
    effective = 1339 ∧ dayOf 2016 3 30 = 1550 ∧ dayOf 2016 3 26 = 1546 ∧
    dayOf 2016 3 28 = 1548 ∧ dayOf 2015 12 27 = 1456 ∧ dayOf 2015 12 30 = 1459 ∧
    dayOf 2016 1 4 = 1464 ∧ dayOf 2014 6 2 = 883 := by decide

-- March 26, 2016 was a Saturday; March 28, 2016 a Monday; September 1, 2015 a Tuesday.
example : weekend (dayOf 2016 3 26) = true ∧ weekend (dayOf 2016 3 28) = false ∧
    weekend effective = false := by decide

/-! ### The 90-day wait -/

/-- "The 90th day after" computed two ways: by adding 90, and by listing the
days after the letter, the first excluded (§ 311.014(a)), and taking the 90th. -/
theorem day90_by_counting (d : Nat) : ((List.range 90).map (d + 1 + ·)).getLast? = some (day90 d) := by
  simp [day90, List.getLast?_eq_getElem?]

/-- `nextOpen` never moves a day backward. -/
theorem nextOpen_ge (hs : List Nat) (k n : Nat) : n ≤ nextOpen hs k n := by
  induction k generalizing n with
  | zero => simp [nextOpen]
  | succ k ih =>
    simp only [nextOpen]
    split
    · exact Nat.le_trans (Nat.le_succ n) (ih (n + 1))
    · exact Nat.le_refl n

/-- `nextOpen` moves a day at most `fuel` days forward. -/
theorem nextOpen_le (hs : List Nat) (k n : Nat) : nextOpen hs k n ≤ n + k := by
  induction k generalizing n with
  | zero => simp [nextOpen]
  | succ k ih =>
    simp only [nextOpen]
    split
    · have := ih (n + 1); omega
    · omega

-- The fuel suffices for a nine-day closed run: Saturday, March 26, 2016, then five
-- weekday holidays, then a weekend; the first open day is Monday, April 4.
example : nextOpen [1548, 1549, 1550, 1551, 1552] (3 * 5 + 2) 1546 = dayOf 2016 4 4 := by decide

/-- **Revived authority never comes less than 90 days after a qualifying letter**,
nor before the section took effect: for one letter, (b) holds exactly from
`earliest` on, and `earliest` is at least the 90th day. -/
theorem earliest_is_the_first_day (hs : List Nat) (r : Submitted) (l : Letter)
    (h : a r l = true) (t : Nat) :
    (b hs r { letters := [l] } t = true ↔ earliest hs r l ≤ t) ∧
    r.day l + 90 ≤ earliest hs r l ∧ effective ≤ earliest hs r l := by
  have hge : day90 (r.day l) ≤ lastDay hs (r.day l) := nextOpen_ge hs _ _
  simp only [day90] at hge
  refine ⟨?_, Nat.le_trans hge (Nat.le_max_right _ _), Nat.le_max_left _ _⟩
  simp [b, earliest, h, Nat.max_le]

/-- However late the letter, (b) cannot first open the power after March 30, 2016,
the 90th day after December 31, 2015 (2016 being a leap year), plus however far
§ 311.014(b) pushes it. -/
theorem latest_opening (hs : List Nat) (r : Submitted) (l : Letter) (h : a r l = true) :
    earliest hs r l ≤ dayOf 2016 3 30 + 3 * hs.length + 2 := by
  have hd := dates
  have hle := nextOpen_le hs (3 * hs.length + 2) (day90 (r.day l))
  simp only [a, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [earliest, lastDay, day90] at *
  omega

/-- The weekend and holiday extension of § 311.014(b) never opens the power
earlier than counting without it. -/
theorem extended_never_earlier (hs : List Nat) (r : Submitted) (e : Entity) (t : Nat)
    (h : b hs r e t = true) : bUnextended r e t = true := by
  simp only [b, bUnextended, lastDay, List.any_eq_true, Bool.and_eq_true,
    decide_eq_true_eq] at *
  obtain ⟨he, l, hl, ha, ht⟩ := h
  exact ⟨he, l, hl, ha, Nat.le_trans (nextOpen_ge hs _ _) (of_decide_eq_true ht)⟩

/-- **What § 311.014(b) does to the wait.** A letter mailed December 27, 2015:
its 90th day is Saturday, March 26, 2016. Counted with § 311.014(b), as SD § 1.002
directs, the district may act from Monday, March 28; counted without it, it could
act on the Saturday. -/
theorem weekend_moves_the_day :
    let e : Entity := { letters := [{ mailedOn := dayOf 2015 12 27 }] }
    bUnextended .mailed e (dayOf 2016 3 26) = true ∧ b [] .mailed e (dayOf 2016 3 26) = false ∧
    b [] .mailed e (dayOf 2016 3 28) = true := by decide

/-! ### The two deadlines -/

/-- A letter that met the 2012 deadline of GV § 2206.101(b) also meets (a): the
2015 deadline only adds time. -/
theorem gv_letter_meets_a (r : Submitted) (l : Letter) (h : gvB r l = true) : a r l = true := by
  have hd := dates
  simp only [gvB, a, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨h.1, by omega⟩

/-- The converse fails: a letter of June 2, 2014 meets (a) but not § 2206.101(b). -/
theorem a_reaches_past_2012 :
    a .mailed { mailedOn := dayOf 2014 6 2 } = true ∧
    gvB .mailed { mailedOn := dayOf 2014 6 2 } = false := by decide

/-- (a) waives only the date: a letter on time but not sent by certified mail,
return receipt requested, does not qualify. The exception is narrower than a
waiver of § 2206.101(b) as a whole. -/
theorem a_narrower_than_date_alone :
    ∃ l : Letter, Submitted.mailed.day l ≤ dec31of2015 ∧ a .mailed l = false :=
  ⟨{ mailedOn := dayOf 2014 6 2, certifiedMailReturnReceipt := false }, by decide⟩

/-- **A letter dated January 1, 2016 never qualifies**, whatever it says and
however it is sent, and for an entity § 2206.101 reaches it revives nothing: on
no day from September 1, 2013 on may the entity exercise the power. -/
theorem jan_1_2016_never (hs : List Nat) (r : Submitted) (l : Letter)
    (hl : r.day l = dayOf 2016 1 1)
    (e : Entity) (hcov : gvA e = true) (hall : ∀ l' ∈ e.letters, l' = l)
    (t : Nat) (ht : sep1of2013 ≤ t) :
    a r l = false ∧ mayExercise hs r e t = false := by
  have hd := dates
  have ha : a r l = false := by
    simp only [a, hl, Bool.and_eq_false_iff, decide_eq_false_iff_not]; right; omega
  have hgb : gvB r l = false := by
    simp only [gvB, hl, Bool.and_eq_false_iff, decide_eq_false_iff_not]; right; omega
  have hgv : gvC r e t = false := by
    simp only [gvC, hcov, Bool.not_true, Bool.false_or, Bool.or_eq_false_iff,
      decide_eq_false_iff_not, List.any_eq_false]
    exact ⟨fun l' hl' => by rw [hall l' hl', hgb]; simp, by omega⟩
  have hb : b hs r e t = false := by
    simp only [b, Bool.and_eq_false_iff, List.any_eq_false]
    right
    intro l' hl'
    rw [hall l' hl', ha]
    simp
  exact ⟨ha, by simp [mayExercise, hgv, hb]⟩

/-! ### Expiry and revival -/

/-- (b) does what its "Notwithstanding" says: an entity whose authority expired
under § 2206.101(c) gets it back. Without a letter it has none on September 1,
2013; with a letter of October 1, 2015 it has none on December 29, 2015, the
89th day, and has it from Wednesday, December 30, 2015, the 90th. -/
theorem revival :
    let e : Entity := { createdOn := 0, powerAcquiredOn := 0 }
    let e' : Entity := { e with letters := [{ mailedOn := dayOf 2015 10 1 }] }
    gvC .mailed e sep1of2013 = false ∧
    mayExercise [] .mailed e' (dayOf 2015 12 29) = false ∧
    mayExercise [] .mailed e' (dayOf 2015 12 30) = true := by decide

/-- **Nothing is revived before September 1, 2015.** For an entity § 2206.101
reaches that sent no letter meeting § 2206.101(b), there is no authority on any
day from September 1, 2013 until the section took effect, whatever letters it
sent and however early. -/
theorem no_revival_before_effective (hs : List Nat) (r : Submitted) (e : Entity) (t : Nat)
    (hcov : gvA e = true) (hno : ∀ l ∈ e.letters, gvB r l = false)
    (ht : sep1of2013 ≤ t) (hpre : t < effective) :
    mayExercise hs r e t = false := by
  have hgv : gvC r e t = false := by
    simp only [gvC, hcov, Bool.not_true, Bool.false_or, Bool.or_eq_false_iff,
      decide_eq_false_iff_not, List.any_eq_false]
    exact ⟨fun l hl => by rw [hno l hl]; simp, by omega⟩
  have hb : b hs r e t = false := by
    simp only [b, Bool.and_eq_false_iff, decide_eq_false_iff_not]
    left; omega
  simp [mayExercise, hgv, hb]

-- A letter of January 2, 2014 starts no power on April 2, 2014, its 90th day,
-- but does on September 1, 2015, the day the section took effect.
example :
    let e : Entity := { letters := [{ mailedOn := dayOf 2014 1 2 }] }
    mayExercise [] .mailed e (dayOf 2014 4 2) = false ∧
    mayExercise [] .mailed e (dayOf 2015 8 31) = false ∧
    mayExercise [] .mailed e effective = true := by decide

/-- **A 2013–2015 letter leaves a gap.** For an entity § 2206.101 reaches that sent
no letter meeting § 2206.101(b), there is no authority from September 1, 2013
until at least the 90th day after its first letter under (a) (and, by
`no_revival_before_effective`, not before September 1, 2015 either). -/
theorem gap_until_day_90 (hs : List Nat) (r : Submitted) (e : Entity) (t : Nat)
    (hcov : gvA e = true) (hno : ∀ l ∈ e.letters, gvB r l = false)
    (ht : sep1of2013 ≤ t) (hwait : ∀ l ∈ e.letters, t < r.day l + 90) :
    mayExercise hs r e t = false := by
  have hgv : gvC r e t = false := by
    simp only [gvC, hcov, Bool.not_true, Bool.false_or, Bool.or_eq_false_iff,
      decide_eq_false_iff_not, List.any_eq_false]
    exact ⟨fun l hl => by rw [hno l hl]; simp, by omega⟩
  have hb : b hs r e t = false := by
    simp only [b, Bool.and_eq_false_iff, List.any_eq_false]
    right
    intro l hl
    have := hwait l hl
    have hge := nextOpen_ge hs (3 * hs.length + 2) (day90 (r.day l))
    simp only [Bool.and_eq_true, decide_eq_true_eq, not_and]
    intro _
    simp only [lastDay, day90] at *
    omega
  simp [mayExercise, hgv, hb]

/-- After September 1, 2013, authority for such an entity rests on a letter
submitted no later than December 31, 2015 and at least 90 days earlier, and on
a day the section was in effect. -/
theorem authority_after_expiry_needs_letter (hs : List Nat) (r : Submitted) (e : Entity)
    (t : Nat) (hcov : gvA e = true) (hno : ∀ l ∈ e.letters, gvB r l = false)
    (ht : sep1of2013 ≤ t) (h : mayExercise hs r e t = true) :
    ∃ l ∈ e.letters, r.day l ≤ dec31of2015 ∧ r.day l + 90 ≤ t ∧ effective ≤ t := by
  have hgv : gvC r e t = false := by
    simp only [gvC, hcov, Bool.not_true, Bool.false_or, Bool.or_eq_false_iff,
      decide_eq_false_iff_not, List.any_eq_false]
    exact ⟨fun l hl => by rw [hno l hl]; simp, by omega⟩
  have hb : b hs r e t = true := by simp_all [mayExercise]
  simp only [b, lastDay, a, List.any_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hb
  obtain ⟨he, l, hl, ⟨_, h1⟩, h2⟩ := hb
  have hge := nextOpen_ge hs (3 * hs.length + 2) (day90 (r.day l))
  simp only [day90] at hge
  have h2' := of_decide_eq_true h2
  simp only [day90] at h2'
  exact ⟨l, hl, h1, by omega, he⟩

/-- **(a)'s "only if" holds for every district (b) speaks of.** For an entity
§ 2206.101 reaches, on any day from September 1, 2013 on, any authority it has
rests on some letter meeting (a): a 2012 letter (by `gv_letter_meets_a`) or a
2013–2015 one. So reading "only if" as governing all of the district's eminent
domain, not just the power this section revives, changes no answer here. -/
theorem only_if_holds_after_expiry (hs : List Nat) (r : Submitted) (e : Entity) (t : Nat)
    (hcov : gvA e = true) (ht : sep1of2013 ≤ t) (h : mayExercise hs r e t = true) :
    e.letters.any (a r) = true := by
  simp only [mayExercise, Bool.or_eq_true] at h
  rcases h with hg | hb
  · have hgb : e.letters.any (gvB r) = true := by
      simp only [gvC, hcov, Bool.not_true, Bool.false_or, Bool.or_eq_true,
        decide_eq_true_eq] at hg
      rcases hg with hg | hg
      · exact hg
      · omega
    obtain ⟨l, hl, hl'⟩ := List.any_eq_true.mp hgb
    exact List.any_eq_true.mpr ⟨l, hl, gv_letter_meets_a r l hl'⟩
  · simp only [b, List.any_eq_true, Bool.and_eq_true] at hb
    obtain ⟨_, l, hl, ha, _⟩ := hb
    exact List.any_eq_true.mpr ⟨l, hl, ha⟩

/-! ### What the text leaves open -/

/-- **"Submits" by mailing or by receipt changes the outcome.** A letter mailed
December 30, 2015 and received January 4, 2016 qualifies under (a) if mailing is
submission and not if receipt is. Neither § 7937.051 nor § 2206.101 says which. -/
theorem letter_in_the_mail :
    let l : Letter := { mailedOn := dayOf 2015 12 30, receivedOn := dayOf 2016 1 4 }
    a .mailed l = true ∧ a .received l = false := by decide

/-- With `mailedOn ≤ receivedOn`, the mailing reading is never the stricter one. -/
theorem mailed_reading_is_kinder (l : Letter) (h : l.mailedOn ≤ l.receivedOn)
    (ha : a .received l = true) : a .mailed l = true := by
  simp only [a, Submitted.day, Bool.and_eq_true] at *
  exact ⟨ha.1, decide_eq_true (Nat.le_trans h (of_decide_eq_true ha.2))⟩

/-- **"Expires on September 1, 2013" is ambiguous on that one day.** An entity
§ 2206.101 reaches that sent no letter has no authority on September 1, 2013 if
"expires on" means gone that day, and still has it if it means gone after. -/
theorem expiry_day_differs :
    gvC .mailed {} sep1of2013 = false ∧ gvCInclusive .mailed {} sep1of2013 = true := by
  decide

/-- The two readings of "expires on" agree on every other day. -/
theorem expiry_readings_agree_elsewhere (r : Submitted) (e : Entity) (t : Nat)
    (h : t ≠ sep1of2013) : gvC r e t = gvCInclusive r e t := by
  simp only [gvC, gvCInclusive]
  have : decide (t < sep1of2013) = decide (t ≤ sep1of2013) := by
    apply Bool.eq_iff_iff.mpr
    simp only [decide_eq_true_eq]
    omega
  rw [this]

/-! ### Worked cases -/

-- A compliant letter mailed on the last day, December 31, 2015: power from Wednesday,
-- March 30, 2016.
example : earliest [] .mailed { mailedOn := dayOf 2015 12 31 } = dayOf 2016 3 30 := by decide
-- A district that wrote in 2012 never lost its authority.
example : mayExercise [] .mailed { letters := [{ mailedOn := dayOf 2012 11 1 }] }
    (dayOf 2014 1 1) = true := by decide
-- A district that never wrote, reached by § 2206.101: authority until August 31, 2013 only.
example : mayExercise [] .mailed {} (dayOf 2013 8 31) = true ∧
    mayExercise [] .mailed {} (dayOf 2013 9 1) = false := by decide

/-! ### Questions for case law

Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `Submitted.day`, `a`, `b`; witnessed by `letter_in_the_mail`. -/
def whenSubmitted : OpenQuestion where
  sections := [(.SD, "7937.051"), (.GV, "2206.101")]
  question := "Is a letter 'submit[ted]' to the comptroller under § 7937.051(a)-(b) and \
    § 2206.101(b) on the day it is sent by certified mail, or on the day the comptroller \
    receives it?"
  assumed := "On the day it is mailed (`Submitted.mailed`), in every worked case; the \
    general theorems take either reading."

/-- `b`, `lastDay`, `earliest`; witnessed by `weekend_moves_the_day`. -/
def weekendWait : OpenQuestion where
  sections := [(.SD, "7937.051"), (.SD, "1.002"), (.GV, "311.014"), (.GV, "311.003")]
  question := "SD § 1.002 applies Government Code ch. 311, and § 311.014(b) extends 'any \
    period' ending on a Saturday, Sunday or legal holiday. Does § 311.003 ('rules ... not \
    exclusive') let a court decline to apply § 311.014(b) to § 7937.051(b)'s 90-day waiting \
    period, which delays a power rather than setting a deadline for an act?"
  assumed := "No: § 311.014(b) applies as written, so the power begins on the next day that is \
    not a Saturday, Sunday or legal holiday (`b` through `lastDay`, not `bUnextended`)."

/-- `gvC`; witnessed by `expiry_day_differs`; affects only September 1, 2013 itself. -/
def expiryDay : OpenQuestion where
  sections := [(.GV, "2206.101")]
  question := "Under § 2206.101(c), authority that 'expires on September 1, 2013': may it \
    still be exercised on September 1, 2013?"
  assumed := "No: it is gone on that day (`gvC` requires a day before September 1, 2013, \
    not `gvCInclusive`)."

/-- `a`, `b`; seen in `a_reaches_past_2012` and the January 2, 2014 worked case. -/
def lettersBeforeEffective : OpenQuestion where
  sections := [(.SD, "7937.051"), (.GV, "311.022")]
  question := "§ 7937.051(a) sets only a latest date ('not later than December 31, 2015'). Does \
    a letter meeting § 2206.101(b)'s content and mailing requirements that was sent after \
    December 31, 2012 but before the section took effect on September 1, 2015 count as one \
    the district 'submits' under (a), or must it be sent on or after September 1, 2015?"
  assumed := "It counts (`a` has no earliest date); the power still begins no earlier than \
    September 1, 2015 (`b` requires `effective ≤ t`)."

theorem whenSubmitted_settled : Settled whenSubmitted := sorry
theorem weekendWait_settled : Settled weekendWait := sorry
theorem expiryDay_settled : Settled expiryDay := sorry
theorem lettersBeforeEffective_settled : Settled lettersBeforeEffective := sorry

end CaseLaw

end TxLaw.Rules.SD.EminentDomainLetterTemplate
