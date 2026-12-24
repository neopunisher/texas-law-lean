import TxLaw.Rules.Core

/-!
# Tax Code § 11.13: residence homestead exemption amounts

Written from the official text as downloaded (current through the 89th
Legislature, 2025: $140,000 in (b), $60,000 in (c)). Three passes:

1. **Types** – the tax being computed, what the taxing unit adopted, the claimant.
2. **The text, clause by clause** – (a)–(i), (n), (q), (r), each named after its
   subsection. Money is in cents.
3. **Statements and proofs** – what the amounts add up to, and where the words
   stop short.

What the text leaves open is stated, not settled quietly:

* (g) and (i) name the exemption under (d) but not the surviving spouse's
  exemption under (q), although (r) treats the two as different exemptions
  (`g_does_not_name_q`, `i_does_not_name_q`).
* (r) turns on *receiving* (d), so a disabled surviving spouse can be better off
  not claiming it (`r_claiming_d_can_cost`). (r) does not say "from the same
  taxing unit"; it is applied per unit here, and the two readings differ
  (`r_readings_differ`).
* (g) turns on being *eligible* for (d), so someone eligible who does not claim
  (d) loses (a) as well (`g_eligibility_not_claim`). Whether (a) comes back when
  (i) lets (d) be disregarded is not said; it does not here (`i_with_g`).
* (b) and (c) say "adult"; (d) and (n) say "individual" (`individual_is_not_adult`).
  The section does not define "adult"; it is computed from age, 18 or older
  (`Claimant.adult`, `CaseLaw.adultIsEighteen`).
* The dollar amounts can exceed the value of the home
  (`deduction_can_go_below_zero`).
* (b) names six former Education Code chapters; Education Code § 11.301, which
  it cites, names seven, and a district under former Chapter 22 has the full
  $140,000 (`former_chapter_lists_differ`). The former chapters themselves are
  repealed text, not on disk.
* (o) cites the Cooperative Association Act as Article 1396-50.01, Vernon's
  Texas Civil Statutes, which is not on disk; nothing on disk says what revised
  it (`notInCorpus`).

Not modelled: what a residence homestead is ((j), (k), (l), (o), (p)); the
adoption procedure in (d)(1)–(2) and the "before July 1" deadline in (n);
(n-1), which expires December 31, 2027; the first and last sentences of (h)
(co-owners, heir property), beyond computing one exemption per homestead; the
difference between "assessed", "appraised" and "market" value (§ 1.04(7)–(9)),
which (a), (b)–(e) and (f) respectively use; qualification dates and
applications (§§ 11.42, 11.43); tax ceilings (§ 11.26). The figures were read
against Tex. Const. art. VIII, §§ 1-a and 1-b. This is a reading aid, not legal
advice.
-/

namespace TxLaw.Rules.TX.ResidenceHomesteadExemption

/-! ## 1. Types -/

/-- Whose tax is being computed. -/
inductive Levy where
  /-- A county's tax "for the county purposes authorized in Article VIII,
  Section 1-a, of the Texas Constitution". (a), (g) -/
  | countyRoadFlood
  /-- Taxation "by a school district" as (m)(2) defines one. `formerChapter` is
  `some k` for an entity operating under former Chapter `k` of the Education
  Code "as those chapters existed on May 1, 1995" (Tax Code § 11.13(b), which
  cites Education Code § 11.301), `none` otherwise. (b), (c) -/
  | school (formerChapter : Option Nat)
  /-- Any other tax of a taxing unit (§ 1.04(12)), a county's general tax included. -/
  | other
  deriving DecidableEq, Repr

/-- The taxing unit and what it has adopted. (h) and (q) speak of "a disabled
and an elderly" exemption as two things a unit may adopt under (d), so they are
kept apart here. -/
structure TaxingUnit where
  /-- (a), (b), (c), (g) -/
  levy : Levy := .other
  /-- (d), (e): `some s` if the unit adopted the exemption for individuals 65 or
  older; `s` is the amount specified, `0` if none was. -/
  elderly : Option Cents := none
  /-- (d), (e): the same for disabled individuals. -/
  disabled : Option Cents := none
  /-- (n): the percentage adopted by the governing body, if any. -/
  percent : Option Nat := none
  deriving DecidableEq, Repr

/-- What (q) asks about a surviving spouse, for one property and one taxing unit. -/
structure Survivor where
  /-- (q): the deceased spouse's age at death, in completed years. (q) carries
  over only the exemption "under Subsection (d) for the residence homestead of
  a person 65 or older", not the one (d) gives a disabled individual. -/
  deceasedAge : Nat
  /-- (q): the amount "of the exemption for which the deceased spouse qualified". -/
  deceasedAmount : Cents
  /-- (q)(1): "died in a year in which the deceased spouse qualified for the
  exemption": age apart, the unit had adopted it and the property was the
  deceased's residence homestead that year. -/
  diedInQualifyingYear : Bool := true
  /-- (q)(2): the surviving spouse's age "when the deceased spouse died". -/
  ageAtDeath : Nat
  /-- (q)(3): "the property was the residence homestead of the surviving spouse
  when the deceased spouse died". -/
  homesteadAtDeath : Bool := true
  /-- (q)(3): "and remains the residence homestead of the surviving spouse". -/
  remainsHomestead : Bool := true
  deriving DecidableEq, Repr

