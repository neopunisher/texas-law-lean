import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure art. 56B.106: limits on crime victims' compensation

Written from the official text as downloaded (current through Acts 2025, 89th
Leg., ch. 503 (S.B. 1804)), with the definitions of art. 56B.003 that the
article leans on.

**Modelled:**
* (a), the $50,000 aggregate for all awards to a victim and every other
  claimant because of that victim's injury or death;
* (b), up to $75,000 more for extraordinary pecuniary loss when the injury is
  catastrophic and results in total and permanent disability;
* (c) and (c-1), who may be paid relocation and housing rental expenses;
* (c-2), the two-household limit for one application, with every claimant of a
  chosen household paid (**a choice**, `household_readings_differ`);
* (c-3), $5,000 per victim or claimant for relocation and rent;
* (c-4), $3,000 for tattoo removal for a trafficking victim;
* (d), $3,333 of bereavement lost wages per family or household member.

**How the separately capped items relate to (a):** (a) caps "awards payable
to a victim and any other claimant sustaining pecuniary loss", "Except as
otherwise provided by this article". Art. 56B.003(10)(H), (I) and (K) make
relocation and rent, bereavement leave and tattoo removal pecuniary loss, and
only (b) says "In addition to an award payable under Subsection (a)"; (c-3),
(c-4) and (d) only cap. So by its terms (a) covers those items, and `award`
counts them toward the $50,000. `awardIfAdditional` is a counterfactual kept
only for contrast; the text gives it no basis.

**Stated as theorems:** under art. 56B.106 the ceiling is $125,000 and it is
reached (`award_le_ceiling`, `ceiling_is_reached`); a claimant already at the
$50,000 gets nothing more for relocation, tattoo removal or bereavement
(`capped_items_add_nothing_at_a`), whereas the counterfactual would have no
ceiling at all (`additional_reading_has_no_ceiling`); (c-3) is per person, so
one application can pay $10,000 in relocation without any extraordinary-need
finding (`relocation_can_reach_10000`), no more where no claimant shares the
victim's household and each claimant household holds one claimant
(`relocation_le_10000`), and can be more otherwise (`household_readings_differ`); a
living victim's application pays at most one claimant household
(`living_victim_one_claimant_household`); the award is monotone in loss.

**Not modelled:** whether a person is a victim or claimant at all, or what is
pecuniary loss (art. 56B.003; the caller supplies `isClaimant`); which losses
a claimant should place under (a) and which under (b) (the caller allocates
them, see `award`); rules the attorney general adopts under (e); art. 56B.263
(peace officer annual payments, to which these limits do not apply); art.
56B.109 (a $500,000 lump sum to a claimant for certain deaths of members of the
Texas military forces, which "may not be construed to limit" other
compensation); collateral sources and reductions elsewhere in Chapter 56B; more
than one application for the same conduct.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.CrimeVictimCompensationLimits

/-! ## 1. Types -/

/-- Facts about the victim whose injury or death the claims arise from. -/
structure Victim where
  /-- A victim of stalking. (c) -/
  stalking : Bool := false
  /-- A victim of family violence. (c) -/
  familyViolence : Bool := false
  /-- A victim of trafficking of persons (art. 56B.003(13)). (c), (c-4) -/
  trafficking : Bool := false
  /-- A victim of sexual assault "assaulted in the victim's place of residence". (c) -/
  sexualAssaultAtResidence : Bool := false
  /-- "A child who is a victim of a murder attempt in the child's place of residence". (c) -/
  childMurderAttemptAtResidence : Bool := false
  /-- Relocation or rent is "necessary to protect the health or safety of the
  victim". Matters only to a victim not described by (c). (c-1) -/
  relocationNecessary : Bool := false
  /-- "The personal injury to a victim is catastrophic". (b) -/
  catastrophic : Bool := false
  /-- The injury "results in a total and permanent disability to the victim". (b) -/
  totalPermanentDisability : Bool := false
  /-- The victim is deceased. (c-2)(2), (d) -/
  deceased : Bool := false
  /-- The tattoo was received "as a result of force, fraud, or coercion related
  to the applicable offense". (c-4) -/
  tattooFromCoercion : Bool := false
  deriving DecidableEq, Repr

