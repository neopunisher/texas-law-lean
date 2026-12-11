import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code §§ 74.301, 74.303: caps on health care liability damages

What the two sections say about how much one claimant may recover on a health
care liability claim, read with the definitions of § 74.001 and § 41.001.
Written from the official text as downloaded (current through 2025), in three
passes:

1. **Types** – the noneconomic damages each defendant is to pay, the damages in
   a wrongful death or survival action, and the two index figures of § 74.303(b).
2. **The text, clause by clause** – § 74.301(a), (b), (c) in `S301`;
   § 74.303(a), (b), (c), (d) in `S303`.
3. **Statements and proofs** – a claimant's noneconomic damages never exceed
   $750,000 in all; one institution means $250,000 and not $500,000; a third
   institution adds nothing; the indexed death cap is $500,000 at the base
   index, moves with the index, and is not changed by rounding to the cent.

Money is in cents: `250_000_00` is $250,000.

Points the words leave open are stated rather than settled quietly.
§ 74.301(b) does not say whose liability it limits (`S301.b_names_no_defendant`);
the Supreme Court of Texas has since read it as the single institution's own
(`CaseLaw.bLimitsTheInstitution_ruling`), as `S301.b` does.
§ 74.301(a) and (c) set ceilings on several defendants together without saying
how a reduction is shared among them (`S301.a_does_not_fix_shares`,
`S301.c_does_not_fix_shares`). § 74.303(b)
does not say how to round; `S303.b` rounds down and
`S303.rounding_changes_nothing` shows that this cannot matter to a whole-cent
award. § 74.303(b) also measures the index when damages "are awarded by final
judgment or settlement", though the limit of (a) is stated only for the case
"where final judgment is rendered"; that is noted, not modelled.

Also checked here (the `#guard`s in part 3): which of the statutes named by the
definitions these sections turn on are in the corpus. Two are not: Articles
1528f and 1528n, Vernon's Texas Civil Statutes, by which § 74.001(a)(23)(B) and
(E) define "physician". So is Article 21.49-4, Insurance Code, named by
§ 74.302(e)(2). The check says only that the corpus on disk has no such
article, not why.

Not modelled: whether a claim is a health care liability claim, who is a
physician, provider or institution, and who is one "claimant" (§ 74.001(a)(2)
treats everyone claiming through one injured person as one); how responsibility
is divided among defendants (Chapter 33) and whether the limits are applied
before or after that division; § 74.302, which repeats the three limits of
§ 74.301 for the case where that section is struck down; §§ 101.023, 102.003
and 108.002, which § 74.002(b) says control over this chapter; the cap on
exemplary damages in § 41.008; § 74.303(e), the jury instructions; which
published index figure stands for "August 29, 1977" (**a choice:** the CPI-W is
published monthly, and `Index` leaves that figure, and the unit, to the user);
constitutional questions.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.HealthCareLiabilityCaps

/-! ## 1. Types -/

/-- Noneconomic damages (§ 41.001(12), by § 74.001(a)(20)) that a final
judgment makes the defendants pay one claimant. Each entry is one defendant's
own amount, "inclusive of all persons and entities for which vicarious
liability theories may apply".
**A choice:** each entry is that defendant's own share, and no dollar is
counted under two defendants (no joint-and-several double counting). The text
does not say how overlapping vicarious or joint liability is assigned among
the limits of (a), (b) and (c). The $750,000 bound of
`total_never_exceeds_750k` does not depend on this choice: counting a dollar
twice only makes `total` larger than what the claimant receives. -/
structure Noneconomic where
  /-- One entry for each "physician or health care provider other than a
  health care institution" against whom judgment is rendered. § 74.301(a) -/
  providers : List Cents := []
  /-- One entry for each health care institution (§ 74.001(a)(11)) against
  whom judgment is rendered. § 74.301(b), (c) -/
  institutions : List Cents := []
  deriving DecidableEq, Repr

