import TxLaw.Rules.TX.ValuationTaxSalesAndRefunds

/-!
# Tax Code §§ 11.14, 25.21, 32.07, 33.04, 41.01

The exemption of tangible personal property that does not produce income,
property omitted from an appraisal roll, personal liability for property tax,
the yearly notice of delinquency, and the duties of the appraisal review board.
From the official text as downloaded (current through the 89th Legislature, 2nd Called
Session, 2025).

**Modelled.** § 11.14(a)–(e), § 25.21(a)–(b), § 32.07(a)–(h), § 33.04(a)–(c)
and § 41.01(a)–(e). Days "not later than" which something must be done are
carried past a weekend or legal holiday by § 1.06. The § 1.111(e) agreement of
§ 41.01(b) and the individual of § 32.07(e), whose words repeat § 111.016(b),
are taken from `TxLaw.Rules.TX.ValuationTaxSalesAndRefunds`.

**Versions.** § 11.14(b)(2), which says a travel trailer is no "structure", came
in for tax years beginning on or after January 1, 2009 (H.B. 1928, §§ 2–3);
`isStructure` takes the year from `Item.taxYear`. § 25.21(a) reached five years
back, not three, for real property before September 1, 2021 (H.B. 1090; the Act
has no transition clause), and `lookback` carries both. § 32.07(a)'s words on omitted property apply only to
property added to a roll after September 1, 2005 (S.B. 898 § 4(b));
`omittedYearClause` says so, and the former law is not modelled. § 33.04(b)–(c)
as now worded apply to a notice delivered on or after September 1, 2015 (H.B.
1933 § 7(b)); earlier notices are not modelled. § 41.01(c)–(e) were added
effective June 15, 2021 (H.B. 988): `c_complies` gives no answer for a year
before 2022, whose May 15 is the first after that day, and (d)–(e) are not to be
applied to an earlier adoption.

**Facts are as of January 1** for § 11.14 (§ 11.42(a)). The claimant need not
apply for the exemption (§ 11.43(a)). A unit's decision to tax is read the same
way: it counts from the first tax year whose January 1 it does not follow
(`CaseLaw.optInYear`).

**Not modelled.** What is a "manufactured home" (§ 11.14(b)(1), through
§ 11.432), "substantially affixed", "reasonable diligence", a newspaper of
general circulation or a finding of wilfulness (all findings); how § 11.14(d)'s
cost is divided among several units (the text does not say); § 11.145 and the
other exemptions; § 11.43(i)'s separate back-appraisal of erroneous exemptions;
the tax and interest on omitted property (§ 26.09(d)); the defences of
§ 42.09(b), in `TxLaw.Rules.TX.RollCorrectionAndJudicialReview`; waiver of
penalties under § 33.011, including the period that starts on receipt of a
notice meeting § 33.04(c); what follows from a failure to deliver or to word a
§ 33.04 notice, or to adopt or post hearing procedures (the sections do not
say); the procedure for protests and challenges (§§ 41.02–41.70).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.ExemptionsLiensAndAppraisalReview

open TxLaw.Rules.TX.RollCorrectionAndJudicialReview (lastDay le_lastDay)
open TxLaw.Rules.TX.ValuationTaxSalesAndRefunds

/-! ## 1. § 11.14: tangible personal property not producing income -/

namespace S1114

/-- (b)(2)(A): the uses "in connection with recreational, camping, travel, or
seasonal use". -/
inductive QuartersUse where
  | recreational | camping | travel | seasonal
  deriving DecidableEq, Repr

/-- A vehicle, as (b)(2)(A)–(D) asks about it. -/
structure Vehicle where
  /-- (A): "a trailer-type unit". -/
  trailerTypeUnit : Bool
  /-- (A): "designed primarily for use as temporary living quarters in connection
  with" this use; `none` if it was not so designed. -/
  temporaryQuartersFor : Option QuartersUse
  /-- (B): "built on a single chassis". -/
  chassisCount : Nat
  /-- (B): "mounted on wheels". -/
  mountedOnWheels : Bool
  /-- (C): "gross trailer area in the set-up mode", in square feet. -/
  grossTrailerAreaSqFt : Nat
  /-- (D): "certified by the manufacturer as complying with American National
  Standards Institute Standard A119.5". -/
  certifiedA119_5 : Bool
  deriving DecidableEq, Repr

/-- (b)(2): "'Structure' does not include a vehicle that:" meets all of (A), (B),
(C) "and" (D). -/
def b_2_notAStructure (v : Vehicle) : Bool :=
  v.trailerTypeUnit && v.temporaryQuartersFor.isSome && v.chassisCount == 1 && v.mountedOnWheels &&
    decide (v.grossTrailerAreaSqFt ≤ 400) && v.certifiedA119_5

def parkModel : Vehicle :=
  { trailerTypeUnit := true, temporaryQuartersFor := some .seasonal, chassisCount := 1,
    mountedOnWheels := true, grossTrailerAreaSqFt := 400, certifiedA119_5 := true }

#guard b_2_notAStructure parkModel
#guard !b_2_notAStructure { parkModel with grossTrailerAreaSqFt := 401 }
#guard !b_2_notAStructure { parkModel with certifiedA119_5 := false }

/-- How far the property is used for production of income. -/
inductive IncomeUse where
  | notAtAll | partly | wholly
  deriving DecidableEq, Repr

structure Item where
  /-- "tangible personal property" (§ 1.04(5)). -/
  tangiblePersonalProperty : Bool := true
  /-- A "manufactured home" (§ 11.432). -/
  manufacturedHome : Bool := false
  /-- "that the person owns". -/
  owned : Bool := true
  /-- "held ... for production of income". -/
  heldForIncome : Bool := false
  /-- "... or used for production of income". -/
  usedForIncome : IncomeUse := .notAtAll
  /-- A "structure", apart from (b)(2)'s exclusion. -/
  structureFound : Bool := false
  /-- The vehicle, if it is one. -/
  vehicle : Option Vehicle := none
  /-- "substantially affixed to real estate". -/
  substantiallyAffixed : Bool := false
  /-- "used or occupied as a residential dwelling". -/
  residentialDwelling : Bool := false
  /-- The tax year asked about (a calendar year, § 1.04(13)). -/
  taxYear : Nat := 2027
  deriving DecidableEq, Repr

/-- "Structure", with (b)(2) for tax years from 2009 (H.B. 1928, § 2). Before
then the Code did not take a vehicle out, and `structureFound` alone answers. -/
def isStructure (i : Item) : Bool :=
  i.structureFound && !(decide (2009 ≤ i.taxYear) && i.vehicle.any b_2_notAStructure)

/-- (a), second sentence: "This subsection does not exempt from taxation a
structure that a person owns which is substantially affixed to real estate and
is used or occupied as a residential dwelling." -/
def a_dwellingExcluded (i : Item) : Bool :=
  i.owned && isStructure i && i.substantiallyAffixed && i.residentialDwelling

/-- (a): "all tangible personal property, other than manufactured homes, that the
person owns and that is not held or used for production of income".

**A choice:** property used partly to produce income is "used for production of
income" (`CaseLaw.mixedUse`). -/
def a_exempt (i : Item) : Bool :=
  i.tangiblePersonalProperty && !i.manufacturedHome && i.owned &&
    !(i.heldForIncome || i.usedForIncome != .notAtAll) && !a_dwellingExcluded i

def cabin : Item :=
  { structureFound := true, substantiallyAffixed := true, residentialDwelling := true }

