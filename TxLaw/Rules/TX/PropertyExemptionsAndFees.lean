import TxLaw.Rules.TX.RollCorrectionAndJudicialReview

/-!
# Tax Code §§ 11.11, 11.182, 42.29: public property, community housing development organizations, attorney's fees on an appraisal appeal

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text clause by clause, what follows.

**Modelled.** § 11.11(a)–(j). § 11.182(a)–(k). § 42.29(a)–(b). The
requirements of § 11.18(e) and (f), which §§ 11.11(f) and 11.182(b)(2) adopt;
the application and qualification-date rules of §§ 11.42(a)–(b) and 11.43(a), (c)
for these two exemptions (qualification on January 1 for § 11.182, immediate
effect for § 11.11); and § 1.06 (through
`RollCorrectionAndJudicialReview.lastDay`) for the 30th days of §§ 11.11(h) and
11.182(k) and the March 31 of § 11.182(i).

**Court rulings.** Each tax year's appeal has its own § 42.29 fee limit
(`CaseLaw.feesPerTaxYear_ruling`), a prevailing owner who asks is entitled to
fees (`feesMandatory_ruling`), and an appeal from the chief appraiser's
§ 25.25(b) correction carries none (`feesForAppraiserCorrection_ruling`).
Whether § 11.11(a) asks that public property be used only for public purposes
stays open, because courts of appeals are split
(`CaseLaw.publicUseNeedNotBeExclusive`); the file assumes that it does not.

**Versions.** The text now in force. The source lines record the last amendment
of § 11.11 in 2011, of § 11.182 effective January 1, 2014, and of § 42.29 on
June 14, 2013 (also amended in 2009). Earlier text of § 42.29 did not reach all
the appeals it reaches now; the transition clauses of those amendments have not
been read. Do not use this file for an appeal, or a tax year, that earlier
wording governs.

**Not modelled.** The Texas Constitution (arts. VIII and XI), which limits what
these exemptions may do. What is a "public purpose", a "private business
enterprise", a purpose "related to the performance of the duties and
functions", a "successor statute", an "eligible institution" (Health and Safety
Code § 301.031) or an "institution of higher education" (Education Code
§ 61.003), who is "low-income" or "moderate-income", what 42 U.S.C. § 12704
makes a community housing development organization, what is "incidental", and
who "prevails" or what fees are "reasonable": all are findings. The other
requirements of § 11.18 ((a)–(d), (g), (h)). §§ 11.181 and 11.1825 (other
low-income housing exemptions), § 25.07 (taxing a leasehold in exempt
property) and § 26.111 (proration, which names § 11.182(a), a subsection that
grants no exemption). The comptroller's form of § 11.182(i), and the chief
appraiser's notice asking for a new application under § 11.43(c). The proration
of tax under § 26.10 when an exemption ends during a year. This is a reading aid,
not legal advice.
-/

namespace TxLaw.Rules.TX.PropertyExemptionsAndFees

open TxLaw.Rules.TX.RollCorrectionAndJudicialReview (lastDay)

/-! ## 1. § 11.11: public property -/

/-- Who owns the property, as (a) and (d) sort owners. -/
inductive Owner where
  /-- "this state", other than through an agency or institution. -/
  | state
  /-- "a state agency or institution": owned by the state through one. -/
  | stateAgency
  /-- "a political subdivision of this state" -/
  | politicalSubdivision
  | other
  deriving DecidableEq, Repr

/-- "owned by the state" -/
def Owner.isState : Owner → Bool
  | .state | .stateAgency => true
  | _ => false

/-- (a): "owned by this state or a political subdivision of this state". -/
def Owner.isPublic (o : Owner) : Bool := o.isState || o == .politicalSubdivision

/-- The use of county school land, (c). -/
inductive FarmUse where
  | agricultural | grazing | other
  deriving DecidableEq, Repr

/-- The land (b) and (c) single out. -/
inductive Land where
  | ordinary
  /-- (b): "Land owned by the Permanent University Fund". -/
  | permanentUniversityFund
  /-- (c): land "owned by a county for the benefit of public schools under
  Article VII, Section 6, of the Texas Constitution". -/
  | countyPublicSchool (use : FarmUse)
  deriving DecidableEq, Repr

/-- A letting of the property. (d), (e) -/
structure Lease where
  /-- "rented or leased for compensation" -/
  forCompensation : Bool := true
  /-- "to a private business enterprise" -/
  toPrivateBusiness : Bool := true
  /-- "to be used by it for a purpose not related to the performance of the
  duties and functions of the state agency or institution". -/
  unrelatedPurpose : Bool
  deriving DecidableEq, Repr

/-- Residential housing on the property. (d), (e) -/
structure Dwellings where
  privateResidential : Bool := true
  /-- (d): "for compensation". -/
  forCompensation : Bool := true
  /-- (e): "rented or leased to provide" it. -/
  rentedOrLeased : Bool := true
  /-- "to members of the public other than students and employees". -/
  othersThanStudentsAndEmployees : Bool
  /-- (d): "the residential use is secondary to its use by an educational
  institution". -/
  secondaryToInstitutionUse : Bool := false
  /-- (d): that use is "primarily for instructional purposes". -/
  institutionUsePrimarilyInstructional : Bool := false
  deriving DecidableEq, Repr

structure PublicProperty where
  owner : Owner
  land : Land := .ordinary
  /-- "used for public purposes". -/
  usedForPublicPurposes : Bool := false
  /-- The property is also put to some use that is not public. No subsection
  that grants (a)'s exemption asks; see `a_ignores_other_use`. -/
  alsoUsedOtherwise : Bool := false
  lease : Option Lease := none
  dwellings : Option Dwellings := none
  /-- (e): "held or dedicated for the support, maintenance, or benefit of an
  institution of higher education". -/
  heldForHigherEd : Bool := false
  /-- (e): "owned by an institution of higher education". -/
  ownedByHigherEd : Bool := false
  /-- (e): an "oil, gas, and other mineral" interest. -/
  mineralInterest : Bool := false
  deriving DecidableEq, Repr

/-- What the tax is levied for: (b) turns on "county purposes". -/
inductive TaxPurpose where
  | county | other
  deriving DecidableEq, Repr

/-! ### (b) and (c): land that is taxed anyway -/

/-- (b): "Land owned by the Permanent University Fund is taxable for county
purposes." -/
def b_taxable (land : Land) (t : TaxPurpose) : Bool :=
  land == .permanentUniversityFund && t == .county

/-- (c): "Agricultural or grazing land owned by a county for the benefit of
public schools ... is taxable for all purposes." -/
def c_taxable : Land → Bool
  | .countyPublicSchool .agricultural | .countyPublicSchool .grazing => true
  | _ => false

#guard b_taxable .permanentUniversityFund .county && !b_taxable .permanentUniversityFund .other
#guard c_taxable (.countyPublicSchool .grazing) && !c_taxable (.countyPublicSchool .other)

/-- (c): "The county shall pay the taxes on the land from the revenue derived
from the land. If revenue from the land is insufficient to pay the taxes, the
county shall pay the balance from the county general fund." The two parts:
from the land's revenue, and from the general fund. -/
def c_payment (revenue taxes : Cents) : Cents × Cents := (min revenue taxes, taxes - revenue)

#guard c_payment 700 1000 == (700, 300) && c_payment 1500 1000 == (1000, 0)

/-! ### (d): state property not used for public purposes -/

/-- (d): "rented or leased for compensation to a private business enterprise to
be used by it for a purpose not related to the performance of the duties and
functions of the state agency or institution". (e) repeats it. -/
def unrelatedLease (l : Lease) : Bool :=
  l.forCompensation && l.toPrivateBusiness && l.unrelatedPurpose

/-- (d): "used to provide private residential housing for compensation to
members of the public other than students and employees ..., unless the
residential use is secondary to its use by an educational institution primarily
for instructional purposes". The "unless" is read with the housing only, since
it speaks of "the residential use". -/
def d_privateHousing (h : Dwellings) : Bool :=
  h.privateResidential && h.forCompensation && h.othersThanStudentsAndEmployees
    && !(h.secondaryToInstitutionUse && h.institutionUsePrimarilyInstructional)

/-- (d), second sentence: "Property owned by a state agency or institution is
not used for public purposes if" either. -/
def d_deemedNotPublic (p : PublicProperty) : Bool :=
  p.owner == .stateAgency && (p.lease.any unrelatedLease || p.dwellings.any d_privateHousing)

/-- "used for public purposes", as (d) leaves it. -/
def publicUse (p : PublicProperty) : Bool := p.usedForPublicPurposes && !d_deemedNotPublic p

/-- (d), first sentence: "Property owned by the state that is not used for
public purposes is taxable." -/
def d_taxable (p : PublicProperty) : Bool := p.owner.isState && !publicUse p

def leasedAgencyLand : PublicProperty :=
  { owner := .stateAgency, usedForPublicPurposes := true, lease := some { unrelatedPurpose := true } }

#guard d_taxable leasedAgencyLand
#guard !d_taxable { leasedAgencyLand with lease := some { unrelatedPurpose := false } }
-- The second sentence names agencies and institutions, not political subdivisions.
#guard !d_deemedNotPublic { leasedAgencyLand with owner := .politicalSubdivision }
#guard d_privateHousing { othersThanStudentsAndEmployees := true }
#guard !d_privateHousing { othersThanStudentsAndEmployees := false }
#guard !d_privateHousing
  { othersThanStudentsAndEmployees := true, secondaryToInstitutionUse := true,
    institutionUsePrimarilyInstructional := true }
