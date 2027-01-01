import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code §§ 16.024–16.026, 16.030–16.032: adverse possession

How long an owner has to sue to recover land held by an adverse possessor,
how much land the 10-year statute reaches, and what the possessor gets when
the owner's suit is barred. Written from the official text as downloaded
(current through 2025):
§ 16.024 (3 years, title or color of title), § 16.025 (5 years, cultivation,
taxes and a duly registered deed that is not a quitclaim or forged), § 16.026
(10 years, and the 160-acre rule), § 16.030 (full title; never land dedicated
to public use), §§ 16.031(b) and 16.032 (when an owner of surrounding or
adjoining land does not have the possession § 16.026 describes) and § 16.061(a)
(none of these bars the state or a political subdivision), with the § 16.021
definitions as far as these need. A possessor may meet several periods; the
shortest controls (`barred_iff_shortest`).

Recorded choices (each also under `CaseLaw` at the end):
* § 16.021(2)(A): the honesty qualifier is read to attach only to "a similar
  defect" (`colorOfTitle`).
* § 16.026(b): possession without a title instrument is taken to reach the
  acres claimed, up to the cap, even beyond the land actually occupied
  (`extent26`; the other reading is `extent26Occupied`).
* § 16.026(c): "duly registered" and "that fixes the boundaries" both read to
  reach deed and memorandum alike (`c26`).
* § 16.026(b), (c): a deed outside (c) is still a "title instrument", so (b)'s
  cap does not apply and possession is the land actually appropriated (`extent26`).
* § 16.030(a) and (b) collide for land dedicated to public use; (b) is read as
  the exception under Gov't Code § 311.026(b) (`s030_a_and_b_collide`).
* §§ 16.031(b), 16.032: possession that is not peaceable and adverse "as
  described by Section 16.026" loses the 10-year statute only, not the 3- and
  5-year ones (`s026a`, `five_without_ten`).

Inputs, not decided here: whether possession is "peaceable" and "adverse"
(§ 16.021(1), (3)), apart from §§ 16.031(b) and 16.032; whether a fence is
"substantial" and possession "actual" (§ 16.032(1), (3)); whether a defect
"does not want of intrinsic fairness or honesty" (§ 16.021(2)(A)); when the
cause of action accrues; what land is
"dedicated to public use"; whether the plaintiff is "this state or a political
subdivision" (§ 16.061(a)).

Not modelled: legal disability (§ 16.022); tacking (§ 16.023); the suspension
of limitations for 12 months after a death (§ 16.062) and during absence from
the state (§ 16.063), which the caller takes out of `Elapsed`; § 16.031(a) (a
fence around surrounding land does not enclose an interior tract, which the
caller applies in counting `enclosedAcres`); the 15-year
combined period for cotenant heirs (§ 16.0265), which is also a bar "under this
chapter"; the 25-year periods (§§ 16.027, 16.028, cited elsewhere); the
extent of land acquired under §§ 16.024 and 16.025, which those sections do
not state; Gov't Code § 311.014(b), which moves a last day that falls on a
weekend or holiday. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.AdversePossessionPeriods

/-! ## 1. Types -/

/-- The possessor's chain of transfers, as § 16.021(2) and (4) sort it. -/
inductive Chain where
  /-- No chain that is title (§ 16.021(4)) or color of title (§ 16.021(2)):
  no chain at all, or, for example, a deed from a stranger to the title. -/
  | neither
  /-- § 16.021(4): "a regular chain of transfers ... from or under the sovereignty of the soil". -/
  | regular
  /-- § 16.021(2)(A): not regular "because of a muniment that is not properly recorded". -/
  | unrecordedMuniment
  /-- § 16.021(2)(A): not regular because of a muniment that "is only in writing". -/
  | onlyInWriting
  /-- § 16.021(2)(A): not regular "because of a similar defect"; `honest` is
  whether the defect "does not want of intrinsic fairness or honesty". -/
  | similarDefect (honest : Bool)
  /-- § 16.021(2)(B): "based on a certificate of headright, land warrant, or land scrip". -/
  | headright
  deriving DecidableEq, Repr

/-- The kinds of deed § 16.025(b) singles out. -/
inductive DeedKind where
  | ordinary
  /-- "a quitclaim deed" -/
  | quitclaim
  /-- "a forged deed" -/
  | forged
  /-- "a deed executed under a forged power of attorney" -/
  | forgedPowerOfAttorney
  deriving DecidableEq, Repr