#guard a_exempt {}
#guard !a_exempt { manufacturedHome := true }
#guard !a_exempt { owned := false }
#guard !a_exempt { heldForIncome := true }
#guard !a_exempt { usedForIncome := .partly }
#guard !a_exempt { tangiblePersonalProperty := false }
#guard !a_exempt cabin
#guard a_exempt { cabin with residentialDwelling := false }
#guard a_exempt { cabin with vehicle := some parkModel }
#guard !a_exempt { cabin with vehicle := some { parkModel with grossTrailerAreaSqFt := 500 } }
#guard a_exempt { cabin with vehicle := some parkModel, taxYear := 2009 }
#guard !a_exempt { cabin with vehicle := some parkModel, taxYear := 2008 }

/-- (c): "by resolution or order, depending upon the method prescribed by law for
official action by that governing body". -/
inductive Method where
  | resolution | order
  deriving DecidableEq, Repr

/-- One publication of the notice of the (e) hearing. -/
structure Publication where
  on : Day
  /-- (e)(1): "a newspaper having general circulation in the political
  subdivision". -/
  generalCirculation : Bool := true
  /-- (e)(1): it ran in "the advertisement section". -/
  inAdvertisementSection : Bool := false
  /-- (e)(2): the area of the notice and of the page it ran on. -/
  noticeArea : Nat
  pageArea : Nat
  deriving DecidableEq, Repr

/-- (e)(1)–(2): general circulation, not in the advertisement section, and "not
less than one-half of one page in size". -/
def e_12_form (p : Publication) : Bool :=
  p.generalCirculation && !p.inAdvertisementSection && decide (p.pageArea ≤ 2 * p.noticeArea)

#guard e_12_form { on := date 2027 1 1, noticeArea := 50, pageArea := 100 }
#guard !e_12_form { on := date 2027 1 1, noticeArea := 49, pageArea := 100 }
#guard !e_12_form
  { on := date 2027 1 1, inAdvertisementSection := true, noticeArea := 100, pageArea := 100 }

/-- What a taxing unit did to tax property that (a) exempts. -/
structure OptIn where
  /-- The method the law prescribes for this governing body. -/
  prescribed : Method
  /-- When and how the governing body acted to provide for taxation. -/
  acted : Option (Day × Method) := none
  /-- (e): the day of the public hearing. -/
  hearing : Option Day := none
  /-- (e): "all interested persons are entitled to speak and present evidence for
  or against taxing the property". -/
  allInterestedHeard : Bool := false
  /-- (e): found "that the action will be in the public interest of all the
  residents of that political subdivision". -/
  foundPublicInterestOfAll : Bool := false
  publications : List Publication := []
  deriving Repr

/-- (e): "Not later than the 30th day prior to the date of a hearing", a
publication in the (e)(1)–(2) form.

**A choice:** § 1.06 carries this day forward when it falls on a weekend or
holiday, which shortens the notice (`CaseLaw.noticeDeadlineRolls`). -/
def e_firstPublished (closed : Holidays) (hearing : Day) (ps : List Publication) : Bool :=
  ps.any fun p => e_12_form p && decide (p.on ≤ lastDay closed (hearing.minus 30))

/-- (e)(3): "republished on not less than three separate days during the period
beginning with the 10th day prior to the hearing and ending with the actual date
of the hearing". Both ends count.

**A choice:** a republication must have the (e)(1)–(2) form too
(`CaseLaw.republicationForm`). -/
def e_3_republished (hearing : Day) (ps : List Publication) : Bool :=
  let inWindow := ps.filter fun p =>
    e_12_form p && decide (hearing.minus 10 ≤ p.on) && decide (p.on ≤ hearing)
  decide (3 ≤ (inWindow.map (·.on.n)).eraseDups.length)

/-- (e): the unit "may not do so until" the hearing was held after the notice and
the public-interest finding made.

**A choice:** the governing body may act on the day of the hearing
(`CaseLaw.hearingSameDay`). -/
def e_allowed (closed : Holidays) (o : OptIn) (actOn : Day) : Bool :=
  o.hearing.any fun h =>
    decide (h ≤ actOn) && o.allInterestedHeard && o.foundPublicInterestOfAll &&
      e_firstPublished closed h o.publications && e_3_republished h o.publications

/-- (c) with (e): the unit "provides for taxation" of (a) property for `taxYear`:
by the prescribed kind of official action, and only as (e) allows.

**A choice:** the action reaches a tax year only if taken by January 1 of it, the
day as of which § 11.42(a) determines an exemption; (c) does not say from which
year it operates (`CaseLaw.optInYear`). -/
def c_providesForTaxation (closed : Holidays) (o : OptIn) (taxYear : Nat) : Bool :=
  o.acted.any fun a =>
    a.2 == o.prescribed && e_allowed closed o a.1 && decide (a.1 ≤ date taxYear 1 1)

/-- (c), second sentence: as to a unit that provides for taxation, "the exemption
prescribed by Subsection (a) does not apply to that unit". -/
def c_exemptAsTo (closed : Holidays) (o : OptIn) (i : Item) : Bool :=
  a_exempt i && !c_providesForTaxation closed o i.taxYear

/-- (d): the appraisal district's cost "shall assess those costs to the taxing
unit or taxing units which provide for the taxation". These are the units that
can be assessed. -/
def d_assessedUnits {U : Type} (closed : Holidays) (optIn : U → OptIn) (taxYear : Nat)
    (units : List U) : List U :=
  units.filter fun u => c_providesForTaxation closed (optIn u) taxYear

-- A hearing on Monday 1 March 2027: the 30th day prior is Saturday 30 January,
-- carried by § 1.06 to Monday 1 February.
def pub (d : Day) : Publication := { on := d, noticeArea := 1, pageArea := 2 }

def goodOptIn : OptIn :=
  { prescribed := .resolution, acted := some (date 2027 3 1, .resolution),
    hearing := some (date 2027 3 1), allInterestedHeard := true, foundPublicInterestOfAll := true,
    publications := [pub (date 2027 2 1), pub (date 2027 2 19), pub (date 2027 2 25),
      pub (date 2027 3 1)] }

#guard e_firstPublished noHolidays (date 2027 3 1) [pub (date 2027 2 1)]
#guard !e_firstPublished noHolidays (date 2027 3 1) [pub (date 2027 2 2)]
#guard e_3_republished (date 2027 3 1) goodOptIn.publications
-- 18 February is the 11th day before: outside the period.
#guard !e_3_republished (date 2027 3 1)
  [pub (date 2027 2 18), pub (date 2027 2 25), pub (date 2027 3 1)]
-- The same day twice is one day.
#guard !e_3_republished (date 2027 3 1)
  [pub (date 2027 2 19), pub (date 2027 3 1), pub (date 2027 3 1)]
#guard c_providesForTaxation noHolidays goodOptIn 2028
-- Acting on 1 March 2027 does not reach 2027, whose January 1 had passed.
#guard !c_providesForTaxation noHolidays goodOptIn 2027
#guard c_providesForTaxation noHolidays
  { goodOptIn with acted := some (date 2028 1 1, .resolution) } 2028
#guard !c_providesForTaxation noHolidays
  { goodOptIn with acted := some (date 2028 1 2, .resolution) } 2028
#guard !c_providesForTaxation noHolidays { goodOptIn with foundPublicInterestOfAll := false } 2028
#guard !c_providesForTaxation noHolidays
  { goodOptIn with acted := some (date 2027 3 1, .order) } 2028