/-- Who, other than the victim, may be paid relocation or rent under (c-1). -/
inductive Relation where
  /-- "a dependent of any victim" -/
  | dependent
  /-- "a family member of any victim if that family member has previously
  resided with the victim for a period of not less than two years" -/
  | familyMember (residedTwoYears : Bool)
  /-- "a household member of any victim" -/
  | householdMember
  deriving DecidableEq, Repr

/-- One person, other than the victim, asking for relocation or rent. (c-1), (c-3) -/
structure Claimant where
  /-- How the person is related to the victim. (c-1) -/
  relation : Relation
  /-- The person is a "claimant" under art. 56B.003(2). -/
  isClaimant : Bool := false
  /-- The expenses are "necessary to protect the health or safety" of the person. (c-1) -/
  necessary : Bool := false
  /-- Relocation and housing rental expenses claimed, in cents. (c-3) -/
  amount : Nat := 0
  deriving DecidableEq, Repr

/-- One claimant's household asking for relocation or rent. (c-1), (c-2), (c-3)
The first four fields describe one of its claimants and `others` the rest. -/
structure ClaimantHousehold where
  /-- How the claimant is related to the victim. (c-1) -/
  relation : Relation
  /-- The person is a "claimant" under art. 56B.003(2), for example a family or
  household member who "requires psychiatric care or counseling" ((2)(D)(i)).
  Art. 56B.154: payments go "only to an individual who is a claimant or a
  victim". (c-2), (c-3) -/
  isClaimant : Bool := false
  /-- The expenses are "necessary to protect the health or safety" of the claimant. (c-1) -/
  necessary : Bool := false
  /-- Relocation and housing rental expenses claimed, in cents. (c-3) -/
  amount : Nat := 0
  /-- Further people of the same household asking for relocation or rent. (c-2), (c-3) -/
  others : List Claimant := []
  deriving DecidableEq, Repr

/-- Everyone in the household who is asking. -/
def ClaimantHousehold.members (h : ClaimantHousehold) : List Claimant :=
  { relation := h.relation, isClaimant := h.isClaimant, necessary := h.necessary,
    amount := h.amount } :: h.others

/-- The losses claimed on one application, in cents. -/
structure Losses where
  /-- Pecuniary loss under (a) that no other subsection caps. (a) -/
  ordinary : Nat := 0
  /-- Extraordinary pecuniary loss of the kinds listed in (b)(1)–(7) and lost wages. (b) -/
  extraordinary : Nat := 0
  /-- The victim's own relocation and housing rental expenses. (c), (c-1), (c-3) -/
  victimRelocation : Nat := 0
  /-- Claimant households asking for relocation or rent, in the order the
  attorney general would choose among them. (c-1), (c-2) -/
  claimantRelocation : List ClaimantHousehold := []
  /-- The attorney general "determines that there is an extraordinary health or
  safety need for compensation to be made to more than two households". (c-2) -/
  extraordinaryNeed : Bool := false
  /-- Cost of removing the tattoo. (c-4) -/
  tattoo : Nat := 0
  /-- Bereavement lost wages, one entry per family or household member. (d) -/
  bereavement : List Nat := []
  /-- Claimants of the victim's own household asking for relocation or rent.
  Under (c-2)(1) they are paid with the victim's household and take no claimant
  household's place. (c-2)(2), "two claimants, if the victim is deceased", has no
  victim's household: when that pays a deceased victim's application more,
  `relocationPaid` takes it and pays these claimants, and the victim's own
  relocation, nothing. They are never counted as one of its two claimant
  households. -/
  victimHouseholdClaimants : List Claimant := []
  deriving DecidableEq, Repr

/-- Sum of a list of amounts. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-! ## 2. The text, clause by clause -/

/-- (a): awards "may not exceed $50,000 in the aggregate". -/
def a (sum : Nat) : Nat := min sum 50_000_00

/-- (b), condition: "the personal injury to a victim is catastrophic and results
in a total and permanent disability to the victim". -/
def bMet (v : Victim) : Bool := v.catastrophic && v.totalPermanentDisability

