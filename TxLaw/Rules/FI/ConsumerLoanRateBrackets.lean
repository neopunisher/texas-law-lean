import TxLaw.Rules.Core

/-!
# Finance Code § 342.201 with §§ 341.202–341.203: consumer loan rate brackets

What a Chapter 342 consumer loan not secured by real property may charge:

* § 342.201(a): add-on interest of $18 per $100 per year up to the "$300"
  bracket and $8 per $100 per year from there up to the "$2,500" bracket;
* § 342.201(e): 30, 24 and 18 percent a year across the "$500", "$1,050" and
  "$2,500" brackets, earned by the true daily or scheduled installment
  earnings method (daily rate 1/365 of the annual rate, § 342.002(c));
* § 342.201(f): an administrative fee of $25 (loan over $1,000) or $20, at
  most once per 180 days on refinancing, or per 365 days if the loan carries
  (e) interest.

Every bracket is a reference amount revised each year by § 341.203: divide the
reference base index into the consumer price index, take the percentage to the
nearest whole percent, round down to a multiple of 10 percent, and multiply.
The revision takes effect on July 1 of the year it is computed (§ 341.202(b)).

Written from the official text as downloaded (§ 342.201 as amended effective
January 1, 2026). Money is in cents (`300_00` is $300); index values are
natural numbers in any one fixed unit (e.g. thousandths of an index point).

Stated rather than settled: § 341.203(a)(4) can be read to multiply by the
percentage *of change* (`literal_reading_differs`); "nearest whole percent"
has no tie rule, and a tie can move a bracket (`tie_moves_bracket`); and
§ 342.201(f) does not say what measures a "loan of more than $1,000"
(`fee_depends_on_measure`).

Not modelled: § 342.201(c) (irregular transactions: equal effective return),
(d) (the Chapter 303 alternative rate), the single equivalent daily rate of
(e-1)(2), (g) (a larger fee set by finance commission rule), § 341.203(b)
beyond a uniform rescaling of the index, whether a loan is a "regular
transaction" (§ 342.001) or subject to the chapter (§ 342.005), and
publication (§ 341.204). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FI.ConsumerLoanRateBrackets

/-! ## 1. Types -/

/-- The two index figures § 341.203(a)(1) divides. Both in the same unit. -/
structure Index where
  /-- "the consumer price index at the end of the preceding year" (§ 341.203(a)(1);
  defined in § 341.201(1)). -/
  cpi : Nat
  /-- "reference base index": the consumer price index for December 1967
  (§ 341.201(2)), or a revised one under § 341.203(b). Theorems that need it
  assume it is positive. -/
  base : Nat
  deriving DecidableEq, Repr

/-- How an exact half percent is rounded "to the nearest whole percent"
(§ 341.203(a)(2)). The text does not say. -/
inductive Tie where
  | up | down
  deriving DecidableEq, Repr

/-- The four indexed amounts § 342.201(a) and (e) name, each "computed under
Subchapter C, Chapter 341, using the reference base amount of" the dollar
figure. All in cents. -/
structure Brackets where
  /-- § 342.201(a)(1): reference base amount $300. -/
  b300 : Nat
  /-- § 342.201(e)(1): reference base amount $500. -/
  b500 : Nat
  /-- § 342.201(e)(2): reference base amount $1,050. -/
  b1050 : Nat
  /-- § 342.201(a)(2), (e)(3): reference base amount $2,500. -/
  b2500 : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

namespace Sec341_203

/-- (a)(1)–(2): "dividing the reference base index into the consumer price
index" and "computing the percentage ... to the nearest whole percent".

**A choice:** the percentage is read as the quotient expressed in percent
(an index at 7.234 times the base gives 723); the other reading, the
percentage *of change* (623), is `a2change`. The tie rule is a parameter. -/
def a2 (t : Tie) (i : Index) : Nat :=
  match t with
  | .up => (200 * i.cpi + i.base) / (2 * i.base)
  | .down => (200 * i.cpi + i.base - 1) / (2 * i.base)

/-- (a)(2), the other reading: the percentage of change, for an index at or
above the base. -/
def a2change (t : Tie) (i : Index) : Nat := a2 t i - 100

