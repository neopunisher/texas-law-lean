import TxLaw.Rules.Core

/-!
# Tax Code §§ 151.051, 321.101, 321.103, 323.103: sales tax rates and the two percent local cap

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text clause by clause, what follows.

Modelled: the state rate of § 151.051(b); who may not adopt the additional
municipal tax, § 321.101(b)(1)–(4); the two percent cap of § 321.101(f) with
the "territory" rule of (g); the rate conditions of § 321.103(a)–(b); the
county rate of § 323.103; and the rounding rule of §§ 151.053(a), 321.201(b)
and 323.201(b), which is needed to turn a rate into cents.

Rates are in thousandths of one percent, so every rate in these sections is a
whole number: `125` is one-eighth of one percent, `2_000` is two percent,
`6_250` is 6-1/4 percent. Money is in cents.

Things the text leaves open are stated as theorems, not settled quietly: a
transit authority whose principal municipality has exactly 1.1 million people
is in neither § 321.101(b)(2) nor (b)(3) (`b_gap_at_1_1_million`); and
§ 321.101(a) and (b) word the required majority differently
(`majority_wording_matters`). Points a standard rule of construction settles
are recorded as choices: § 323.103's "includes no territory" is read in the
present tense under § 301.002 and Government Code § 311.012(a).

Not modelled: what is a taxable item or a sales price (ch. 151); "that the
municipality determines is appropriate"; the caps that bind the *other*
subdivisions (§ 323.101(d)–(e) and the special district laws, e.g. Special
District Local Laws Code § 3792.0603(c), which borrows § 321.101(f));
automatic reduction of another entity's rate under § 321.102(e)–(i), so
whether an increase is finally lawful is not settled here; more than one
Chapter 452 authority touching one municipality (see `Transit.rta`);
§ 321.101(e) and (i); effective dates (§§ 321.102, 323.102); gas and
electricity for residential use (§§ 321.103, 321.105); use tax (§§ 321.104,
323.104). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.SalesTaxRates

/-! ## 1. Types -/

/-- "one-eighth of one percent", § 321.103, in thousandths of one percent. -/
def eighth : Nat := 125

/-- "two percent", § 321.101(f). -/
def twoPercent : Nat := 2_000

/-- Another political subdivision with a sales and use tax in the municipality. -/
structure Other where
  /-- The rate of its sales and use tax. § 321.101(f) -/
  rate : Nat
  /-- Every part of its area inside the municipality is "covered by water".
  § 321.101(g) -/
  overWaterOnly : Bool := false
  /-- Some person has, in that area, "a place of business to which a sales tax
  permit issued under Subchapter F of Chapter 151 applies". § 321.101(g) -/
  permittedBusinessThere : Bool := false
  deriving DecidableEq, Repr

/-- § 321.101(g): the subdivision is in the municipality only over an "area
covered by water and in which no person has a place of business to which a
sales tax permit ... applies". -/
def Other.onlyOpenWater (o : Other) : Bool := o.overWaterOnly && !o.permittedBusinessThere

/-- One "location in the municipality", § 321.101(f): the other subdivisions
whose taxes reach it. A place reached by none is `{}`. -/
structure Location where
  others : List Other := []
  deriving DecidableEq, Repr

/-- What §§ 321.101(f)–(g) and 321.103 ask about a municipality. -/
structure Municipality where
  /-- Rate of the tax "authorized by Section 321.101(a)"; 0 if not adopted. § 321.103(a) -/
  general : Nat := 0
  /-- Rate of the "additional municipal sales and use tax" of § 321.101(b); 0
  if not adopted. § 321.103(b) -/
  additional : Nat := 0
  /-- Rate of any other sales and use tax the municipality itself imposes,
  taken as uniform. (f) counts "all sales and use taxes imposed by the municipality". -/
  otherOwn : Nat := 0
  /-- Every different mix of overlapping subdivisions found in the municipality. § 321.101(f) -/
  locations : List Location := [{}]
  /-- § 321.101(g): "a population of 5,000 or less" -/
  population : Nat := 5_001
  /-- § 321.101(g): "bordering on the Gulf of Mexico" -/
  bordersGulf : Bool := false
  deriving DecidableEq, Repr