/-- The person claiming, for one residence homestead in one year. -/
structure Claimant where
  /-- (a): the claim is that of "a family". (a) gives its exemption to "a
  family or single adult", so this matters only where the claimant is not an
  adult. -/
  family : Bool := false
  /-- (m)(1): under a disability for purposes of federal disability insurance benefits. -/
  disabled : Bool := false
  /-- Age in completed years, as of whatever date eligibility is tested.
  (a)–(d) -/
  age : Nat := 40
  /-- (h), second sentence: which exemption a disabled person 65 or older
  chooses "if a taxing unit has adopted both". -/
  choosesElderly : Bool := true
  /-- (r): whether the person takes the (d) exemption they are eligible for. -/
  claimsD : Bool := true
  /-- (r): the person receives an exemption under (d) from some *other* taxing
  unit. Used only by `rAnyUnit`, the reading `r` does not adopt. -/
  receivesDElsewhere : Bool := false
  /-- (h), fourth sentence: the person already receives an exemption under this
  section for another residence homestead this year. -/
  otherHomesteadThisYear : Bool := false
  /-- (q): set if the person is a surviving spouse. -/
  survivor : Option Survivor := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

Amounts are in cents. Results are typed `Nat`, which is what Core's `Cents`
abbreviates, so that `omega` can read them. -/

/-- "An adult", (b) and (c); "single adult", (a). **A choice:** § 11.13 does
not define the word. It is read as a person who has reached "the age of
majority in this state", which "is 18 years" (Civil Practice and Remedies Code
§ 129.001); a younger person who is married or whose disabilities of minority
were removed is not counted (`CaseLaw.adultIsEighteen`). -/
def Claimant.adult (p : Claimant) : Bool := 18 ≤ p.age

/-- (a): "A family or single adult". An adult is one or belongs to the other. -/
def familyOrSingleAdult (p : Claimant) : Bool := p.family || p.adult

/-- (a): "A family or single adult is entitled to an exemption from taxation
for the county purposes authorized in Article VIII, Section 1-a ... of $3,000". -/
def a (l : Levy) (p : Claimant) : Nat :=
  if l = .countyRoadFlood && familyOrSingleAdult p then 3_000_00 else 0

/-- The former Education Code chapters named in (b). -/
def formerChaptersInB : List Nat := [17, 18, 25, 26, 27, 28]

/-- The former chapters named in Education Code § 11.301(a), which (b) cites
("as permitted by Section 11.301"). -/
def formerChaptersInEd11301 : List Nat := [17, 18, 22, 25, 26, 27, 28]

/-- (b): "An adult is entitled to exemption from taxation by a school district
of $140,000 ... except that only $5,000 of the exemption applies to an entity
operating under former Chapter 17, 18, 25, 26, 27, or 28, Education Code". -/
def b (l : Levy) (p : Claimant) : Nat :=
  match l with
  | .school ch =>
    if p.adult then
      (if ch.any (fun k => formerChaptersInB.contains k) then 5_000_00 else 140_000_00)
    else 0
  | _ => 0

/-- "disabled or is 65 or older": the test shared by (c) and (d). -/
def disabledOr65 (p : Claimant) : Bool := p.disabled || 65 ≤ p.age

/-- (c): "In addition to the exemption provided by Subsection (b), an adult who
is disabled or is 65 or older is entitled to an exemption from taxation by a
school district of $60,000". **A choice:** applied in full to a former-chapter
entity; the exception in (b) speaks only of "the exemption" in (b). -/
def c (l : Levy) (p : Claimant) : Nat :=
  match l with
  | .school _ => if p.adult && disabledOr65 p then 60_000_00 else 0
  | _ => 0

/-- (e): the amount "is $3,000 of the appraised value of the residence
homestead unless a larger amount is specified". -/
def e (specified : Nat) : Nat := if 3_000_00 < specified then specified else 3_000_00

/-- (f): "In the case of a decrease, the amount of the exemption may not be
reduced to less than $3,000 of the market value." A test on the new amount. -/
def f (newAmount : Nat) : Bool := 3_000_00 ≤ newAmount

/-- (d), for an individual 65 or older, in the amount fixed by (e). -/
def dElderly (u : TaxingUnit) (p : Claimant) : Option Nat :=
  if 65 ≤ p.age then u.elderly.map e else none

/-- (d), for a disabled individual, in the amount fixed by (e). -/
def dDisabled (u : TaxingUnit) (p : Claimant) : Option Nat :=
  if p.disabled then u.disabled.map e else none

