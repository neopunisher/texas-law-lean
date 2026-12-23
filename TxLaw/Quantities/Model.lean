import TxLaw.Model

/-!
# Level 2: typed quantities

A quantity is a number the text of a section prints beside a unit, or beside a
comparator: `$2,500 or more`, `not later than the 30th day after`, `younger than
17 years of age`, `before September 1, 2023`. `tools/quantities.py` finds them by
parser and keeps the exact words; nothing here reads the law for meaning.

A record holds what is needed to use the number: its unit (10 feet is not 10
miles), whether it is an amount, a position counted from an event or a place on
the calendar (`Sense`), the event it is measured from (`Anchor`), the paragraph
it sits in, and whether the clause around it is negated. `Quantity.stated` and
`Quantity.allows` say which values the words describe and which the rule lets
through.

The data lives in `TxLaw/Quantities/<CODE>.lean`, one list per code, and
`TxLaw/Quantities/Check.lean` counts it again and checks that every quantity sits
in a section the corpus has.
-/

namespace TxLaw.Quantities

/-- What a quantity measures. -/
inductive Kind where
  | money | percent | days | weeks | months | years | hours | age
  | distance | area | volume | weight | speed | population | count | fraction
  /-- A physical figure over another: a pressure, a concentration, a flow. -/
  | rate
  /-- A calendar date: `num` is year * 10000 + month * 100 + day. -/
  | date
  deriving DecidableEq, Repr

/-- The comparator the text states: `lt` for "less than", `le` for "not more
than", `ge` for "at least" or "or more", `gt` for "exceeds", `eq` for "equal
to", `ne` for "not equal to"; `none` when the text states a bare amount. -/
inductive Op where
  | none | lt | le | gt | ge | eq | ne
  deriving DecidableEq, Repr

/-- Does `a / b` stand in the relation to `c / d`? Compared by cross-multiplying,
so no division is done; `none` holds of every value. -/
def Op.holds (o : Op) (a b c d : Nat) : Bool :=
  match o with
  | .none => true
  | .lt => a * d < c * b
  | .le => a * d ≤ c * b
  | .gt => c * b < a * d
  | .ge => c * b ≤ a * d
  | .eq => a * d == c * b
  | .ne => a * d != c * b

/-- The comparator a "not" in front turns this one into: "may not charge more
than $5" allows what `le` describes. -/
def Op.negate : Op → Op
  | .none => .none
  | .lt => .ge | .ge => .lt
  | .le => .gt | .gt => .le
  | .eq => .ne | .ne => .eq

theorem Op.negate_negate (o : Op) : o.negate.negate = o := by
  cases o <;> rfl

/-- A negated comparator holds of exactly the values the comparator does not. -/
theorem Op.holds_negate (o : Op) (h : o ≠ .none) (a b c d : Nat) :
    o.negate.holds a b c d = !o.holds a b c d := by
  cases o with
  | none => exact absurd rfl h
  | lt => simp only [Op.holds, Op.negate]; generalize a * d = x; generalize c * b = y
          by_cases k : x < y
          · have : ¬ y ≤ x := by omega
            simp [k, this]
          · have : y ≤ x := by omega
            simp [k, this]
  | le => simp only [Op.holds, Op.negate]; generalize a * d = x; generalize c * b = y
          by_cases k : x ≤ y
          · have : ¬ y < x := by omega
            simp [k, this]
          · have : y < x := by omega
            simp [k, this]
  | gt => simp only [Op.holds, Op.negate]; generalize a * d = x; generalize c * b = y
          by_cases k : y < x
          · have : ¬ x ≤ y := by omega
            simp [k, this]
          · have : x ≤ y := by omega
            simp [k, this]
  | ge => simp only [Op.holds, Op.negate]; generalize a * d = x; generalize c * b = y
          by_cases k : y ≤ x
          · have : ¬ x < y := by omega
            simp [k, this]
          · have : x < y := by omega
            simp [k, this]
  | eq => simp [Op.holds, Op.negate, bne]
  | ne => simp [Op.holds, Op.negate, bne]

/-- How the number is used. A kind alone does not say: "30 days" is a length of
time, "the 30th day after" is a day counted from an event, and "the first day"
of a month is a place on the calendar. -/
inductive Sense where
  /-- So much of the unit: "30 days", "$500", "five members", "10 feet". -/
  | amount
  /-- A position counted from an event: "the 30th day after", "the fifth
  anniversary of", "the 65th birthday". -/
  | ordinal
  /-- A place on the calendar: a date, or a day of the month ("the first day"
  of each month). -/
  | calendar
  deriving DecidableEq, Repr

/-- The event the text measures from, when it names one: "30 days after the
date", "the 10th day before the election", "the fifth anniversary of". -/
inductive Anchor where
  | none | after | before | of
  deriving DecidableEq, Repr

