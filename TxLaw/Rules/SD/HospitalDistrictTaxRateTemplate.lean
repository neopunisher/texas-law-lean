import TxLaw.Rules.Core

/-!
# Special District Local Laws Code §§ 1007.252, 1013.202, 1014.251, 1014.252:
# the hospital district 75-cent tax rate and the bond tax under it

Many hospital district chapters repeat the same sentences about taxes. This file
reads three variants from the official text (current through 2025):

* **Chapter 1007**: the board "shall impose a tax" (§ 1007.251(a)) at a rate "not
  to exceed 75 cents on each $100 valuation of all taxable property in the
  district" (§ 1007.252), and "may issue bonds ... only if" it imposes a tax
  sufficient to pay them (§ 1007.202).
* **Chapter 1013** (Castro): when general obligation bonds are issued the board
  "shall impose" a sufficient tax (§ 1013.202(a)), which "together with any other
  ad valorem tax" may not exceed 75 cents on "all taxable property"
  (§ 1013.202(b)); § 1013.252 adds a voters' limit and a cap "for all purposes";
  § 1013.251(c) forbids a tax for revenue bonds.
* **Chapter 1014** (Collingsworth): the same pair, but the base in §§ 1014.202(b)
  and 1014.252(a) is "taxable property", without "all"; § 1014.252(b) makes the
  board consider income from other sources.

Rates are in hundredths of a cent per $100 of valuation, so 75 cents is `75_00`;
money is in cents.

The Constitution: chapters 1007 and 1014 are created under Art. IX, § 9, which
allows annual taxes "not to exceed seventy-five cents" for the district's bonds,
assumed debt and operations together; chapter 1013's district operates under
Art. IX, § 11, whose (b) caps its tax at 75 cents and whose (c) makes its bonds
"payable from said Seventy-five Cent (75¢) tax". So in all three the 75 cents is
a constitutional ceiling on all the district's taxes together. The file uses
this to choose between readings; it does not otherwise model the Constitution.

Not modelled: appraisal and what is "taxable", and rate-setting (the Tax Code);
the bond and tax elections (§§ 1007.203, 1013.203, 1014.203); the timing of
§ 1013.251(a); how the bond need is computed; the effect on bonds that cannot be
paid within the cap; spending. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.SD.HospitalDistrictTaxRateTemplate

/-! ## 1. Types -/

/-- 75 cents on each $100 valuation, in hundredths of a cent per $100.
§§ 1007.252, 1013.202(b), 1013.252(b), 1014.202(b), 1014.252(a). -/
def cap : Nat := 75_00

/-- What the board sets for a year's tax, and the facts it must meet. Rates are
in hundredths of a cent per $100 of valuation. -/
structure Setting where
  /-- Rate for maintenance and operations. §§ 1007.251(b)(2), 1013.251(b)(2),
  1014.251(b)(2) -/
  moRate : Nat := 0
  /-- Rate for the interest and sinking fund on the district's tax bonds: the
  § 1007.201 bonds, or the general obligation bonds of chapters 1013 and 1014.
  §§ 1007.202, 1013.202(a), 1014.202(a) -/
  debtRate : Nat := 0
  /-- Rate to pay indebtedness the district assumed. It counts toward the 75
  cents but not toward the bonds' sinking fund. §§ 1013.251(b)(1),
  1014.251(b)(1). A chapter 1014 revenue-bond tax (`b1014_251`) has no field of
  its own and goes here too. Chapter 1007 lists no use for assumed debt
  (§ 1007.251(b)); `lawful1007` does not test uses. -/
  assumedRate : Nat := 0
  /-- The rate "sufficient to create an interest and sinking fund to pay the
  principal of and interest on the bonds as the bonds mature": a fact about the
  bonds, not set by the board; 0 if there are none. §§ 1007.202, 1013.202(a),
  1014.202(a) -/
  debtNeed : Nat := 0
  /-- General obligation bonds are issued (or, for § 1007.202, are to be
  issued). §§ 1007.202, 1013.202, 1014.202 -/
  bondsIssued : Bool := false
  /-- "The limit approved by the voters at the election authorizing the
  imposition of the tax". § 1013.252(a) only. Defaults to 75 cents, the most
  Const. Art. IX, § 11(b) lets the voters approve. -/
  voterLimit : Nat := cap
  /-- The board considered "the income of the district from sources other than
  taxation". § 1014.252(b) only. -/
  consideredOtherIncome : Bool := false
  deriving DecidableEq, Repr