/-- (a)(3): "rounding ... to the next lower multiple of 10 percent unless the
result ... is a multiple of 10 percent in which event that result is used". -/
def a3 (r : Nat) : Nat := if r % 10 = 0 then r else r - r % 10

/-- (a)(4): "multiplying the reference amount ... by the result under
Subdivision (3)", a percentage. -/
def a4 (reference pct : Nat) : Nat := reference * pct / 100

/-- The revised ceiling or bracket, (a)(1)–(4), reading (2) as the quotient. -/
def revised (t : Tie) (i : Index) (reference : Nat) : Nat :=
  a4 reference (a3 (a2 t i))

/-- The revised amount on the literal "percentage of change" reading of (2),
carried through (3) and (4). -/
def revisedLiteral (t : Tie) (i : Index) (reference : Nat) : Nat :=
  a4 reference (a3 (a2change t i))

end Sec341_203

open Sec341_203 in
/-- The brackets in force for an index reading. **A choice:** ties round up. -/
def bracketsFor (i : Index) : Brackets :=
  { b300 := revised .up i 300_00, b500 := revised .up i 500_00,
    b1050 := revised .up i 1_050_00, b2500 := revised .up i 2_500_00 }

namespace Sec341_202

/-- (b): "The revised ceiling or bracket amount takes effect on July 1 of the
year of its computation." The year whose computation governs a given month
(1–12). **A choice:** an amount stays in force until the next one takes effect. -/
def b (year month : Nat) : Nat := if 7 ≤ month then year else year - 1

/-- (a) with § 341.203(a)(1): the computation in year `y` uses the index "at
the end of the preceding year". The index year that governs a given month. -/
def cpiYear (year month : Nat) : Nat := b year month - 1

end Sec341_202

namespace Sec342_201

/-- (a)(1): "the part of the cash advance that is less than or equal to" the
$300 bracket. -/
def a1 (B : Brackets) (ca : Nat) : Nat := min ca B.b300

/-- (a)(2): "the part of the cash advance that is more than the amount computed
for Subdivision (1) but less than or equal to" the $2,500 bracket. -/
def a2 (B : Brackets) (ca : Nat) : Nat := min ca B.b2500 - B.b300

/-- (b)(2): a part of a month longer than 15 days before the first installment
"may be considered a full month". **A choice:** a part of 15 days or less is
not counted; the text says nothing about it. (b) applies only "for the purpose
of Subsection (a)", that is, to a regular transaction, whose first installment
is due "within one month and 15 days" (§ 342.001(2)(B)); so a part over 15 days
can arise only before any whole month (`b2_regular_at_most_one`). -/
def b2 (wholeMonths oddDays : Nat) : Nat := wholeMonths + if 15 < oddDays then 1 else 0

/-- (b)(3): with precomputed interest, "the amount of the loan is the total of
(A) the cash advance; and (B) the amount of precomputed interest". -/
def b3 (cashAdvance precomputed : Nat) : Nat := cashAdvance + precomputed

/-- (a): the most add-on interest "for the full term of the contract": $18 per
$100 per year on (a)(1) and $8 per $100 per year on (a)(2). **A choice:** the
term is in months and the result is rounded down to the cent. **A choice:**
the part of the cash advance above the $2,500 bracket is given no rate; the
other reading is that (a) does not reach such a loan at all, leaving (d). -/
def a (B : Brackets) (ca months : Nat) : Nat :=
  (18 * a1 B ca + 8 * a2 B ca) * months / 1200

/-- (e)(1): 30 percent on the part "less than or equal to" the $500 bracket. -/
def e1 (B : Brackets) (bal : Nat) : Nat := min bal B.b500

/-- (e)(2): 24 percent on the part above (e)(1) up to the $1,050 bracket. -/
def e2 (B : Brackets) (bal : Nat) : Nat := min bal B.b1050 - B.b500

/-- (e)(3): 18 percent on the part above (e)(2) up to the $2,500 bracket. -/
def e3 (B : Brackets) (bal : Nat) : Nat := min bal B.b2500 - B.b1050