/-- Everything the claimant is to receive as noneconomic damages. -/
def Noneconomic.total (n : Noneconomic) : Cents := n.providers.sum + n.institutions.sum

/-- Damages in a wrongful death or survival action, against all defendants
together: § 74.303(a) applies "regardless of the number of defendant
physicians or health care providers". -/
structure DeathAward where
  /-- "the expenses of necessary medical, hospital, and custodial care received
  before judgment or required in the future for treatment of the injury". § 74.303(c) -/
  care : Cents := 0
  /-- Economic damages other than `care`. § 74.303(a) -/
  otherEconomic : Cents := 0
  /-- Noneconomic damages. § 74.303(a); also limited by § 74.301. -/
  noneconomic : Cents := 0
  /-- "including exemplary damages". § 74.303(a) -/
  exemplary : Cents := 0
  deriving DecidableEq, Repr

/-- "all damages": the whole award. -/
def DeathAward.total (w : DeathAward) : Cents :=
  w.care + w.otherEconomic + w.noneconomic + w.exemplary

/-- The two figures of the consumer price index that § 74.303(b) compares.
**A choice:** both are whole numbers in any one unit (tenths of an index point,
say); only their ratio matters (`S303.b_unit_free`). **A choice:** the CPI-W
is published monthly, not daily, so which published figure stands for "the
amount of that index on August 29, 1977" is left to whoever fills in `base`;
the text does not say. -/
structure Index where
  /-- "the amount of that index on August 29, 1977". § 74.303(b) -/
  base : Nat
  /-- The index at "the time at which damages subject to such limits are
  awarded by final judgment or settlement". § 74.303(b) -/
  now : Nat
  deriving DecidableEq, Repr

/-- `atMost j f`: the judgment `j` gives each defendant no more than the
finding `f` does, position by position (and the two lists are the same length). -/
def atMost : (j f : List Cents) → Bool
  | [], [] => true
  | x :: xs, y :: ys => x ≤ y && atMost xs ys
  | _, _ => false

/-! ## 2. The text, clause by clause -/

namespace S301

/-- § 74.301(a): the liability "of the physician or health care provider other
than a health care institution ... shall be limited to an amount not to exceed
$250,000 for each claimant, regardless of the number of" such defendants. One
limit on all of them together. -/
def a (n : Noneconomic) : Bool := n.providers.sum ≤ 250_000_00

/-- § 74.301(b): "where final judgment is rendered against a single health
care institution, the limit of civil liability for noneconomic damages ...
shall be limited to an amount not to exceed $250,000 for each claimant".
(b) does not say whose liability; this reads it as the institution's, as (a)
and (c) each name their defendants and (a) already covers the others. See
`b_names_no_defendant`. The Supreme Court of Texas reads it the same way
(`CaseLaw.bLimitsTheInstitution_ruling`). -/
def b (n : Noneconomic) : Bool :=
  n.institutions.length != 1 || n.institutions.sum ≤ 250_000_00

/-- (b) read as a limit on all noneconomic damages in the action. Not used
below except to show the two readings differ. -/
def bWholeAction (n : Noneconomic) : Bool :=
  n.institutions.length != 1 || n.total ≤ 250_000_00

/-- § 74.301(c), first limb: "against more than one health care institution,
the limit ... for each health care institution ... shall be limited to an
amount not to exceed $250,000 for each claimant". -/
def cEach (n : Noneconomic) : Bool :=
  n.institutions.length ≤ 1 || n.institutions.all (· ≤ 250_000_00)

/-- § 74.301(c), second limb: "and the limit ... for all health care
institutions ... shall be limited to an amount not to exceed $500,000 for
each claimant". -/
def cAll (n : Noneconomic) : Bool :=
  n.institutions.length ≤ 1 || n.institutions.sum ≤ 500_000_00

/-- § 74.301(c): both limbs. -/
def c (n : Noneconomic) : Bool := cEach n && cAll n

