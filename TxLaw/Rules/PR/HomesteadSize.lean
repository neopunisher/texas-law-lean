import TxLaw.Rules.Core

/-!
# Property Code §§ 41.001–41.004 and Constitution art. XVI, § 51: the homestead

How large a homestead may be (§ 41.002) and when it is urban (§ 41.002(c)),
set against Constitution art. XVI, § 51; what may be enforced against it
(§ 41.001(a)–(b)); the six-month protection of sale proceeds (§ 41.001(c));
temporary renting (§ 41.003); abandonment (§ 41.004). From the official text
(current through 2025). Area is in hundredths of an acre (`10_00` is 10 acres);
dates are `Day`s. The six months of § 41.001(c) are counted under Gov't Code
§ 311.014(c) (`plusMonths`), made part of the Property Code by § 1.002.

Section 41.002(a)–(b) turn on *use* ("for the purposes of an urban home", "of a
rural home"), so use is an input (`s41002`); reading (c) as the whole test is a
marked choice (`statuteLimit`). Section 51 does not define "in a city, town or
village"; tying it to municipal limits is a named reading (`limitsReading`).

* § 51's ceiling is every clause that applies (`constCeiling_iff`); a village is
  in both clauses and gets the lower.
* Where use and § 51's location agree, every § 41.002 limit is within § 51's
  ceiling (`within_ceiling_when_locations_agree`).
* Only under two readings neither text settles — (c) as the whole test, and "in
  a city" meaning within municipal limits — does a family home inside city
  limits with two services get 200 acres against § 51's 10
  (`city_limits_home_rural_under_c_only_reading`); not shown to be a conflict.
* A lien that had attached before the property became homestead is enforced
  whatever it secures (`s41001a`'s `Timing`). Neither
  § 41.001(a) nor § 50 mentions such a lien; the rule followed is *Inwood North
  Homeowners' Ass'n v. Harris*, 736 S.W.2d 632 (Tex. 1987).
* The statute's figure is lower than § 51's ceiling for a single adult's rural
  homestead (100 against 200) and, under the limits reading, an urban ETJ home
  (10 against 200). Whether § 50(a) with § 51 protects the acreage § 41.002
  does not is not settled by the printed text
  (`single_rural_statute_below_const`, `etj_home_urban_by_statute_only`).

Not modelled: what counts as "used for the purposes of" a home; who is a
family; contiguity; designation under §§ 41.005, 41.021–41.024 (§ 41.005 is
read only for where "not otherwise entitled" attaches); art. XVI, § 50(a)(6)
and (k)–(p), taken as given; § 53.254(d)–(g); § 311.014(b) extensions;
reinvestment of proceeds; what amounts to abandonment; when a lien attaches,
when property becomes homestead, and whether a prior lien is otherwise valid
(the two days are given and compared); the order of events within one day (a
contract executed on the day work begins, or a lien attaching on the day the
property becomes homestead, is not "before"); a prior lien on a burial lot
(`s41001aBurial` takes no timing input); Property Code ch. 209's limits on a property owners'
association's foreclosure. Not legal advice.
-/

namespace TxLaw.Rules.PR.HomesteadSize

/-! ## 1. Types -/

/-- Whose homestead it is. § 41.002(a)–(b); art. XVI, § 51 says "a single adult
person, or the head of a family". -/
inductive Claimant where
  | family
  | singleAdult
  deriving DecidableEq, Repr

/-- § 41.002(a)–(b): the use the land is put to. `urban` covers (a)'s "an urban
home or ... both an urban home and a place to exercise a calling or business". -/
inductive Use where
  | urban
  | rural
  deriving DecidableEq, Repr

/-- Where the property is and what serves it, at the time the designation is
made. § 41.002(c). -/
structure Place where
  /-- (c)(1): "within the limits of a municipality" -/
  inMunicipality : Bool := false
  /-- (c)(1): within "its extraterritorial jurisdiction" -/
  inETJ : Bool := false
  /-- (c)(1): within "a platted subdivision" -/
  inPlattedSubdivision : Bool := false
  /-- (c)(2): "served by police protection" -/
  police : Bool := false
  /-- (c)(2): "paid or volunteer fire protection" -/
  fire : Bool := false
  /-- (c)(2)(A), provided by or under contract to a municipality. -/
  electric : Bool := false
  /-- (c)(2)(B) -/
  naturalGas : Bool := false
  /-- (c)(2)(C) -/
  sewer : Bool := false
  /-- (c)(2)(D) -/
  stormSewer : Bool := false
  /-- (c)(2)(E) -/
  water : Bool := false
  deriving DecidableEq, Repr

/-- Where art. XVI, § 51 puts the homestead. The constitution does not define
these words; this field is taken as a fact, separate from `Place`. -/
inductive ConstLoc where
  | city | town | village
  /-- none of the three -/
  | outside
  deriving DecidableEq, Repr

/-- A homestead claim. -/
structure Home where
  /-- § 41.002(a)–(b) -/
  claimant : Claimant
  /-- § 41.002(a), (b)(2): a single adult "not otherwise entitled to a homestead".
  **A choice:** the qualifier modifies only "single, adult person", as (b)(2)
  and § 41.005(b), (c)(2) place it; it is ignored for a family. -/
  notOtherwiseEntitled : Bool := true
  /-- § 41.002(c) -/
  place : Place := {}
  /-- art. XVI, § 51 -/
  constLoc : ConstLoc := .outside
  deriving DecidableEq, Repr

/-- What an encumbrance secures. § 41.001(b). -/
inductive Encumbrance where
  /-- (b)(1) -/
  | purchaseMoney
  /-- (b)(2) -/
  | taxes
  /-- (b)(3), with the § 53.254 facts: a written contract between the owner and
  the person furnishing work or material (53.254(a)); the day it was executed
  and the day material was first furnished or labor first performed
  (53.254(b)); signed by both spouses if the owner is married (53.254(c)). -/
  | improvements (written : Bool) (executed workBegan : Day)
      (ownerMarried bothSpousesSigned : Bool)
  /-- (b)(4): imposed "against the entirety of the property" by court order or
  written agreement of the parties. -/
  | owelty (againstEntirety byCourtOrder byWrittenAgreement : Bool)
  /-- (b)(5): "the refinance of a lien against a homestead"; `existingLien` is
  whether there is a lien being refinanced. -/
  | refinance (existingLien : Bool)
  /-- (b)(6): meets art. XVI, § 50(a)(6) (taken as given). -/
  | homeEquity (meetsConstitution : Bool)
  /-- (b)(7): meets art. XVI, § 50(k)–(p) (taken as given). -/
  | reverseMortgage (meetsConstitution : Bool)
  /-- anything else -/
  | other
  deriving DecidableEq, Repr

/-- When a lien attached and when the property became the claimant's homestead
(both given). -/
structure Timing where
  lienAttached : Day
  becameHomestead : Day
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 41.002(c)(1): "located within the limits of a municipality or its
extraterritorial jurisdiction or a platted subdivision" -/
def s41002c1 (p : Place) : Bool := p.inMunicipality || p.inETJ || p.inPlattedSubdivision

/-- How many of (c)(2)(A)–(E) serve the property. -/
def servicesCount (p : Place) : Nat :=
  [p.electric, p.naturalGas, p.sewer, p.stormSewer, p.water].countP id

/-- § 41.002(c)(2): "served by police protection, paid or volunteer fire
protection, and at least three of the following services provided by a
municipality or under contract to a municipality". **A choice:** "provided by a
municipality or under contract" is read with the five listed services only, as
its place in the sentence suggests; police and fire may come from anyone. -/
def s41002c2 (p : Place) : Bool := p.police && p.fire && 3 ≤ servicesCount p

/-- § 41.002(c): "A homestead is considered to be urban if" (c)(1) and (c)(2). -/
def s41002c (p : Place) : Bool := s41002c1 p && s41002c2 p

/-- § 41.002(a): urban homestead of "a family or a single, adult person, not
otherwise entitled to a homestead, shall consist of not more than 10 acres". -/
def s41002a (h : Home) : Option Nat :=
  match h.claimant with
  | .family => some 10_00
  | .singleAdult => if h.notOtherwiseEntitled then some 10_00 else none

/-- § 41.002(b)(1): rural, "for a family, not more than 200 acres". -/
def s41002b1 : Nat := 200_00

/-- § 41.002(b)(2): rural, "for a single, adult person, not otherwise entitled
to a homestead, not more than 100 acres". -/
def s41002b2 : Nat := 100_00

/-- § 41.002(a)–(b) by use: the most land allowed as the homestead, or `none`
for a single adult otherwise entitled to a homestead. -/
def s41002 (use : Use) (h : Home) : Option Nat :=
  match use with
  | .urban => s41002a h
  | .rural => match h.claimant with
    | .family => some s41002b1
    | .singleAdult => if h.notOtherwiseEntitled then some s41002b2 else none

/-- § 41.002 with the use read off (c). **A choice:** (c) says "if", not "only
if"; this reads it as the whole test, so a home failing (c) is used as a rural
home. See `city_limits_home_rural_under_c_only_reading`. -/
def statuteLimit (h : Home) : Option Nat :=
  s41002 (if s41002c h.place then .urban else .rural) h

/-- Art. XVI, § 51, first clause: "The homestead, not in a town or city".
**A choice:** a village is not named here, so it is read as "not in a town or
city" by the literal words. -/
def ruralClause : ConstLoc → Bool
  | .city | .town => false
  | .village | .outside => true

/-- Art. XVI, § 51, second clause: "the homestead in a city, town or village". -/
def cityClause : ConstLoc → Bool
  | .city | .town | .village => true
  | .outside => false

/-- § 51, first clause: "not more than two hundred acres", where it applies. -/
def ruralCeiling (l : ConstLoc) : Option Nat := if ruralClause l then some 200_00 else none

/-- § 51, second clause: "not more than 10 acres", where it applies. -/
def cityCeiling (l : ConstLoc) : Option Nat := if cityClause l then some 10_00 else none

/-- The constitutional ceiling: the least of the clause ceilings that apply.
Both are "not more than" figures, so a homestead in both must meet both.
(Reading the second clause as the specific one for villages gives the same
answer.) The last case is never reached: see `constCeiling_iff`. -/
def constCeiling (l : ConstLoc) : Nat :=
  match cityCeiling l, ruralCeiling l with
  | some x, some y => min x y
  | some x, none => x
  | none, some y => y
  | none, none => 0

/-- § 41.001(b)(3) with § 53.254(a)–(c): "a written contract"; "executed before
the material is furnished or the labor is performed"; "If the owner is married,
the contract must be signed by both spouses." -/
def s41001b3 (written : Bool) (executed workBegan : Day)
    (ownerMarried bothSpousesSigned : Bool) : Bool :=
  written && executed < workBegan && (!ownerMarried || bothSpousesSigned)

/-- § 41.001(b)(4) -/
def s41001b4 (againstEntirety byCourtOrder byWrittenAgreement : Bool) : Bool :=
  againstEntirety && (byCourtOrder || byWrittenAgreement)

/-- § 41.001(b): "Encumbrances may be properly fixed on homestead property for"
(1)–(7). -/
def s41001b : Encumbrance → Bool
  | .purchaseMoney | .taxes => true
  | .improvements w ex wb m s => s41001b3 w ex wb m s
  | .owelty ent co wa => s41001b4 ent co wa
  | .refinance l => l
  | .homeEquity ok | .reverseMortgage ok => ok
  | .other => false

/-- The lien had attached before the property became the claimant's homestead:
"the property has not become a homestead at the execution of the mortgage,
deed of trust or other lien" (`CaseLaw.priorEncumbrance_ruling`). A lien
arising at the same time as the homestead right is not "before". -/
def Timing.attachedBeforeHomestead (t : Timing) : Bool := t.lienAttached < t.becameHomestead

/-- § 41.001(a): a homestead is "exempt from seizure for the claims of
creditors except for encumbrances properly fixed on homestead property".
`true`: the claim may be enforced against the homestead. `none` is an unsecured
claim, which never may, however old. `timing`, where shown, says when the lien
attached and when the property became homestead. The words speak of
encumbrances fixed "on homestead property" and say nothing of one fixed earlier;
following `CaseLaw.priorEncumbrance_ruling`, the exemption does not reach a
lien that attached before, whether or not (b) lists what it secures. -/
def s41001a (e : Option Encumbrance) (timing : Option Timing := none) : Bool :=
  match e with
  | none => false
  | some e => timing.any (·.attachedBeforeHomestead) || s41001b e

/-- § 41.001(a): burial lots are exempt on the same terms. The exception
reaches "encumbrances properly fixed on homestead property". **A choice** for a
lot that is not homestead property: no encumbrance on it is within the
exception, so it is exempt from every creditor's claim. -/
def s41001aBurial (lotIsHomesteadProperty : Bool) (e : Option Encumbrance) : Bool :=
  lotIsHomesteadProperty && s41001a e

/-- § 41.001(c): proceeds "are not subject to seizure for a creditor's claim for
six months after the date of sale". Gov't Code § 311.014(c): a period of months
counted from a day "ends on the same numerical day in the concluding month ...,
unless there are not that many days in the concluding month, in which case the
period ends on the last day of that month" (`plusMonths`). **A choice:**
protected from the date of sale through the last day of the period, inclusive. -/
def s41001c (sale t : Day) : Bool := sale ≤ t && t ≤ plusMonths sale 6

/-- § 41.003: temporary renting "does not change its homestead character if the
homestead claimant has not acquired another homestead". `some true`: character
kept; `none`: the section says nothing. -/
def s41003 (acquiredAnother : Bool) : Option Bool := if acquiredAnother then none else some true

/-- Art. XVI, § 51: "any temporary renting of the homestead shall not change the
character of the same, when no other homestead has been acquired". -/
def s51Renting (acquiredAnother : Bool) : Option Bool :=
  if !acquiredAnother then some true else none

/-- § 41.004: "If a homestead claimant is married, a homestead cannot be
abandoned without the consent of the claimant's spouse." `true` means this
section does not bar the abandonment; it grants nothing. -/
def notBarredBy41004 (married spouseConsents : Bool) : Bool := !married || spouseConsents

/-- **A reading, not in the text:** § 51's "in a city, town or village" taken
to mean "within the limits of a municipality", (c)(1)'s first alternative.
Section 51 does not define its words. -/
def limitsReading (h : Home) : Bool := h.place.inMunicipality == cityClause h.constLoc

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PR, "41.001"), (.PR, "41.002"), (.PR, "41.003"), (.PR, "41.004"), (.PR, "41.005"),
   (.PR, "53.254"), (.PR, "1.002"), (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.014"),
   (.CN, "16.50"), (.CN, "16.51")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Size: statute against constitution -/

/-- **§ 51's ceiling is every clause that applies.** A homestead is within
`constCeiling` exactly when it is within 200 acres if the first clause applies
and within 10 acres if the second does. (So no place escapes both clauses.) -/
theorem constCeiling_iff (l : ConstLoc) (n : Nat) :
    n ≤ constCeiling l ↔ (ruralClause l = true → n ≤ 200_00) ∧ (cityClause l = true → n ≤ 10_00) := by
  cases l <;> simp [constCeiling, ruralCeiling, cityCeiling, ruralClause, cityClause] <;> omega

/-- The 10-acre ceiling governs exactly where the city clause applies. -/
theorem constCeiling_ten_iff_city (l : ConstLoc) : constCeiling l = 10_00 ↔ cityClause l = true := by
  cases l <;> decide

/-- A village is in both of § 51's clauses; the 10-acre one binds. -/
example : ruralCeiling .village = some 200_00 ∧ cityCeiling .village = some 10_00 ∧
    constCeiling .village = 10_00 := by decide

/-- **Agreement.** When the use § 41.002 turns on matches § 51's location (urban
use exactly when in a city, town or village), every limit § 41.002 sets is
within § 51's ceiling. -/
theorem within_ceiling_when_locations_agree (h : Home) (use : Use) (n : Nat)
    (hloc : (use == .urban) = cityClause h.constLoc) (hn : s41002 use h = some n) :
    n ≤ constCeiling h.constLoc := by
  rcases h with ⟨c, e, p, l⟩
  cases use <;> cases l <;> cases c <;> cases e <;>
    simp_all [s41002, s41002a, s41002b1, s41002b2, cityClause] <;> subst hn <;> decide

/-- Inside a city's limits with police, fire, water and sewer: two services. -/
def twoServices : Place :=
  { inMunicipality := true, police := true, fire := true, water := true, sewer := true }

/-- The same with municipal electric service: three. -/
def threeServices : Place := { twoServices with electric := true }

/-- **Conditional, not a demonstrated conflict.** A family home inside a city's
limits with two municipal services fails § 41.002(c) and, under the limits
reading, is "in a city" (ceiling 10 acres). *If* failing (c) means the land is
used as a rural home — the 'if'-as-'only if' reading the statement makes
explicit — (b)(1) allows 200 acres. Neither text settles either reading; with
urban use instead, `within_ceiling_when_locations_agree` applies. -/
theorem city_limits_home_rural_under_c_only_reading :
    ∃ h : Home, limitsReading h = true ∧ s41002c h.place = false ∧
      constCeiling h.constLoc = 10_00 ∧
      ∀ use : Use, (s41002c h.place = false → use = .rural) → s41002 use h = some 200_00 :=
  ⟨{ claimant := .family, constLoc := .city, place := twoServices },
   by decide, by decide, by decide, fun use hu => by rw [hu (by decide)]; decide⟩

/-- A home in a city's ETJ, outside its limits, with full services meets
§ 41.002(c), so (taking (c)'s "if" forward) it is used as an urban home: 10
acres. Under the limits reading it is "not in a town or city" under § 51:
ceiling 200. The statute's figure is lower than § 51's ceiling; whether § 50(a)
with § 51 protects the excess acreage that § 41.002 does not is not settled by
the printed text. -/
theorem etj_home_urban_by_statute_only :
    ∃ h : Home, limitsReading h = true ∧ h.place.inETJ = true ∧ s41002c h.place = true ∧
      constCeiling h.constLoc = 200_00 ∧
      ∀ use : Use, (s41002c h.place = true → use = .urban) → s41002 use h = some 10_00 :=
  ⟨{ claimant := .family, place := { threeServices with inMunicipality := false, inETJ := true } },
   by decide, by decide, by decide, by decide, fun use hu => by rw [hu (by decide)]; decide⟩

/-- A single adult's rural homestead, "not in a town or city": 100 acres under
§ 41.002(b)(2), 200 under § 51, which draws no line between a family and a
single adult. The statute's figure is lower than § 51's ceiling; whether § 50(a)
("The homestead ... of a single adult person") with § 51 protects the excess
acreage that § 41.002 does not is not settled by the printed text. -/
theorem single_rural_statute_below_const (h : Home) (use : Use)
    (hc : h.claimant = .singleAdult) (he : h.notOtherwiseEntitled = true) (hu : use = .rural)
    (hr : ruralClause h.constLoc = true) (hcity : cityClause h.constLoc = false) :
    s41002 use h = some 100_00 ∧ constCeiling h.constLoc = 200_00 := by
  subst hu
  rcases h with ⟨c, e, p, l⟩
  simp only at hc he hr hcity
  subst hc he
  cases l <;> simp_all [ruralClause, cityClause, s41002, s41002b2] <;> decide

/-- 150 acres, rural, single adult: within § 51's ceiling, over § 41.002(b)(2)'s. -/
example : ∃ h : Home, h.claimant = .singleAdult ∧ ruralClause h.constLoc = true ∧
    150_00 ≤ constCeiling h.constLoc ∧ ∀ n, s41002 .rural h = some n → n < 150_00 :=
  ⟨{ claimant := .singleAdult }, by decide, by decide, by decide,
   fun n hn => by simp [s41002, s41002b2] at hn; omega⟩

/-- More services never turn an urban home rural: (c) is monotone in each fact. -/
theorem urban_monotone (p q : Place)
    (h1 : p.inMunicipality → q.inMunicipality) (h2 : p.inETJ → q.inETJ)
    (h3 : p.inPlattedSubdivision → q.inPlattedSubdivision)
    (h4 : p.police → q.police) (h5 : p.fire → q.fire)
    (h6 : p.electric → q.electric) (h7 : p.naturalGas → q.naturalGas)
    (h8 : p.sewer → q.sewer) (h9 : p.stormSewer → q.stormSewer) (h10 : p.water → q.water)
    (hp : s41002c p = true) : s41002c q = true := by
  have k : ∀ x y : Bool, (x = true → y = true) →
      (if x = true then 1 else 0) ≤ (if y = true then (1 : Nat) else 0) := by decide
  have := k _ _ h6; have := k _ _ h7; have := k _ _ h8; have := k _ _ h9; have := k _ _ h10
  simp only [s41002c, s41002c1, s41002c2, servicesCount, List.countP_cons, List.countP_nil, id,
    Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hp ⊢
  obtain ⟨hc1, ⟨hpol, hfire⟩, hn⟩ := hp
  refine ⟨?_, ⟨h4 hpol, h5 hfire⟩, by omega⟩
  rcases hc1 with (h | h) | h
  · exact Or.inl (Or.inl (h1 h))
  · exact Or.inl (Or.inr (h2 h))
  · exact Or.inr (h3 h)

/-- Under the (c)-only reading, one municipal service decides between 10 and
200 acres for a family. -/
theorem third_service_flips :
    statuteLimit { claimant := .family, place := twoServices } = some 200_00 ∧
    statuteLimit { claimant := .family, place := threeServices } = some 10_00 := by decide

/-! ### What may be enforced, § 41.001(a)–(b) -/

/-- (b)(3) with § 53.254(c): a married owner's improvement contract not signed
by both spouses is not an encumbrance properly fixed under § 41.001(b)(3),
however else it complies, so § 41.001(a) does not let it reach property that is
already homestead. -/
theorem improvements_need_both_spouses (w : Bool) (executed workBegan : Day) :
    s41001a (some (.improvements w executed workBegan true false)) = false := by
  simp [s41001a, s41001b, s41001b3]

/-- § 53.254(b): "executed before the material is furnished or the labor is
performed". A contract signed the day before work begins fixes the lien; one
signed the day work begins, or later, does not. -/
example :
    s41001a (some (.improvements true (date 2026 3 1) (date 2026 3 2) false false)) = true ∧
    s41001a (some (.improvements true (date 2026 3 2) (date 2026 3 2) false false)) = false ∧
    s41001a (some (.improvements true (date 2026 3 3) (date 2026 3 2) false false)) = false := by
  decide

/-- A lien that attached before the property was homestead reaches it whatever
it secures. -/
theorem prior_lien_reaches (e : Encumbrance) (t : Timing)
    (h : t.lienAttached < t.becameHomestead) : s41001a (some e) (some t) = true := by
  simp [s41001a, Timing.attachedBeforeHomestead, h]

/-- An unsecured claim never reaches the homestead, however old the debt. -/
theorem unsecured_never_reaches (t : Option Timing) : s41001a none t = false := rfl

/-- A lien outside (b)'s list: the time it attached decides. Attached the day
before the property became homestead, it reaches it; the same day or later, or
with no timing shown, it does not. -/
example : s41001a (some .other) = false ∧
    s41001a (some .other) (some ⟨date 1980 12 31, date 1981 1 1⟩) = true ∧
    s41001a (some .other) (some ⟨date 1981 1 1, date 1981 1 1⟩) = false ∧
    s41001a (some .other) (some ⟨date 1981 1 2, date 1981 1 1⟩) = false := by decide

/-- A purchase-money claim reaches a burial lot that is homestead property and,
under the choice in `s41001aBurial`, not one that is not. -/
example : s41001aBurial true (some .purchaseMoney) = true ∧
    s41001aBurial false (some .purchaseMoney) = false := by decide

/-! ### Sale proceeds, § 41.001(c) with Gov't Code § 311.014(c)

`plusMonths` works on a day's year, month and day. The two statements about
every sale date (`addMonths_valid`, `period_ends_after_sale`) are made on that
arithmetic, written out here as `addMonths` over a year-month-day `Date`, with
`plusMonths_is_addMonths` tying the two together. -/

/-- A year, month and day, as `Day.ymd` gives them. -/
structure Date where
  y : Nat
  m : Nat
  d : Nat
  deriving DecidableEq, Repr

def Date.valid (t : Date) : Bool := 1 ≤ t.m && t.m ≤ 12 && 1 ≤ t.d && t.d ≤ daysInMonth t.y t.m

/-- Order on valid dates. -/
def Date.key (t : Date) : Nat := (t.y * 12 + (t.m - 1)) * 32 + t.d

/-- Gov't Code § 311.014(c) on year, month and day: what `plusMonths` computes. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) + k
  let y := i / 12
  let m := i % 12 + 1
  { y, m, d := min t.d (daysInMonth y m) }

/-- The same, without § 311.014(c)'s last-day rule. -/
def addMonthsNaive (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) + k
  { y := i / 12, m := i % 12 + 1, d := t.d }

/-- `plusMonths` is `addMonths` on the day's year, month and day. -/
theorem plusMonths_is_addMonths (x : Day) (k : Nat) :
    plusMonths x k =
      (let t := addMonths ⟨x.ymd.1, x.ymd.2.1, x.ymd.2.2⟩ k; date t.y t.m t.d) := rfl

theorem daysInMonth_bounds (y m : Nat) : 28 ≤ daysInMonth y m ∧ daysInMonth y m ≤ 31 := by
  unfold daysInMonth
  repeat' split
  all_goals omega

/-- The period § 311.014(c) computes always ends on a real date. -/
theorem addMonths_valid (t : Date) (k : Nat) (ht : t.valid = true) :
    (addMonths t k).valid = true := by
  have hm : (addMonths t k).m = (t.y * 12 + (t.m - 1) + k) % 12 + 1 := rfl
  have hd : (addMonths t k).d = min t.d (daysInMonth (addMonths t k).y (addMonths t k).m) := rfl
  have h28 := (daysInMonth_bounds (addMonths t k).y (addMonths t k).m).1
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at *
  rw [hd]
  refine ⟨⟨⟨by omega, by omega⟩, by omega⟩, Nat.min_le_right _ _⟩

/-- The protection always outlasts the day of sale. -/
theorem period_ends_after_sale (t : Date) (ht : t.valid = true) :
    t.key < (addMonths t 6).key := by
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at ht
  have h31 := (daysInMonth_bounds t.y t.m).2
  simp only [Date.key, addMonths]
  omega

/-- **§ 41.001(c) alone does not say when six months after August 31 ends**:
the same day six months later, "February 31", is not a date. § 311.014(c)
resolves it (the last day of February), so this is a rule of construction at
work, not a gap. -/
theorem naive_six_months_is_not_a_date :
    (addMonthsNaive ⟨2025, 8, 31⟩ 6).valid = false ∧
    addMonths ⟨2025, 8, 31⟩ 6 = ⟨2026, 2, 28⟩ ∧
    plusMonths (date 2025 8 31) 6 = date 2026 2 28 := by decide

-- Across a year end: sold November 15, 2025, protected through May 15, 2026 but not May 16.
example : s41001c (date 2025 11 15) (date 2026 5 15) = true ∧
    s41001c (date 2025 11 15) (date 2026 5 16) = false := by decide
-- Sold August 31, 2025: protected through February 28, 2026, and on the day of sale.
example : s41001c (date 2025 8 31) (date 2025 8 31) = true ∧
    s41001c (date 2025 8 31) (date 2026 2 28) = true ∧
    s41001c (date 2025 8 31) (date 2026 3 1) = false := by decide

/-! ### Renting and abandonment, § 41.003, § 41.004 -/

/-- § 41.003 and § 51 give the same answer on temporary renting, and both are
silent once another homestead has been acquired. Not modelled: § 41.003 asks
whether "the homestead claimant" has acquired another homestead, § 51 whether
one "has been acquired" (passive, no actor named), and § 51 says "any temporary
renting"; the input here is one Bool for both. -/
theorem renting_statute_matches_constitution (acq : Bool) : s41003 acq = s51Renting acq := by
  cases acq <;> decide

/-- § 41.004: a married claimant cannot abandon without the spouse's consent;
the section does not restrict an unmarried one. -/
example : notBarredBy41004 true false = false ∧ notBarredBy41004 false false = true := by decide

namespace CaseLaw

/-- `Home.notOtherwiseEntitled` and `s41002a` (ignored for a family). -/
def notOtherwiseEntitledScope : OpenQuestion where
  sections := [(.PR, "41.002"), (.PR, "41.005")]
  question := "In § 41.002(a), does 'not otherwise entitled to a homestead' qualify only \
    'a single, adult person', or also 'a family'?"
  assumed := "Only a single adult, as (b)(2) and § 41.005(b), (c)(2) place it \
    (`s41002a` gives a family 10 acres regardless)."

/-- `s41002c2`, `s41002c`, `statuteLimit` and the theorems built on them. -/
def municipalProvisionScope : OpenQuestion where
  sections := [(.PR, "41.002")]
  question := "In § 41.002(c)(2), does 'provided by a municipality or under contract to a \
    municipality' qualify only the services listed in (A)-(E), or also police and fire protection?"
  assumed := "Only (A)-(E); police and fire protection may come from any provider (`s41002c2`)."

/-- `statuteLimit`, `third_service_flips`. -/
def urbanTestExclusive : OpenQuestion where
  sections := [(.PR, "41.002")]
  question := "Is § 41.002(c) ('considered to be urban if') the whole test, so that a homestead \
    failing (c)(1) or (c)(2) is used for the purposes of a rural home under (b)?"
  assumed := "Yes: `statuteLimit` reads (c) as 'if and only if', taking rural use whenever (c) fails."

/-- `s41001aBurial`. -/
def burialLotNotHomestead : OpenQuestion where
  sections := [(.PR, "41.001")]
  question := "Under § 41.001(a), can any creditor reach a burial lot that is not homestead \
    property, given that the exception names only 'encumbrances properly fixed on homestead property'?"
  assumed := "No: such a lot is exempt from every creditor's claim (`s41001aBurial false _ = false`)."

/-- `s41001c`. -/
def proceedsPeriodBounds : OpenQuestion where
  sections := [(.PR, "41.001"), (.GV, "311.014")]
  question := "Does § 41.001(c)'s protection 'for six months after the date of sale' cover the \
    date of sale itself and the last day of the six-month period computed under § 311.014(c)?"
  assumed := "Both, inclusive: protected from the date of sale through the period's last day (`s41001c`)."

/-- `s41001a`'s `timing` (`Timing.attachedBeforeHomestead`). -/
def priorEncumbrance : OpenQuestion where
  sections := [(.PR, "41.001"), (.CN, "16.50")]
  question := "Does the homestead exemption of § 41.001(a), which excepts 'encumbrances \
    properly fixed on homestead property', reach a lien that had attached before the property \
    became homestead?"
  assumed := "No: such a lien may be enforced whether or not § 41.001(b) lists what it secures \
    (`s41001a` with a `Timing` whose lien attached first)."

def priorEncumbrance_ruling : Ruling priorEncumbrance where
  citation := "Inwood North Homeowners' Ass'n v. Harris, 736 S.W.2d 632, 635 (Tex. 1987)"
  opinion := 1621057
  court := .highest
  words := "when the property has not become a homestead at the execution of the mortgage, \
    deed of trust or other lien, the homestead protections have no application even if the \
    property later becomes a homestead"
  holding := "A lien that attached before the property became homestead is not defeated by the \
    homestead claim; the assessment lien of a declaration recorded before the owners took title \
    could be foreclosed."
  changed := true
  currency := "The dissent quotes § 41.001(a) (Supp. 1987) with the same exception, 'except for \
    encumbrances properly fixed on homestead property', and today's Const. art. XVI, § 50(c) \
    still speaks of a lien 'on the homestead'. § 41.001 was amended in 1993, 1995, 1997 and 2001; \
    those amending texts were not compared. Property Code § 209.009 (added 2001) separately bars \
    some association foreclosures."

theorem notOtherwiseEntitledScope_settled : Settled notOtherwiseEntitledScope := sorry
theorem municipalProvisionScope_settled : Settled municipalProvisionScope := sorry
theorem urbanTestExclusive_settled : Settled urbanTestExclusive := sorry
theorem burialLotNotHomestead_settled : Settled burialLotNotHomestead := sorry
theorem proceedsPeriodBounds_settled : Settled proceedsPeriodBounds := sorry

end CaseLaw

end TxLaw.Rules.PR.HomesteadSize