/-- (e) with (e-1)(1): "applying the applicable daily rate to each part of the
unpaid principal balance corresponding to the brackets" for a number of days;
the daily rate is 1/365 of the annual rate (§ 342.002(c)). **A choice:** the
current balance is split into brackets from the bottom; rounded down to the cent.
**A choice:** the part above the $2,500 bracket is given no rate; the other
reading is that (e) does not reach such a loan at all, leaving (d). -/
def e (B : Brackets) (bal days : Nat) : Nat :=
  (30 * e1 B bal + 24 * e2 B bal + 18 * e3 B bal) * days / 36500

/-- (f): "not to exceed $25 for a loan of more than $1,000 or $20 for a loan
of $1,000 or less". What measures the loan is left open; see
`fee_depends_on_measure`. -/
def f (loan : Nat) : Nat := if 1_000_00 < loan then 25_00 else 20_00

/-- (f): "more than once in any 180-day period, except that if the loan has an
interest charge authorized by Subsection (e) ... 365-day period". -/
def fWindow (underE : Bool) : Nat := if underE then 365 else 180

/-- (f): may a fee be taken on `day` when the last was taken on `prev`?
**A choice:** an N-day period holds days `p` to `p + N - 1`, so two fees share
one exactly when they are fewer than N days apart. -/
def fAgain (prev day : Nat) (underE : Bool) : Bool := prev + fWindow underE ≤ day

end Sec342_201

/-! ## 3. Statements and proofs -/

open Sec341_203 hiding a2
open Sec342_201 hiding a2

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FI, "342.201"), (.FI, "341.202"), (.FI, "341.203"), (.FI, "341.201"),
   (.FI, "341.204"), (.FI, "341.001"), (.FI, "342.001"), (.FI, "342.002"),
   (.FI, "342.005"), (.FI, "342.251"), (.FI, "342.252"), (.FI, "342.259")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### § 341.203: indexing -/

/-- (a)(3) is "round down to a multiple of 10". -/
theorem a3_eq (r : Nat) : a3 r = r / 10 * 10 := by
  unfold a3; split <;> omega

/-- Rounding under (a)(3) is idempotent: a result already a multiple of 10
"is used". -/
theorem a3_idem (r : Nat) : a3 (a3 r) = a3 r := by
  rw [a3_eq, a3_eq]; omega

/-- (a)(3) never rounds up, and never drops 10 percent or more. -/
theorem a3_bounds (r : Nat) : a3 r % 10 = 0 ∧ a3 r ≤ r ∧ r < a3 r + 10 := by
  rw [a3_eq]; omega

/-- The two tie rules for (a)(2) are at most one percent apart, rounding ties
down never gives more than rounding ties up, and they differ only when the
percentage is an exact half (`200 * cpi + base` an exact multiple of `2 * base`). -/
theorem a2_tie_rules_close (i : Index) (hb : 0 < i.base) :
    Sec341_203.a2 .down i ≤ Sec341_203.a2 .up i ∧
    Sec341_203.a2 .up i ≤ Sec341_203.a2 .down i + 1 ∧
    (Sec341_203.a2 .up i ≠ Sec341_203.a2 .down i →
      (200 * i.cpi + i.base) % (2 * i.base) = 0) := by
  simp only [Sec341_203.a2]
  have hd0 : 0 < 2 * i.base := by omega
  generalize 200 * i.cpi + i.base = x at *
  generalize 2 * i.base = d at *
  have u1 : x / d * d ≤ x := Nat.div_mul_le_self x d
  have u2 : x < d * (x / d + 1) := Nat.lt_mul_div_succ x hd0
  have w1 : (x - 1) / d * d ≤ x - 1 := Nat.div_mul_le_self (x - 1) d
  have w2 : x - 1 < d * ((x - 1) / d + 1) := Nat.lt_mul_div_succ (x - 1) hd0
  generalize x / d = u at *
  generalize (x - 1) / d = w at *
  rw [Nat.mul_comm d, Nat.add_mul, Nat.one_mul] at u2 w2
  have g1 : w ≤ u := Nat.le_of_lt_succ
    (Nat.lt_of_mul_lt_mul_right (a := d) (by rw [Nat.succ_mul]; omega))
  have g2 : u ≤ w + 1 :=
    Nat.le_of_mul_le_mul_right (c := d) (by rw [Nat.add_mul, Nat.one_mul]; omega) hd0
  refine ⟨g1, g2, fun hne => ?_⟩
  have hu : u = w + 1 := by omega
  subst hu
  rw [Nat.add_mul, Nat.one_mul] at u1
  have : (w + 1) * d = x := by rw [Nat.add_mul, Nat.one_mul]; omega
  rw [← this, Nat.mul_mod_left]

