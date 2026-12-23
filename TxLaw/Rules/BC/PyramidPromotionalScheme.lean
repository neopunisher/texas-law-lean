import TxLaw.Rules.Core

/-!
# Business & Commerce Code § 17.461: pyramid promotional schemes

What the section says, from the official text as downloaded:

* (a)(1)–(6): the defined terms. "Compensation" leaves out payment based on a
  sale to someone who buys for actual use or consumption; "consideration" leaves
  out sales aids bought at cost, purchases covered by a repurchase agreement that
  meets (b), and time and effort; to "participate" is to contribute money; a
  "pyramid promotional scheme" is one where a person gives consideration for the
  chance of compensation "derived primarily" from introducing others "to
  participate" rather than from product sales by those introduced.
* (b): the repurchase agreement that takes inventory out of "consideration":
  enforceable, by the seller, on written request, through the first anniversary
  of the purchase, for all unencumbered unused commercially resalable products,
  at not less than 90 percent of what was paid, less consideration received.
* (c): the offense, a state jail felony (Penal Code § 12.35(a)–(b)).
* (d): a franchise-plus-more-franchises structure is no defense when the
  emphasis is on selling more franchises.

Where the text gives two answers or none, this file says so with a witness
(`price_readings_differ`, `primarily_readings_differ`, `retail_readings_differ`,
`d_silent_otherwise`, `leap_day_anniversaries_differ`) and records the choice it
makes in `CaseLaw` at the end.

Not modelled: culpable mental state (Penal Code ch. 6); § 12.35(c); the
weekend/holiday extension of Government Code § 311.014(b); whether the written
request or the return itself must come by the anniversary (one date stands for
both); partial returns (the purchase is returned as a unit); whether buying
inventory is to "contribute money" under (a)(3) (the plan states it as a fact,
`recruitsContributeMoney`); the "without promoting, organizing, or operating"
limb of (a)(3) as applied to those introduced under (a)(6); civil remedies under
the rest of subchapter E. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.PyramidPromotionalScheme

/-! ## 1. Types -/

/-- What a product may be "clearly disclosed" to be "sold as". (b), second sentence -/
inductive SpecialItem where
  | nonreturnable | discontinued | seasonal | specialPromotion
  deriving DecidableEq, Repr

/-- A seller's agreement to buy back what a purchaser bought. (b) -/
structure Agreement where
  /-- (b): "an enforceable agreement" -/ enforceable : Bool := true
  /-- (b): "by the seller" -/ bySeller : Bool := true
  /-- (b): "on written request of the purchaser" -/ onWrittenRequest : Bool := true
  /-- (b): the last date on which the seller is still bound to repurchase -/ lastDay : Day
  /-- (b): the repurchase price, in cents, for the products of this purchase -/ price : Nat
  /-- (b): covers "all unencumbered products" in unused resalable condition still marketed -/
  coversMarketed : Bool := true
  /-- (b), second sentence: also covers such products "no longer marketed by the seller" -/
  coversDiscontinued : Bool := true
  deriving DecidableEq, Repr

/-- A purchase of a product by a participant. (a)(2)(A)–(B), (b) -/
structure Purchase where
  /-- (b): "the purchaser's date of purchase" -/ date : Day
  /-- (b): "the amount actually paid by the purchaser", in cents -/ paid : Nat
  /-- (b): "any consideration received by the purchaser for purchase of the products", cents -/
  receivedForPurchase : Nat := 0
  /-- (a)(2)(A): "furnished at cost" -/ atCost : Bool := false
  /-- (a)(2)(A): "to be used in making a sale" -/ usedInMakingSale : Bool := false
  /-- (a)(2)(A): bought for resale -/ forResale : Bool := true
  /-- (b), second sentence: what, "before the purchaser purchased the product it
  was clearly disclosed to the purchaser that the product was sold as": "a
  nonreturnable, discontinued, seasonal, or special promotion item". `none` if
  nothing was. -/
  disclosedAs : Option SpecialItem := none
  /-- (a)(2)(B): the repurchase agreement, if any -/ agreement : Option Agreement := none
  deriving DecidableEq, Repr

/-- What a person gives in a plan. (a)(2) -/
inductive Given where
  /-- (a)(2): "the payment of cash" -/
  | cash
  /-- (a)(2): "the purchase of a product" -/
  | purchase (p : Purchase)
  /-- (a)(2)(C): "time and effort spent in pursuit of a sale or in a recruiting activity" -/
  | effort
  deriving DecidableEq, Repr