/-- (b): "In addition to an award payable under Subsection (a), the attorney
general may award not more than $75,000 for extraordinary pecuniary loss".
**A choice:** `extraordinary` is what the caller seeks under (b); it is paid
only through (b), so nothing of it is paid when (b)'s condition fails and
nothing above $75,000 is carried into (a). Many (b) items (lost wages, long-term
medical expenses) are also pecuniary loss under art. 56B.003(10)(A) and (B),
which (a) pays; callers should enter amounts (a) can pay in `ordinary`. -/
def b (v : Victim) (extraordinary : Nat) : Nat :=
  if bMet v then min extraordinary 75_000_00 else 0

/-- (c): "A victim of stalking, family violence, or trafficking of persons, a
victim of sexual assault who is assaulted in the victim's place of residence,
or a child who is a victim of a murder attempt in the child's place of
residence may receive compensation" for relocation and rent. No necessity test. -/
def c (v : Victim) : Bool :=
  v.stalking || v.familyViolence || v.trafficking || v.sexualAssaultAtResidence
    || v.childMurderAttemptAtResidence

/-- (c-1), for the victim: "A victim other than a victim described by
Subsection (c)", "if the expenses are necessary to protect the health or safety". -/
def c1Victim (v : Victim) : Bool := !c v && v.relocationNecessary

/-- (c-1), for others: a dependent, a family member who resided with the victim
"not less than two years", or a household member, if the expenses are necessary. -/
def c1Other (h : Claimant) : Bool :=
  h.necessary && match h.relation with
    | .familyMember resided => resided
    | .dependent | .householdMember => true

/-- (c-2): "Unless the attorney general determines that there is an
extraordinary health or safety need", households "of no more than (1) one victim
and one claimant; or (2) two claimants, if the victim is deceased". -/
def c2 (victimHouseholds claimantHouseholds : Nat) (deceased extraordinaryNeed : Bool) : Bool :=
  extraordinaryNeed
    || (victimHouseholds ≤ 1 && claimantHouseholds ≤ 1)
    || (deceased && victimHouseholds == 0 && claimantHouseholds ≤ 2)

/-- (c-3): "A victim or claimant may not receive more than $5,000 in the
aggregate for relocation expenses and housing rental expenses". The cap is on
each victim or claimant, not on the application. -/
def c3 (amount : Nat) : Nat := min amount 5_000_00

/-- (c-4): "A victim of trafficking of persons may receive compensation in an
amount not to exceed $3,000 for the removal of a tattoo" received through
"force, fraud, or coercion related to the applicable offense". -/
def c4 (v : Victim) (amount : Nat) : Nat :=
  if v.trafficking && v.tattooFromCoercion then min amount 3_000_00 else 0

/-- (d): "A family member or household member of a deceased victim may not
receive more than $3,333 in lost wages as a result of bereavement leave".
Bereavement leave is pecuniary loss only "for a family member or household
member of a deceased victim" (art. 56B.003(10)(I)), so nothing is paid if the
victim is alive. -/
def d (deceased : Bool) (amount : Nat) : Nat :=
  if deceased then min amount 3_333_00 else 0

/-- The victim's relocation and rent, if (c) or (c-1) reaches the victim, capped by (c-3). -/
def victimRelocationPaid (v : Victim) (l : Losses) : Nat :=
  if c v || c1Victim v then c3 l.victimRelocation else 0

/-- A person who may be paid: reached by (c-1), and a claimant.
**A choice:** (c-1) names some people art. 56B.003(2) does not make claimants
(for example a dependent of a living victim who needs no counseling). Art.
56B.154 says the attorney general "may make payments only to an individual who
is a claimant or a victim or to a provider on the individual's behalf", so this
file pays such a person nothing in their own right; it reads the specific payee
rule as controlling (c-1)'s general "may receive compensation". -/
def paidClaimant (h : Claimant) : Bool := h.isClaimant && c1Other h

/-- What the payable people among `ms` receive, (c-3) capping each one. -/
def membersPaid (ms : List Claimant) : Nat :=
  total (((ms.filter paidClaimant).map (·.amount)).map c3)