/-- With the index at or above the base, the rounded percentage is at least 100. -/
theorem a2_ge_100 (t : Tie) (i : Index) (hb : 0 < i.base) (h : i.base ≤ i.cpi) :
    100 ≤ Sec341_203.a2 t i := by
  cases t <;> simp only [Sec341_203.a2] <;> apply (Nat.le_div_iff_mul_le (by omega)).2 <;> omega

/-- **The indexed bracket is never below its reference amount** once the index
is at or above the reference base index, on the quotient reading, under
either tie rule. -/
theorem revised_ge_reference (t : Tie) (i : Index) (ref : Nat)
    (hb : 0 < i.base) (h : i.base ≤ i.cpi) : ref ≤ revised t i ref := by
  have h1 := a2_ge_100 t i hb h
  have h2 : 100 ≤ a3 (Sec341_203.a2 t i) := by rw [a3_eq]; omega
  unfold revised a4
  apply (Nat.le_div_iff_mul_le (by decide)).2
  exact Nat.mul_le_mul_left ref h2

/-- **Read literally, (a)(4) multiplies by the percentage of change.** With the
index exactly at the base the change is 0 percent, and a $300 bracket would
become $0 rather than $300. The quotient reading (`revised`) avoids that
result, which is why this file takes it; the text does not settle it. The
witness index is hypothetical: the base is the December 1967 index
(§ 341.201(2)), and at index levels far above it both readings give plausible
amounts that differ by one reference amount (`literal_is_one_reference_lower`),
e.g. 900 against 800 percent. So the choice is material and is not settled by
the absurdity at the base alone. -/
theorem literal_reading_differs :
    revised .up ⟨1000, 1000⟩ 300_00 = 300_00 ∧ revisedLiteral .up ⟨1000, 1000⟩ 300_00 = 0 := by
  decide

/-- The literal reading always lands exactly one reference amount lower than
the quotient reading (index at or above the base). -/
theorem literal_is_one_reference_lower (t : Tie) (i : Index) (ref : Nat)
    (hb : 0 < i.base) (h : i.base ≤ i.cpi) :
    revisedLiteral t i ref + ref = revised t i ref := by
  have h1 := a2_ge_100 t i hb h
  have h3 : a3 (a2change t i) + 100 = a3 (Sec341_203.a2 t i) := by
    simp only [a2change, a3_eq]; omega
  unfold revisedLiteral revised a4
  rw [← h3, Nat.mul_add, Nat.mul_comm ref 100, Nat.add_mul_div_left _ _ (by decide : 0 < 100)]

/-- So the literal reading puts a bracket *below* its reference amount whenever
the percentage after (a)(3) is under 200, i.e. the (a)(2) result is under 200
(with ties up, `100 * cpi / base < 199.5`). At exactly 200 it equals the
reference amount. -/
theorem literal_below_reference (t : Tie) (i : Index) (ref : Nat)
    (hb : 0 < i.base) (h : i.base ≤ i.cpi) (hr : 0 < ref)
    (h200 : a3 (Sec341_203.a2 t i) < 200) :
    revisedLiteral t i ref < ref := by
  have e := literal_is_one_reference_lower t i ref hb h
  have h190 : a3 (Sec341_203.a2 t i) ≤ 190 := by rw [a3_eq] at h200 ⊢; omega
  have hlt : revised t i ref < 2 * ref := by
    unfold revised a4
    apply (Nat.div_lt_iff_lt_mul (by decide)).2
    have := Nat.mul_le_mul_left ref h190
    omega
  omega

/-- **"Nearest whole percent" has no tie rule, and a tie can move a bracket.**
An index at 109.5 percent of the base rounds to 110 or to 109; (a)(3) then
gives 110 or 100, and the $300 bracket becomes $330 or $300. -/
theorem tie_moves_bracket :
    revised .up ⟨219, 200⟩ 300_00 = 330_00 ∧ revised .down ⟨219, 200⟩ 300_00 = 300_00 := by
  decide