/-- A Chapter 452 regional transportation authority with territory in a county
where the municipality is wholly or partly located. § 321.101(b)(2)–(3) -/
structure Rta where
  /-- Population of the principal municipality that created it. By Transportation
  Code § 452.001(8), read in by § 321.101(c), that is "at least 350,000". -/
  principalPop : Nat
  /-- The municipality "is included within the boundaries" of it. (b)(2), (b)(3)(B)–(C) -/
  included : Bool := false
  /-- The municipality was included within its boundaries "on January 1, 1993". (b)(3)(C) -/
  includedJan1993 : Bool := included
  /-- The "persons [who] are residents of both the county and the authority
  according to the most recent federal census", for the county the municipality
  is wholly or partly in. (b)(3)(B) asks for "fewer than 250". -/
  commonResidents : Nat := 250
  deriving DecidableEq, Repr

/-- What § 321.101(b) asks about a municipality that wants the additional tax. -/
structure Transit where
  /-- Population of the municipality. (b)(2) -/
  population : Nat
  /-- Inside "a rapid transit authority created under Chapter 451, Transportation Code". (b)(1) -/
  inRapidTransit : Bool := false
  /-- The Chapter 452 authority, if there is one. (b)(2)–(3)
  **A choice:** one Chapter 452 authority per municipality, and an authority
  that `included` the municipality is taken to have territory in its county.
  Under Government Code § 311.012(b) the singular includes the plural, so
  (b)(2) and (b)(3) could apply through different authorities at once; that
  is not modelled. -/
  rta : Option Rta := none
  /-- The counties the municipality is located in. (b)(2) asks whether it "is
  located in more than one county". -/
  counties : Nat := 1
  /-- It "has a boundary contiguous with a principal municipality".
  Transportation Code § 452.001(3) -/
  bordersPrincipal : Bool := false
  /-- Its population "according to the most recent population estimate of the
  appropriate metropolitan planning organization", which is not the census
  figure (b)(2) uses. § 452.001(3)(A) -/
  mpoPopulation : Nat := 0
  /-- It has "boundaries extending into two or more adjacent counties, two of
  which counties include a principal municipality". § 452.001(3)(B) -/
  spansCountiesOfPrincipal : Bool := false
  /-- "imposes a tax authorized by Chapter 453, Transportation Code". (b)(4) -/
  imposes453 : Bool := false
  deriving DecidableEq, Repr

/-- What § 323.103 asks about a county. -/
structure County where
  /-- "a county that has adopted the tax authorized by this chapter" -/
  adopted : Bool := false
  /-- The county "includes ... territory within the limits of a municipality". -/
  hasMunicipalTerritory : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 151.051(b): "The sales tax rate is 6-1/4 percent of the sales price". -/
def stateRate : Nat := 6_250

/-- §§ 151.053(a), 321.201(b), 323.201(b): multiply the rate by the price (in
cents); a fraction "less than one-half of one cent ... is not collected", and
"one-half of one cent or more" is "collected as one cent".
**A choice:** § 151.053(a) states its rule "If the sales price involves a
fraction of a dollar" and says nothing about a whole-dollar price, where a
fraction of a cent can still arise ($1.00 at 6-1/4 percent is 6.25 cents); the
same rounding is applied to every price. §§ 321.201(b), 323.201(b) carry no
such condition. -/
def taxOn (rate price : Nat) : Nat := (price * rate + 50_000) / 100_000

/-- § 321.101(a): "a majority of the qualified voters of the municipality
approve", read word for word: more than half of all `qualified` voters. -/
def majorityOfQualified (qualified votedFor : Nat) : Bool := qualified < 2 * votedFor

/-- § 321.101(b), (d): "a majority vote of the qualified voters of the
municipality voting at an election held for that purpose". -/
def majorityOfVoting (votedFor votedAgainst : Nat) : Bool := votedAgainst < votedFor

/-- "Contiguous municipality", Transportation Code § 452.001(3), which
§ 321.101(c) adopts: one "that has a boundary contiguous with a principal
municipality and having: (A) a population of more than 250,000 ...; or (B)
boundaries extending into two or more adjacent counties, two of which counties
include a principal municipality". -/
def Transit.contiguous (t : Transit) : Bool :=
  t.bordersPrincipal && (250_000 < t.mpoPopulation || t.spansCountiesOfPrincipal)