#guard !c_providesForTaxation noHolidays
  { goodOptIn with acted := some (date 2027 2 28, .resolution) } 2028
#guard !c_exemptAsTo noHolidays goodOptIn { taxYear := 2028 }
#guard c_exemptAsTo noHolidays goodOptIn { taxYear := 2027 }
#guard c_exemptAsTo noHolidays { prescribed := .order } {}
#guard d_assessedUnits noHolidays
  (fun b : Bool => if b then goodOptIn else { prescribed := .order }) 2028 [true, false] == [true]

/-- **From tax year 2009, a park model trailer is never taken out of the
exemption by the dwelling sentence**, however it is affixed or lived in. -/
theorem trailer_never_excluded (i : Item) (v : Vehicle) (hy : 2009 ≤ i.taxYear)
    (h : i.vehicle = some v) (hv : b_2_notAStructure v = true) :
    a_dwellingExcluded i = false := by
  simp [a_dwellingExcluded, isStructure, hy, h, hv]

/-- **Income use ends the exemption**, whatever else is true. -/
theorem income_not_exempt (i : Item) (h : i.heldForIncome = true) : a_exempt i = false := by
  simp [a_exempt, h]

/-- **Without the public-interest finding the opt-in changes nothing**: the
exemption stands as to that unit. -/
theorem no_finding_no_tax (closed : Holidays) (o : OptIn) (i : Item)
    (h : o.foundPublicInterestOfAll = false) : c_exemptAsTo closed o i = a_exempt i := by
  have : c_providesForTaxation closed o i.taxYear = false := by
    cases ha : o.acted <;> cases hh : o.hearing <;>
      simp [c_providesForTaxation, e_allowed, ha, hh, h]
  simp [c_exemptAsTo, this]

end S1114

/-! ## 2. § 25.21: omitted property -/

namespace S2521

inductive Kind where
  | realProperty | personalProperty
  deriving DecidableEq, Repr

/-- (a): "in any one of the three preceding tax years" for real property, "one of
the two preceding tax years" for personal property. Before September 1, 2021
real property was reached for five.

**A choice:** the version is the one in force when the chief appraiser
"discovers" the omission (`CaseLaw.lookbackVersion`). -/
def lookback (k : Kind) (discovered : Day) : Nat :=
  match k with
  | .personalProperty => 2
  | .realProperty => if date 2021 9 1 ≤ discovered then 3 else 5

#guard lookback .realProperty (date 2021 9 1) == 3
#guard lookback .realProperty (date 2021 8 31) == 5
#guard lookback .personalProperty (date 2027 1 1) == 2

/-- How the property stood on a year's appraisal roll. -/
inductive OnRoll where
  | absent
  /-- On the roll, but under the wrong owner's name. -/
  | underWrongOwner
  | listed
  deriving DecidableEq, Repr

/-- (a): "omitted from an appraisal roll". Property listed under a wrong owner
was not omitted (`CaseLaw.wrongOwnerNotOmitted_ruling`). -/
def omitted (r : OnRoll) : Bool := r == .absent

#guard omitted .absent && !omitted .underWrongOwner && !omitted .listed

/-- (a): the years the chief appraiser "shall appraise": those the property was
omitted that are among the preceding tax years. `omittedYears` are tax years
(calendar years, § 1.04(13)) and `enteredIn` is the tax year in which the
property is entered in the appraisal records.

The "preceding" years are counted back from the entry, which must itself be made
within the period (`CaseLaw.entryWithinLookback_ruling`), and an older omitted
year is not reached, although the text says "each tax year that it was omitted"
(`CaseLaw.olderOmittedYears_ruling`). -/
def a_years (k : Kind) (discovered : Day) (enteredIn : Nat) (omittedYears : List Nat) : List Nat :=
  omittedYears.filter fun y =>
    decide (y < enteredIn) && decide (enteredIn ≤ y + lookback k discovered)

/-- (a): "as of January 1 of each tax year that it was omitted". -/
def a_appraisalDates (k : Kind) (discovered : Day) (enteredIn : Nat) (omittedYears : List Nat) :
    List Day :=
  (a_years k discovered enteredIn omittedYears).map fun y => date y 1 1

#guard a_years .realProperty (date 2027 1 5) 2027 [2022, 2023, 2024, 2025, 2026]
  == [2024, 2025, 2026]
#guard a_years .personalProperty (date 2027 1 5) 2027 [2024, 2025, 2026, 2027] == [2025, 2026]
-- Heritage: 2004 personal property had to be entered by the end of 2006.
#guard a_years .personalProperty (date 2006 12 1) 2006 [2004] == [2004]
#guard a_years .personalProperty (date 2006 12 1) 2007 [2004] == []
#guard a_appraisalDates .personalProperty (date 2027 1 5) 2027 [2026] == [date 2026 1 1]

/-- The entry in the appraisal records. -/
structure Entry where
  /-- (b): it shows "that the appraisal is for property that was omitted from an
  appraisal roll in a prior year". -/
  showsOmitted : Bool
  /-- (b): "the year and the appraised value for each year". -/
  years : List (Nat × Cents)
  deriving DecidableEq, Repr

/-- (b): the entry shows it is for omitted property and gives each year and its
value. -/
def b_complies (e : Entry) (due : List Nat) : Bool :=
  e.showsOmitted && due.all fun y => e.years.any fun l => l.1 == y

#guard b_complies ⟨true, [(2025, 100_00), (2026, 120_00)]⟩ [2025, 2026]
#guard !b_complies ⟨true, [(2026, 120_00)]⟩ [2025, 2026]
#guard !b_complies ⟨false, [(2026, 120_00)]⟩ [2026]

/-- **Every year appraised is an omitted year, before the entry and within the
period.** -/
theorem year_within (k : Kind) (d : Day) (e y : Nat) (ys : List Nat)
    (h : y ∈ a_years k d e ys) : y ∈ ys ∧ y < e ∧ e ≤ y + lookback k d := by
  simpa [a_years, and_assoc] using h

/-- **The year of entry is never a "preceding" year.** -/
theorem current_year_not_reached (k : Kind) (d : Day) (e : Nat) (ys : List Nat) :
    e ∉ a_years k d e ys := by
  intro h; have := (year_within k d e e ys h).2.1; omega

/-- **Personal property is never reached farther back than real property.** -/
theorem personal_le_real (d : Day) :
    lookback .personalProperty d ≤ lookback .realProperty d := by
  simp only [lookback]; split <;> omega

end S2521

/-! ## 3. § 32.07: personal liability for the tax -/

namespace S3207

/-- Ownership over time. -/
structure Holding where
  acquired : Day
  /-- The day the person parted with the property, if it has. -/
  parted : Option Day := none
  deriving DecidableEq, Repr

/-- (a): "owns or acquires the property on January 1 of the year".

**A choice:** one who parts with the property on January 1 owned it that day
(`CaseLaw.saleOnJanuaryFirst`). -/
def a_ownsOn (h : Holding) (year : Nat) : Bool :=
  decide (h.acquired ≤ date year 1 1) && h.parted.all fun d => decide (date year 1 1 ≤ d)

#guard a_ownsOn { acquired := date 2027 1 1 } 2027
#guard !a_ownsOn { acquired := date 2027 1 2 } 2027
#guard a_ownsOn { acquired := date 2020 1 1, parted := some (date 2027 6 1) } 2027
#guard !a_ownsOn { acquired := date 2020 1 1, parted := some (date 2026 12 31) } 2027