/-- A plan or operation, as (a)(6) asks about it. Payments in cents. -/
structure Plan where
  /-- (a)(6): what "a person gives" -/ given : List Given
  /-- (a)(6): given "for the opportunity to receive compensation" -/ forOpportunity : Bool := true
  /-- (a)(3), (a)(6): those introduced "participate", that is, "contribute money"
  into the plan -/
  recruitsContributeMoney : Bool := true
  /-- (a)(6): payments for "introduction of other persons" into the plan -/
  fromRecruiting : Nat := 0
  /-- (a)(6): payments from "the sale of a product by a person introduced", to a buyer
  not buying for actual use or consumption (inventory for resale) -/
  fromResaleSales : Nat := 0
  /-- (a)(1): payments based on sale to a person "who purchases the product for
  actual use or consumption" -/
  fromUserSales : Nat := 0
  /-- (a)(1): anything else of value paid in the plan (a stipend, a rank bonus) -/
  fromOther : Nat := 0
  deriving DecidableEq, Repr

/-- What a person does. (a)(3), (a)(5), (c) -/
structure Conduct where
  /-- (c): "contrives" -/ contrives : Bool := false
  /-- (c): "prepares" -/ prepares : Bool := false
  /-- (c): "establishes" -/ establishes : Bool := false
  /-- (a)(3), (c): "operates" / "operating" -/ operates : Bool := false
  /-- (c): "advertises" -/ advertises : Bool := false
  /-- (c): "sells" -/ sells : Bool := false
  /-- (a)(5)(A): "inducing or attempting to induce one or more other persons to participate" -/
  induces : Bool := false
  /-- (a)(5)(B): "assisting another person in inducing", "including by providing references" -/
  assistsInducing : Bool := false
  /-- (a)(3): "organizing" -/ organizes : Bool := false
  /-- (a)(3): "to contribute money into a pyramid promotional scheme" -/
  contributesMoney : Bool := false
  deriving DecidableEq, Repr

/-- The franchise facts of (d). -/
structure Franchise where
  /-- (d): "a franchise to sell a product" -/ toSellProduct : Bool := false
  /-- (d): "the authority to sell additional franchises" -/ toSellFranchises : Bool := false
  /-- (d): "the emphasis of the scheme is on the sale of additional franchises" -/
  emphasisOnFranchises : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (b): "the first anniversary of the purchaser's date of purchase".
**A choice:** the anniversary of February 29 is February 28 of the next year.
The section is silent. Government Code § 311.005(12) defines "year" as "12
consecutive months", and § 311.014(c) ends a period of months on the last day of
a short month; this follows them by analogy ("anniversary" is not "year"). The
other reading, March 1, is `anniversaryMarch1`. -/
def anniversary (d : Day) : Day := plusYears d 1

/-- The other reading of the anniversary of February 29: March 1. -/
def anniversaryMarch1 (d : Day) : Day :=
  if d.ymd.2 = (2, 29) then date (d.ymd.1 + 1) 3 1 else plusYears d 1

/-- (a)(1): "Compensation" means "payment of money, a financial benefit, or
another thing of value", but "does not include payment based on sale of a product
to a person, including a participant, who purchases the product for actual use or
consumption": every payment except `fromUserSales`. -/
def a1 (pl : Plan) : Nat := pl.fromRecruiting + pl.fromResaleSales + pl.fromOther

/-- (b): "an enforceable agreement by the seller to repurchase, on written request
of the purchaser". -/
def bForm (a : Agreement) : Bool := a.enforceable && a.bySeller && a.onWrittenRequest

/-- (b): the seller repurchases "not later than the first anniversary of the
purchaser's date of purchase", so the agreement must still bind on that day. -/
def bWindow (a : Agreement) (p : Purchase) : Bool := anniversary p.date ≤ a.lastDay

/-- (b): "not less than 90 percent of the amount actually paid ..., less any
consideration received by the purchaser for purchase of the products".
**A choice:** 90 percent of the amount paid, then less the consideration
received: `price ≥ 0.9 × paid − received`, kept in whole cents as
`9 × paid ≤ 10 × (price + received)`. The comma before "less" favours this; the
other reading, `priceOkNet`, takes 90 percent of the net. -/
def bPrice (a : Agreement) (p : Purchase) : Bool :=
  9 * p.paid ≤ 10 * (a.price + p.receivedForPurchase)

