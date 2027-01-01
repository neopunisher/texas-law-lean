import TxLaw.Rules.Core

/-!
# Property Code §§ 42.001–42.002: personal property exempt from seizure

The aggregate limitation of § 42.001(a) ($100,000 for a family, $50,000 for a
single adult, net of liens), the property outside it (§ 42.001(b), (e)), the
secured creditor (§ 42.001(c)), unpaid commissions (§ 42.001(d)) and the list
of § 42.002(a) with its number and amount limits. Written from the official
text as downloaded (current through 2025): types, then the text clause by
clause, then statements and proofs. Money is in cents.

The unit of the model is a *designation*: the list of items kept as exempt.
§ 42.003 has the debtor (failing that the officer or the court) designate what
is levied on when a number, amount or the aggregate is exceeded; `allowed`
tests whether what is kept fits every limit.

Left open by the words, and stated as theorems instead of settled quietly:

* §§ 42.001–42.002 do not say which items yield when the aggregate is exceeded
  (`which_item_yields_is_not_fixed`). § 42.003(b) says who chooses, not how.
* "exclusive of the amount of any liens" can be taken item by item or over the
  whole (`lien_readings_can_differ`); the two agree when no item is encumbered
  past its value (`lien_readings_agree`).
* § 42.002(a)(6) limits "jewelry" to 25 percent without saying whether that is
  measured before or after liens (`jewelry_measure_matters`).
* "a saddle, blanket, and bridle for each" in § 42.002(a)(10)(A) can mean each
  animal kept or each of the two allowed (`tack_readings_can_differ`).

Recorded as choices, not as defects: an item is put under the most specific
paragraph that describes it (see `Kind`), so a truck used in a trade is (a)(4)
property free of the (a)(9) count, and heirloom jewelry is (a)(6) jewelry; and a
bible seized by a lessor is protected only if it is also § 42.002 property,
designated without counting toward the aggregate (§ 42.001(e); see `designable`).

Not modelled: whether a thing is in fact a "home furnishing", "provision",
"tool", "current wage" and so on (the paragraph is taken as given); who is a
"family"; anyone who is neither case of § 42.001(a); part of an indivisible
item; the procedure of § 42.003; §§ 42.0021 and 42.004; § 42.005(b); § 42.002(b)
(liens on exempt property are not avoided) beyond what § 42.001(c) says;
garnishment and wage law outside this chapter. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.PersonalPropertyExemption

/-! ## 1. Types -/

/-- The two cases of § 42.001(a). **A choice:** they are taken as exclusive;
the text joins them with "or" and does not say what follows if property is both
"provided for a family" and "owned by a single adult, who is not a member of a
family". -/
inductive Holder where
  /-- (a)(1): "the property is provided for a family" -/
  | family
  /-- (a)(2): "owned by a single adult, who is not a member of a family" -/
  | singleAdult
  deriving DecidableEq, Repr

/-- The paragraph an item is put under. Whether it belongs there is a fact
outside the model, and each paragraph's limit binds only the items put under it.
**A choice:** an item that more than one paragraph describes is put under the
most specific. § 42.002(a) is a list of separate grants, so a pickup used in a
trade is "motor vehicles used in a trade or profession" under (a)(4), which
has no number, and the (a)(9) count does not reach it. Read the same way, a ring
is "jewelry" under (a)(6) even if it is a family heirloom: "home furnishings,
including family heirlooms" in (a)(1) may reach only heirlooms that are home
furnishings, and the specific limit of (a)(6) is read to control. A court could
read "including family heirlooms" more broadly; the model does not. -/
inductive Kind where
  /-- § 42.002(a)(1): "home furnishings, including family heirlooms"; not jewelry. -/
  | homeFurnishings
  /-- § 42.002(a)(2): "provisions for consumption" -/
  | provisions
  /-- § 42.002(a)(3): "farming or ranching vehicles and implements" -/
  | farmRanch
  /-- § 42.002(a)(4): tools, "including boats and motor vehicles used in a trade
  or profession"; a trade vehicle goes here, not under (a)(9) (see `Kind`). -/
  | tradeTools
  /-- § 42.002(a)(5): "wearing apparel" -/
  | apparel
  /-- § 42.002(a)(6), heirloom jewelry included (see `Kind`). -/
  | jewelry
  /-- § 42.002(a)(7); one item is one firearm. -/
  | firearm
  /-- § 42.002(a)(8): "athletic and sporting equipment, including bicycles" -/
  | sporting
  /-- § 42.002(a)(9): one "two-wheeled, three-wheeled, or four-wheeled motor vehicle". -/
  | motorVehicle
  /-- § 42.002(a)(10)(A): one horse, mule or donkey. -/
  | equine
  /-- § 42.002(a)(10)(A): one animal's "saddle, blanket, and bridle". -/
  | tack
  /-- § 42.002(a)(10)(B): one head of cattle. -/
  | cattle
  /-- § 42.002(a)(10)(C): one head "of other types of livestock". -/
  | otherLivestock
  /-- § 42.002(a)(10)(D): one fowl. -/
  | fowl
  /-- § 42.002(a)(10): "forage on hand for their consumption" -/
  | forage
  /-- § 42.002(a)(11): "household pets" -/
  | pet
  /-- § 42.001(d): unpaid commissions for personal services; `fmv` is the amount kept. -/
  | commissions
  /-- § 42.001(b)(1): "current wages for personal services" -/
  | currentWages
  /-- § 42.001(b)(2): "professionally prescribed health aids of a debtor or a dependent" -/
  | healthAid
  /-- § 42.001(b)(3): "alimony, support, or separate maintenance" -/
  | support
  /-- § 42.001(b)(4), (e): "a religious bible or other book containing sacred writings" -/
  | bible
  /-- Personal property that §§ 42.001–42.002 do not name. -/
  | other
  deriving DecidableEq, Repr