/-- One piece of property, for the base the rate is applied to. -/
structure Parcel where
  /-- Appraised value, in cents. -/
  valuation : Nat
  /-- In the district. -/
  inDistrict : Bool := true
  /-- Subject to district taxation. §§ 1007.251(a), 1014.202(a), 1014.251(a) -/
  subjectToDistrictTax : Bool := true
  deriving DecidableEq, Repr

/-- What a tax might be imposed to pay (§§ 1013.251(b)–(c), 1014.251(b)): general
obligation bonds, revenue bonds (§§ 1013.206, 1014.205), assumed indebtedness,
maintenance and operating expenses. -/
inductive Use where
  | goBonds | revenueBonds | assumedDebt | maintenance
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- The rate imposed for all purposes: operations, bonds and assumed debt
together. -/
def Setting.total (s : Setting) : Nat := s.moRate + s.debtRate + s.assumedRate

/-- The bond rate is "a rate sufficient to create an interest and sinking fund"
for the bonds. Money levied for assumed debt (`assumedRate`) does not count. -/
def sufficient (s : Setting) : Bool := s.debtNeed ≤ s.debtRate

/-- Tax in cents on a valuation in cents at rate `r`. $100 is `100_00` cents and
`r` is in hundredths of a cent per $100, so the divisor is `100_00 * 100`.
**A choice:** fractions of a cent are dropped; the chapters do not round. -/
def taxOn (valuation r : Nat) : Nat := valuation * r / 1_000_000

/-- The base: "all taxable property in the district" (§§ 1007.252, 1013.202(b)),
"taxable property in the district" (§§ 1014.202(b), 1014.252(a)), and
"[all] property in the district subject to district taxation" (§§ 1007.251(a),
1014.202(a), 1014.251(a)). **A choice:** all name one set (used in the worked
cases); no theorem depends on it (`wording_of_base_immaterial`). -/
def taxable (p : Parcel) : Bool := p.inDistrict && p.subjectToDistrictTax

/-- The total tax raised at rate `r` on the parcels `sel` picks out. -/
def levy (sel : Parcel → Bool) : List Parcel → Nat → Nat
  | [], _ => 0
  | p :: ps, r => (if sel p then taxOn p.valuation r else 0) + levy sel ps r

/-! ### Chapter 1007 -/

/-- § 1007.251(a): "The board shall impose a tax on all property in the
district subject to district taxation". **A choice:** a rate of zero is no tax
imposed, so the rate must be positive. -/
def a1007_251 (s : Setting) : Bool := 0 < s.total

/-- § 1007.252: "a rate not to exceed 75 cents on each $100 valuation".
**A choice:** "the tax" is the § 1007.251 tax, which § 1007.251(b)(1) applies
to "the interest on and ... a sinking fund for bonds", so the bond rate counts;
Const. Art. IX, § 9 (§ 1007.002) requires this, capping bonds, assumed debt and
operations together. -/
def s1007_252 (s : Setting) : Bool := s.total ≤ cap

/-- The reading of § 1007.252 not taken: the 75 cents caps only the operating
tax, and the § 1007.202 bond tax ("an ad valorem tax") stands apart. The words
of chapter 1007 allow it; Const. Art. IX, § 9 forecloses it. -/
def s1007_252_moOnly (s : Setting) : Bool := s.moRate ≤ cap

/-- § 1007.202: "The board may issue bonds ... only if the board imposes an ad
valorem tax at a rate sufficient". A condition of issuing, not a later duty. -/
def s1007_202 (s : Setting) : Bool := !s.bondsIssued || sufficient s

/-- Chapter 1007's tax provisions together. -/
def lawful1007 (s : Setting) : Bool := a1007_251 s && s1007_252 s && s1007_202 s

/-! ### Chapter 1013 -/

/-- § 1013.202(a): "At the time general obligation bonds are issued ... the board
shall impose an ad valorem tax at a rate sufficient". -/
def a1013_202 (s : Setting) : Bool := !s.bondsIssued || sufficient s

/-- § 1013.202(b): "The tax required by this section together with any other ad
valorem tax the district imposes may not in any year exceed 75 cents".
**A choice:** "the tax required by this section" exists only once general
obligation bonds are issued under § 1013.201, so the test applies only then.
(In chapter 1013, § 1013.252(b) caps the rate "for all purposes" in any case.) -/
def b1013_202 (s : Setting) : Bool := !s.bondsIssued || s.total ≤ cap