/-- The other reading of (b)'s price: 90 percent of (paid less received). -/
def priceOkNet (a : Agreement) (p : Purchase) : Bool :=
  9 * (p.paid - p.receivedForPurchase) ≤ 10 * a.price

/-- (b): "all unencumbered products that are in an unused, commercially resalable
condition", and by the second sentence also products "no longer marketed by the
seller", unless "clearly disclosed" as nonreturnable or special. -/
def bScope (a : Agreement) (p : Purchase) : Bool :=
  a.coversMarketed && (a.coversDiscontinued || p.disclosedAs.isSome)

/-- (b): the agreement qualifies as a repurchase agreement for (a)(2)(B). -/
def b (a : Agreement) (p : Purchase) : Bool :=
  bForm a && bWindow a p && bPrice a p && bScope a p

/-- One product returned under an agreement. (b), second sentence -/
structure Item where
  /-- (b): "unencumbered" -/ unencumbered : Bool := true
  /-- (b): "in an unused, commercially resalable condition" ("otherwise", if discontinued) -/
  unusedResalable : Bool := true
  /-- (b): the seller still markets the product -/ stillMarketed : Bool := true
  /-- (b): what it was clearly disclosed before purchase to be sold as -/
  disclosedAs : Option SpecialItem := none
  /-- (b): date of purchase -/ purchasedOn : Day
  /-- (b): date of the written request and return -/ returnedOn : Day
  deriving DecidableEq, Repr

/-- (b), second sentence: a product "no longer marketed by the seller is
considered resalable if" otherwise unused and resalable "and is returned ... not
later than the first anniversary", "except" if clearly disclosed as special. -/
def b2Resalable (i : Item) : Bool :=
  i.unusedResalable &&
    (i.stillMarketed || (i.returnedOn ≤ anniversary i.purchasedOn && i.disclosedAs.isNone))

/-- (a)(2)(A): "a purchase of a product furnished at cost to be used in making a
sale and not for resale". -/
def a2A (p : Purchase) : Bool := p.atCost && p.usedInMakingSale && !p.forResale

/-- (a)(2)(B): "a purchase of a product subject to a repurchase agreement that
complies with Subsection (b)". -/
def a2B (p : Purchase) : Bool :=
  match p.agreement with
  | some a => b a p
  | none => false

/-- (a)(2): "Consideration" means "the payment of cash or the purchase of a
product", less (A), (B) and (C). A purchase paid in cash is read as a purchase,
so (A) and (B) can reach it: the exclusions carve out of the whole term. -/
def a2 : Given → Bool
  | .cash => true
  | .purchase p => !(a2A p || a2B p)
  | .effort => false

/-- (a)(5)(A)–(B): "Promoting a pyramid promotional scheme". -/
def a5 (k : Conduct) : Bool := k.induces || k.assistsInducing

/-- (a)(3): "to contribute money into a pyramid promotional scheme without
promoting, organizing, or operating the scheme". -/
def a3 (k : Conduct) : Bool := k.contributesMoney && !a5 k && !k.organizes && !k.operates

/-- (a)(6) with (a)(3): compensation from "introduction of other persons to
participate", counted only when those introduced contribute money. Recruiting pay
when they do not is still compensation under (a)(1), but not from this source. -/
def a6Recruiting (pl : Plan) : Nat := if pl.recruitsContributeMoney then pl.fromRecruiting else 0

/-- (a)(6), "derived primarily from" recruiting "rather than from the sale of a
product". **A choice:** recruiting pays more than half of all compensation. The
other reading, `primarilyComparative`, sets recruiting against product sales
only. **A choice:** payments excluded by (a)(1) are not compensation and so count
on neither side; the other reading is `primarilyWithRetail`. -/
def primarily (pl : Plan) : Bool := a1 pl < 2 * a6Recruiting pl

/-- The other reading of "primarily ... rather than": recruiting against
product-sale compensation alone. -/
def primarilyComparative (pl : Plan) : Bool := pl.fromResaleSales < a6Recruiting pl