#guard d_privateHousing { othersThanStudentsAndEmployees := true, secondaryToInstitutionUse := true }

/-! ### (a): the exemption -/

/-- (a): "Except as provided by Subsections (b) and (c) of this section,
property owned by this state or a political subdivision of this state is exempt
from taxation if the property is used for public purposes." (b) and (c) are
applied in `taxable`. Exclusive public use is not asked; courts of appeals are
split on that (`CaseLaw.publicUseNeedNotBeExclusive`). -/
def a_exempt (p : PublicProperty) : Bool := p.owner.isPublic && publicUse p

#guard a_exempt { owner := .politicalSubdivision, usedForPublicPurposes := true }
#guard a_exempt
  { owner := .politicalSubdivision, usedForPublicPurposes := true, alsoUsedOtherwise := true }
#guard !a_exempt { owner := .politicalSubdivision }
#guard !a_exempt { owner := .other, usedForPublicPurposes := true }
-- put to a public use, but let as (d) describes
#guard leasedAgencyLand.usedForPublicPurposes && !a_exempt leasedAgencyLand

/-! ### (e): higher education -/

/-- (e): "rented or leased to provide private residential housing to members of
the public other than students and employees". No "unless" for instruction
here, unlike (d). -/
def e_privateHousing (h : Dwellings) : Bool :=
  h.privateResidential && h.rentedOrLeased && h.othersThanStudentsAndEmployees

/-- (e), first sentence: property held for an institution "but is not rented or
leased [for an unrelated business purpose] or is not rented or leased to provide
private residential housing ... is not taxable". **A choice:** "is not ... or is
not ..." is read as neither letting, as (d) lets either one defeat the
exemption; see `CaseLaw.higherEdEitherLetting`. -/
def e_exempt (p : PublicProperty) : Bool :=
  p.heldForHigherEd && !(p.lease.any unrelatedLease || p.dwellings.any e_privateHousing)

/-- The same sentence with "or" taken literally: one absent letting is enough. -/
def e_exemptLiteral (p : PublicProperty) : Bool :=
  p.heldForHigherEd && (!p.lease.any unrelatedLease || !p.dwellings.any e_privateHousing)

def universityTract : PublicProperty := { owner := .stateAgency, heldForHigherEd := true }

#guard e_exempt universityTract
#guard !e_exempt { universityTract with lease := some { unrelatedPurpose := true } }
#guard !e_exempt
  { universityTract with dwellings := some { othersThanStudentsAndEmployees := true } }

/-- A part of an institution's property and what it is used for. -/
structure Portion where
  value : Cents
  usedForPublicPurposes : Bool
  deriving DecidableEq, Repr

/-- (e), second sentence: when some is used for public purposes and some is not,
"the portion of the property used for public purposes is exempt under this
subsection". -/
def e_portionExempt (parts : List Portion) : Cents :=
  ((parts.filter (·.usedForPublicPurposes)).map (·.value)).sum

#guard e_portionExempt [⟨700, true⟩, ⟨300, false⟩] == 700

/-- (e), third sentence: "All oil, gas, and other mineral interests owned by an
institution of higher education are exempt from all ad valorem taxes." -/
def e_mineralsExempt (mineralInterest ownedByInstitution : Bool) : Bool :=
  mineralInterest && ownedByInstitution

#guard e_mineralsExempt true true && !e_mineralsExempt true false

/-- Property bequeathed to an institution. -/
structure Bequest where
  /-- Day of the decedent's death. -/
  death : Day
  /-- (e)(1) -/
  lease : Option Lease := none
  /-- (e)(2): "the transfer of the property to an institution is contested in a
  probate court". -/
  contested : Bool := false
  /-- Day of "the final determination of the disposition of the property". -/
  determination : Option Day := none
  /-- Day of "vesting of the property in the institution". -/
  vesting : Option Day := none
  deriving DecidableEq, Repr

/-- (e)(2): on a contested transfer "ad valorem taxes shall be assessed to the
estate of the decedent until the final determination". **A choice:** the day of
the determination is no longer "until" it (`CaseLaw.dayOfFinalDetermination`). -/
def e_assessedToEstate (b : Bequest) (d : Day) : Bool :=
  b.contested && decide (b.death ≤ d) && b.determination.all (fun f => decide (d < f))

/-- (e), fourth sentence and (1)–(2): exempt "from the date of the decedent's
death, unless" leased, or contested, when it "is exempt ... upon vesting of the
property in the institution". -/
def e_bequestExempt (b : Bequest) (d : Day) : Bool :=
  !b.lease.any unrelatedLease && decide (b.death ≤ d)
    && (!b.contested || b.vesting.any (fun v => decide (v ≤ d)))

def bequest : Bequest := { death := date 2027 3 1 }

#guard e_bequestExempt bequest (date 2027 3 1) && !e_bequestExempt bequest (date 2027 2 28)
#guard !e_bequestExempt { bequest with lease := some { unrelatedPurpose := true } } (date 2027 4 1)
#guard !e_bequestExempt { bequest with contested := true } (date 2027 4 1)
#guard e_assessedToEstate { bequest with contested := true } (date 2027 4 1)
#guard e_bequestExempt { bequest with contested := true, vesting := some (date 2027 6 1) }
  (date 2027 6 1)

/-! ### § 11.18(e) and (f), which (f) and § 11.182(b)(2) adopt -/

/-- Where the assets go on discontinuance, by "charter, bylaw, or other
regulation". § 11.18(f)(2). -/
inductive Dissolution where
  /-- (A): to this state, the United States, or an organization qualified under
  § 501(c)(3). -/
  | toPublicOrCharity
  /-- (B): to members who agreed to transfer them on to the state or a
  § 501(c)(3) organization. -/
  | toMembers (requiredFor501c12 membersAgreedToRetransfer : Bool)
  | other
  deriving DecidableEq, Repr

/-- The facts § 11.18(e) and (f) ask about. -/
structure Charity where
  distributableProfits : Bool := false
  /-- "compensation in excess of a reasonable allowance". -/
  excessCompensation : Bool := false
  otherPrivateGain : Bool := false
  /-- The subdivisions of § 11.18(d) whose functions it performs. -/
  functions : List Nat := []
  /-- "organized as a nonprofit corporation". -/
  nonprofitCorporation : Bool := false
  /-- (f)(1): assets used in its charitable functions or another's. -/
  assetsUsedCharitably : Bool := true
  dissolution : Dissolution := .toPublicOrCharity
  deriving DecidableEq, Repr

/-- § 11.18(e): no private gain; and one performing a function "other than a
function specified by Subdivision (1), (2), (8), (9), (12), (16), or (18)" must
be a nonprofit corporation. -/
def s11_18_e (c : Charity) : Bool :=
  !c.distributableProfits && !c.excessCompensation && !c.otherPrivateGain
    && (c.functions.all ([1, 2, 8, 9, 12, 16, 18].contains ·) || c.nonprofitCorporation)

/-- § 11.18(f): both (1) and (2). -/
def s11_18_f (c : Charity) : Bool :=
  c.assetsUsedCharitably &&
    match c.dissolution with
    | .toPublicOrCharity => true
    | .toMembers required agreed => required && agreed
    | .other => false

#guard s11_18_e { functions := [1, 8] } && !s11_18_e { functions := [1, 3] }
#guard s11_18_e { functions := [3], nonprofitCorporation := true }
#guard s11_18_f {} && !s11_18_f { dissolution := .toMembers false true }

/-! ### (f): foundations and alumni associations -/

inductive Supporter where
  /-- "a higher education development foundation" -/
  | developmentFoundation
  | alumniAssociation
  | other
  deriving DecidableEq, Repr

structure FoundationProperty where
  holder : Supporter
  /-- "located on land owned by the state" -/
  onStateLand : Bool
  /-- "for the support, maintenance, or benefit of an institution of higher
  education". -/
  forInstitution : Bool
  charity : Charity
  /-- (1): "organized exclusively to operate programs or perform other
  activities for the benefit of institutions of higher education". -/
  organizedExclusively : Bool
  /-- (2): "used exclusively in those programs or activities". -/
  usedExclusively : Bool
  deriving Repr

/-- (f), with (1) and (2). -/
def f_exempt (p : FoundationProperty) : Bool :=
  p.holder != .other && p.onStateLand && p.forInstitution
    && s11_18_e p.charity && s11_18_f p.charity && p.organizedExclusively && p.usedExclusively

def alumniHouse : FoundationProperty := ⟨.alumniAssociation, true, true, {}, true, true⟩

#guard f_exempt alumniHouse && !f_exempt { alumniHouse with usedExclusively := false }
#guard !f_exempt { alumniHouse with onStateLand := false }

/-! ### (g), (h), (i), (j): what counts as public property -/

/-- (g): "an improvement is owned by the state and is used for public purposes"
if all three: on Department of Criminal Justice land, leased and used by it,
and under a lease-purchase passing it title at the end. -/
def g_publicImprovement (onTdcjLand leasedAndUsedByTdcj titlePassesAtEnd : Bool) : Bool :=
  onTdcjLand && leasedAndUsedByTdcj && titlePassesAtEnd

#guard g_publicImprovement true true true && !g_publicImprovement true true false