/-- What fences the tract off from the possessor's surrounding or adjoining land. -/
inductive Separation where
  | unfenced
  /-- "a fence" that is not a substantial one. § 16.031(b)(1) -/
  | fence
  /-- "a substantial fence". § 16.032(1) -/
  | substantialFence
  deriving DecidableEq, Repr

/-- The instrument, if any, under which the possessor claims. -/
structure Instrument where
  /-- A deed, rather than some "other memorandum of title". § 16.025(a)(3), § 16.026(c) -/
  isDeed : Bool := true
  /-- "duly registered". § 16.025(a)(3), § 16.026(c) -/
  registered : Bool := false
  /-- The instrument "fixes the boundaries of the possessor's claim". § 16.026(c) -/
  fixesBoundaries : Bool := false
  /-- Acres within "the boundaries specified in the instrument". § 16.026(c) -/
  boundaryAcres : Nat := 0
  /-- Quitclaim, forged, or under a forged power of attorney. § 16.025(b) -/
  kind : DeedKind := .ordinary
  deriving DecidableEq, Repr

/-- What §§ 16.024–16.026, 16.030–16.032 and 16.061 ask about the possessor and
the land. -/
structure Facts where
  /-- "an actual and visible appropriation ... under a claim of right that is
  inconsistent with and is hostile to the claim of another". § 16.021(1) -/
  adverse : Bool := true
  /-- "continuous and ... not interrupted by an adverse suit". § 16.021(3) -/
  peaceable : Bool := true
  /-- The chain of transfers. § 16.024 ("title or color of title") -/
  chain : Chain := .neither
  /-- "cultivates, uses, or enjoys the property". § 16.025(a)(1), § 16.026(a) -/
  cultivatesUsesEnjoys : Bool := false
  /-- "pays applicable taxes on the property". § 16.025(a)(2) -/
  paysTaxes : Bool := false
  /-- The instrument claimed under; `none` is "without a title instrument".
  § 16.025(a)(3), (b); § 16.026(b), (c) -/
  instrument : Option Instrument := none
  /-- Acres of the tract the possessor claims, whether or not occupied. § 16.026(b) -/
  claimedAcres : Nat := 0
  /-- Acres under "actual and visible appropriation" (§ 16.021(1)), the land
  actually occupied, including improvements. Taken to be within the claim. § 16.026(b) -/
  occupiedAcres : Nat := 0
  /-- "the number of acres actually enclosed". § 16.026(b) -/
  enclosedAcres : Nat := 0
  /-- The land is a tract "entirely surrounded" by land the possessor owns or
  claims: an "interior tract". § 16.031 -/
  surroundsTract : Bool := false
  /-- Fenced acres adjoining the land that the possessor owns or claims. § 16.032 -/
  adjoiningFencedAcres : Nat := 0
  /-- §§ 16.031(b)(1), 16.032(1) -/
  separation : Separation := .unfenced
  /-- Acres in the whole "interior tract" or "land". §§ 16.031(b)(2), 16.032(2) -/
  tractAcres : Nat := 0
  /-- Acres of it "cultivated and used for agricultural purposes" or used for
  "manufacturing purposes". §§ 16.031(b)(2), 16.032(2) -/
  workedAcres : Nat := 0
  /-- "there is actual possession of the land". § 16.032(3) -/
  actualPossession : Bool := false
  /-- "real property dedicated to public use". § 16.030(b) -/
  dedicatedToPublicUse : Bool := false
  /-- The owner suing is "this state or a political subdivision of the state". § 16.061(a) -/
  plaintiffIsStateOrSubdivision : Bool := false
  deriving DecidableEq, Repr

/-- The time that has run from "the day the cause of action accrues" to the day
suit is brought: whole years (a year is "12 consecutive months", Gov't Code
§ 311.005(12)) and the days past the last anniversary, which are fewer than a
year; the invariant keeps one span from being written two ways. The caller
leaves out any time the running was suspended, which is not computed here
(§ 16.062: for 12 months after a death, or until an executor or administrator
qualifies, if sooner; § 16.063: absence from this state). -/
structure Elapsed where
  years : Nat
  extraDays : Nat := 0
  extraDays_lt : extraDays < 366 := by omega
  deriving DecidableEq

/-! ## 2. The text, clause by clause -/