/-- The other reading of (a)(1) inside (a)(6): payment for sales to users, though
not "compensation", counts on the "sale of a product" side of the comparison. -/
def primarilyWithRetail (pl : Plan) : Bool :=
  a1 pl + pl.fromUserSales < 2 * a6Recruiting pl

/-- (a)(6): "a plan or operation by which a person gives consideration for the
opportunity to receive compensation that is derived primarily from" recruiting. -/
def a6 (pl : Plan) : Bool := pl.given.any a2 && pl.forOpportunity && primarily pl

/-- (a)(6) on the retail-counts reading (`primarilyWithRetail`). -/
def a6WithRetail (pl : Plan) : Bool := pl.given.any a2 && pl.forOpportunity && primarilyWithRetail pl

/-- (c): "contrives, prepares, establishes, operates, advertises, sells, or
promotes a pyramid promotional scheme". -/
def c (k : Conduct) (pl : Plan) : Bool :=
  a6 pl && (k.contrives || k.prepares || k.establishes || k.operates || k.advertises
    || k.sells || a5 k)

/-- (c): "An offense under this subsection is a state jail felony." -/
def cGrade : Grade := .stateJail

/-- (d): the facts in which "It is not a defense" that the scheme "involved both
a franchise to sell a product and the authority to sell additional franchises". -/
def d (fr : Franchise) : Bool := fr.toSellProduct && fr.toSellFranchises && fr.emphasisOnFranchises

/-- The franchise defense. **A choice:** there is none. (d) only takes a
defense away; nothing in the section gives one. Penal Code § 2.03(a), carried to
offenses outside the code by § 1.03(b), labels a defense "It is a defense to
prosecution", and no such words grant one here; but § 2.03(e) gives an unlabelled
"ground of defense in a penal law" the effect of a defense, so § 2.03 does not
settle whether one arises by implication. The other reading is
`franchiseDefenseImplied`. -/
def franchiseDefense (_ : Franchise) : Bool := false

/-- The other reading: by negative implication from (d), the franchise mix is a
defense when the emphasis is not on selling additional franchises. -/
def franchiseDefenseImplied (fr : Franchise) : Bool :=
  fr.toSellProduct && fr.toSellFranchises && !fr.emphasisOnFranchises

/-- Liable under (c), given a reading of the franchise defense. -/
def liable (defense : Franchise → Bool) (k : Conduct) (pl : Plan) (fr : Franchise) : Bool :=
  c k pl && !defense fr

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.BC, "17.461"), (.GV, "311.005"), (.GV, "311.014"), (.PE, "12.35"), (.PE, "2.03"),
   (.PE, "1.03")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- A higher repurchase price never takes an agreement out of (b). -/
theorem price_monotone (a : Agreement) (p : Purchase) (x : Nat) (hx : a.price ≤ x)
    (h : bPrice a p = true) : bPrice { a with price := x } p = true := by
  simp only [bPrice, decide_eq_true_eq] at *
  omega

/-- **The two readings of the price floor differ.** Paid $1,000, $100 received
for the purchase: 90 percent then less is $800; 90 percent of the net is $810.
A promise of $805 meets the first and not the second. -/
theorem price_readings_differ :
    ∃ (a : Agreement) (p : Purchase), bPrice a p = true ∧ priceOkNet a p = false :=
  ⟨{ lastDay := date 2026 1 1, price := 805_00 },
   { date := date 2025 1 1, paid := 1_000_00, receivedForPurchase := 100_00 },
   by simp [bPrice, priceOkNet]⟩

/-- The net reading is the stricter: any price it accepts, the chosen reading accepts. -/
theorem net_reading_stricter (a : Agreement) (p : Purchase) (h : priceOkNet a p = true) :
    bPrice a p = true := by
  simp only [priceOkNet, bPrice, decide_eq_true_eq] at *
  omega

/-- **The anniversary is exact**, within a month and across a month boundary:
bought March 15, 2025, an agreement ending March 14, 2026 fails the window and
one ending March 15, 2026 meets it; bought March 1, 2025, an agreement ending
February 28, 2026 fails and one ending March 1, 2026 meets it. -/
theorem window_exact_at_anniversary (a : Agreement) (p q : Purchase)
    (hp : p.date = date 2025 3 15) (hq : q.date = date 2025 3 1) :
    bWindow { a with lastDay := date 2026 3 14 } p = false ∧
    bWindow { a with lastDay := date 2026 3 15 } p = true ∧
    bWindow { a with lastDay := date 2026 2 28 } q = false ∧
    bWindow { a with lastDay := date 2026 3 1 } q = true := by
  simp only [bWindow, hp, hq]
  decide