/-- § 1013.251(b)–(c): the tax "may be used to pay (1) indebtedness issued or
assumed by the district; and (2) the maintenance and operating expenses", but
"may not" be imposed "to pay the principal of or interest on revenue bonds". -/
def bc1013_251 : Use → Bool
  | .goBonds | .assumedDebt | .maintenance => true
  | .revenueBonds => false

/-- § 1013.252(a): "a rate not to exceed the limit approved by the voters".
**A choice:** the limit covers the bond tax too. Const. Art. IX, § 11(c) makes
the district's bonds "payable from said Seventy-five Cent (75¢) tax", the tax
whose "maximum rate" § 11(b) puts to the voters. -/
def a1013_252 (s : Setting) : Bool := s.total ≤ s.voterLimit

/-- § 1013.252(b): "The tax rate for all purposes may not exceed 75 cents". -/
def b1013_252 (s : Setting) : Bool := s.total ≤ cap

/-- Chapter 1013's rate provisions together. -/
def lawful1013 (s : Setting) : Bool :=
  a1013_202 s && b1013_202 s && a1013_252 s && b1013_252 s

/-! ### Chapter 1014 -/

/-- § 1014.251(a): "The board shall impose a tax on property in the district
subject to district taxation". **A choice:** as for § 1007.251(a), the rate
must be positive. -/
def a1014_251 (s : Setting) : Bool := 0 < s.total

/-- § 1014.251(b): "The board shall impose the tax to pay: (1) indebtedness
issued or assumed by the district; and (2) the maintenance and operating
expenses". `b1014_251 u`: `u` is among the purposes the duty names.
**A choice:** the literal words. Revenue bonds are "indebtedness issued ... by
the district", and chapter 1014 has no sentence like § 1013.251(c). This is the
weaker reading; the main alternative is `b1014_251_specific`. -/
def b1014_251 : Use → Bool
  | .goBonds | .revenueBonds | .assumedDebt | .maintenance => true

/-- The other reading of § 1014.251(b): § 1014.205 authorizes "revenue or
special obligation bonds" together ((a) and the heading) and has each revenue
bond say the holder "may not demand payment ... out of money raised ... by
taxation" ((h)). (b) makes only the special obligation bonds "payable from the
revenue ... excluding taxes"; `Use` has no case for them. As the specific
provision controls the general, § 1014.251(b)(1)'s "indebtedness issued"
excludes revenue bonds: § 1013.251(c)'s rule, reached by construction. -/
def b1014_251_specific : Use → Bool
  | .revenueBonds => false
  | .goBonds | .assumedDebt | .maintenance => true

/-- § 1014.252(a): "a rate not to exceed 75 cents on each $100 valuation of
taxable property". **A choice:** "the tax" is the § 1014.251 tax, imposed for
indebtedness too (§ 1014.251(b)(1)); Const. Art. IX, § 9 (§ 1014.002) requires
this, as for § 1007.252. The other reading is `a1014_252_moOnly`. -/
def a1014_252 (s : Setting) : Bool := s.total ≤ cap

/-- The reading of § 1014.252(a) not taken: it caps only the operating tax.
Const. Art. IX, § 9 forecloses it, as for § 1007.252. -/
def a1014_252_moOnly (s : Setting) : Bool := s.moRate ≤ cap

/-- § 1014.252(b): "the board shall consider the income of the district from
sources other than taxation". A duty of process; it sets no number. -/
def b1014_252 (s : Setting) : Bool := s.consideredOtherIncome

/-- § 1014.202(a): "At the time general obligation bonds are issued ... the board
shall impose an ad valorem tax ... at a rate sufficient". -/
def a1014_202 (s : Setting) : Bool := !s.bondsIssued || sufficient s

/-- § 1014.202(b): the bond tax "together with any other ad valorem tax the
district imposes may not in any year exceed 75 cents on each $100 valuation of
taxable property". **A choice:** as for § 1013.202(b), it applies only once
general obligation bonds are issued, since only then is there a tax "required by
this section". -/
def b1014_202 (s : Setting) : Bool := !s.bondsIssued || s.total ≤ cap

