import TxLaw.Rules.Core

/-!
# Special District Local Laws Code §§ 3819.105, 3842.159, 3878.214:
# management-district bidding floors, LG § 375.221 and Water Code § 49.273

The same one-sentence section, "COMPETITIVE BIDDING", stands in some twenty
management-district chapters with only the dollar figure changed:

> Section 375.221, Local Government Code, applies to the district only for a
> contract that has a value greater than $X.

$X is $25,000 in § 3819.105 (Baybrook Management District), $50,000 in
§ 3842.159 (NASA Area Management District) and § 3878.214 (Harris County
Improvement District No. 11), and $15,000 in § 3820.105. (§ 3814.105 says
"more than" instead of "greater than"; the meaning is taken to be the same.)
Chapters 3819, 3820 and 3842 apply LG ch. 375 generally (§§ 3819.007, 3820.007,
3842.007); chapter 3878 has no such section, and § 375.221's "district" is a ch. 375
district (LG § 375.003(5)), so in chapter 3878 it is § 3878.214 itself that
makes § 375.221 apply.

LG § 375.221(a) in turn makes "Subchapter I, Chapter 49, Water Code" apply to a
district contract "for construction work, equipment, materials, or machinery",
subject to the waiver rules of (b). In that subchapter, Water Code § 49.273
sets three bands: (f) nothing up to $25,000, (e) written bids from at least
three bidders above $25,000 up to $150,000, (d) advertised sealed bids above
$150,000; (g) forbids subdividing work "to avoid the advertising
requirements"; (i) governs change orders, with a 25 percent aggregate limit;
(j) and (l) excuse some repair and security contracts. § 49.278 lists contracts
to which the subchapter does not apply. All read from the official text as
downloaded (current through 2025).

Modelled: which procedure a contract of a given value needs in a district with
a given floor (`viaFloor`); the change-order aggregate of (i); the anti-
subdivision rule of (g). Money is in cents.

Stated rather than settled:

* Water Code ch. 49 might reach a district on its own force, not only through
  LG § 375.221: each is "a special district created under Section 59, Article
  XVI" (§§ 3819.002, 3842.002, 3878.002), which is a "district" under
  WA § 49.001(a)(1), and § 49.002(a) applies ch. 49 to "all general and special
  law districts" unless in direct conflict. In chapters 3819, 3820 and 3842 the
  text answers this: they apply LG ch. 375 "Except as otherwise provided by this
  chapter", and LG § 375.223 says "This chapter states the required procedures
  necessary for the district to award contracts and supersedes any law or other
  requirement with respect to award of contracts." None of them turns § 375.223
  off (compare § 3829.105(b): "Sections 375.221 and 375.223 ... do not apply"),
  and in a direct conflict WA § 49.002(a) lets the special Act control. So there
  only the route through § 375.221 is left (`requiredIn`,
  `lg375_223_floor_only`). Chapter 3878 has no section applying ch. 375
  generally (§ 3878.101(1) gives the district the powers of a ch. 375 district).
  **A choice:** § 375.223 is not taken to reach it (`lg375_223`). There, if no
  LG § 375.221(b) waiver relieves a contract from own-force ch. 49 (**a
  choice**, see `required`), the floor never changes the answer
  (`own_force_reading_idles_floor`); if instead a § 375.221(b) waiver controls
  over own-force ch. 49 above the floor, the floor does work again
  (`waiver_reading_floor_matters`). This file's main computation, `viaFloor`,
  takes the floor-only reading in chapter 3878 too; that is **a choice**,
  supported by § 49.002(a)'s rule that the special Act controls in a conflict
  and by § 49.273(m), which presupposes that a special-law provision can
  displace § 49.273 (`two_readings_differ`).
* "The aggregate of the change orders that increase the original contract price
  by more than 25 percent" can mean the sum of the increasing change orders or
  the net of all of them (`aggregate_two_readings`).
* (g) speaks only of "advertising requirements"; (f) itself separates
  "advertise" from "seek competitive bids", so on its words (g) does not reach a
  split made to avoid the three-bid rule of (e); a broader anti-evasion reading
  would (`g_does_not_reach_three_bid_split`).
* Whether (g) reaches work split into contracts that each fall at or below the
  district's floor, so that LG § 375.221 applies to none of the contracts
  actually let, the text does not say (`g_below_floor_silent`).

Not modelled: what is "construction work, equipment, materials, or machinery"
(one flag); bid documents, notice publication and timing in (a), (d); the bid
deposit of § 49.271(c); substituted items (h); reverse auctions (k); the
special-law election of (m) (cited in the docstrings only); electronic bids (§ 49.2731); emergencies under
§ 49.274; the individual grounds of § 49.278(a) other than (a)(4) (one flag);
the other fifteen-odd districts' sections beyond their floor figure. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.SD.CompetitiveBiddingThresholdTemplate

