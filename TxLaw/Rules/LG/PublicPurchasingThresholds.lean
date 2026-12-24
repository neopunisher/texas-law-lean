import TxLaw.Rules.Core

/-!
# Local Government Code §§ 252.021, 252.0215, 252.062, 262.023, 262.034: purchasing thresholds and penalties

When a municipality (ch. 252) or a county (ch. 262, subch. C, the County
Purchasing Act) must buy competitively, the municipal duty to contact
historically underutilized businesses (HUBs), the county cap on anticipation
notes for a Government Code ch. 2269 contract, the county rule that adds up
split purchases, and the offense grades for officers and employees.

Read with the definitions of § 252.001 and § 262.022, the municipal general
exemptions of § 252.022, the removal rule of § 252.063 and the county
sole-source rule of § 262.003. Money is in cents (`100_000_00` is $100,000).

**Which text.** S.B. 1173 (89th Leg., R.S., ch. 256), effective September 1,
2025, replaced "$50,000" with "$100,000" in §§ 252.021(a), 252.0215, 262.003(a)
and 262.023(a). Its § 11 applies the change only to a purchase made on or after that
day and continues the former law for an earlier one. Each purchase carries the
day it was made (`made`, by default September 1, 2025), and `line` picks the
figure; "$100,000" below is the later one. Only the figure is dated: the rest is
today's text. The $50,000 figure does not go back indefinitely: it replaced
$25,000 for municipalities on September 1, 2007 (S.B. 1765, 80th Leg.) and for
counties by H.B. 987 (81st Leg.), effective June 19, 2009. Do not apply this block
to a municipal or county purchase made before those days (`line` would give
$50,000).

What the text gives, stated as theorems:
* Municipal bidding is required "more than $100,000" (§ 252.021(a)); the HUB
  duty reaches "more than $3,000 but less than $100,000" (§ 252.0215). The two
  never overlap, and above $3,000 an expenditure of exactly $100,000 is the one
  amount neither reaches (`exactly_100k_meets_neither`, `only_100k_is_missed`).
  This is a gap in coverage, not a defect claim: the words answer it (neither
  duty applies). A knowing failure to do either is Class B at $100,000.01,
  Class C at $99,999.99 and no offense at $100,000 (`nothing_at_100k`).
* The (b-1) anticipation-note cap, "the lesser of" 20 percent of budget or
  $10 million, computed two ways (`b1_two_ways`), switches at a $50 million
  budget (`cap_is_ten_million_from_50m`, `cap_is_fifth_below_50m`), and binds
  only the ch. 2269 route (`b1_reaches_only_ch2269`).
* The same knowing failure to bid is Class B for a municipal officer and Class C
  for a county officer, since § 262.034(b) was repealed (`same_skip_two_grades`).

Choices recorded at the end for case law: whether splitting "to avoid" bidding
is an offense when the whole would not have exceeded $100,000
(`split_below_threshold_is_offense`); whether § 262.023(c)'s "intent of
avoiding" and "specific intent to avoid" are one mental state
(`one_state_leaves_sentence_idle`, `office_supplies_sentence_can_matter`); how
a knowing HUB failure on a § 252.021(d) purchase is graded
(`d_hub_failure_graded_above_ordinary`); and how far § 252.021(c) reaches
(`best_value_not_required_below_threshold`).