/-- A claimant household that takes a place under (c-2): someone in it may be paid. -/
def householdQualifies (h : ClaimantHousehold) : Bool := h.members.any paidClaimant

/-- One claimant household's relocation and rent.
**A choice:** every payable person in a household (c-2) lets in is paid, each up
to $5,000. (c-2) limits the "households" paid ("to the households of no more
than ... one victim and one claimant"); it is (c-3) that limits what a person
receives ("A victim or claimant may not receive more than $5,000"). The rival
reading pays each household for one person only (`household_readings_differ`,
`CaseLaw.claimantsPerHousehold`). -/
def householdPaid (h : ClaimantHousehold) : Nat := membersPaid h.members

/-- Each payable claimant household's relocation and rent. -/
def claimantAmounts (l : Losses) : List Nat :=
  (l.claimantRelocation.filter householdQualifies).map householdPaid

/-- Relocation and rent paid on one application under (c)–(c-3).
**A choice:** when more claimant households qualify than (c-2) allows, the
attorney general chooses; this takes them in list order, and for a deceased
victim takes whichever of (c-2)(1) and (c-2)(2) pays more. The victim's
household is the victim's own payment with that of the claimants living in it. -/
def relocationPaid (v : Victim) (l : Losses) : Nat :=
  let vp := victimRelocationPaid v l + membersPaid l.victimHouseholdClaimants
  let cs := claimantAmounts l
  if l.extraordinaryNeed then vp + total cs
  else if v.deceased then max (vp + total (cs.take 1)) (total (cs.take 2))
  else vp + total (cs.take 1)

/-- The items (c-3), (c-4) and (d) cap separately. -/
def separatelyCapped (v : Victim) (l : Losses) : Nat :=
  relocationPaid v l + c4 v l.tattoo + total (l.bereavement.map (d v.deceased))

/-- The most that can be awarded on the losses claimed. The items capped by
(c-3), (c-4) and (d) count toward the $50,000 of (a): (a) applies "Except as
otherwise provided by this article", and only (b) provides otherwise ("In
addition to an award payable under Subsection (a)"); (c-3), (c-4) and (d) only
cap, and art. 56B.003(10)(H), (I) and (K) make relocation, bereavement leave and
tattoo removal "pecuniary loss", the subject of (a). -/
def award (v : Victim) (l : Losses) : Nat :=
  a (l.ordinary + separatelyCapped v l) + b v l.extraordinary

/-- A counterfactual, for contrast only: the items capped by (c-3), (c-4) and
(d) paid on top of (a). Nothing in the text supports it (see `award`). -/
def awardIfAdditional (v : Victim) (l : Losses) : Nat :=
  a l.ordinary + separatelyCapped v l + b v l.extraordinary

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "56B.106"), (.CR, "56B.003"), (.CR, "56B.154"), (.CR, "56B.263"), (.CR, "56B.109")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- A list capped item by item at $5,000 sums, over its first `k` items, to at most `k` × $5,000. -/
theorem total_take_c3 : ∀ (l : List Nat) (k : Nat), total ((l.map c3).take k) ≤ k * 5_000_00
  | [], k => by simp [total]
  | _ :: _, 0 => by simp [total]
  | x :: xs, k + 1 => by
      have ih := total_take_c3 xs k
      have hx : min x 5_000_00 ≤ 5_000_00 := Nat.min_le_right _ _
      simp only [List.map_cons, List.take_succ_cons, total, c3] at *
      rw [Nat.succ_mul]
      omega

/-- `n` equal entries, each mapped through `f`, total `n * f x`. -/
theorem total_map_replicate (f : Nat → Nat) (x : Nat) :
    ∀ n : Nat, total ((List.replicate n x).map f) = n * f x
  | 0 => by simp [total]
  | n + 1 => by
      simp only [List.replicate_succ, List.map_cons, total, total_map_replicate f x n,
        Nat.succ_mul]
      omega