/-- A larger reference amount never gives a smaller revised amount. -/
theorem revised_mono_reference (t : Tie) (i : Index) (r s : Nat) (h : r ≤ s) :
    revised t i r ≤ revised t i s := by
  unfold revised a4
  exact Nat.div_le_div_right (Nat.mul_le_mul_right _ h)

/-- A higher index never lowers a bracket (same base). -/
theorem revised_mono_cpi (i : Index) (c : Nat) (h : i.cpi ≤ c) (ref : Nat) :
    revised .up i ref ≤ revised .up ⟨c, i.base⟩ ref := by
  have h1 : Sec341_203.a2 .up i ≤ Sec341_203.a2 .up ⟨c, i.base⟩ := by
    simp only [Sec341_203.a2]; exact Nat.div_le_div_right (by omega)
  have h2 : a3 (Sec341_203.a2 .up i) ≤ a3 (Sec341_203.a2 .up ⟨c, i.base⟩) := by
    rw [a3_eq, a3_eq]; omega
  unfold revised a4
  exact Nat.div_le_div_right (Nat.mul_le_mul_left ref h2)

/-- (b): a revised index with a revised base that bears "the same ratio" leaves
the brackets unchanged, when the revision rescales the whole index by `k`. -/
theorem rescaled_index_same_bracket (i : Index) (k : Nat) (hk : 0 < k) (ref : Nat) :
    revised .up ⟨k * i.cpi, k * i.base⟩ ref = revised .up i ref := by
  have : Sec341_203.a2 .up ⟨k * i.cpi, k * i.base⟩ = Sec341_203.a2 .up i := by
    simp only [Sec341_203.a2]
    have e1 : 200 * (k * i.cpi) + k * i.base = k * (200 * i.cpi + i.base) := by
      rw [Nat.mul_add, Nat.mul_left_comm]
    have e2 : 2 * (k * i.base) = k * (2 * i.base) := Nat.mul_left_comm _ _ _
    rw [e1, e2, Nat.mul_div_mul_left _ _ hk]
  simp only [revised, this]

/-- The indexed brackets are in order, so each "more than ... but less than or
equal to" band of § 342.201 runs upward. -/
theorem brackets_ordered (i : Index) :
    (bracketsFor i).b300 ≤ (bracketsFor i).b2500 ∧
    (bracketsFor i).b500 ≤ (bracketsFor i).b1050 ∧
    (bracketsFor i).b1050 ≤ (bracketsFor i).b2500 :=
  ⟨revised_mono_reference _ _ _ _ (by decide), revised_mono_reference _ _ _ _ (by decide),
   revised_mono_reference _ _ _ _ (by decide)⟩

/-! ### § 341.202: when a revision governs -/

/-- From January through June the brackets in force were computed the year
before, from the index at the end of the year before that; from July they use
last year's index. -/
theorem cpi_year_by_half (y m : Nat) (hy : 2 ≤ y) :
    (1 ≤ m → m ≤ 6 → Sec341_202.cpiYear y m = y - 2) ∧
    (7 ≤ m → Sec341_202.cpiYear y m = y - 1) := by
  simp only [Sec341_202.cpiYear, Sec341_202.b]
  constructor <;> intros <;> split <;> omega

/-! ### § 342.201: the brackets are contiguous -/

/-- (a)(1) and (a)(2) cover the cash advance up to the $2,500 bracket with no
gap and no overlap. -/
theorem a_parts_contiguous (B : Brackets) (h : B.b300 ≤ B.b2500) (ca : Nat) :
    a1 B ca + Sec342_201.a2 B ca = min ca B.b2500 := by
  simp only [a1, Sec342_201.a2]; omega

/-- (e)(1)–(3) cover the balance up to the $2,500 bracket with no gap and no overlap. -/
theorem e_parts_contiguous (B : Brackets) (h1 : B.b500 ≤ B.b1050) (h2 : B.b1050 ≤ B.b2500)
    (bal : Nat) : e1 B bal + e2 B bal + e3 B bal = min bal B.b2500 := by
  simp only [e1, e2, e3]; omega