/-- (h): a place under "an installment contract of sale". -/
inductive ContractRole where
  | seller
  /-- The purchaser, and whether it "has the duty under the installment contract
  to pay taxes on the property". -/
  | purchaser (dutyToPayTaxes : Bool)
  deriving DecidableEq, Repr

/-- (h): "For purposes of Subsection (a), a person is considered to be an owner
of property subject to an installment contract of sale if the person is" (1) "the
seller" or (2) "a purchaser ... who has the duty ... to pay taxes".

**A choice:** a purchaser without that duty is not an owner
(`CaseLaw.purchaserWithoutDuty`). -/
def h_owner : ContractRole → Bool
  | .seller => true
  | .purchaser duty => duty

#guard h_owner .seller && h_owner (.purchaser true) && !h_owner (.purchaser false)

/-- A person's tie to the taxed property or interest. -/
inductive Person where
  /-- An owner in the ordinary way. -/
  | holder (h : Holding)
  /-- A party to an installment contract of sale in force on January 1. -/
  | installmentParty (role : ContractRole)
  /-- (b): the purchaser in whose name § 25.13 requires the property listed. -/
  | purchaserListed
  /-- (c): the qualifying trust itself. -/
  | trust
  /-- (c): a "trustor of the trust". -/
  | trustor
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- The taxed property or interest. -/
structure Taxed where
  /-- § 25.13: "exempt from taxation to the titleholder". -/
  exemptToTitleholder : Bool := false
  /-- § 25.13: "subject on January 1 to a contract of sale". -/
  contractOfSaleOnJan1 : Bool := false
  /-- § 25.13: the buyer is a person "entitled to exemption". -/
  purchaserEntitled : Bool := false
  /-- (c): the interest is that of "a qualifying trust as defined by Section
  11.13(j)" "in a residence homestead". -/
  qualifyingTrustHomestead : Bool := false
  deriving DecidableEq, Repr

/-- (b), through § 25.13: the property "shall be listed in the name of the
purchaser". -/
def b_applies (t : Taxed) : Bool :=
  t.exemptToTitleholder && t.contractOfSaleOnJan1 && !t.purchaserEntitled

/-- (a)–(c) and (h): is the person personally liable for the tax of `year`?
`year` is the year "for which the tax is imposed or would have been imposed had
property not been omitted".

(a) begins "Except as provided by Subsections (b) and (c)". **A choice:** where
either applies, no one is also liable under (a) as owner
(`CaseLaw.exceptionsDisplaceOwner`). -/
def personallyLiable (t : Taxed) (p : Person) (year : Nat) : Bool :=
  if b_applies t || t.qualifyingTrustHomestead then
    -- (b), and (c): "jointly and severally liable"
    (b_applies t && p == .purchaserListed) ||
      (t.qualifyingTrustHomestead && (p == .trust || p == .trustor))
  else
    match p with
    | .holder h => a_ownsOn h year
    | .installmentParty r => h_owner r
    | _ => false

/-- (c): "jointly and severally", so each liable party owes the whole. -/
def owedBy (t : Taxed) (p : Person) (year : Nat) (tax : Cents) : Cents :=
  if personallyLiable t p year then tax else 0

def sold2027 : Holding := { acquired := date 2020 5 1, parted := some (date 2027 3 1) }

#guard personallyLiable {} (.holder sold2027) 2027
#guard !personallyLiable {} (.holder { acquired := date 2027 3 1 }) 2027
#guard personallyLiable {} (.installmentParty .seller) 2027
#guard !personallyLiable {} (.installmentParty (.purchaser false)) 2027
#guard personallyLiable { exemptToTitleholder := true, contractOfSaleOnJan1 := true }
  .purchaserListed 2027
#guard !personallyLiable { exemptToTitleholder := true, contractOfSaleOnJan1 := true }
  (.installmentParty .seller) 2027
#guard owedBy { qualifyingTrustHomestead := true } .trust 2027 1_000_00 == 1_000_00
#guard owedBy { qualifyingTrustHomestead := true } .trustor 2027 1_000_00 == 1_000_00
#guard owedBy {} .other 2027 1_000_00 == 0

/-- (a): "or would have been imposed had property not been omitted as described
under Section 25.21", which applies "only to omitted property added to an
appraisal roll after" September 1, 2005. -/
def omittedYearClause (addedToRoll : Day) : Bool := decide (date 2005 9 1 < addedToRoll)

#guard omittedYearClause (date 2005 9 2) && !omittedYearClause (date 2005 9 1)

/-- (d): "holds the amount so collected in trust for the benefit of the taxing
unit". `receivedAsTax`: "receives or collects an ad valorem tax or any money
represented to be a tax from another person". -/
def d_heldInTrust (receivedAsTax : Bool) (amount : Cents) : Cents :=
  if receivedAsTax then amount else 0

/-- (d): "liable to the taxing unit for the full amount collected plus any
accrued penalties and interest on the amount collected". -/
def d_liability (receivedAsTax : Bool) (collected penalties interest : Cents) : Cents :=
  if receivedAsTax then collected + penalties + interest else 0

#guard d_heldInTrust true 500_00 == 500_00 && d_heldInTrust false 500_00 == 0
#guard d_liability true 500_00 30_00 12_00 == 542_00

/-- (e): "an individual who controls or supervises the collection ..., or ... the
accounting for and paying over of the tax or money, and who wilfully fails to pay
or cause to be paid". The words repeat § 111.016(b), and so does the type.

**A choice:** (g)(1)'s list of who is included does not excuse the control or
supervision that (e) asks for (`CaseLaw.dutyWithoutControl`). -/
def e_liable (moneyUnderD : Bool) (i : S111016.Individual) : Bool :=
  moneyUnderD && (i.controlsCollection || i.controlsAccountingAndPayment) && i.wilfullyFailsToPay

/-- (e): "an amount equal to the tax or money, plus all interest, penalties, and
costs, not paid or caused to be paid"; "in addition to any other penalty". -/
def e_amount (moneyUnderD : Bool) (i : S111016.Individual)
    (taxNotPaid interest penalties costs : Cents) : Cents :=
  if e_liable moneyUnderD i then taxNotPaid + interest + penalties + costs else 0

/-- (e), last sentence: dissolution of the entity "does not affect a responsible
individual's liability". -/
def e_liableAfterDissolution (_entityDissolved : Bool) (moneyUnderD : Bool)
    (i : S111016.Individual) : Bool :=
  e_liable moneyUnderD i

#guard e_liable true ⟨true, false, true⟩ && e_liable true ⟨false, true, true⟩
#guard !e_liable true ⟨false, false, true⟩ && !e_liable true ⟨true, true, false⟩
#guard !e_liable false ⟨true, true, true⟩
#guard e_amount true ⟨true, false, true⟩ 100_00 6_00 12_00 20_00 == 138_00

/-- (f): venue "shall be governed by Section 33.41(a)": "a court of competent
jurisdiction for the county in which the tax was imposed". -/
def f_properCourt (competent : Bool) (courtCounty taxCounty : String) : Bool :=
  competent && courtCounty == taxCounty

#guard f_properCourt true "Travis" "Travis" && !f_properCourt true "Harris" "Travis"

inductive EntityKind where
  | corporation | association | limitedLiabilityCompany | partnership | other
  deriving DecidableEq, Repr