/-- **Under art. 56B.106 the ceiling is $125,000**: $50,000 under (a) and
$75,000 under (b), however many households relocate, family members grieve or
other capped items are claimed. Without (b) it is $50,000. (Payments outside
this article, such as art. 56B.263 and art. 56B.109, are not counted.) -/
theorem award_le_ceiling (v : Victim) (l : Losses) :
    award v l ≤ 125_000_00 ∧ (bMet v = false → award v l ≤ 50_000_00) := by
  simp only [award, a, b]
  constructor
  · split <;> omega
  · intro h; simp [h]; omega

/-- The ceiling is reached: a catastrophically and permanently disabled victim
with large losses is awarded exactly $125,000. -/
theorem ceiling_is_reached :
    award { catastrophic := true, totalPermanentDisability := true }
      { ordinary := 60_000_00, extraordinary := 90_000_00 } = 125_000_00 := by
  simp [award, a, b, bMet, separatelyCapped, relocationPaid, victimRelocationPaid, c,
    c1Victim, claimantAmounts, membersPaid, c4, total]

/-- **What counting the capped items inside (a) costs a claimant.** Once
ordinary loss reaches $50,000, relocation, tattoo removal and bereavement wages
add nothing unless (b) applies: (a)'s aggregate absorbs them. -/
theorem capped_items_add_nothing_at_a (v : Victim) (l : Losses)
    (h : 50_000_00 ≤ l.ordinary) (hb : bMet v = false) : award v l = 50_000_00 := by
  simp only [award, a, b, hb, Bool.false_eq_true, ↓reduceIte]
  omega

-- For example, a family violence victim with $50,000 of other loss and $5,000 of
-- relocation is awarded $50,000; the counterfactual would pay $55,000.
example :
    award { familyViolence := true } { ordinary := 50_000_00, victimRelocation := 5_000_00 }
      = 50_000_00 ∧
    awardIfAdditional { familyViolence := true }
      { ordinary := 50_000_00, victimRelocation := 5_000_00 } = 55_000_00 := by
  simp [award, awardIfAdditional, a, b, bMet, separatelyCapped, relocationPaid,
    victimRelocationPaid, c, c1Victim, claimantAmounts, membersPaid, c3, c4, total]

/-- Why the counterfactual cannot be the law's reading: it would leave no
aggregate ceiling at all, since (d) caps bereavement wages per family or
household member and nothing caps how many there are. -/
theorem additional_reading_has_no_ceiling (N : Nat) :
    ∃ (v : Victim) (l : Losses), N ≤ awardIfAdditional v l := by
  refine ⟨{ deceased := true }, { bereavement := List.replicate N 3_333_00 }, ?_⟩
  have h : total ((List.replicate N 3_333_00).map (d true)) = N * 3_333_00 := by
    rw [total_map_replicate]; rfl
  show N ≤ a 0 + (relocationPaid { deceased := true } { bereavement := List.replicate N 3_333_00 }
    + c4 { deceased := true } 0 + total ((List.replicate N 3_333_00).map (d true)))
    + b { deceased := true } 0
  omega

/-- **(c-2) household limit**, without an extraordinary-need finding: at most
two households, and never more than one claimant's while the victim lives. -/
theorem c2_two_households (vh ch : Nat) (deceased : Bool) (h : c2 vh ch deceased false = true) :
    vh + ch ≤ 2 ∧ (deceased = false → ch ≤ 1) := by
  simp [c2] at h
  constructor
  · omega
  · intro hd; subst hd; simp at h; omega

/-- (c-2)(2) is the only way to two claimant households, and it shuts out the victim's. -/
example : c2 0 2 true false = true ∧ c2 0 2 false false = false ∧ c2 1 2 true false = false := by
  decide

/-- With one claimant to a household, each household's payment is that person's,
capped by (c-3). -/
theorem claimantAmounts_single (l : Losses) (hs : ∀ h ∈ l.claimantRelocation, h.others = []) :
    claimantAmounts l
      = ((l.claimantRelocation.filter householdQualifies).map (·.amount)).map c3 := by
  rw [claimantAmounts, List.map_map]
  apply List.map_congr_left
  intro h hm
  obtain ⟨hl, hq⟩ := List.mem_filter.mp hm
  have ho := hs h hl
  simp only [householdQualifies, ClaimantHousehold.members, ho, List.any_cons, List.any_nil,
    Bool.or_false] at hq
  simp [householdPaid, membersPaid, ClaimantHousehold.members, ho, hq, total]