/-- For indexed brackets, contiguity needs no hypothesis. -/
theorem indexed_parts_contiguous (i : Index) (ca : Nat) :
    a1 (bracketsFor i) ca + Sec342_201.a2 (bracketsFor i) ca = min ca (bracketsFor i).b2500 ∧
    e1 (bracketsFor i) ca + e2 (bracketsFor i) ca + e3 (bracketsFor i) ca
      = min ca (bracketsFor i).b2500 :=
  ⟨a_parts_contiguous _ (brackets_ordered i).1 ca,
   e_parts_contiguous _ (brackets_ordered i).2.1 (brackets_ordered i).2.2 ca⟩

/-- (b)(2) within a regular transaction: with the first installment due within
one month and 15 days (§ 342.001(2)(B)), the first period never counts as more
than one month, and the 15-day bump applies only when there is no whole month. -/
theorem b2_regular_at_most_one (m d : Nat) (hreg : m = 0 ∨ (m = 1 ∧ d ≤ 15)) :
    b2 m d ≤ 1 ∧ (b2 m d ≠ m → m = 0) := by
  simp only [b2]; split <;> omega

/-! ### § 342.201: the maximum charge -/

/-- The most add-on interest under (a) never falls as the cash advance grows. -/
theorem a_monotone (B : Brackets) (months : Nat) (c d : Nat) (h : c ≤ d) :
    a B c months ≤ a B d months := by
  have : 18 * a1 B c + 8 * Sec342_201.a2 B c ≤ 18 * a1 B d + 8 * Sec342_201.a2 B d := by
    simp only [a1, Sec342_201.a2]; omega
  exact Nat.div_le_div_right (Nat.mul_le_mul_right _ this)

/-- The most interest under (e) never falls as the balance grows. -/
theorem e_monotone (B : Brackets) (days : Nat) (c d : Nat) (h : c ≤ d) :
    e B c days ≤ e B d days := by
  have : 30 * e1 B c + 24 * e2 B c + 18 * e3 B c ≤ 30 * e1 B d + 24 * e2 B d + 18 * e3 B d := by
    simp only [e1, e2, e3]; omega
  exact Nat.div_le_div_right (Nat.mul_le_mul_right _ this)

/-- Neither (a) nor (e) names a rate for the part of the cash advance above the
$2,500 bracket. **A choice** (see `a` and `e`): that part earns nothing, so the
maximum is the same as at the bracket. The text equally allows reading (a) and
(e) as not reaching such a loan at all, so that the lender relies on (d), the
Chapter 303 rate; this theorem holds only on the first reading. -/
theorem nothing_above_top_bracket (B : Brackets) (ca n : Nat) (h : B.b2500 ≤ ca)
    (o1 : B.b300 ≤ B.b2500) (o2 : B.b500 ≤ B.b1050) (o3 : B.b1050 ≤ B.b2500) :
    a B ca n = a B B.b2500 n ∧ e B ca n = e B B.b2500 n := by
  have h1 : min ca B.b2500 = B.b2500 := Nat.min_eq_right h
  have h2 : min B.b2500 B.b2500 = B.b2500 := Nat.min_self _
  constructor
  · simp only [a, a1, Sec342_201.a2, h1, h2]
    have : min ca B.b300 = min B.b2500 B.b300 := by omega
    rw [this]
  · simp only [e, e1, e2, e3, h1, h2]
    have h3 : min ca B.b500 = min B.b2500 B.b500 := by omega
    have h4 : min ca B.b1050 = min B.b2500 B.b1050 := by omega
    rw [h3, h4]

/-- Across the brackets of (e) the overall rate never exceeds 30 percent of the
balance, and on the balance up to the top bracket never falls below 18 percent. -/
theorem e_overall_rate (B : Brackets) (h1 : B.b500 ≤ B.b1050) (h2 : B.b1050 ≤ B.b2500)
    (bal : Nat) :
    30 * e1 B bal + 24 * e2 B bal + 18 * e3 B bal ≤ 30 * bal ∧
    18 * min bal B.b2500 ≤ 30 * e1 B bal + 24 * e2 B bal + 18 * e3 B bal := by
  simp only [e1, e2, e3]; omega

