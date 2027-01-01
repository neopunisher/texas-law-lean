import TxLaw.Rules.Core
import TxLaw.Rules.TX.PossessoryInterestsRefundsAndApportionment

/-!
# Tax Code §§ 141.001, 151.0101, 171.001, 171.109: the Multistate Tax Compact,
taxable services, who pays the franchise tax, and the relocation deduction

Written from the official text as downloaded (current through the 89th
Legislature, 2025). A reading aid, not legal advice.

**Modelled.**
* § 171.001(a)–(d), with the definitions it turns on: taxable entity (§ 171.0002),
  passive entity and active trade or business (§§ 171.0003–171.0004), new
  veteran-owned business (§ 171.0005).
* § 171.109(a)–(d), relocation costs, with the transition clause of H.B. 500
  (2013), § 13(b): it reaches only an entity that relocates on or after
  September 1, 2013. The deduction is taken from apportioned margin, and zero or
  less is zero (§ 171.101(c)).
* § 151.0101(a)–(b): the list of taxable services, with item (5) and its
  exceptions in full ("taxable boat or motor" from § 160.001), item (16), the
  incidental-service rule of § 151.00394(b), and two older states of the law,
  chosen by the day the tax liability accrued from September 1, 2001: before
  September 1, 2019, when a "boat" under § 160.001(2) was what Parks and Wildlife
  Code § 31.003 called one, not more than 65 feet, and not 115 (H.B. 4032,
  §§ 8, 11 and 12); and before July 1, 2025, when the list still had "Internet
  access service" (S.B. 1405, § 11).
* Former § 171.109 ("Surplus"), subsections (a)–(n), which H.B. 3 (2006) struck,
  for reports originally due before January 1, 2008 (H.B. 3, §§ 22(a), 26).
  A decision about one of those reports that cites "§ 171.109" construes this
  text; the number was reused in 2013. The text is the one H.B. 3 set out as
  struck. Of former § 171.113 only the effect of its election on § 171.109(b) and
  (g) is taken in, as a finding.
* § 141.001: the Compact, Articles II through XII where they state a condition,
  a computation or a limit; Texas's adoption of Article VIII (§ 141.005) and its
  commission member (§ 141.002).

**Not modelled.**
* The services that other sections define (amusement, cable television,
  personal, telecommunications, credit reporting, debt collection, insurance,
  information, real property, data processing, real property repair, security,
  telephone answering; and what "motor vehicle parking and storage" covers): each
  is a finding that the service meets its definition. Exemptions.
* Apart from former § 171.109, the franchise tax for reports originally due
  before January 1, 2008 (H.B. 3, § 22), including former §§ 171.110–171.113
  (§ 171.112(g) said chapter 141 did not apply). When each part of former
  § 171.109 first took effect, and its earlier wordings. The uncodified § 21 of
  H.B. 3 ("is not an income tax").
* The Subchapter B exemptions (a finding); rates and computation of margin
  (other blocks).
* Compact Article I (purposes); Article VI ¶ 1(d)–(l), ¶ 2(b)–(c), ¶ 3 and ¶ 4(a),
  (d)–(f) (seal, meetings, staff, reports, accounts, powers to study and
  publish: the Commission's internal business); Article IX ¶ 2, ¶ 5 and ¶ 10–12
  (the panel, where the board sits, filing and publishing); the direction in
  Article XII to construe liberally.
* Whether the franchise tax is an "income tax" within Article II ¶ 4:
  *Graphic Packaging Corp. v. Hegar*, 538 S.W.3d 89 (Tex. 2017), did not decide
  it, holding that § 171.106 excludes the Compact's formula either way.
-/

namespace TxLaw.Rules.TX.FranchiseImpositionCompactAndTaxableServices

/-! ## § 171.0003 and § 171.0004: passive entity -/

/-- § 171.0004(b)–(e): what an entity (or someone acting for it, (c)) does. -/
structure Business where
  /-- (b)(1), (c): "one or more active operations that form a part of the process
  of earning income or profit", not counting anything (e) takes out. -/
  activeOperations : Bool := false
  /-- (b)(2), (c): "performs active management and operational functions". -/
  activeManagement : Bool := false
  /-- (d): its assets "are used in the active trade or business of one or more
  related entities". -/
  assetsUsedByRelated : Bool := false
  /-- (e)(1): owns "a royalty interest or a nonoperating working interest in
  mineral rights". -/
  ownsRoyaltyInterest : Bool := false
  /-- (e)(2): pays "compensation to employees or independent contractors for
  financial or legal services reasonably necessary". -/
  paysFinancialOrLegal : Bool := false
  /-- (e)(3): holds "a seat on the board of directors of an entity". -/
  holdsBoardSeat : Bool := false
  deriving DecidableEq, Repr

/-- § 171.0004(b) and (d). Each fact of (e) "does not constitute conduct of an
active trade or business", so none appears in either route. -/
def conductsActiveBusiness (b : Business) : Bool :=
  (b.activeOperations && b.activeManagement) || b.assetsUsedByRelated

/-- (e): royalties, paid advisers and a board seat alone are not an active trade
or business. -/
theorem e_alone_not_active (r p s : Bool) :
    conductsActiveBusiness {
      ownsRoyaltyInterest := r, paysFinancialOrLegal := p, holdsBoardSeat := s } = false := by
  cases r <;> cases p <;> cases s <;> decide

/-- The kinds of income § 171.0003(a)(2) and (b) name. -/
inductive IncomeKind where
  /-- (a)(2)(A): "dividends, interest, foreign currency exchange gain, periodic and
  nonperiodic payments with respect to notional principal contracts, option
  premiums, cash settlement or termination payments with respect to a financial
  instrument, and income from a limited liability company". -/
  | financial
  /-- (a)(2)(B): "distributive shares of partnership income". -/
  | distributiveShare
  /-- (a)(2)(C): capital gains from real property, gains from exchange-traded
  commodities and from securities. -/
  | gains
  /-- (a)(2)(D): mineral royalties, bonuses, delay rentals and other nonoperating
  mineral interests. -/
  | mineral
  /-- (b)(1): "rent". -/
  | rent
  /-- (b)(2): "income received by a nonoperator from mineral properties under a
  joint operating agreement" where an affiliate is the operator. -/
  | affiliatedNonoperator
  | other
  deriving DecidableEq, Repr

structure Income where
  kind : IncomeKind
  /-- Cents of federal gross income; a loss, such as a partnership loss share, is
  negative. -/
  amount : Int
  /-- What the entity does to receive it, if anything; § 171.0004 says whether
  that is "conducting an active trade or business". -/
  activity : Option Business := none
  deriving DecidableEq, Repr

/-- § 171.0003(a)(3): received "from conducting an active trade or business", as
§ 171.0004 defines it. -/
def Income.fromActiveBusiness (i : Income) : Bool := i.activity.any conductsActiveBusiness

/-- § 171.0003(a)(2), (b): does the item count toward the 90 percent? Rent and the
affiliated nonoperator's income do not. -/
def qualifying (k : IncomeKind) : Bool :=
  k == .financial || k == .distributiveShare || k == .gains || k == .mineral

/-- The sum of the amounts. A negative one adds nothing. The text says "to the
extent ... greater than zero" only of distributive shares of partnership income
((a)(2)(B)). **A choice:** a negative amount of any other kind is dropped too,
from the income that qualifies and from the federal gross income it is measured
against (`CaseLaw.negativeIncome`). -/
def total : List Income → Nat
  | [] => 0
  | i :: rest => i.amount.toNat + total rest

/-- § 171.0003(a)(1): "a general or limited partnership or a trust, other than a
business trust". -/
inductive Form where
  /-- "a limited liability partnership" is a general partnership whose liability
  is limited by registration (§ 171.0002(b)(2)(B)): `limitedLiability`. -/
  | generalPartnership (ownedOnlyByNaturalPersons limitedLiability : Bool)
  | limitedPartnership
  | trust
  | businessTrust
  /-- § 171.0002(d): `limitsLiability` is "formed in a manner under the statutes
  ... that limit the liability of the entity". -/
  | soleProprietorship (limitsLiability : Bool)
  | corporation
  | limitedLiabilityCompany
  | bankingCorporation
  | savingsAndLoan
  | professionalAssociation
  | businessAssociation
  /-- "A joint venture does not include" a Treas. Reg. § 1.761-2(a)(3)
  arrangement that elects out of partnership treatment. -/
  | jointVenture (electedOutOfPartnership : Bool)
  | jointStockCompany
  | holdingCompany
  | combinedGroup
  | otherLegalEntity
  deriving DecidableEq, Repr

def partnershipOrTrust : Form → Bool
  | .generalPartnership .. | .limitedPartnership | .trust => true
  | _ => false

/-- § 171.0003(a): "An entity is a passive entity only if" (1), (2) "at least 90
percent" and (3) "not ... more than 10 percent"; (a-1): income described by (a)(2)
is not active-business income. **A choice:** an entity with no federal gross
income is not passive, its gross income not "consist[ing]" of any of them
(`CaseLaw.noIncomeNotPassive`). -/
def passive (form : Form) (income : List Income) : Bool :=
  partnershipOrTrust form && decide (0 < total income) &&
    decide (9 * total income ≤ 10 * total (income.filter fun i => qualifying i.kind)) &&
    decide (10 * total (income.filter fun i => i.fromActiveBusiness && !qualifying i.kind)
      ≤ total income)

/-- Active operations with active management: a business under § 171.0004(b). -/
def trading : Business := { activeOperations := true, activeManagement := true }

#guard Income.fromActiveBusiness { kind := .other, amount := 1, activity := some trading }
#guard !Income.fromActiveBusiness
  { kind := .other, amount := 1, activity := some { activeOperations := true } }
#guard Income.fromActiveBusiness
  { kind := .other, amount := 1, activity := some { assetsUsedByRelated := true } }
#guard !Income.fromActiveBusiness
  { kind := .mineral, amount := 1, activity := some { ownsRoyaltyInterest := true } }

-- Exactly 90 percent qualifying and 10 percent active passes; one cent less does not.
#guard passive .limitedPartnership [{ kind := .financial, amount := 90 },
  { kind := .other, amount := 10, activity := some trading }]
#guard !passive .limitedPartnership [{ kind := .financial, amount := 89 },
  { kind := .other, amount := 11, activity := some trading }]
-- Rent is never qualifying income (b)(1); a business trust is never passive.
#guard !passive .trust [{ kind := .rent, amount := 100 }]
#guard !passive .businessTrust [{ kind := .financial, amount := 100 }]
-- (a-1): dividends earned in an active business still are not active income.
#guard passive .trust [{ kind := .financial, amount := 100, activity := some trading }]
#guard !passive .limitedPartnership []
-- (a)(2)(B): a partnership loss share adds nothing to either side.
#guard passive .limitedPartnership [{ kind := .gains, amount := 90 },
  { kind := .other, amount := 10 }, { kind := .distributiveShare, amount := -500 }]

theorem total_split (l : List Income) :
    total (l.filter fun i => qualifying i.kind) +
      total (l.filter fun i => i.fromActiveBusiness && !qualifying i.kind) ≤ total l := by
  induction l with
  | nil => decide
  | cons i rest ih =>
    cases hq : qualifying i.kind <;> cases ha : i.fromActiveBusiness <;>
      simp [hq, ha, total] <;> omega