inductive Office where
  | officer | manager | director | employee | member | other
  deriving DecidableEq, Repr

/-- (g)(1): "'Responsible individual' includes an officer, manager, director, or
employee or a corporation, association, or limited liability company or a member
of a partnership who, as an officer, manager, director, employee, or member, is
under a duty to perform an act with respect to the collection, accounting, or
payment of a tax or money". ("employee or a corporation" is the statute's.) The
word is "includes": `false` does not put a person outside the term. -/
def g_1_included (e : EntityKind) (o : Office) (underDuty : Bool) : Bool :=
  underDuty &&
    (match e with
     | .corporation | .association | .limitedLiabilityCompany =>
       o == .officer || o == .manager || o == .director || o == .employee
     | .partnership => o == .member
     | .other => false)

#guard g_1_included .corporation .employee true && g_1_included .partnership .member true
#guard !g_1_included .corporation .officer false && !g_1_included .partnership .employee true

/-- (g)(2): "'Tax' includes any ad valorem tax or money subject to the provisions
of Subsection (d), including the penalty and interest computed by reference to
the amount of the tax or money." -/
def g_2_tax (amount penaltyAndInterest : Cents) : Cents := amount + penaltyAndInterest

#guard g_2_tax 100_00 18_00 == 118_00

/-- **"A person is not relieved of the obligation because he no longer owns the
property."** Parting with it on or after January 1 changes nothing. -/
theorem later_sale_irrelevant (acq d : Day) (year : Nat) (h : date year 1 1 ≤ d) :
    a_ownsOn { acquired := acq, parted := some d } year = a_ownsOn { acquired := acq } year := by
  simp [a_ownsOn, h]

/-- **One who acquires after January 1 is not personally liable for that year.** -/
theorem later_buyer_not_liable (h : Holding) (year : Nat) (ha : date year 1 1 < h.acquired) :
    personallyLiable {} (.holder h) year = false := by
  have : ¬ h.acquired ≤ date year 1 1 := by
    simp only [Day.le_def, Day.lt_def] at *; omega
  simp [personallyLiable, b_applies, a_ownsOn, this]

/-- **A sale on January 1 leaves two people liable**: the seller "owns" and the
buyer "acquires" that day. The text does not apportion. -/
theorem sale_on_january_first_two :
    personallyLiable {}
      (.holder { acquired := date 2020 1 1, parted := some (date 2027 1 1) }) 2027 = true ∧
    personallyLiable {} (.holder { acquired := date 2027 1 1 }) 2027 = true := by decide

/-- **Seller and tax-paying purchaser under an installment contract are both
liable.** -/
theorem installment_both (year : Nat) :
    personallyLiable {} (.installmentParty .seller) year = true ∧
    personallyLiable {} (.installmentParty (.purchaser true)) year = true := ⟨rfl, rfl⟩

/-- **Without wilfulness there is no responsible-individual liability.** -/
theorem wilful_needed (m : Bool) (i : S111016.Individual) (h : i.wilfullyFailsToPay = false) :
    e_liable m i = false := by simp [e_liable, h]

/-- **§ 32.07(e) is § 111.016(b)'s test over § 32.07(d) money.** -/
theorem e_same_as_111_016 (m : Bool) (i : S111016.Individual) :
    e_liable m i = S111016.b_liable m i := rfl

end S3207

/-! ## 4. § 33.04: notice of delinquency -/

namespace S3304

/-- Why no bill for the tax was mailed. -/
inductive NotMailed where
  /-- Under § 31.01(f): the total unpaid is under $15. -/
  | under31_01f
  | otherReason
  deriving DecidableEq, Repr

structure Taxpayer where
  /-- (a): the name "appears on the current delinquent tax roll". -/
  onDelinquentRoll : Bool := true
  /-- `none` if the bill was mailed. -/
  billNotMailed : Option NotMailed := none
  knowsName : Bool := true
  /-- "by exercising reasonable diligence" the collector can determine it. -/
  canDetermineName : Bool := true
  knowsAddress : Bool := true
  canDetermineAddress : Bool := true
  deriving DecidableEq, Repr

/-- (a)(1): "a bill for the tax was not mailed under Section 31.01(f)". -/
def a_1_excused (t : Taxpayer) : Bool := t.billNotMailed == some .under31_01f

/-- (a)(2): "the collector does not know and by exercising reasonable diligence
cannot determine the delinquent taxpayer's name and address".

**A choice:** lacking either one excuses the notice; the name is on the roll, so
the clause would otherwise excuse nothing (`CaseLaw.nameOrAddress`). -/
def a_2_excused (t : Taxpayer) : Bool :=
  (!t.knowsName && !t.canDetermineName) || (!t.knowsAddress && !t.canDetermineAddress)

/-- (a): "shall deliver a notice of delinquency to each person whose name appears
on the current delinquent tax roll. However, the notice need not be delivered if"
(1) "or" (2). -/
def a_required (t : Taxpayer) : Bool :=
  t.onDelinquentRoll && !(a_1_excused t || a_2_excused t)

/-- (a): "At least once each year". `delivered` counts the year's notices. -/
def a_complied (t : Taxpayer) (delivered : Nat) : Bool := !a_required t || decide (1 ≤ delivered)

#guard a_required {}
#guard !a_required { onDelinquentRoll := false }
#guard !a_required { billNotMailed := some .under31_01f }
#guard a_required { billNotMailed := some .otherReason }
#guard !a_required { knowsAddress := false, canDetermineAddress := false }
#guard a_required { knowsAddress := false }
#guard a_complied {} 1 && !a_complied {} 0

/-- What the delinquent taxes were imposed on, as § 33.011(i)(2) sorts it. -/
inductive Source where
  /-- (A): "omitted property entered in the appraisal records as provided by
  Section 25.21". -/
  | omittedProperty
  /-- (B): "erroneously exempted property or appraised value added to the
  appraisal roll as provided by Section 11.43(i)". -/
  | erroneouslyExempted
  /-- (C): "property added to the appraisal roll under a different account number
  or parcel when the property was owned by a prior owner". -/
  | differentAccountPriorOwner
  | other
  deriving DecidableEq, Repr

/-- (c): "property described by Section 33.011(i)".

**A choice:** the three kinds of § 33.011(i)(2), whether or not the tax also
"relates to a date preceding" the owner's acquisition, which § 33.011(i) asks
before penalties may be waived (`CaseLaw.precedingAcquisition`). -/
def c_property (s : Source) : Bool := s != .other

structure CStatement where
  page : Nat
  points : Nat
  boldface : Bool
  uppercase : Bool
  /-- It "reads substantially as follows": "THE TAXES ON THIS PROPERTY ARE
  DELINQUENT. THE PROPERTY IS SUBJECT TO A LIEN FOR THE DELINQUENT TAXES. IF THE
  DELINQUENT TAXES ARE NOT PAID, THE LIEN MAY BE FORECLOSED." -/
  substantially : Bool
  deriving DecidableEq, Repr

structure Notice where
  delivered : Day
  /-- (b): it contains "IF THE PROPERTY DESCRIBED IN THIS DOCUMENT IS YOUR
  RESIDENCE HOMESTEAD, YOU SHOULD CONTACT THE TAX COLLECTOR FOR (NAME OF TAXING
  UNIT) REGARDING A RIGHT YOU MAY HAVE TO ENTER INTO AN INSTALLMENT AGREEMENT
  DIRECTLY WITH THE TAX COLLECTOR FOR (NAME OF TAXING UNIT) FOR THE PAYMENT OF
  THESE TAXES." -/
  homesteadStatement : Bool
  homesteadInCapitals : Bool
  lienStatement : Option CStatement := none
  deriving DecidableEq, Repr