/-- Tangible personal property under a lease-purchase agreement. -/
structure LeasePurchase where
  /-- The state or subdivision "is entitled to compel delivery of the legal
  title ... at the end of the lease term". -/
  entitledToTitle : Bool := true
  /-- Day the lease terminates, if it has. -/
  terminated : Option Day := none
  /-- Day the right to acquire title is exercised, if it is. -/
  exercised : Option Day := none
  deriving DecidableEq, Repr

/-- (h): is the property owned by the state or subdivision on `today`? It
"ceases to be owned ... if, not later than the 30th day after the date the lease
terminates, the state or political subdivision ... does not exercise its
right". § 1.06 carries a 30th day that is a weekend or holiday forward. -/
def h_publiclyOwned (closed : Holidays) (l : LeasePurchase) (today : Day) : Bool :=
  l.entitledToTitle &&
    l.terminated.all fun t =>
      let last := lastDay closed (t.plus 30)
      decide (today ≤ last) || l.exercised.any (fun x => decide (x ≤ last))

-- The 30th day after March 1, 2027 is Wednesday, March 31.
def endedLease : LeasePurchase := { terminated := some (date 2027 3 1) }

#guard h_publiclyOwned noHolidays endedLease (date 2027 3 31)
#guard !h_publiclyOwned noHolidays endedLease (date 2027 4 1)
#guard h_publiclyOwned noHolidays { endedLease with exercised := some (date 2027 3 31) }
  (date 2027 5 1)
#guard !h_publiclyOwned noHolidays { endedLease with exercised := some (date 2027 4 1) }
  (date 2027 5 1)

/-- (i): a corporation under the Texas Non-Profit Corporation Act "or a
successor statute, that engages primarily in providing chilled water and steam
to an eligible institution" is exempt as to the property it owns, "as though"
the state owned it and used it for health or educational purposes. -/
def i_exempt (nonprofitUnderActOrSuccessor primarilyChilledWaterAndSteam
    toEligibleInstitution : Bool) : Bool :=
  nonprofitUnderActOrSuccessor && primarilyChilledWaterAndSteam && toEligibleInstitution

#guard i_exempt true true true && !i_exempt true false true

inductive TxdotFacility where
  | railFacility | stateHighway
  /-- A facility that is neither. -/
  | other
  deriving DecidableEq, Repr

/-- A portion of a facility. **A choice:** both sentences of (j) are read about
Department of Transportation facilities, the subject of the first, though the
second does not repeat the owner (`CaseLaw.commercialSentenceOwner`). -/
structure TxdotPortion where
  ownedByTxdot : Bool := true
  kind : TxdotFacility
  /-- "licensed or leased to a private entity" -/
  toPrivateEntity : Bool
  /-- The chapter of the Transportation Code it is let under. -/
  underChapter : Nat := 91
  /-- "operated by the private entity to provide transportation or utility
  services". -/
  operatedForTransportOrUtility : Bool
  /-- Licensed or leased "for a commercial purpose". -/
  commercialPurpose : Bool := false
  deriving DecidableEq, Repr

/-- (j), first sentence: "is public property used for a public purpose". -/
def j_publicSentence (p : TxdotPortion) : Bool :=
  p.ownedByTxdot && p.kind != .other && p.toPrivateEntity
    && (p.underChapter == 91 || p.underChapter == 223) && p.operatedForTransportOrUtility

/-- (j), second sentence: let "to a private entity for a commercial purpose is
not exempt from taxation". -/
def j_commercialSentence (p : TxdotPortion) : Bool :=
  p.ownedByTxdot && p.toPrivateEntity && p.commercialPurpose

/-- (j) as a whole. **A choice:** where both sentences apply, the second
controls; see `CaseLaw.txdotCommercialOperator`. -/
def j_publicProperty (p : TxdotPortion) : Bool := j_publicSentence p && !j_commercialSentence p

def tollLane : TxdotPortion :=
  { kind := .stateHighway, toPrivateEntity := true, underChapter := 223,
    operatedForTransportOrUtility := true }

#guard j_publicProperty tollLane && !j_publicProperty { tollLane with underChapter := 224 }
#guard !j_publicProperty { tollLane with commercialPurpose := true }
#guard !j_publicProperty { tollLane with kind := .other }

/-! ### (a)–(e) together, and notices -/

/-- Is the property taxable for purpose `t`? (c) and (b) first, since (a) is
"Except as provided by" them; then the exemption of (a), or of (e)'s first
sentence, or of its mineral sentence ("exempt from all ad valorem taxes"). The
bequest sentence of (e) turns on the day and is applied in `taxableBequeathed`;
the portion sentence divides a value (`e_portionExempt`) and is not applied here.
**A choice:** (e) exempts without asking for public use, although (d) taxes state
property not so used, and (b) governs (e), minerals and bequests included, for
Permanent University Fund land; see `CaseLaw.higherEdNotInPublicUse` and
`CaseLaw.universityFundHeldForHigherEd`. -/
def taxable (t : TaxPurpose) (p : PublicProperty) : Bool :=
  c_taxable p.land || b_taxable p.land t
    || !(a_exempt p || e_exempt p || e_mineralsExempt p.mineralInterest p.ownedByHigherEd)

/-- The same for property bequeathed to an institution, on day `d`: the fourth
sentence of (e) exempts it too. -/
def taxableBequeathed (t : TaxPurpose) (p : PublicProperty) (b : Bequest) (d : Day) : Bool :=
  taxable t p && (c_taxable p.land || b_taxable p.land t || !e_bequestExempt b d)

#guard !taxable .other universityTract
-- a university's mineral interest leased for production is exempt all the same
#guard !taxable .other
  { universityTract with
    ownedByHigherEd := true, mineralInterest := true, lease := some { unrelatedPurpose := true } }
#guard taxable .other { universityTract with lease := some { unrelatedPurpose := true } }
-- bequeathed property, not yet public: exempt from the day of death
#guard taxable .other { owner := .other }
#guard !taxableBequeathed .other { owner := .other } bequest (date 2027 3 1)
#guard taxableBequeathed .other { owner := .other } bequest (date 2027 2 28)
#guard taxable .county { universityTract with land := .permanentUniversityFund }
#guard !taxable .other { universityTract with land := .permanentUniversityFund }
#guard taxable .other
  { owner := .politicalSubdivision, usedForPublicPurposes := true,
    land := .countyPublicSchool .agricultural }

/-- Who gets a § 25.19 notice and appears in a protest or appeal. -/
inductive NoticeTo where
  | comptroller
  /-- "the agency or institution that owns the property" -/
  | owningAgency
  | asOtherwise
  deriving DecidableEq, Repr

/-- (b), second sentence (Permanent University Fund land), and (d), last
sentence (agency or institution property). **A choice:** for fund land the
comptroller, the more specific rule (`CaseLaw.fundLandNotice`). -/
def noticeTo (p : PublicProperty) : NoticeTo :=
  if p.land == .permanentUniversityFund then .comptroller
  else if p.owner == .stateAgency then .owningAgency
  else .asOtherwise

#guard noticeTo { universityTract with land := .permanentUniversityFund } == .comptroller
#guard noticeTo universityTract == .owningAgency

/-- The two exemptions of this file. -/
inductive Provision where
  | s11_11 | s11_182
  deriving DecidableEq, Repr

/-- § 11.43(a): a person claiming an exemption must apply, "other than an
exemption authorized by Section 11.11" and some others. § 11.182's, once
allowed, "need not be claimed in subsequent years" and lasts until the property
changes ownership or qualification changes (§ 11.43(c)); § 11.182(k) keeps it
through a foreclosure sale. -/
def s11_43_a_mustApply : Provision → Bool
  | .s11_11 => false
  | .s11_182 => true

/-- § 11.42(b): "An exemption authorized by Section 11.11 ... is effective
immediately on qualification". -/
def s11_42_b_effective (qualified : Day) : Day := qualified

#guard !s11_43_a_mustApply .s11_11 && s11_43_a_mustApply .s11_182
#guard s11_42_b_effective (date 2027 5 5) == date 2027 5 5

/-! ## 2. § 11.182: community housing development organizations -/

/-! ### (a): cash flow -/

/-- (a)(1)(A)–(G): "the disbursements for that fiscal year for operation and
maintenance of the project". -/
structure Disbursements where
  maintenance : Cents := 0
  debtService : Cents := 0
  compensation : Cents := 0
  governmentFees : Cents := 0
  /-- "including reserve requirements" -/
  lenderRequirements : Cents := 0
  insurance : Cents := 0
  otherJustifiable : Cents := 0
  deriving DecidableEq, Repr

def Disbursements.total (d : Disbursements) : Cents :=
  d.maintenance + d.debtService + d.compensation + d.governmentFees + d.lenderRequirements
    + d.insurance + d.otherJustifiable

/-- (a)(1): "the amount of money generated by a housing project for a fiscal
year less the disbursements". A deficit is counted as zero. -/
def a1_cashFlow (generated : Cents) (d : Disbursements) : Cents := generated - d.total

#guard a1_cashFlow 1000 { debtService := 300, insurance := 100 } == 600
#guard a1_cashFlow 100 { debtService := 300 } == 0

/-! ### (b): the exemption of real property -/

inductive Income where
  | low | moderate | higher
  deriving DecidableEq, Repr

inductive Disposition where
  | sell | rent
  deriving DecidableEq, Repr

/-- A sale or letting, planned, offered or made. -/
structure Dealing where
  disposition : Disposition
  withoutProfit : Bool := true
  income : Income := .low
  /-- "satisfying the organization's eligibility requirements" -/
  meetsEligibility : Bool := true
  deriving DecidableEq, Repr