/-- **(a)(3) never decides a case**: with (a-1), an entity that meets the 90
percent test cannot have more than 10 percent from an active business, whatever
§ 171.0004 makes of its activities. -/
theorem a3_follows_from_a2 (l : List Income)
    (h : 9 * total l ≤ 10 * total (l.filter fun i => qualifying i.kind)) :
    10 * total (l.filter fun i => i.fromActiveBusiness && !qualifying i.kind) ≤ total l := by
  have := total_split l
  omega

/-- **Only partnerships and trusts can be passive.** -/
theorem passive_needs_form (f : Form) (l : List Income) (h : passive f l = true) :
    partnershipOrTrust f = true := by
  simp [passive] at h; exact h.1.1.1

/-! ## § 171.0002: taxable entity -/

/-- Who is looking to (c)(4). -/
inductive ReitMember where
  /-- "a real estate investment trust (REIT)". -/
  | reit
  /-- "its 'qualified REIT subsidiary' entities". -/
  | qualifiedSubsidiary
  /-- (B): "a limited partnership or other entity" that is neither, "without regard
  to whether a REIT holds an interest in it". -/
  | otherHolder
  deriving DecidableEq, Repr

/-- § 171.0002(c): "Taxable entity" does not include an entity that is one of these. -/
inductive Carveout where
  /-- (c)(1): grantor trust, all grantors and beneficiaries "natural persons or
  charitable entities", "excluding a trust taxable as a business entity". -/
  | grantorTrust (allNaturalOrCharitable taxableAsBusiness : Bool)
  /-- (c)(2) -/
  | estate (ofNaturalPerson taxableAsBusiness : Bool)
  /-- (c)(3) -/
  | escrow
  /-- (c)(4): (A) a REIT "with any amount of its assets in direct holdings of real
  estate, other than real estate it occupies for business purposes" is taxable;
  (B) an entity "that directly holds the real estate as described in Paragraph
  (A) is not exempt under this subdivision". `directHoldingsNotOccupied`: the
  entity asked about itself holds such real estate directly.

  **A choice:** (B)'s "other entity" takes in a qualified REIT subsidiary that
  holds the real estate itself (`CaseLaw.reitSubsidiaryHolding`). -/
  | reit (member : ReitMember) (directHoldingsNotOccupied : Bool)
  /-- (c)(5) -/
  | remic
  /-- (c)(6) -/
  | selfInsuranceTrust2212
  /-- (c)(7) -/
  | trust401a
  /-- (c)(8) -/
  | exempt501c9
  /-- (c)(9): "an unincorporated entity organized as a political committee". -/
  | politicalCommittee (unincorporated : Bool)
  deriving DecidableEq, Repr

def Carveout.applies : Carveout → Bool
  | .grantorTrust all business => all && !business
  | .estate natural business => natural && !business
  | .escrow => true
  | .reit member direct => member != .otherHolder && !direct
  | .remic | .selfInsuranceTrust2212 | .trust401a | .exempt501c9 => true
  | .politicalCommittee unincorporated => unincorporated

structure Entity where
  form : Form
  /-- Federal gross income "during the period on which margin is based". -/
  income : List Income := []
  /-- (b)(4): "exempt from taxation under Subchapter B". -/
  exemptUnderSubchapterB : Bool := false
  carveout : Option Carveout := none
  deriving DecidableEq, Repr

/-- § 171.0002(b)(1)–(2) and (d): the two forms (b) names. -/
def excludedForm : Form → Bool
  | .soleProprietorship limitsLiability => !limitsLiability
  | .generalPartnership natural limited => natural && !limited
  | .jointVenture electedOut => electedOut
  | _ => false

/-- § 171.0002(a)–(d). -/
def taxableEntity (e : Entity) : Bool :=
  !excludedForm e.form && !passive e.form e.income && !e.exemptUnderSubchapterB &&
    !e.carveout.any Carveout.applies

#guard !taxableEntity { form := .soleProprietorship false }
#guard taxableEntity { form := .soleProprietorship true }
#guard !taxableEntity { form := .generalPartnership true false }
#guard taxableEntity { form := .generalPartnership true true }
#guard taxableEntity { form := .generalPartnership false false }
#guard !taxableEntity { form := .trust, carveout := some (.grantorTrust true false) }
#guard taxableEntity { form := .corporation, carveout := some (.reit .reit true) }
#guard !taxableEntity { form := .corporation, carveout := some (.reit .qualifiedSubsidiary false) }
#guard taxableEntity { form := .corporation, carveout := some (.reit .qualifiedSubsidiary true) }
#guard taxableEntity { form := .limitedPartnership, carveout := some (.reit .otherHolder true) }

/-- **A partnership or other entity under a REIT gets nothing from (c)(4)**,
whatever it holds. -/
theorem holder_not_carved_out (direct : Bool) :
    Carveout.applies (.reit .otherHolder direct) = false := rfl

/-- **A general partnership registered as an LLP is a taxable entity** even when
every owner is a natural person, unless it is passive or exempt. -/
theorem llp_is_taxable :
    taxableEntity { form := .generalPartnership true true } = true := by decide

/-! ## § 171.0005 and § 171.001: imposition -/

/-- One owner, for § 171.0005(a). -/
structure Owner where
  naturalPerson : Bool
  /-- (a)(1): "served in and was honorably discharged from a branch of the United
  States armed forces". -/
  honorablyDischarged : Bool
  /-- (a)(2): "provides verification to the comptroller". -/
  verified : Bool
  deriving DecidableEq, Repr

structure VeteranFacts where
  owners : List Owner
  /-- (c)(1): "chartered or organized or otherwise formed in this state". -/
  formedHere : Bool
  /-- (c)(2): when it "first begins doing business in this state". -/
  beganBusiness : Day
  /-- The day it ceased to qualify, if it has. -/
  ceased : Option Day := none
  deriving DecidableEq, Repr

/-- § 171.0005(a), (c): "a new business in which each owner is a natural person
who" served, was honorably discharged and provides verification. -/
def newVeteranOwned (v : VeteranFacts) : Bool :=
  v.owners.all (fun o => o.naturalPerson && o.honorablyDischarged && o.verified) &&
    v.formedHere && decide (date 2022 1 1 ≤ v.beganBusiness)

/-- § 171.001(d)(1)–(2): "the earlier of" the fifth anniversary of beginning
business and the day it ceases to qualify. S.B. 938 (2021) would have repealed
(d) on January 1, 2026; H.B. 346 (2025) repealed that repeal first. -/
def veteranExemptionEnds (v : VeteranFacts) : Day :=
  match v.ceased with
  | none => plusYears v.beganBusiness 5
  | some c => (plusYears v.beganBusiness 5).earlier c

/-- § 171.001(d): the tax "is not imposed" on the business "until" that day.
**A choice:** "until" is read as up to but not including it
(`CaseLaw.veteranUntil`). -/
def veteranExempt (v : VeteranFacts) (d : Day) : Bool :=
  newVeteranOwned v && decide (d < veteranExemptionEnds v)

structure ImpositionFacts where
  entity : Entity
  /-- (a): "does business in this state". Undefined in the chapter: a finding. -/
  doesBusinessHere : Bool := false
  /-- (a): "chartered or organized in this state". -/
  charteredHere : Bool := false
  /-- (b): taxing this entity would pass "the limits of the United States
  Constitution and the federal law adopted under" it. -/
  beyondFederalLimits : Bool := false
  veteran : Option VeteranFacts := none
  /-- The day asked about. -/
  day : Day
  deriving Repr

/-- § 171.001(a): "each taxable entity that does business in this state or that is
chartered or organized in this state". -/
def a (f : ImpositionFacts) : Bool :=
  taxableEntity f.entity && (f.doesBusinessHere || f.charteredHere)

/-- § 171.001(c): not imposed if the entity "qualifies as a passive entity". -/
def c (f : ImpositionFacts) : Bool := passive f.entity.form f.entity.income

/-- § 171.001(d), "Notwithstanding Subsection (a)". -/
def d (f : ImpositionFacts) : Bool := f.veteran.any (veteranExempt · f.day)

/-- § 171.001(a)–(d): is the franchise tax imposed? -/
def imposed (f : ImpositionFacts) : Bool :=
  a f && !f.beyondFederalLimits && !c f && !d f

/-- § 171.001(c) with § 171.0011(a): the additional tax on an entity that becomes
no longer subject to the tax is not imposed on a passive entity either. -/
def additionalTaxImposed (noLongerSubject passiveThen : Bool) : Bool :=
  noLongerSubject && !passiveThen

/-- A veteran-owned business that began on March 1, 2022. -/
def sample : VeteranFacts :=
  { owners := [{ naturalPerson := true, honorablyDischarged := true, verified := true }],
    formedHere := true, beganBusiness := date 2022 3 1 }

#guard veteranExempt sample (date 2027 2 28) && !veteranExempt sample (date 2027 3 1)
#guard !veteranExempt { sample with ceased := some (date 2024 6 1) } (date 2024 6 1)
#guard !newVeteranOwned { sample with beganBusiness := date 2021 12 31 }
#guard newVeteranOwned { sample with beganBusiness := date 2022 1 1 }
#guard !newVeteranOwned { sample with formedHere := false }
#guard imposed { entity := { form := .corporation }, charteredHere := true, day := date 2026 1 1 }
#guard !imposed { entity := { form := .corporation }, day := date 2026 1 1 }
#guard !imposed {
  entity := { form := .corporation }, doesBusinessHere := true, beyondFederalLimits := true,
  day := date 2026 1 1 }
#guard !imposed {
  entity := { form := .limitedLiabilityCompany }, charteredHere := true, veteran := some sample,
  day := date 2026 1 1 }
#guard !imposed {
  entity := { form := .trust, income := [{ kind := .financial, amount := 5 }] },
  charteredHere := true, day := date 2026 1 1 }
#guard additionalTaxImposed true false && !additionalTaxImposed true true

/-- **Either ground suffices**: an entity chartered here is taxed though it does
no business here. -/
theorem charter_suffices (f : ImpositionFacts) (h₁ : taxableEntity f.entity = true)
    (h₂ : f.charteredHere = true) (h₃ : f.beyondFederalLimits = false) (h₄ : f.veteran = none)
    (h₅ : c f = false) : imposed f = true := by
  simp [imposed, a, d, h₁, h₂, h₃, h₄, h₅]

/-- **A passive entity pays none**, whatever else is found. -/
theorem passive_never_pays (f : ImpositionFacts) (h : c f = true) : imposed f = false := by
  simp [imposed, h]

/-- **The veteran exemption lasts at most five years.** -/
theorem exemption_at_most_five_years (v : VeteranFacts) (x : Day)
    (h : plusYears v.beganBusiness 5 ≤ x) : veteranExempt v x = false := by
  have he : veteranExemptionEnds v ≤ plusYears v.beganBusiness 5 := by
    unfold veteranExemptionEnds
    split
    · exact Nat.le_refl _
    · simp only [Day.le_def, Day.earlier_n]; exact Nat.min_le_left _ _
  have : veteranExemptionEnds v ≤ x := Nat.le_trans he h
  have hn : ¬ x < veteranExemptionEnds v := Nat.not_lt.mpr this
  simp [veteranExempt, hn]

