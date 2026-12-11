import TxLaw.Corpus

/-!
# Shared vocabulary for rules blocks

Things many sections talk about, defined once: offense grades and their
punishments (Penal Code ch. 12), money in cents, and the check that a rules
file's citations exist in the corpus. A rules file should use these rather
than define its own.
-/

namespace TxLaw.Rules

/-- Money in cents, so "$100 or more" and "less than $100" meet exactly. `$100` is `100_00`. -/
abbrev Cents := Nat

/-! ## Dates

The law changes, and a case is governed by the text in force on some date
(for an offense, usually the day it was committed). A `Day` is a calendar day,
so a rule can take one and pick the version of the text in force on it. -/

/-- A calendar day, numbered from 1 March of year 0 (proleptic Gregorian), so
every date a statute or case names is one. Only differences and order matter;
write one as `date 2015 9 1`. -/
structure Day where
  n : Nat
  deriving DecidableEq

instance : LE Day := ⟨fun a b => a.n ≤ b.n⟩
instance : LT Day := ⟨fun a b => a.n < b.n⟩
instance (a b : Day) : Decidable (a ≤ b) := inferInstanceAs (Decidable (a.n ≤ b.n))
instance (a b : Day) : Decidable (a < b) := inferInstanceAs (Decidable (a.n < b.n))

/-- The day `y`-`m`-`d` (days-from-civil, H. Hinnant, with the year starting in March). -/
def date (y m d : Nat) : Day :=
  let y' := if m ≤ 2 then y - 1 else y
  let era := y' / 400
  let yoe := y' - era * 400
  let mp := (m + 9) % 12
  let doy := (153 * mp + 2) / 5 + d - 1
  let doe := yoe * 365 + yoe / 4 - yoe / 100 + doy
  ⟨era * 146097 + doe⟩

