import TxLaw.Model

/-!
# Level 2: typed quantities

A quantity is a number the text of a section prints beside a unit, or beside a
comparator: `$2,500 or more`, `not later than the 30th day after`, `younger than
17 years of age`, `before September 1, 2023`. `tools/quantities.py` finds them by
parser and keeps the exact words; nothing here reads the law for meaning.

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

/-- One quantity, as the parser found it. -/
structure Quantity where
  /-- Which chapter of the code, counted from zero in the order of `TxLaw.Gen`. -/
  chap : Nat
  /-- Which section of that chapter, counted from zero. -/
  sec : Nat
  /-- `keyOf` of the section's label. -/
  secKey : Nat
  kind : Kind
  /-- The value is `num / den`. Money is in dollars. -/
  num : Nat
  den : Nat
  op : Op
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

/-- The value is a fraction that exists, and a date is a day of a month. -/
def Quantity.wellFormed (q : Quantity) : Bool :=
  q.den != 0 && !q.quote.isEmpty &&
    (q.kind != .date ||
      (q.den == 1 && 1 ≤ q.num % 100 && q.num % 100 ≤ 31 &&
        1 ≤ q.num / 100 % 100 && q.num / 100 % 100 ≤ 12))

/-- How many of the quantities are of one kind. -/
def countKind (k : Kind) (qs : List Quantity) : Nat :=
  qs.foldl (fun n q => if q.kind == k then n + 1 else n) 0

/-- How many carry one comparator. -/
def countOp (o : Op) (qs : List Quantity) : Nat :=
  qs.foldl (fun n q => if q.op == o then n + 1 else n) 0

/-- The sum of a list of counts. -/
def total (xs : List Nat) : Nat := xs.foldl (· + ·) 0

end TxLaw.Quantities