/-! ## § 171.109: relocation costs -/

structure Cost where
  amount : Cents
  /-- "costs incurred by a taxable entity to relocate" its main office or other
  principal place of business. -/
  incurredToRelocate : Bool := true
  /-- (a)(1): "relocating computers and peripherals, other business supplies,
  furniture, and inventory". -/
  movesEquipmentOrInventory : Bool := false
  /-- (a)(2): "related to the relocation". -/
  relatedToRelocation : Bool := true
  /-- (a)(2): an "allowable" deduction "for federal income tax purposes". -/
  federallyDeductible : Bool := false
  deriving DecidableEq, Repr

/-- § 171.109(a): "means the costs incurred ... to relocate", and "includes" (1)
and (2). **A choice:** "includes" adds to the "means" clause and does not narrow
it, so a cost incurred to relocate counts though it is not federally deductible
(`CaseLaw.nondeductibleCost`). -/
def isRelocationCost (x : Cost) : Bool :=
  x.incurredToRelocate || x.movesEquipmentOrInventory ||
    (x.relatedToRelocation && x.federallyDeductible)

structure Relocation where
  /-- The day the main office or principal place of business relocated here. -/
  relocated : Day
  /-- (b): "to this state from another state". -/
  fromAnotherState : Bool := true
  /-- (b)(1): when the entity first did business here, if before or after. -/
  firstDidBusinessHere : Option Day := none
  /-- (b)(2): "a member of an affiliated group engaged in a unitary business". -/
  unitaryAffiliate : Bool := false
  /-- (b)(2): "another member of which is doing business in this state on the
  date" of the relocation. -/
  otherMemberHereThatDay : Bool := false
  costs : List Cost := []
  deriving Repr

/-- H.B. 500 (2013), § 13(b): "applies only to a taxable entity that relocates ...
on or after the effective date of this section", September 1, 2013 (§ 13(c)). -/
def effective : Day := date 2013 9 1

/-- § 171.109(b)(1): "did not do business in this state before relocating". -/
def b1 (r : Relocation) : Bool := r.firstDidBusinessHere.all fun x => decide (r.relocated ≤ x)

/-- § 171.109(b)(2). -/
def b2 (r : Relocation) : Bool := !(r.unitaryAffiliate && r.otherMemberHereThatDay)

/-- § 171.109(b), and the transition clause. -/
def qualifiesToDeduct (r : Relocation) : Bool :=
  decide (effective ≤ r.relocated) && r.fromAnotherState && b1 r && b2 r

/-- § 171.151: the three periods a report can be based on. -/
inductive Period where
  /-- (1): from the beginning date to "the day before the first anniversary". -/
  | initial
  /-- (2) -/
  | second
  /-- (3) -/
  | regularAnnual
  deriving DecidableEq, Repr

def costTotal : List Cost → Cents
  | [] => 0
  | x :: rest => (if isRelocationCost x then x.amount else 0) + costTotal rest

/-- § 171.109(b)–(c): the deduction on a report: only "on the report based on the
taxable entity's initial period". -/
def relocationDeduction (r : Relocation) (p : Period) : Cents :=
  if qualifiesToDeduct r && p == .initial then costTotal r.costs else 0

/-- § 171.101(a)(3) and (c): apportioned margin less the deduction; "zero or less
is computed as a zero". -/
def taxableMargin (apportioned : Cents) (r : Relocation) (p : Period) : Cents :=
  apportioned - relocationDeduction r p

/-- § 171.109(d): proof is filed "On the comptroller's request". -/
def mustFileProof (deducted : Cents) (requested : Bool) : Bool :=
  decide (0 < deducted) && requested

def move : Relocation :=
  { relocated := date 2013 9 1,
    costs := [
      { amount := 5_000_00 },
      { amount := 2_000_00, incurredToRelocate := false, federallyDeductible := true },
      { amount := 900_00, incurredToRelocate := false }] }

#guard relocationDeduction move .initial == 7_000_00
#guard relocationDeduction move .second == 0
#guard relocationDeduction { move with relocated := date 2013 8 31 } .initial == 0
#guard relocationDeduction { move with fromAnotherState := false } .initial == 0
-- Business here the day before the move bars the deduction; from the day of the move does not.
#guard !b1 { move with firstDidBusinessHere := some (date 2013 8 31) }
#guard b1 { move with firstDidBusinessHere := some (date 2013 9 1) }
#guard b2 { move with unitaryAffiliate := true }
#guard !b2 { move with unitaryAffiliate := true, otherMemberHereThatDay := true }
#guard taxableMargin 6_000_00 move .initial == 0
#guard taxableMargin 10_000_00 move .initial == 3_000_00
#guard mustFileProof 7_000_00 true && !mustFileProof 7_000_00 false

/-- **Only the initial-period report carries the deduction**: nothing is carried
to a later one. -/
theorem initial_only (r : Relocation) (p : Period) (h : p ≠ .initial) :
    relocationDeduction r p = 0 := by
  cases p <;> simp_all [relocationDeduction]

/-- **A relocation before September 1, 2013 gets nothing.** -/
theorem before_effective (r : Relocation) (p : Period) (h : r.relocated < effective) :
    relocationDeduction r p = 0 := by
  have hn : ¬ effective ≤ r.relocated := Nat.not_le.mpr h
  simp [relocationDeduction, qualifiesToDeduct, hn]

/-! ## Former § 171.109: surplus

The subsections H.B. 3 (79th Leg., 3rd C.S., 2006) struck. It "applies to reports
originally due on or after" January 1, 2008 (§§ 22(a), 26), so the former text
serves earlier reports. The session laws do not show when each part of it first
took effect: check that before applying it to a much older report. -/

namespace Former171109

def governs (reportOriginallyDue : Day) : Bool := decide (reportOriginallyDue < date 2008 1 1)

#guard governs (date 2007 12 31) && !governs (date 2008 1 1)

inductive Organization where
  | corporation | limitedLiabilityCompany
  deriving DecidableEq, Repr

/-- (a)(2): "the total assets of a corporation minus its total debts". -/
def a_2_netAssets (totalAssets totalDebts : Int) : Int := totalAssets - totalDebts

/-- (a)(1): net assets "minus its stated capital"; for a limited liability company,
"minus its members' contributions". `capital` is whichever applies. The
definition "does not apply to earned surplus". -/
def a_1_surplus (netAssets : Int) : Organization → (statedCapital membersContributions : Int) → Int
  | .corporation, stated, _ => netAssets - stated
  | .limitedLiabilityCompany, _, contributed => netAssets - contributed

#guard a_1_surplus (a_2_netAssets 900 300) .corporation 100 50 == 500
#guard a_1_surplus (a_2_netAssets 900 300) .limitedLiabilityCompany 100 50 == 550

/-- When an obligation must be performed or paid. -/
inductive Due where
  | withinAscertainablePeriod | onDemand | neither
  deriving DecidableEq, Repr

/-- (a)(3): "Debt" is "any legally enforceable obligation measured in a certain
amount of money which must be performed or paid within an ascertainable period of
time or on demand". -/
def a_3_debt (legallyEnforceable certainAmountOfMoney : Bool) (due : Due) : Bool :=
  legallyEnforceable && certainAmountOfMoney && due != .neither

#guard a_3_debt true true .onDemand && !a_3_debt true true .neither && !a_3_debt true false .onDemand

/-- (a-1): the obligation to return borrowed like-kind property is debt "if it is a
liability according to generally accepted accounting principles and if the return
must be made within an ascertainable period of time or on demand", at "the fair
market value measured on the last day on which the report is based". The result is
the amount of debt. -/
def a1_likeKindDebt (legallyEnforceable liabilityUnderGAAP : Bool) (due : Due)
    (valueOnLastDay : Cents) : Cents :=
  if legallyEnforceable && liabilityUnderGAAP && due != .neither then valueOnLastDay else 0

#guard a1_likeKindDebt true true .onDemand 700 == 700
#guard a1_likeKindDebt true false .onDemand 700 == 0

inductive Practice where
  | generallyAccepted | comptrollerRule | federalIncomeTax
  deriving DecidableEq, Repr

/-- (b): GAAP, "Except as otherwise provided"; where those principles "are
unsettled or do not specify", the comptroller "by rule may" specify the practice.
`none`: neither has. The (c) method is tested by `c_mayUseReturnMethod`.

`elected171_113`: a close or S corporation that former § 171.113 reaches has
elected to compute by "the method the corporation uses to report its federal
income tax instead of as provided by Sections 171.109(b) and (g)". -/
def b_practice (elected171_113 gaapSettledAndSpecific ruleAdopted : Bool) : Option Practice :=
  if elected171_113 then some .federalIncomeTax
  else if gaapSettledAndSpecific then some .generallyAccepted
  else if ruleAdopted then some .comptrollerRule
  else none

#guard b_practice false true true == some .generallyAccepted
#guard b_practice false false true == some .comptrollerRule && b_practice false false false == none
#guard b_practice true true true == some .federalIncomeTax

/-- (c): one "whose taxable capital is less than $1 million may report its surplus
according to the method used" in its most recent federal income tax return
"originally due on or before the date on which the corporation's franchise tax
report is originally due". -/
def c_mayUseReturnMethod (taxableCapital : Cents) (returnDue reportDue : Day) : Bool :=
  decide (taxableCapital < 1_000_000_00) && decide (returnDue ≤ reportDue)

#guard c_mayUseReturnMethod 999_999_99 (date 2007 3 15) (date 2007 5 15)
#guard !c_mayUseReturnMethod 1_000_000_00 (date 2007 3 15) (date 2007 5 15)
#guard !c_mayUseReturnMethod 5_00 (date 2007 9 15) (date 2007 5 15)

/-- (d): surplus is reported "based solely on its own financial condition";
"Consolidated reporting of surplus is prohibited". -/
def d_allowed (consolidated : Bool) : Bool := !consolidated

#guard d_allowed false && !d_allowed true

/-- (e): "Unless" an election under § 171.111 applies, no change of accounting
method "more often than once every four years without the written consent of the
comptroller". A tax reduction alone does not justify a change.

**A choice:** a second change is free from the fourth anniversary of the last
(`CaseLaw.fourYears`). -/
def e_mayChange (election171_111 writtenConsent : Bool) (lastChange : Option Day) (x : Day) : Bool :=
  election171_111 || writtenConsent || lastChange.all fun l => decide (plusYears l 4 ≤ x)

#guard e_mayChange false false (some (date 2000 1 1)) (date 2004 1 1)
#guard !e_mayChange false false (some (date 2000 1 1)) (date 2003 12 31)
#guard e_mayChange false true (some (date 2000 1 1)) (date 2001 1 1)

/-- (f): the day as of which the declaring corporation excludes a dividend, and the
receiving one includes it: "the earlier of" the declaration, "if the dividends are
actually paid within one year after the declaration date", and actual payment.
`none`: not yet paid, and neither paragraph gives a day. -/
def f_dividendDate (declared : Day) (paid : Option Day) : Option Day :=
  paid.map fun p => if p ≤ plusYears declared 1 then declared else p

#guard f_dividendDate (date 2005 3 1) (some (date 2006 3 1)) == some (date 2005 3 1)
#guard f_dividendDate (date 2005 3 1) (some (date 2006 3 2)) == some (date 2006 3 2)
#guard f_dividendDate (date 2005 3 1) none == none