/-- One piece of personal property. -/
structure Item where
  /-- The paragraph it is put under. -/
  kind : Kind
  /-- "fair market value", in cents. § 42.001(a) -/
  fmv : Cents
  /-- "the amount of any liens, security interests, or other charges
  encumbering the property", in cents. § 42.001(a) -/
  liens : Cents := 0
  /-- For a `.bible` only: the book is also property "described in Section
  42.002" (for example a book of a trade under (a)(4)), so it can be kept under
  § 42.001(a) when (b)(4) does not reach it. § 42.001(e) -/
  qualifiesUnder002 : Bool := false
  deriving DecidableEq, Repr

/-- The debtor, as §§ 42.001(a) and 42.002(a)(9) ask about them. -/
structure Debtor where
  /-- § 42.001(a)(1) or (2). -/
  holder : Holder
  /-- Members of the family (or the single adult) who hold a driver's license. § 42.002(a)(9) -/
  licensed : Nat := 0
  /-- Those who do "not hold a driver's license but who [rely] on another
  person to operate the vehicle for the benefit of the nonlicensed person". § 42.002(a)(9) -/
  reliesOnDriver : Nat := 0
  deriving DecidableEq, Repr

/-- A family in which no one drives or is driven. -/
def aFamily : Debtor := { holder := .family }

/-- A single adult who neither drives nor is driven. -/
def aSingleAdult : Debtor := { holder := .singleAdult }

/-- The seizure being resisted. -/
structure Seizure where
  /-- § 42.001(b)(1): "the enforcement of court-ordered child support payments". -/
  forChildSupport : Bool := false
  /-- § 42.001(b)(4), (e): the creditor is "a lessor of real property who is
  exercising the lessor's contractual or statutory right to seize personal
  property after a tenant breaches a lease agreement for or abandons the real property". -/
  lessorAfterBreach : Bool := false
  /-- § 42.001(c): "a secured creditor with a contractual landlord's lien or
  other security in the property to be seized". -/
  securedInProperty : Bool := false
  /-- § 42.005(a): "a child support lien established under Subchapter G,
  Chapter 157, Family Code". -/
  childSupportLien : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

`s001…` is a subdivision of § 42.001 and `s002…` of § 42.002. -/

/-- § 42.001(a)(1)–(2): "not more than $100,000" for a family, "not more than
$50,000" for a single adult. -/
def limit : Holder → Cents
  | .family => 100_000_00
  | .singleAdult => 50_000_00

/-- "25 percent of the aggregate limitations prescribed by" § 42.001(a), used
by § 42.001(d) and § 42.002(a)(6). **A choice:** the plural is read as the one
limitation that applies to this debtor. -/
def quarter (h : Holder) : Cents := limit h / 4

/-- "exclusive of the amount of any liens, security interests, or other
charges encumbering the property". **A choice:** taken item by item, so a lien
larger than its item does not shelter other items. It is the stricter reading
(`pooled_le_itemwise`); see `lien_readings_can_differ`. -/
def net (i : Item) : Cents := i.fmv - i.liens

/-- Add up `f` over a list of items. -/
def total (f : Item → Nat) : List Item → Nat
  | [] => 0
  | i :: l => f i + total f l

/-- How many items are put under paragraph `k`. -/
def count (k : Kind) (l : List Item) : Nat := total (fun i => if i.kind = k then 1 else 0) l

/-- Net value of the items put under paragraph `k`. -/
def valueOf (k : Kind) (l : List Item) : Cents := total (fun i => if i.kind = k then net i else 0) l

/-- § 42.002(a)(1)–(11): "The following personal property is exempt under Section 42.001(a)". -/
def s002a : Kind → Bool
  | .homeFurnishings | .provisions | .farmRanch | .tradeTools | .apparel | .jewelry | .firearm
  | .sporting | .motorVehicle | .equine | .tack | .cattle | .otherLivestock | .fowl | .forage
  | .pet => true
  | _ => false

/-- The kinds named in § 42.001(b)(1)–(4). -/
def s001bKind : Kind → Bool
  | .currentWages | .healthAid | .support | .bible => true
  | _ => false

/-- What counts toward the aggregate: the property "described in Section
42.002" (§ 42.001(a)) and commissions, which "are included in the aggregate"
(§ 42.001(d)). The kinds of § 42.001(b) are "not included" (§ 42.001(b)), and a
bible seized by a lessor "may not be included" (§ 42.001(e)), so a bible never
counts, whoever seizes it. -/
def inAggregate (k : Kind) : Bool := s002a k || k == .commissions