/-- **Relocation is at most $10,000** without an extraordinary-need finding when
no claimant shares the victim's household and each claimant household holds one
claimant: two households under (c-2), $5,000 each under (c-3). Without those two
conditions it can be more (`household_readings_differ`). -/
theorem relocation_le_10000 (v : Victim) (l : Losses) (h : l.extraordinaryNeed = false)
    (hvh : l.victimHouseholdClaimants = []) (hs : ∀ h ∈ l.claimantRelocation, h.others = []) :
    relocationPaid v l ≤ 10_000_00 := by
  have h0 : membersPaid l.victimHouseholdClaimants = 0 := by rw [hvh]; rfl
  have hv : victimRelocationPaid v l ≤ 5_000_00 := by
    unfold victimRelocationPaid c3; split
    · exact Nat.min_le_right _ _
    · exact Nat.zero_le _
  have h1 := total_take_c3 ((l.claimantRelocation.filter householdQualifies).map (·.amount)) 1
  have h2 := total_take_c3 ((l.claimantRelocation.filter householdQualifies).map (·.amount)) 2
  simp only [relocationPaid, claimantAmounts_single l hs, h, h0, Nat.add_zero, Bool.false_eq_true,
    ↓reduceIte] at *
  split
  · simp only [Nat.max_def]; split <;> omega
  · omega