inductive OilGasMethod where
  | successfulEfforts | fullCost | another
  deriving DecidableEq, Repr

/-- (g): one reporting "according to generally accepted accounting principles"
reports oil and gas activities by "the successful efforts or the full cost
method". The § 171.113(b) election displaces (g) too. -/
def g_allowed (elected171_113 reportsByGAAP : Bool) (m : OilGasMethod) : Bool :=
  elected171_113 || !reportsByGAAP || m != .another

#guard g_allowed false true .fullCost && !g_allowed false true .another
#guard g_allowed false false .another && g_allowed true true .another

inductive Investee where
  | subsidiaryCorporation | partnershipOrJointVenture | other
  deriving DecidableEq, Repr

inductive InvestmentMethod where
  | cost | equity
  deriving DecidableEq, Repr

/-- (h): "the cost method" for "subsidiary corporations or other investees";
(n): "the equity method" for "a partnership or joint venture".

**A choice:** (n), the narrower, governs a partnership though it is also an
investee (`CaseLaw.partnershipInvestee`). -/
def h_n_method : Investee → InvestmentMethod
  | .partnershipOrJointVenture => .equity
  | .subsidiaryCorporation | .other => .cost

#guard h_n_method .subsidiaryCorporation == .cost && h_n_method .partnershipOrJointVenture == .equity

/-- (h), last sentence: retained earnings the investee had before it was acquired
"may not be excluded from the cost" and "must be included" in surplus. The result
is the cost carried. -/
def h_cost (pricePaid _preAcquisitionRetainedEarnings : Cents) : Cents := pricePaid

#guard h_cost 900 400 == 900

/-- What a corporation might seek to keep out of surplus. -/
inductive Account where
  /-- (i)(1): "a reserve or allowance for uncollectable accounts". -/
  | uncollectibleAccounts
  /-- (i)(2): "a contra-asset account for depletion, depreciation, or
  amortization". -/
  | depletionDepreciationAmortization
  /-- (a)(1): "unrealized, estimated, or contingent losses or obligations". -/
  | contingentLoss
  /-- (a)(1): "any writedown of assets other than those listed in Subsection (i)". -/
  | otherWritedown
  /-- (j)(1): "compensation and other benefits provided to employees". -/
  | employeeBenefit (wages debtAtPeriodEnd : Bool)
  /-- (j)(2): "deferred investment tax credits". -/
  | deferredInvestmentTaxCredit
  deriving DecidableEq, Repr

/-- (i): "may also be excluded from surplus, to the extent" in conformance with
GAAP "or the appropriate federal income tax method". -/
def i_mayExclude (conforms : Bool) : Account → Bool
  | .uncollectibleAccounts | .depletionDepreciationAmortization => conforms
  | _ => false

/-- (a)(1) and (j): what stays in surplus by name. -/
def j_mayNotExclude : Account → Bool
  | .contingentLoss | .otherWritedown | .deferredInvestmentTaxCredit => true
  | .employeeBenefit wages debt => !wages && !debt
  | .uncollectibleAccounts | .depletionDepreciationAmortization => false

#guard i_mayExclude true .uncollectibleAccounts && !i_mayExclude false .uncollectibleAccounts
#guard j_mayNotExclude (.employeeBenefit false false) && !j_mayNotExclude (.employeeBenefit false true)
#guard !j_mayNotExclude (.employeeBenefit true false) && j_mayNotExclude .contingentLoss

/-- **Nothing (i) lets out is something (j) keeps in.** -/
theorem i_j_disjoint (conforms : Bool) (x : Account) (h : i_mayExclude conforms x = true) :
    j_mayNotExclude x = false := by
  cases x <;> simp_all [i_mayExclude, j_mayNotExclude]

/-- (k): "double entry bookkeeping" for "all transactions that affect the
computation of that tax". -/
def k_complies (doubleEntryForAll : Bool) : Bool := doubleEntryForAll

#guard k_complies true && !k_complies false

inductive Inventory where
  | firstInFirstOut | lastInFirstOut | another
  deriving DecidableEq, Repr

/-- (l): these two "are acceptable methods for computing surplus". `false` means
(l) does not say, not that the method is barred. -/
def l_namedAcceptable (m : Inventory) : Bool := m != .another

#guard l_namedAcceptable .firstInFirstOut && l_namedAcceptable .lastInFirstOut

/-- (m): no "push-down method of accounting". -/
def m_allowed (pushDown : Bool) : Bool := !pushDown

#guard m_allowed false && !m_allowed true

end Former171109

/-! ## § 151.0101: taxable services -/

/-- A vessel, with what § 151.0101(a)(5)(B) and § 160.001 ask. -/
structure Vessel where
  /-- § 160.001(2): a "Boat" is "not more than 115 feet in length"
  (`Version.boatLimitInches` for the earlier limit). -/
  lengthInches : Nat
  /-- § 160.001(9)(A): "a canoe, kayak, rowboat, raft, punt, or other vessel
  designed to be propelled by paddle, oar, or pole". -/
  paddledOarOrPole : Bool := false
  /-- (a)(5)(B)(ii): "a sports fishing boat". -/
  sportsFishing : Bool := false
  /-- (a)(5)(B)(iii): "used for pleasure". -/
  pleasure : Bool := false
  deriving DecidableEq, Repr

/-- The three states of the law under (a), by the day the liability accrued.
(a) itself read the same from September 1, 2001 until S.B. 1405; on September 1,
2019 the definition of "boat" that (a)(5)(B)(i) takes from § 160.001 changed. -/
inductive Version where
  | from2001 | from2019 | from2025
  deriving DecidableEq, Repr

def Version.since : Version → Day
  | .from2001 => date 2001 9 1
  | .from2019 => date 2019 9 1
  | .from2025 => date 2025 7 1

/-- H.B. 4032 (2019), § 11, and S.B. 1405 (2025), § 11: neither change affects
"tax liability accruing before the effective date", so the law is chosen by the
day the liability accrued. Earlier texts are not modelled (`none`). -/
def versionOn (accrued : Day) : Option Version :=
  inForceOn Version.since [.from2001, .from2019, .from2025] accrued

#guard versionOn (date 2019 8 31) == some .from2001
#guard versionOn (date 2019 9 1) == some .from2019
#guard versionOn (date 2025 6 30) == some .from2019
#guard versionOn (date 2025 7 1) == some .from2025
#guard versionOn (date 2001 8 31) == none

/-- § 160.001(2), "Boat": "not more than 115 feet in length". Before September 1,
2019 it had "the meaning assigned by Section 31.003, Parks and Wildlife Code":
"not more than 65 feet in length". -/
def Version.boatLimitInches : Version → Nat
  | .from2001 => 65 * 12
  | .from2019 | .from2025 => 115 * 12

/-- § 160.001(9)(A). An outboard motor, (9)(B), is `Item.outboardMotor`. -/
def Vessel.taxableBoat (law : Version) (v : Vessel) : Bool :=
  decide (v.lengthInches ≤ law.boatLimitInches) && !v.paddledOarOrPole

/-- The tangible personal property worked on. -/
inductive Item where
  | aircraft
  | vessel (v : Vessel)
  | outboardMotor
  | motorVehicle
  /-- `soldByPerformer`: the program was sold by the person now doing the work. -/
  | computerProgram (soldByPerformer : Bool)
  | otherTangible
  deriving DecidableEq, Repr

inductive Work where
  | repair | remodeling | maintenance | restoration
  /-- Anything else, such as creating something new. -/
  | otherWork
  deriving DecidableEq, Repr

/-- (a)(5), before its exceptions: "the repair, remodeling, maintenance, and
restoration of tangible personal property". -/
def Work.listed (w : Work) : Bool := w != .otherWork

/-- (a)(5)(A)–(D): the exceptions. (C) names "repair, maintenance, and
restoration" of a motor vehicle, not remodeling. (D) names "repair, maintenance,
creation, and restoration" of a program, "including its development and
modification". **A choice:** remodeling a program is its modification
(`CaseLaw.softwareRemodeling`). -/
def excepted (law : Version) (w : Work) : Item → Bool
  | .aircraft => true
  | .vessel v => !(v.taxableBoat law || v.sportsFishing || v.pleasure)
  | .outboardMotor => false
  | .motorVehicle => w != .remodeling
  | .computerProgram soldByPerformer => !soldByPerformer
  | .otherTangible => false

/-- § 151.0101(a)(5). -/
def a5 (law : Version) (w : Work) (i : Item) : Bool := w.listed && !excepted law w i

/-- The services (a) names whose content is another section's definition or a
finding. The number is the paragraph of (a). -/
inductive Named where
  /-- (1) -/
  | amusement
  /-- (2) -/
  | cableTelevision
  /-- (3) -/
  | personal
  /-- (4) -/
  | motorVehicleParkingAndStorage
  /-- (6) -/
  | telecommunications
  /-- (7) -/
  | creditReporting
  /-- (8) -/
  | debtCollection
  /-- (9) -/
  | insurance
  /-- (10) -/
  | information
  /-- (11) -/
  | realProperty
  /-- (12) -/
  | dataProcessing
  /-- (13) -/
  | realPropertyRepairAndRemodeling
  /-- (14) -/
  | security
  /-- (15) -/
  | telephoneAnswering
  deriving DecidableEq, Repr

/-- What was sold. -/
inductive Supplied where
  /-- A service that meets one of those definitions. -/
  | service (s : Named)
  /-- (a)(5) -/
  | work (w : Work) (i : Item)
  /-- (a)(16): by "a transmission and distribution utility", "transmission or
  delivery of service directly to an electricity end-use customer whose
  consumption of electricity is subject to taxation under this chapter". -/
  | delivery (byTransmissionUtility directlyToEndUser consumptionTaxed : Bool)
  /-- "Internet access service", § 151.00394. -/
  | internetAccess
  /-- Something (a) does not name. -/
  | unlisted
  deriving DecidableEq, Repr

/-- § 151.0101(a), in the version `v`. -/
def taxableService (v : Version) : Supplied → Bool
  | .service _ => true
  | .work w i => a5 v w i
  | .delivery utility direct taxed => utility && direct && taxed
  | .internetAccess => v == .from2001
  | .unlisted => false

/-- § 151.00394(b): a service listed in § 151.0101(a) is part of "Internet access
service" only if it "is provided in conjunction with and is merely incidental to"
it. The result is what the listed service is then treated as. -/
def bundled (s : Named) (inConjunction merelyIncidental : Bool) : Supplied :=
  if inConjunction && merelyIncidental then .internetAccess else .service s

/-- § 151.0101(b): who has "exclusive jurisdiction to interpret Subsection (a)". -/
inductive Body where
  | comptroller | otherAgency | localTaxingUnit
  deriving DecidableEq, Repr

/-- (b). This says nothing about a court reviewing the comptroller's reading in a
tax suit (`CaseLaw.courtReview`). -/
def mayInterpretList (x : Body) : Bool := x == .comptroller

#guard mayInterpretList .comptroller && !mayInterpretList .localTaxingUnit