/-- Eligible for an exemption under (d): "an individual who is disabled or is
65 or older", in a unit that adopted the exemption for that group. -/
def dEligible (u : TaxingUnit) (p : Claimant) : Bool :=
  (dElderly u p).isSome || (dDisabled u p).isSome

/-- (d), with (h), second sentence: an eligible disabled person 65 or older
"may not receive both a disabled and an elderly residence homestead exemption
from the same taxing unit in the same year but may choose either if a taxing
unit has adopted both". Zero if the person does not claim it. -/
def d (u : TaxingUnit) (p : Claimant) : Nat :=
  if !p.claimsD then 0
  else match dElderly u p, dDisabled u p with
    | some x, some y => if p.choosesElderly then x else y
    | some x, none => x
    | none, some y => y
    | none, none => 0

/-- (g): in a county that adopted (d) and levies the § 1-a tax, (a) and (d)
"may not be aggregated ... An individual who is eligible for both exemptions is
entitled to take only the exemption authorized as provided by Subsection (d)".
True when (a) is displaced. The test is eligibility, not whether (d) is claimed. -/
def g (u : TaxingUnit) (p : Claimant) : Bool :=
  u.levy = .countyRoadFlood && familyOrSingleAdult p && dEligible u p

/-- (n): "a percentage of the appraised value ... If the percentage set by the
taxing unit produces an exemption in a tax year of less than $5,000 when
applied to a particular residence homestead, the individual is entitled to an
exemption of $5,000". **A choice:** a fraction of a cent is dropped. -/
def n (u : TaxingUnit) (value : Nat) : Nat :=
  match u.percent with
  | none => 0
  | some pct => if value * pct < 5_000_00 * 100 then 5_000_00 else value * pct / 100

/-- (n), last sentence: "The percentage adopted by the taxing unit may not
exceed 20 percent." A test on the unit, not a cap applied to the amount. -/
def nLawful (u : TaxingUnit) : Bool :=
  match u.percent with
  | none => true
  | some pct => pct ≤ 20

/-- (q), opening words: the deceased spouse's exemption was the one (d) gives
"for the residence homestead of a person 65 or older". -/
def deceasedQualifiedElderly (s : Survivor) : Bool := 65 ≤ s.deceasedAge

/-- (q)(1)–(3), with the opening words of (q). -/
def qConditions (s : Survivor) : Bool :=
  deceasedQualifiedElderly s && s.diedInQualifyingYear && 55 ≤ s.ageAtDeath
    && s.homesteadAtDeath && s.remainsHomestead

/-- (r): "An individual who receives an exemption under Subsection (d) is not
entitled to an exemption under Subsection (q)." True when (q) is barred.
**A choice:** (r) is applied per taxing unit, asking only whether (d) is received
from the unit whose (q) exemption is in question; the words are not limited to
the same unit. The wider reading is `rAnyUnit`; `r_readings_differ` shows the two
part. Per unit was chosen because (q) itself is "from the same taxing unit" and
(h) treats exemptions from different units separately. -/
def r (u : TaxingUnit) (p : Claimant) : Bool := p.claimsD && dEligible u p

/-- (r) read without a unit limit: receiving (d) from any unit bars (q). -/
def rAnyUnit (u : TaxingUnit) (p : Claimant) : Bool := r u p || p.receivesDElsewhere

/-- (q): the surviving spouse "is entitled to an exemption for the same
property from the same taxing unit in an amount equal to that of the exemption
for which the deceased spouse qualified". **A choice:** the amount is the one
the deceased qualified for; the text does not say what happens if the unit
later changes or repeals its exemption under (f). -/
def q (u : TaxingUnit) (p : Claimant) : Nat :=
  match p.survivor with
  | some s => if qConditions s && !r u p then s.deceasedAmount else 0
  | none => 0

/-- Everything but (n), which alone depends on the value of the home. (c), (d)
and (n) are each "in addition to" the others; (g) displaces (a). -/
def fixedPart (u : TaxingUnit) (p : Claimant) : Nat :=
  (if g u p then 0 else a u.levy p) + b u.levy p + c u.levy p + d u p + q u p

/-- The exemptions from one unit's tax on one homestead. (h), fourth sentence:
"A person may not receive an exemption under this section for more than one
residence homestead in the same year." -/
def total (u : TaxingUnit) (p : Claimant) (value : Nat) : Nat :=
  if p.otherHomesteadThisYear then 0 else fixedPart u p + n u value

/-- (i): the assessor and collector "may disregard the exemptions authorized by
Subsection (b), (c), (d), or (n)" for a tax pledged to a debt, if (1) "prior to
adoption of the exemption, the unit pledged the taxes for the payment of a debt"
and (2) "granting the exemption would impair the obligation of the contract".
`pledged` is the day the unit pledged the taxes, `adopted` the day the
exemption was adopted. -/
def i (pledged adopted : Day) (wouldImpairContract : Bool) : Bool :=
  pledged < adopted && wouldImpairContract