Not modelled: the procedures of subchapters B and C of ch. 252 and of
§§ 262.025–262.032 (notice, award, bonds); the county exemptions of
§§ 262.024–262.0241; which of the § 252.022 exemptions applies (one fact);
an expenditure that falls both under § 252.022 and § 252.021(d); payment sources
for a county contract other than those § 262.023(b) names; whether purchases are
in fact "separate", "sequential" or "component" (§§ 252.001(2), (6), (7),
262.022(2), (7), (8)) — taken as a fact; the third sentence of § 252.021(c)
(when competitive sealed proposals apply, consider "the criteria described by Section 252.043(b)
and the discussions conducted under Section 252.042"); the four-year
ineligibility of § 252.063(b); municipal charter provisions (§ 252.002); any
limit ch. 1431, Government Code, puts on anticipation notes. This is a reading
aid, not legal advice.
-/

namespace TxLaw.Rules.LG.PublicPurchasingThresholds

/-! ## 1. Types -/

/-- How a purchase is made. -/
inductive Method where
  /-- § 252.021(a)(1) competitive sealed bidding; § 262.023(a)(1) competitive bidding. -/
  | bidding
  /-- § 252.021(a)(1) competitive sealed proposals; § 262.023(a)(1) competitive proposals. -/
  | proposals
  /-- § 252.021(a)(2), § 262.023(a)(2): reverse auction under GV § 2155.062(d). -/
  | reverseAuction
  /-- § 252.021(a)(3), § 262.023(a)(3): "a method described by Chapter 2269, Government Code". -/
  | ch2269
  /-- None of the methods: a purchase made without competition. -/
  | none
  deriving DecidableEq, Repr

/-- Which exemption, if any, takes a municipal expenditure out of chapter 252.
The two exemptions are kept apart; an expenditure under both is not modelled. -/
inductive MuniExemption where
  | none
  /-- § 252.022(a)–(d): "This chapter does not apply to an expenditure for" ... -/
  | general
  /-- § 252.021(d): community development funds spent under a § 252.042
  request-for-proposal process. -/
  | communityDevelopmentRFP
  deriving DecidableEq, Repr

/-- A municipal expenditure. -/
structure MuniPurchase where
  /-- The expenditure the contract requires, in cents. §§ 252.021(a), 252.0215 -/
  expenditure : Cents
  /-- The day the purchase was made. S.B. 1173, § 11 -/
  made : Day := date 2025 9 1
  /-- § 252.021(d), § 252.022 -/
  exemption : MuniExemption := .none
  /-- § 252.021(a)(1)–(3) -/
  method : Method := .none
  /-- § 252.021(c): the governing body (or its delegate) determined, before notice
  was given, the method that provides the best value. -/
  bestValueBeforeNotice : Bool := false
  /-- § 252.0215, second sentence: the comptroller's list identifies a HUB in the
  county in which the municipality is situated. -/
  hubInCounty : Bool := true
  /-- § 252.0215: number of HUBs contacted. -/
  hubsContacted : Nat := 0
  /-- § 252.0215: contacted "on a rotating basis, based on information provided by
  the comptroller". -/
  hubRotating : Bool := true
  deriving DecidableEq, Repr

/-- What an officer or employee did. §§ 252.062, 262.034 -/
structure Conduct where
  /-- "intentionally or knowingly". §§ 252.062(a)–(c), 262.034(a), (c) -/
  culpable : Bool := false
  /-- "makes or authorizes separate, sequential, or component purchases to avoid
  the competitive bidding requirements". §§ 252.062(a), 262.034(a) -/
  splitToAvoid : Bool := false
  /-- Some other provision of the chapter (§ 252.062(c)) or subchapter
  (§ 262.034(c)) is violated, outside §§ 252.021, 252.0215 and 262.023. -/
  otherViolation : Bool := false
  deriving DecidableEq, Repr

/-- How a county contract will be paid. § 262.023(b) -/
inductive Funding where
  | currentFunds | bondFunds
  /-- "anticipation notes authorized by Chapter 1431, Government Code" -/
  | anticipationNotes
  | timeWarrants
  /-- Governed instead by subch. C, ch. 271. -/
  | certificatesOfObligation
  deriving DecidableEq, Repr

/-- A county contract. -/
structure CountyPurchase where
  /-- The expenditure the contract will require, in cents. § 262.023(a) -/
  expenditure : Cents
  /-- The day the purchase was made. S.B. 1173, § 11 -/
  made : Day := date 2025 9 1
  /-- § 262.023(b) -/
  funding : Funding := .currentFunds
  /-- § 262.023(a)(1)–(3) -/
  method : Method := .none
  /-- § 262.023(b-1)(1): "the county's budget for the fiscal year in which the
  county enters into the contract", in cents. -/
  budget : Cents := 0
  /-- § 262.023(b-1): anticipation notes issued for payment of the contract, in cents. -/
  notes : Cents := 0
  deriving DecidableEq, Repr

/-- How an order relates to the others it might be added to. § 262.023(c);
§ 262.022(2), (7), (8). Taken as a fact. -/
inductive PurchaseKind where
  | separate | sequential | component
  deriving DecidableEq, Repr

/-- One order placed by a county. § 262.023(c) -/
structure Order where
  /-- In cents. -/
  amount : Cents
  /-- "from the same supplier" -/
  supplier : Nat
  /-- "by the same county officer, department, or institution" -/
  buyer : Nat
  /-- (c), second sentence: the buyer is "an individual department" (not an
  officer or institution). -/
  byDepartment : Bool := false
  /-- (c): "separate, sequential, or component"; the second sentence reaches
  only "separate purchases". -/
  kind : PurchaseKind := .separate
  /-- (c), second sentence: "the purchase of office supplies" -/
  officeSupplies : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### The dollar line -/

/-- The figure in §§ 252.021(a), 252.0215, 262.003(a) and 262.023(a) for a
purchase made on `made`: $100,000 from September 1, 2025; before that the
$50,000 that S.B. 1173 struck, which its § 11 keeps in force for an earlier
purchase. How far back $50,000 goes: see the module header. -/
def line (made : Day) : Cents := if date 2025 9 1 ≤ made then 100_000_00 else 50_000_00

@[simp] theorem line_current : line (date 2025 9 1) = 100_000_00 := by decide

example : line (date 2025 8 31) = 50_000_00 ∧ line (date 2025 9 1) = 100_000_00 := by decide

/-! ### Municipalities: §§ 252.021, 252.0215 -/

/-- § 252.021(a): "an expenditure of more than $100,000" (`line`). -/
def s252_021a_amount (e : Cents) (made : Day := date 2025 9 1) : Bool := line made < e

/-- §§ 252.021(d), 252.022: "This chapter does not apply". -/
def chapterApplies (p : MuniPurchase) : Bool := p.exemption == .none

/-- § 252.021(a): before contracting, "the municipality must" use one of (a)(1)–(3). -/
def s252_021a (p : MuniPurchase) : Bool :=
  chapterApplies p && s252_021a_amount p.expenditure p.made

/-- § 252.021(a)(1)–(3): one of the listed methods. -/
def s252_021a_method (m : Method) : Bool := m != .none

/-- § 252.021(c): a governing body "considering using a method other than
competitive sealed bidding must determine before notice is given the method of
purchase that provides the best value".
**A choice:** (1) the test is the method actually used, not one "considered":
what a body considered is not a recorded fact, so a body that considered
proposals and then bid is not caught. (2) (c) is enforced only where (a)
requires a method (more than `line`; see `complies252_021`): (c) names no
dollar figure, but "before notice is given" presupposes the notice of an (a)
procedure, and with no floor every purchase made without sealed bidding would
need a best-value finding. See `CaseLaw.bestValueScope`. -/
def s252_021c (p : MuniPurchase) : Bool := p.method == .bidding || p.bestValueBeforeNotice

/-- § 252.0215: "an expenditure of more than $3,000 but less than $100,000"
(`line`). -/
def s252_0215_amount (e : Cents) (made : Day := date 2025 9 1) : Bool :=
  3_000_00 < e && e < line made

/-- § 252.0215: the municipality "shall contact at least two historically
underutilized businesses", unless the list "fails to identify a historically
underutilized business in the county". § 252.022 takes the expenditure out of
the chapter; § 252.021(d) does not, since a municipality using that process
"shall also comply with the requirements of Section 252.0215". -/
def s252_0215 (p : MuniPurchase) : Bool :=
  p.exemption != .general && s252_0215_amount p.expenditure p.made && p.hubInCounty

/-- Does the purchase comply with § 252.0215? -/
def complies252_0215 (p : MuniPurchase) : Bool :=
  !s252_0215 p || (2 ≤ p.hubsContacted && p.hubRotating)

/-- § 252.021(d), second sentence: "A municipality using a request-for-proposal
process under this subsection shall also comply with the requirements of
Section 252.0215." True when that command is broken.
**A choice:** the command sits in § 252.021, so breaking it is read as
violating § 252.021, which § 252.062(b) grades Class B; and § 252.062 is taken
to reach that breach although (d) says "This chapter does not apply" (it
reaches nothing else on a (d) expenditure: `s252_062a`, `s252_062c`).
The other readings are Class C under § 252.062(c) (a violation of § 252.0215)
or no offense. See `CaseLaw.dHubFailure`. -/
def s252_021d_breached (p : MuniPurchase) : Bool :=
  p.exemption == .communityDevelopmentRFP && !complies252_0215 p

/-- Does the purchase comply with § 252.021: (a) and (c) above `line`, and the
second sentence of (d)? -/
def complies252_021 (p : MuniPurchase) : Bool :=
  (!s252_021a p || (s252_021a_method p.method && s252_021c p)) && !s252_021d_breached p

/-! ### Municipalities: §§ 252.062, 252.063 -/

/-- § 252.062(a): "intentionally or knowingly makes or authorizes separate,
sequential, or component purchases to avoid the competitive bidding
requirements of Section 252.021". Class B. No offense for an expenditure under
§ 252.021(d) or § 252.022, to which "This chapter does not apply", § 252.062
included; (d) keeps only the duty of § 252.0215.
**A choice:** the words ask only for the purpose; nothing requires that the
purchases, put together, would have exceeded $100,000. See CaseLaw. -/
def s252_062a (p : MuniPurchase) (c : Conduct) : Bool :=
  chapterApplies p && c.culpable && c.splitToAvoid

/-- § 252.062(b): "intentionally or knowingly violates Section 252.021, other
than by conduct described by Subsection (a)". Class B. Includes a breach of
(d)'s HUB sentence: the choice at `s252_021d_breached`. -/
def s252_062b (p : MuniPurchase) (c : Conduct) : Bool :=
  c.culpable && !complies252_021 p && !s252_062a p c

/-- § 252.062(c): "intentionally or knowingly violates this chapter, other than
by conduct described by Subsection (a) or (b)". Class C. A HUB failure on a
(d) purchase does not reach here, being already under (b) (`s252_021d_breached`).
Nothing else on a § 252.021(d) expenditure, and nothing under § 252.022, reaches
it: the chapter does not apply. -/
def s252_062c (p : MuniPurchase) (c : Conduct) : Bool :=
  chapterApplies p && c.culpable && (!complies252_0215 p || c.otherViolation)
    && !s252_062a p c && !s252_062b p c

/-- The grade under § 252.062, if any. -/
def muniGrade (p : MuniPurchase) (c : Conduct) : Option Grade :=
  if s252_062a p c || s252_062b p c then some .classB
  else if s252_062c p c then some .classC
  else none

/-- § 252.063(a): "final conviction ... for an offense under Section 252.062(a)
or (b) results in the immediate removal from office or employment". -/
def s252_063a (p : MuniPurchase) (c : Conduct) : Bool := s252_062a p c || s252_062b p c

/-! ### Counties: §§ 262.003, 262.023, 262.034 -/

/-- § 262.023(a): "an expenditure exceeding $100,000" (`line`). -/
def s262_023a_amount (e : Cents) (made : Day := date 2025 9 1) : Bool := line made < e

/-- § 262.023(b): (a) applies to payment "from current funds or bond funds or
through anticipation notes ... or time warrants"; certificates of obligation are
governed by subch. C, ch. 271. -/
def s262_023b (f : Funding) : Bool := f != .certificatesOfObligation

/-- § 262.023(a): the commissioners court "must" use one of (a)(1)–(3). -/
def s262_023a (p : CountyPurchase) : Bool :=
  s262_023b p.funding && s262_023a_amount p.expenditure p.made

/-- § 262.023(b-1): a county using a ch. 2269 method for a contract paid through
anticipation notes "may not issue anticipation notes ... in an amount that
exceeds the lesser of" (1) 20 percent of the budget or (2) $10 million.
True when the notes exceed the cap. Exact: `5 * notes > budget` is
"more than 20 percent". **A choice:** "as provided by Subsection (a)(3)" is
read to tie the cap to a contract (a) covers, so it is applied only where
`s262_023a` holds. See `CaseLaw.b1Scope`. -/
def s262_023b1_exceeded (p : CountyPurchase) : Bool :=
  s262_023a p && p.method == .ch2269 && p.funding == .anticipationNotes
    && (p.budget < 5 * p.notes || 10_000_000_00 < p.notes)

/-- The (b-1) cap in cents, as one figure: the lesser of a fifth of the budget
(rounded down to the cent) and $10 million. -/
def cap (budget : Cents) : Cents := min (budget / 5) 10_000_000_00

/-- Does the purchase comply with § 262.023(a) and (b-1)? -/
def complies262_023 (p : CountyPurchase) : Bool :=
  (!s262_023a p || p.method != .none) && !s262_023b1_exceeded p

/-- Same supplier, same officer, department or institution. § 262.023(c) -/
def sameSource (o q : Order) : Bool := o.supplier == q.supplier && o.buyer == q.buyer

/-- Total of the orders from the same source as `o`. -/
def sourceTotal (os : List Order) (o : Order) : Cents :=
  ((os.filter (sameSource o)).map (·.amount)).foldl (· + ·) 0

/-- § 262.023(c), first sentence: separate, sequential or component purchases
"with the intent of avoiding the requirements of this subchapter, from the same
supplier by the same county officer, department, or institution are treated as
if they are part of a single purchase". The amount (a) is applied to. -/
def s262_023c1 (intent : Bool) (os : List Order) (o : Order) : Cents :=
  if intent then sourceTotal os o else o.amount

/-- § 262.023(c), second sentence: "separate purchases of supplies by an
individual department are not considered to be part of a single purchase ... if
a specific intent to avoid the requirements of this subchapter is not present".
Reaches only office supplies, bought by a department, as separate purchases. -/
def s262_023c2 (specificIntent : Bool) (o : Order) : Bool :=
  o.officeSupplies && o.byDepartment && o.kind == .separate && !specificIntent

/-- Both sentences of (c), with the two mental states as separate inputs. An
order the second sentence reaches is "not considered to be part of a single
purchase": it stands alone, and it is left out of every other order's total. -/
def s262_023c (intent specificIntent : Bool) (os : List Order) (o : Order) : Cents :=
  if s262_023c2 specificIntent o then o.amount
  else s262_023c1 intent (os.filter fun q => !s262_023c2 specificIntent q) o

/-- **A choice:** "intent of avoiding" (first sentence) and "specific intent to
avoid" (second sentence) are read as two mental states, the second stricter: a
specific intent counts only with the intent (`intent && specificIntent`). Read
as one, the second sentence would never change the result
(`one_state_leaves_sentence_idle`), and LG § 1.002 applies the Code
Construction Act, whose GV § 311.021(2) presumes "the entire statute is
intended to be effective". See `CaseLaw.specificIntent`. -/
def countyAmount (intent specificIntent : Bool) (os : List Order) (o : Order) : Cents :=
  s262_023c intent (intent && specificIntent) os o

/-- § 262.003(a): competitive procurement law does not apply to "a purchase
requiring the expenditure of $100,000 or less" (`line`) of an item available
"from only one supplier". -/
def s262_003a (e : Cents) (soleSource : Bool) (made : Day := date 2025 9 1) : Bool :=
  soleSource && e ≤ line made

/-- § 262.034(a): "to avoid the competitive bidding requirements of Section
262.023". Class B. Same choice as `s252_062a`. -/
def s262_034a (c : Conduct) : Bool := c.culpable && c.splitToAvoid

/-- § 262.034(c): "violates this subchapter, other than by conduct described by
Subsection (a)". Class C. (b) is repealed. -/
def s262_034c (p : CountyPurchase) (c : Conduct) : Bool :=
  c.culpable && (!complies262_023 p || c.otherViolation) && !s262_034a c

/-- The grade under § 262.034, if any. -/
def countyGrade (p : CountyPurchase) (c : Conduct) : Option Grade :=
  if s262_034a c then some .classB
  else if s262_034c p c then some .classC
  else none

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.LG, "1.002"), (.GV, "311.021"), (.LG, "252.001"), (.LG, "252.021"), (.LG, "252.0215"), (.LG, "252.022"),
   (.LG, "252.062"), (.LG, "252.063"), (.LG, "262.003"), (.LG, "262.022"),
   (.LG, "262.023"), (.LG, "262.034")]