/-- **(c-3) is per person, not per application.** A family violence victim and
one household member who is a claimant (say, one who "requires psychiatric care
or counseling", art. 56B.003(2)(D)(i)) each relocate for $5,000: $10,000 on one
application, no extraordinary-need finding required. -/
theorem relocation_can_reach_10000 :
    relocationPaid { familyViolence := true }
      { victimRelocation := 6_000_00,
        claimantRelocation := [{ relation := .householdMember, isClaimant := true,
                                 necessary := true, amount := 7_000_00 }] } = 10_000_00 := by
  simp [relocationPaid, victimRelocationPaid, c, c1Victim, claimantAmounts, householdQualifies,
    householdPaid, membersPaid, ClaimantHousehold.members, paidClaimant, c1Other, c3, total]

/-- **(c-2) counts households, (c-3) caps people.** A living family violence
victim, and another household holding two claimants, $5,000 of relocation each:
$15,000 as read here, $10,000 if a household is paid for one person only. The
same $15,000 where one of the two claimants lives in the victim's household and
the other elsewhere. -/
theorem household_readings_differ :
    let v : Victim := { familyViolence := true }
    let kin : Claimant := { relation := .familyMember true, isClaimant := true, necessary := true,
                            amount := 5_000_00 }
    let home : ClaimantHousehold := { relation := .familyMember true, isClaimant := true,
                                      necessary := true, amount := 5_000_00 }
    relocationPaid v { victimRelocation := 5_000_00,
                       claimantRelocation := [{ home with others := [kin] }] } = 15_000_00
    ∧ relocationPaid v { victimRelocation := 5_000_00, claimantRelocation := [home] } = 10_000_00
    ∧ relocationPaid v { victimRelocation := 5_000_00, victimHouseholdClaimants := [kin],
                         claimantRelocation := [home] } = 15_000_00 := by
  decide

-- A household is let in by any payable person in it, and pays no one else: a first
-- person who is not a claimant gets nothing, the second still gets $4,000.
#guard relocationPaid {}
  { claimantRelocation := [{ relation := .householdMember, necessary := true, amount := 3_000_00,
                             others := [{ relation := .dependent, isClaimant := true,
                                          necessary := true, amount := 4_000_00 }] }] }
  = 4_000_00

-- The same household member who is not a claimant is paid nothing (art. 56B.154).
example :
    relocationPaid { familyViolence := true }
      { victimRelocation := 6_000_00,
        claimantRelocation := [{ relation := .householdMember, necessary := true,
                                 amount := 7_000_00 }] } = 5_000_00 := by
  simp [relocationPaid, victimRelocationPaid, c, c1Victim, claimantAmounts, householdQualifies,
    membersPaid, ClaimantHousehold.members, paidClaimant, c1Other, c3, total]

/-- While the victim lives, a second eligible claimant household adds nothing
unless the attorney general finds an extraordinary need. -/
theorem living_victim_one_claimant_household (v : Victim) (l : Losses) (h₁ h₂ : ClaimantHousehold)
    (hd : v.deceased = false) (hn : l.extraordinaryNeed = false)
    (e₁ : householdQualifies h₁ = true) (e₂ : householdQualifies h₂ = true) :
    relocationPaid v { l with claimantRelocation := [h₁, h₂] }
      = relocationPaid v { l with claimantRelocation := [h₁] } := by
  simp [relocationPaid, claimantAmounts, hd, hn, e₁, e₂, List.filter, victimRelocationPaid]

/-- With the finding, the same second household is paid. -/
example :
    relocationPaid { familyViolence := true }
      { extraordinaryNeed := true,
        claimantRelocation := [{ relation := .dependent, isClaimant := true, necessary := true,
                                 amount := 4_000_00 },
                               { relation := .householdMember, isClaimant := true,
                                 necessary := true, amount := 4_000_00 }] } = 8_000_00 := by
  simp [relocationPaid, victimRelocationPaid, c, c1Victim, claimantAmounts, householdQualifies,
    householdPaid, membersPaid, ClaimantHousehold.members, paidClaimant, c1Other, c3, total]

-- A stalking victim whose move is also necessary is reached through (c), not
-- (c-1): (c-1) speaks of "a victim other than a victim described by Subsection (c)".
example :
    c { stalking := true, relocationNecessary := true } = true ∧
    c1Victim { stalking := true, relocationNecessary := true } = false := by decide

/-- (c) is wider for its victims: a stalking victim is reached without showing
necessity; a victim of another offense is not. -/
theorem c_needs_no_necessity :
    (c { stalking := true } || c1Victim { stalking := true }) = true ∧
    (c {} || c1Victim {}) = false := by decide

/-- A family member who lived with the victim for less than two years is not
reached by (c-1), however necessary the move; a household member is. -/
example :
    c1Other { relation := .familyMember false, necessary := true } = false ∧
    c1Other { relation := .householdMember, necessary := true } = true := by decide

/-- More ordinary loss never means a smaller award. -/
theorem award_monotone_ordinary (v : Victim) (l : Losses) (x : Nat) (h : l.ordinary ≤ x) :
    award v l ≤ award v { l with ordinary := x } := by
  have hs : separatelyCapped v { l with ordinary := x } = separatelyCapped v l := rfl
  simp only [award, a, hs]
  omega

/-- More extraordinary loss never means a smaller award. -/
theorem award_monotone_extraordinary (v : Victim) (l : Losses) (x : Nat)
    (h : l.extraordinary ≤ x) : award v l ≤ award v { l with extraordinary := x } := by
  have hs : separatelyCapped v { l with extraordinary := x } = separatelyCapped v l := rfl
  simp only [award, b, hs]
  cases bMet v <;> simp <;> omega

/-! ### Worked cases -/

-- A trafficking victim's $4,500 tattoo removal: $3,000 under (c-4).
example : award { trafficking := true, tattooFromCoercion := true } { tattoo := 4_500_00 }
    = 3_000_00 := by
  simp [award, a, b, bMet, separatelyCapped, relocationPaid, victimRelocationPaid, c,
    c1Victim, claimantAmounts, membersPaid, c3, c4, total]

-- Without force, fraud or coercion, (c-4) pays nothing.
example : award { trafficking := true } { tattoo := 4_500_00 } = 0 := by
  simp [award, a, b, bMet, separatelyCapped, relocationPaid, victimRelocationPaid, c,
    c1Victim, claimantAmounts, membersPaid, c3, c4, total]

-- Sixteen bereaved family members, $4,000 each: (d) cuts each to $3,333
-- ($53,328 in all), and (a) cuts the total to $50,000.
example : award { deceased := true } { bereavement := List.replicate 16 4_000_00 } = 50_000_00 := by
  simp [award, a, b, bMet, separatelyCapped, relocationPaid, victimRelocationPaid, c,
    c1Victim, claimantAmounts, membersPaid, c4, d, total, List.replicate]

-- A deceased victim: two claimant households, $5,000 each, under (c-2)(2).
example :
    relocationPaid { deceased := true }
      { claimantRelocation := [{ relation := .dependent, isClaimant := true, necessary := true,
                                 amount := 9_000_00 },
                               { relation := .familyMember true, isClaimant := true,
                                 necessary := true, amount := 5_000_00 }] } = 10_000_00 := by
  simp [relocationPaid, victimRelocationPaid, c, c1Victim, claimantAmounts, householdQualifies,
    householdPaid, membersPaid, ClaimantHousehold.members, paidClaimant, c1Other, c3, total]

namespace CaseLaw

/-- `paidClaimant`, `claimantAmounts`, `relocationPaid`, `award` depend on this. -/
def nonClaimantC1Payee : OpenQuestion where
  sections := [(.CR, "56B.106"), (.CR, "56B.154"), (.CR, "56B.003")]
  question := "Art. 56B.106(c-1) says a dependent, a two-year co-resident family member or a \
    household member of any victim 'may receive compensation' for relocation and rent; art. \
    56B.154 allows payment only to a claimant or a victim. May a person (c-1) names who is not a \
    claimant under art. 56B.003(2) be paid relocation or rent in their own right?"
  assumed := "No: only persons with `isClaimant && c1Other` are paid (`paidClaimant`); the \
    specific payee rule of art. 56B.154 is read as controlling (c-1)'s general grant."

/-- `relocationPaid` (the deceased-victim branch) depends on this. -/
def deceasedVictimC2Options : OpenQuestion where
  sections := [(.CR, "56B.106")]
  question := "When the victim is deceased, does art. 56B.106(c-2)(1) ('one victim and one \
    claimant') remain available alongside (c-2)(2) ('two claimants, if the victim is deceased'), \
    or is (c-2)(2) the only limit for a deceased victim?"
  assumed := "Both remain available, and `relocationPaid` uses whichever of (c-2)(1) and \
    (c-2)(2) pays more."

/-- `b` and `award` depend on this. -/
def extraordinaryExcessUnderA : OpenQuestion where
  sections := [(.CR, "56B.106"), (.CR, "56B.003")]
  question := "When extraordinary pecuniary loss sought under art. 56B.106(b) exceeds $75,000, or \
    (b)'s catastrophic-injury condition fails, may the unpaid part still be awarded under (a) to \
    the extent it is also pecuniary loss under art. 56B.003(10)(A) or (B) and (a)'s $50,000 has room?"
  assumed := "No carry-over: `b` pays the `extraordinary` amount only through (b), capped at \
    $75,000 and zero when `bMet` fails, and `award` adds nothing of it to (a); callers place \
    amounts (a) can pay in `ordinary`."

/-- `householdPaid`, `membersPaid`, `relocationPaid` and `award` depend on this
(`household_readings_differ`). -/
def claimantsPerHousehold : OpenQuestion where
  sections := [(.CR, "56B.106")]
  question := "Art. 56B.106(c-2) lets relocation and rent be awarded 'to the households of no more \
    than' one victim and one claimant, and (c-3) caps each 'victim or claimant' at $5,000. Where a \
    chosen household holds more than one claimant (or a claimant lives in the victim's household), \
    may each be paid up to $5,000, or is a household paid for only one person?"
  assumed := "Each is paid up to $5,000: (c-2) counts households and (c-3) caps people \
    (`householdPaid`, `victimHouseholdClaimants`)."

theorem claimantsPerHousehold_settled : Settled claimantsPerHousehold := sorry
theorem nonClaimantC1Payee_settled : Settled nonClaimantC1Payee := sorry
theorem deceasedVictimC2Options_settled : Settled deceasedVictimC2Options := sorry
theorem extraordinaryExcessUnderA_settled : Settled extraordinaryExcessUnderA := sorry

end CaseLaw

end TxLaw.Rules.CR.CrimeVictimCompensationLimits