/-- The exemptions from a tax pledged for payment of debt. When (i) holds, the
assessor is taken to use it, and only what (i) does not name is left: (a) and
(q). Otherwise this is `total`. One day of adoption and one finding of
impairment stand for all four exemptions (i) names; where they were adopted on
different days, `i` answers for each.
**A choice:** (g) still displaces (a) when (d) is disregarded. (g) tests
eligibility for both, and the assessor's disregard of (d) does not change
eligibility, so a person eligible for (d) has nothing left under (a) either.
The other reading, that (a) revives because (d) is not deducted, would give
`a u.levy p` in that case; the section does not say which (`i_with_g`). -/
def totalIfDisregarded (u : TaxingUnit) (p : Claimant) (value : Nat)
    (pledged adopted : Day) (wouldImpairContract : Bool) : Nat :=
  if i pledged adopted wouldImpairContract then
    (if p.otherHomesteadThisYear then 0 else (if g u p then 0 else a u.levy p) + q u p)
  else total u p value

/-- Value less exemptions (§ 1.04(10)). **A choice:** this stops at zero,
reading "$140,000 of the appraised value" as no more than the value; see
`deduction_can_go_below_zero`. -/
def taxable (u : TaxingUnit) (p : Claimant) (value : Nat) : Nat := value - total u p value

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "11.13"), (.TX, "1.04"), (.TX, "11.42"), (.TX, "11.43"), (.TX, "23.19"),
   (.ED, "11.301"), (.CN, "8.1-a"), (.CN, "8.1-b"), (.GV, "311.027"), (.BO, "1.052"),
   (.BO, "251.001"), (.BO, "251.003"), (.CP, "129.001"), (.FA, "1.104")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- **A reference with no target on disk.** (o) and § 23.19(a) cite "the
Cooperative Association Act (Article 1396-50.01, Vernon's Texas Civil
Statutes)". It is not on disk. If Business Organizations Code ch. 251 revised
the Act, Business Organizations Code § 1.052 and Government Code § 311.027
would carry the reference over, but no text on disk says it did (and § 251.003
excludes associations organized under other statutes). Not modelled. -/
def notInCorpus : List (Code × String) := [(.CV, "1396-50.01")]

-- Executable check: none of them is in the corpus.
#guard notInCorpus.all fun x => !citesExist [x]

/-- (b) names fewer former chapters than the section it cites: former Chapter 22
is in Education Code § 11.301(a), which lets a district keep operating under it,
but not in (b)'s list. As worded, a district operating under former Chapter 22
has the full $140,000, while one under former Chapter 25 has $5,000. The
chapters "as those chapters existed on May 1, 1995" are repealed text and not
on disk, so why 22 was left out cannot be checked here. -/
theorem former_chapter_lists_differ :
    b (.school (some 22)) {} = 140_000_00
      ∧ formerChaptersInEd11301.contains 22 = true
      ∧ b (.school (some 25)) {} = 5_000_00 := by decide

/-- An adult who is disabled or 65 or older has $200,000 exempt from an
ordinary school district's tax under (b) and (c): $140,000 and $60,000. -/
theorem school_total_200000 (p : Claimant) (ha : p.adult = true)
    (h : disabledOr65 p = true) :
    b (.school none) p + c (.school none) p = 200_000_00 := by
  simp [b, c, ha, h]

/-- (c) is one exemption for "an adult who is disabled or is 65 or older":
for someone 65 or older, being disabled as well changes nothing under (c). -/
theorem c_once (l : Levy) (p : Claimant) (h : 65 ≤ p.age) :
    c l { p with disabled := true } = c l { p with disabled := false } := by
  cases l <;> simp [c, disabledOr65, Claimant.adult, h]

/-- The amount (e) fixes is never below $3,000 and never below what was specified. -/
theorem e_floor (s : Nat) : 3_000_00 ≤ e s ∧ s ≤ e s := by
  unfold e
  split <;> omega

/-- (e) and (f) agree: any amount (e) can produce passes the floor in (f). -/
theorem e_meets_f (s : Nat) : f (e s) = true := by
  have := (e_floor s).1
  simp [f, this]

/-- (h), second sentence. Where a unit adopted both, a person never gets more
than the larger of the two amounts, and always less than their sum. -/
theorem h_one_of_two (u : TaxingUnit) (p : Claimant) (x y : Nat)
    (hx : u.elderly = some x) (hy : u.disabled = some y) :
    d u p ≤ max (e x) (e y) ∧ d u p < e x + e y := by
  have hx' := (e_floor x).1
  have hy' := (e_floor y).1
  unfold d dElderly dDisabled
  rw [hx, hy]
  repeat' split
  all_goals simp_all
  all_goals omega