/-- One quantity, as the parser found it. -/
structure Quantity where
  /-- Which chapter of the code, counted from zero in the order of `TxLaw.Gen`. -/
  chap : Nat
  /-- Which section of that chapter, counted from zero. -/
  sec : Nat
  /-- `keyOf` of the section's label. -/
  secKey : Nat
  /-- The paragraph marks the quantity sits under, as printed: `(b)(2)(A)`.
  Empty at the top of a section. -/
  para : String
  kind : Kind
  /-- The value is `num / den`, in `unit`. Money is in dollars. -/
  num : Nat
  den : Nat
  /-- The unit as the text prints it: in the plural for an amount (`feet`,
  `miles`, `business days`, `dollars per day`, `members`), in the singular for a
  position (`day`, `business day`, `anniversary`, `birthday`), and `day of
  month`. Two values of one kind compare only when this is the same. Empty
  where the text prints none. -/
  unit : String
  sense : Sense
  /-- The comparator in the words quoted. Where `negated` is set this is not
  what the rule allows: see `rule`. -/
  op : Op
  anchor : Anchor
  /-- The clause is negated before the comparator: "may not charge more than
  $5". Found by the parser from a "not" or "no" that governs the clause; a
  sample of these was read and a few are false alarms
  (`results/quantities/SAMPLE-CHECK.md`). -/
  negated : Bool
  /-- The quantity is in a note on a repeal or amendment printed with the
  section, not in the section's own text. -/
  inNote : Bool
  /-- The exact words of the text. -/
  quote : String
  deriving Repr

/-- The quantity names a section that exists: the section at (`chap`, `sec`) of
the code has the key recorded. -/
def Quantity.placed (chapters : List Chapter) (q : Quantity) : Bool :=
  match nth chapters q.chap with
  | some ch => match nth ch.sections q.sec with
    | some s => s.key == q.secKey
    | none => false
  | none => false

/-- Days in a month of a year. -/
def monthLength (y m : Nat) : Nat :=
  if m == 2 then (if y % 4 == 0 && (y % 100 != 0 || y % 400 == 0) then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30 else 31

/-- The value is a fraction that exists and the words are there; a date is a day
the calendar has; a day of the month is 1 to 31; a position counted from an event
is a whole number from 1; only a comparator can be negated. -/
def Quantity.wellFormed (q : Quantity) : Bool :=
  q.den != 0 && !q.quote.isEmpty &&
    (q.kind != .date ||
      (q.den == 1 && q.sense == .calendar && 1 ≤ q.num / 100 % 100 && q.num / 100 % 100 ≤ 12 &&
        1 ≤ q.num % 100 && q.num % 100 ≤ monthLength (q.num / 10000) (q.num / 100 % 100))) &&
    (q.sense != .calendar || q.kind == .date || (q.kind == .days && q.den == 1 && 1 ≤ q.num && q.num ≤ 31)) &&
    (q.sense != .ordinal || (q.den == 1 && 1 ≤ q.num)) &&
    (!q.negated || q.op != .none)

/-- Does the value `n / d` (in the quantity's unit) stand to the figure as the
quoted words say? "more than $5" is said of 6 and not of 5. -/
def Quantity.stated (q : Quantity) (n : Nat) (d : Nat := 1) : Bool :=
  q.op.holds n d q.num q.den

/-- The comparator the rule comes to: the stated one, turned around where the
clause is negated. -/
def Quantity.rule (q : Quantity) : Op := if q.negated then q.op.negate else q.op

/-- Does the rule allow the value `n / d`? Under "may not charge more than $5",
5 is allowed and 6 is not. As good as the parser's reading of the negation. -/
def Quantity.allows (q : Quantity) (n : Nat) (d : Nat := 1) : Bool :=
  q.rule.holds n d q.num q.den

/-- Where a clause is negated, the rule allows exactly what the words quoted do
not describe. -/
theorem Quantity.allows_of_negated (q : Quantity) (hn : q.negated = true) (ho : q.op ≠ .none)
    (n d : Nat) : q.allows n d = !q.stated n d := by
  simp [Quantity.allows, Quantity.rule, Quantity.stated, hn, Op.holds_negate q.op ho]

/-- Two quantities measure the same thing in the same unit, so their values can
be compared. -/
def Quantity.sameMeasure (a b : Quantity) : Bool :=
  a.kind == b.kind && a.unit == b.unit && a.sense == b.sense

/-- How many of the quantities are of one kind. -/
def countKind (k : Kind) (qs : List Quantity) : Nat :=
  qs.foldl (fun n q => if q.kind == k then n + 1 else n) 0

/-- How many carry one comparator. -/
def countOp (o : Op) (qs : List Quantity) : Nat :=
  qs.foldl (fun n q => if q.op == o then n + 1 else n) 0

/-- How many satisfy a test. -/
def countIf (p : Quantity → Bool) (qs : List Quantity) : Nat :=
  qs.foldl (fun n q => if p q then n + 1 else n) 0

/-- The sum of a list of counts. -/
def total (xs : List Nat) : Nat := xs.foldl (· + ·) 0

end TxLaw.Quantities
