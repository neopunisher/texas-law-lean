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

end TxLaw.Rules