/-- A canoe used for pleasure is no "taxable boat", yet its repair is taxable; a
150-foot freighter's is not. -/
example :
    a5 .from2025 .repair (.vessel { lengthInches := 192, paddledOarOrPole := true, pleasure := true })
      = true ∧
    a5 .from2025 .repair (.vessel { lengthInches := 1800 }) = false ∧
    a5 .from2025 .repair (.vessel { lengthInches := 1380 }) = true ∧
    a5 .from2025 .repair (.vessel { lengthInches := 1381 }) = false := by decide

-- A 100-foot work vessel was no boat before September 1, 2019 (65 feet, to the inch).
#guard !taxableService .from2001 (.work .repair (.vessel { lengthInches := 1200 }))
#guard taxableService .from2019 (.work .repair (.vessel { lengthInches := 1200 }))
#guard a5 .from2001 .repair (.vessel { lengthInches := 780 }) &&
  !a5 .from2001 .repair (.vessel { lengthInches := 781 })
#guard a5 .from2001 .repair (.vessel { lengthInches := 1200, pleasure := true })

#guard !a5 .from2025 .repair .aircraft && !a5 .from2025 .repair .motorVehicle &&
  !a5 .from2025 .maintenance .motorVehicle
#guard a5 .from2025 .repair (.computerProgram true) &&
  !a5 .from2025 .repair (.computerProgram false)
#guard !a5 .from2025 .otherWork .otherTangible && a5 .from2025 .restoration .otherTangible
#guard taxableService .from2025 (.service .dataProcessing)
#guard taxableService .from2025 (.delivery true true true) &&
  !taxableService .from2025 (.delivery true true false)
#guard !taxableService .from2025 (bundled .dataProcessing true true)
#guard taxableService .from2025 (bundled .dataProcessing true false)

/-- **Remodeling a motor vehicle is a taxable service**: exception (C) does not
name it. -/
theorem vehicle_remodeling (v : Version) :
    taxableService v (.work .remodeling .motorVehicle) = true := by cases v <;> decide

/-- **The 2025 amendment changes the answer only for Internet access.** -/
theorem versions_agree (x : Supplied) (h : x ≠ .internetAccess) :
    taxableService .from2019 x = taxableService .from2025 x := by
  cases x <;> first | rfl | exact absurd rfl h

/-- **The longer boat of 2019 only adds to what is taxable**: vessel work taxable
before it stays taxable. -/
theorem longer_boat_adds (w : Work) (v : Vessel)
    (h : taxableService .from2001 (.work w (.vessel v)) = true) :
    taxableService .from2019 (.work w (.vessel v)) = true := by
  have hb : v.taxableBoat .from2001 = true → v.taxableBoat .from2019 = true := by
    intro h
    simp only [Vessel.taxableBoat, Bool.and_eq_true] at h ⊢
    have hl : v.lengthInches ≤ Version.boatLimitInches .from2001 := of_decide_eq_true h.1
    have hw : Version.boatLimitInches .from2001 ≤ Version.boatLimitInches .from2019 := by decide
    exact ⟨decide_eq_true (Nat.le_trans hl hw), h.2⟩
  revert h
  simp only [taxableService, a5, excepted]
  cases h₁ : v.taxableBoat .from2001 <;> cases h₂ : v.taxableBoat .from2019 <;> simp_all

/-! ## § 141.001: the Multistate Tax Compact -/

namespace Compact

/-! ### Article II: definitions -/

/-- Where a taxpayer may be. -/
inductive Jurisdiction where
  | usState | districtOfColumbia | puertoRico | territoryOrPossession
  | foreignCountry | foreignSubdivision
  deriving DecidableEq, Repr

/-- Art. II ¶ 1: "State" does not reach a foreign country. -/
def stateII : Jurisdiction → Bool
  | .usState | .districtOfColumbia | .puertoRico | .territoryOrPossession => true
  | .foreignCountry | .foreignSubdivision => false

/-- Art. IV ¶ 1(h): for apportionment, "State" includes "any foreign country or
political subdivision thereof". -/
def stateIV (_ : Jurisdiction) : Bool := true

/-- **The Compact's two meanings of "State" part on a foreign country.** -/
theorem state_meanings_differ :
    stateII .foreignCountry = false ∧ stateIV .foreignCountry = true := ⟨rfl, rfl⟩

inductive Person where
  | corporation | partnership | firm | association | governmentalUnitOrAgency | other
  deriving DecidableEq, Repr

/-- Art. II ¶ 3: "Taxpayer". **A choice:** "acting as a business entity in more
than one state" qualifies every item of the list, not only "person"
(`CaseLaw.taxpayerQualifier`). -/
def isTaxpayer (_ : Person) (statesActingIn : Nat) : Bool := decide (1 < statesActingIn)

/-- What Art. II ¶ 4–8 ask about a tax. -/
structure Levy where
  /-- ¶ 4: "imposed on or measured by net income". -/
  onNetIncome : Bool := false
  /-- ¶ 4: on gross income less expenses, "one or more forms of which ... are not
  specifically and directly related to particular transactions". -/
  grossLessIndirectExpenses : Bool := false
  /-- ¶ 5: "measured in any way by the capital of a corporation considered in its
  entirety". -/
  byCorporateCapital : Bool := false
  /-- ¶ 6: "imposed on or measured by the gross volume of business". -/
  byGrossVolume : Bool := false
  /-- ¶ 6: a deduction is allowed "which would constitute the tax an income tax". -/
  incomeTaxDeduction : Bool := false
  /-- ¶ 7: on "the transfer for a consideration of ownership, possession or custody
  of tangible personal property or the rendering of services". -/
  onTransferOrServices : Bool := false
  /-- ¶ 7: "measured by the price". -/
  byPrice : Bool := false
  /-- ¶ 7: "required by state or local law to be separately stated". -/
  mustBeStated : Bool := false
  /-- ¶ 7: "customarily separately stated from the sales price". -/
  customarilyStated : Bool := false
  /-- ¶ 7: "imposed exclusively on the sale of a specifically identified commodity
  or article or class". -/
  onlySpecificCommodity : Bool := false
  /-- ¶ 8: "nonrecurring". -/
  nonrecurring : Bool := false
  /-- ¶ 8(a): on the use or enjoyment of tangible personal property. -/
  onUseOfProperty : Bool := false
  /-- ¶ 8(b): "complementary to a sales tax". -/
  complementsSalesTax : Bool := false
  /-- ¶ 9: "any other tax which has a multistate impact". -/
  multistateImpact : Bool := false
  deriving DecidableEq, Repr

def incomeTax (t : Levy) : Bool := t.onNetIncome || t.grossLessIndirectExpenses
def capitalStockTax (t : Levy) : Bool := t.byCorporateCapital
def salesTax (t : Levy) : Bool :=
  t.onTransferOrServices && t.byPrice && (t.mustBeStated || t.customarilyStated) &&
    !t.onlySpecificCommodity
def grossReceiptsTax (t : Levy) : Bool :=
  !salesTax t && t.byGrossVolume && !t.incomeTaxDeduction
def useTax (t : Levy) : Bool :=
  t.nonrecurring && !salesTax t && t.onUseOfProperty && t.complementsSalesTax
def tax (t : Levy) : Bool :=
  incomeTax t || capitalStockTax t || grossReceiptsTax t || salesTax t || useTax t ||
    t.multistateImpact

/-- ¶ 9: Article V reaches only sales and use taxes; Article III, income taxes
(`articleIIICovers`). -/
def articleVCovers (t : Levy) : Bool := salesTax t || useTax t

/-- **No sales tax is a gross receipts tax or a use tax.** -/
theorem sales_tax_apart (t : Levy) (h : salesTax t = true) :
    grossReceiptsTax t = false ∧ useTax t = false := by
  simp [grossReceiptsTax, useTax, h]

#guard salesTax { onTransferOrServices := true, byPrice := true, customarilyStated := true }
#guard !salesTax {
  onTransferOrServices := true, byPrice := true, mustBeStated := true,
  onlySpecificCommodity := true }

/-! ### Article III: elements of income tax laws -/

structure Electing where
  /-- ¶ 1: "subject to an income tax". -/
  subjectToIncomeTax : Bool
  /-- ¶ 1: income apportionable "pursuant to the laws of a party state". -/
  apportionableUnderPartyState : Bool := false
  /-- ¶ 1: "the laws of subdivisions in two or more party states": how many. -/
  partyStatesWithApportioningSubdivisions : Nat := 0
  deriving DecidableEq, Repr

/-- Art. III ¶ 1: who "may elect" between state law and Article IV. -/
def mayElect (t : Electing) : Bool :=
  t.subjectToIncomeTax &&
    (t.apportionableUnderPartyState || decide (2 ≤ t.partyStatesWithApportioningSubdivisions))

inductive Method where
  | stateLaw | articleIV
  deriving DecidableEq, Repr

/-- The Texas franchise tax: § 171.106(a) apportions by gross receipts "Except as
provided by this section", and that precludes the Compact's formula. This is
`formulaAllowed` of `PossessoryInterestsRefundsAndApportionment`, whose
`CaseLaw.compactElection_ruling` quotes *Graphic Packaging Corp. v. Hegar*,
538 S.W.3d 89, 99 (Tex. 2017). -/
def franchiseMethod (m : Method) : Bool :=
  PossessoryInterestsRefundsAndApportionment.formulaAllowed
    (match m with
     | .stateLaw => .grossReceipts
     | .articleIV => .compactThreeFactor)

#guard franchiseMethod .stateLaw && !franchiseMethod .articleIV

/-- Art. III ¶ 1, last sentence: "In no instance wherein Article IV is employed
for all subdivisions of a state" may their sum be "greater than" what the state
itself could be assigned. Where Article IV is not used for all of them, the
sentence sets no cap. -/
def subdivisionSumAllowed (articleIVForAll : Bool) (toSubdivisions : List Nat)
    (toState : Cents) : Bool :=
  !articleIVForAll || decide (toSubdivisions.sum ≤ toState)

/-- Art. III ¶ 2, the figure the Commission may adjust. -/
def shortFormFigure : Cents := 100_000_00

structure SmallSeller where
  requiredToFile : Bool
  /-- "only activities within the taxing jurisdiction consist of sales". -/
  onlySales : Bool
  ownsOrRentsPropertyThere : Bool
  grossSales : Cents
  deriving DecidableEq, Repr

/-- Art. III ¶ 2: a party state or subdivision with an income tax "shall provide by
law" this election, for sales "not in excess of" the figure. It may also offer
the election to others. -/
def shortForm (s : SmallSeller) (figure : Cents := shortFormFigure) : Bool :=
  s.requiredToFile && s.onlySales && !s.ownsOrRentsPropertyThere && decide (s.grossSales ≤ figure)

/-- Art. III ¶ 2: "not more than once in five years" the Commission may adjust the
figure. **A choice:** again from the fifth anniversary of the last adjustment
(`CaseLaw.fiveYears`). -/
def mayAdjustFigure (last : Option Day) (x : Day) : Bool :=
  last.all fun l => decide (plusYears l 5 ≤ x)

/-- Art. III ¶ 3: the article concerns only income taxes. -/
def articleIIICovers (t : Levy) : Bool := incomeTax t