/-- "without profit to a low-income or moderate-income individual or family
satisfying the organization's eligibility requirements". -/
def forEligible (d : Dealing) : Bool :=
  d.withoutProfit && d.income != .higher && d.meetsEligibility

/-- How the organization holds the property. -/
inductive Title where
  | legal
  /-- A present right to compel legal title, without the title. -/
  | equitable
  | none
  deriving DecidableEq, Repr

/-- (b): "real property it owns". **A choice:** equitable title counts; see
`CaseLaw.equitableTitleOwns`. -/
def owns (t : Title) : Bool := t != .none

/-- The audit of (g). -/
structure Audit where
  /-- (1): "by an independent auditor". -/
  independentAuditor : Bool := true
  /-- (1): "a detailed report on the organization's sources and uses of funds". -/
  detailedReport : Bool := true
  /-- (2): delivered to the Department of Housing and Community Affairs. -/
  toDepartment : Bool := true
  /-- (2): and to the chief appraiser where the property is. -/
  toChiefAppraiser : Bool := true
  deriving DecidableEq, Repr

structure Organization where
  /-- (b)(1): "organized as a community housing development organization",
  as (a)(2) defines one. -/
  chdo : Bool := true
  /-- (b)(2) -/
  charity : Charity := {}
  /-- (b)(4): "engages exclusively in the building, repair, and sale or rental
  of housing ... and related activities". -/
  exclusivelyHousing : Bool := true
  /-- (g), this year. -/
  audit : Audit := {}
  deriving DecidableEq, Repr

/-- (b)(1), (2) and (4): what (k) asks of the owner after a foreclosure. -/
def b124 (o : Organization) : Bool :=
  o.chdo && s11_18_e o.charity && s11_18_f o.charity && o.exclusivelyHousing

/-- (b)(3): the property is owned "for the purpose of building or repairing
housing on the property to sell without profit ... or to rent without
profit". -/
def b3 (buildsOrRepairs : Bool) (plan : Dealing) : Bool := buildsOrRepairs && forEligible plan

/-- (b) with all four paragraphs, for property it owns. -/
def s11_182_b (o : Organization) (title : Title) (buildsOrRepairs : Bool) (plan : Dealing) : Bool :=
  owns title && b124 o && b3 buildsOrRepairs plan

#guard s11_182_b {} .legal true { disposition := .sell }
#guard s11_182_b {} .legal true { disposition := .rent, income := .moderate }
#guard !s11_182_b {} .legal true { disposition := .sell, withoutProfit := false }
#guard !s11_182_b {} .none true { disposition := .sell }
#guard !s11_182_b { chdo := false } .legal true { disposition := .sell }

/-! ### (c): after three years -/

/-- (c): "may not be exempted under Subsection (b) after the third anniversary
of the date the organization acquires the property unless the organization is
offering to rent or is renting the property without profit". `current` is what
it is offering or doing on `today`. An offer to sell does not serve. **A
choice:** the bar takes effect the day after the anniversary, not with the next
tax year; see `CaseLaw.anniversaryMidYear`. -/
def c_barred (acquired today : Day) (current : Option Dealing) : Bool :=
  decide (plusYears acquired 3 < today)
    && !current.any (fun d => d.disposition == .rent && forEligible d)

#guard !c_barred (date 2024 5 1) (date 2027 5 1) none
#guard c_barred (date 2024 5 1) (date 2027 5 2) none
#guard c_barred (date 2024 5 1) (date 2027 5 2) (some { disposition := .sell })
#guard !c_barred (date 2024 5 1) (date 2027 5 2) (some { disposition := .rent })

/-! ### (d) and (e): what must be spent -/

/-- What money was spent on. -/
inductive SpendKind where
  | socialServices | educationalServices | economicDevelopmentServices
  | capitalImprovement | rentReduction
  | other
  deriving DecidableEq, Repr

structure Expenditure where
  kind : SpendKind
  amount : Cents
  /-- "for eligible persons in the county in which the property is located". -/
  forEligibleInCounty : Bool := true
  deriving DecidableEq, Repr

/-- The spending (d) and (e)(3) count. -/
def qualifyingSpending (es : List Expenditure) : Cents :=
  ((es.filter fun e => e.forEligibleInCounty && e.kind != .other).map (·.amount)).sum

#guard qualifyingSpending [⟨.rentReduction, 100, true⟩, ⟨.other, 50, true⟩,
  ⟨.capitalImprovement, 30, false⟩] == 100

/-- The facts (d) asks about. -/
structure Multifamily where
  /-- "A multifamily rental property" -/
  rental : Bool := true
  dwellingUnits : Nat
  /-- Acquired "using tax-exempt bond financing". -/
  taxExemptBonds : Bool := false
  /-- "the total amount of taxes that would have been imposed on the property"
  in the preceding tax year without the exemption. -/
  precedingTaxes : Cents
  /-- Spending in the preceding tax year. -/
  precedingSpending : List Expenditure := []
  deriving Repr

/-- (d), last sentence: bond-financed acquisitions "after January 1, 1997, and
before December 31, 2001", both days excluded. -/
def d_bondException (acquired : Day) (taxExemptBonds : Bool) : Bool :=
  taxExemptBonds && decide (date 1997 1 1 < acquired) && decide (acquired < date 2001 12 31)

/-- (d): a property of "36 or more dwelling units" may not be exempted in a
subsequent year unless the preceding year's spending was "at least 40 percent"
of those taxes. -/
def s11_182_d (acquired : Day) (exemptedBefore : Bool) (m : Multifamily) : Bool :=
  !(exemptedBefore && m.rental && decide (36 ≤ m.dwellingUnits)
      && !d_bondException acquired m.taxExemptBonds)
    || decide (2 * m.precedingTaxes ≤ 5 * qualifyingSpending m.precedingSpending)

def complex : Multifamily :=
  { dwellingUnits := 36, precedingTaxes := 100_000_00,
    precedingSpending := [⟨.socialServices, 40_000_00, true⟩] }

#guard s11_182_d (date 2002 1 1) true complex
#guard !s11_182_d (date 2002 1 1) true { complex with precedingTaxes := 100_000_01 }
#guard s11_182_d (date 2002 1 1) true { complex with dwellingUnits := 35, precedingSpending := [] }
#guard s11_182_d (date 1997 1 2) true { complex with taxExemptBonds := true, precedingSpending := [] }
#guard !s11_182_d (date 1997 1 1) true { complex with taxExemptBonds := true, precedingSpending := [] }
#guard !s11_182_d (date 2001 12 31) true
  { complex with taxExemptBonds := true, precedingSpending := [] }

/-- How a project was financed, as (e) lists. -/
inductive Financing where
  /-- "qualified 501(c)(3) bonds issued under Section 145". -/
  | qualified501c3Bonds
  /-- "tax-exempt private activity bonds subject to volume cap" -/
  | volumeCapBonds
  | lowIncomeHousingCredits
  | other
  deriving DecidableEq, Repr

/-- A housing project on improved real property. -/
structure Project where
  /-- "constructed after December 31, 2001" -/
  constructed : Day
  financing : List Financing
  limitedPartnership : Bool := false
  /-- Percent of the general partner's interest the organization controls. -/
  generalPartnerPercent : Nat := 0
  /-- (e)(2) -/
  compliesWithDepartment : Bool := true
  /-- "the project's cash flow in the preceding fiscal year as determined by the
  audit" (`a1_cashFlow`). -/
  precedingCashFlow : Cents := 0
  spending : List Expenditure := []
  /-- (e)(3): evidence submitted to the Department. -/
  evidenceToDepartment : Bool := true
  /-- (e)(3): and to the governing body of each exempting taxing unit. -/
  evidenceToEachUnit : Bool := true
  deriving Repr

/-- (e), lead-in: a project "constructed after December 31, 2001, and financed
with" one of the three. -/
def e_applies (p : Project) : Bool :=
  decide (date 2001 12 31 < p.constructed) && p.financing.any (· != .other)

/-- (e)(1): "control 100 percent of the interest in the general partner if the
project is owned by a limited partnership". -/
def e1 (p : Project) : Bool := !p.limitedPartnership || p.generalPartnerPercent == 100

/-- (e)(2) -/
def e2 (p : Project) : Bool := p.compliesWithDepartment

/-- (e)(3): the evidence, of spending "at least 90 percent of the project's cash
flow". -/
def e3 (p : Project) : Bool :=
  p.evidenceToDepartment && p.evidenceToEachUnit
    && decide (9 * p.precedingCashFlow ≤ 10 * qualifyingSpending p.spending)

def taxCreditProject : Project :=
  { constructed := date 2002 1 1, financing := [.lowIncomeHousingCredits],
    precedingCashFlow := 10_000_00, spending := [⟨.rentReduction, 9_000_00, true⟩] }

#guard e_applies taxCreditProject
#guard !e_applies { taxCreditProject with constructed := date 2001 12 31 }
#guard !e_applies { taxCreditProject with financing := [.other] }
#guard e1 taxCreditProject
#guard !e1 { taxCreditProject with limitedPartnership := true, generalPartnerPercent := 99 }
#guard e3 taxCreditProject && !e3 { taxCreditProject with precedingCashFlow := 10_000_01 }

/-! ### (h): relief from (d) and (e)(3) -/