/-- § 321.101(b)(1): inside a Chapter 451 rapid transit authority. -/
def b1 (t : Transit) : Bool := t.inRapidTransit

/-- § 321.101(b)(2): inside a Chapter 452 authority created "by a principal
municipality having a population of less than 1.1 million ... unless the
municipality has a population of 400,000 or more and is located in more than
one county". -/
def b2 (t : Transit) : Bool :=
  match t.rta with
  | none => false
  | some r => r.included && r.principalPop < 1_100_000
      && !(400_000 ≤ t.population && 1 < t.counties)

/-- § 321.101(b)(3)(A): "the municipality is a contiguous municipality" -/
def b3A (t : Transit) : Bool := t.contiguous

/-- § 321.101(b)(3)(B): "not included within the boundaries of the authority"
and in a county with "fewer than 250" common residents. -/
def b3B (r : Rta) : Bool := !r.included && r.commonResidents < 250

/-- § 321.101(b)(3)(C): "is not and on January 1, 1993, was not included" -/
def b3C (r : Rta) : Bool := !r.included && !r.includedJan1993

/-- § 321.101(b)(3): in a county with territory of a Chapter 452 authority
created "by a principal municipality having a population in excess of 1.1
million ... unless" (A), (B) or (C). -/
def b3 (t : Transit) : Bool :=
  match t.rta with
  | none => false
  | some r => 1_100_000 < r.principalPop && !(b3A t || b3B r || b3C r)

/-- § 321.101(b)(4): imposes a Chapter 453 tax. -/
def b4 (t : Transit) : Bool := t.imposes453

/-- § 321.101(b): "A municipality is disqualified from adopting the additional
sales and use tax if" any of (1)–(4) holds. -/
def disqualified (t : Transit) : Bool := b1 t || b2 t || b3 t || b4 t

/-- § 321.101(g): the municipality has "a population of 5,000 or less" and
borders the Gulf, so open water with no permitted place of business is not
"territory" in it. -/
def g (m : Municipality) : Bool := m.population ≤ 5_000 && m.bordersGulf

/-- § 321.101(f): the taxes of the "other political subdivisions of this state
having territory in the municipality", added up at one location. `gOn` is
`g m`; when it is on, a subdivision that is in the municipality only over open
water has no "territory" there and is left out.
**A choice:** (g) defines "territory" and nothing else, so it is applied to
which subdivisions count, not to which places are a "location in the
municipality". -/
def counted (gOn : Bool) : List Other → Nat
  | [] => 0
  | o :: os => (if gOn && o.onlyOpenWater then 0 else o.rate) + counted gOn os

/-- § 321.101(f): "all sales and use taxes imposed by the municipality". -/
def own (m : Municipality) : Nat := m.general + m.additional + m.otherOwn

/-- § 321.101(f): "the combined rate of all sales and use taxes imposed by the
municipality and other political subdivisions", at one location. -/
def combinedAt (m : Municipality) (l : Location) : Nat := own m + counted (g m) l.others

/-- § 321.101(f): the combined rate does not "exceed two percent at any
location in the municipality". -/
def withinCap (m : Municipality) : Bool := m.locations.all fun l => combinedAt m l ≤ twoPercent

/-- The municipality with new rates for its two § 321.101 taxes. -/
def withRates (m : Municipality) (general additional : Nat) : Municipality :=
  { m with general := general, additional := additional }

/-- § 321.101(f): a municipality "may not adopt or increase a sales and use
tax or an additional sales and use tax under this section if as a result ...
the combined rate ... would exceed two percent". `true` when (f) does not
forbid the change to the new rates.
**A choice:** "as a result of" is read as a test of the rates as they would
stand after the change, whatever they were before.
Scope: (f) is an event test (it speaks only of adopting or increasing), while
§ 321.103(a)–(b) state a standing condition on the rate; a reduction is left
to § 321.103 alone, and no set of facts gets conflicting answers from the
two. The printed mechanisms that keep a location at or below two percent in
the first place, § 321.102(e) and (g) and § 323.101(d)–(e), are not modelled. -/
def f (m : Municipality) (general additional : Nat) : Bool :=
  !(m.general < general || m.additional < additional) || withinCap (withRates m general additional)