/-- (h), third sentence: from *different* units the same person may have a
disabled exemption from one and an elderly exemption from the other. -/
example :
    let p : Claimant := { disabled := true, age := 70 }
    d { disabled := some 10_000_00 } p = 10_000_00 ∧
    d { elderly := some 12_000_00 } p = 12_000_00 := by
  decide

/-- Every exemption received under (d) is $3,000 or more: (e) and (f). -/
theorem d_at_least_3000 (u : TaxingUnit) (p : Claimant) (hc : p.claimsD = true)
    (he : dEligible u p = true) : 3_000_00 ≤ d u p := by
  have me : ∀ (o : Option Nat) (x : Nat), o.map e = some x → 3_000_00 ≤ x := by
    intro o x h
    cases o with
    | none => simp at h
    | some s =>
      simp at h
      subst h
      exact (e_floor s).1
  have h₁ : ∀ x, dElderly u p = some x → 3_000_00 ≤ x := by
    intro x h
    unfold dElderly at h
    split at h
    · exact me _ _ h
    · simp at h
  have h₂ : ∀ x, dDisabled u p = some x → 3_000_00 ≤ x := by
    intro x h
    unfold dDisabled at h
    split at h
    · exact me _ _ h
    · simp at h
  simp only [dEligible, Bool.or_eq_true] at he
  unfold d
  rw [hc]
  cases h₃ : dElderly u p <;> cases h₄ : dDisabled u p <;> simp_all <;> (try split) <;> omega

/-- (g) never leaves a claimant of (d) with less than (a) alone would give,
because the (d) amount is $3,000 or more. -/
theorem g_never_below_a (u : TaxingUnit) (p : Claimant) (hc : p.claimsD = true) :
    a u.levy p ≤ (if g u p then 0 else a u.levy p) + d u p := by
  split
  · rename_i hg
    have ha : a u.levy p ≤ 3_000_00 := by unfold a; split <;> omega
    have he : dEligible u p = true := by
      simp [g] at hg
      exact hg.2
    have := d_at_least_3000 u p hc he
    omega
  · omega

/-- (n): once a unit adopts any percentage, the exemption is at least $5,000. -/
theorem n_at_least_5000 (u : TaxingUnit) (v pct : Nat) (h : u.percent = some pct) :
    5_000_00 ≤ n u v := by
  unfold n
  rw [h]
  simp only
  split <;> omega

/-- (n): with a lawful percentage, the exemption is at most 20 percent of the
value whenever 20 percent of the value is $5,000 or more (a $25,000 home). -/
theorem n_at_most_20_percent (u : TaxingUnit) (v : Nat) (hl : nLawful u = true)
    (hv : 25_000_00 ≤ v) : n u v * 5 ≤ v := by
  unfold n
  unfold nLawful at hl
  cases hp : u.percent with
  | none => simp
  | some pct =>
    rw [hp] at hl
    have hpct : pct ≤ 20 := by simpa using hl
    have := Nat.mul_le_mul_left v hpct
    simp only
    generalize v * pct = m at *
    split <;> omega

/-- Below $25,000 the $5,000 floor gives more than 20 percent: the cap in (n)
is on "the percentage adopted", not on the exemption. A $20,000 home in a unit
that adopted 20 percent has $5,000 exempt, a quarter of its value. -/
theorem n_floor_can_exceed_20_percent :
    n { percent := some 20 } 20_000_00 = 5_000_00 ∧ 20_000_00 * 20 / 100 = 4_000_00 := by
  decide