/-- (h)(2): an agreement "with each taxing unit for which the property receives
an exemption". -/
structure SpendingAgreement where
  withEachUnit : Bool := true
  /-- What is to be spent "in each tax year" for the purposes of (d) or (e)(3). -/
  annualSpend : Cents
  deriving DecidableEq, Repr

structure Relief where
  /-- (1)(A): the financer "requires the organization to make payments in lieu
  of taxes to the school district". -/
  paymentsInLieu : Bool := false
  /-- (1)(B): the financer "restricts the amount of rent". -/
  rentRestricted : Bool := false
  agreement : Option SpendingAgreement := none
  /-- "taxes imposed on the property in the tax year preceding the year in which
  the organization acquired the property". -/
  taxesBeforeAcquisition : Cents := 0
  deriving DecidableEq, Repr

/-- (h): (1)(A), (1)(B) or (2). **A choice:** an agreement to spend more than
"an amount equal to" those taxes also serves; see
`CaseLaw.agreementToSpendMore`. -/
def s11_182_h (r : Relief) : Bool :=
  r.paymentsInLieu || r.rentRestricted
    || r.agreement.any fun a =>
      a.withEachUnit && decide (r.taxesBeforeAcquisition ≤ a.annualSpend)

#guard s11_182_h { rentRestricted := true } && !s11_182_h {}
#guard s11_182_h { agreement := some { annualSpend := 500 }, taxesBeforeAcquisition := 500 }
#guard !s11_182_h { agreement := some { annualSpend := 499 }, taxesBeforeAcquisition := 500 }

/-- (e) "In addition to meeting the applicable requirements of Subsections (b)
and (c)", with (h): "Subsections (d) and (e)(3) do not apply". -/
def s11_182_e (r : Relief) (p : Project) : Bool :=
  !e_applies p || (e1 p && e2 p && (s11_182_h r || e3 p))

#guard s11_182_e {} taxCreditProject
#guard s11_182_e { paymentsInLieu := true } { taxCreditProject with spending := [] }
#guard !s11_182_e {} { taxCreditProject with spending := [] }

/-! ### (g), (i), (j), (k) -/

/-- (g): "must annually" both have the audit prepared and deliver the copy. -/
def s11_182_g (a : Audit) : Bool :=
  a.independentAuditor && a.detailedReport && a.toDepartment && a.toChiefAppraiser

#guard s11_182_g {} && !s11_182_g { toChiefAppraiser := false }

/-- (i): a list is due if any property "has been acquired or sold during the
preceding year". -/
def i_listDue (acquiredInYear soldInYear : Nat) : Bool := decide (0 < acquiredInYear + soldInYear)

/-- (i): "by March 31 of the following year"; § 1.06 applies. -/
def i_filedInTime (closed : Holidays) (year : Nat) (filed : Day) : Bool :=
  decide (filed ≤ lastDay closed (date (year + 1) 3 31))

-- March 31, 2029 is a Saturday.
#guard i_listDue 0 1 && !i_listDue 0 0
#guard i_filedInTime noHolidays 2026 (date 2027 3 31)
#guard !i_filedInTime noHolidays 2026 (date 2027 4 1)
#guard i_filedInTime noHolidays 2028 (date 2029 4 2)

/-- (j): the organization must have "received an exemption under that
subsection for the property for any part of the 2003 tax year". `years` are
the tax years in which this organization had it for this property. -/
def s11_182_j (years : List Nat) : Bool := years.contains 2003

#guard s11_182_j [2003, 2004] && !s11_182_j [2004, 2005]

/-- A foreclosure sale, after which the present owner holds the property. -/
structure Foreclosure where
  sale : Day
  /-- The property had the exemption when sold: there is one not to terminate. -/
  exemptAtSale : Bool := true
  /-- Day the owner submits evidence to the chief appraiser. -/
  evidence : Option Day := none
  deriving DecidableEq, Repr

/-- (k): the exemption "does not terminate" on a foreclosure sale if "not later
than the 30th day after the date of the sale" the owner submits evidence of an
owner meeting (b)(1), (2) and (4). It then continues, notwithstanding (j), until
the owner "ceases to qualify the property". -/
def s11_182_k (closed : Holidays) (f : Foreclosure) (owner : Organization) : Bool :=
  f.exemptAtSale && b124 owner
    && f.evidence.any (fun e => decide (e ≤ lastDay closed (f.sale.plus 30)))

-- The 30th day after March 2, 2027 is Thursday, April 1.
#guard s11_182_k noHolidays { sale := date 2027 3 2, evidence := some (date 2027 4 1) } {}
#guard !s11_182_k noHolidays { sale := date 2027 3 2, evidence := some (date 2027 4 2) } {}
#guard !s11_182_k noHolidays { sale := date 2027 3 2, evidence := some (date 2027 3 3) }
  { chdo := false }
#guard !s11_182_k noHolidays
  { sale := date 2027 3 2, exemptAtSale := false, evidence := some (date 2027 3 3) } {}

/-! ### (b)–(k) together -/

/-- Real property claimed under (b). -/
structure HousingProperty where
  title : Title := .legal
  buildsOrRepairs : Bool := true
  /-- (b)(3): the purpose. -/
  plan : Dealing
  /-- (c): what is being offered or done now. -/
  current : Option Dealing := none
  /-- (c): what was being offered or done on January 1 of the tax year
  (§ 11.42(a)). -/
  currentJan1 : Option Dealing := none
  acquired : Day
  /-- Tax years this organization had the (b) exemption for this property. -/
  exemptYears : List Nat
  /-- The owner took it at a foreclosure sale. -/
  foreclosure : Option Foreclosure := none
  multifamily : Option Multifamily := none
  project : Option Project := none
  relief : Relief := {}
  deriving Repr

/-- (d) speaks of "a subsequent tax year": was the property exempted under (b)
before `year`, for this organization or for the owner foreclosed on? -/
def exemptedBefore (p : HousingProperty) (year : Nat) : Bool :=
  p.exemptYears.any (· < year)
    || p.foreclosure.any (fun f => f.exemptAtSale && decide (f.sale.ymd.1 < year))

/-- § 11.42(a): "eligibility for ... an exemption ... for any tax year [is]
determined by a claimant's qualifications on January 1. A person who does not
qualify ... on January 1 of any year may not receive the exemption that year."
§ 11.182 is not among the exceptions, nor in the mid-year list of § 11.42(d).
Here: the property is owned on January 1 and (c) does not bar it that day. The one
way in during the year is § 11.182(k), by which the exemption "continues to apply
... for the remainder of the current tax year" after a foreclosure sale. -/
def s11_42_a (closed : Holidays) (o : Organization) (p : HousingProperty) (year : Nat) : Bool :=
  (decide (p.acquired ≤ date year 1 1)
      || p.foreclosure.any (fun f => f.sale.ymd.1 == year && s11_182_k closed f o))
    && !c_barred p.acquired (date year 1 1) p.currentJan1

/-- The (b) exemption on day `today` of tax year `year`: qualification on January 1
(§ 11.42(a)), then (b), (c), (d) unless (h), (e), (g), and (j) unless (k). The
facts other than `current` are those on January 1 (for a buyer at foreclosure
during the year, those after the sale). (c) is asked again on `today`,
since an exemption in force on January 1 can end during the year (§ 26.10(a);
`CaseLaw.anniversaryMidYear`). **A choice:** after (k) the other conditions still
apply, (b)(3) included, as ceasing "to qualify the property"
(`CaseLaw.conditionsAfterForeclosure`). -/
def realPropertyExempt (closed : Holidays) (o : Organization) (p : HousingProperty)
    (year : Nat) (today : Day) : Bool :=
  s11_42_a closed o p year
    && s11_182_b o p.title p.buildsOrRepairs p.plan
    && !c_barred p.acquired today p.current
    && (s11_182_h p.relief
        || p.multifamily.all (s11_182_d p.acquired (exemptedBefore p year)))
    && p.project.all (s11_182_e p.relief)
    && s11_182_g o.audit
    && (s11_182_j p.exemptYears || p.foreclosure.any (s11_182_k closed · o))

def rentalHouse : HousingProperty :=
  { plan := { disposition := .rent }, current := some { disposition := .rent },
    currentJan1 := some { disposition := .rent },
    acquired := date 2000 6 1, exemptYears := [2003] }

#guard realPropertyExempt noHolidays {} rentalHouse 2027 (date 2027 1 1)
#guard !realPropertyExempt noHolidays {} { rentalHouse with exemptYears := [] } 2027 (date 2027 1 1)
-- § 11.42(a): not owned on January 1, so not for that year; for the next, yes.
#guard !realPropertyExempt noHolidays {} { rentalHouse with acquired := date 2027 6 1 }
  2027 (date 2027 7 1)
#guard realPropertyExempt noHolidays {} { rentalHouse with acquired := date 2027 6 1 }
  2028 (date 2028 1 1)
#guard realPropertyExempt noHolidays {} { rentalHouse with acquired := date 2027 1 1 }
  2027 (date 2027 1 1)
-- barred by (c) on January 1: offering it for rent in July does not restore that year
#guard !realPropertyExempt noHolidays {}
  { rentalHouse with acquired := date 2020 6 1, currentJan1 := none } 2027 (date 2027 7 1)
-- an anniversary during the year, with no rental offered, ends it the day after
#guard realPropertyExempt noHolidays {}
  { rentalHouse with acquired := date 2024 6 1, current := none, currentJan1 := none }
  2027 (date 2027 6 1)