/-- (b): every notice "must contain the following statement in capital letters". -/
def b_complies (n : Notice) : Bool := n.homesteadStatement && n.homesteadInCapitals

/-- (c): "the first page ... must include, in 14-point boldfaced type or 14-point
uppercase letters, a statement that reads substantially as follows".

**A choice:** type larger than 14 points also serves
(`CaseLaw.largerType`). -/
def c_statementComplies (s : CStatement) : Bool :=
  s.page == 1 && decide (14 ≤ s.points) && (s.boldface || s.uppercase) && s.substantially

/-- (b) and (c) together. `none` for a notice delivered before September 1,
2015, which the former law governs. -/
def contentComplies (s : Source) (n : Notice) : Option Bool :=
  if n.delivered < date 2015 9 1 then none
  else some (b_complies n && (!c_property s || n.lienStatement.any c_statementComplies))

def lien : CStatement :=
  { page := 1, points := 14, boldface := true, uppercase := false, substantially := true }
def plain : Notice :=
  { delivered := date 2027 3 1, homesteadStatement := true, homesteadInCapitals := true }

#guard c_property .omittedProperty && c_property .erroneouslyExempted &&
  c_property .differentAccountPriorOwner && !c_property .other
#guard c_statementComplies lien && !c_statementComplies { lien with points := 12 }
#guard c_statementComplies { lien with boldface := false, uppercase := true }
#guard !c_statementComplies { lien with page := 2 }
#guard !c_statementComplies { lien with boldface := false }
#guard contentComplies .other plain == some true
#guard contentComplies .omittedProperty plain == some false
#guard contentComplies .omittedProperty { plain with lienStatement := some lien } == some true
#guard contentComplies .other { plain with homesteadInCapitals := false } == some false
#guard contentComplies .other { plain with delivered := date 2015 8 31 } == none

/-- **Neither excuse reaches a taxpayer whose bill was mailed and whose name and
address the collector knows.** -/
theorem known_taxpayer_required (t : Taxpayer) (hr : t.onDelinquentRoll = true)
    (hb : t.billNotMailed = none) (hn : t.knowsName = true) (ha : t.knowsAddress = true) :
    a_required t = true := by
  simp [a_required, a_1_excused, a_2_excused, hr, hb, hn, ha]

/-- **The homestead statement is due even on a notice about no homestead**: no
delinquency source removes it. -/
theorem homestead_statement_always (s : Source) (n : Notice) (h : n.homesteadStatement = false)
    (hd : ¬ n.delivered < date 2015 9 1) : contentComplies s n = some false := by
  simp [contentComplies, b_complies, h, hd]

end S3304

/-! ## 5. § 41.01: duties of the appraisal review board -/

namespace S4101

/-- The subchapters of chapter 23 that (a)(5) names are C, D, E and H. -/
inductive Subchapter where
  | c | d | e | h | another
  deriving DecidableEq, Repr

def Subchapter.named (s : Subchapter) : Bool := s != .another

/-- Something that may come before the board. -/
inductive Matter where
  /-- A protest "initiated by" a property owner. -/
  | ownerProtest
  /-- A challenge "initiated by" a taxing unit. -/
  | unitChallenge
  /-- An error in the appraisal records or rolls, and whether it is clerical. -/
  | rollError (clerical : Bool)
  /-- A motion to correct an appraisal roll under § 25.25. -/
  | motion25_25
  /-- Whether an exemption or partial exemption is improperly granted. -/
  | exemptionGranted
  /-- Whether land is improperly granted appraisal under a subchapter of ch. 23. -/
  | landAppraisalGranted (s : Subchapter)
  /-- Anything else, and whether "this title specifically authorizes or requires"
  it. -/
  | otherAction (titleAuthorizesOrRequires : Bool)
  deriving DecidableEq, Repr

/-- (a)(1)–(6): the paragraph that makes the matter the board's duty, if one
does. -/
def a_paragraph : Matter → Option Nat
  | .ownerProtest => some 1
  | .unitChallenge => some 2
  | .rollError clerical => if clerical then some 3 else none
  | .motion25_25 => some 4
  | .exemptionGranted => some 5
  | .landAppraisalGranted s => if s.named then some 5 else none
  | .otherAction authorized => if authorized then some 6 else none

#guard a_paragraph .ownerProtest == some 1 && a_paragraph .unitChallenge == some 2
#guard a_paragraph (.rollError true) == some 3 && a_paragraph (.rollError false) == none
#guard a_paragraph .motion25_25 == some 4 && a_paragraph .exemptionGranted == some 5
#guard a_paragraph (.landAppraisalGranted .h) == some 5 &&
  a_paragraph (.landAppraisalGranted .another) == none
#guard a_paragraph (.otherAction true) == some 6 && a_paragraph (.otherAction false) == none

/-- (b): "The board may not review or reject an agreement between a property
owner or the owner's agent and the chief appraiser under Section 1.111(e)."

**A choice:** the bar holds at the board even for an agreement said to be induced
by fraud (`CaseLaw.boardAndFraud`). -/
def b_barred (a : S1111.Agreement) : Bool := S1111.e_final a

#guard b_barred { party := .ownersAgent, protestPending := true }
#guard !b_barred { party := .propertyOwner }
#guard b_barred { party := .propertyOwner, mayBeCorrected := true, fraudulentlyInduced := true }

/-- The adoption of one year's hearing procedures. -/
structure Adoption where
  /-- "by rule". -/
  byRule : Bool := true
  /-- The public hearing on the proposed procedures. -/
  publicHearing : Option Day := none
  /-- The resolution that "finally adopt[s]" them. -/
  resolution : Option Day := none
  /-- § 5.103(d): the comptroller's model hearing procedures are incorporated. -/
  incorporatesModel : Bool := true
  /-- § 5.103(d): supplements "contradict or circumvent" the model. -/
  supplementsContradict : Bool := false
  deriving DecidableEq, Repr

/-- § 5.103(d), which (c) makes the board comply with. -/
def c_compliesWith5_103d (a : Adoption) : Bool := a.incorporatesModel && !a.supplementsContradict

/-- (c): "Not later than May 15 of each year", with § 1.06. -/
def c_deadline (closed : Holidays) (year : Nat) : Day := lastDay closed (date year 5 15)

/-- (c): by rule; a public hearing "Before adopting"; hearing and final adoption
by resolution not later than May 15 "of each year"; in compliance with
§ 5.103(d). The answer is for one year's duty. `none`: a year before 2022, before
(c) set a May 15 (H.B. 988, effective June 15, 2021).

**A choice:** the hearing and the resolution that satisfy a year fall within that
calendar year (`CaseLaw.adoptionYear`). **A choice:** they may fall on one day
(`CaseLaw.hearingSameDay`). -/
def c_complies (closed : Holidays) (year : Nat) (a : Adoption) : Option Bool :=
  if year < 2022 then none
  else some (a.byRule && c_compliesWith5_103d a &&
    (match a.publicHearing, a.resolution with
     | some h, some r =>
       decide (date year 1 1 ≤ h) && decide (h ≤ r) && decide (r ≤ c_deadline closed year)
     | _, _ => false))