/-! ### § 342.201(f): the administrative fee -/

/-- **(f) does not say what measures "a loan of more than $1,000".** (b)(3)
defines "the amount of the loan" as cash advance plus precomputed interest,
but only "for the purpose of Subsection (a)". A $900 cash advance with $200
of precomputed interest allows $20 on the cash advance, $25 on the (b)(3)
total. (g) speaks of a fee "for the amount of the loan", echoing (b)(3)'s
term, but (b)(3)'s definition is still confined to (a), so the measure stays
open. -/
theorem fee_depends_on_measure :
    f 900_00 = 20_00 ∧ f (b3 900_00 200_00) = 25_00 := by decide

/-- The 365-day limit for loans with (e) interest is narrower than the 180-day
rule: any fee it allows the 180-day rule allows too, but not the reverse. -/
theorem e_window_narrower (prev day : Nat) :
    (fAgain prev day true = true → fAgain prev day false = true) ∧
    fAgain 0 200 false = true ∧ fAgain 0 200 true = false := by
  refine ⟨fun h => ?_, by decide, by decide⟩
  simp only [fAgain, fWindow, decide_eq_true_eq] at *
  simp at h ⊢
  omega

/-! ### Worked cases (hypothetical index figures) -/

-- Index at the base: every bracket is its reference amount.
example : bracketsFor ⟨1000, 1000⟩ = ⟨300_00, 500_00, 1_050_00, 2_500_00⟩ := by decide
-- Index at 7.234 times the base: 723 percent, rounded down to 720.
example : bracketsFor ⟨7234, 1000⟩ = ⟨2_160_00, 3_600_00, 7_560_00, 18_000_00⟩ := by decide
-- $1,000 for 12 months at reference brackets: $18 × 3 + $8 × 7 = $110.
example : a (bracketsFor ⟨1000, 1000⟩) 1_000_00 12 = 110_00 := by decide
-- $2,000 for 365 days at reference brackets: $150 + $132 + $171 = $453.
example : e (bracketsFor ⟨1000, 1000⟩) 2_000_00 365 = 453_00 := by decide
-- In a regular transaction, a first period of 16 days counts as a month; 15 days does not.
example : b2 0 16 = 1 ∧ b2 0 15 = 0 := by decide
-- A contract in March 2027 uses the bracket computed in 2026 from the index at the end of 2025.
example : Sec341_202.b 2027 3 = 2026 ∧ Sec341_202.cpiYear 2027 3 = 2025 := by decide

namespace CaseLaw

/-- `Sec341_203.a2`, `revised`, `bracketsFor` and every bracket theorem
(`literal_reading_differs`, `literal_is_one_reference_lower`). -/
def percentageReading : OpenQuestion where
  sections := [(.FI, "341.203")]
  question := "§ 341.203(a)(2) says to compute 'the percentage of change' of the quotient in \
    (a)(1), and (a)(4) multiplies the reference amount by the result. Is that the quotient \
    expressed in percent (an index at 7.234 times the base gives 720 percent), or the literal \
    percentage of change (620 percent, which would put a bracket below its reference amount)?"
  assumed := "The quotient expressed in percent (`Sec341_203.a2`, `revised`); the literal \
    reading is kept as `revisedLiteral`."

/-- `bracketsFor` and so every indexed bracket (`tie_moves_bracket`). -/
def nearestPercentTie : OpenQuestion where
  sections := [(.FI, "341.203")]
  question := "§ 341.203(a)(2) rounds 'to the nearest whole percent' without a tie rule. Does \
    an exact half percent (e.g. 109.5) round up or down, given that (a)(3) can turn the \
    difference into 10 percent of the bracket?"
  assumed := "Ties round up (`bracketsFor` uses `revised .up`)."

/-- `Sec341_202.b`, `Sec341_202.cpiYear`, `cpi_year_by_half`. -/
def revisionInForceUntilNext : OpenQuestion where
  sections := [(.FI, "341.202")]
  question := "§ 341.202(b) says a revised amount 'takes effect on July 1 of the year of its \
    computation' but not when it ends. Does each revised amount govern from that July 1 until \
    the next year's revision takes effect on the following July 1?"
  assumed := "Yes: from January through June the amount computed the year before governs \
    (`Sec341_202.b`)."