#guard mayElect { subjectToIncomeTax := true, apportionableUnderPartyState := true }
#guard !mayElect { subjectToIncomeTax := true, partyStatesWithApportioningSubdivisions := 1 }
#guard !mayElect { subjectToIncomeTax := false, apportionableUnderPartyState := true }
#guard subdivisionSumAllowed true [40, 60] 100 && !subdivisionSumAllowed true [41, 60] 100
#guard subdivisionSumAllowed false [41, 60] 100
#guard shortForm {
  requiredToFile := true, onlySales := true, ownsOrRentsPropertyThere := false,
  grossSales := 100_000_00 }
#guard !shortForm {
  requiredToFile := true, onlySales := true, ownsOrRentsPropertyThere := false,
  grossSales := 100_000_01 }
#guard mayAdjustFigure (some (date 2020 1 1)) (date 2025 1 1)
#guard !mayAdjustFigure (some (date 2020 1 1)) (date 2024 12 31)

/-! ### Article IV ¶ 1–3: definitions and who apportions -/

structure IncomeItem where
  /-- (a): from "transactions and activity in the regular course" of the business. -/
  regularCourse : Bool := false
  /-- (a): from tangible or intangible property. -/
  fromProperty : Bool := false
  acquisitionIntegral : Bool := false
  managementIntegral : Bool := false
  dispositionIntegral : Bool := false
  deriving DecidableEq, Repr

/-- ¶ 1(a): "Business income": the regular course, or property whose "acquisition,
management, and disposition" are integral. -/
def businessIncome (i : IncomeItem) : Bool :=
  i.regularCourse || (i.fromProperty && i.acquisitionIntegral && i.managementIntegral &&
    i.dispositionIntegral)

/-- ¶ 1(e): "all income other than business income". -/
def nonbusinessIncome (i : IncomeItem) : Bool := !businessIncome i

/-- ¶ 1(c): what "Compensation" is. -/
inductive Payment where
  | wagesOrSalary | commission | otherPayForPersonalServices | notForPersonalServices
  deriving DecidableEq, Repr

def compensation (p : Payment) : Bool := p != .notForPersonalServices

/-- ¶ 1(d): "Financial organization". -/
inductive Institution where
  | bank | trustCompany | savingsBank | industrialBank | landBank | safeDeposit | privateBanker
  | savingsAndLoan | creditUnion | cooperativeBank | smallLoan | salesFinance | investment
  | insurance | other
  deriving DecidableEq, Repr

def financialOrganization (i : Institution) : Bool := i != .other

/-- ¶ 1(f)(1): what a public utility transmits, carries or furnishes. -/
inductive UtilityActivity where
  | communications
  /-- "transportation of goods or persons, except by pipe line" -/
  | transportation (byPipeline : Bool)
  | electricityWaterOrSteam
  | other
  deriving DecidableEq, Repr

/-- ¶ 1(f): both (1) and (2), "rates ... established or approved" by a government. -/
def publicUtility (x : UtilityActivity) (ratesRegulated : Bool) : Bool :=
  (match x with
    | .communications | .electricityWaterOrSteam => true
    | .transportation pipe => !pipe
    | .other => false) && ratesRegulated

#guard !publicUtility (.transportation true) true && publicUtility .communications true
#guard !publicUtility .communications false

/-- ¶ 1(g): "Sales" are the gross receipts "not allocated". -/
def salesReceipts (gross allocated : Cents) : Cents := gross - allocated

inductive Activity where
  | financialOrganization | publicUtility | purelyPersonalServicesByIndividual | other
  deriving DecidableEq, Repr

/-- ¶ 2: "shall allocate and apportion": income taxable both within and without the
state, "other than" the three activities. -/
def mustApportion (taxableWithinAndWithout : Bool) (x : Activity) : Bool :=
  taxableWithinAndWithout && x == .other

/-- ¶ 2, second sentence: a public utility earning "the greater percentage" from
activities subject to the article "may elect" to apportion its entire net income.
**A choice:** greater than what it earns as a utility
(`CaseLaw.greaterPercentage`). -/
def utilityMayElect (fromArticle fromUtility : Cents) : Bool :=
  decide (0 < fromUtility) && decide (fromUtility < fromArticle)

structure OtherState where
  netIncomeTax : Bool := false
  franchiseTaxByNetIncome : Bool := false
  franchiseTaxForDoingBusiness : Bool := false
  corporateStockTax : Bool := false
  /-- (2): "jurisdiction to subject the taxpayer to a net income tax", used or not. -/
  jurisdictionForIncomeTax : Bool := false
  deriving DecidableEq, Repr

/-- ¶ 3: is the taxpayer "taxable in another state"? -/
def taxableIn (s : OtherState) : Bool :=
  s.netIncomeTax || s.franchiseTaxByNetIncome || s.franchiseTaxForDoingBusiness ||
    s.corporateStockTax || s.jurisdictionForIncomeTax

#guard taxableIn { jurisdictionForIncomeTax := true } && !taxableIn {}

/-! ### Article IV ¶ 4–8: allocation of nonbusiness income -/

/-- A part of an item: `num` of `den`. -/
structure Frac where
  num : Nat
  den : Nat
  deriving DecidableEq, Repr

def Frac.all : Frac := ⟨1, 1⟩
def Frac.none : Frac := ⟨0, 1⟩
def Frac.ofBool (b : Bool) : Frac := if b then .all else .none
def Frac.of (x : Cents) (f : Frac) : Cents := x * f.num / f.den

/-- Where a patent or copyright royalty's use is, ¶ 8(b)–(c): units of production
or publication. -/
structure Utilization where
  /-- The basis of receipts permits allocation and the accounts show where used. -/
  statesShown : Bool := true
  here : Nat := 0
  /-- In states "in which the taxpayer is not taxable". -/
  whereNotTaxable : Nat := 0
  everywhere : Nat := 0
  deriving DecidableEq, Repr

inductive Nonbusiness where
  /-- ¶ 5(a) -/
  | rentRealProperty (locatedHere : Bool)
  /-- ¶ 5(b)–(c): days of location here and everywhere during rental periods;
  `known` is "unknown or unascertainable" denied. -/
  | rentTangible (daysHere daysEverywhere : Nat) (known hereAtPossession : Bool)
      (domicileHere organizedWhereUsed taxableWhereUsed : Bool)
  /-- ¶ 6(a) -/
  | gainRealProperty (locatedHere : Bool)
  /-- ¶ 6(b) -/
  | gainTangible (situsHere domicileHere taxableWhereSitus : Bool)
  /-- ¶ 6(c) -/
  | gainIntangible (domicileHere : Bool)
  /-- ¶ 7 -/
  | interestOrDividends (domicileHere : Bool)
  /-- ¶ 8: a patent or a copyright royalty. -/
  | royalty (use : Utilization) (domicileHere : Bool)
  deriving DecidableEq, Repr

/-- ¶ 4–8: the part of a nonbusiness item allocable to this state. -/
def allocated : Nonbusiness → Frac
  | .rentRealProperty here => .ofBool here
  | .rentTangible dh de known hereAtPossession domicile organized taxable =>
    if domicile && !(organized || taxable) then .all
    else if known then ⟨dh, de⟩ else .ofBool hereAtPossession
  | .gainRealProperty here => .ofBool here
  | .gainTangible situs domicile taxable => .ofBool (situs || (domicile && !taxable))
  | .gainIntangible domicile => .ofBool domicile
  | .interestOrDividends domicile => .ofBool domicile
  | .royalty u domicile =>
    if u.statesShown then ⟨u.here + (if domicile then u.whereNotTaxable else 0), u.everywhere⟩
    else .ofBool domicile

#guard (allocated (.rentTangible 73 365 true false false false false)).of 1_000_00 == 200_00
#guard allocated (.rentTangible 73 365 true false true false false) == .all
#guard allocated (.rentTangible 73 365 true false true false true) == ⟨73, 365⟩
#guard allocated (.rentTangible 0 0 false true false false false) == .all
#guard allocated (.gainTangible false true false) == .all
#guard allocated (.gainTangible false true true) == .none
#guard (allocated (.royalty { here := 2, whereNotTaxable := 3, everywhere := 10 } true)).of 100 == 50
#guard (allocated (.royalty { here := 2, whereNotTaxable := 3, everywhere := 10 } false)).of 100 == 20

/-! ### Article IV ¶ 9–18: apportionment of business income -/

/-- A factor; **a choice:** one with a zero denominator is 0, and the divisor
stays three (`CaseLaw.emptyFactor`). -/
def factor (here everywhere : Cents) : Frac :=
  if everywhere = 0 then .none else ⟨here, everywhere⟩

/-- ¶ 9: property plus payroll plus sales, over three. -/
def apportionment (property payroll sales : Frac) : Frac :=
  ⟨property.num * payroll.den * sales.den + payroll.num * property.den * sales.den +
      sales.num * property.den * payroll.den,
    3 * (property.den * payroll.den * sales.den)⟩

#guard (apportionment (factor 30 100) (factor 60 100) (factor 90 100)).of 1_000_00 == 600_00
#guard (apportionment (factor 0 0) (factor 0 0) (factor 5 5)).of 900 == 300

/-- ¶ 11: rented property is "eight times the net annual rental rate": rent paid
less subrentals received. **A choice:** not below zero (`CaseLaw.negativeRent`). -/
def rentedValue (annualRent subrentals : Cents) : Cents := 8 * (annualRent - subrentals)

/-- ¶ 11: owned property is at original cost; rented at ¶ 11's multiple. -/
inductive Holding where
  | owned (originalCost : Cents)
  | rented (annualRent subrentals : Cents)
  deriving DecidableEq, Repr

def Holding.value : Holding → Cents
  | .owned cost => cost
  | .rented rent sub => rentedValue rent sub

#guard (Holding.rented 12_000_00 2_000_00).value == 80_000_00

/-- ¶ 12: the average of the beginning and ending values, or of monthly values if
the administrator requires it and it is "reasonably required". -/
def averageValue (beginning ending : Cents) (monthly : List Nat)
    (administratorRequires reasonablyRequired : Bool) : Cents :=
  if administratorRequires && reasonablyRequired && !monthly.isEmpty then
    monthly.sum / monthly.length
  else (beginning + ending) / 2

-- The monthly mean here is 250, the beginning-and-ending mean 200.
#guard averageValue 100 300 [100, 100, 100, 700] false true == 200
#guard averageValue 100 300 [100, 100, 100, 700] true false == 200
#guard averageValue 100 300 [100, 100, 100, 700] true true == 250
#guard averageValue 100 300 [100, 100, 100] true true == 100

/-- What ¶ 14 asks about one individual. States are named by any label. -/
structure Service where
  /-- The states in which the service is performed. -/
  performedIn : List String
  /-- (b): what is done outside this state "is incidental to" what is done in it. -/
  outsideIncidental : Bool := false
  baseOfOperations : Option String := none
  directedFrom : String
  residence : String
  deriving DecidableEq, Repr

/-- ¶ 14: "Compensation is paid in this state if" (a), (b) or (c). **A choice:** in
(c)(2), as in (c)(1), the place of direction matters only if there is no base of
operations (`CaseLaw.operativePlace`). -/
def paidHere (here : String) (s : Service) : Bool :=
  let within := s.performedIn.contains here
  let without := s.performedIn.any (· != here)
  let place := s.baseOfOperations.getD s.directedFrom
  (within && !without) ||
  (within && without && s.outsideIncidental) ||
  (within && (place == here || (!s.performedIn.contains place && s.residence == here)))