-- May 15, 2027 is a Saturday: the last day is Monday the 17th.
#guard c_deadline noHolidays 2027 == date 2027 5 17
#guard c_deadline noHolidays 2026 == date 2026 5 15
#guard c_complies noHolidays 2026
  { publicHearing := some (date 2026 5 15), resolution := some (date 2026 5 15) } == some true
#guard c_complies noHolidays 2026
  { publicHearing := some (date 2026 5 1), resolution := some (date 2026 5 16) } == some false
#guard c_complies noHolidays 2026
  { publicHearing := some (date 2026 5 2), resolution := some (date 2026 5 1) } == some false
#guard c_complies noHolidays 2026 { resolution := some (date 2026 5 1) } == some false
#guard c_complies noHolidays 2026
  { publicHearing := some (date 2026 5 1), resolution := some (date 2026 5 1),
    supplementsContradict := true } == some false
-- One year's adoption does not serve a later year.
#guard c_complies noHolidays 2027
  { publicHearing := some (date 2022 1 5), resolution := some (date 2022 1 5) } == some false
#guard c_complies noHolidays 2022
  { publicHearing := some (date 2022 1 5), resolution := some (date 2022 1 5) } == some true
#guard c_complies noHolidays 2021
  { publicHearing := some (date 2021 5 1), resolution := some (date 2021 5 1) } == none

/-- (d): those who get copies. -/
structure Distribution where
  /-- The appraisal district's board of directors. -/
  directors : Option Day
  /-- The district's taxpayer liaison officer. -/
  liaison : Option Day
  comptroller : Option Day
  deriving DecidableEq, Repr

/-- (d): "not later than the 15th day after the date the board adopts the hearing
procedures", with § 1.06. -/
def d_deadline (closed : Holidays) (adopted : Day) : Day := lastDay closed (adopted.plus 15)

/-- (d): all three recipients, each in time. -/
def d_complies (closed : Holidays) (adopted : Day) (x : Distribution) : Bool :=
  [x.directors, x.liaison, x.comptroller].all fun sent =>
    sent.any fun s => decide (s ≤ d_deadline closed adopted)

-- Adopted Friday 14 May 2027; the 15th day after is Saturday the 29th.
#guard d_deadline noHolidays (date 2027 5 14) == date 2027 5 31
#guard d_complies noHolidays (date 2026 5 1)
  ⟨some (date 2026 5 16), some (date 2026 5 4), some (date 2026 5 18)⟩
#guard !d_complies noHolidays (date 2026 5 1)
  ⟨some (date 2026 5 4), some (date 2026 5 4), some (date 2026 5 19)⟩
#guard !d_complies noHolidays (date 2026 5 1) ⟨some (date 2026 5 4), none, some (date 2026 5 4)⟩

/-- (e): where copies are posted. `rooms` says, for each room in which the board
conducts hearings, whether a copy is "in a prominent place"; `website` is `none`
if the district maintains no website, else whether the copy is on it. -/
structure Posting where
  rooms : List Bool
  website : Option Bool
  deriving DecidableEq, Repr

/-- (e)(1) "and" (2). -/
def e_complies (p : Posting) : Bool := p.rooms.all (· == true) && p.website.all (· == true)

#guard e_complies ⟨[true, true], some true⟩ && e_complies ⟨[true], none⟩
#guard !e_complies ⟨[true, false], some true⟩ && !e_complies ⟨[true], some false⟩

/-- **A 1.111(e) agreement is out of the board's reach whether or not anyone
calls it fraudulent.** -/
theorem b_fraud_irrelevant (a : S1111.Agreement) (f : Bool) :
    b_barred { a with fraudulentlyInduced := f } = b_barred a := rfl

/-- **An error that is not clerical is no duty under (a)(3)**, and the duties are
numbered 1 to 6. -/
theorem paragraphs_one_to_six (m : Matter) (n : Nat) (h : a_paragraph m = some n) :
    1 ≤ n ∧ n ≤ 6 := by
  cases m <;> simp only [a_paragraph] at h <;> (try split at h) <;> simp_all <;> omega

/-- **§ 1.06 never shortens the board's time.** -/
theorem deadline_not_before_may15 (closed : Holidays) (year : Nat) :
    date year 5 15 ≤ c_deadline closed year := le_lastDay _ _

end S4101

def cites : List (Code × String) :=
  [(.TX, "11.14"), (.TX, "25.21"), (.TX, "32.07"), (.TX, "33.04"), (.TX, "41.01"),
   (.TX, "1.04"), (.TX, "1.06"), (.TX, "1.111"), (.TX, "5.103"), (.TX, "11.13"), (.TX, "11.42"),
   (.TX, "11.43"), (.TX, "11.432"), (.TX, "25.13"), (.TX, "25.25"), (.TX, "31.01"),
   (.TX, "33.011"), (.TX, "33.41"), (.TX, "42.09"), (.TX, "111.016")]

#guard citesExist cites

/-! ## Questions the text leaves open, and the courts' answers -/

namespace CaseLaw

def mixedUse : OpenQuestion where
  sections := [(.TX, "11.14")]
  question := "§ 11.14(a) exempts property \"not held or used for production of income\". Is \
    property used partly to produce income and partly not, such as a family car also driven \
    for hire, exempt at all?"
  assumed := "No: any use for production of income takes it out (`S1114.a_exempt`)."

theorem mixedUse_settled : Settled mixedUse := sorry

def noticeDeadlineRolls : OpenQuestion where
  sections := [(.TX, "1.06"), (.TX, "11.14")]
  question := "§ 11.14(e) wants notice \"Not later than the 30th day prior\" to the hearing. \
    When that day is a weekend or holiday, does § 1.06 allow publication on the next business \
    day, fewer than 30 days before the hearing?"
  assumed := "Yes (`S1114.e_firstPublished`)."

theorem noticeDeadlineRolls_settled : Settled noticeDeadlineRolls := sorry

def republicationForm : OpenQuestion where
  sections := [(.TX, "11.14")]
  question := "Must each republication under § 11.14(e)(3) also be outside the advertisement \
    section and at least half a page?"
  assumed := "Yes (`S1114.e_3_republished`)."

theorem republicationForm_settled : Settled republicationForm := sorry

def optInYear : OpenQuestion where
  sections := [(.TX, "11.14"), (.TX, "11.42")]
  question := "§ 11.14(c) lets a taxing unit provide for taxation of the exempt property. From \
    which tax year does an action taken after January 1 operate?"
  assumed := "From the first tax year whose January 1 is on or after the day of the action \
    (`S1114.c_providesForTaxation`)."

theorem optInYear_settled : Settled optInYear := sorry

def adoptionYear : OpenQuestion where
  sections := [(.TX, "41.01")]
  question := "§ 41.01(c) wants the hearing and adoption \"Not later than May 15 of each year\". \
    May an adoption made in an earlier calendar year, such as after that year's May 15, serve?"
  assumed := "No: both fall within the year they serve (`S4101.c_complies`)."

theorem adoptionYear_settled : Settled adoptionYear := sorry

def hearingSameDay : OpenQuestion where
  sections := [(.TX, "11.14"), (.TX, "41.01")]
  question := "§ 11.14(e) and § 41.01(c) require a hearing before the governing body or board \
    acts. May it act on the day of the hearing?"
  assumed := "Yes (`S1114.e_allowed`, `S4101.c_complies`)."

theorem hearingSameDay_settled : Settled hearingSameDay := sorry