/-- § 321.103: "any rate that is an increment of one-eighth of one percent".
**A choice:** zero is not counted as a rate; a tax at no rate is not imposed,
and § 321.101(a) and (d) speak of repeal and abolition separately. -/
def isIncrement (r : Nat) : Bool := 0 < r && r % eighth == 0

/-- § 321.103(a): the general tax is imposed "at any rate that is an increment
of one-eighth of one percent, ... that would not result in a combined rate
that exceeds the maximum combined rate prescribed by Section 321.101(f), and
that is approved by the voters". -/
def a103 (m : Municipality) (r : Nat) (approved : Bool) : Bool :=
  isIncrement r && withinCap (withRates m r m.additional) && approved

/-- § 321.103(b), first sentence: the same three conditions for the additional tax. -/
def b103 (m : Municipality) (r : Nat) (approved : Bool) : Bool :=
  isIncrement r && withinCap (withRates m m.general r) && approved

/-- § 321.103(b), second sentence: the rate "may be reduced in one or more
increments of one-eighth of one percent or increased in one or more
increments of one-eighth of one percent". -/
def bChange (old new : Nat) : Bool :=
  (new < old && (old - new) % eighth == 0) || (old < new && (new - old) % eighth == 0)

/-- § 323.103: "one-half of one percent, or in a county that includes no
territory within the limits of a municipality, one percent".
**A choice:** resolved by the present-tense rule. § 301.002 applies the Code
Construction Act to Title 3, and Government Code § 311.012(a) says "Words in
the present tense include the future tense", so "includes" is tested on the
facts as they stand at any time, not frozen on the day of the § 323.404
election. -/
def countyRate (c : County) : Nat :=
  if !c.adopted then 0 else if c.hasMunicipalTerritory then 500 else 1_000

/-- The highest total of other subdivisions' taxes at any location. -/
def maxOther (gOn : Bool) : List Location → Nat
  | [] => 0
  | l :: ls => max (counted gOn l.others) (maxOther gOn ls)

/-- Room left under § 321.101(f) at the municipality's most heavily taxed location. -/
def headroom (m : Municipality) : Nat := twoPercent - (own m + maxOther (g m) m.locations)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "151.051"), (.TX, "151.052"), (.TX, "151.053"), (.TX, "321.002"), (.TX, "321.101"),
   (.TX, "321.102"), (.TX, "321.103"), (.TX, "321.104"), (.TX, "321.105"), (.TX, "321.201"),
   (.TX, "321.405"), (.TX, "321.406"), (.TX, "323.101"), (.TX, "323.102"), (.TX, "323.103"),
   (.TX, "323.104"), (.TX, "323.105"), (.TX, "323.201"), (.TX, "323.401"), (.TX, "323.404"),
   (.TX, "323.405"), (.TX, "301.002"), (.TN, "452.001"), (.SD, "3792.0603"),
   (.GV, "311.012")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The cap -/

private theorem all_iff_max (gOn : Bool) (a : Nat) (ls : List Location) :
    (ls.all (fun l => decide (a + counted gOn l.others ≤ 2_000)) = true ∧ a ≤ 2_000)
      ↔ a + maxOther gOn ls ≤ 2_000 := by
  induction ls with
  | nil => simp [maxOther]
  | cons l ls ih =>
    have hd : (l :: ls).all (fun l => decide (a + counted gOn l.others ≤ 2_000)) = true
        ↔ a + counted gOn l.others ≤ 2_000
          ∧ ls.all (fun l => decide (a + counted gOn l.others ≤ 2_000)) = true := by simp
    rw [hd]
    simp only [maxOther]
    constructor
    · intro ⟨⟨h1, h2⟩, h3⟩
      have := ih.mp ⟨h2, h3⟩
      omega
    · intro h
      have := ih.mpr (by omega)
      exact ⟨⟨by omega, this.1⟩, this.2⟩