#guard paidHere "TX" { performedIn := ["TX"], directedFrom := "NY", residence := "OK" }
#guard paidHere "TX" { performedIn := ["TX", "OK"], directedFrom := "TX", residence := "OK" }
#guard paidHere "TX" { performedIn := ["TX", "OK"], directedFrom := "NY", residence := "TX" }
#guard !paidHere "TX" { performedIn := ["TX", "OK"], directedFrom := "OK", residence := "TX" }
#guard !paidHere "TX" { performedIn := ["OK"], directedFrom := "TX", residence := "TX" }

/-- ¶ 13, ¶ 15: the payroll and sales factors are `factor` of the in-state amount
over the amount "everywhere"; ¶ 10 the same of average property values. -/
example : factor 25 100 = ⟨25, 100⟩ := by decide

structure TangibleSale where
  /-- (a): "delivered or shipped to a purchaser ... within this state", whatever
  the f.o.b. point. -/
  deliveredHere : Bool
  /-- (b): "shipped from an office, store, warehouse, factory, or other place of
  storage in this state". -/
  shippedFromHere : Bool
  toUnitedStates : Bool := false
  taxableInPurchasersState : Bool := true
  deriving DecidableEq, Repr

/-- ¶ 16. A sale to the United States is never here under (a). -/
def tangibleSaleHere (s : TangibleSale) : Bool :=
  (s.deliveredHere && !s.toUnitedStates) ||
  (s.shippedFromHere && (s.toUnitedStates || !s.taxableInPurchasersState))

#guard tangibleSaleHere { deliveredHere := true, shippedFromHere := false }
#guard !tangibleSaleHere { deliveredHere := true, shippedFromHere := false, toUnitedStates := true }
#guard tangibleSaleHere {
  deliveredHere := false, shippedFromHere := true, taxableInPurchasersState := false }
#guard !tangibleSaleHere { deliveredHere := false, shippedFromHere := true }

/-- ¶ 17: costs of performing the income-producing activity, here and in each
other state. **A choice:** (a) is an activity performed wholly in this state,
else (b) would add nothing (`CaseLaw.performedInState`). -/
def otherSaleHere (costHere : Cents) (costElsewhere : List Cents) : Bool :=
  decide (0 < costHere) && costElsewhere.all (fun x => decide (x < costHere))

#guard otherSaleHere 10 [] && otherSaleHere 40 [30, 30] && !otherSaleHere 40 [40, 20]

inductive Relief where
  | separateAccounting | excludeFactors | addFactors | otherMethod
  deriving DecidableEq, Repr

/-- ¶ 18: any of the four may be petitioned for or required if the provisions "do
not fairly represent" the taxpayer's activity here and it is "reasonable". -/
def reliefAllowed (fairlyRepresents reasonable : Bool) (_ : Relief) : Bool :=
  !fairlyRepresents && reasonable

/-! ### Article V: sales and use taxes -/

/-- What is still due after the credit. -/
structure UseTaxDue where
  state : Cents
  subdivision : Cents
  deriving DecidableEq, Repr

/-- ¶ 1: full credit for sales or use taxes legally paid elsewhere on the same
property, "applied first against" the state's use tax, the rest against a
subdivision's. -/
def creditOtherStates (paidElsewhere stateTax subdivisionTax : Cents) : UseTaxDue :=
  { state := stateTax - paidElsewhere,
    subdivision := subdivisionTax - (paidElsewhere - stateTax) }

#guard creditOtherStates 700 625 200 == ⟨0, 125⟩
#guard creditOtherStates 500 625 200 == ⟨125, 200⟩
#guard creditOtherStates 1000 625 200 == ⟨0, 0⟩

/-- ¶ 2: a vendor who "receives and accepts in good faith" an exemption certificate
or other authorized written evidence is relieved of liability. -/
def vendorRelieved (receivesAndAccepts goodFaith authorizedEvidence : Bool) : Bool :=
  receivesAndAccepts && goodFaith && authorizedEvidence

/-! ### Article VI: the Commission; Tax Code § 141.002 -/

/-- ¶ 1(a) and § 141.002: Texas's member is the comptroller, appointed by the
governor, who "may designate a principal deputy or assistant" as alternate. -/
inductive Designee where
  | principalDeputy | assistant | other
  deriving DecidableEq, Repr

/-- The alternate acts only with "written notification of the designation and
identity" on file with the Commission. -/
def alternateMayAct (x : Designee) (notificationOnFile : Bool) : Bool :=
  x != .other && notificationOnFile

/-- ¶ 1(c): no action "unless a majority of the members are present". -/
def quorum (members present : Nat) : Bool := decide (members < 2 * present)

/-- ¶ 1(c): binding only if "approved by a majority of the total number of
members". -/
def binding (members present yes : Nat) : Bool :=
  quorum members present && decide (members < 2 * yes)

#guard quorum 16 9 && !quorum 16 8
#guard binding 16 16 9 && !binding 16 16 8

/-- **A majority of those present is not enough.** -/
theorem majority_of_present_insufficient : quorum 16 9 = true ∧ binding 16 9 8 = false := by decide

/-- ¶ 2(a): the executive committee: chairman, vice-chairman, treasurer "and four
other members". -/
def executiveCommitteeSize : Nat := 3 + 4

#guard executiveCommitteeSize == 7

/-- ¶ 4(b): the share of the budget: one tenth equally among the party states, the
rest by revenue from income, capital stock, gross receipts, sales and use
taxes. Rounded down to the cent. -/
def budgetShare (total : Cents) (states : Nat) (revenue allRevenue : Nat) : Cents :=
  total * (allRevenue + 9 * states * revenue) / (10 * states * allRevenue)

#guard budgetShare 1_000_00 2 30 100 == 320_00 && budgetShare 1_000_00 2 70 100 == 680_00

/-- ¶ 4(c): an obligation "to be met" from ¶ 1(i) funds needs them set aside
first; any other needs adequate funds allotted first. The Commission may never
pledge a party state's credit. -/
def mayIncur (fromDonatedFunds setAsideFirst allottedFirst pledgesStateCredit : Bool) : Bool :=
  !pledgesStateCredit && (if fromDonatedFunds then setAsideFirst else allottedFirst)

#guard mayIncur true true false false && !mayIncur false true false false &&
  !mayIncur false false true true

/-! ### Article VII: uniform regulations -/

/-- ¶ 1: when two or more party states have uniform or similar law on one of these
taxes, or with respect to Article IV. -/
def mayRegulate (statesWithSimilarLaw : Nat) (listedTax onArticleIV : Bool) : Bool :=
  (decide (2 ≤ statesWithSimilarLaw) && listedTax) || onArticleIV

/-- ¶ 2: before adoption, "at least one public hearing on due notice" and an
opportunity to submit data and views. -/
def adoptionProcedureMet (hearings : Nat) (dueNotice opportunityToSubmit : Bool) : Bool :=
  decide (1 ≤ hearings) && dueNotice && opportunityToSubmit

/-- ¶ 3: a party state "shall consider" it for adoption under its own law; it is
that state's rule only if adopted. -/
def regulationBindsState (adoptedUnderStateLaw : Bool) : Bool := adoptedUnderStateLaw

/-! ### Article VIII: interstate audits; Tax Code § 141.005 -/

/-- ¶ 1: "in force only in those party states that specifically provide therefor by
statute". Texas does: § 141.005. -/
def auditsInForce (providedByStatute : Bool) : Bool := providedByStatute

def auditsInForceInTexas : Bool := auditsInForce true

/-- ¶ 3: testimony may be required "within the state where it is conducting an
audit"; of a person "not within the jurisdiction", in the state of residence if
that state "has adopted this article". -/
def mayRequireAttendance (personWithinAuditState placeInAuditState placeInResidenceState
    residenceAdopted : Bool) : Bool :=
  (personWithinAuditState && placeInAuditState) ||
    (!personWithinAuditState && placeInResidenceState && residenceAdopted)

/-- ¶ 2 and ¶ 8: the governments served are charged actual costs; "In no event" a
taxpayer. -/
def mayChargeForAudit (chargingTaxpayer : Bool) : Bool := !chargingTaxpayer

/-- ¶ 4: a court order needs a court of a state that has adopted the article. -/
def courtMayOrder (courtStateAdopted : Bool) : Bool := courtStateAdopted

/-- ¶ 5: the Commission "may decline" an audit for want of resources or as
impracticable. -/
def mayDecline (insufficientResources impracticable : Bool) : Bool :=
  insufficientResources || impracticable

inductive Recipient where
  | partyState | partySubdivision | unitedStates | other
  deriving DecidableEq, Repr

/-- ¶ 6: audit information is "confidential and available only for tax purposes"
to these, "in accordance with the laws of the states or subdivisions on whose
account the commission performs the audit, and only through the appropriate
agencies or officers of such states or subdivisions". -/
def mayDisclose (r : Recipient) (forTaxPurposes accordsWithAuditStatesLaw
    throughTheirAgencyOrOfficer : Bool) : Bool :=
  r != .other && forTaxPurposes && accordsWithAuditStatesLaw && throughTheirAgencyOrOfficer

#guard mayDisclose .unitedStates true true true && !mayDisclose .other true true true
#guard !mayDisclose .partyState true false true && !mayDisclose .partyState true true false

/-- ¶ 7: other cooperative audit arrangements "are not superseded or
invalidated". -/
def otherArrangementValid (authorizedByLaw : Bool) : Bool := authorizedByLaw

/-- ¶ 9: here "tax" also means a tax or license fee imposed even "in part for
revenue purposes". -/
def auditTax (t : Levy) (forRevenueAtLeastInPart : Bool) : Bool := tax t || forRevenueAtLeastInPart

/-! ### Article IX: arbitration -/

structure Dispute where
  /-- ¶ 1: a Commission regulation has placed the article in effect. -/
  inEffect : Bool
  /-- ¶ 3: the taxpayer "has elected to employ Article IV". -/
  electedArticleIV : Bool := false
  /-- ¶ 3: the law is "substantially identical" with Article IV's provisions. -/
  substantiallyIdenticalLaw : Bool := false
  writtenNotice : Bool := false
  finalAdministrativeDetermination : Bool := false
  /-- ¶ 3: "would subject him to double or multiple taxation". -/
  wouldTaxTwice : Bool := false
  deriving DecidableEq, Repr

def maySecureArbitration (x : Dispute) : Bool :=
  x.inEffect && (x.electedArticleIV || x.substantiallyIdenticalLaw) && x.writtenNotice &&
    x.finalAdministrativeDetermination && x.wouldTaxTwice

#guard maySecureArbitration {
  inEffect := true, substantiallyIdenticalLaw := true, writtenNotice := true,
  finalAdministrativeDetermination := true, wouldTaxTwice := true }
#guard !maySecureArbitration {
  inEffect := false, electedArticleIV := true, writtenNotice := true,
  finalAdministrativeDetermination := true, wouldTaxTwice := true }

/-- ¶ 4: a member "selected by lot" may not be affiliated with a party; residence
in a party's jurisdiction is not affiliation. -/
def mayServe (byLot officerEmployeeOrAffiliate : Bool) (_residesInPartyJurisdiction : Bool) : Bool :=
  !(byLot && officerEmployeeOrAffiliate)