/-- **The two readings of a leap-day anniversary differ.** Bought February 29,
2024, under an agreement that binds through February 28, 2025. -/
theorem leap_day_anniversaries_differ :
    anniversary (date 2024 2 29) ≤ date 2025 2 28 ∧
    ¬ anniversaryMarch1 (date 2024 2 29) ≤ date 2025 2 28 := by
  decide

-- On any other day the two readings name the same day.
example : anniversary (date 2024 2 28) = anniversaryMarch1 (date 2024 2 28) ∧
    anniversary (date 2024 3 1) = anniversaryMarch1 (date 2024 3 1) := by decide

/-- **Sales aids bought at cost are not consideration** under (a)(2)(A), with or
without a repurchase agreement. -/
theorem sales_aid_at_cost_not_consideration (p : Purchase) (h1 : p.atCost = true)
    (h2 : p.usedInMakingSale = true) (h3 : p.forResale = false) :
    a2 (.purchase p) = false := by
  simp [a2, a2A, h1, h2, h3]

/-- (a)(2)(A) is narrower than "purchase of a product": inventory bought for
resale, with no repurchase agreement, is consideration even if furnished at cost. -/
theorem inventory_is_consideration (p : Purchase) (h1 : p.forResale = true)
    (h2 : p.agreement = none) : a2 (.purchase p) = true := by
  simp [a2, a2A, a2B, h1, h2]

/-- $1,000 of inventory bought March 15, 2025, under an agreement binding through
March 15, 2026, at a repurchase price of `price` cents. -/
def stock (price : Nat) : Purchase :=
  { date := date 2025 3 15, paid := 1_000_00,
    agreement := some { lastDay := date 2026 3 15, price := price } }

-- **90 percent is exact.** At $900 the inventory is not consideration; at $899.99 it is.
example : a2 (.purchase (stock 900_00)) = false ∧ a2 (.purchase (stock 899_99)) = true := by
  decide

/-- An agreement that drops discontinued products fails (b) unless the purchaser
was told before buying that the item was nonreturnable or special. -/
example : b { lastDay := date 2026 3 15, price := 900_00, coversDiscontinued := false }
      { date := date 2025 3 15, paid := 1_000_00 } = false ∧
    b { lastDay := date 2026 3 15, price := 900_00, coversDiscontinued := false }
      { date := date 2025 3 15, paid := 1_000_00, disclosedAs := some .seasonal } = true := by
  decide

/-- A discontinued product returned on the first anniversary is resalable; a day
later it is not; nor if it was disclosed as nonreturnable. -/
example :
    b2Resalable { stillMarketed := false, purchasedOn := date 2025 3 15,
                  returnedOn := date 2026 3 15 } = true ∧
    b2Resalable { stillMarketed := false, purchasedOn := date 2025 3 15,
                  returnedOn := date 2026 3 16 } = false ∧
    b2Resalable { stillMarketed := false, purchasedOn := date 2025 3 15,
                  returnedOn := date 2026 3 15, disclosedAs := some .nonreturnable } = false := by
  decide

/-- The disclosure exception in (b)'s second sentence reaches only products the
seller no longer markets: a product still marketed is resalable whatever was
disclosed. -/
theorem disclosure_only_for_discontinued (i : Item) (h : i.stillMarketed = true)
    (x : Option SpecialItem) :
    b2Resalable i = b2Resalable { i with disclosedAs := x } := by
  simp [b2Resalable, h]

/-- **Time and effort alone never make a pyramid** (a)(2)(C): a plan where
nothing but time and effort is given is not a pyramid promotional scheme,
however it pays. -/
theorem effort_only_never_pyramid (pl : Plan) (h : ∀ g ∈ pl.given, g = .effort) :
    a6 pl = false := by
  have : pl.given.any a2 = false := by
    rw [List.any_eq_false]
    intro g hg
    simp [h g hg, a2]
  simp [a6, this]