/-- The common element of every period: "held ... in peaceable and adverse
possession". §§ 16.021(1), (3); 16.024; 16.025(a); 16.026(a). -/
def peaceableAdverse (f : Facts) : Bool := f.peaceable && f.adverse

/-- § 16.021(2): "color of title" — (A) a chain "not regular because of a
muniment that is not properly recorded or is only in writing or because of a
similar defect that does not want of intrinsic fairness or honesty", or (B) a
headright certificate, land warrant or land scrip. **A choice:** the honesty
qualifier is read to attach to "a similar defect" only, its nearest
antecedent; an unrecorded or only-written muniment is color of title as such.
See `CaseLaw.honestyQualifierReach`. -/
def colorOfTitle : Chain → Bool
  | .unrecordedMuniment => true
  | .onlyInWriting => true
  | .similarDefect honest => honest
  | .headright => true
  | _ => false

/-- § 16.021(4): "title" — "a regular chain of transfers". -/
def title : Chain → Bool
  | .regular => true
  | _ => false

/-- "Not later than N years after the day the cause of action accrues": suit
brought on the N-th anniversary is in time, a day later is not. Last day
included, as Gov't Code § 311.014(a) and (c) count periods. -/
def timely (n : Nat) (e : Elapsed) : Bool :=
  e.years < n || (e.years == n && e.extraDays == 0)

/-- The suit came too late for an N-year period. -/
def barredAfter (n : Nat) (e : Elapsed) : Bool := !timely n e

/-- § 16.024: possession "under title or color of title"; three years. -/
def s024 (f : Facts) : Bool := peaceableAdverse f && (title f.chain || colorOfTitle f.chain)

/-- § 16.025(a)(1): "cultivates, uses, or enjoys the property". -/
def a1 (f : Facts) : Bool := f.cultivatesUsesEnjoys

/-- § 16.025(a)(2): "pays applicable taxes on the property". -/
def a2 (f : Facts) : Bool := f.paysTaxes

/-- § 16.025(a)(3): "claims the property under a duly registered deed". -/
def a3 (f : Facts) : Bool :=
  match f.instrument with
  | some i => i.isDeed && i.registered
  | none => false

/-- § 16.025(b): "does not apply to a claim based on a quitclaim deed, a forged
deed, or a deed executed under a forged power of attorney". -/
def s025b (f : Facts) : Bool :=
  match f.instrument with
  | some i => i.kind != .ordinary
  | none => false

/-- § 16.025: (a)(1)–(3) all met, and (b) does not exclude the claim; five years. -/
def s025 (f : Facts) : Bool := peaceableAdverse f && a1 f && a2 f && a3 f && !s025b f

/-- §§ 16.031(b)(2), 16.032(2): "at least one-tenth" of the tract is cultivated
and used for agriculture, or used for manufacturing. -/
def tenthWorked (f : Facts) : Bool := 0 < f.tractAcres && f.tractAcres ≤ 10 * f.workedAcres

/-- § 16.031(b): possession of an interior tract by the surrounding owner or
claimant "is not peaceable and adverse possession as described by Section
16.026 unless" (1) it is separated by a fence or (2) a tenth of it is worked.
`true`: the exclusion applies. -/
def s031b (f : Facts) : Bool :=
  f.surroundsTract && !(f.separation != .unfenced || tenthWorked f)

/-- § 16.032: possession "by a person owning or claiming 5,000 or more fenced
acres that adjoin the land is not peaceable and adverse as described by Section
16.026 unless" (1) a substantial fence separates it, (2) a tenth of it is worked
or (3) there is actual possession. `true`: the exclusion applies. -/
def s032 (f : Facts) : Bool :=
  5000 ≤ f.adjoiningFencedAcres &&
    !(f.separation == .substantialFence || tenthWorked f || f.actualPossession)

/-- § 16.026(a): possession by one "who cultivates, uses, or enjoys the property";
10 years. §§ 16.031(b) and 16.032 take some possession out of it. **A choice:**
they are applied here only, not to §§ 16.024 and 16.025; see
`CaseLaw.exclusionReach`. -/
def s026a (f : Facts) : Bool :=
  peaceableAdverse f && f.cultivatesUsesEnjoys && !s031b f && !s032 f

/-- § 16.026(b): the cap "without a title instrument" — "limited ... to 160
acres ... unless the number of acres actually enclosed exceeds 160", in which
case it "extends to the real property actually enclosed". -/
def b26limit (enclosed : Nat) : Nat := if 160 < enclosed then enclosed else 160