/-- What may stand in a designation under § 42.001(a): what counts, and a
bible that is also § 42.002 property. **A choice:** § 42.001(e) is read to have
effect only through § 42.001(a). It does not itself say a lessor-seized bible is
exempt; it says such a bible is not counted. So a bible that is § 42.002
property may be designated without using up the cap, and a bible that is not
has no protection from the lessor at all. -/
def designable (i : Item) : Bool := inAggregate i.kind || (i.kind == .bible && i.qualifiesUnder002)

/-- The "aggregate fair market value ... exclusive of" liens. -/
def aggregate (l : List Item) : Cents := total (fun i => if inAggregate i.kind then net i else 0) l

/-- Fair market value of what counts, before liens. -/
def grossIn (l : List Item) : Cents := total (fun i => if inAggregate i.kind then i.fmv else 0) l

/-- Liens on what counts. -/
def liensIn (l : List Item) : Cents := total (fun i => if inAggregate i.kind then i.liens else 0) l

/-- The other reading of "exclusive of the amount of any liens": all the value
less all the liens. -/
def aggregatePooled (l : List Item) : Cents := grossIn l - liensIn l

/-- § 42.001(a): "an aggregate fair market value of not more than" the limit.
**A choice:** the test is put to the property kept as exempt, not to all the
debtor owns. Read alone, (a) could mean that property worth more than the
limit is not exempt at all; § 42.003(b) speaks of "the amount exempt from
seizure under Section 42.001(a)" when the aggregate "exceeds" it, so the limit
is read as a cap. -/
def s001a (d : Debtor) (kept : List Item) : Bool := aggregate kept ≤ limit d.holder

/-- § 42.001(d): commissions "not to exceed 25 percent of the aggregate
limitations". **A choice:** measured net of liens, as the aggregate they are
"included in" is, and as `s002a6` measures jewelry. -/
def s001d (d : Debtor) (kept : List Item) : Bool := valueOf .commissions kept ≤ quarter d.holder

/-- § 42.002(a)(6): "jewelry not to exceed 25 percent of the aggregate
limitations". **A choice:** measured net of liens, like the aggregate it is a
share of; see `jewelry_measure_matters`. -/
def s002a6 (d : Debtor) (kept : List Item) : Bool := valueOf .jewelry kept ≤ quarter d.holder

/-- § 42.002(a)(6) measured by fair market value instead. -/
def s002a6Gross (d : Debtor) (kept : List Item) : Bool :=
  total (fun i => if i.kind = .jewelry then i.fmv else 0) kept ≤ quarter d.holder

/-- § 42.002(a)(7): "two firearms" -/
def s002a7 (kept : List Item) : Bool := count .firearm kept ≤ 2

/-- § 42.002(a)(9): a motor vehicle "for each member of a family or single
adult who holds a driver's license or who ... relies on another person to
operate the vehicle". A single adult is one person, so at most one vehicle,
whatever counts the caller supplies. -/
def vehicles (d : Debtor) : Nat :=
  match d.holder with
  | .family => d.licensed + d.reliesOnDriver
  | .singleAdult => min 1 (d.licensed + d.reliesOnDriver)

/-- § 42.002(a)(9): the vehicles kept under this paragraph are within `vehicles`. -/
def s002a9 (d : Debtor) (kept : List Item) : Bool :=
  count .motorVehicle kept ≤ vehicles d

/-- § 42.002(a)(10)(A): "two horses, mules, or donkeys and a saddle, blanket,
and bridle for each". **A choice:** two animals in all, and "for each" means
each animal kept, so a saddle is not kept under this paragraph without its
horse. The words also bear "for each of the two allowed" (`s002a10AUpToTwo`),
and a third reading, each animal owned, would need facts the model does not
take; see `tack_readings_can_differ`. -/
def s002a10A (kept : List Item) : Bool :=
  count .equine kept ≤ 2 && count .tack kept ≤ count .equine kept

/-- § 42.002(a)(10)(A) read as two animals and up to two sets of tack,
whether or not the animals are kept. -/
def s002a10AUpToTwo (kept : List Item) : Bool :=
  count .equine kept ≤ 2 && count .tack kept ≤ 2

/-- § 42.002(a)(10)(B): "12 head of cattle" -/
def s002a10B (kept : List Item) : Bool := count .cattle kept ≤ 12

/-- § 42.002(a)(10)(C): "60 head of other types of livestock" -/
def s002a10C (kept : List Item) : Bool := count .otherLivestock kept ≤ 60

/-- § 42.002(a)(10)(D): "120 fowl" -/
def s002a10D (kept : List Item) : Bool := count .fowl kept ≤ 120

/-- A designation fits §§ 42.001(a), (d) and 42.002(a): every item kept is
property that counts, and every limit is met. **A choice:** items are kept
whole, so one item worth more than the limit cannot be kept in part; § 42.003(b)
speaks of "the portion of the property" without saying how a thing is divided. -/
def allowed (d : Debtor) (kept : List Item) : Bool :=
  kept.all designable && s001a d kept && s001d d kept && s002a6 d kept
    && s002a7 kept && s002a9 d kept && s002a10A kept && s002a10B kept && s002a10C kept
    && s002a10D kept