/-- The judgment's noneconomic damages are within every limit of § 74.301. -/
def within (n : Noneconomic) : Bool := a n && b n && c n

end S301

namespace S303

/-- § 74.303(a): "the limit of civil liability for all damages, including
exemplary damages, shall be limited to an amount not to exceed $500,000 for
each claimant". The figure before (b) adjusts it. -/
def a : Cents := 500_000_00

/-- § 74.303(b): the limit "shall be increased or decreased, as applicable, by
a sum equal to the amount of such limit multiplied by the percentage increase
or decrease in the consumer price index". The limit plus or minus that sum is
the limit times `now / base`. **A choice:** the text does not say how to
round; this rounds down to the cent (`rounding_changes_nothing`). A `base` of
zero has no meaning and gives zero. -/
def b (i : Index) : Cents := a * i.now / i.base

/-- § 74.303(c): "Subsection (a) does not apply to the amount of damages
awarded ... for the expenses of necessary medical, hospital, and custodial
care". What is left for (a) to limit. -/
def c (w : DeathAward) : Cents := w.otherEconomic + w.noneconomic + w.exemplary

/-- The award is within § 74.303(a) as adjusted by (b), after (c). -/
def within (i : Index) (w : DeathAward) : Bool := c w ≤ b i

/-- § 74.303(d): "The liability of any insurer under ... the 'Stowers
Doctrine' shall not exceed the liability of the insured." -/
def d (insurer insured : Cents) : Bool := insurer ≤ insured

end S303

/-! ## 3. Statements and proofs -/