/-- ¶ 6: "The board shall act by majority vote", of three. -/
def boardActs (yes : Nat) : Bool := decide (2 ≤ yes)

/-- ¶ 7: subpoenas are enforced only in states that have adopted the article; any
member may sign one. -/
def subpoenaEnforceable (signedByAMember stateAdopted : Bool) : Bool :=
  signedByAMember && stateAdopted

/-- ¶ 8: a government officer or employee on a board is paid only if "required ...
to forego the regular compensation"; anyone gets expenses. -/
def memberCompensated (governmentOfficer forgoesRegularPay : Bool) : Bool :=
  !governmentOfficer || forgoesRegularPay

/-- ¶ 9: the determination is final "for purposes of making the apportionment or
allocation, but for no other purpose". -/
def determinationFinal (forApportionmentOrAllocation : Bool) : Bool := forApportionmentOrAllocation

/-- ¶ 13: a written compromise, "if otherwise lawful", is open "at any time". -/
def mayCompromise (written lawful : Bool) : Bool := written && lawful

/-! ### Articles X–XII -/

/-- Art. X ¶ 1: in force "when enacted into law by any seven states". -/
def enteredIntoForce (enactingStates : Nat) : Bool := decide (7 ≤ enactingStates)

#guard enteredIntoForce 7 && !enteredIntoForce 6

/-- Art. X ¶ 2: no withdrawal affects a liability incurred "prior to the time of
such withdrawal", which is done "by enacting a statute repealing" the Compact. -/
def survivesWithdrawal (incurred withdrawal : Day) : Bool := decide (incurred < withdrawal)

/-- Art. X ¶ 3: an arbitration "commenced before" the withdrawal continues. -/
def proceedingContinues (commenced withdrawal : Day) : Bool := decide (commenced < withdrawal)

/-- Art. XI (a): nothing affects "the power of any state or subdivision thereof
to fix rates of taxation, except that a party state shall be obligated to
implement Article III 2". So only the short form's rate is bound. -/
def compactBindsRate (isShortFormRate : Bool) : Bool := isShortFormRate

inductive Charge where
  | motorVehicleRegistration | motorFuelSalesTax | otherMotorFuelTax | otherCharge
  deriving DecidableEq, Repr

/-- Art. XI (b): not a motor vehicle registration tax or fee, nor a motor fuel tax
"other than a sales tax"; the Art. VIII and VI ¶ 3 uses are excepted by the
proviso. -/
def compactApplies (x : Charge) (auditOrStudy : Bool) : Bool :=
  match x with
  | .motorVehicleRegistration | .otherMotorFuelTax => auditOrStudy
  | .motorFuelSalesTax | .otherCharge => true

/-- Art. XI (c): court and agency jurisdiction stands "except to the extent that
such jurisdiction is expressly conferred" elsewhere. (d): United States courts
are never limited. -/
def jurisdictionKept (unitedStatesCourt expresslyConferredElsewhere : Bool) : Bool :=
  unitedStatesCourt || !expresslyConferredElsewhere

/-- Art. XII: if held contrary to a state's constitution, the Compact stays "in
full force and effect as to the remaining party states and ... as to the state
affected as to all severable matters". -/
def remainsInForce (affectedState invalidPart inseverableFromIt : Bool) : Bool :=
  !affectedState || (!invalidPart && !inseverableFromIt)

end Compact

def cites : List (Code × String) :=
  [(.TX, "141.001"), (.TX, "141.002"), (.TX, "141.005"), (.TX, "151.0101"), (.TX, "151.00394"),
   (.TX, "160.001"), (.TX, "171.001"), (.TX, "171.0002"), (.TX, "171.0003"), (.TX, "171.0004"),
   (.TX, "171.0005"), (.TX, "171.0011"), (.TX, "171.101"), (.TX, "171.106"), (.TX, "171.109"),
   (.TX, "171.151"), (.PW, "31.003")]

#guard citesExist cites

namespace CaseLaw

/-! ### Answered by the Supreme Court of Texas

Whether a taxpayer may elect the Compact's formula for the franchise tax is
`PossessoryInterestsRefundsAndApportionment.CaseLaw.compactElection`, with its
ruling. -/

/-- `franchiseMethod`, `Compact.remainsInForce`. -/
def compactBinding : OpenQuestion where
  sections := [(.TX, "141.001")]
  question := "Is the Compact a binding agreement that keeps the Legislature from making its own \
    apportionment formula mandatory?"
  assumed := "No: the Legislature may override Arts. III ¶ 1 and IV."

def compactBinding_ruling : Ruling compactBinding where
  citation := "Graphic Packaging Corp. v. Hegar, 538 S.W.3d 89, 106 (Tex. 2017)"
  opinion := 6107722
  court := .highest
  words := "the member states did not intend for Articles III.1 and IV to be immutable, binding \
    contractual terms. We therefore conclude that the Legislature acted within its plenary power \
    in enacting Tax Code section 171.106 as the exclusive method for apportioning the Texas \
    franchise tax"
  holding := "Articles III.1 and IV are not binding contract terms; the Legislature could make \
    § 171.106 exclusive without violating the Contract Clause."
  changed := false
  currency := "§ 141.001 has not been amended since 1981."

/-! ### Open -/

/-- `mayInterpretList`. -/
def courtReview : OpenQuestion where
  sections := [(.TX, "151.0101")]
  question := "Does the comptroller's \"exclusive jurisdiction to interpret\" § 151.0101(a) limit a \
    court's review of that interpretation in a tax suit?"
  assumed := "Not decided by `mayInterpretList`, which ranks the comptroller only against other \
    agencies and taxing units."

/-- `excepted`. -/
def softwareRemodeling : OpenQuestion where
  sections := [(.TX, "151.0101")]
  question := "Is remodeling a computer program the performer did not sell within exception \
    (a)(5)(D), which names \"modification\" but not \"remodeling\"?"
  assumed := "Yes: it is the program's modification."

/-- `Carveout.applies`. -/
def reitSubsidiaryHolding : OpenQuestion where
  sections := [(.TX, "171.0002")]
  question := "Is a qualified REIT subsidiary that itself directly holds real estate an \"other \
    entity\" that § 171.0002(c)(4)(B) keeps from the exemption, though (A) speaks only of the REIT?"
  assumed := "Yes: it is a taxable entity."

/-- `total`, `passive`. -/
def negativeIncome : OpenQuestion where
  sections := [(.TX, "171.0003")]
  question := "§ 171.0003(a)(2)(B) counts partnership shares only \"to the extent\" they are \
    \"greater than zero\". Does a loss of another kind reduce the qualifying income or the federal \
    gross income, and does a loss share reduce the gross income it is measured against?"
  assumed := "No: a negative amount adds nothing to either."

/-- `Former171109.e_mayChange`. -/
def fourYears : OpenQuestion where
  sections := [(.TX, "171.109")]
  question := "How is \"more often than once every four years\" (former § 171.109(e)) counted?"
  assumed := "From the fourth anniversary of the last change."

/-- `Former171109.h_n_method`. -/
def partnershipInvestee : OpenQuestion where
  sections := [(.TX, "171.109")]
  question := "Former § 171.109(h) requires the cost method for \"other investees\" and (n) the \
    equity method for a partnership or joint venture. Which governs a partnership?"
  assumed := "(n): the equity method."

/-- `passive`. -/
def noIncomeNotPassive : OpenQuestion where
  sections := [(.TX, "171.0003")]
  question := "Is a partnership or trust with no federal gross income in the period passive, \
    though zero income fails neither percentage as arithmetic?"
  assumed := "No: it is not passive."

/-- `veteranExempt`. -/
def veteranUntil : OpenQuestion where
  sections := [(.TX, "171.001")]
  question := "Is the tax imposed on the fifth anniversary itself (or the day the business ceases \
    to qualify), given that § 171.001(d) exempts \"until\" that day?"
  assumed := "Yes: the exemption ends before that day begins."

/-- `isRelocationCost`. -/
def nondeductibleCost : OpenQuestion where
  sections := [(.TX, "171.109")]
  question := "Is a cost incurred to relocate a relocation cost when it is neither listed in \
    (a)(1) nor an allowable federal deduction?"
  assumed := "Yes: the \"means\" clause reaches it."

/-- `Compact.isTaxpayer`. -/
def taxpayerQualifier : OpenQuestion where
  sections := [(.TX, "141.001")]
  question := "In Art. II ¶ 3, does \"in more than one state\" qualify every item or only the last?"
  assumed := "Every item."

/-- `Compact.mayAdjustFigure`. -/
def fiveYears : OpenQuestion where
  sections := [(.TX, "141.001")]
  question := "How is \"not more than once in five years\" (Art. III ¶ 2) counted?"
  assumed := "From the fifth anniversary of the last adjustment."

/-- `Compact.utilityMayElect`. -/
def greaterPercentage : OpenQuestion where
  sections := [(.TX, "141.001")]
  question := "In Art. IV ¶ 2, is \"the greater percentage\" measured against the utility income or \
    against half of all income?"
  assumed := "Against the utility income."

/-- `Compact.factor`. -/
def emptyFactor : OpenQuestion where
  sections := [(.TX, "141.001")]
  question := "What is a factor whose denominator is zero, and does the divisor stay three?"
  assumed := "The factor is 0 and the divisor is three."

/-- `Compact.rentedValue`. -/
def negativeRent : OpenQuestion where
  sections := [(.TX, "141.001")]
  question := "What is rented property worth when subrentals exceed the rent paid?"
  assumed := "Zero."

/-- `Compact.paidHere`. -/
def operativePlace : OpenQuestion where
  sections := [(.TX, "141.001")]
  question := "In Art. IV ¶ 14(c)(2), must the base of operations and the place of direction both \
    be considered, or the place of direction only when there is no base?"
  assumed := "The place of direction only when there is no base."

/-- `Compact.otherSaleHere`. -/
def performedInState : OpenQuestion where
  sections := [(.TX, "141.001")]
  question := "Does Art. IV ¶ 17(a) reach an activity performed partly in this state?"
  assumed := "No: a mixed activity is tested under (b)."

theorem courtReview_settled : Settled courtReview := sorry
theorem reitSubsidiaryHolding_settled : Settled reitSubsidiaryHolding := sorry
theorem negativeIncome_settled : Settled negativeIncome := sorry
theorem fourYears_settled : Settled fourYears := sorry
theorem partnershipInvestee_settled : Settled partnershipInvestee := sorry
theorem softwareRemodeling_settled : Settled softwareRemodeling := sorry
theorem noIncomeNotPassive_settled : Settled noIncomeNotPassive := sorry
theorem veteranUntil_settled : Settled veteranUntil := sorry
theorem nondeductibleCost_settled : Settled nondeductibleCost := sorry
theorem taxpayerQualifier_settled : Settled taxpayerQualifier := sorry
theorem fiveYears_settled : Settled fiveYears := sorry
theorem greaterPercentage_settled : Settled greaterPercentage := sorry
theorem emptyFactor_settled : Settled emptyFactor := sorry
theorem negativeRent_settled : Settled negativeRent := sorry
theorem operativePlace_settled : Settled operativePlace := sorry
theorem performedInState_settled : Settled performedInState := sorry

end CaseLaw

end TxLaw.Rules.TX.FranchiseImpositionCompactAndTaxableServices