/-- **Recruits must "participate"** (a)(3), (a)(6): if those introduced contribute
no money, recruiting pay cannot make the plan a pyramid, however large it is. -/
theorem no_participation_no_pyramid (pl : Plan) (h : pl.recruitsContributeMoney = false) :
    a6 pl = false := by
  simp [a6, primarily, a6Recruiting, h]

/-- The chosen reading of "primarily" is the narrower: whatever it calls a
pyramid, the comparative reading does too. -/
theorem primarily_narrower (pl : Plan) (h : primarily pl = true) :
    primarilyComparative pl = true := by
  by_cases hr : pl.recruitsContributeMoney = true <;>
    simp_all [primarily, primarilyComparative, a1, a6Recruiting] <;> omega

/-- **The two readings of "primarily" differ.** $40 from recruiting, $30 from
product sales for resale, $30 in other compensation. -/
theorem primarily_readings_differ :
    ∃ pl : Plan, primarily pl = false ∧ primarilyComparative pl = true :=
  ⟨{ given := [.cash], fromRecruiting := 40_00, fromResaleSales := 30_00, fromOther := 30_00 },
   by simp [primarily, primarilyComparative, a1, a6Recruiting]⟩

/-- **The two readings of retail income differ.** A plan paying $10 for
recruiting and $1,000,000 for sales to users: (a)(1) takes the retail payments
out of "compensation", so on the chosen reading all compensation is from
recruiting; if retail counts on the product-sale side, recruiting is a sliver. -/
theorem retail_readings_differ : ∃ pl : Plan, a6 pl = true ∧ a6WithRetail pl = false :=
  ⟨{ given := [.cash], fromRecruiting := 10_00, fromUserSales := 1_000_000_00 },
   by simp [a6, a6WithRetail, a2, primarily, primarilyWithRetail, a1, a6Recruiting]⟩

/-- The retail-counts reading is the narrower: whatever it calls a pyramid, the
chosen reading does too. -/
theorem retail_reading_narrower (pl : Plan) (h : a6WithRetail pl = true) : a6 pl = true := by
  simp only [a6WithRetail, a6, primarilyWithRetail, primarily, Bool.and_eq_true,
    decide_eq_true_eq] at *
  exact ⟨h.1, by omega⟩

/-- Promoting under (a)(5), even only by assisting, is an offense under (c) once
the plan is a pyramid promotional scheme. -/
theorem assisting_is_enough (k : Conduct) (pl : Plan) (h : a6 pl = true)
    (hk : k.assistsInducing = true) : c k pl = true := by
  simp [c, a5, h, hk]