#guard citesExist cites

/-! ### The municipal bands -/

/-- The bidding band and the HUB band never overlap, whenever the purchase was
made. -/
theorem muni_bands_disjoint (e : Cents) (d : Day) :
    ¬ (s252_021a_amount e d = true ∧ s252_0215_amount e d = true) := by
  simp only [s252_021a_amount, s252_0215_amount, Bool.and_eq_true, decide_eq_true_eq, Cents]
  omega

/-- **Gap.** Exactly $100,000 is neither "more than $100,000" (§ 252.021(a)) nor
"less than $100,000" (§ 252.0215): with no exemption and a HUB in the county,
neither bidding nor HUB contact is required. The same holds of exactly $50,000
before September 1, 2025. -/
theorem exactly_100k_meets_neither (p : MuniPurchase) (h : p.expenditure = line p.made) :
    s252_021a p = false ∧ s252_0215 p = false := by
  simp [s252_021a, s252_0215, s252_021a_amount, s252_0215_amount, h]

/-- And it is the only such amount above $3,000: for an unexempt expenditure in
a county with a HUB, one of the two duties applies unless it is exactly on the
line ($100,000; $50,000 before September 1, 2025). -/
theorem only_100k_is_missed (p : MuniPurchase) (hx : p.exemption = .none)
    (hh : p.hubInCounty = true) (h3 : 3_000_00 < p.expenditure) :
    (s252_021a p || s252_0215 p) = true ↔ p.expenditure ≠ line p.made := by
  have hne : (MuniExemption.none != MuniExemption.general) = true := by decide
  have heq : (MuniExemption.none == MuniExemption.none) = true := by decide
  simp only [s252_021a, s252_0215, chapterApplies, s252_021a_amount, s252_0215_amount, hx, hh,
    hne, heq, Bool.true_and, Bool.and_true, Bool.or_eq_true, Bool.and_eq_true,
    decide_eq_true_eq, Cents] at h3 ⊢
  constructor <;> intro h <;> omega