/-- `Sec342_201.b2` and `b2_regular_at_most_one`. -/
def shortOddPeriod : OpenQuestion where
  sections := [(.FI, "342.201"), (.FI, "342.001")]
  question := "§ 342.201(b)(2) lets a part of a month longer than 15 days before the first \
    installment be counted as a full month. Is a part of 15 days or less ignored, or counted \
    as a fraction of a month, in the (a) add-on computation?"
  assumed := "It is not counted at all (`Sec342_201.b2`)."

/-- `Sec342_201.a` and `a_monotone` and the add-on worked case. -/
def addOnTermAndRounding : OpenQuestion where
  sections := [(.FI, "342.201")]
  question := "§ 342.201(a) computes add-on interest 'for the full term of the contract' at \
    so much 'per year'. Is the term measured in whole months (twelfths of a year), and is a \
    fractional cent in the maximum rounded down?"
  assumed := "The term is a whole number of months and the maximum is rounded down to the \
    cent (`Sec342_201.a`)."

/-- `Sec342_201.e`, `e_monotone`, `e_overall_rate` and the (e) worked case. -/
def dailyBracketsOnBalance : OpenQuestion where
  sections := [(.FI, "342.201"), (.FI, "342.002")]
  question := "§ 342.201(e) sets rates on parts 'of the cash advance', while (e-1)(1) applies \
    the daily rate 'to each part of the unpaid principal balance corresponding to the \
    brackets'. Are the brackets applied to the current unpaid balance, filled from the lowest \
    bracket up, and is a fractional cent of interest rounded down?"
  assumed := "The current unpaid balance is split into the brackets from the bottom, each part \
    earns 1/365 of its annual rate per day, and the result is rounded down to the cent \
    (`Sec342_201.e`)."

/-- `Sec342_201.a`, `Sec342_201.e` and `nothing_above_top_bracket`. -/
def aboveTopBracket : OpenQuestion where
  sections := [(.FI, "342.201")]
  question := "§ 342.201(a) and (e) name no rate for the part of a cash advance above the \
    indexed $2,500 bracket. Does that part earn no interest under (a) or (e), or do (a) and \
    (e) not reach such a loan at all, leaving the lender to (d)?"
  assumed := "The part above the top bracket earns nothing under (a) or (e), and the loan is \
    still within them (`Sec342_201.a`, `Sec342_201.e`)."

/-- `Sec342_201.fAgain` and `e_window_narrower`. -/
def feePeriodCount : OpenQuestion where
  sections := [(.FI, "342.201")]
  question := "§ 342.201(f) bars an administrative fee on refinancing 'more than once in any \
    180-day period' (365 days with (e) interest). Do two fees fall in one period exactly when \
    they are fewer than 180 (or 365) days apart, so a fee is allowed on the 180th day after \
    the last?"
  assumed := "An N-day period runs from day p to p + N - 1, so a new fee is allowed once N \
    days have passed (`Sec342_201.fAgain`)."

theorem percentageReading_settled : Settled percentageReading := sorry
theorem nearestPercentTie_settled : Settled nearestPercentTie := sorry

def revisionInForceUntilNext_statute : StatuteAnswer revisionInForceUntilNext where
  citation := "Tex. Fin. Code § 341.202(a)-(b)"
  code := .FI
  sect := "341.202"
  words := "The revised ceiling or bracket amount takes effect on July 1 of the year of its \
    computation."
  holding := "Yes. The amount is recomputed each year and each new figure takes effect only on July 1, \
    so the figure last in effect governs until then. Nothing ends it on December 31 or any \
    earlier day."
  changed := false

theorem shortOddPeriod_settled : Settled shortOddPeriod := sorry
theorem addOnTermAndRounding_settled : Settled addOnTermAndRounding := sorry
theorem dailyBracketsOnBalance_settled : Settled dailyBracketsOnBalance := sorry
theorem aboveTopBracket_settled : Settled aboveTopBracket := sorry
theorem feePeriodCount_settled : Settled feePeriodCount := sorry

end CaseLaw

end TxLaw.Rules.FI.ConsumerLoanRateBrackets