open TxLaw.Rules

/-! ## 1. Types -/

/-- The least a board must do before letting a contract, lowest first. -/
inductive Procedure where
  /-- WA § 49.273(f): "not required to advertise or seek competitive bids". -/
  | none
  /-- WA § 49.273(e): "written competitive bids ... from at least three bidders". -/
  | threeBids
  /-- WA § 49.273(d): advertise the letting and open sealed bids. -/
  | advertised
  deriving DecidableEq, Repr

/-- Order of strictness. -/
def Procedure.rank : Procedure → Nat
  | .none => 0 | .threeBids => 1 | .advertised => 2

/-- The stricter of two procedures. -/
def Procedure.max (p q : Procedure) : Procedure := if p.rank ≤ q.rank then q else p

/-- The subject of the contract, as far as LG § 375.221(a) asks. -/
inductive Kind where
  | construction | equipment | materials | machinery
  /-- Anything else, e.g. services. -/
  | other
  deriving DecidableEq, Repr

/-- One contract the district proposes to let. -/
structure Contract where
  /-- The contract's value, in cents. The SD sections say "value", WA § 49.273
  says "contracts over"; **a choice:** both are read as the same figure. -/
  value : Nat
  /-- LG § 375.221(a): "construction work, equipment, materials, or machinery". -/
  kind : Kind := .construction
  /-- LG § 375.221(b), opening words: the board has adopted rules "providing for
  the waiver of the competitive bid requirement" and invokes them. -/
  waiverRules : Bool := false
  /-- LG § 375.221(b)(1): "there is an emergency". -/
  emergency : Bool := false
  /-- LG § 375.221(b)(2): "the needed materials are available from only one
  source". -/
  oneSourceMaterials : Bool := false
  /-- WA § 49.278(a)(4): "services or property for which there is only one
  source or for which it is otherwise impracticable to obtain competition". -/
  oneSourceProperty : Bool := false
  /-- LG § 375.221(b)(3): design by the supplier, where competitive negotiation
  "would permit reasonable competition". -/
  supplierDesign : Bool := false
  /-- LG § 375.221(b)(4): "there will be only one bidder". -/
  oneBidder : Bool := false
  /-- WA § 49.278(a)(1)–(3), (5)–(7): public auction, personal or professional
  services, electric utility districts, high technology, electricity purchase,
  storm-water compliance services. -/
  exempt49_278 : Bool := false
  /-- WA § 49.273(j): a repair whose scope "cannot be readily ascertained" or
  that does not "readily lend itself to competitive bidding". -/
  repairExcused : Bool := false
  /-- WA § 49.273(l): security or surveillance, with the board's finding that
  bidding "would compromise the safety and security". -/
  securityExcused : Bool := false
  deriving DecidableEq, Repr

/-- A change order under WA § 49.273(i). -/
structure ChangeOrder where
  /-- Whether it increases (true) or decreases (false) the price. -/
  increase : Bool
  /-- Amount of the increase or decrease, in cents. -/
  amount : Nat
  deriving DecidableEq, Repr

/-- How WA ch. 49, subch. I reaches a management district. -/
inductive Reach where
  /-- Only through LG § 375.221, as limited by the district's floor. -/
  | throughFloorOnly
  /-- Also on its own force, by WA §§ 49.001(a)(1) and 49.002(a), with no LG
  § 375.221(b) waiver able to relieve a contract from it. -/
  | alsoOwnForce
  /-- Also on its own force, but a § 375.221(b) waiver, where § 375.221 applies
  (above the floor), controls over it under § 49.002(a). -/
  | alsoOwnForceWaivable
  deriving DecidableEq, Repr

/-- The four chapters whose floor figure is modelled. -/
inductive Chapter where
  /-- Baybrook Management District. -/
  | ch3819
  /-- The chapter of § 3820.105. -/
  | ch3820
  /-- NASA Area Management District. -/
  | ch3842
  /-- Harris County Improvement District No. 11. -/
  | ch3878
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 3819.105: "only for a contract that has a value greater than $25,000". -/
def floor3819 : Nat := 25_000_00
/-- § 3842.159: "greater than $50,000". -/
def floor3842 : Nat := 50_000_00
/-- § 3878.214: "greater than $50,000". -/
def floor3878 : Nat := 50_000_00
/-- § 3820.105: "greater than $15,000". -/
def floor3820 : Nat := 15_000_00

/-- The floor of each chapter's "COMPETITIVE BIDDING" section. -/
def floorOf : Chapter → Nat
  | .ch3819 => floor3819
  | .ch3820 => floor3820
  | .ch3842 => floor3842
  | .ch3878 => floor3878