/-- **Under the choice at `s252_021d_breached`** (`CaseLaw.dHubFailure`): a
$50,000 community development purchase under § 252.021(d), knowingly made with
no HUB contacted, is Class B; the same failure on an ordinary $50,000 purchase,
to which the whole chapter applies, is Class C. With two HUBs contacted on a
rotating basis the (d) purchase is no offense. -/
theorem d_hub_failure_graded_above_ordinary :
    let c : Conduct := { culpable := true }
    muniGrade { expenditure := 50_000_00, exemption := .communityDevelopmentRFP } c = some .classB ∧
    muniGrade { expenditure := 50_000_00 } c = some .classC ∧
    muniGrade { expenditure := 50_000_00, exemption := .communityDevelopmentRFP,
                hubsContacted := 2 } c = none := by
  simp [muniGrade, s252_062a, s252_062b, s252_062c, complies252_021, complies252_0215,
    s252_021d_breached, s252_021a, s252_0215, chapterApplies, s252_021a_amount, s252_0215_amount]

/-- **Under the choice at `s252_021c`** (`CaseLaw.bestValueScope`): $50,000
bought by competitive sealed proposals with no best-value finding complies with
§ 252.021; $150,000 bought the same way does not. -/
theorem best_value_not_required_below_threshold :
    complies252_021 { expenditure := 50_000_00, method := .proposals } = true ∧
    complies252_021 { expenditure := 150_000_00, method := .proposals } = false := by
  simp [complies252_021, s252_021a, chapterApplies, s252_021a_amount, s252_021a_method, s252_021c,
    s252_021d_breached]