/-- § 16.026(c): "a duly registered deed or other memorandum of title that
fixes the boundaries". **A choice:** "duly registered" is read to reach the
"other memorandum" too, and "that fixes the boundaries" to reach the deed;
see `CaseLaw.registeredReach`. -/
def c26 (i : Instrument) : Bool := i.registered && i.fixesBoundaries

/-- How far § 16.026 possession extends, in acres.

Without a title instrument, (b). **A choice:** possession is taken to reach the
acres claimed, up to the cap, even beyond the land actually occupied; the text
only states a cap. See `CaseLaw.constructiveReach`, and `extent26Occupied`.

Under an instrument within (c), "the boundaries specified in the instrument".

Under an instrument outside (c) (unregistered, or fixing no boundaries),
neither (b) nor (c) extends possession, so it is what § 16.021(1) defines, "an
actual and visible appropriation". **A choice:** such a deed is still a "title
instrument", so (b)'s 160-acre cap does not apply. See
`CaseLaw.titleInstrumentMeaning`. -/
def extent26 (f : Facts) : Nat :=
  match f.instrument with
  | none => min f.claimedAcres (b26limit f.enclosedAcres)
  | some i => if c26 i then i.boundaryAcres else f.occupiedAcres

/-- The other reading of (b), for comparison: possession without a title
instrument is the land actually occupied, cut down to the cap. -/
def extent26Occupied (f : Facts) : Nat :=
  min f.occupiedAcres (b26limit f.enclosedAcres)

/-- The shortest period whose facts are met, in years. -/
def shortest (f : Facts) : Option Nat :=
  if s024 f then some 3 else if s025 f then some 5 else if s026a f then some 10 else none

/-- The suit is too late under one of §§ 16.024–16.026, whoever brings it. -/
def barredByPeriods (f : Facts) (e : Elapsed) : Bool :=
  (s024 f && barredAfter 3 e) || (s025 f && barredAfter 5 e) || (s026a f && barredAfter 10 e)

/-- § 16.061(a): a right of action of "this state or a political subdivision"
is "not barred by" §§ 16.021–16.028 or 16.030–16.032. -/
def s061a (f : Facts) : Bool := f.plaintiffIsStateOrSubdivision

/-- The owner's suit "is barred under this chapter" (§ 16.030(a)), by any of
§§ 16.024–16.026, unless § 16.061(a) saves it. -/
def barred (f : Facts) (e : Elapsed) : Bool := !s061a f && barredByPeriods f e

/-- § 16.030(a): if the action is barred, the possessor "has full title,
precluding all claims". -/
def s030a (f : Facts) (e : Elapsed) : Bool := barred f e

/-- § 16.030(b): "may not acquire through adverse possession any right or title
to real property dedicated to public use". -/
def s030b (f : Facts) : Bool := f.dedicatedToPublicUse

/-- Title by adverse possession. (b) is the specific provision and prevails
over (a) as its exception (Gov't Code § 311.026(b), applied by CPRC § 1.002);
a standard rule of construction, so recorded here rather than left open. -/
def acquiresTitle (f : Facts) (e : Elapsed) : Bool := s030a f e && !s030b f

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CP, "16.021"), (.CP, "16.022"), (.CP, "16.023"), (.CP, "16.024"), (.CP, "16.025"),
   (.CP, "16.026"), (.CP, "16.0265"), (.CP, "16.030"), (.CP, "16.031"), (.CP, "16.032"),
   (.CP, "16.061"), (.CP, "16.062"), (.CP, "16.063"), (.CP, "1.002"),
   (.GV, "311.005"), (.GV, "311.014"), (.GV, "311.026")]

#guard citesExist cites

/-! ### The periods nest -/

/-- A later suit is barred under any shorter period too. -/
theorem barredAfter_mono (m n : Nat) (e : Elapsed) (h : m ≤ n) (hb : barredAfter n e = true) :
    barredAfter m e = true := by
  simp [barredAfter, timely] at *
  omega

/-- Whoever meets the 5-year statute meets the 10-year one, unless § 16.031(b) or
§ 16.032 applies: § 16.025(a)(1) repeats § 16.026(a)'s requirement. -/
theorem five_implies_ten (f : Facts) (h : s025 f = true) (hi : s031b f = false)
    (ha : s032 f = false) : s026a f = true := by
  simp [s025, s026a, a1] at *
  simp_all