/-- Whether LG § 375.223 ("supersedes any law or other requirement with respect
to award of contracts") reaches the district: chapter 375 "applies to the
district" by §§ 3819.007, 3820.007 and 3842.007. **A choice:** chapter 3878,
which has no such section, is not reached. -/
def lg375_223 : Chapter → Bool
  | .ch3878 => false
  | _ => true

/-- The template section, with floor `F`: LG § 375.221 applies "only for a
contract that has a value greater than" `F`. -/
def floorMet (F : Nat) (c : Contract) : Bool := F < c.value

/-- LG § 375.221(a): "a district contract for construction work, equipment,
materials, or machinery". -/
def a375 (c : Contract) : Bool := c.kind != .other

/-- LG § 375.221(b): the board's rules provide for waiver and one of (1)–(4) holds. -/
def b375 (c : Contract) : Bool :=
  c.waiverRules && (c.emergency || c.oneSourceMaterials || c.supplierDesign || c.oneBidder)

/-- WA § 49.278(a): "This subchapter does not apply to" the listed contracts;
(a)(4) is "property for which there is only one source". -/
def a49_278 (c : Contract) : Bool := c.exempt49_278 || c.oneSourceProperty

/-- WA § 49.273(j) and (l): "not required to advertise or seek competitive bids". -/
def jl (c : Contract) : Bool := c.repairExcused || c.securityExcused

/-- WA § 49.273(d): "For contracts over $150,000". -/
def d (v : Nat) : Bool := 150_000_00 < v

/-- WA § 49.273(e): "over $25,000 but not more than $150,000". -/
def e (v : Nat) : Bool := 25_000_00 < v && v ≤ 150_000_00

/-- WA § 49.273(f): "not more than $25,000". -/
def f (v : Nat) : Bool := v ≤ 25_000_00

/-- The procedure WA § 49.273(d)–(f) gives a contract value. -/
def band (v : Nat) : Procedure :=
  if d v then .advertised else if e v then .threeBids else .none

/-- Everything but the floor that lets LG § 375.221 and WA § 49.273 bind: a
contract § 375.221(a) names, not waived under (b), not outside subch. I by
§ 49.278, not excused by § 49.273(j) or (l). None of it depends on the value. -/
def others (c : Contract) : Bool := a375 c && !b375 c && !a49_278 c && !jl c

/-- What the district must do under the template section, reading WA ch. 49,
subch. I as reaching the district only through LG § 375.221. -/
def viaFloor (F : Nat) (c : Contract) : Procedure :=
  if floorMet F c && others c then band c.value else .none

/-- WA § 49.273 applied on its own force (§ 49.002(a)), without LG § 375.221:
no floor and no § 375.221(b) waiver. **A choice:** the subject matter of
§ 49.273(a) is taken to be the same as § 375.221(a)'s. **A choice:** on this
route no § 375.221(b) waiver relieves the contract; `ownForceWaivable` is the
other view. -/
def ownForce (c : Contract) : Procedure :=
  if a375 c && !a49_278 c && !jl c then band c.value else .none

/-- The own-force route, but honouring a § 375.221(b) waiver wherever § 375.221
applies, i.e. above the floor. **A choice** (the other view): § 49.002(a) lets
"any Act creating or affecting a special law district" control in a direct
conflict, and the floor section (e.g. § 3878.214) applies § 375.221, its (b)
included, above the floor. -/
def ownForceWaivable (F : Nat) (c : Contract) : Procedure :=
  if floorMet F c && b375 c then .none else ownForce c

/-- The procedure under each reading, leaving LG § 375.223 aside; for a district,
use `requiredIn`. **A choice:** where ch. 49 also applies on
its own force, both routes are taken to bind and the stricter governs; whether
a § 375.221(b) waiver relieves the own-force route is the difference between
`alsoOwnForce` (no) and `alsoOwnForceWaivable` (yes, above the floor). -/
def required : Reach → Nat → Contract → Procedure
  | .throughFloorOnly, F, c => viaFloor F c
  | .alsoOwnForce, F, c => (viaFloor F c).max (ownForce c)
  | .alsoOwnForceWaivable, F, c => (viaFloor F c).max (ownForceWaivable F c)

/-- What the district of a chapter must do. Where LG § 375.223 reaches, ch. 375
"states the required procedures" and supersedes other law on contract award, so
WA § 49.273 binds only as far as § 375.221 and the floor section carry it,
whatever `Reach` says; elsewhere the reading of `r` decides. -/
def requiredIn (ch : Chapter) (r : Reach) (c : Contract) : Procedure :=
  if lg375_223 ch then viaFloor (floorOf ch) c else required r (floorOf ch) c

/-- WA § 49.273(i), last sentence: "A change order is not subject to the
requirements of Subsection (d) or (e)." -/
def iChangeOrderProcedure (_ : ChangeOrder) : Procedure := .none

/-- WA § 49.273(i), second sentence: an official may be given authority to approve
"a change order that involves an increase or decrease of $150,000 or less". -/
def iDelegable (granted : Bool) (co : ChangeOrder) : Bool := granted && co.amount ≤ 150_000_00

/-- Sum of the increasing change orders. -/
def incSum (cos : List ChangeOrder) : Nat :=
  (cos.filter (·.increase)).foldl (fun s co => s + co.amount) 0

/-- Sum of the decreasing change orders. -/
def decSum (cos : List ChangeOrder) : Nat :=
  (cos.filter (fun co => !co.increase)).foldl (fun s co => s + co.amount) 0

/-- WA § 49.273(i), third sentence, reading "the aggregate of the change orders
that increase" as the increasing ones only: more than 25 percent of the
original price needs one of the listed reasons. -/
def iNeedsReasonGross (price : Nat) (cos : List ChangeOrder) : Bool :=
  25 * price < 100 * incSum cos

/-- The same, reading the aggregate as the net of all change orders. -/
def iNeedsReasonNet (price : Nat) (cos : List ChangeOrder) : Bool :=
  25 * price < 100 * (incSum cos - decSum cos)

/-- WA § 49.273(g): "The board may not subdivide work to avoid the advertising
requirements specified in this section." **A choice:** "advertising
requirements" is read literally as (d), the only band that requires
advertising — (f) itself separates "advertise" from "seek competitive bids" —
so a purpose to avoid them presupposes that the whole would be over $150,000.
A broader anti-evasion reading reaching (e) is possible (`gForbidsBroad`). -/
def gForbids (whole : Nat) (purposeToAvoid : Bool) : Bool := purposeToAvoid && d whole

/-- WA § 49.273(g) on a broader anti-evasion reading: it also reaches a split
made to avoid the three-bid rule of (e). The other view to `gForbids`. -/
def gForbidsBroad (whole : Nat) (purposeToAvoid : Bool) : Bool :=
  purposeToAvoid && (d whole || e whole)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.SD, "3819.105"), (.SD, "3842.159"), (.SD, "3878.214"), (.SD, "3820.105"),
   (.SD, "3814.105"), (.SD, "3819.001"), (.SD, "3819.002"), (.SD, "3819.007"),
   (.SD, "3842.001"), (.SD, "3842.002"), (.SD, "3842.007"), (.SD, "3878.001"),
   (.SD, "3878.002"), (.SD, "3878.101"), (.SD, "3820.007"), (.SD, "3829.105"),
   (.LG, "375.003"), (.LG, "375.221"), (.LG, "375.223"),
   (.WA, "49.001"), (.WA, "49.002"), (.WA, "49.271"), (.WA, "49.273"), (.WA, "49.278")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The three bands of WA § 49.273(d)–(f) leave no gap and do not overlap:
every value is in exactly one. -/
theorem bands_partition (v : Nat) :
    (d v || e v || f v) = true ∧ ¬(d v = true ∧ e v = true)
      ∧ ¬(d v = true ∧ f v = true) ∧ ¬(e v = true ∧ f v = true) := by
  simp [d, e, f]
  omega

/-- `band`, by cases: (d) advertised, (e) three bids, (f) nothing. -/
theorem band_cases (v : Nat) :
    (150_000_00 < v ∧ band v = .advertised)
      ∨ (25_000_00 < v ∧ v ≤ 150_000_00 ∧ band v = .threeBids)
      ∨ (v ≤ 25_000_00 ∧ band v = .none) := by
  by_cases h1 : 150_000_00 < v
  · exact Or.inl ⟨h1, by simp [band, d, h1]⟩
  · have h1' : v ≤ 150_000_00 := Nat.le_of_not_lt h1
    by_cases h2 : 25_000_00 < v
    · exact Or.inr (Or.inl ⟨h2, h1', by simp [band, d, e, h1, h2, h1']⟩)
    · exact Or.inr (Or.inr ⟨Nat.le_of_not_lt h2, by simp [band, d, e, h1, h2]⟩)

/-- More value never means a less demanding band. -/
theorem band_monotone (v w : Nat) (h : v ≤ w) : (band v).rank ≤ (band w).rank := by
  rcases band_cases v with ⟨h1, hb⟩ | ⟨h1, h2, hb⟩ | ⟨h1, hb⟩ <;>
  rcases band_cases w with ⟨h3, hb'⟩ | ⟨h3, h4, hb'⟩ | ⟨h3, hb'⟩ <;>
  rw [hb, hb'] <;> simp only [Procedure.rank] <;> omega

/-- More value never means a less demanding procedure, for a fixed floor and
otherwise the same contract. -/
theorem viaFloor_monotone (F : Nat) (c : Contract) (w : Nat) (h : c.value ≤ w) :
    (viaFloor F c).rank ≤ (viaFloor F { c with value := w }).rank := by
  have ho : others { c with value := w } = others c := rfl
  unfold viaFloor
  rw [ho]
  cases hoc : others c
  · simp [Procedure.rank]
  · by_cases h1 : F < c.value
    · have h2 : F < w := Nat.lt_of_lt_of_le h1 h
      simp only [floorMet, h1, h2, decide_true, Bool.and_self, ite_true]
      exact band_monotone _ _ h
    · simp [floorMet, h1, Procedure.rank]

/-- A higher floor never demands more of the same contract. -/
theorem higher_floor_demands_less (F G : Nat) (hFG : F ≤ G) (c : Contract) :
    (viaFloor G c).rank ≤ (viaFloor F c).rank := by
  unfold viaFloor
  by_cases hG : G < c.value
  · have hF : F < c.value := Nat.lt_of_le_of_lt hFG hG
    simp [floorMet, hF, hG]
  · simp [floorMet, hG, Procedure.rank]

/-- A floor of $25,000 or less changes nothing: below it § 49.273(f) asks for
nothing anyway. So §§ 3819.105 ($25,000) and 3820.105 ($15,000) have no effect
on which procedure applies; they only keep § 375.221 (and the rest of subch. I)
off contracts at or below the floor. -/
theorem low_floor_is_idle (F : Nat) (hF : F ≤ 25_000_00) (c : Contract) :
    viaFloor F c = viaFloor 0 c := by
  unfold viaFloor
  by_cases h1 : F < c.value
  · have h0 : 0 < c.value := Nat.lt_of_le_of_lt (Nat.zero_le _) h1
    simp [floorMet, h1, h0]
  · have hv : c.value ≤ 25_000_00 := Nat.le_trans (Nat.le_of_not_lt h1) hF
    have hb : band c.value = .none := by
      rcases band_cases c.value with ⟨h, _⟩ | ⟨h, _, _⟩ | ⟨_, hb⟩
      · omega
      · omega
      · exact hb
    by_cases h0 : 0 < c.value <;> simp [floorMet, h1, h0, hb]

/-- The floor changes the procedure for some contract exactly when it is above
$25,000. -/
theorem floor_matters_iff (F : Nat) :
    (∃ v, viaFloor F { value := v } ≠ band v) ↔ 25_000_00 < F := by
  constructor
  · intro ⟨v, hv⟩
    apply Classical.byContradiction
    intro hF
    apply hv
    have ho : others { value := v } = true := rfl
    unfold viaFloor
    rw [ho]
    by_cases h1 : F < v
    · simp [floorMet, h1]
    · rcases band_cases v with ⟨h, _⟩ | ⟨h, _, _⟩ | ⟨_, hb⟩
      · omega
      · omega
      · simp [floorMet, h1, hb]
  · intro hF
    refine ⟨F, ?_⟩
    unfold viaFloor
    rcases band_cases F with ⟨_, hb⟩ | ⟨_, _, hb⟩ | ⟨h, _⟩
    · simp [floorMet, hb]
    · simp [floorMet, hb]
    · omega

/-- **In a $50,000-floor district, a contract over $25,000 and up to $50,000
escapes the three-bid rule entirely** on the reading this file computes: LG
§ 375.221 does not apply to it, so neither does WA § 49.273(e), though (e)
would demand three bids. The board may still elect, by resolution under
§ 49.273(m), to contract under § 49.273 notwithstanding its special law; that
election is not modelled. -/
theorem fifty_k_districts_escape_e (c : Contract) (h₁ : 25_000_00 < c.value)
    (h₂ : c.value ≤ 50_000_00) :
    viaFloor floor3842 c = .none ∧ viaFloor floor3878 c = .none ∧ e c.value = true := by
  have hn : ¬ 50_000_00 < c.value := Nat.not_lt_of_le h₂
  refine ⟨?_, ?_, ?_⟩
  · simp [viaFloor, floorMet, floor3842, hn]
  · simp [viaFloor, floorMet, floor3878, hn]
  · simp [e]; omega

/-- The same contract, worth $40,000, needs three written bids in Baybrook
(§ 3819.105) and nothing in NASA Area (§ 3842.159). -/
theorem forty_thousand_two_districts :
    viaFloor floor3819 { value := 40_000_00 } = .threeBids ∧
    viaFloor floor3842 { value := 40_000_00 } = .none := by decide

/-- The stricter of `p` and `q` is `q` when `q` is at least as strict. -/
theorem Procedure.max_of_le (p q : Procedure) (h : p.rank ≤ q.rank) : p.max q = q := by
  simp [Procedure.max, h]

/-- On the own-force reading, under the choice that no § 375.221(b) waiver
relieves a contract from own-force ch. 49 (`alsoOwnForce`), the route through
LG § 375.221 is never stricter, so the floor never changes the answer: where
§ 375.223 does not reach, the template section would do no work under that
choice. (If the waiver is honoured, it does; see
`waiver_reading_floor_matters`.) -/
theorem own_force_reading_idles_floor (F : Nat) (c : Contract) :
    required .alsoOwnForce F c = ownForce c := by
  apply Procedure.max_of_le
  unfold viaFloor ownForce others
  cases floorMet F c <;> cases a375 c <;> cases b375 c <;> cases a49_278 c <;> cases jl c <;>
    simp [Procedure.rank]

/-- **Where LG § 375.223 reaches, the readings collapse.** In chapters 3819, 3820
and 3842 every `Reach` gives the result through § 375.221 and the floor. -/
theorem lg375_223_floor_only (ch : Chapter) (h : lg375_223 ch = true) (r : Reach)
    (c : Contract) : requiredIn ch r c = viaFloor (floorOf ch) c := by
  simp [requiredIn, h]

/-- **Two readings, two answers, in chapter 3878.** A $40,000 construction
contract under its $50,000 floor needs nothing if subch. I reaches the district
only through LG § 375.221, and three written bids if WA §§ 49.001(a)(1),
49.002(a) also apply it on its own force with no waiver. § 49.002(a) says that in
a "direct conflict" the special Act controls; whether a floor on § 375.221 is
such a conflict the text does not say. § 49.273(m), which lets the board of a
special-law district elect to follow § 49.273 "notwithstanding a conflicting
provision in the district's special law", presupposes that a special-law
provision can displace § 49.273 by default, which supports the floor reading. -/
theorem two_readings_differ :
    requiredIn .ch3878 .throughFloorOnly { value := 40_000_00 } = .none ∧
    requiredIn .ch3878 .alsoOwnForce { value := 40_000_00 } = .threeBids := by decide

/-- **If the waiver controls, the floor figure matters on the own-force reading
too**, where § 375.223 does not reach. A $40,000 emergency contract, with board
waiver rules: under chapter 3878's $50,000 floor § 375.221 does not apply, no
waiver is available, and own-force § 49.273(e) asks for three bids; were the
floor $25,000 (`floor3819`'s figure), the (b)(1) waiver would relieve the
contract. Under `alsoOwnForce` both figures give three bids. -/
theorem waiver_reading_floor_matters :
    let c : Contract := { value := 40_000_00, emergency := true, waiverRules := true }
    required .alsoOwnForceWaivable floor3819 c = .none ∧
    required .alsoOwnForceWaivable floor3878 c = .threeBids ∧
    required .alsoOwnForce floor3819 c = .threeBids ∧
    required .alsoOwnForce floor3878 c = .threeBids := by decide

/-- LG § 375.221(b)(2) adds nothing once WA § 49.278(a)(4) is read in, given the
bridging assumption `hb` that needed materials available from only one source
are "property for which there is only one source": such a contract is outside
subch. I whether or not the board has waiver rules. -/
theorem b2_overlaps_49_278 (F : Nat) (c : Contract) (h : c.oneSourceMaterials = true)
    (hb : c.oneSourceMaterials = true → c.oneSourceProperty = true) (w : Bool) :
    viaFloor F { c with waiverRules := w } = .none := by
  have hp := hb h
  simp [viaFloor, others, a49_278, hp]

/-- A waiver under § 375.221(b) needs the board's rules: the same emergency
contract over the floor, without rules, still needs the band's procedure. -/
theorem waiver_needs_rules :
    viaFloor floor3842 { value := 200_000_00, emergency := true } = .advertised ∧
    viaFloor floor3842 { value := 200_000_00, emergency := true, waiverRules := true } = .none := by
  decide

/-- The net reading of (i) is never stricter than the gross reading. -/
theorem net_reading_weaker (price : Nat) (cos : List ChangeOrder)
    (h : iNeedsReasonNet price cos = true) : iNeedsReasonGross price cos = true := by
  simp only [iNeedsReasonNet, iNeedsReasonGross, decide_eq_true_eq] at *
  have : incSum cos - decSum cos ≤ incSum cos := Nat.sub_le _ _
  omega

/-- **Two readings of the 25 percent rule.** On a $100,000 contract, an
increase of $30,000 and a decrease of $10,000: the increases come to 30 percent,
which needs a listed reason; the net is 20 percent, which does not. -/
theorem aggregate_two_readings :
    let cos := [⟨true, 30_000_00⟩, ⟨false, 10_000_00⟩]
    iNeedsReasonGross 100_000_00 cos = true ∧ iNeedsReasonNet 100_000_00 cos = false := by
  decide

/-- Exactly 25 percent is not "more than 25 percent", on either reading: an
increase of `k` on an original price of `4 * k`. -/
theorem exactly_25_percent_free (k : Nat) :
    iNeedsReasonGross (4 * k) [⟨true, k⟩] = false ∧
    iNeedsReasonNet (4 * k) [⟨true, k⟩] = false := by
  simp only [iNeedsReasonGross, iNeedsReasonNet, incSum, decSum]
  simp
  omega

/-- A contract let by three bids under (e) at $150,000 can grow to $187,500 by
change orders needing no listed reason, past the $150,000 line of (d), without
advertisement: "A change order is not subject to the requirements of Subsection
(d) or (e)." -/
theorem e_contract_grows_past_d :
    let co : ChangeOrder := ⟨true, 37_500_00⟩
    band 150_000_00 = .threeBids ∧ band (150_000_00 + co.amount) = .advertised ∧
    iNeedsReasonGross 150_000_00 [co] = false ∧ iChangeOrderProcedure co = .none := by
  decide

/-- **Two readings of (g) for a split that dodges (e).** A $100,000 job split
into four $25,000 contracts in a $15,000-floor district (§ 3820.105): every
piece is over the floor, so § 375.221 (and with it (g)) applies to every
contract let, yet each piece falls in (f) and needs nothing, where the whole
would need three bids. Only the reading of (g)'s words decides whether this is
forbidden: not on the literal reading (`gForbids`), yes on the anti-evasion
reading (`gForbidsBroad`). -/
theorem g_does_not_reach_three_bid_split :
    let pieces : List Nat := [25_000_00, 25_000_00, 25_000_00, 25_000_00]
    pieces.foldl (· + ·) 0 = 100_000_00 ∧
    viaFloor floor3820 { value := 100_000_00 } = .threeBids ∧
    pieces.all (fun p => floorMet floor3820 { value := p }) ∧
    pieces.all (fun p => viaFloor floor3820 { value := p } == .none) ∧
    gForbids 100_000_00 true = false ∧ gForbidsBroad 100_000_00 true = true := by decide

/-- **Silent: (g) below the floor.** A $160,000 job is over every floor and
would be advertised. Split into four $40,000 contracts, in a $25,000-floor
district each piece is still a § 375.221 contract (three bids, and (g) applies
to the board letting it); in a $50,000-floor district no contract let is one to
which § 375.221 applies, so whether (g) — part of the subchapter § 375.221
imports — reaches the split at all, the text does not say. -/
theorem g_below_floor_silent :
    let pieces : List Nat := [40_000_00, 40_000_00, 40_000_00, 40_000_00]
    pieces.foldl (· + ·) 0 = 160_000_00 ∧
    viaFloor floor3842 { value := 160_000_00 } = .advertised ∧
    gForbids 160_000_00 true = true ∧
    pieces.all (fun p => !floorMet floor3842 { value := p }) ∧
    pieces.all (fun p => floorMet floor3819 { value := p }) := by decide

/-! ### Worked cases -/

-- Exactly $50,000 in NASA Area: not "greater than $50,000"; nothing required.
example : viaFloor floor3842 { value := 50_000_00 } = .none := by decide
-- One cent more: § 375.221 applies, and (e) asks for three written bids.
example : viaFloor floor3842 { value := 50_000_01 } = .threeBids := by decide
-- $150,000 is (e); $150,000.01 is (d).
example : band 150_000_00 = .threeBids ∧ band 150_000_01 = .advertised := by decide
-- $40,000 in NASA Area: § 375.223 leaves no own-force § 49.273(e), on any
-- `Reach`, with or without an emergency waiver.
example : ∀ r ∈ [Reach.throughFloorOnly, .alsoOwnForce, .alsoOwnForceWaivable],
    requiredIn .ch3842 r { value := 40_000_00 } = .none ∧
    requiredIn .ch3842 r { value := 40_000_00, emergency := true, waiverRules := true } = .none := by
  decide
-- A $500,000 services contract: not one § 375.221(a) names.
example : viaFloor floor3878 { value := 500_000_00, kind := .other } = .none := by decide
-- A $300,000 repair whose scope cannot be readily ascertained: (j).
example : viaFloor floor3819 { value := 300_000_00, repairExcused := true } = .none := by decide
-- A $200,000 change order may be approved only by the board, not a delegate.
example : iDelegable true ⟨true, 200_000_00⟩ = false ∧ iDelegable true ⟨false, 150_000_00⟩ = true := by
  decide

namespace CaseLaw

/-- `Contract.value`, `floorMet` and `band` use one figure for both. -/
def valueIsContractAmount : OpenQuestion where
  sections := [(.SD, "3819.105"), (.SD, "3842.159"), (.SD, "3878.214"), (.WA, "49.273")]
  question := "Is a contract's \"value\" under the SD floor sections (e.g. § 3819.105, \
    \"a contract that has a value greater than $25,000\") the same figure as the contract \
    amount by which WA § 49.273(d)-(f) sort \"contracts over\" a sum?"
  assumed := "Yes: one figure, `Contract.value`, is tested by both `floorMet` and `band`."

/-- `viaFloor`, `lg375_223` and `requiredIn`; contrast `two_readings_differ`. -/
def subchIReachOnlyThroughFloor : OpenQuestion where
  sections := [(.SD, "3842.159"), (.SD, "3842.002"), (.SD, "3842.007"), (.SD, "3878.002"),
    (.SD, "3878.101"), (.SD, "3878.214"), (.LG, "375.221"), (.LG, "375.223"), (.WA, "49.001"), (.WA, "49.002"), (.WA, "49.273")]
  question := "Does WA ch. 49, subch. I reach a management district only through LG \
    § 375.221 as limited by the district's floor section, or also on its own force under \
    WA §§ 49.001(a)(1) and 49.002(a), so that a contract at or below the floor (e.g. \
    $40,000 under § 3878.214) is still subject to § 49.273(e)? And does LG § 375.223 \
    reach a district, like chapter 3878's, that does not apply LG ch. 375 generally?"
  assumed := "Only through LG § 375.221 as limited by the floor (`viaFloor`). In chapters \
    3819, 3820 and 3842, which apply ch. 375, § 375.223 supersedes other law on contract \
    award (`requiredIn`). In chapter 3878 § 375.223 is not taken to apply (`lg375_223`), \
    but the floor section is a special Act that controls in a direct conflict under \
    § 49.002(a), as § 49.273(m) presupposes. If both routes apply, both bind and the \
    stricter procedure governs (`required`)."

/-- `ownForce`, and through it `required .alsoOwnForce` and `.alsoOwnForceWaivable`. -/
def ownForceSubjectMatter : OpenQuestion where
  sections := [(.WA, "49.273"), (.LG, "375.221")]
  question := "On the own-force route, does § 49.273(a) (\"construction and repair and \
    renovation of district facilities and ... equipment, materials, machinery, and all \
    things that constitute ... the plant, works, facilities, or improvements\") cover the \
    same contracts as LG § 375.221(a) (\"construction work, equipment, materials, or \
    machinery\")?"
  assumed := "The same contracts: `ownForce` tests `a375`."

/-- `required .alsoOwnForce` vs `.alsoOwnForceWaivable`; `own_force_reading_idles_floor`,
`waiver_reading_floor_matters`. -/
def waiverRelievesOwnForce : OpenQuestion where
  sections := [(.LG, "375.221"), (.WA, "49.002"), (.SD, "3878.214"), (.SD, "3878.101")]
  question := "If WA ch. 49 applies to the district on its own force (where LG § 375.223 \
    does not reach, as assumed for chapter 3878), does a waiver under \
    LG § 375.221(b), where § 375.221 applies (above the floor), relieve the contract from \
    own-force § 49.273 as well?"
  assumed := "No, on the `alsoOwnForce` reading (`ownForce` ignores `b375`); \
    `ownForceWaivable` records the other view. The main computation `viaFloor` does not \
    take the own-force route at all."

/-- `gForbids` (literal) vs `gForbidsBroad`; `g_does_not_reach_three_bid_split`. -/
def gReachesThreeBidSplit : OpenQuestion where
  sections := [(.WA, "49.273")]
  question := "Does § 49.273(g) (\"may not subdivide work to avoid the advertising \
    requirements\") forbid splitting work to avoid only the three-bid rule of (e), given \
    that (f) separates \"advertise\" from \"seek competitive bids\"?"
  assumed := "No: (g) reaches only the advertising of (d) (`gForbids`), not (e) \
    (`gForbidsBroad`)."

theorem valueIsContractAmount_settled : Settled valueIsContractAmount := sorry
theorem subchIReachOnlyThroughFloor_settled : Settled subchIReachOnlyThroughFloor := sorry
theorem ownForceSubjectMatter_settled : Settled ownForceSubjectMatter := sorry
theorem waiverRelievesOwnForce_settled : Settled waiverRelievesOwnForce := sorry
theorem gReachesThreeBidSplit_settled : Settled gReachesThreeBidSplit := sorry

end CaseLaw

end TxLaw.Rules.SD.CompetitiveBiddingThresholdTemplate