/-! ### A sole-source county item -/

-- For an item "available for purchase from only one supplier", § 262.003(a)
-- ("$100,000 or less") and § 262.023(a) ("exceeding $100,000") split the
-- amounts at $100,000 (`line`). This is arithmetic about that item only; a $50,000 item
-- that is not sole-source is under neither, and § 262.003 is an exemption, not a
-- duty band like § 252.0215.
example : s262_003a 100_000_00 true = true ∧ s262_023a_amount 100_000_00 = false ∧
    s262_003a 100_000_01 true = false ∧ s262_023a_amount 100_000_01 = true ∧
    s262_003a 50_000_00 false = false ∧ s262_023a_amount 50_000_00 = false := by
  simp [s262_003a, s262_023a_amount]

/-! ### The anticipation-note cap, § 262.023(b-1) -/

/-- Computed two ways: exceeding either limit is exceeding their lesser. -/
theorem b1_two_ways (b n : Cents) : (b < 5 * n ∨ 10_000_000_00 < n) ↔ cap b < n := by
  unfold cap Cents at *
  simp only [Nat.min_def]
  split <;> omega

/-- From a $50 million budget up, the cap is $10 million. -/
theorem cap_is_ten_million_from_50m (b : Cents) (h : 50_000_000_00 ≤ b) :
    cap b = 10_000_000_00 := by
  unfold cap Cents at *
  simp only [Nat.min_def]
  split <;> omega

/-- Below a $50 million budget, the cap is 20 percent of the budget. -/
theorem cap_is_fifth_below_50m (b : Cents) (h : b < 50_000_000_00) :
    cap b = b / 5 := by
  unfold cap Cents at *
  simp only [Nat.min_def]
  split <;> omega