#guard !realPropertyExempt noHolidays {}
  { rentalHouse with acquired := date 2024 6 1, current := none, currentJan1 := none }
  2027 (date 2027 6 2)

def foreclosed : HousingProperty :=
  { rentalHouse with
    acquired := date 2027 3 2
    exemptYears := []
    foreclosure := some { sale := date 2027 3 2, evidence := some (date 2027 3 10) } }

#guard realPropertyExempt noHolidays {} foreclosed 2027 (date 2027 3 15)
-- (d) follows the property to the buyer in the next year.
#guard exemptedBefore foreclosed 2028 && !exemptedBefore foreclosed 2027
-- (c): held since 2000 and neither rented nor offered for rent.
#guard !realPropertyExempt noHolidays {} { rentalHouse with current := none } 2027 (date 2027 1 1)
#guard !realPropertyExempt noHolidays {}
  { rentalHouse with multifamily := some { complex with precedingSpending := [] } }
  2027 (date 2027 1 1)

/-! ### (f): buildings and personal property used in administration -/

inductive AdminProperty where
  | building | tangiblePersonal
  | other
  deriving DecidableEq, Repr

/-- A use of the property by someone other than the organization. -/
structure OtherUse where
  /-- "activities incidental to the organization's use" -/
  incidental : Bool
  /-- "that benefit the beneficiaries of the organization" -/
  benefitsBeneficiaries : Bool
  deriving DecidableEq, Repr

structure Administration where
  kind : AdminProperty
  /-- "owns and uses in the administration of its acquisition, building, repair,
  sale, or rental of property". -/
  ownedAndUsedInAdministration : Bool := true
  otherUses : List OtherUse := []
  /-- Tax years this organization had the (f) exemption for it, for (j). -/
  exemptYears : List Nat := [2003]
  /-- The owner took it at a foreclosure sale, for (k). -/
  foreclosure : Option Foreclosure := none
  deriving DecidableEq, Repr

/-- (f), for an organization `entitled` to a (b) exemption, with (g), and (j)
unless (k). Each other use must be both incidental and of benefit. The facts are
those on January 1 of the tax year (§ 11.42(a)): property first owned and used
later in the year is not "owned and used" here, save that (k) carries the
exemption over to a buyer at foreclosure. -/
def s11_182_f (closed : Holidays) (entitled : Bool) (o : Organization) (p : Administration) : Bool :=
  entitled && p.kind != .other && p.ownedAndUsedInAdministration
    && p.otherUses.all (fun u => u.incidental && u.benefitsBeneficiaries)
    && s11_182_g o.audit
    && (s11_182_j p.exemptYears || p.foreclosure.any (s11_182_k closed · o))

#guard s11_182_f noHolidays true {} { kind := .building, otherUses := [⟨true, true⟩] }
#guard !s11_182_f noHolidays true {} { kind := .building, otherUses := [⟨true, false⟩] }
#guard !s11_182_f noHolidays false {} { kind := .tangiblePersonal }
#guard !s11_182_f noHolidays true {} { kind := .building, exemptYears := [] }

/-! ## 3. § 42.29: attorney's fees -/

/-- The exemption whose denial was protested. -/
inductive DeniedExemption where
  /-- § 11.17, cemeteries. -/
  | s11_17
  /-- § 11.22, disabled veterans. -/
  | s11_22
  /-- § 11.23, miscellaneous exemptions. -/
  | s11_23
  /-- § 11.231, nonprofit community business organizations. -/
  | s11_231
  /-- § 11.24, historic sites. -/
  | s11_24
  /-- Any other, §§ 11.11 and 11.182 among them. -/
  | other
  deriving DecidableEq, Repr

/-- The subsection of § 25.25 the motion was filed under. -/
inductive MotionKind where
  | c | c1 | d | h
  deriving DecidableEq, Repr

/-- The appeal to court. -/
inductive FeeAppeal where
  /-- "under Section 42.25": excessive appraisal. -/
  | excessive
  /-- Under § 42.26: unequal appraisal. -/
  | unequal
  /-- "of a determination of an appraisal review board on a motion filed under
  Section 25.25". -/
  | motion2525 (kind : MotionKind)
  /-- "of a protest of the denial in whole or in part of an exemption". -/
  | exemptionDenial (e : DeniedExemption)
  /-- From the chief appraiser's own correction under § 25.25(b). -/
  | correction2525b
  | other
  deriving DecidableEq, Repr

/-- (a): the appeals that carry fees. **A choice:** a (c-1) motion or a joint (h)
motion is "a motion filed under Section 25.25" too; see
`CaseLaw.feesOnOtherMotions`. A (b) correction involves no motion:
`CaseLaw.feesForAppraiserCorrection_ruling`. -/
def a_covered : FeeAppeal → Bool
  | .excessive | .unequal | .motion2525 _ => true
  | .exemptionDenial e => e != .other
  | .correction2525b | .other => false

#guard a_covered (.exemptionDenial .s11_231) && !a_covered (.exemptionDenial .other)
#guard a_covered (.motion2525 .d) && !a_covered .correction2525b

/-- (a)(1)–(2): "may not exceed the greater of: (1) $15,000; or (2) 20 percent"
of the reduction in tax liability. -/
def a_limit (reduction : Cents) : Cents := max 15_000_00 (reduction / 5)

/-- (b)(1)–(2): "Notwithstanding Subsection (a), ... may not exceed the lesser
of: (1) $100,000; or (2) the total amount" of the reduction. -/
def b_limit (reduction : Cents) : Cents := min 100_000_00 reduction

/-- The most that may be awarded under (a) and (b) together. -/
def feeLimit (reduction : Cents) : Cents := min (a_limit reduction) (b_limit reduction)

#guard feeLimit 0 == 0 && feeLimit 10_000_00 == 10_000_00 && feeLimit 50_000_00 == 15_000_00
#guard feeLimit 200_000_00 == 40_000_00 && feeLimit 900_000_00 == 100_000_00

/-- One tax year's appeal. -/
structure Appeal where
  kind : FeeAppeal
  prevails : Bool
  /-- The owner asks for fees. -/
  requested : Bool := true
  reasonableFees : Cents
  /-- The owner's tax liability before the appeal and as a result of it. -/
  liabilityBefore : Cents
  liabilityAfter : Cents
  deriving DecidableEq, Repr

/-- "the total amount by which the property owner's tax liability is reduced as
a result of the appeal". -/
def reduction (a : Appeal) : Cents := a.liabilityBefore - a.liabilityAfter

/-- (a): "A property owner who prevails ... may be awarded reasonable
attorney's fees", within the limits. The words "may be awarded" are read as the
owner's entitlement: `CaseLaw.feesMandatory_ruling`. -/
def award (a : Appeal) : Cents :=
  if a_covered a.kind && a.prevails && a.requested then
    min a.reasonableFees (feeLimit (reduction a))
  else 0

/-- One suit covering several tax years: each year's appeal is limited by
itself. `CaseLaw.feesPerTaxYear_ruling`. -/
def awardForYears (years : List Appeal) : Cents := (years.map award).sum

def overAppraised : Appeal :=
  { kind := .excessive, prevails := true, reasonableFees := 20_000_00,
    liabilityBefore := 80_000_00, liabilityAfter := 30_000_00 }

#guard award overAppraised == 15_000_00
#guard award { overAppraised with reasonableFees := 9_000_00 } == 9_000_00
#guard award { overAppraised with liabilityAfter := 80_000_00 } == 0
#guard award { overAppraised with prevails := false } == 0
#guard award { overAppraised with requested := false } == 0
#guard awardForYears [overAppraised, overAppraised] == 30_000_00

/-! ## 4. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "11.11"), (.TX, "11.182"), (.TX, "42.29"), (.TX, "11.18"), (.TX, "11.17"), (.TX, "11.22"),
   (.TX, "11.23"), (.TX, "11.231"), (.TX, "11.24"), (.TX, "11.42"), (.TX, "11.43"), (.TX, "25.19"),
   (.TX, "25.25"), (.TX, "42.01"), (.TX, "42.25"), (.TX, "42.26"), (.TX, "1.06"), (.ED, "61.003"),
   (.HS, "301.031"), (.TX, "11.421"), (.TX, "11.422"), (.TX, "11.434"), (.TX, "11.435"),
   (.TX, "11.436"), (.TX, "26.10")]

#guard citesExist cites

/-! ### § 11.11 -/

/-- **County school farm and grazing land is always taxed**, whatever its use. -/
theorem county_school_always_taxed (t : TaxPurpose) (p : PublicProperty)
    (h : c_taxable p.land = true) : taxable t p = true := by
  simp [taxable, h]

/-- **The county pays the whole tax**, from the land's revenue and then the
general fund. -/
theorem county_pays_all (revenue taxes : Nat) :
    (c_payment revenue taxes).1 + (c_payment revenue taxes).2 = taxes := by
  show min revenue taxes + (taxes - revenue) = taxes
  omega

/-- **The bare fact of another use does not matter to (a)**: no exclusivity is
asked (an assumed reading, see `CaseLaw.publicUseNeedNotBeExclusive`). The
particular uses (d) names, the unrelated lease and the private housing, are
separate fields and do defeat it for agency property (`leasedAgencyLand`). -/
theorem a_ignores_other_use (p : PublicProperty) (x : Bool) :
    a_exempt { p with alsoUsedOtherwise := x } = a_exempt p := rfl