/-- Chapter 1014's tax provisions together. -/
def lawful1014 (s : Setting) : Bool :=
  a1014_251 s && a1014_252 s && b1014_252 s && a1014_202 s && b1014_202 s

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.SD, "1007.002"), (.SD, "1007.201"), (.SD, "1007.202"), (.SD, "1007.203"),
   (.SD, "1007.251"), (.SD, "1007.252"), (.SD, "1013.002"), (.SD, "1013.201"),
   (.SD, "1013.202"), (.SD, "1013.203"), (.SD, "1013.206"), (.SD, "1013.251"),
   (.SD, "1013.252"), (.SD, "1014.002"), (.SD, "1014.201"), (.SD, "1014.202"),
   (.SD, "1014.203"), (.SD, "1014.205"), (.SD, "1014.251"), (.SD, "1014.252"),
   (.CN, "9.9"), (.CN, "9.11")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The base: "all taxable property" or "taxable property" -/

/-- A higher rate never gives a smaller bill. -/
theorem taxOn_mono (v : Nat) {r r' : Nat} (h : r ≤ r') : taxOn v r ≤ taxOn v r' :=
  Nat.div_le_div_right (Nat.mul_le_mul_left v h)

/-- **The cap is a rate.** Every bill, on property of any value, is at most what
75 cents per $100 would give exactly when the rate is at most 75 cents. -/
theorem cap_is_a_rate (r : Nat) : (∀ v : Nat, taxOn v r ≤ taxOn v cap) ↔ r ≤ cap := by
  constructor
  · intro h
    have := h 1_000_000
    simp only [taxOn, cap] at this ⊢
    omega
  · intro h v
    exact taxOn_mono v h

/-- **Whether the base is "all taxable property" (§§ 1007.252, 1013.202(b)) or
"taxable property" (§§ 1014.202(b), 1014.252(a)) does not matter.** For every
way of choosing the base and every roll of property, the total raised stays
within what 75 cents would raise exactly when the rate is at most 75 cents.
(Const. Art. IX, §§ 9 and 11(b) use the reverse wordings; neither matters.) -/
theorem wording_of_base_immaterial (r : Nat) :
    (∀ (sel : Parcel → Bool) (ps : List Parcel), levy sel ps r ≤ levy sel ps cap) ↔
      r ≤ cap := by
  constructor
  · intro h
    have := h (fun _ => true) [{ valuation := 1_000_000 }]
    simp only [levy, taxOn, cap, ite_true] at this ⊢
    omega
  · intro hr sel ps
    induction ps with
    | nil => simp [levy]
    | cons p ps ih =>
      simp only [levy]
      have := taxOn_mono p.valuation hr
      split <;> omega

/-! ### The bond tax under the cap -/