/-- The cap never exceeds $10 million and never falls as the budget grows. -/
theorem cap_monotone (b b' : Cents) (h : b ≤ b') : cap b ≤ cap b' ∧ cap b' ≤ 10_000_000_00 := by
  unfold cap Cents at *
  simp only [Nat.min_def]
  constructor <;> (repeat' split) <;> omega

/-- $1 million of anticipation notes on a $2 million budget, by method `m`. -/
def notesCase (m : Method) : CountyPurchase :=
  { expenditure := 1_000_000_00, funding := .anticipationNotes, method := m,
    budget := 2_000_000_00, notes := 1_000_000_00 }

/-- (b-1) binds only the ch. 2269 route. $1 million of notes on a $2 million
budget exceeds the cap under (a)(3), but (b-1) says nothing of the same notes
for a contract let by competitive bidding under (a)(1). (Ch. 1431, Government
Code, which may limit the notes, is not read here.) -/
theorem b1_reaches_only_ch2269 :
    s262_023b1_exceeded (notesCase .ch2269) = true ∧
    s262_023b1_exceeded (notesCase .bidding) = false := by
  simp [s262_023b1_exceeded, s262_023a, s262_023b, s262_023a_amount, notesCase]

/-! ### Splitting purchases, § 262.023(c) -/

/-- The rejected reading: if the two sentences of (c) asked about one mental
state, the office-supplies sentence would never change the amount, since
without intent the first sentence already declines to add up. -/
theorem one_state_leaves_sentence_idle (i : Bool) (os : List Order) (o : Order) :
    s262_023c i i os o = s262_023c1 i os o := by
  cases i
  · simp [s262_023c, s262_023c1, s262_023c2]
  · have h : os.filter (fun q => !s262_023c2 true q) = os :=
      List.filter_eq_self.mpr fun q _ => by simp [s262_023c2]
    have ho : s262_023c2 true o = false := by simp [s262_023c2]
    simp [s262_023c, h, ho]

/-- Under the chosen reading it matters: three separate $40,000 office-supply
orders by one department from one supplier, placed with an intent to avoid
that is not a "specific" intent, add up to $120,000 under the first sentence
alone but stay at $40,000 under both; with a specific intent they add up. -/
theorem office_supplies_sentence_can_matter :
    let o : Order := { amount := 40_000_00, supplier := 1, buyer := 1, byDepartment := true,
                       kind := .separate, officeSupplies := true }
    s262_023c1 true [o, o, o] o = 120_000_00 ∧ countyAmount true false [o, o, o] o = 40_000_00 ∧
    countyAmount true true [o, o, o] o = 120_000_00 := by
  simp [countyAmount, s262_023c, s262_023c1, s262_023c2, sourceTotal, sameSource]

-- Two $40,000 office-supply orders and a $40,000 component order of something
-- else, same department and supplier: without a specific intent the supply
-- orders are no part of a single purchase, whichever order is asked about.
example :
    let s : Order := { amount := 40_000_00, supplier := 1, buyer := 1, byDepartment := true,
                       officeSupplies := true }
    let c : Order := { amount := 40_000_00, supplier := 1, buyer := 1, byDepartment := true,
                       kind := .component }
    countyAmount true false [s, s, c] c = 40_000_00 ∧
    countyAmount true false [s, s, c] s = 40_000_00 ∧
    countyAmount true true [s, s, c] c = 120_000_00 := by
  simp [countyAmount, s262_023c, s262_023c1, s262_023c2, sourceTotal, sameSource]

-- The same orders placed by a county officer rather than a department: the
-- second sentence does not reach them, and intent alone adds them up.
example :
    let o : Order := { amount := 40_000_00, supplier := 1, buyer := 1, byDepartment := false,
                       officeSupplies := true }
    countyAmount true false [o, o, o] o = 120_000_00 := by
  simp [countyAmount, s262_023c, s262_023c1, s262_023c2, sourceTotal, sameSource]

/-- With intent, orders from the same source are added; split three ways, a
$120,000 purchase needs bidding again. Without intent it does not. -/
example :
    let o : Order := { amount := 40_000_00, supplier := 7, buyer := 2 }
    s262_023a_amount (countyAmount true false [o, o, o] o) = true ∧
    s262_023a_amount (countyAmount false false [o, o, o] o) = false := by
  simp [countyAmount, s262_023c, s262_023c1, s262_023c2, sourceTotal, sameSource,
    s262_023a_amount]

/-! ### Offenses -/

/-- (a)–(c) of § 252.062 leave no gap: where the chapter applies, every
intentional or knowing violation of ch. 252 that this file models (splitting, a
§ 252.021 failure, a § 252.0215 failure, or another violation) is an offense
under one of them. -/
theorem muni_violation_is_graded (p : MuniPurchase) (c : Conduct)
    (hx : chapterApplies p = true) (hc : c.culpable = true)
    (hv : c.splitToAvoid = true ∨ complies252_021 p = false ∨ complies252_0215 p = false
      ∨ c.otherViolation = true) :
    (muniGrade p c).isSome = true := by
  unfold muniGrade
  repeat' split
  · rfl
  · rfl
  · rename_i h1 h2
    simp only [s252_062a, s252_062b, s252_062c, hx, hc, Bool.true_and, Bool.or_eq_true,
      Bool.and_eq_true, Bool.not_eq_true', not_or, not_and] at h1 h2
    cases hs : c.splitToAvoid <;> cases h21 : complies252_021 p <;>
      cases h215 : complies252_0215 p <;> cases ho : c.otherViolation <;> simp_all

/-- **An expenditure under § 252.022 is outside the penalties too.** "This chapter
does not apply": no grade under § 252.062 and no removal under § 252.063(a),
whatever the conduct. -/
theorem general_exemption_no_offense (p : MuniPurchase) (c : Conduct)
    (hx : p.exemption = .general) : muniGrade p c = none ∧ s252_063a p c = false := by
  have hn : chapterApplies p = false := by
    have h : (MuniExemption.general == MuniExemption.none) = false := by decide
    simp [chapterApplies, hx, h]
  have ha : s252_062a p c = false := by simp [s252_062a, hn]
  have hb : s252_062b p c = false := by
    have h1 : (MuniExemption.general == MuniExemption.none) = false := by decide
    have h2 : (MuniExemption.general == MuniExemption.communityDevelopmentRFP) = false := by decide
    simp [s252_062b, complies252_021, s252_021a, chapterApplies, s252_021d_breached, hx, h1, h2]
  have hc : s252_062c p c = false := by simp [s252_062c, hn]
  simp [muniGrade, s252_063a, ha, hb, hc]

-- A $500,000 purchase of land, § 252.022(a)(6).
example : muniGrade { expenditure := 500_000_00, exemption := .general }
      { culpable := true, splitToAvoid := true } = none ∧
    muniGrade { expenditure := 500_000_00, exemption := .general }
      { culpable := true, otherViolation := true } = none := by decide
-- The same amount of community development money under § 252.021(d): "This
-- chapter does not apply", so neither splitting nor another violation is graded.
example : muniGrade { expenditure := 500_000_00, exemption := .communityDevelopmentRFP }
      { culpable := true, splitToAvoid := true } = none ∧
    muniGrade { expenditure := 500_000_00, exemption := .communityDevelopmentRFP }
      { culpable := true, otherViolation := true } = none := by decide

/-- **Splitting below the threshold.** Under the choice in `s252_062a`
(`CaseLaw.splitBelowThreshold`), a municipal employee who knowingly splits a
$90,000 purchase for the purpose of avoiding bidding commits a Class B
misdemeanor, although bidding was never required. Whether that purpose can
exist when the whole is under $100,000 is the open question; the text does not
compel this result. -/
theorem split_below_threshold_is_offense :
    let p : MuniPurchase := { expenditure := 90_000_00, hubsContacted := 2 }
    let c : Conduct := { culpable := true, splitToAvoid := true }
    s252_021a p = false ∧ complies252_021 p = true ∧ muniGrade p c = some .classB := by
  simp [s252_021a, chapterApplies, s252_021a_amount, complies252_021, muniGrade, s252_062a,
    s252_021d_breached]

/-- **One failure, two grades.** Knowingly buying $200,000 of goods with no
competitive method is a Class B misdemeanor for a municipal officer
(§ 252.062(b)) but Class C for a county officer (§ 262.034(c)), whose (b) was
repealed. The maximum fine differs fourfold. -/
theorem same_skip_two_grades :
    let c : Conduct := { culpable := true }
    muniGrade { expenditure := 200_000_00 } c = some .classB ∧
    countyGrade { expenditure := 200_000_00 } c = some .classC ∧
    maxFine .classB = 4 * maxFine .classC := by
  simp [muniGrade, countyGrade, s252_062a, s252_062b, complies252_021, s252_021a,
    chapterApplies, s252_021a_amount, s252_021a_method, s252_021d_breached, s262_034a, s262_034c,
    complies262_023, s262_023a,
    s262_023b, s262_023a_amount, s262_023b1_exceeded, maxFine]

/-- A municipal officer who knowingly neither bids nor contacts any HUB: Class B
at $100,000.01 (§ 252.062(b)), Class C at $99,999.99 (§ 252.062(c)), and no
offense under § 252.062(b) or (c) at exactly $100,000. -/
theorem nothing_at_100k :
    let c : Conduct := { culpable := true }
    muniGrade { expenditure := 100_000_01 } c = some .classB ∧
    muniGrade { expenditure := 99_999_99 } c = some .classC ∧
    muniGrade { expenditure := 100_000_00 } c = none := by
  simp [muniGrade, s252_062a, s252_062b, s252_062c, complies252_021, complies252_0215,
    s252_021d_breached, s252_021a, s252_0215, chapterApplies, s252_021a_amount,
    s252_0215_amount, s252_021a_method]

/-! ### Purchases made before September 1, 2025 -/

-- $75,000 with no competitive method, knowingly. Made August 1, 2025, it was
-- over the $50,000 line: Class B. Made September 1, 2025, it is under the line,
-- and only the missed HUB contact counts: Class C.
example :
    muniGrade { expenditure := 75_000_00, made := date 2025 8 1 } { culpable := true }
      = some .classB ∧
    muniGrade { expenditure := 75_000_00, made := date 2025 9 1 } { culpable := true }
      = some .classC := by decide
-- The same amount for a county: an offense before, none after.
example :
    countyGrade { expenditure := 75_000_00, made := date 2025 8 31 } { culpable := true }
      = some .classC ∧
    countyGrade { expenditure := 75_000_00, made := date 2025 9 1 } { culpable := true }
      = none := by decide
-- A $75,000 sole-source item was not within § 262.003(a) before; it is now.
example : s262_003a 75_000_00 true (date 2025 8 31) = false ∧
    s262_003a 75_000_00 true (date 2025 9 1) = true := by decide

/-! ### Worked cases -/

-- $50,000 with no HUB contacted, knowingly: Class C under § 252.062(c).
example : muniGrade { expenditure := 50_000_00 } { culpable := true } = some .classC := by
  simp [muniGrade, s252_062a, s252_062b, s252_062c, complies252_021, complies252_0215,
    s252_021d_breached, s252_021a, s252_0215, chapterApplies, s252_021a_amount, s252_0215_amount]
-- The same with no HUB on the list for the county: exempt, no offense.
example : muniGrade { expenditure := 50_000_00, hubInCounty := false } { culpable := true }
    = none := by
  simp [muniGrade, s252_062a, s252_062b, s252_062c, complies252_021, complies252_0215,
    s252_021d_breached, s252_021a, s252_0215, chapterApplies, s252_021a_amount, s252_0215_amount]
-- A $30 million budget caps notes at $6 million; a $200 million budget at $10 million.
example : cap 30_000_000_00 = 6_000_000_00 ∧ cap 200_000_000_00 = 10_000_000_00 := by
  simp [cap]
-- A county contract paid by certificates of obligation is outside § 262.023(a).
example : s262_023a { expenditure := 500_000_00, funding := .certificatesOfObligation } = false := by
  simp [s262_023a, s262_023b]

/-! ### Questions for case law -/

namespace CaseLaw

/-- `s252_062a`, `s262_034a`, `split_below_threshold_is_offense`. -/
def splitBelowThreshold : OpenQuestion where
  sections := [(.LG, "252.062"), (.LG, "262.034"), (.LG, "252.021"), (.LG, "262.023")]
  question := "Is it an offense under § 252.062(a) or § 262.034(a) to make separate, \
    sequential, or component purchases to avoid competitive bidding when the purchases \
    together would not have exceeded $100,000, so that § 252.021(a) or § 262.023(a) \
    would not have required bidding?"
  assumed := "Yes: the offense asks only for the purpose to avoid the requirements \
    (`s252_062a`, `s262_034a`)."

/-- `countyAmount`, `one_state_leaves_sentence_idle`, `office_supplies_sentence_can_matter`. -/
def specificIntent : OpenQuestion where
  sections := [(.LG, "262.023"), (.LG, "1.002"), (.GV, "311.021")]
  question := "In § 262.023(c), is the \"specific intent to avoid\" of the office-supplies \
    sentence the same mental state as the \"intent of avoiding\" of the first sentence, \
    so that the second sentence adds nothing, or a stricter one? GV § 311.021(2), \
    applied by LG § 1.002, presumes the entire statute is intended to be effective."
  assumed := "A stricter one: `countyAmount` takes the two as separate inputs, and a \
    specific intent counts only together with the intent."

/-- `s252_021d_breached`, `complies252_021`, `muniGrade`, `d_hub_failure_graded_above_ordinary`. -/
def dHubFailure : OpenQuestion where
  sections := [(.LG, "252.021"), (.LG, "252.0215"), (.LG, "252.062")]
  question := "When a municipality buys under § 252.021(d), to which \"This chapter does not \
    apply\" but which \"shall also comply with the requirements of Section 252.0215\", and an \
    officer knowingly fails to contact the HUBs, is that a Class B offense under \
    § 252.062(b) (a violation of § 252.021), a Class C offense under § 252.062(c) (a \
    violation of § 252.0215), or no offense because the chapter does not apply?"
  assumed := "Class B under § 252.062(b): `s252_021d_breached` makes `complies252_021` false."

/-- `s252_021c`, `complies252_021`, `best_value_not_required_below_threshold`. -/
def bestValueScope : OpenQuestion where
  sections := [(.LG, "252.021")]
  question := "Does the best-value determination of § 252.021(c) bind a governing body that \
    only considered a method other than competitive sealed bidding but then bid, and does \
    it reach purchases of $100,000 or less, for which § 252.021(a) requires no method?"
  assumed := "No to both: `s252_021c` tests the method used, and `complies252_021` checks \
    it only where `s252_021a` holds."

/-- `s262_023b1_exceeded`, `complies262_023`, `countyGrade`. -/
def b1Scope : OpenQuestion where
  sections := [(.LG, "262.023")]
  question := "Does the anticipation-note cap of § 262.023(b-1) bind a county that uses a \
    Chapter 2269 method for a contract that § 262.023(a) does not cover (an expenditure of \
    $100,000 or less), or only one that complies with Chapter 2269 \"as provided by \
    Subsection (a)(3)\", that is, a contract over $100,000?"
  assumed := "Only a contract (a) covers: `s262_023b1_exceeded` requires `s262_023a`."

theorem splitBelowThreshold_settled : Settled splitBelowThreshold := sorry
theorem specificIntent_settled : Settled specificIntent := sorry
theorem dHubFailure_settled : Settled dHubFailure := sorry
theorem bestValueScope_settled : Settled bestValueScope := sorry
theorem b1Scope_settled : Settled b1Scope := sorry

end CaseLaw

end TxLaw.Rules.LG.PublicPurchasingThresholds