/-- Year, month and day of a `Day` (civil-from-days, the inverse of `date`). -/
def Day.ymd (x : Day) : Nat × Nat × Nat :=
  let z := x.n
  let era := z / 146097
  let doe := z - era * 146097
  let yoe := (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
  let doy := doe - (365 * yoe + yoe / 4 - yoe / 100)
  let mp := (5 * doy + 2) / 153
  let d := doy - (153 * mp + 2) / 5 + 1
  let m := if mp < 10 then mp + 3 else mp - 9
  let y := yoe + era * 400 + (if m ≤ 2 then 1 else 0)
  (y, m, d)

/-- Day of the week, Monday `0` to Sunday `6`. (1 March of year 0 was a Wednesday.) -/
def Day.weekday (x : Day) : Nat := (x.n + 2) % 7

example : (date 2000 1 1).weekday = 5 := by decide   -- a Saturday
example : (date 2026 12 11).weekday = 4 := by decide -- a Friday

/-- Shown as the expression that makes it: `date 2015 9 1`. -/
instance : Repr Day where
  reprPrec x _ := let (y, m, d) := x.ymd; s!"date {y} {m} {d}"

example : (date 2015 9 1).n - (date 2000 1 1).n = 5722 := by decide
example : (date 1974 1 1).ymd = (1974, 1, 1) := by decide
example : (date 1900 3 1).ymd = (1900, 3, 1) := by decide
example : (date 2015 9 1).ymd = (2015, 9, 1) := by decide
example : (date 2024 2 29).ymd = (2024, 2, 29) := by decide

/-- Offense grades, lowest first. Penal Code §§ 12.03–12.04. -/
inductive Grade where
  | classC | classB | classA | stateJail | third | second | first | capital
  deriving DecidableEq, Repr

/-- Position in the order of seriousness. -/
def Grade.rank : Grade → Nat
  | .classC => 0 | .classB => 1 | .classA => 2 | .stateJail => 3
  | .third => 4 | .second => 5 | .first => 6 | .capital => 7

instance : LE Grade := ⟨fun a b => a.rank ≤ b.rank⟩
instance (a b : Grade) : Decidable (a ≤ b) := inferInstanceAs (Decidable (a.rank ≤ b.rank))

def Grade.isFelony (g : Grade) : Bool := 3 ≤ g.rank
def Grade.isMisdemeanor (g : Grade) : Bool := g.rank < 3

/-- Highest fine for an individual, in dollars. §§ 12.21(1), 12.22(1), 12.23,
12.32(b)–12.35(b). § 12.31 sets no fine for a capital felony. -/
def maxFine : Grade → Nat
  | .classC => 500 | .classB => 2_000 | .classA => 4_000
  | .stateJail | .third | .second | .first => 10_000
  | .capital => 0

/-- A term of confinement. -/
inductive Term where
  | none
  | days (n : Nat)
  | years (n : Nat)
  | life
  deriving DecidableEq, Repr

/-- Longest confinement. §§ 12.21(2), 12.22(2), 12.23, 12.31–12.35(a).
Not modelled: death and life without parole under § 12.31, and § 12.35(c),
which punishes some state jail felonies as third degree. -/
def maxConfinement : Grade → Term
  | .classC => .none | .classB => .days 180 | .classA => .years 1
  | .stateJail => .years 2 | .third => .years 10 | .second => .years 20
  | .first => .life | .capital => .life

/-- Shortest confinement for a felony. §§ 12.32(a)–12.35(a). Misdemeanors have no minimum. -/
def minConfinement : Grade → Term
  | .classC | .classB | .classA => .none
  | .stateJail => .days 180 | .third => .years 2 | .second => .years 2
  | .first => .years 5 | .capital => .life

/-- Below a capital felony, a higher grade never carries a lower maximum fine. -/
theorem maxFine_monotone (a b : Grade) (h : a ≤ b) (hb : b ≠ .capital) : maxFine a ≤ maxFine b := by
  have h' : a.rank ≤ b.rank := h
  cases a <;> cases b <;> simp [Grade.rank] at h' <;> simp [maxFine] at * 

/-- Class C is the only grade with no confinement. § 12.23. -/
theorem only_class_C_has_no_confinement (g : Grade) :
    maxConfinement g = .none ↔ g = .classC := by
  cases g <;> simp [maxConfinement]

/-- Is every cited section in the corpus? Use with `#guard` in a rules file. -/
def citesExist (cites : List (Code × String)) : Bool :=
  cites.all fun (c, l) => (corpus c).any fun ch => ch.sections.any fun s => s.label == l


/-! ## Questions only case law can settle

Some questions the statute's words leave open: which of two grades governs,
whether two enhancements stack, what "reasonable" means. Texas courts have
answered many of them, but case law is not in this project yet (see
`docs/CASELAW.md`).

Such a question is written down, not decided. A rules file names it as an
`OpenQuestion` and states, inside `namespace CaseLaw`, that it is `Settled` the
way the file's definitions assume. That statement is proved by `sorry`, on
purpose and only there: `tools/check_rules.py` rejects `sorry` anywhere else,
and no other theorem may use one of these.

`Settled` is opaque, so nothing can prove it by accident, and nothing proved
here depends on it. When case law comes in, each stub is replaced by a citation
and either kept as the reading the courts adopted or rewritten. -/

/-- A question of interpretation the text does not settle. -/
structure OpenQuestion where
  /-- The sections the question is about. -/
  sections : List (Code × String)
  /-- The question, in plain words. -/
  question : String
  /-- The answer the file's definitions assume. -/
  assumed : String

/-- `Settled q`: Texas courts have answered `q` the way `q.assumed` says.
Opaque: it can only be proved by citing case law, which this project does not
have yet. -/
opaque Settled : OpenQuestion → Prop

/-! ### Answers from Texas courts

When a Texas court has answered an open question, its stub
`theorem q_settled : Settled q := sorry` is replaced by a record of the answer,
`def q_ruling : Ruling q := { ... }`, and the file's definitions follow the
court: if the court read the text differently from `q.assumed`, the definitions
are rewritten and `q.assumed` restated to say what they now do.

The kernel cannot check a court. What is checked: `tools/check_rulings.py`
confirms that `words` occurs word for word in opinion `opinion` of the
CourtListener Texas slice (`data/raw/caselaw/candidates/opinions/<opinion>.txt`), and
a second reader confirmed that the passage decides the question rather than
mentioning it. See `docs/CASELAW.md`. -/

/-- Which court gave the answer. -/
inductive Court where
  /-- The Supreme Court of Texas (civil) or the Court of Criminal Appeals
  (criminal): binding statewide. -/
  | highest
  /-- A court of appeals, in a published opinion: binding in its district only,
  and other districts may disagree. -/
  | appeals
  deriving DecidableEq, Repr

/-- A Texas court's answer to the question `q`. -/
structure Ruling (q : OpenQuestion) where
  /-- Case name and citation, as a lawyer would cite it. -/
  citation : String
  /-- The CourtListener opinion id. -/
  opinion : Nat
  court : Court
  /-- The court's own words that answer the question, copied exactly. -/
  words : String
  /-- The answer, in plain words. -/
  holding : String
  /-- Whether the definitions were rewritten to follow the court (they did not
  match `q.assumed` as first written). -/
  changed : Bool
  /-- Amendments to the sections since the opinion, and why the answer still
  applies to the current text. -/
  currency : String

/-- **An opinion of the Attorney General of Texas** that answers an open
question. Courts treat these as persuasive, never binding (*City of Houston v.
Clark*, 197 S.W.3d 314, 324 (Tex. 2006)), so the question keeps its `Settled`
stub and the definitions are not rewritten to follow it: the record says what
the executive branch reads the text to mean, and whether that is the reading
assumed (`agrees`). Written as `def q_ag : AgOpinion q where ...`.
`tools/check_rulings.py` checks `words` against the opinion's text
(`data/raw/ag-opinions/candidates/opinions/<opinion>.txt`). -/
structure AgOpinion (q : OpenQuestion) where
  /-- As a lawyer would cite it: "Tex. Att'y Gen. Op. No. KP-0429 (2023)". -/
  citation : String
  /-- The CourtListener opinion id. -/
  opinion : Nat
  /-- The Attorney General's own words that answer the question, copied exactly. -/
  words : String
  /-- The answer, in plain words. -/
  holding : String
  /-- Whether the answer is `q.assumed`. -/
  agrees : Bool
  /-- Amendments to the sections since the opinion, any court decision since
  that departs from it, and why the answer still applies to the current text. -/
  currency : String

end TxLaw.Rules