/-- "At any location" means at the worst one: a municipality is within the
cap exactly when its own taxes plus the heaviest overlap come to two percent
or less. -/
theorem cap_is_on_worst_location (m : Municipality) (h : m.locations ≠ []) :
    withinCap m = true ↔ own m + maxOther (g m) m.locations ≤ 2_000 := by
  rw [← all_iff_max]
  simp only [withinCap, combinedAt, twoPercent]
  refine ⟨fun hall => ⟨hall, ?_⟩, fun hall => hall.1⟩
  cases hl : m.locations with
  | nil => exact absurd hl h
  | cons l ls =>
    rw [hl] at hall
    simp only [List.all_cons, Bool.and_eq_true] at hall
    have := of_decide_eq_true hall.1
    omega

/-- **Under § 321.101(f) alone, raising the general tax by `d` is allowed
iff `d ≤ headroom m`**: the room left at the most heavily taxed location.
(With `d = 0` there is no increase and (f) says nothing; a municipality
already over the cap has no headroom, so no increase passes.) This is (f)
only: § 321.102(e)–(g) can instead reduce an overlapping local governmental
entity's rate so that the area comes to two percent, so whether such an
increase is finally lawful is not settled here. -/
theorem increase_iff_headroom (m : Municipality) (d : Nat) (h : m.locations ≠ []) :
    f m (m.general + d) m.additional = true ↔ d ≤ headroom m := by
  have e : own (withRates m (m.general + d) m.additional) = own m + d := by
    simp only [withRates, own]
    omega
  have hc := cap_is_on_worst_location (withRates m (m.general + d) m.additional) h
  have hg : g (withRates m (m.general + d) m.additional) = g m := rfl
  have hl : (withRates m (m.general + d) m.additional).locations = m.locations := rfl
  rw [e, hg, hl] at hc
  simp only [f, headroom, twoPercent, Nat.lt_irrefl, decide_false, Bool.or_false,
    Bool.or_eq_true, Bool.not_eq_true', decide_eq_false_iff_not, Nat.not_lt]
  rw [hc]
  omega

/-- **Where the § 321.101(f) cap holds, the state rate plus the local rates
(f) counts is at most 8.25 percent** at every location. Taxes that (g) drops
from the count can still reach an open-water location, so the rates imposed
there can sum to more (`open_water_above_8_25`); and (f) binds only on
adoption or increase. -/
theorem total_at_most_8_25 (m : Municipality) (l : Location) (hl : l ∈ m.locations)
    (hm : withinCap m = true) : stateRate + combinedAt m l ≤ 8_250 := by
  have := of_decide_eq_true ((List.all_eq_true.mp hm) l hl)
  simp only [stateRate, twoPercent] at *
  omega

-- And 8.25 percent is reached: one percent general, one-half percent
-- additional, in a county at one-half percent.
example :
    let l : Location := { others := [{ rate := 500 }] }
    let m : Municipality := { general := 1_000, additional := 500, locations := [l] }
    withinCap m = true ∧ stateRate + combinedAt m l = 8_250 := by decide

/-- **A lawful municipal rate is one of sixteen**: a whole number of eighths
of one percent, from one-eighth up to two percent. This is § 321.103(a)'s
increment rule and § 321.101(f)'s cap taken together. -/
theorem lawful_rate_is_one_of_sixteen (m : Municipality) (r : Nat) (v : Bool)
    (h : m.locations ≠ []) (ha : a103 m r v = true) :
    ∃ k, 1 ≤ k ∧ k ≤ 16 ∧ r = k * eighth := by
  simp only [a103, isIncrement, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at ha
  have hc := (cap_is_on_worst_location (withRates m r m.additional) h).mp ha.1.2
  simp only [withRates, own, eighth] at *
  exact ⟨r / 125, by omega, by omega, by omega⟩

/-- § 321.103(b)'s second sentence keeps the additional rate on the same
ladder: a change in increments from a whole number of eighths lands on a whole
number of eighths or on zero, which is abolition under § 321.101(d). (The cap
and voter approval are separate conditions, not checked here.) -/
theorem bChange_keeps_increment (old new : Nat) (ho : isIncrement old = true)
    (hc : bChange old new = true) : new = 0 ∨ isIncrement new = true := by
  simp only [isIncrement, bChange, eighth, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq,
    beq_iff_eq] at *
  omega

/-- § 321.101(g) can decide the matter. A Gulf town of 4,000 at 1.5 percent,
with a navigation district at 0.75 percent reaching it only over open water,
is within the cap; the same facts with 6,000 people are not. -/
example :
    let town (pop : Nat) : Municipality :=
      { general := 1_500, population := pop, bordersGulf := true,
        locations := [{}, { others := [{ rate := 750, overWaterOnly := true }] }] }
    withinCap (town 4_000) = true ∧ withinCap (town 6_000) = false := by decide

/-- (g) asks two things of the water. With a permitted place of business on it
(a marina, say) the district has "territory" in the town, and the same town of
4,000 is over the cap; at exactly 5,000 people (g) still applies. -/
example :
    let town (pop : Nat) (permit : Bool) : Municipality :=
      { general := 1_500, population := pop, bordersGulf := true,
        locations := [{}, { others := [{ rate := 750, overWaterOnly := true,
                                         permittedBusinessThere := permit }] }] }
    withinCap (town 4_000 true) = false ∧ withinCap (town 5_000 false) = true ∧
      withinCap (town 5_001 false) = false := by decide

/-- The same town shows why `total_at_most_8_25` speaks only of the taxes (f)
counts: within the cap, yet at the open-water location the state rate, the
town's 1.5 percent and the district's 0.75 percent sum to 8.5 percent
(`counted false` counts every overlapping tax). Whether any taxable sale
happens there, where no permitted place of business exists, is another matter. -/
theorem open_water_above_8_25 :
    let l : Location := { others := [{ rate := 750, overWaterOnly := true }] }
    let m : Municipality :=
      { general := 1_500, population := 4_000, bordersGulf := true, locations := [{}, l] }
    withinCap m = true ∧ stateRate + own m + counted false l.others = 8_500 := by decide

/-! ### Who may adopt the additional tax, and by what vote -/

/-- **Exactly 1.1 million is in neither (b)(2) nor (b)(3).** (b)(2) covers a
principal municipality of "less than 1.1 million" and (b)(3) one "in excess of
1.1 million". An ordinary municipality of 50,000 inside a Chapter 452
authority is disqualified whatever the principal municipality's population,
except when that population is exactly 1,100,000. (A principal municipality
has "at least 350,000" people, Transportation Code § 452.001(8), hence `_hp`; the gap does not need it.) -/
theorem b_gap_at_1_1_million (p : Nat) (_hp : 350_000 ≤ p) :
    disqualified { population := 50_000, rta := some { principalPop := p, included := true } } = true
      ↔ p ≠ 1_100_000 := by
  simp [disqualified, b1, b2, b3, b3A, b3B, b3C, b4, Transit.contiguous]
  omega

/-- The exceptions (b)(3)(B) and (C) both start from "not included within the
boundaries of the authority", so a municipality inside a large authority
escapes (b)(3) only as a contiguous municipality under (A). -/
theorem b3_inside_needs_contiguous (t : Transit) (r : Rta) (hr : t.rta = some r)
    (hin : r.included = true) (hp : 1_100_000 < r.principalPop) :
    b3 t = !t.contiguous := by
  simp [b3, b3A, b3B, b3C, hr, hin, hp]

/-- (b)(3)(B) counts heads: a town outside a large authority, in a county with
249 residents who are also residents of the authority, may adopt the
additional tax; with 250 it may not. (It was inside the authority on
1 January 1993, so (C) does not help it.) -/
example :
    let t (n : Nat) : Transit :=
      { population := 50_000
        rta := some { principalPop := 1_300_000, includedJan1993 := true, commonResidents := n } }
    disqualified (t 249) = false ∧ disqualified (t 250) = true := by decide

/-- (b)(3)(A), through Transportation Code § 452.001(3): a municipality inside a
large authority and bordering its principal municipality is "contiguous" with
an estimated population of 250,001, and not with 250,000; without the shared
boundary no population is enough. -/
example :
    let t (n : Nat) (borders : Bool) : Transit :=
      { population := 240_000, bordersPrincipal := borders, mpoPopulation := n
        rta := some { principalPop := 1_300_000, included := true } }
    disqualified (t 250_001 true) = false ∧ disqualified (t 250_000 true) = true ∧
      disqualified (t 400_000 false) = true ∧
      disqualified { t 250_000 true with spansCountiesOfPrincipal := true } = false := by decide

/-- **§ 321.101(a) and (b) word the majority differently.** With 1,000
qualified voters and a vote of 200 to 100, the proposition has "a majority
vote of the qualified voters ... voting" ((b), (d)) but not the approval of "a
majority of the qualified voters of the municipality" as (a) reads word for
word. § 321.405(a)(3)–(4) speaks of "votes cast for and against" and "the
number of votes by which the proposition was approved", which points to votes
cast; the sections read do not say so in terms. -/
theorem majority_wording_matters :
    ∃ qualified votedFor votedAgainst : Nat, votedFor + votedAgainst ≤ qualified
      ∧ majorityOfVoting votedFor votedAgainst = true
      ∧ majorityOfQualified qualified votedFor = false :=
  ⟨1_000, 200, 100, by decide⟩

/-! ### The county -/

/-- Under the present-tense reading, the county rate follows incorporation: a
county that adopted the tax on the "one percent" ballot of § 323.404(b) and in
which a town is later incorporated is at one-half of one percent, which leaves
the new town room under § 321.101(f) for a 1.5 percent tax; over a one percent
county tax it would have had room for only 1 percent. -/
example :
    let before : County := { adopted := true, hasMunicipalTerritory := false }
    let after : County := { before with hasMunicipalTerritory := true }
    let town (county : Nat) : Municipality := { locations := [{ others := [{ rate := county }] }] }
    countyRate before = 1_000 ∧ countyRate after = 500
      ∧ f (town (countyRate after)) 1_500 0 = true
      ∧ f (town (countyRate before)) 1_500 0 = false := by
  decide

/-! ### From rate to cents -/

/-- A higher price never means less tax. -/
theorem taxOn_monotone_price (r p q : Nat) (h : p ≤ q) : taxOn r p ≤ taxOn r q :=
  Nat.div_le_div_right (Nat.add_le_add_right (Nat.mul_le_mul_right r h) _)

/-- A higher rate never means less tax. -/
theorem taxOn_monotone_rate (r s p : Nat) (h : r ≤ s) : taxOn r p ≤ taxOn s p :=
  Nat.div_le_div_right (Nat.add_le_add_right (Nat.mul_le_mul_left p h) _)

/-- §§ 321.201(b) and 323.201(b) round once, on "the combined applicable tax
rates". Rounding the state and local taxes apart can give a different figure:
on a 20 cent sale at 6.25 and 2 percent, 2 cents together and 1 cent apart. -/
theorem rounding_together_or_apart_differs :
    ∃ p : Nat, taxOn (stateRate + twoPercent) p ≠ taxOn stateRate p + taxOn twoPercent p :=
  ⟨20, by decide⟩

/-- But never by more than a cent, either way. -/
theorem rounding_together_or_apart_within_a_cent (r s p : Nat) :
    taxOn (r + s) p ≤ taxOn r p + taxOn s p + 1 ∧ taxOn r p + taxOn s p ≤ taxOn (r + s) p + 1 := by
  simp only [taxOn, Nat.mul_add]
  omega

/-! ### Worked cases -/

-- $100.00 at the state rate alone is $6.25; at the 8.25 percent ceiling, $8.25.
example : taxOn stateRate 100_00 = 6_25 ∧ taxOn (stateRate + twoPercent) 100_00 = 8_25 := by decide
-- $10.00 at 8.25 percent is 82.5 cents: the half cent is "collected as one cent".
example : taxOn 8_250 10_00 = 83 := by decide
-- A whole-dollar price can leave a fraction of a cent too: $1.00 at the state
-- rate is 6.25 cents and $2.00 is 12.5 (`CaseLaw.wholeDollarPrice`).
example : 1_00 * stateRate % 100_000 ≠ 0 ∧ taxOn stateRate 1_00 = 6 ∧
    taxOn stateRate 2_00 = 13 := by decide
-- 0.3 percent is not "an increment of one-eighth of one percent"; 0.375 percent is.
example : isIncrement 300 = false ∧ isIncrement 375 = true := by decide
-- A city at 1 percent in a county at one-half percent may add 0.5 percent, not 0.625.
example :
    let m : Municipality := { general := 1_000, locations := [{ others := [{ rate := 500 }] }] }
    b103 m 500 true = true ∧ b103 m 625 true = false ∧ headroom m = 500 := by decide
-- Lowering the general tax while raising the additional tax is still an
-- increase of a tax under (f), and is tested on the combined rate.
example :
    let m : Municipality :=
      { general := 1_000, additional := 500, locations := [{ others := [{ rate := 500 }] }] }
    f m 875 625 = true ∧ f m 1_000 625 = false := by decide
-- (b)(2)'s exception: a city of 400,000 in two counties, inside a small authority.
example :
    let t : Transit := { population := 400_000, counties := 2,
                         rta := some { principalPop := 900_000, included := true } }
    b2 t = false ∧ disqualified t = false ∧ b2 { t with counties := 1 } = true := by
  decide

namespace CaseLaw

/-- `counted`, `combinedAt`, `withinCap` and `headroom` depend on this. -/
def whatGExcludes : OpenQuestion where
  sections := [(.TX, "321.101")]
  question := "Does § 321.101(g) only take open-water areas out of what counts as another \
    subdivision's 'territory' in the municipality (so the subdivision's tax is left out of the \
    (f) sum), or does it also take those areas out of the 'locations in the municipality' at \
    which (f) tests the combined rate?"
  assumed := "Only the first: a subdivision in the municipality only over qualifying open \
    water is not counted (`counted`), and the set of locations is unchanged (`withinCap`)."

/-- `f`, and through it every theorem about adopting or increasing a rate, depends on this. -/
def asAResultOf : OpenQuestion where
  sections := [(.TX, "321.101"), (.TX, "321.103")]
  question := "Is § 321.101(f)'s 'if as a result of the adoption or increase of the tax the \
    combined rate ... would exceed two percent' tested on the rates as they would stand after \
    the change, whatever they were before, and does (f) reach only adoptions and increases, \
    leaving a reduction to § 321.103(a)-(b)?"
  assumed := "Yes to both: `f` tests `withinCap` on the new rates whenever either § 321.101 \
    tax rises, and allows any change that raises neither."

/-- `isIncrement`, `a103` and `b103` depend on this. -/
def isZeroARate : OpenQuestion where
  sections := [(.TX, "321.103")]
  question := "Is zero 'a rate that is an increment of one-eighth of one percent' under \
    § 321.103(a)-(b), or does a tax imposed under those subsections need a positive rate?"
  assumed := "A positive rate is needed (`isIncrement` excludes 0); repeal and abolition are \
    left to § 321.101(a) and (d)."

/-- `countyRate` depends on this. -/
def whenCountyIncludesNoTerritory : OpenQuestion where
  sections := [(.TX, "323.103"), (.TX, "301.002"), (.GV, "311.012")]
  question := "Is § 323.103's 'a county that includes no territory within the limits of a \
    municipality' tested on the facts at each time the tax is imposed, or fixed when the county \
    adopts the tax, given the present-tense rule of Government Code § 311.012(a) applied by \
    § 301.002?"
  assumed := "Tested on the facts as they stand at any time (`countyRate` reads \
    `hasMunicipalTerritory` as it currently is)."

/-- `taxOn`, for the state tax alone on a whole-dollar price, depends on this. -/
def wholeDollarPrice : OpenQuestion where
  sections := [(.TX, "151.053"), (.TX, "151.051"), (.TX, "321.201"), (.TX, "323.201")]
  question := "§ 151.053(a) states its half-cent rounding rule 'If the sales price involves a \
    fraction of a dollar'. Where no local sales tax applies, how is a fraction of a cent of state \
    tax on a whole-dollar price treated (for example $1.00 at 6-1/4 percent, which is 6.25 \
    cents)?"
  assumed := "The same way: less than one-half cent is not collected, and one-half cent or more \
    is collected as one cent (`taxOn`)."

theorem wholeDollarPrice_settled : Settled wholeDollarPrice := sorry
theorem whatGExcludes_settled : Settled whatGExcludes := sorry
theorem asAResultOf_settled : Settled asAResultOf := sorry
theorem isZeroARate_settled : Settled isZeroARate := sorry
theorem whenCountyIncludesNoTerritory_settled : Settled whenCountyIncludesNoTerritory := sorry

end CaseLaw

end TxLaw.Rules.TX.SalesTaxRates