/-- **(d) and (e) give two answers** for university property held for the
institution, neither used for public purposes nor let. -/
theorem d_and_e_give_two_answers :
    ∃ p : PublicProperty, d_taxable p = true ∧ e_exempt p = true :=
  ⟨universityTract, by decide⟩

/-- **(b) and (e) give two answers** for Permanent University Fund land. -/
theorem b_and_e_give_two_answers :
    ∃ p : PublicProperty, b_taxable p.land .county = true ∧ e_exempt p = true :=
  ⟨{ universityTract with land := .permanentUniversityFund }, by decide⟩

/-- **The two readings of (e)'s "or" differ** when there is one letting but not
the other. -/
theorem e_readings_differ :
    ∃ p : PublicProperty, e_exempt p = false ∧ e_exemptLiteral p = true :=
  ⟨{ universityTract with lease := some { unrelatedPurpose := true } }, by decide⟩

/-- **The reading chosen is the narrower one**: what it exempts is exempt on the
literal reading too. -/
theorem e_chosen_is_narrower (p : PublicProperty) (h : e_exempt p = true) :
    e_exemptLiteral p = true := by
  simp only [e_exempt, e_exemptLiteral, Bool.and_eq_true, Bool.not_eq_true',
    Bool.or_eq_false_iff, Bool.or_eq_true] at h ⊢
  exact ⟨h.1, Or.inl h.2.1⟩

/-- **A contested bequest can fall between (e)(2)'s two sentences**: after the
determination and before vesting, neither taxed to the estate nor exempt. -/
theorem contested_bequest_gap :
    ∃ (b : Bequest) (d : Day), b.contested = true ∧ e_assessedToEstate b d = false ∧
      e_bequestExempt b d = false :=
  ⟨{ bequest with contested := true, determination := some (date 2027 4 1),
                  vesting := some (date 2027 6 1) }, date 2027 5 1, by decide⟩

/-- **Both sentences of (j) can apply to one portion.** -/
theorem j_sentences_overlap :
    ∃ p : TxdotPortion, j_publicSentence p = true ∧ j_commercialSentence p = true :=
  ⟨{ tollLane with commercialPurpose := true }, by decide⟩

/-! ### § 11.182 -/

/-- **(c) bars nothing through the third anniversary.** -/
theorem c_open_through_anniversary (acquired today : Day) (cur : Option Dealing)
    (h : today ≤ plusYears acquired 3) : c_barred acquired today cur = false := by
  have : ¬ plusYears acquired 3 < today := Nat.not_lt.mpr h
  simp [c_barred, this]

/-- **Not owned on January 1, not exempt that year** (§ 11.42(a)), unless it came
through a foreclosure sale (k). -/
theorem not_owned_january_1 (closed : Holidays) (o : Organization) (p : HousingProperty)
    (year : Nat) (today : Day) (h : date year 1 1 < p.acquired) (hf : p.foreclosure = none) :
    realPropertyExempt closed o p year today = false := by
  have : ¬ p.acquired ≤ date year 1 1 := Nat.not_le.mpr h
  simp [realPropertyExempt, s11_42_a, this, hf]

/-- **(h) relieves from spending, not from the rest of (e)**: a partnership
project without the whole general partner interest is not saved. -/
theorem h_does_not_cure_control (r : Relief) (p : Project) (ha : e_applies p = true)
    (h : e1 p = false) : s11_182_e r p = false := by
  simp [s11_182_e, ha, h]

/-- **An organization that did not have it in 2003 gets it only through a
foreclosure** (j), (k). -/
theorem no_new_claimants (closed : Holidays) (o : Organization) (p : HousingProperty)
    (year : Nat) (today : Day) (h : s11_182_j p.exemptYears = false) (hf : p.foreclosure = none) :
    realPropertyExempt closed o p year today = false := by
  simp [realPropertyExempt, h, hf]

/-- **No audit, no exemption**, under (b) or (f). -/
theorem audit_needed (closed : Holidays) (o : Organization) (p : HousingProperty) (year : Nat)
    (today : Day) (entitled : Bool) (a : Administration) (h : s11_182_g o.audit = false) :
    realPropertyExempt closed o p year today = false
      ∧ s11_182_f closed entitled o a = false := by
  simp [realPropertyExempt, s11_182_f, h]

/-! ### § 42.29 -/

/-- **The limit never passes the saving or $100,000.** -/
theorem feeLimit_bounds (r : Cents) : feeLimit r ≤ r ∧ feeLimit r ≤ 100_000_00 := by
  unfold feeLimit b_limit
  exact ⟨Nat.le_trans (Nat.min_le_right _ _) (Nat.min_le_right _ _),
    Nat.le_trans (Nat.min_le_right _ _) (Nat.min_le_left _ _)⟩

/-- **The limit in four bands**: the whole saving to $15,000; $15,000 to a
saving of $75,000; 20 percent to $500,000; then $100,000. -/
theorem feeLimit_bands (r : Nat) :
    feeLimit r =
      if r ≤ 15_000_00 then r
      else if r ≤ 75_000_00 then 15_000_00
      else if r ≤ 500_000_00 then r / 5
      else 100_000_00 := by
  show min (max 15_000_00 (r / 5)) (min 100_000_00 r) = _
  split
  · omega
  · split
    · omega
    · split <;> omega

/-- **No tax saved, no fees**, however the appeal ends. -/
theorem no_saving_no_fees (a : Appeal) (h : a.liabilityBefore ≤ a.liabilityAfter) :
    award a = 0 := by
  have hr : reduction a = 0 := Nat.sub_eq_zero_of_le h
  have hl : feeLimit 0 = 0 := by decide
  simp only [award, hr, hl, Nat.min_zero]
  split <;> rfl

/-- **Winning back a § 11.11 or § 11.182 exemption carries no fees** under this
head: neither is on the list. -/
theorem no_fees_for_these_exemptions (a : Appeal) (h : a.kind = .exemptionDenial .other) :
    award a = 0 := by
  simp [award, a_covered, h]

/-! ### Questions for case law