def lookbackVersion : OpenQuestion where
  sections := [(.TX, "25.21")]
  question := "H.B. 1090 (2021) cut the look-back for real property from five years to three \
    with no transition clause. Does the date the omission is discovered pick the version?"
  assumed := "Yes (`S2521.lookback`)."

theorem lookbackVersion_settled : Settled lookbackVersion := sorry

def olderOmittedYears : OpenQuestion where
  sections := [(.TX, "25.21")]
  question := "§ 25.21(a) orders an appraisal as of January 1 of \"each tax year that it was \
    omitted\". Are omitted years older than the look-back period appraised too?"
  assumed := "No: only those within the period (`S2521.a_years`)."

def olderOmittedYears_ruling : Ruling olderOmittedYears where
  citation := "Atascosa County v. Atascosa County Appraisal Dist., 990 S.W.2d 255, 258 (Tex. 1999)"
  opinion := 2389878
  court := .highest
  words := "Thus, under section 25.21, the omitted property is added to the current year’s \
    appraisal records, and the current appraisal can include an appraisal for each year the \
    property was omitted from the appraisal records for up to the five preceding years."
  holding := "The back-appraisal reaches the omitted years only as far back as the statutory \
    look-back period, then five years for real property."
  changed := false
  currency := "H.B. 1090 (2021) changed five years to three for real property and added \"tax\" \
    before \"years\"; the words that tie the appraisal to the omitted years are unchanged."

def entryWithinLookback : OpenQuestion where
  sections := [(.TX, "25.21")]
  question := "§ 25.21(a) speaks of what the chief appraiser \"discovers\". Must the property \
    also be entered in the appraisal records within the look-back period?"
  assumed := "Yes: the preceding years are counted back from the year of entry \
    (`S2521.a_years`)."

def entryWithinLookback_ruling : Ruling entryWithinLookback where
  citation := "Heritage Operating, L.P. v. Barbers Hill Indep. Sch. Dist., 496 S.W.3d 318, 324 \
    (Tex. App.—Houston [14th Dist.] 2016)"
  opinion := 5285741
  court := .appeals
  words := "At that time, the steps governing the appraisal of omitted personal property were as \
    follows: 1. The chief appraiser adds omitted personal property to supplemental appraisal \
    records within two years of the omitted year."
  holding := "Omitted personal property must be added to the appraisal records within two years \
    of the omitted tax year."
  changed := false
  currency := "The two-year period for personal property is unchanged; H.B. 1090 (2021) only \
    added \"tax\" before \"years\" in that clause. Petition history was not checked."

def wrongOwnerNotOmitted : OpenQuestion where
  sections := [(.TX, "25.21")]
  question := "Is property that is on the appraisal roll under the wrong owner's name \"omitted\" \
    from the roll?"
  assumed := "No (`S2521.omitted`)."

def wrongOwnerNotOmitted_ruling : Ruling wrongOwnerNotOmitted where
  citation := "Willacy Cnty. Appraisal Dist. v. Sebastian Cotton & Grain, Ltd., 555 S.W.3d 29 \
    (Tex. 2018)"
  opinion := 6109716
  court := .highest
  words := "However, here the property was not omitted from the tax rolls; it was simply listed \
    with a potentially wrong owner. This provision is thus inapplicable where the error can be \
    corrected under section 25.25(b)."
  holding := "Property listed with a potentially wrong owner was not omitted from the rolls, so \
    § 25.21 does not apply where the error can be corrected under § 25.25(b)."
  changed := false
  currency := "H.B. 1090 (2021) changed the look-back period and added \"tax\" before \"years\", \
    not what \"omitted\" means."

def saleOnJanuaryFirst : OpenQuestion where
  sections := [(.TX, "32.07")]
  question := "§ 32.07(a) reaches whoever \"owns or acquires the property on January 1\". When it \
    is sold on January 1, are seller and buyer both personally liable?"
  assumed := "Yes (`S3207.sale_on_january_first_two`)."

theorem saleOnJanuaryFirst_settled : Settled saleOnJanuaryFirst := sorry

def purchaserWithoutDuty : OpenQuestion where
  sections := [(.TX, "32.07")]
  question := "§ 32.07(h) makes an installment purchaser with the duty to pay taxes an owner. Is \
    a purchaser without that duty never an owner for § 32.07(a)?"
  assumed := "Never (`S3207.h_owner`)."

theorem purchaserWithoutDuty_settled : Settled purchaserWithoutDuty := sorry

def exceptionsDisplaceOwner : OpenQuestion where
  sections := [(.TX, "32.07"), (.TX, "25.13")]
  question := "§ 32.07(a) applies \"Except as provided by Subsections (b) and (c)\". Where (b) or \
    (c) applies, is an owner who is not named there also liable under (a)?"
  assumed := "No (`S3207.personallyLiable`)."

theorem exceptionsDisplaceOwner_settled : Settled exceptionsDisplaceOwner := sorry

def dutyWithoutControl : OpenQuestion where
  sections := [(.TX, "32.07")]
  question := "§ 32.07(g)(1) includes an officer or employee \"under a duty\" as a responsible \
    individual. Is one liable under (e) without controlling or supervising the collection or \
    the paying over?"
  assumed := "No (`S3207.e_liable`)."

def dutyWithoutControl_statute : StatuteAnswer dutyWithoutControl where
  citation := "Tex. Tax Code § 32.07(e), (g)(1)"
  code := .TX
  sect := "32.07"
  words := "an individual who controls or supervises the collection of tax or money from another \
    person, or an individual who controls or supervises the accounting for and paying over of \
    the tax or money, and who wilfully fails to pay or cause to be paid"
  holding := "No. The liability sentence reaches only an individual who controls or supervises \
    collection, or accounting and paying over, and who wilfully fails to pay. (g)(1) defines \
    the label 'responsible individual' and does not remove those elements."
  changed := false

def nameOrAddress : OpenQuestion where
  sections := [(.TX, "33.04")]
  question := "§ 33.04(a)(2) excuses the notice when the collector cannot determine the \
    taxpayer's \"name and address\". Must both be unknown?"
  assumed := "No: lacking either one excuses it (`S3304.a_2_excused`)."

theorem nameOrAddress_settled : Settled nameOrAddress := sorry

def precedingAcquisition : OpenQuestion where
  sections := [(.TX, "33.04"), (.TX, "33.011")]
  question := "Is property \"described by Section 33.011(i)\" any of the three kinds in \
    § 33.011(i)(2), or only when the tax also relates to a date before the owner acquired it?"
  assumed := "Any of the three kinds (`S3304.c_property`)."

theorem precedingAcquisition_settled : Settled precedingAcquisition := sorry

def largerType : OpenQuestion where
  sections := [(.TX, "33.04")]
  question := "Does type larger than 14 points satisfy § 33.04(c)'s \"14-point\"?"
  assumed := "Yes (`S3304.c_statementComplies`)."

theorem largerType_settled : Settled largerType := sorry

def boardAndFraud : OpenQuestion where
  sections := [(.TX, "41.01"), (.TX, "1.111")]
  question := "A § 1.111(e) agreement may be attacked for fraud. May the appraisal review board \
    itself review or reject one said to be induced by fraud?"
  assumed := "No (`S4101.b_barred`)."

theorem boardAndFraud_settled : Settled boardAndFraud := sorry

end CaseLaw

end TxLaw.Rules.TX.ExemptionsLiensAndAppraisalReview