/-- § 42.001(b)(1): current wages, "except for the enforcement of court-ordered
child support payments" -/
def s001b1 (s : Seizure) (i : Item) : Bool := i.kind == .currentWages && !s.forChildSupport

/-- § 42.001(b)(2): prescribed health aids -/
def s001b2 (i : Item) : Bool := i.kind == .healthAid

/-- § 42.001(b)(3): alimony, support or separate maintenance -/
def s001b3 (i : Item) : Bool := i.kind == .support

/-- § 42.001(b)(4): a bible "seized by a creditor other than a lessor of real
property who is exercising" a right to seize after breach or abandonment -/
def s001b4 (s : Seizure) (i : Item) : Bool := i.kind == .bible && !s.lessorAfterBreach

/-- § 42.001(b): "exempt from seizure and ... not included in the aggregate limitations". -/
def s001b (s : Seizure) (i : Item) : Bool := s001b1 s i || s001b2 i || s001b3 i || s001b4 s i

/-- § 42.001(c): "Except as provided by Subsection (b)(4), this section does
not prevent seizure by a secured creditor with ... security in the property".
True when (c) lets the seizure through. **A choice:** "Except as provided by
Subsection (b)(4)" is read to keep (c) from reaching a bible that (b)(4)
protects, and nothing more. -/
def s001c (s : Seizure) (i : Item) : Bool := s.securedInProperty && !s001b4 s i

/-- § 42.005(a): §§ 42.001 and 42.002 "do not apply to a child support lien". -/
def s005a (s : Seizure) : Bool := s.childSupportLien

/-- Do §§ 42.001–42.002 keep item `i` from this seizure? `designated` says the
item is in a designation that `allowed` accepts. **A choice** (see
`designable`): a bible seized by a lessor after breach is protected only if it
is designated and is also § 42.002 property; that is the only way § 42.001(e)
operates here. -/
def protects (s : Seizure) (i : Item) (designated : Bool) : Bool :=
  !s005a s && !s001c s i && (s001b s i || (designated && designable i))

/-! ## 3. Statements and proofs -/