/-- `omega`, once `Cents` is unfolded to `Nat` so that it can see the arithmetic. -/
local macro "cents_omega" : tactic => `(tactic| ((try simp only [Cents] at *); omega))

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CP, "74.301"), (.CP, "74.303"), (.CP, "74.001"), (.CP, "74.002"), (.CP, "74.302"),
   (.CP, "41.001"), (.CP, "101.023"), (.CP, "102.003"), (.CP, "108.002")]

-- Executable checks, not kernel proofs.
-- Every section cited above is in the corpus.
#guard citesExist cites

/-- No chapter and no section of code `c` carries this label. -/
def absent (c : Code) (label : String) : Bool :=
  (corpus c).all fun ch =>
    !Nat.beq ch.key (keyOf label) && ch.sections.all fun s => !Nat.beq s.key (keyOf label)

/-- The sections of other codes that § 74.001(a) names: (11)(K), (13), (19), (23)(D). -/
def definitionSections : List (Code × String) :=
  [(.HS, "251.011"), (.LA, "406.033"), (.LA, "408.001"), (.OC, "151.002"), (.OC, "162.001")]

/-- The chapters that § 74.001(a) names: (8), (11)(B), (11)(D), (12)(A)(viii),
(14)–(16), (18), (21), (22). -/
def definitionChapters : List (Code × String) :=
  [(.HS, "773"), (.HS, "247"), (.HS, "287"), (.IN, "848"), (.HS, "142"), (.HS, "241"),
   (.HS, "577"), (.HS, "252"), (.HS, "242"), (.OC, "551")]

/-- The articles of Vernon's Texas Civil Statutes by which § 74.001(a)(23)(B)
and (E) define "physician". -/
def physicianArticles : List (Code × String) := [(.CV, "1528f"), (.CV, "1528n")]

-- § 74.001(a) points to eighteen Texas statutes: § 41.001 (in `cites`), the
-- five sections and ten chapters above, and two articles. Sixteen are in the corpus.
#guard citesExist definitionSections
#guard definitionChapters.all fun (c, l) => (corpus c).any fun ch => ch.id == l
-- The two that are not: the acts named in the definition of "physician".
#guard physicianArticles.all fun (c, l) => absent c l
-- § 74.302(e)(2): "Article 21.49-4, Insurance Code". Not in that code, nor
-- among its uncodified articles.
#guard absent .IN "21.49-4" && absent .I1 "21.49-4"
-- The check can see articles that are there: these two are.
#guard !absent .CV "179e" && !absent .I1 "21.49-3"
-- §§ 74.301 and 74.303 themselves name no other statute; § 74.303(b)'s index is federal.

/-! ### § 74.301 -/

namespace S301

/-- Whatever their number, institutions within (b) and (c) pay one claimant at
most $500,000 between them. -/
theorem institutions_le_500k (n : Noneconomic) (hb : b n = true) (hc : c n = true) :
    n.institutions.sum ≤ 500_000_00 := by
  cases h : n.institutions with
  | nil => simp
  | cons x xs =>
    cases xs with
    | nil =>
      have : x ≤ 250_000_00 := by simpa [b, h] using hb
      simp
      cents_omega
    | cons y ys =>
      simp [c, cAll, h] at hc
      simp only [List.sum_cons]
      cents_omega

/-- **At most $750,000.** A judgment within § 74.301 gives one claimant no
more than $750,000 in noneconomic damages, whoever and however many the
defendants are: $250,000 under (a) and $500,000 under (c). -/
theorem total_never_exceeds_750k (n : Noneconomic) (h : within n = true) :
    n.total ≤ 750_000_00 := by
  simp only [within, Bool.and_eq_true] at h
  have hi := institutions_le_500k n h.1.2 h.2
  have ha : n.providers.sum ≤ 250_000_00 := by simpa [a] using h.1.1
  simp only [Noneconomic.total]
  cents_omega

/-- The $750,000 is reached: one physician and two hospitals, $250,000 each. -/
theorem total_750k_is_reached :
    ∃ n : Noneconomic, within n = true ∧ n.total = 750_000_00 :=
  ⟨{ providers := [250_000_00], institutions := [250_000_00, 250_000_00] }, by decide⟩

/-- **One institution: $250,000, not $500,000.** The $500,000 of (c) is for
"more than one" institution. Against a single institution the limit is (b)'s,
and with a physician beside it the claimant's ceiling is $500,000 in all. -/
theorem one_institution_is_250k (n : Noneconomic) (x : Cents) (h : within n = true)
    (h1 : n.institutions = [x]) : x ≤ 250_000_00 ∧ n.total ≤ 500_000_00 := by
  simp only [within, Bool.and_eq_true] at h
  have ha : n.providers.sum ≤ 250_000_00 := by simpa [a] using h.1.1
  have hb : x ≤ 250_000_00 := by simpa [b, h1] using h.1.2
  simp only [Noneconomic.total, h1, List.sum_cons, List.sum_nil]
  cents_omega

/-- **A third institution adds nothing.** Two institutions can already be made
to pay $500,000 between them, and no number of institutions pays more. -/
theorem third_institution_adds_nothing :
    (∃ n : Noneconomic, n.institutions.length = 2 ∧ within n = true
      ∧ n.institutions.sum = 500_000_00) ∧
    (∀ n : Noneconomic, within n = true → n.institutions.sum ≤ 500_000_00) := by
  refine ⟨⟨{ institutions := [250_000_00, 250_000_00] }, by decide⟩, ?_⟩
  intro n h
  simp only [within, Bool.and_eq_true] at h
  exact institutions_le_500k n h.1.2 h.2

/-- With exactly two institutions the $500,000 limb of (c) does no work: two
amounts of at most $250,000 each cannot exceed it. It first bites with three. -/
theorem c_aggregate_idle_for_two (n : Noneconomic) (x y : Cents)
    (h2 : n.institutions = [x, y]) (h : cEach n = true) : cAll n = true := by
  simp [cEach, h2] at h
  simp [cAll, h2]
  cents_omega

/-- And with three it does: each within $250,000, together over $500,000. -/
theorem c_aggregate_bites_at_three :
    ∃ n : Noneconomic, n.institutions.length = 3 ∧ cEach n = true ∧ cAll n = false :=
  ⟨{ institutions := [250_000_00, 250_000_00, 250_000_00] }, by decide⟩

/-- **(b) does not name the defendant whose liability it limits.** (a) limits
the liability "of the physician or health care provider other than a health
care institution" and (c) the liability "for each health care institution";
(b) says only "the limit of civil liability for noneconomic damages". One
physician and one hospital, $250,000 each, is within (a), (c) and (b) read as
the hospital's limit, and $250,000 over (b) read as a limit on the action.
Context favours the first reading, which `b` takes: on the second, a second
hospital would raise the claimant's ceiling from $250,000 to $750,000. -/
theorem b_names_no_defendant :
    ∃ n : Noneconomic, a n = true ∧ c n = true ∧ b n = true ∧ bWholeAction n = false :=
  ⟨{ providers := [250_000_00], institutions := [250_000_00] }, by decide⟩

/-- **(a) sets a ceiling, not shares.** Two physicians are each found to owe
$250,000. Both judgments below are within § 74.301, give no physician more than
was found against him, and give the claimant $250,000, all that (a) allows;
they differ in which physician pays. § 74.301(a) does not choose between them.
Chapter 33, not modelled here, may. -/
theorem a_does_not_fix_shares :
    ∃ found j₁ j₂ : Noneconomic,
      within j₁ = true ∧ within j₂ = true ∧
      atMost j₁.providers found.providers = true ∧
      atMost j₂.providers found.providers = true ∧
      j₁.total = 250_000_00 ∧ j₂.total = 250_000_00 ∧ j₁ ≠ j₂ :=
  ⟨{ providers := [250_000_00, 250_000_00] },
   { providers := [250_000_00, 0] },
   { providers := [0, 250_000_00] }, by decide⟩

/-- **(c) sets ceilings, not shares.** Three hospitals are each found to owe
$250,000. Both judgments below are within § 74.301, give no hospital more than
was found against it, and give the claimant $500,000, the most any judgment
may (`third_institution_adds_nothing`); they differ in which hospital pays.
§ 74.301 does not choose between them (nor does (a), among several
physicians: `a_does_not_fix_shares`). Chapter 33, not modelled here, may. -/
theorem c_does_not_fix_shares :
    ∃ found j₁ j₂ : Noneconomic,
      within j₁ = true ∧ within j₂ = true ∧
      atMost j₁.institutions found.institutions = true ∧
      atMost j₂.institutions found.institutions = true ∧
      j₁.total = 500_000_00 ∧ j₂.total = 500_000_00 ∧ j₁ ≠ j₂ :=
  ⟨{ institutions := [250_000_00, 250_000_00, 250_000_00] },
   { institutions := [250_000_00, 250_000_00, 0] },
   { institutions := [0, 250_000_00, 250_000_00] }, by decide⟩

end S301

/-! ### § 74.303 -/

namespace S303

/-- At the base index the limit is the $500,000 of (a). -/
theorem b_at_base (base : Nat) (h : 0 < base) : b ⟨base, base⟩ = 500_000_00 := by
  simp [b, a, Nat.mul_div_cancel _ h]

/-- **Rounding down changes nothing.** A whole-cent amount is within the
rounded limit exactly when it is within the unrounded one, `a × now / base`. -/
theorem rounding_changes_nothing (i : Index) (h : 0 < i.base) (amount : Cents) :
    amount ≤ b i ↔ amount * i.base ≤ a * i.now := by
  simp only [b]
  exact Nat.le_div_iff_mul_le h

/-- A higher index at judgment never means a lower limit. -/
theorem b_monotone (base now now' : Nat) (h : now ≤ now') :
    b ⟨base, now⟩ ≤ b ⟨base, now'⟩ := by
  simp only [b]
  exact Nat.div_le_div_right (Nat.mul_le_mul_left _ h)

/-- "increased or decreased, as applicable": the limit is at least $500,000
when the index has not fallen and at most $500,000 when it has not risen. -/
theorem b_direction (i : Index) (h : 0 < i.base) :
    (i.base ≤ i.now → a ≤ b i) ∧ (i.now ≤ i.base → b i ≤ a) := by
  constructor
  · intro hi
    rw [rounding_changes_nothing i h]
    exact Nat.mul_le_mul_left _ hi
  · intro hi
    simp only [b]
    exact Nat.div_le_of_le_mul (by simp only [a]; cents_omega)

/-- The text's own form of an increase: the limit plus "a sum equal to the
amount of such limit multiplied by the percentage increase". It is the same
number as `b`. -/
theorem b_is_limit_plus_increase (i : Index) (h : 0 < i.base) (hi : i.base ≤ i.now) :
    b i = a + a * (i.now - i.base) / i.base := by
  have e : a * i.now = i.base * a + a * (i.now - i.base) := by
    simp only [a]
    cents_omega
  simp only [b]
  rw [e, Nat.mul_add_div h]

/-- Only the ratio of the two index figures matters, not the unit they are in. -/
theorem b_unit_free (k base now : Nat) (h : 0 < k) :
    b ⟨k * base, k * now⟩ = b ⟨base, now⟩ := by
  simp only [b]
  rw [Nat.mul_left_comm, Nat.mul_div_mul_left _ _ h]

/-- (c) and (a) together: an award within the limit is at most the limit plus
the medical, hospital and custodial care, and by (d) so is a Stowers
recovery against the insurer of any one insured. (d) compares the insurer
with "the liability of the insured", one defendant; `insured` is that
defendant's liability, which cannot be more than the whole award. -/
theorem stowers_within_cap_plus_care (i : Index) (w : DeathAward) (insurer insured : Cents)
    (hw : within i w = true) (hins : insured ≤ w.total) (hd : d insurer insured = true) :
    insurer ≤ b i + w.care := by
  have h1 : c w ≤ b i := of_decide_eq_true hw
  have h2 : insurer ≤ insured := of_decide_eq_true hd
  simp only [c] at h1
  simp only [DeathAward.total] at hins
  cents_omega

/-- (c) is a real exception: an award within (a) can be many times $500,000. -/
theorem care_is_outside_the_cap :
    ∃ w : DeathAward, within ⟨100, 100⟩ w = true ∧ w.total = 3_500_000_00 :=
  ⟨{ care := 3_000_000_00, noneconomic := 250_000_00, exemplary := 250_000_00 }, by decide⟩

end S303

/-! ### The two sections together

Neither section says it displaces the other. A wrongful death or survival
judgment is read here as having to be within both, as the Amarillo and Corpus
Christi courts of appeals have held (`CaseLaw.bothCapsApplyToDeathClaims_ruling`). -/

/-- **Neither limit implies the other.** At the base index, $300,000 of
noneconomic damages against one physician is within § 74.303 and over
§ 74.301(a); $250,000 of them with $400,000 of exemplary damages is within
§ 74.301 and over § 74.303. -/
theorem neither_cap_implies_the_other :
    (∃ n : Noneconomic, S301.within n = false ∧
      S303.within ⟨100, 100⟩ { noneconomic := n.total } = true) ∧
    (∃ n : Noneconomic, S301.within n = true ∧
      S303.within ⟨100, 100⟩ { noneconomic := n.total, exemplary := 400_000_00 } = false) :=
  ⟨⟨{ providers := [300_000_00] }, by decide⟩,
   ⟨{ providers := [250_000_00] }, by decide⟩⟩

/-- At the base index § 74.303 stops a death claimant short of § 74.301's
$750,000: noneconomic damages within both are at most $500,000. -/
theorem death_cap_binds_first_at_base (base : Nat) (hb : 0 < base) (w : DeathAward)
    (h : S303.within ⟨base, base⟩ w = true) : w.noneconomic ≤ 500_000_00 := by
  simp [S303.within, S303.c, S303.b_at_base base hb] at h
  cents_omega

/-- Once the index is half again its 1977 figure, noneconomic damages within
§ 74.301 fit under § 74.303 by themselves, whatever the defendants. -/
theorem half_again_clears_301 (i : Index) (hb : 0 < i.base) (hi : 3 * i.base ≤ 2 * i.now)
    (n : Noneconomic) (h : S301.within n = true) :
    S303.within i { noneconomic := n.total } = true := by
  have ht := S301.total_never_exceeds_750k n h
  have : n.total ≤ S303.b i := by
    rw [S303.rounding_changes_nothing i hb]
    have h1 : n.total * i.base ≤ 750_000_00 * i.base := Nat.mul_le_mul_right _ ht
    simp only [S303.a]
    cents_omega
  simpa [S303.within, S303.c] using this

/-! ### Worked cases -/

-- Three physicians made to pay $200,000 each: over (a), which is one limit for all of them.
example : S301.a { providers := [200_000_00, 200_000_00, 200_000_00] } = false := by decide
-- Three physicians sharing $250,000, and a hospital paying $250,000: within every limit.
example : S301.within
    { providers := [100_000_00, 100_000_00, 50_000_00], institutions := [250_000_00] } = true := by
  decide
-- One hospital made to pay $400,000: over (b). The $500,000 of (c) is not for it.
example : S301.within { institutions := [400_000_00] } = false := by decide
-- Two hospitals, $400,000 and $100,000: within (c)'s $500,000, but the first is over its $250,000.
example : S301.cAll { institutions := [400_000_00, 100_000_00] } = true
    ∧ S301.cEach { institutions := [400_000_00, 100_000_00] } = false := by decide
-- Three hospitals at $200,000 each: each within $250,000, together over $500,000.
example : S301.within { institutions := [200_000_00, 200_000_00, 200_000_00] } = false := by
  decide
-- An index at three times its base figure makes the death cap $1,500,000;
-- § 74.301's figures are not indexed and stay where they are.
example : S303.b ⟨200, 600⟩ = 1_500_000_00 := by decide
-- An index a tenth below its base figure: $450,000.
example : S303.b ⟨200, 180⟩ = 450_000_00 := by decide
-- A survival action at the base index: $2,000,000 of care, $300,000 of lost
-- earnings, $250,000 noneconomic. Over (a) by $50,000, whatever the care cost.
example : S303.within ⟨100, 100⟩
    { care := 2_000_000_00, otherEconomic := 300_000_00, noneconomic := 250_000_00 } = false := by
  decide

namespace CaseLaw

/-- `Noneconomic`, `S301.a`, `S301.b`, `S301.c` (`a_does_not_fix_shares`, `c_does_not_fix_shares`). -/
def vicariousDollarsCountedOnce : OpenQuestion where
  sections := [(.CP, "74.301")]
  question := "When a dollar of noneconomic damages is owed by more than one defendant \
    (vicariously or jointly), under which of the limits of § 74.301(a), (b) and (c) is it \
    counted, and may it be counted under more than one?"
  assumed := "Each defendant's entry in `Noneconomic` is its own share and no dollar is \
    counted under two defendants; `S301.a`, `S301.b` and `S301.c` test those shares."

/-- `S301.b`, `S301.within` and every theorem built on them (`b_names_no_defendant`). -/
def bLimitsTheInstitution : OpenQuestion where
  sections := [(.CP, "74.301")]
  question := "Whose liability does § 74.301(b) limit when final judgment is rendered against \
    a single health care institution: that institution's alone, or all noneconomic damages \
    in the action, physicians included?"
  assumed := "The single institution's alone (`S301.b`), not the whole action's \
    (`S301.bWholeAction`)."

/-- `neither_cap_implies_the_other`, `death_cap_binds_first_at_base`, `half_again_clears_301`. -/
def bothCapsApplyToDeathClaims : OpenQuestion where
  sections := [(.CP, "74.301"), (.CP, "74.303")]
  question := "In a wrongful death or survival action, must the noneconomic damages be within \
    § 74.301 as well as within the all-damages limit of § 74.303(a), or does one section \
    displace the other?"
  assumed := "Both apply: the judgment must be within `S301.within` and `S303.within`."

theorem vicariousDollarsCountedOnce_settled : Settled vicariousDollarsCountedOnce := sorry

/-- Answered by the Supreme Court of Texas, as `S301.b` reads it. -/
def bLimitsTheInstitution_ruling : Ruling bLimitsTheInstitution where
  citation := "Regent Care of San Antonio, L.P. v. Detrick, No. 19-0117, slip op. at 7–8 \
    (Tex. May 8, 2020)"
  opinion := 10485014
  court := .highest
  words := "Section 74.301’s cap limits an individual defendant’s “liability for noneconomic \
    damages”; it does not address the total amount a claimant may recover from all defendants \
    and settling persons. ... The “damages to be recovered by the claimant”—the amount of \
    damages found by the jury minus any settlement credits—are independent of a defendant \
    health care institution’s “limit of civil liability for noneconomic damages” under the TMLA."
  holding := "The institution's alone. § 74.301(b) limits the liability of the single health \
    care institution against which judgment is rendered to $250,000 for each claimant; it is not \
    a ceiling on everything the claimant recovers in the action from all defendants. The court \
    therefore capped the nursing facility's own noneconomic liability at $250,000 after applying \
    the settlement credit. The Fort Worth court had already held, with a hospital and a separate \
    health care provider both under judgment, that (a) and (b) limit each one's liability to \
    $250,000 separately, not both together (Chesser v. LifeCare Mgmt. Servs., L.L.C., 356 \
    S.W.3d 613, 638–39 (Tex. App.—Fort Worth 2011))."
  changed := false
  currency := "§ 74.301 has not been amended since it was enacted (Acts 2003, 78th Leg., ch. \
    204, § 10.01, eff. Sept. 1, 2003); section-amendments.csv lists no later change, so the \
    text the court read in 2020 is the text in force and the answer still applies."

/-- Answered by the Amarillo court of appeals (followed by Corpus Christi), as this file reads it. -/
def bothCapsApplyToDeathClaims_ruling : Ruling bothCapsApplyToDeathClaims where
  citation := "THI of Tex. at Lubbock I, LLC v. Perea, 329 S.W.3d 548, 587 \
    (Tex. App.—Amarillo 2010)"
  opinion := 9749155
  court := .appeals
  words := "we see no reason why one cap should apply to the exclusion of the other cap. \
    Neither the express wording of the applicable statutes, nor their legislative history \
    indicates that the Legislature intended anything other than to apply both caps."
  holding := "Both apply. In a wrongful death and survival action on a health care liability \
    claim against a single health care institution, § 74.303 does not displace § 74.301(b): the \
    noneconomic damages are limited to $250,000 under § 74.301 and the whole award (less care \
    expenses) is also limited by the indexed cap of § 74.303. The court reversed and remanded for \
    a judgment applying both. The Corpus Christi court agreed in Rio Grande Reg'l Hosp., Inc. v. \
    Villarreal, 329 S.W.3d 594 (Tex. App.—Corpus Christi 2010), holding that § 74.303 applies \
    secondarily to § 74.301(b); no Texas court on file holds otherwise, and the Supreme Court \
    has not decided it."
  changed := false
  currency := "Neither § 74.301 nor § 74.303 has been amended since enactment (Acts 2003, 78th \
    Leg., ch. 204, § 10.01, eff. Sept. 1, 2003); section-amendments.csv lists no later change, \
    so the texts the court read in 2010 are the texts in force and the answer still applies."

end CaseLaw

end TxLaw.Rules.CP.HealthCareLiabilityCaps