/-- **Each cent of bond need is a cent less for operations.** Once bonds are
issued, chapters 1013 and 1014 leave for maintenance and operations at most
75 cents less the bond need (in chapter 1013, also within the voters' limit). -/
theorem bond_need_crowds_out_operations (s : Setting) (hb : s.bondsIssued = true) :
    (lawful1014 s = true → s.moRate + s.debtNeed ≤ cap) ∧
    (lawful1013 s = true → s.moRate + s.debtNeed ≤ min s.voterLimit cap) := by
  constructor
  · intro h
    simp only [lawful1014, a1014_251, a1014_252, b1014_252, a1014_202, b1014_202,
      sufficient, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h ⊢
    simp [Setting.total, cap, hb] at h ⊢
    omega
  · intro h
    simp only [lawful1013, a1013_202, b1013_202, a1013_252, b1013_252,
      sufficient, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h ⊢
    simp [Setting.total, cap, hb] at h ⊢
    omega

/-- **Chapter 1014 can be obeyed exactly when the bonds need at most 75 cents.**
"Shall impose" (§ 1014.251(a)), "a rate sufficient" (§ 1014.202(a)) and "may not
... exceed 75 cents" (§§ 1014.202(b), 1014.252(a)) can all be met, with the
other income considered (§ 1014.252(b)), if and only if the need fits. -/
theorem ch1014_satisfiable_iff (n : Nat) :
    (∃ s : Setting, s.debtNeed = n ∧ s.bondsIssued = true ∧ lawful1014 s = true) ↔
      n ≤ cap := by
  constructor
  · rintro ⟨s, rfl, hb, h⟩
    have := (bond_need_crowds_out_operations s hb).1 h
    omega
  · intro h
    refine ⟨{ debtNeed := n, debtRate := n, moRate := cap - n, bondsIssued := true,
              consideredOtherIncome := true }, rfl, rfl, ?_⟩
    simp only [lawful1014, a1014_251, a1014_252, b1014_252, a1014_202, b1014_202,
      sufficient, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h ⊢
    simp [Setting.total, cap] at h ⊢
    omega

/-- The same for chapter 1013, where the voters' limit also binds (§ 1013.252(a)). -/
theorem ch1013_satisfiable_iff (n limit : Nat) :
    (∃ s : Setting, s.debtNeed = n ∧ s.voterLimit = limit ∧ s.bondsIssued = true ∧
      lawful1013 s = true) ↔ n ≤ min limit cap := by
  constructor
  · rintro ⟨s, rfl, rfl, hb, h⟩
    have := (bond_need_crowds_out_operations s hb).2 h
    omega
  · intro h
    refine ⟨{ debtNeed := n, debtRate := n, voterLimit := limit, bondsIssued := true },
      rfl, rfl, rfl, ?_⟩
    simp only [lawful1013, a1013_202, b1013_202, a1013_252, b1013_252,
      sufficient, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h ⊢
    simp [Setting.total, cap] at h ⊢
    omega

/-- **Bonds needing more than 75 cents: no lawful levy.** If issued bonds need a
rate above 75 cents, no setting meets chapter 1007, 1013 or 1014. The 75 cents
is constitutional (Const. Art. IX, §§ 9, 11(b)–(c)), so the statutory duty to
impose a sufficient tax cannot lift it. Chapter 1007 says such bonds may not
issue (§ 1007.202: "only if"); for chapters 1013 and 1014 (§§ 1013.202(a),
1014.202(a)), read in harmony with the cap, the board may not issue them either.
Left open is the remedy if it does (`CaseLaw.bondNeedAboveCap`). -/
theorem need_above_cap_no_lawful_levy (s : Setting) (hb : s.bondsIssued = true)
    (hn : cap < s.debtNeed) :
    lawful1007 s = false ∧ lawful1013 s = false ∧ lawful1014 s = false := by
  refine ⟨?_, ?_, ?_⟩
  · cases h : lawful1007 s
    · rfl
    · simp only [lawful1007, a1007_251, s1007_252, s1007_202, sufficient, Bool.and_eq_true,
        Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h
      simp [Setting.total, cap, hb] at h hn
      omega
  · cases h : lawful1013 s
    · rfl
    · have := (bond_need_crowds_out_operations s hb).2 h
      omega
  · cases h : lawful1014 s
    · rfl
    · have := (bond_need_crowds_out_operations s hb).1 h
      omega

/-! ### Reading "the tax" -/

/-- **The words of chapter 1007 alone do not settle "the tax".** Chapter 1007 has
no counterpart to §§ 1013.202(b) and 1014.202(b) ("together with any other ad
valorem tax"). Read as capping only the operating tax, § 1007.252 would allow 60
cents for operations plus 30 for bonds; this file's reading does not. What
settles it is outside the chapter: Const. Art. IX, § 9 (§ 1007.002). -/
theorem ch1007_reading_matters :
    ∃ s : Setting, s1007_252_moOnly s = true ∧ s1007_252 s = false :=
  ⟨{ moRate := 60_00, debtRate := 30_00 }, by decide⟩

/-- **In chapter 1014, once bonds are issued, the reading does not matter.**
Whichever way § 1014.252(a)'s "the tax" is read, § 1014.202(b) then puts the
bond tax under the same 75 cents. -/
theorem ch1014_reading_immaterial (s : Setting) (hb : s.bondsIssued = true) :
    (a1014_252_moOnly s && b1014_202 s) = (a1014_252 s && b1014_202 s) := by
  simp only [a1014_252_moOnly, a1014_252, b1014_202, Setting.total, cap, hb]
  by_cases h : s.moRate + s.debtRate + s.assumedRate ≤ 7500
  · simp [h, show s.moRate ≤ 7500 by omega]
  · simp [h]

/-- **Without general obligation bonds it does matter.** A district paying only
assumed indebtedness (§ 1014.251(b)(1)) has no tax "required by" § 1014.202, so
on the operating-only reading chapter 1014's words allow 60 cents for operations
plus 30 cents for that debt. As for chapter 1007, Const. Art. IX, § 9 (§ 1014.002)
forecloses this; the chapter's own words do not. -/
theorem ch1014_reading_matters_without_bonds :
    ∃ s : Setting, s.bondsIssued = false ∧
      (a1014_252_moOnly s && b1014_202 s) = true ∧ (a1014_252 s && b1014_202 s) = false :=
  ⟨{ moRate := 60_00, assumedRate := 30_00 }, by decide⟩

/-- Chapter 1013: a bond tax § 1013.202(b) allows can by itself exceed the
voters' limit; on this file's reading of § 1013.252(a) it then fails there
(`voterLimitCoversBondTax`). -/
theorem voter_limit_can_bind_bond_tax :
    ∃ s : Setting, s.bondsIssued = true ∧ b1013_202 s = true ∧ s.voterLimit < s.debtRate ∧
      a1013_252 s = false :=
  ⟨{ debtRate := 50_00, voterLimit := 40_00, bondsIssued := true }, by decide⟩

/-! ### Worked cases -/

-- 75 cents on a $250,000 valuation is $1,875.
example : taxOn 250_000_00 cap = 1_875_00 := by simp [taxOn, cap]
-- At 75 cents, a roll of a $250,000 taxable parcel, a $100,000 parcel not subject
-- to district taxation and a $50,000 parcel outside the district raises $1,875.
example : levy taxable [{ valuation := 250_000_00 },
    { valuation := 100_000_00, subjectToDistrictTax := false },
    { valuation := 50_000_00, inDistrict := false }] cap = 1_875_00 := by
  simp [levy, taxable, taxOn, cap]
-- Chapter 1014: bonds needing 20 cents, 55 cents for operations, other income considered.
example : lawful1014 { moRate := 55_00, debtRate := 20_00, debtNeed := 20_00,
                       bondsIssued := true, consideredOtherIncome := true } = true := by decide
-- One more cent for operations breaks § 1014.202(b).
example : lawful1014 { moRate := 56_00, debtRate := 20_00, debtNeed := 20_00,
                       bondsIssued := true, consideredOtherIncome := true } = false := by decide
-- Chapter 1007: a bond rate short of the need bars the issue (§ 1007.202).
example : lawful1007 { moRate := 50_00, debtRate := 10_00, debtNeed := 15_00,
                       bondsIssued := true } = false := by decide
-- Chapter 1013: 65 cents in all exceeds a 60-cent voters' limit (§ 1013.252(a)).
example : lawful1013 { moRate := 45_00, debtRate := 20_00, debtNeed := 20_00,
                       voterLimit := 60_00, bondsIssued := true } = false := by decide
-- Bonds needing 20 cents get only 10: the other 10 cents levied are for assumed
-- debt and do not feed the sinking fund (§§ 1013.202(a), 1014.202(a)).
example : lawful1013 { moRate := 40_00, debtRate := 10_00, assumedRate := 10_00,
                       debtNeed := 20_00, bondsIssued := true } = false := by decide
example : lawful1014 { moRate := 40_00, debtRate := 10_00, assumedRate := 10_00,
                       debtNeed := 20_00, bondsIssued := true,
                       consideredOtherIncome := true } = false := by decide
-- The assumed-debt rate does count toward the 75 cents (§ 1014.202(b)): 75 passes, 80 fails.
example : lawful1014 { moRate := 45_00, debtRate := 20_00, assumedRate := 10_00,
                       debtNeed := 20_00, bondsIssued := true,
                       consideredOtherIncome := true } = true := by decide
example : lawful1014 { moRate := 50_00, debtRate := 20_00, assumedRate := 10_00,
                       debtNeed := 20_00, bondsIssued := true,
                       consideredOtherIncome := true } = false := by decide

/-! ### Questions for case law: recorded, not decided. -/

namespace CaseLaw

/-- The 75 cents cannot yield (it is constitutional), so bonds that need more
cannot be paid by a lawful levy (`need_above_cap_no_lawful_levy`). Chapters 1013
and 1014 do not say what follows for bonds issued anyway. -/
def bondNeedAboveCap : OpenQuestion where
  sections := [(.SD, "1013.202"), (.SD, "1014.202"), (.CN, "9.9"), (.CN, "9.11")]
  question := "If a chapter 1013 or 1014 district issues general obligation bonds \
    that need a tax above 75 cents per $100 to pay them as they mature, is the issue \
    void, or valid with a duty to levy that cannot lawfully be met in full?"
  assumed := "The 75-cent cap holds and no levy passes (`lawful1013`, `lawful1014`); \
    the file does not model the effect on the bonds."

/-- Whether chapter 1014's tax may pay revenue bonds (`b1014_251_specific`). -/
def revenueBondTax1014 : OpenQuestion where
  sections := [(.SD, "1014.251"), (.SD, "1014.205")]
  question := "May a chapter 1014 district impose its tax to pay revenue bonds, given \
    § 1014.251(b)(1) ('indebtedness issued') and § 1014.205(h)?"
  assumed := "Yes, on the literal words of § 1014.251(b)(1) (`b1014_251`). This is the \
    weaker reading: § 1014.205, the specific provision, points the other way \
    (`b1014_251_specific`)."

/-- `a1007_251`, `a1014_251`, and so `lawful1007`, `lawful1014` and the
theorems built on them. -/
def shallImposeMeansPositiveRate : OpenQuestion where
  sections := [(.SD, "1007.251"), (.SD, "1014.251")]
  question := "Does 'the board shall impose a tax' in §§ 1007.251(a) and 1014.251(a) \
    require a positive rate every year, or may the board set a rate of zero (for \
    example when other income suffices, § 1014.252(b))?"
  assumed := "A positive total rate is required (`a1007_251`, `a1014_251`)."

/-- `s1007_252`, `a1014_252` (against `s1007_252_moOnly`, `a1014_252_moOnly`),
and `ch1007_reading_matters`, `ch1014_reading_matters_without_bonds`. -/
def theTaxIncludesBondRate : OpenQuestion where
  sections := [(.SD, "1007.251"), (.SD, "1007.252"), (.SD, "1014.251"), (.SD, "1014.252"),
    (.CN, "9.9")]
  question := "Does the 75-cent limit on 'the tax' in §§ 1007.252 and 1014.252(a) cover \
    the whole tax, including the rate for bonds and assumed indebtedness \
    (§§ 1007.251(b)(1), 1014.251(b)(1)), or only the operating tax?"
  assumed := "The whole tax, bond rate included (`s1007_252`, `a1014_252`), as Const. \
    Art. IX, § 9 caps bonds, assumed debt and operations together; not \
    `s1007_252_moOnly` or `a1014_252_moOnly`."

/-- `b1013_202`, `b1014_202`, and so `ch1014_reading_matters_without_bonds`. -/
def bondSectionCapOnlyWithBonds : OpenQuestion where
  sections := [(.SD, "1013.202"), (.SD, "1014.202")]
  question := "Do §§ 1013.202(b) and 1014.202(b) ('the tax required by this section \
    together with any other ad valorem tax') limit the district's taxes in a year when \
    no general obligation bonds have been issued under §§ 1013.201 or 1014.201?"
  assumed := "No: they apply only once general obligation bonds are issued \
    (`b1013_202`, `b1014_202`); §§ 1013.252(b) and 1014.252(a) still cap the rate."

/-- `a1013_252`, `lawful1013`, `ch1013_satisfiable_iff`,
`voter_limit_can_bind_bond_tax`. -/
def voterLimitCoversBondTax : OpenQuestion where
  sections := [(.SD, "1013.252"), (.SD, "1013.202"), (.CN, "9.11")]
  question := "Does the voter-approved limit of § 1013.252(a) cap the general obligation \
    bond tax of § 1013.202(a) as well as the operating tax?"
  assumed := "Yes: the total rate must stay within the voters' limit (`a1013_252`), as \
    Const. Art. IX, § 11(c) makes the bonds payable from the § 11(b) tax."

theorem bondNeedAboveCap_settled : Settled bondNeedAboveCap := sorry
theorem revenueBondTax1014_settled : Settled revenueBondTax1014 := sorry
theorem shallImposeMeansPositiveRate_settled : Settled shallImposeMeansPositiveRate := sorry
theorem theTaxIncludesBondRate_settled : Settled theTaxIncludesBondRate := sorry
theorem bondSectionCapOnlyWithBonds_settled : Settled bondSectionCapOnlyWithBonds := sorry
theorem voterLimitCoversBondTax_settled : Settled voterLimitCoversBondTax := sorry

end CaseLaw

end TxLaw.Rules.SD.HospitalDistrictTaxRateTemplate