/-- The sections the definitions rely on. -/
def cites : List (Code × String) :=
  [(.PR, "42.001"), (.PR, "42.002"), (.PR, "42.003"), (.PR, "42.005")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- `omega`, after reading `Cents` as the `Nat` it abbreviates. -/
local macro "cents_omega" : tactic => `(tactic| ((try simp only [Cents] at *); omega))

/-- Jewelry and commissions are each capped at $25,000 for a family and $12,500
for a single adult, and the quarter is exact: nothing is lost to rounding. -/
theorem quarter_amounts :
    quarter .family = 25_000_00 ∧ quarter .singleAdult = 12_500_00 ∧
    ∀ h, 4 * quarter h = limit h := by
  refine ⟨by decide, by decide, fun h => ?_⟩
  cases h <;> decide

theorem total_le_of_sublist (f : Item → Nat) {l₁ l₂ : List Item} (h : l₁.Sublist l₂) :
    total f l₁ ≤ total f l₂ := by
  induction h with
  | slnil => exact Nat.le_refl _
  | cons a _ ih => simp only [total]; omega
  | cons_cons a _ ih => simp only [total]; omega

/-- **Within the cap stays within the cap.** Take any items out of a
designation that meets § 42.001(a) and what is left still meets it. -/
theorem within_cap_of_sublist (d : Debtor) {l₁ l₂ : List Item} (h : l₁.Sublist l₂)
    (hc : s001a d l₂ = true) : s001a d l₁ = true := by
  simp only [s001a, decide_eq_true_eq] at *
  exact Nat.le_trans (total_le_of_sublist _ h) hc

/-- The same for every limit at once, with one condition: each saddle left in
must still have its horse (under the reading of `s002a10A`). -/
theorem allowed_of_sublist (d : Debtor) {l₁ l₂ : List Item} (h : l₁.Sublist l₂)
    (ht : count .tack l₁ ≤ count .equine l₁) (ha : allowed d l₂ = true) :
    allowed d l₁ = true := by
  simp only [allowed, s001a, s001d, s002a6, s002a7, s002a9, s002a10A, s002a10B, s002a10C,
    s002a10D, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, and_assoc] at ha ⊢
  obtain ⟨h0, h1, h2, h3, h4, h5, h6, _, h8, h9, h10⟩ := ha
  have le := fun f => total_le_of_sublist f h
  exact ⟨fun x hx => h0 x (h.subset hx), Nat.le_trans (le _) h1, Nat.le_trans (le _) h2,
    Nat.le_trans (le _) h3, Nat.le_trans (le _) h4, Nat.le_trans (le _) h5,
    Nat.le_trans (le _) h6, ht, Nat.le_trans (le _) h8, Nat.le_trans (le _) h9,
    Nat.le_trans (le _) h10⟩

/-- **"A saddle, blanket, and bridle for each" reads two ways.** A family keeps
one saddle and its horse is levied on. If "each" is each animal kept, the
saddle goes too; if it is each of the two allowed, the saddle stays. The
condition in `allowed_of_sublist` is the price of the first reading. -/
theorem tack_readings_can_differ :
    ∃ kept : List Item, s002a10A kept = false ∧ s002a10AUpToTwo kept = true ∧
      s002a10A ({ kind := .equine, fmv := 3_000_00 } :: kept) = true :=
  ⟨[{ kind := .tack, fmv := 800_00 }], by decide⟩

/-- **(b) property never uses up the cap.** Whatever wages, health aids,
support and bibles (lessor-seized or not, § 42.001(b), (e)) are added to a
designation, it fits § 42.001(a) exactly when it did without them. -/
theorem b_items_never_consume_the_cap (d : Debtor) (bs kept : List Item)
    (hb : ∀ i ∈ bs, s001bKind i.kind = true) :
    s001a d (bs ++ kept) = s001a d kept := by
  have : aggregate (bs ++ kept) = aggregate kept := by
    induction bs with
    | nil => rfl
    | cons i l ih =>
      have hi := hb i (List.mem_cons_self ..)
      have hk : inAggregate i.kind = false := by
        cases h : i.kind <;> simp_all [s001bKind, inAggregate, s002a]
      simp only [aggregate, List.cons_append, total, hk] at ih ⊢
      simpa using ih fun j hj => hb j (List.mem_cons_of_mem _ hj)
  simp only [s001a, this]

/-- **§§ 42.001–42.002 do not say which items yield.** A family with $60,000 of
farm implements and $60,000 of tools may keep either but not both, and nothing
ranks them. § 42.003(b) says who chooses (the debtor "may designate the portion
of the property to be levied on", failing which the court) and gives no rule
for the choice. -/
theorem which_item_yields_is_not_fixed :
    ∃ (d : Debtor) (x y : Item),
      allowed d [x, y] = false ∧ allowed d [x] = true ∧ allowed d [y] = true :=
  ⟨aFamily, { kind := .farmRanch, fmv := 60_000_00 },
   { kind := .tradeTools, fmv := 60_000_00 }, by decide⟩

/-- What a single adult may keep, a family with the same drivers may keep. -/
theorem family_may_keep_what_single_may (d : Debtor) (kept : List Item)
    (h : allowed { d with holder := .singleAdult } kept = true) :
    allowed { d with holder := .family } kept = true := by
  simp only [allowed, s001a, s001d, s002a6, s002a9, Bool.and_eq_true, decide_eq_true_eq,
    and_assoc] at h ⊢
  simp only [quarter, limit, vehicles] at h ⊢
  obtain ⟨h0, h1, h2, h3, h4, h5, rest⟩ := h
  exact ⟨h0, by cents_omega, by cents_omega, by cents_omega, h4, by omega, rest⟩

/-- Pooling the liens never gives a larger aggregate than netting item by item. -/
theorem pooled_le_itemwise (l : List Item) : aggregatePooled l ≤ aggregate l := by
  induction l with
  | nil => decide
  | cons i l ih =>
    simp only [aggregatePooled, grossIn, liensIn, aggregate, total, net] at ih ⊢
    cases hk : inAggregate i.kind <;> simp only [Bool.false_eq_true, ↓reduceIte] <;> cents_omega

/-- The two readings agree when no item is encumbered for more than it is worth. -/
theorem lien_readings_agree (l : List Item) (h : ∀ i ∈ l, i.liens ≤ i.fmv) :
    aggregatePooled l = aggregate l := by
  have aux : liensIn l ≤ grossIn l ∧ grossIn l - liensIn l = aggregate l := by
    induction l with
    | nil => decide
    | cons i l ih =>
      have hi := h i (List.mem_cons_self ..)
      have := ih fun j hj => h j (List.mem_cons_of_mem _ hj)
      simp only [grossIn, liensIn, aggregate, total, net] at this ⊢
      cases hk : inAggregate i.kind <;> simp only [Bool.false_eq_true, ↓reduceIte] <;> cents_omega
  exact aux.2

/-- **"Exclusive of the amount of any liens" reads two ways.** A family has a
$10,000 boat used in a trade with $30,000 owing on it, and $115,000 of
unencumbered farm implements. Item by item the aggregate is $115,000, over the
limit; value less liens as a whole is $95,000, within it. -/
theorem lien_readings_can_differ :
    ∃ l : List Item, aggregate l = 115_000_00 ∧ aggregatePooled l = 95_000_00 ∧
      limit .family < aggregate l ∧ aggregatePooled l ≤ limit .family :=
  ⟨[{ kind := .tradeTools, fmv := 10_000_00, liens := 30_000_00 },
    { kind := .farmRanch, fmv := 115_000_00 }], by decide⟩

/-- **(a)(6) does not say how jewelry is measured.** A family's $30,000 ring
with $10,000 owing on it is within the 25 percent net of the lien and over it
at fair market value. -/
theorem jewelry_measure_matters :
    ∃ (d : Debtor) (kept : List Item), s002a6 d kept = true ∧ s002a6Gross d kept = false :=
  ⟨aFamily, [{ kind := .jewelry, fmv := 30_000_00, liens := 10_000_00 }], by decide⟩

/-- **§ 42.001(e) at work (as read in `designable`).** Against a lessor seizing
after breach, with no security in the book and no child support lien, a bible is
kept exactly when it is designated and is also § 42.002 property. -/
theorem lessor_bible_needs_designation (s : Seizure) (i : Item) (designated : Bool)
    (hk : i.kind = .bible) (hl : s.lessorAfterBreach = true)
    (hs : s.securedInProperty = false) (hc : s.childSupportLien = false) :
    protects s i designated = true ↔ designated = true ∧ i.qualifiesUnder002 = true := by
  simp [protects, s005a, s001c, s001b, s001b1, s001b2, s001b3, s001b4, designable,
    inAggregate, s002a, hk, hl, hs, hc]

/-- (c) and (b)(4) together: against a creditor with security in the item,
this section protects nothing but a bible, and a bible only from a creditor who
is not a lessor seizing after breach. -/
theorem secured_creditor_reaches_all_but_the_bible (s : Seizure) (i : Item) (designated : Bool)
    (hs : s.securedInProperty = true) :
    protects s i designated = true ↔
      i.kind = .bible ∧ s.lessorAfterBreach = false ∧ s.childSupportLien = false := by
  cases hk : i.kind <;> cases hl : s.lessorAfterBreach <;> cases hc : s.childSupportLien <;>
    simp [protects, s005a, s001c, s001b, s001b1, s001b2, s001b3, s001b4, hs, hk, hl, hc]

/-- (b)(1) with § 42.005(a): current wages are kept from an unsecured creditor
exactly when the seizure is not for child support. No designation is needed
and the aggregate does not matter. -/
theorem wages_exempt_except_child_support (s : Seizure) (i : Item) (designated : Bool)
    (hk : i.kind = .currentWages) (hs : s.securedInProperty = false) :
    protects s i designated = true ↔
      s.forChildSupport = false ∧ s.childSupportLien = false := by
  cases hf : s.forChildSupport <;> cases hc : s.childSupportLien <;>
    simp [protects, s005a, s001c, s001b, s001b1, s001b2, s001b3, s001b4, designable, inAggregate, s002a,
      hs, hk, hf, hc]

/-! ### Worked cases -/

-- A family may keep exactly $100,000 of home furnishings; one cent more and it may not.
example : allowed aFamily [{ kind := .homeFurnishings, fmv := 100_000_00 }] = true ∧
    allowed aFamily [{ kind := .homeFurnishings, fmv := 100_000_01 }] = false := by decide
-- $130,000 of farm implements with $40,000 owing counts as $90,000.
example : aggregate [{ kind := .farmRanch, fmv := 130_000_00, liens := 40_000_00 }]
    = 90_000_00 := by decide
-- Commissions count: $25,000 of them and $75,000 of tools fill a family's limit to the cent.
example : allowed aFamily [{ kind := .commissions, fmv := 25_000_00 },
      { kind := .tradeTools, fmv := 75_000_00 }] = true ∧
    allowed aFamily [{ kind := .commissions, fmv := 25_000_00 },
      { kind := .tradeTools, fmv := 75_000_01 }] = false := by decide
-- Twelve head of cattle, not thirteen; two firearms, not three.
example : allowed aFamily (List.replicate 12 { kind := .cattle, fmv := 1_500_00 }) = true ∧
    allowed aFamily (List.replicate 13 { kind := .cattle, fmv := 1_500_00 }) = false ∧
    allowed aFamily (List.replicate 3 { kind := .firearm, fmv := 500_00 }) = false := by decide
-- A single adult with no license who relies on no driver keeps no vehicle under (a)(9);
-- a licensed single adult keeps one, never two, whatever counts are supplied.
example : allowed aSingleAdult [{ kind := .motorVehicle, fmv := 8_000_00 }] = false ∧
    allowed { holder := .singleAdult, licensed := 1 }
      [{ kind := .motorVehicle, fmv := 8_000_00 }] = true ∧
    allowed { holder := .singleAdult, licensed := 2 }
      (List.replicate 2 { kind := .motorVehicle, fmv := 8_000_00 }) = false := by decide
-- Two $20,000 pickups used in a trade, one licensed driver: under (a)(4) both are kept
-- (see `Kind`); the (a)(9) count does not reach them.
example : allowed { holder := .family, licensed := 1 }
    (List.replicate 2 { kind := .tradeTools, fmv := 20_000_00 }) = true := by decide
-- § 42.001(e): a family keeps $100,000 of furnishings and also a bible that is a book of
-- its trade; against a lessor the bible is kept only if designated, and a bible that is
-- not § 42.002 property is not kept from the lessor at all.
example :
    allowed aFamily [{ kind := .homeFurnishings, fmv := 100_000_00 },
      { kind := .bible, fmv := 500_00, qualifiesUnder002 := true }] = true ∧
    protects { lessorAfterBreach := true }
      { kind := .bible, fmv := 500_00, qualifiesUnder002 := true } true = true ∧
    protects { lessorAfterBreach := true } { kind := .bible, fmv := 500_00 } true = false ∧
    protects {} { kind := .bible, fmv := 500_00 } false = true := by decide
-- Wages are kept from an ordinary creditor without being designated; not from child support.
example : protects {} { kind := .currentWages, fmv := 4_000_00 } false = true ∧
    protects { forChildSupport := true } { kind := .currentWages, fmv := 4_000_00 } false
      = false := by decide

namespace CaseLaw

/-- `Holder`: the two cases of § 42.001(a) are taken as exclusive. -/
def familyOrSingleExclusive : OpenQuestion where
  sections := [(.PR, "42.001")]
  question := "Are § 42.001(a)(1) (property 'provided for a family') and (a)(2) (property 'owned by \
    a single adult, who is not a member of a family') exclusive, and which limit applies to property \
    that a single adult outside any family owns but provides for a family?"
  assumed := "Exclusive: each debtor is one `Holder`, family or single adult, and `limit` gives \
    that case's $100,000 or $50,000."

/-- `quarter`, and through it `s001d` and `s002a6`. -/
def whichAggregateLimitation : OpenQuestion where
  sections := [(.PR, "42.001"), (.PR, "42.002")]
  question := "In § 42.001(d) and § 42.002(a)(6), is '25 percent of the aggregate limitations \
    prescribed by' § 42.001(a) 25 percent of the one limitation that applies to this debtor?"
  assumed := "Yes: `quarter` is one quarter of the debtor's own `limit` ($25,000 for a family, \
    $12,500 for a single adult)."

/-- `net` and `aggregate`; `lien_readings_can_differ` shows the readings part. -/
def liensItemByItem : OpenQuestion where
  sections := [(.PR, "42.001")]
  question := "Under § 42.001(a)(1)-(2), is 'exclusive of the amount of any liens' applied item by \
    item (a lien larger than its item reduces nothing else) or to the whole (all value less all liens)?"
  assumed := "Item by item (`net`, `aggregate`), not pooled (`aggregatePooled`)."

/-- `s001a`, and so `allowed`. -/
def aggregateIsACap : OpenQuestion where
  sections := [(.PR, "42.001"), (.PR, "42.003")]
  question := "Is the § 42.001(a) aggregate value test a cap on what the debtor keeps, or does \
    property worth more than the limit in aggregate lose the exemption altogether?"
  assumed := "A cap, put to the property designated as kept (`s001a`), as § 42.003(b) suggests."

def aggregateIsACap_ag : AgOpinion aggregateIsACap where
  citation := "Tex. Att'y Gen. Op. No. DM-125 (1992)"
  opinion := 4130056
  words := "a person may exempt from seizure under process personal property from any \
    combination of the twelve categories, so long as the aggregate fair market value of the \
    exempted personal property does not exceed either $60,000, if the property is provided \
    for a family, or $30,000, if the property is owned by a single adult who is not a member \
    of a family ... but only if the aggregate fair market value of all the personal property \
    the debtor chooses to exempt does not exceed the amounts set forth in section"
  holding := "The § 42.001(a) aggregate value test is applied to the property the debtor \
    chooses to exempt, not to everything the debtor owns: the debtor may keep any combination \
    of § 42.002 items so long as the value of the items claimed stays within the limit. So \
    owning more than the limit does not forfeit the exemption; the limit caps what is kept. \
    This is the reading assumed. The Attorney General states it as the premise of the \
    opinion's conflict analysis (the Property Code gives life insurance cash value only a \
    limited exemption, which Insurance Code art. 21.22 overrides) and does not discuss the \
    all-or-nothing reading; Op. No. JM-807 (1987) read the pre-1991 text the same way \
    (listed items 'may be claimed only to the extent that their aggregate fair market value \
    does not exceed' the limit)."
  agrees := true
  currency := "The opinion is also in the collection as opinion 3898492. It construes \
    § 42.001(a) as rewritten by Acts 1991, ch. 175 (S.B. 654), the 'is exempt ... if ... has \
    an aggregate fair market value of not more than' form that is still the text, and that \
    act also gave § 42.003(b) its present words, unchanged since. Later amendments to \
    § 42.001 (1997; 2007, H.B. 167; 2015, H.B. 2706) raised the limits to the present \
    $100,000 and $50,000 and changed (b) through (e), among them the bible provisions; the \
    words of (a) that set the test are, the amounts aside, those the opinion quotes. The \
    opinion's holding on Insurance Code art. 21.22 does not bear on this question. No later court decision departing from this reading was found."

/-- `s001d`. -/
def commissionsNetOfLiens : OpenQuestion where
  sections := [(.PR, "42.001")]
  question := "Is the 25 percent limit on unpaid commissions in § 42.001(d) measured net of liens \
    or before them?"
  assumed := "Net of liens (`s001d` uses `valueOf`, which uses `net`)."

/-- `s002a6`; `jewelry_measure_matters` shows the readings part. -/
def jewelryNetOfLiens : OpenQuestion where
  sections := [(.PR, "42.002")]
  question := "Is the 25 percent limit on jewelry in § 42.002(a)(6) measured net of liens or at \
    fair market value?"
  assumed := "Net of liens (`s002a6`), not fair market value (`s002a6Gross`)."

/-- `Kind`, `s002a9` and the trade-pickup worked case. -/
def tradeVehicleOutsideA9 : OpenQuestion where
  sections := [(.PR, "42.002")]
  question := "Is a motor vehicle used in a trade or profession exempt under § 42.002(a)(4) without \
    regard to the one-per-licensed-member count of § 42.002(a)(9)?"
  assumed := "Yes: it is `Kind.tradeTools`, and `s002a9` counts only `Kind.motorVehicle`."

/-- `Kind`, `s002a6`. -/
def heirloomJewelry : OpenQuestion where
  sections := [(.PR, "42.002")]
  question := "Is jewelry that is a family heirloom subject to the 25 percent jewelry limit of \
    § 42.002(a)(6), or exempt without that limit as 'home furnishings, including family heirlooms' \
    under § 42.002(a)(1)?"
  assumed := "Subject to (a)(6): it is `Kind.jewelry`; (a)(1) reaches only heirlooms that are \
    home furnishings."

/-- `s002a10A`, `allowed_of_sublist`; `tack_readings_can_differ` shows the readings part. -/
def tackForEachAnimalKept : OpenQuestion where
  sections := [(.PR, "42.002")]
  question := "In § 42.002(a)(10)(A), does 'a saddle, blanket, and bridle for each' mean one set for \
    each horse, mule or donkey kept, or one for each of the two allowed whether or not kept?"
  assumed := "Each animal kept (`s002a10A`), not up to two in any case (`s002a10AUpToTwo`)."

/-- `allowed`. -/
def itemsKeptWhole : OpenQuestion where
  sections := [(.PR, "42.001"), (.PR, "42.003")]
  question := "When a single item is worth more than the room left under the § 42.001(a) limit, may \
    the debtor keep an exempt part of its value (§ 42.003(b) 'the portion of the property')?"
  assumed := "No: items are kept whole, and `allowed` rejects a designation whose items exceed the cap."

/-- `designable`, `protects`, `lessor_bible_needs_designation`. -/
def lessorSeizedBible : OpenQuestion where
  sections := [(.PR, "42.001")]
  question := "Does § 42.001(e) ('may not be included in the aggregate limitations') exempt a bible \
    seized by a lessor after breach or abandonment, or only keep it out of the aggregate when it is \
    otherwise exempt under § 42.001(a) as § 42.002 property?"
  assumed := "Only the latter: such a bible is protected only if it is § 42.002 property \
    (`Item.qualifiesUnder002`) and designated (`designable`, `protects`), and then does not count."

/-- `s001c`, `protects`, `secured_creditor_reaches_all_but_the_bible`. -/
def securedCreditorExceptB4 : OpenQuestion where
  sections := [(.PR, "42.001")]
  question := "Does 'Except as provided by Subsection (b)(4)' in § 42.001(c) do anything more than \
    keep a secured creditor from seizing a bible that (b)(4) protects?"
  assumed := "No: `s001c` lets a secured creditor through for every item except a bible that \
    `s001b4` protects."

theorem familyOrSingleExclusive_settled : Settled familyOrSingleExclusive := sorry

def whichAggregateLimitation_statute : StatuteAnswer whichAggregateLimitation where
  citation := "Tex. Prop. Code § 42.002(a)(6); § 42.001(a), (d)"
  code := .PR
  sect := "42.002"
  words := "jewelry not to exceed 25 percent of the aggregate limitations prescribed by Section \
    42.001(a)"
  holding := "§ 42.001(a) prescribes a $100,000 limitation for family property and a $50,000 one for a \
    single adult outside a family. The plural names those alternatives, and only the one \
    prescribed for the debtor's property applies, so the 25 percent is of that figure. (d) \
    uses the same phrase."
  changed := false

theorem liensItemByItem_settled : Settled liensItemByItem := sorry

def aggregateIsACap_statute : StatuteAnswer aggregateIsACap where
  citation := "Tex. Prop. Code § 42.003(b); § 42.001(a)"
  code := .PR
  sect := "42.003"
  words := "If the aggregate value of a debtor's personal property exceeds the amount exempt from \
    seizure under Section 42.001(a), the debtor may designate the portion of the property to \
    be levied on."
  holding := "When the aggregate exceeds the limit, there is still an 'amount exempt' and only a \
    designated 'portion' is levied on. So the § 42.001(a) figure is a cap, and exceeding it \
    does not forfeit the whole exemption."
  changed := false

theorem commissionsNetOfLiens_settled : Settled commissionsNetOfLiens := sorry
theorem jewelryNetOfLiens_settled : Settled jewelryNetOfLiens := sorry
theorem tradeVehicleOutsideA9_settled : Settled tradeVehicleOutsideA9 := sorry
theorem heirloomJewelry_settled : Settled heirloomJewelry := sorry
theorem tackForEachAnimalKept_settled : Settled tackForEachAnimalKept := sorry
theorem itemsKeptWhole_settled : Settled itemsKeptWhole := sorry
theorem lessorSeizedBible_settled : Settled lessorSeizedBible := sorry
theorem securedCreditorExceptB4_settled : Settled securedCreditorExceptB4 := sorry

end CaseLaw

end TxLaw.Rules.PR.PersonalPropertyExemption