Proved by `sorry` on purpose where unanswered: see `OpenQuestion` in
`TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `a_exempt`, `a_ignores_other_use`. Courts of appeals are split. No
exclusive use is asked by *Tarrant Appraisal Dist. v. Tarrant Reg'l Water
Dist.*, 547 S.W.3d 917, 925-27 (Tex. App.—Fort Worth 2018), which overruled
that court's contrary reading. Contra *Grand Prairie Hosp. Auth. v. Dallas Cnty.
Appraisal Dist.*, 730 S.W.2d 849, 850-51 (Tex. App.—Dallas 1987, writ ref'd
n.r.e.). -/
def publicUseNeedNotBeExclusive : OpenQuestion where
  sections := [(.TX, "11.11")]
  question := "§ 11.11(a) exempts public property 'used for public purposes'. Must the property be \
    used exclusively for public purposes?"
  assumed := "No: that it is used for public purposes is enough (`a_exempt`). Courts of appeals \
    disagree: Tarrant Appraisal Dist. v. Tarrant Reg'l Water Dist. (Fort Worth 2018) asks no \
    exclusive use; Grand Prairie Hosp. Auth. v. Dallas Cnty. Appraisal Dist. (Dallas 1987, writ \
    ref'd n.r.e.) asks it."

theorem publicUseNeedNotBeExclusive_settled : Settled publicUseNeedNotBeExclusive := sorry

/-- `awardForYears`. -/
def feesPerTaxYear : OpenQuestion where
  sections := [(.TX, "42.29")]
  question := "When one suit covers several tax years, is there one § 42.29 fee limit or one for \
    each year's appeal?"
  assumed := "One for each tax year (`awardForYears`)."

def feesPerTaxYear_ruling : Ruling feesPerTaxYear where
  citation := "Atascosa Cnty. Appraisal Dist. v. Tymrak, 858 S.W.2d 335, 337 (Tex. 1993)"
  opinion := 1746135
  court := .highest
  words := "we conclude that section 42.29 authorizes the award of attorney’s fees for each tax \
    year at issue in a multiple-year property tax case."
  holding := "An 'appeal' for § 42.29 concerns one tax year, so the limit applies to each year."
  changed := false
  currency := "The opinion read the text before 1991, whose limit was the greater of $5,000 or 20 \
    percent of the taxes in dispute. The limits have changed since; the section still speaks of \
    an appeal and of the reduction 'as a result of the appeal'."

/-- `award`. -/
def feesMandatory : OpenQuestion where
  sections := [(.TX, "42.29")]
  question := "§ 42.29(a) says a prevailing owner 'may be awarded reasonable attorney's fees'. May \
    the court refuse them?"
  assumed := "No: a prevailing owner who asks is awarded reasonable fees within the limits \
    (`award`)."

def feesMandatory_ruling : Ruling feesMandatory where
  citation := "Aaron Rents, Inc. v. Travis Cent. Appraisal Dist., 212 S.W.3d 665, 676 (Tex. \
    App.—Austin 2006, no pet.) (op. on reh'g)"
  opinion := 9734729
  court := .appeals
  words := "we hold that, upon request by a prevailing party under section 42.25, an award of \
    reasonable attorney’s fees is mandatory under section 42.29."
  holding := "The award is mandatory on request (decided for an excessive-appraisal appeal). \
    Martinez v. Dallas Cent. Appraisal Dist., 339 S.W.3d 184 (Tex. App.—Dallas 2011) follows it. \
    The file applies the same words to every appeal (a) lists."
  changed := false
  currency := "The section was amended in 2009 and 2013 and now lists more kinds of appeal; \
    'may be awarded' is still there. No decision of the Supreme Court of Texas on the point was \
    found on disk."

/-- `a_covered`. -/
def feesForAppraiserCorrection : OpenQuestion where
  sections := [(.TX, "42.29"), (.TX, "25.25")]
  question := "Does an owner who prevails in an appeal about a correction the chief appraiser made \
    under § 25.25(b) recover fees under § 42.29(a)?"
  assumed := "No: there is no motion under § 25.25 (`a_covered`)."

def feesForAppraiserCorrection_ruling : Ruling feesForAppraiserCorrection where
  citation := "Willacy Cnty. Appraisal Dist. v. Sebastian Cotton & Grain, Ltd., 555 S.W.3d 29, \
    54 (Tex. 2018)"
  opinion := 6109716
  court := .highest
  words := "we hold that Sebastian is not entitled to attorney's fees in its appeal of WCAD's \
    section 25.25(b) correction as to ownership of the grain."
  holding := "Fees under the § 25.25 clause of § 42.29(a) need an appeal of an action begun by a \
    motion; a (b) correction involves neither a motion nor a board determination."
  changed := false
  currency := "§ 42.29 has not been amended since the opinion. § 25.25 has; (b) still speaks of \
    the chief appraiser changing the roll, with no motion."

/-- `a_covered` for `.motion2525 .c1` and `.h`. The Willacy opinion speaks of
motions "under section 25.25(c) or (d)" in a case about (b). -/
def feesOnOtherMotions : OpenQuestion where
  sections := [(.TX, "42.29"), (.TX, "25.25")]
  question := "Do fees reach an appeal of a determination on a § 25.25(c-1) motion or a joint \
    motion under § 25.25(h)?"
  assumed := "Yes: each is 'a motion filed under Section 25.25' (`a_covered`)."

def feesOnOtherMotions_statute : StatuteAnswer feesOnOtherMotions where
  citation := "Tex. Tax Code § 42.29(a)"
  code := .TX
  sect := "42.29"
  words := "in an appeal to the court of a determination of an appraisal review board on a motion \
    filed under Section 25.25"
  holding := "Yes. A (c-1) motion and a joint motion under (h) are both motions filed under § 25.25, and \
    § 42.29(a) draws no distinction among them."
  changed := false

/-- `e_exempt`, `e_readings_differ`. -/
def higherEdEitherLetting : OpenQuestion where
  sections := [(.TX, "11.11")]
  question := "§ 11.11(e) exempts property that 'is not rented or leased' to an unrelated business \
    'or is not rented or leased' for private housing. Does either letting alone end the exemption?"
  assumed := "Yes: the property must have neither (`e_exempt`)."

theorem higherEdEitherLetting_settled : Settled higherEdEitherLetting := sorry

/-- `taxable`, `d_and_e_give_two_answers`. -/
def higherEdNotInPublicUse : OpenQuestion where
  sections := [(.TX, "11.11")]
  question := "Is property held for an institution of higher education, not let and not used for \
    public purposes, exempt under § 11.11(e) though § 11.11(d) calls state property not so used \
    taxable?"
  assumed := "Yes: (e) controls (`taxable`)."

theorem higherEdNotInPublicUse_settled : Settled higherEdNotInPublicUse := sorry

/-- `taxable`, `b_and_e_give_two_answers`. -/
def universityFundHeldForHigherEd : OpenQuestion where
  sections := [(.TX, "11.11")]
  question := "Permanent University Fund land is held for institutions of higher education. Is it \
    taxable for county purposes under § 11.11(b) despite § 11.11(e), including the sentences that \
    exempt an institution's mineral interests from all ad valorem taxes and bequeathed property?"
  assumed := "Yes: (b) controls (`taxable`, `taxableBequeathed`)."

theorem universityFundHeldForHigherEd_settled : Settled universityFundHeldForHigherEd := sorry

/-- `e_assessedToEstate`, `e_bequestExempt`, `contested_bequest_gap`. -/
def contestedBequestBeforeVesting : OpenQuestion where
  sections := [(.TX, "11.11")]
  question := "Under § 11.11(e)(2), who is taxed, if anyone, between the final determination of a \
    contested bequest and the property's vesting in the institution?"
  assumed := "Neither rule applies: not assessed to the estate as such, and not yet exempt."

theorem contestedBequestBeforeVesting_settled : Settled contestedBequestBeforeVesting := sorry

/-- `j_publicProperty`, `j_sentences_overlap`. -/
def txdotCommercialOperator : OpenQuestion where
  sections := [(.TX, "11.11")]
  question := "A private entity operating a leased state highway or rail facility to provide \
    transportation may also do so for a commercial purpose. Which sentence of § 11.11(j) governs?"
  assumed := "The second: the part is not exempt (`j_publicProperty`)."

theorem txdotCommercialOperator_settled : Settled txdotCommercialOperator := sorry

/-- `owns`. Willacy describes AHF-Arbors at Huntsville I, LLC v. Walker Cnty.
Appraisal Dist., 410 S.W.3d 831 (Tex. 2012), as holding equitable title enough
for Property Tax Code exemptions; AHF-Arbors itself is not among the opinions on
disk, so the stub stays. -/
def equitableTitleOwns : OpenQuestion where
  sections := [(.TX, "11.182")]
  question := "Does an organization with only equitable title 'own' the property under \
    § 11.182(b)?"
  assumed := "Yes (`owns`)."

def equitableTitleOwns_ruling : Ruling equitableTitleOwns where
  citation := "AHF-Arbors at Huntsville I, LLC v. Walker Cnty. Appraisal Dist., 410 S.W.3d 831 (Tex. \
    2012)"
  opinion := 9810729
  court := .highest
  words := "We hold that equitable title is sufficient ... Accordingly, we hold that a CHDO’s \
    equitable ownership of property qualifies for an exemption under Section 11.182(b)."
  holding := "Yes. A community housing development organization with equitable title 'owns' the property \
    for § 11.182(b). Reaffirmed in Galveston CAD v. TRQ Captain's Landing, 423 S.W.3d 374 \
    (Tex. 2014)."
  changed := false
  currency := "11.182 was last amended in 2013 (eff. Jan. 1, 2014), after AHF-Arbors; the 'it owns' \
    language of (b) remains."

/-- `c_barred`. -/
def anniversaryMidYear : OpenQuestion where
  sections := [(.TX, "11.182"), (.TX, "11.42"), (.TX, "26.10")]
  question := "When the third anniversary of § 11.182(c) falls within a tax year and no rental is \
    offered, does the exemption end that day or only for later tax years, § 11.42(a) determining \
    eligibility for a year by the qualifications on January 1?"
  assumed := "It ends the day after the anniversary (`c_barred` on `today`), as § 26.10(a) \
    contemplates for an exemption that applied on January 1."

theorem anniversaryMidYear_settled : Settled anniversaryMidYear := sorry

/-- `e_assessedToEstate`. -/
def dayOfFinalDetermination : OpenQuestion where
  sections := [(.TX, "11.11")]
  question := "§ 11.11(e)(2) assesses a contested bequest to the estate 'until the final \
    determination' of its disposition is made. Is the day of the determination within that?"
  assumed := "No (`e_assessedToEstate`)."

theorem dayOfFinalDetermination_settled : Settled dayOfFinalDetermination := sorry

/-- `j_commercialSentence`. -/
def commercialSentenceOwner : OpenQuestion where
  sections := [(.TX, "11.11")]
  question := "The second sentence of § 11.11(j) taxes any part of a facility, rail system or state \
    highway let to a private entity for a commercial purpose, without naming an owner. Does it \
    reach property the Texas Department of Transportation does not own?"
  assumed := "No: like the first sentence it concerns the department's (`j_commercialSentence`)."

theorem commercialSentenceOwner_settled : Settled commercialSentenceOwner := sorry

/-- `noticeTo`. -/
def fundLandNotice : OpenQuestion where
  sections := [(.TX, "11.11")]
  question := "For Permanent University Fund land that a state agency or institution owns, \
    § 11.11(b) sends the § 25.19 notice to the comptroller and § 11.11(d) to the agency. Which \
    receives it and appears?"
  assumed := "The comptroller (`noticeTo`)."

theorem fundLandNotice_settled : Settled fundLandNotice := sorry

/-- `realPropertyExempt`. -/
def conditionsAfterForeclosure : OpenQuestion where
  sections := [(.TX, "11.182")]
  question := "§ 11.182(k) asks that the new owner meet (b)(1), (2) and (4), and continues the \
    exemption until the owner 'ceases to qualify the property'. Must the property also still meet \
    (b)(3), (c), (d), (e) and (g)?"
  assumed := "Yes (`realPropertyExempt`)."

theorem conditionsAfterForeclosure_settled : Settled conditionsAfterForeclosure := sorry

/-- `s11_182_h`. -/
def agreementToSpendMore : OpenQuestion where
  sections := [(.TX, "11.182")]
  question := "§ 11.182(h)(2) asks for an agreement to spend 'an amount equal to' the earlier \
    taxes. Does an agreement to spend more qualify?"
  assumed := "Yes (`s11_182_h`)."

theorem agreementToSpendMore_settled : Settled agreementToSpendMore := sorry

end CaseLaw

end TxLaw.Rules.TX.PropertyExemptionsAndFees