/-- With a lawful percentage, (n) grows by no more than the value does. -/
theorem n_grows_slower (u : TaxingUnit) (v w : Nat) (h : v ≤ w) (hl : nLawful u = true) :
    n u v ≤ n u w ∧ n u w ≤ n u v + (w - v) := by
  unfold n
  unfold nLawful at hl
  cases hp : u.percent with
  | none => simp
  | some pct =>
    rw [hp] at hl
    have hpct : pct ≤ 20 := by simpa using hl
    obtain ⟨k, rfl⟩ : ∃ k, w = v + k := ⟨w - v, by omega⟩
    have hk := Nat.mul_le_mul_left k hpct
    simp only [Nat.add_mul]
    generalize v * pct = m at *
    generalize k * pct = j at *
    constructor <;> (repeat' split) <;> omega

/-- A more valuable home never has a lower taxable value, other facts held fixed. -/
theorem taxable_monotone (u : TaxingUnit) (p : Claimant) (v w : Nat) (h : v ≤ w)
    (hl : nLawful u = true) : taxable u p v ≤ taxable u p w := by
  have := n_grows_slower u v w h hl
  unfold taxable total
  split <;> omega

/-- The amounts are stated without regard to the value they come out of. A
$100,000 home has "$140,000 of the appraised value" exempt from school tax
under (b), and value less exemption is negative. `taxable` reads "of the
appraised value" as a cap and stops at zero. -/
theorem deduction_can_go_below_zero :
    ∃ (u : TaxingUnit) (p : Claimant) (v : Nat), (v : Int) - (total u p v : Int) < 0 :=
  ⟨{ levy := .school none }, {}, 100_000_00, by decide⟩

/-- **(b) and (c) say "adult"; (d) and (n) say "individual".** A disabled minor
who owns and lives in a home has nothing under (b) or (c) but takes the local
exemptions under (d) and (n). Tex. Const. art. VIII, § 1-b(e) authorizes the
percentage exemption for the homestead of an "adult", which may answer the
point for (n); the words of § 11.13 alone do not. -/
theorem individual_is_not_adult :
    ∃ (u : TaxingUnit) (p : Claimant), p.adult = false ∧ b u.levy p + c u.levy p = 0
      ∧ d u p = 10_000_00 ∧ n u 300_000_00 = 60_000_00 :=
  ⟨{ levy := .school none, disabled := some 10_000_00, percent := some 20 },
   { disabled := true, age := 16 }, by decide⟩

/-- **"Adult" is an age.** At 17 nothing under (b); at 18, $140,000. A family's
claim reaches (a) whatever the claimant's age; (b) has no such words. -/
example : b (.school none) { age := 17 } = 0 ∧ b (.school none) { age := 18 } = 140_000_00 ∧
    a .countyRoadFlood { age := 17 } = 0 ∧ a .countyRoadFlood { age := 17, family := true } = 3_000_00 ∧
    b (.school none) { age := 17, family := true } = 0 := by decide

/-- (q) carries over only the local exemption under (d), not (c); the tax
ceiling of § 11.26 is a separate matter and not modelled. A couple in a
school district that adopted $10,000 for the elderly: at 70 the owner has
$210,000 exempt; the 60-year-old surviving spouse has $150,000. -/
theorem q_carries_d_not_c :
    let u : TaxingUnit := { levy := .school none, elderly := some 10_000_00 }
    fixedPart u { age := 70 } = 210_000_00 ∧
    fixedPart u { age := 60, survivor := some { deceasedAge := 72, deceasedAmount := 10_000_00, ageAtDeath := 60 } }
      = 150_000_00 := by decide

/-- (q)(2): a surviving spouse who was 54 at the death gets nothing under (q). -/
example : q { elderly := some 10_000_00 }
    { age := 60, survivor := some { deceasedAge := 72, deceasedAmount := 10_000_00, ageAtDeath := 54 } }
      = 0 := by
  decide

/-- (q), opening words: the exemption carried over is the one for "a person 65
or older". A spouse who died at 64, having had the unit's exemption as a
disabled individual, leaves nothing under (q); one who died at 65 does. -/
example :
    let u : TaxingUnit := { elderly := some 10_000_00, disabled := some 10_000_00 }
    q u { age := 60, survivor := some { deceasedAge := 64, deceasedAmount := 10_000_00, ageAtDeath := 60 } }
      = 0 ∧
    q u { age := 60, survivor := some { deceasedAge := 65, deceasedAmount := 10_000_00, ageAtDeath := 60 } }
      = 10_000_00 := by
  decide

/-- **(g) names (a) and (d), not (q).** In a county that adopted $10,000 for the
elderly, a 70-year-old owner takes only the $10,000 against the § 1-a tax. The
60-year-old surviving spouse is not "eligible for both" (a) and (d), so on the
words has (a) and (q) together: $13,000. Whether (q) should be read as a
continuation of (d) for this purpose the section does not say; (r) speaks of
them as different exemptions. -/
theorem g_does_not_name_q :
    let u : TaxingUnit := { levy := .countyRoadFlood, elderly := some 10_000_00 }
    fixedPart u { age := 70 } = 10_000_00 ∧
    fixedPart u { age := 60, survivor := some { deceasedAge := 72, deceasedAmount := 10_000_00, ageAtDeath := 60 } }
      = 13_000_00 := by decide

/-- **(i) names (b), (c), (d) and (n), not (q).** For a tax pledged to an older
debt, the 70-year-old owner's $10,000 under (d) may be disregarded; the
surviving spouse's equal exemption under (q) is not on the list. -/
theorem i_does_not_name_q :
    let u : TaxingUnit := { elderly := some 10_000_00 }
    let pledged := date 1995 6 1
    let adopted := date 2003 1 1
    totalIfDisregarded u { age := 70 } 200_000_00 pledged adopted true = 0 ∧
    totalIfDisregarded u { age := 70 } 200_000_00 pledged adopted false = 10_000_00 ∧
    totalIfDisregarded u
      { age := 60, survivor := some { deceasedAge := 72, deceasedAmount := 10_000_00, ageAtDeath := 60 } }
      200_000_00 pledged adopted true
      = 10_000_00 := by decide

/-- (i)(1): "prior to adoption of the exemption". Taxes pledged the day before
the exemption was adopted may be collected without it; taxes pledged on the day
of adoption, or after, may not. -/
example : i (date 2002 12 31) (date 2003 1 1) true = true ∧
    i (date 2003 1 1) (date 2003 1 1) true = false ∧
    totalIfDisregarded { elderly := some 10_000_00 } { age := 70 } 200_000_00
      (date 2003 1 1) (date 2003 1 1) true = 10_000_00 := by decide

/-- (i) with (g), the recorded choice in `totalIfDisregarded`. For a § 1-a county
tax pledged to an older debt, a 70-year-old in a county with $10,000 for the
elderly has nothing exempt when (d) is disregarded, not the $3,000 under (a);
someone under 65 keeps the $3,000. -/
theorem i_with_g :
    let u : TaxingUnit := { levy := .countyRoadFlood, elderly := some 10_000_00 }
    totalIfDisregarded u { age := 70 } 200_000_00 (date 1995 6 1) (date 2003 1 1) true = 0 ∧
    totalIfDisregarded u { age := 50 } 200_000_00 (date 1995 6 1) (date 2003 1 1) true
      = 3_000_00 := by decide

/-- (g) tests eligibility, not claiming: "An individual who is eligible for both
exemptions is entitled to take only the exemption authorized as provided by
Subsection (d)". On those words, a 70-year-old in a § 1-a county that adopted
(d) who does not claim (d) has nothing exempt from that tax, where a
60-year-old has $3,000 under (a). -/
theorem g_eligibility_not_claim :
    let u : TaxingUnit := { levy := .countyRoadFlood, elderly := some 0 }
    fixedPart u { age := 70, claimsD := false } = 0 ∧
    fixedPart u { age := 60 } = 3_000_00 := by decide

/-- **Two readings of (r).** A disabled 60-year-old surviving spouse receives a
disabled-person exemption under (d) from a city. The county adopted $10,000 under
(d) only for the elderly, and the deceased spouse qualified for it. Per unit
(`r`) the county's (q) exemption is granted; read without a unit limit
(`rAnyUnit`) it is barred. -/
theorem r_readings_differ :
    let u : TaxingUnit := { elderly := some 10_000_00 }
    let s : Survivor := { deceasedAge := 72, deceasedAmount := 10_000_00, ageAtDeath := 60 }
    let p : Claimant :=
      { age := 60, disabled := true, receivesDElsewhere := true, survivor := some s }
    r u p = false ∧ rAnyUnit u p = true ∧ q u p = 10_000_00 := by decide

/-- **(r) turns on receiving (d).** A disabled 60-year-old surviving spouse, in
a unit with $3,000 for the disabled and $20,000 for the elderly, has $3,000 if
the (d) exemption is claimed and $20,000 under (q) if it is not. -/
theorem r_claiming_d_can_cost :
    let u : TaxingUnit := { disabled := some 0, elderly := some 20_000_00 }
    let s : Survivor := { deceasedAge := 72, deceasedAmount := 20_000_00, ageAtDeath := 60 }
    fixedPart u { disabled := true, age := 60, survivor := some s } = 3_000_00 ∧
    fixedPart u { disabled := true, age := 60, survivor := some s, claimsD := false }
      = 20_000_00 := by decide

/-! ### Worked cases -/

-- A 40-year-old's $350,000 home, ordinary school district, no local options: $210,000 taxable.
example : taxable { levy := .school none } {} 350_000_00 = 210_000_00 := by decide
-- The same home when the owner is 65: $150,000 taxable.
example : taxable { levy := .school none } { age := 65 } 350_000_00 = 150_000_00 := by decide
-- A disabled 70-year-old still has $60,000 under (c), not $120,000.
example : c (.school none) { disabled := true, age := 70 } = 60_000_00 := by decide
-- A former-chapter entity: $5,000 under (b).
example : b (.school (some 25)) {} = 5_000_00 := by decide
-- A city with a 10 percent exemption: $40,000 off a $400,000 home, $5,000 off a $30,000 one.
example : n { percent := some 10 } 400_000_00 = 40_000_00 := by decide
example : n { percent := some 10 } 30_000_00 = 5_000_00 := by decide
-- The § 1-a county tax, no local option: $3,000 under (a).
example : total { levy := .countyRoadFlood } {} 200_000_00 = 3_000_00 := by decide
-- A second homestead in the same year gets nothing. (h), fourth sentence.
example : total { levy := .school none } { otherHomesteadThisYear := true } 350_000_00 = 0 := by
  decide

namespace CaseLaw

/-- `Claimant.adult`, and `a`, `b`, `c`, `g` through it. -/
def adultIsEighteen : OpenQuestion where
  sections := [(.TX, "11.13"), (.CP, "129.001"), (.FA, "1.104")]
  question := "§ 11.13(a)-(c) give exemptions to an 'adult' without defining the word. Is an \
    adult a person 18 or older (the age of majority, Civil Practice and Remedies Code § 129.001), \
    and is a younger person who is married (Family Code § 1.104, 'the capacity and power of an \
    adult') or whose disabilities of minority were removed an adult for this section?"
  assumed := "An adult is a person 18 or older, and no one younger is (`Claimant.adult`)."

/-- `c`: the $60,000 is given in full by a former-chapter entity. -/
def cAtFormerChapterEntity : OpenQuestion where
  sections := [(.TX, "11.13"), (.ED, "11.301")]
  question := "Does the § 11.13(b) limit to $5,000 for an entity operating under a former \
    Education Code chapter also reduce the $60,000 exemption in (c), or does (c) apply in full?"
  assumed := "(c) applies in full; the limit in (b) speaks only of \"the exemption\" in (b) (`c`)."

/-- `b`, `formerChaptersInB`, `former_chapter_lists_differ`. -/
def formerChapter22 : OpenQuestion where
  sections := [(.TX, "11.13"), (.ED, "11.301")]
  question := "§ 11.13(b) limits the exemption to $5,000 for former Chapters 17, 18, 25, 26, 27 \
    and 28, while Education Code § 11.301, which (b) cites, also names former Chapter 22. Does \
    an entity operating under former Chapter 22 get $140,000 or $5,000?"
  assumed := "$140,000: only the chapters in (b)'s own list are limited (`b`, `formerChaptersInB`)."

/-- `n`, `n_at_least_5000`, and the worked examples on `n`. -/
def nFractionOfCent : OpenQuestion where
  sections := [(.TX, "11.13")]
  question := "When the percentage under § 11.13(n) yields a fraction of a cent, is the \
    exemption rounded down, rounded to nearest, or rounded up?"
  assumed := "Rounded down: the fraction is dropped (`n`)."

/-- `nLawful`, `n_at_most_20_percent`, `n_floor_can_exceed_20_percent`. -/
def nOverTwentyPercent : OpenQuestion where
  sections := [(.TX, "11.13")]
  question := "If a taxing unit adopts a percentage above the 20 percent § 11.13(n) allows, is \
    the adoption void, or does it take effect at 20 percent?"
  assumed := "Not decided: `nLawful` only tests the adopted percentage; `n` applies whatever \
    percentage was adopted and is not capped."

/-- `q`, `q_carries_d_not_c`. -/
def qAmountAfterChange : OpenQuestion where
  sections := [(.TX, "11.13")]
  question := "Under § 11.13(q), if the taxing unit later increases, decreases or repeals its \
    (d) exemption under (f), is the surviving spouse's exemption still the amount for which \
    the deceased spouse qualified, or does it follow the change?"
  assumed := "The amount for which the deceased spouse qualified, fixed (`q`, `Survivor.deceasedAmount`)."

/-- `r`, `rAnyUnit`, `r_readings_differ`, and `q` through `r`. -/
def rSameUnit : OpenQuestion where
  sections := [(.TX, "11.13")]
  question := "Does § 11.13(r) bar the surviving spouse's (q) exemption from a taxing unit only \
    when the spouse receives a (d) exemption from that same unit, or when the spouse receives \
    a (d) exemption from any unit?"
  assumed := "Only from the same unit (`r`), not any unit (`rAnyUnit`)."

/-- `totalIfDisregarded`, `i_with_g`. -/
def aRevivesUnderI : OpenQuestion where
  sections := [(.TX, "11.13")]
  question := "When the assessor disregards the (d) exemption under § 11.13(i) for a tax pledged \
    to debt, does (g) still deny the county § 1-a exemption under (a) to a person eligible for \
    (d), or does (a) apply because (d) is not deducted?"
  assumed := "(g) still displaces (a); eligibility for (d) is unchanged (`totalIfDisregarded`)."

/-- `taxable`, `deduction_can_go_below_zero`, `taxable_monotone`. -/
def exemptionAboveValue : OpenQuestion where
  sections := [(.TX, "11.13"), (.TX, "1.04")]
  question := "When the § 11.13 exemptions add up to more than the value of the homestead, is \
    taxable value zero, with the excess lost, rather than carried to other property or another \
    exemption?"
  assumed := "Taxable value stops at zero and the excess is lost (`taxable`)."

theorem adultIsEighteen_settled : Settled adultIsEighteen := sorry
theorem cAtFormerChapterEntity_settled : Settled cAtFormerChapterEntity := sorry
theorem formerChapter22_settled : Settled formerChapter22 := sorry
theorem nFractionOfCent_settled : Settled nFractionOfCent := sorry
theorem nOverTwentyPercent_settled : Settled nOverTwentyPercent := sorry
theorem qAmountAfterChange_settled : Settled qAmountAfterChange := sorry
theorem rSameUnit_settled : Settled rSameUnit := sorry
theorem aRevivesUnderI_settled : Settled aRevivesUnderI := sorry
theorem exemptionAboveValue_settled : Settled exemptionAboveValue := sorry

end CaseLaw

end TxLaw.Rules.TX.ResidenceHomesteadExemption