/-- A consequence of the choice in `s026a`: a surrounding owner with a registered
deed who pays the taxes on an unfenced, grazed interior tract meets the 5-year
statute and not the 10-year one. -/
theorem five_without_ten : ∃ f : Facts, s025 f = true ∧ s026a f = false :=
  ⟨{ cultivatesUsesEnjoys := true, paysTaxes := true,
     instrument := some { registered := true }, surroundsTract := true }, by decide⟩

/-- The 3-year statute does not need cultivation, use or enjoyment, which both
the 5- and 10-year statutes demand. -/
theorem three_needs_no_cultivation :
    ∃ f : Facts, s024 f = true ∧ s025 f = false ∧ s026a f = false :=
  ⟨{ chain := .similarDefect true }, by decide⟩

/-- The 5-year statute does not need title or color of title: a registered
deed from a stranger to the title (chain `.neither`) is enough. -/
theorem five_needs_no_color :
    ∃ f : Facts, s025 f = true ∧ s024 f = false :=
  ⟨{ cultivatesUsesEnjoys := true, paysTaxes := true,
     instrument := some { registered := true } }, by decide⟩

/-- Stronger facts, shorter bar: meeting § 16.025 means waiting at most 5 years,
meeting § 16.026 at most 10. -/
theorem stronger_facts_shorter_bar (f : Facts) :
    (s025 f = true → ∃ n, shortest f = some n ∧ n ≤ 5) ∧
    (s026a f = true → ∃ n, shortest f = some n ∧ n ≤ 10) := by
  constructor <;> intro h <;> unfold shortest <;> (repeat' split) <;> simp_all

/-- Under §§ 16.024–16.026 the shortest period met is the one that controls. -/
theorem periods_iff_shortest (f : Facts) (e : Elapsed) :
    barredByPeriods f e = true ↔ ∃ n, shortest f = some n ∧ barredAfter n e = true := by
  have h53 := barredAfter_mono 3 5 e (by omega)
  have h105 := barredAfter_mono 5 10 e (by omega)
  unfold barredByPeriods shortest
  revert h53 h105
  cases s024 f <;> cases s025 f <;> cases s026a f <;> simp only [ite_true, ite_false,
    Bool.false_eq_true, Bool.true_and, Bool.false_and, Bool.false_or, Bool.or_false,
    Option.some.injEq, exists_eq_left', reduceCtorEq, false_and, exists_false] <;>
    cases barredAfter 3 e <;> cases barredAfter 5 e <;> cases barredAfter 10 e <;> simp

/-- § 16.030(a) needs only that the action be barred "under this chapter":
the suit is barred exactly when § 16.061(a) does not save it and it came after
the shortest period the possessor meets. -/
theorem barred_iff_shortest (f : Facts) (e : Elapsed) :
    barred f e = true ↔
      s061a f = false ∧ ∃ n, shortest f = some n ∧ barredAfter n e = true := by
  simp only [barred, Bool.and_eq_true, Bool.not_eq_true', periods_iff_shortest]

/-- Without peaceable and adverse possession no period runs. -/
theorem nothing_without_peaceable_adverse (f : Facts) (e : Elapsed)
    (h : peaceableAdverse f = false) : barred f e = false := by
  simp [barred, barredByPeriods, s024, s025, s026a, h]

/-! ### The deeds § 16.025(b) excludes -/

/-- **An excluded deed falls back to 10 years.** A possessor who cultivates,
pays the taxes and holds a duly registered deed, with no color of title, waits
10 years exactly when the deed is quitclaim or forged, and 5 exactly when not. -/
theorem excluded_deed_falls_back (k : DeedKind) :
    let f : Facts := { cultivatesUsesEnjoys := true, paysTaxes := true,
                       instrument := some { registered := true, kind := k } }
    (shortest f = some 10 ↔ k ≠ .ordinary) ∧ (shortest f = some 5 ↔ k = .ordinary) := by
  cases k <;> decide

/-- § 16.025(b) says "This section does not apply"; it does not reach § 16.024.
A quitclaim deed in a chain that is color of title keeps the 3-year period.
(Whether a given quitclaim is color of title is § 16.021(2), an input here.) -/
theorem quitclaim_exclusion_stops_at_five :
    let f : Facts := { chain := .similarDefect true,
                       instrument := some { registered := true, kind := .quitclaim } }
    s025b f = true ∧ shortest f = some 3 := by decide

/-- An unregistered deed does not get 5 years, however good the other facts. -/
theorem unregistered_deed_no_five (f : Facts) (i : Instrument)
    (hi : f.instrument = some i) (hr : i.registered = false) : s025 f = false := by
  simp [s025, a3, hi, hr]

/-! ### The 160-acre rule -/

/-- The § 16.026(b) cap is the larger of the enclosure and 160 acres. -/
theorem b26limit_eq_max (n : Nat) : b26limit n = max n 160 := by
  unfold b26limit
  split <;> omega

/-- More enclosure never lowers the cap, and the cap never falls below 160 or
below the enclosure. There is no step at 160: 160 enclosed and 161 enclosed
give caps of 160 and 161. -/
theorem b26limit_monotone (m n : Nat) (h : m ≤ n) :
    b26limit m ≤ b26limit n ∧ 160 ≤ b26limit n ∧ n ≤ b26limit n := by
  simp only [b26limit_eq_max]
  omega

/-- A consequence of the (b) choice in `extent26`, not a finding: without a
title instrument, a possessor whose claim covers the enclosure gets at least
the enclosure or 160 acres, whichever is less, and never more than is claimed. -/
theorem extent_bounds (f : Facts) (hn : f.instrument = none)
    (hc : f.enclosedAcres ≤ f.claimedAcres) :
    min f.enclosedAcres 160 ≤ extent26 f ∧ extent26 f ≤ f.claimedAcres := by
  simp only [extent26, hn, b26limit_eq_max]
  omega

/-- Without a title instrument, more enclosure never means less land. -/
theorem extent_monotone_in_enclosure (f : Facts) (n : Nat) (hn : f.instrument = none)
    (h : f.enclosedAcres ≤ n) :
    extent26 f ≤ extent26 { f with enclosedAcres := n } := by
  simp only [extent26, hn, b26limit_eq_max]
  omega

/-- **The (b) choice matters.** The two readings of (b) agree on the cap, and
the chosen one never gives less than the occupied-land reading when the land
occupied is within the claim; but for 300 acres claimed, 40 occupied and none
enclosed, one gives 160 acres and the other 40. -/
theorem constructive_reach_matters :
    (∀ f : Facts, f.instrument = none → f.occupiedAcres ≤ f.claimedAcres →
      extent26Occupied f ≤ extent26 f) ∧
    (let f : Facts := { claimedAcres := 300, occupiedAcres := 40 }
     extent26 f = 160 ∧ extent26Occupied f = 40) := by
  refine ⟨fun f hn ho => ?_, by decide⟩
  simp only [extent26, extent26Occupied, hn, b26limit_eq_max]
  omega

/-- **The "title instrument" choice matters.** A possessor who occupies 200
acres, none enclosed, under an unregistered deed: if that deed is a title
instrument (the choice), (c) does not reach it and possession is the 200
acres occupied; if it were not, (b) would cap the possession at 160. -/
theorem title_instrument_matters :
    let f : Facts := { cultivatesUsesEnjoys := true, claimedAcres := 200,
                       occupiedAcres := 200, instrument := some {} }
    s026a f = true ∧ extent26 f = 200 ∧
      extent26Occupied f = 160 ∧ extent26 { f with instrument := none } = 160 := by
  decide

/-! ### Title, public land, and the state -/

/-- § 16.030(a) and (b), read literally, collide: a barred suit over land
dedicated to public use gives "full title" under (a) and no title under (b).
`acquiresTitle` takes (b) as the exception. -/
theorem s030_a_and_b_collide :
    ∃ f e, s030a f e = true ∧ s030b f = true ∧ acquiresTitle f e = false :=
  ⟨{ cultivatesUsesEnjoys := true, dedicatedToPublicUse := true }, { years := 30 }, by decide⟩

/-- Title passes exactly when the plaintiff is not the state or a political
subdivision (§ 16.061(a)), the land is not dedicated to public use
(§ 16.030(b)), and suit came after the shortest period the possessor meets. -/
theorem title_iff (f : Facts) (e : Elapsed) :
    acquiresTitle f e = true ↔
      s061a f = false ∧ f.dedicatedToPublicUse = false ∧
        ∃ n, shortest f = some n ∧ barredAfter n e = true := by
  simp only [acquiresTitle, s030a, s030b, Bool.and_eq_true, Bool.not_eq_true',
    barred_iff_shortest]
  constructor
  · rintro ⟨⟨h1, h2⟩, h3⟩; exact ⟨h1, h3, h2⟩
  · rintro ⟨h1, h3, h2⟩; exact ⟨⟨h1, h2⟩, h3⟩

/-- § 16.061(a) and § 16.030(b) protect different land; neither contains the
other. A city's undedicated land is saved by § 16.061(a) alone; a private
owner's land dedicated to public use is saved by § 16.030(b) alone, though the
private owner's suit is barred. -/
theorem s061_and_s030b_independent :
    (let f : Facts := { cultivatesUsesEnjoys := true, plaintiffIsStateOrSubdivision := true }
     f.dedicatedToPublicUse = false ∧ barred f { years := 30 } = false ∧
       acquiresTitle f { years := 30 } = false) ∧
    (let f : Facts := { cultivatesUsesEnjoys := true, dedicatedToPublicUse := true }
     s061a f = false ∧ barred f { years := 30 } = true ∧
       acquiresTitle f { years := 30 } = false) := by
  decide

/-! ### Worked cases -/

-- A suit on the third anniversary is in time; one day later it is barred.
example : barredAfter 3 { years := 3 } = false := by decide
example : barredAfter 3 { years := 3, extraDays := 1 } = true := by decide
-- Color of title, suit four years after accrual: barred; title passes.
example : acquiresTitle { chain := .headright } { years := 4 } = true := by decide
-- An unrecorded muniment is color of title; a dishonest similar defect is not.
example : s024 { chain := .unrecordedMuniment } = true ∧
    s024 { chain := .similarDefect false } = false := by decide
/-- Cultivation and taxes under a registered warranty deed. -/
def deeded : Facts :=
  { cultivatesUsesEnjoys := true, paysTaxes := true, instrument := some { registered := true } }

-- Suit after six years: barred under § 16.025; title passes.
example : acquiresTitle deeded { years := 6 } = true := by decide
-- The same suit brought by a county: § 16.061(a) saves it.
example : acquiresTitle { deeded with plaintiffIsStateOrSubdivision := true }
    { years := 6 } = false := by decide
-- The same under a forged deed: § 16.025 is out, and six years is short of ten.
example : acquiresTitle { deeded with instrument := some { registered := true, kind := .forged } }
    { years := 6 } = false := by decide
-- 300 acres claimed, 200 enclosed, no deed: possession reaches the 200 enclosed.
example : extent26 { claimedAcres := 300, enclosedAcres := 200 } = 200 := by decide
-- 300 acres claimed, 40 enclosed, no deed: the 160-acre cap.
example : extent26 { claimedAcres := 300, enclosedAcres := 40 } = 160 := by decide
/-- A registered deed describing 500 acres. -/
def deed500 : Instrument := { registered := true, fixesBoundaries := true, boundaryAcres := 500 }
-- Under it, possession extends to its boundaries, beyond the 120 acres occupied.
example : extent26 { instrument := some deed500, occupiedAcres := 120 } = 500 := by decide

/-! ### Surrounding and adjoining owners (§§ 16.031(b), 16.032) -/

/-- A surrounding owner who grazes an unfenced 100-acre interior tract. -/
def interior : Facts :=
  { cultivatesUsesEnjoys := true, surroundsTract := true, tractAcres := 100 }

-- Eleven years give nothing, until there is a fence or 10 of the 100 acres are worked.
example : barred interior { years := 11 } = false ∧
    acquiresTitle interior { years := 11 } = false := by decide
example : acquiresTitle { interior with separation := .fence } { years := 11 } = true := by decide
example : acquiresTitle { interior with workedAcres := 10 } { years := 11 } = true ∧
    acquiresTitle { interior with workedAcres := 9 } { years := 11 } = false := by decide

/-- An owner of 5,000 adjoining fenced acres who grazes 100 acres of another's land. -/
def adjoining : Facts :=
  { cultivatesUsesEnjoys := true, adjoiningFencedAcres := 5000, tractAcres := 100 }

-- An ordinary fence is not enough here; a substantial one, a worked tenth or
-- actual possession is. At 4,999 acres § 16.032 does not apply.
example : acquiresTitle adjoining { years := 11 } = false ∧
    acquiresTitle { adjoining with separation := .fence } { years := 11 } = false := by decide
example : acquiresTitle { adjoining with separation := .substantialFence } { years := 11 } = true ∧
    acquiresTitle { adjoining with workedAcres := 10 } { years := 11 } = true ∧
    acquiresTitle { adjoining with actualPossession := true } { years := 11 } = true ∧
    acquiresTitle { adjoining with adjoiningFencedAcres := 4999 } { years := 11 } = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `colorOfTitle`, and so `s024`, depends on this. -/
def honestyQualifierReach : OpenQuestion where
  sections := [(.CP, "16.021")]
  question := "In § 16.021(2)(A), does \"that does not want of intrinsic fairness or honesty\" \
    qualify only \"a similar defect\", or also a muniment \"not properly recorded\" or \
    \"only in writing\"?"
  assumed := "Only \"a similar defect\": `colorOfTitle` treats an unrecorded or only-written \
    muniment as color of title without asking about honesty."

/-- `extent26` (no instrument), `extent_bounds` and `constructive_reach_matters` depend on this. -/
def constructiveReach : OpenQuestion where
  sections := [(.CP, "16.026")]
  question := "Under § 16.026(b), when a possessor without a title instrument actually \
    occupies or encloses fewer than 160 acres of a larger tract claimed, does peaceable and \
    adverse possession extend beyond the land actually occupied, up to 160 acres of the tract?"
  assumed := "Yes: `extent26` gives the acres claimed, capped at the larger of 160 and the \
    acres enclosed, rather than `extent26Occupied`."

/-- `c26`, and so `extent26` for instruments, depends on this. -/
def registeredReach : OpenQuestion where
  sections := [(.CP, "16.026")]
  question := "In § 16.026(c), does \"duly registered\" qualify \"other memorandum of title\" \
    as well as \"deed\", and does \"that fixes the boundaries\" qualify the deed as well as the \
    memorandum?"
  assumed := "Both: `c26` requires the instrument to be registered and to fix boundaries."

/-- `extent26` (instrument outside (c)) and `title_instrument_matters` depend on this. -/
def titleInstrumentMeaning : OpenQuestion where
  sections := [(.CP, "16.026")]
  question := "Is an unregistered deed, or one that fixes no boundaries, a \"title \
    instrument\" for § 16.026(b), so that the 160-acre cap does not apply to possession \
    under it?"
  assumed := "Yes: `extent26` gives the land actually appropriated (§ 16.021(1)), uncapped, \
    for any instrument outside § 16.026(c)."

/-- `s026a`, and `five_without_ten`, depend on this. -/
def exclusionReach : OpenQuestion where
  sections := [(.CP, "16.024"), (.CP, "16.025"), (.CP, "16.031"), (.CP, "16.032")]
  question := "§§ 16.031(b) and 16.032 say that certain possession is not peaceable and \
    adverse \"as described by Section 16.026\". Do they also defeat the 3- and 5-year \
    statutes (§§ 16.024, 16.025)?"
  assumed := "No: only `s026a` applies them."

theorem exclusionReach_settled : Settled exclusionReach := sorry
theorem honestyQualifierReach_settled : Settled honestyQualifierReach := sorry
def constructiveReach_ruling : Ruling constructiveReach where
  citation := "W. T. Carter & Bro. v. Wells, 130 Tex. 189, 106 S.W.2d 1050 (Tex. Comm'n App. 1937, opinion adopted)"
  opinion := 3933543
  court := .highest
  words := "We are therefore in accord with the holding of the Court of Civil Appeals that the \
    survey made by Mrs. Bailey some two years before the completion of the ten-year period \
    did not constitute a suspension or abandonment of her claim to have set apart to ... her \
    160 acres including her improvements"
  holding := "A naked possessor who for ten years actually possesses less than 160 acres of a \
    larger tract, claiming an undesignated 160 acres, acquires 160 acres including the \
    improvements, to be set apart out of the tract."
  changed := false
  currency := "Construed art. 5510, R.S. 1925, the predecessor of § 16.026. The current § \
    16.026(b) keeps the limit of 160 acres including improvements unless more is actually \
    enclosed; the text of the 1989 amendment to the section (ch. 764) was not read."
theorem registeredReach_settled : Settled registeredReach := sorry
theorem titleInstrumentMeaning_settled : Settled titleInstrumentMeaning := sorry

end CaseLaw

end TxLaw.Rules.CP.AdversePossessionPeriods