/-- A participant in the (a)(3) sense neither promotes nor operates, so under (c)
such a person offends only by contriving, preparing, establishing, advertising
or selling the scheme. -/
theorem participant_offends_only_by_other_verbs (k : Conduct) (pl : Plan) (h : a3 k = true) :
    c k pl = (a6 pl && (k.contrives || k.prepares || k.establishes || k.advertises || k.sells)) := by
  simp only [a3, a5, Bool.and_eq_true, Bool.not_eq_true', Bool.or_eq_false_iff] at h
  simp [c, a5, h.1.1.2.1, h.1.1.2.2, h.2]

/-- **(d) holds on both readings**: when the scheme mixes a franchise with
authority to sell more and the emphasis is on selling more, liability is
exactly (c), whichever reading of the franchise defense is taken. -/
theorem d_holds_on_both_readings (k : Conduct) (pl : Plan) (fr : Franchise) (h : d fr = true) :
    liable franchiseDefense k pl fr = c k pl ∧ liable franchiseDefenseImplied k pl fr = c k pl := by
  simp only [d, Bool.and_eq_true] at h
  simp [liable, franchiseDefense, franchiseDefenseImplied, h.1.1, h.1.2, h.2]

/-- **(d) is silent otherwise.** A promoter of a pyramid that mixes franchises
with authority to sell more, with the emphasis elsewhere, is liable on the
chosen reading and not on the negative-implication reading. -/
theorem d_silent_otherwise :
    ∃ (k : Conduct) (pl : Plan) (fr : Franchise),
      liable franchiseDefense k pl fr = true ∧ liable franchiseDefenseImplied k pl fr = false :=
  ⟨{ induces := true }, { given := [.cash], fromRecruiting := 10_00 },
   { toSellProduct := true, toSellFranchises := true },
   by simp [liable, franchiseDefense, franchiseDefenseImplied, c, a6, a2, a5, primarily,
     a1, a6Recruiting]⟩

/-! ### Worked cases -/

-- The punishment: state jail, 180 days to 2 years, fine up to $10,000 (§ 12.35(a)–(b)).
example : minConfinement cGrade = .days 180 ∧ maxConfinement cGrade = .years 2 ∧
    maxFine cGrade = 10_000 := by decide

-- A $500 sign-up fee, $60 per recruit against $20 on downline inventory: the recruiter offends.
example : c ({ induces := true } : Conduct)
    ({ given := [.cash], fromRecruiting := 60_00, fromResaleSales := 20_00 } : Plan) = true := by
  simp [c, a6, a2, a5, primarily, a1, a6Recruiting]

-- A contributor who only pays in, and does nothing listed in (c), does not.
example : c ({ contributesMoney := true } : Conduct)
    ({ given := [.cash], fromRecruiting := 60_00 } : Plan) = false := by
  simp [c, a5]

/-! ### Questions for case law

Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `bPrice` and `b` depend on this (`price_readings_differ`). -/
def priceFloor : OpenQuestion where
  sections := [(.BC, "17.461")]
  question := "In § 17.461(b), is the repurchase floor 90 percent of the amount paid, less \
    consideration received, or 90 percent of (the amount paid less consideration received)?"
  assumed := "90 percent of the amount paid, then less consideration received (`bPrice`), \
    not 90 percent of the net (`priceOkNet`)."

/-- `anniversary` and `bWindow` depend on this (`leap_day_anniversaries_differ`). -/
def leapDayAnniversary : OpenQuestion where
  sections := [(.BC, "17.461"), (.GV, "311.005"), (.GV, "311.014")]
  question := "For a purchase on February 29, what is 'the first anniversary of the \
    purchaser's date of purchase' under § 17.461(b)?"
  assumed := "February 28 of the next year (`anniversary`), by analogy to Gov't Code \
    § 311.005(12) ('year' means 12 consecutive months) and § 311.014(c) (a period of \
    months ends on the last day of a short month); not March 1 (`anniversaryMarch1`)."

/-- `primarily` and `a6` depend on this (`primarily_readings_differ`). -/
def primarilyMeaning : OpenQuestion where
  sections := [(.BC, "17.461")]
  question := "Under § 17.461(a)(6), is compensation 'derived primarily from' recruiting \
    when recruiting pays more than half of all compensation, or when it pays more than \
    product sales by those introduced?"
  assumed := "More than half of all compensation (`primarily`), not more than product-sale \
    compensation alone (`primarilyComparative`)."

/-- `a1`, `primarily` and `a6` depend on this (`retail_readings_differ`). -/
def retailSalesInComparison : OpenQuestion where
  sections := [(.BC, "17.461")]
  question := "Does payment for sales to persons buying for actual use or consumption, \
    which § 17.461(a)(1) excludes from 'compensation', count on the 'sale of a product' \
    side of the (a)(6) comparison?"
  assumed := "No: it is not compensation and is left out of the comparison (`primarily`), \
    not counted on the product-sale side (`primarilyWithRetail`)."

/-- `franchiseDefense` and `liable` depend on this (`d_silent_otherwise`). -/
def franchiseDefenseByImplication : OpenQuestion where
  sections := [(.BC, "17.461"), (.PE, "2.03"), (.PE, "1.03")]
  question := "Does § 17.461(d), by denying a defense when the emphasis is on selling \
    additional franchises, imply a defense when the emphasis is elsewhere? Penal Code \
    § 2.03(a) (applied by § 1.03(b)) labels defenses, but § 2.03(e) recognizes unlabelled \
    grounds of defense in a penal law, so it does not settle the point."
  assumed := "No: the section creates no franchise defense (`franchiseDefense`), \
    not the implied one (`franchiseDefenseImplied`)."

theorem priceFloor_settled : Settled priceFloor := sorry
theorem leapDayAnniversary_settled : Settled leapDayAnniversary := sorry
theorem primarilyMeaning_settled : Settled primarilyMeaning := sorry
theorem retailSalesInComparison_settled : Settled retailSalesInComparison := sorry
theorem franchiseDefenseByImplication_settled : Settled franchiseDefenseByImplication := sorry

end CaseLaw

end TxLaw.Rules.BC.PyramidPromotionalScheme
