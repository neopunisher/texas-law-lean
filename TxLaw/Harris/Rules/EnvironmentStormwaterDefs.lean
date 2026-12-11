import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 36, Subchapter 36C, Part A: general provisions and definitions

The *Regulations of Harris County, Texas for Stormwater Quality Management*
(orders of 8-21-2001 through 8-29-2023), Part A: authority, area, construction,
abrogation, remedies, access (§§ 1.01–1.07) and the 56 definitions of § 2.
Written from the text in `data/derived/harris/text.jsonl`.

1. **Types** – agencies, permits, notices, parcels, uses, facilities.
2. **The text, clause by clause** – each definition as a predicate or a
   constructor, doc-commented with the provision it encodes.
3. **Statements and proofs** – what follows from the definitions, and where
   they leave gaps or overlap.

**Units.** Areas are `Nat` in *hundredths of an acre* (`5_00` is 5 acres);
rainfall in *hundredths of an inch* (`10` is 0.1 inch); time in hours; impervious
cover in whole percent.

**Choices.** Several definitions incorporate outside documents (40 CFR 122.2,
122.26(b)(14), 42 U.S.C. § 11023, Texas Property Code chs. 202–205). Their
content is not in the data, so each is a Bool field the caller supplies ("is
this facility subject to the toxic release inventory program?"), named where it
is used.

Findings stated as theorems: a lot with two single-unit houses is neither
single-family (one building) nor multi-family (three units) (`two_houses_gap`);
Type 1 and Type 2 facilities never overlap (`type1_type2_disjoint`), but a
facility the county finds "contributing a substantial pollutant loading" is
Type 1 if industrial and Type 2 otherwise, so the label turns on a word the
text does not define (`substantial_loading_splits`); the exceptions of § 2.23
mean a five-acre parcel can be developed with up to 20% impervious cover per
lot without any SWQ Permit (`low_cover_subdivision_exempt`), and a change to a
commercial use undoes the first exception (`commercial_change_undoes_exception`);
the 2001 cut-off date in § 2.39 makes only later additions count
(`old_pavement_never_counts`). § 1.01 cites Local Government Code ch. 573,
which the corpus confirms applies to a county of 2.8 million or more and caps
civil penalties at $1,000 a day (see `cites`).

This is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.EnvironmentStormwaterDefs

open TxLaw.Rules

/-! ## 1. Types -/

/-- Bodies and offices the definitions name. -/
inductive Body where
  /-- § 2.16: the United States Environmental Protection Agency or a successor. -/
  | EPA
  /-- § 2.49: the Texas Commission on Environmental Quality or a successor. -/
  | TCEQ
  /-- § 2.17: Harris County Pollution Control Services Department. -/
  | PCS
  /-- § 2.11: the County Engineer or the employee designated to perform a task. -/
  | countyEngineer
  /-- § 2.44: the person the County Engineer designates to approve SWQMPs. -/
  | stormwaterQualityEngineer
  /-- § 2.30: the Engineering Department office responsible for SWQ Permit approval. -/
  | oneStopShop
  /-- § 2.18: the person Commissioners Court appoints to hold hearings. -/
  | hearingExaminer
  | commissionersCourt
  | countyAttorney
  deriving DecidableEq, Repr

/-- The discharge permit programs (§§ 2.28–2.29, 2.50–2.51). -/
inductive Program where
  /-- § 2.28: the National Pollutant Discharge Elimination System. -/
  | NPDES
  /-- § 2.50: the Texas Pollutant Discharge Elimination System, assumed by the
  state from the EPA under 33 U.S.C. § 1342(b). -/
  | TPDES
  deriving DecidableEq, Repr

/-- § 2.29: an NPDES permit is issued by the EPA (or by the state under
§ 1342(b)); § 2.51: a TPDES permit is issued by the TCEQ. -/
def Program.issuer : Program → Body
  | .NPDES => .EPA
  | .TPDES => .TCEQ

/-- §§ 2.29, 2.51: either kind of permit may be "individual, group, or general". -/
inductive Coverage where
  | individual | group | general
  deriving DecidableEq, Repr

/-- Written submissions to the TCEQ or EPA (§§ 2.25–2.27). -/
inductive Notice where
  /-- § 2.26: Notice of Intent — an applicant requests coverage under a water
  quality permit. -/
  | NOI
  /-- § 2.25: Notice of Change — required of a general-permit permittee whose
  NOI must be corrected or changed. -/
  | NOC
  /-- § 2.27: Notice of Termination — a permittee requests termination of coverage. -/
  | NOT
  deriving DecidableEq, Repr

/-- § 2.25: an NOC presupposes a submitted NOI under a *general* permit. -/
def Notice.requiresPriorNOI : Notice → Bool
  | .NOC | .NOT => true
  | .NOI => false

/-- Certificates and forms of § 2 and who issues or signs them. -/
inductive Certificate where
  /-- § 2.03: a form supplied and approved by the County Engineer certifying
  that the Stormwater Quality Features are completed and ready to use. -/
  | asBuilt
  /-- § 2.05: issued by the County Engineer; the site complies as of a date. -/
  | compliance
  /-- § 2.06: issued by the County Engineer; the site does not comply as of a
  date; advises that legal action may be taken; may be filed in the Real
  Property Records. -/
  | nonCompliance
  /-- § 2.07: a form approved and provided by the County Engineer, certifying
  the owner or operator complies with the Regulations and its SWQMP. -/
  | properOperation
  /-- § 2.20: signed by the facility operator, submitted to and approved by the
  County Engineer. -/
  | industrialActivity
  deriving DecidableEq, Repr

/-- Who issues (or signs) each certificate: `true` when the County Engineer is
the issuer, `false` when the owner, operator or their engineer completes a
County Engineer form. -/
def Certificate.issuedByCountyEngineer : Certificate → Bool
  | .compliance | .nonCompliance => true
  | .asBuilt | .properOperation | .industrialActivity => false

/-- § 2.06: only a Certificate of Non-compliance is said to be fileable in the
Real Property Records. -/
def Certificate.mayBeRecorded : Certificate → Bool
  | .nonCompliance => true
  | _ => false

/-- § 2.06: a Certificate of Non-compliance "advises that legal action may be
taken against the property owner". -/
def Certificate.warnsOfLegalAction : Certificate → Bool
  | .nonCompliance => true
  | _ => false

/-- Kinds of control (§§ 2.04, 2.24, 2.48). -/
inductive Control where
  /-- § 2.48: a structure or vegetative practice generally designed to reduce
  pollutant levels in stormwater runoff. -/
  | structural
  /-- § 2.24: a maintenance or operational practice designed to prevent or
  reduce stormwater contact with pollution-causing activities. -/
  | nonStructural
  deriving DecidableEq, Repr

/-- § 2.04: best management practices are scheduling of activities,
maintenance procedures, the creation of structural and non-structural controls,
"and other management practices". -/
inductive BMP where
  | scheduling | maintenanceProcedure | control (c : Control) | other
  deriving DecidableEq, Repr

/-- § 2.45: Stormwater Quality Features are devices or structures created using
BMPs, so a feature is a *structural* BMP. -/
def BMP.makesFeature : BMP → Bool
  | .control .structural => true
  | _ => false

/-- § 2.33: who is a person. -/
inductive PersonKind where
  | individual | corporation | organization | governmentalEntity | businessTrust
  | partnership | association | agentOrEmployee | otherLegalEntity
  deriving DecidableEq, Repr

/-- § 2.33: every kind listed is a person (the list ends "or any other legal entity"). -/
def PersonKind.isPerson (_ : PersonKind) : Bool := true

/-- § 2.36 and Part B § 1.06(5): who may own and maintain Stormwater Quality
Features. A property owners' association is "one option". -/
inductive MaintenanceParty where
  /-- A municipal utility district, public utility district, water control and
  improvement district, fresh water supply district, or other utility or water
  district created under state law. -/
  | district
  /-- § 2.36: an association of owners under Texas Property Code chs. 202–205. -/
  | propertyOwnersAssociation
  | individualOwners
  deriving DecidableEq, Repr

/-- § 2.34: the listed pollutants. -/
inductive Pollutant where
  | dredgedSoil | solidWaste | incineratorResidue | sewage | garbage | sewageSludge
  | filterBackwash | munitions | chemicalWastes | biologicalMaterials
  | radioactiveMaterials | heat | wreckedEquipment | rock | sand | cellarDirt
  | industrialWaste | municipalWaste | agriculturalWaste
  deriving DecidableEq, Repr

/-- § 2.34: the listed matter is a pollutant only when "discharged into the MS4
or any waters in the state, or waters of the United States". -/
def isPollutant (_ : Pollutant) (dischargedToMS4OrWaters : Bool) : Bool :=
  dischargedToMS4OrWaters

/-! ## 2. The text, clause by clause -/

/-! ### § 1: In general -/

/-- § 1.01: these Regulations "may be amended at any time by a majority of
Commissioners Court as approved by the appropriate federal authorities".
`members` is the court's membership, which the text does not give. -/
def amendmentValid (members votesFor : Nat) (federalApproval : Bool) : Bool :=
  decide (votesFor * 2 > members) && federalApproval

/-- § 1.02: the Regulations apply in all unincorporated areas of Harris County. -/
def applies (inHarrisCounty unincorporated : Bool) : Bool := inHarrisCounty && unincorporated

/-- § 2.54: unincorporated means not within an incorporated city, town or village. -/
def unincorporatedArea (inHarrisCounty inCityTownOrVillage : Bool) : Bool :=
  inHarrisCounty && !inCityTownOrVillage

/-- § 1.04: how a word of obligation reads. "Shall" is mandatory. -/
inductive Modal where
  | shall | may | should
  deriving DecidableEq, Repr

/-- § 1.04: "The word "shall" is mandatory and not discretionary". The text
says nothing of "should"; it is taken here as not mandatory (a choice). -/
def Modal.mandatory : Modal → Bool
  | .shall => true
  | _ => false

/-- § 1.04: the Code Construction Act (Gov't Code ch. 311) governs "unless an
alternative instruction, definition, or application is contained herein"; the
Regulations are to be liberally construed; masculine includes feminine and vice
versa. Modelled as: a term's meaning is the local one if there is one, else
the Act's. -/
def construe {α : Type} (local_ : Option α) (codeConstructionAct : α) : α :=
  local_.getD codeConstructionAct

/-- § 1.05: where these Regulations and another legal requirement "conflict or
overlap, whichever imposes the more stringent restrictions shall prevail". For
a ceiling (a maximum allowed), the more stringent is the lower. -/
def prevailingCeiling (ours other : Nat) : Nat := min ours other

/-- § 1.05 for a floor (a minimum required): the more stringent is the higher. -/
def prevailingFloor (ours other : Nat) : Nat := max ours other

/-- § 1.06: the remedies are cumulative. Permit action (suspension,
revocation, cancellation or denial) does not bar a civil or criminal penalty,
and a penalty does not bar any other remedy. -/
structure Remedies where
  permitAction : Bool
  civilPenalty : Bool
  criminalPenalty : Bool
  injunction : Bool
  deriving DecidableEq, Repr

/-- § 1.06: any combination of remedies may be sought ("it is within the
discretion of Harris County to seek cumulative remedies"). -/
def remediesAllowed (_ : Remedies) : Bool := true

/-- § 1.07: who may enter any building or premises "at reasonable times" to
inspect or investigate water quality or perform duties. -/
def mayEnter (who : Body) (reasonableTime : Bool) : Bool :=
  reasonableTime && (who == .countyEngineer || who == .PCS)

/-! ### § 2: Definitions -/

/-- § 2.01, 2.10, 2.15, 2.21, 2.40: facts about a structure or a use. -/
structure Use where
  /-- § 2.10: manufacture, storage, transportation, distribution, exchange or
  sale of goods or commodities, for profit or not. -/
  goods : Bool := false
  /-- § 2.10: professional or nonprofessional services. -/
  services : Bool := false
  /-- § 2.10: the sale or lease of real property. -/
  realEstate : Bool := false
  /-- Buildings on the lot or parcel. -/
  buildings : Nat := 1
  /-- Dwelling units in all of them (§ 2.15: independent living facilities with
  non-transient sleeping, cooking and sanitation). -/
  dwellingUnits : Nat := 0
  deriving DecidableEq, Repr

/-- § 2.21: multi-family residential — one or more buildings on a parcel with
an aggregate of three or more dwelling units. -/
def multiFamily (u : Use) : Bool := decide (1 ≤ u.buildings) && decide (3 ≤ u.dwellingUnits)

/-- § 2.40: single-family residential — a lot with one building containing not
more than two dwelling units. -/
def singleFamily (u : Use) : Bool := u.buildings == 1 && decide (1 ≤ u.dwellingUnits) && decide (u.dwellingUnits ≤ 2)

/-- § 2.10: commercial use includes the goods and services activities, real
estate sale or lease, "or the use of property for multi-family residential
purposes". -/
def commercialUse (u : Use) : Bool := u.goods || u.services || u.realEstate || multiFamily u

/-- § 2.01: an accessory structure is non-commercial and of the type typically
associated with a single-family dwelling (garage, carport, barn). -/
def accessoryStructure (commercial typicalOfSingleFamily : Bool) : Bool :=
  !commercial && typicalOfSingleFamily

/-- § 2.02: the applicant is the person required to obtain the permit "or their
agent"; that person "shall be the owner of the real property". -/
def mayApply (isOwner isOwnersAgent : Bool) : Bool := isOwner || isOwnersAgent

/-- § 2.12: development — any man-made change to real estate (buildings,
mining, dredging, filling, grading, paving, excavation, drilling, storage of
equipment or materials) and any activity requiring a subdivision plat or part
of a plat approved by a municipality. -/
def development (manMadeChange requiresPlat partOfMunicipalPlat : Bool) : Bool :=
  manMadeChange || requiresPlat || partOfMunicipalPlat

/-- § 2.13: discharge — introduction of any pollutant, stormwater or other
substance into the MS4 or waters of the United States, or causing, suffering,
allowing or permitting it. -/
def discharge (intoMS4 intoWOTUS : Bool) : Bool := intoMS4 || intoWOTUS

/-- § 2.14: a discharger causes *or threatens to cause* a discharge. -/
def discharger (causes threatens : Bool) : Bool := causes || threatens

/-- § 2.19: impervious surface — an area that does not readily absorb water
(roofs, parking and driveways, compacted or rolled areas not revegetated,
sidewalks, paved recreation areas). -/
def impervious (readilyAbsorbs : Bool) : Bool := !readilyAbsorbs

/-- Who may own or operate an MS4 (§ 2.22). -/
inductive MS4Owner where
  | municipality | harrisCounty | floodControlDistrict | other
  deriving DecidableEq, Repr

/-- § 2.22: an MS4 is man-made conveyances owned or operated by a municipality,
Harris County or the Flood Control District, designed or used for stormwater,
and not used for sewage. -/
def isMS4 (owner : MS4Owner) (manMade forStormwater carriesSewage : Bool) : Bool :=
  owner != .other && manMade && forStormwater && !carriesSewage

/-- § 2.31: a parcel is a lot or contiguous land under common ownership or
control, or part of a larger common plan of development or sale. -/
def sameParcel (contiguousCommonOwnership partOfCommonPlan : Bool) : Bool :=
  contiguousCommonOwnership || partOfCommonPlan

/-- § 2.35: pollution — alteration or contamination of water in the state that
makes it harmful to humans, animals, vegetation, property or public health,
safety or welfare, or impairs its usefulness or enjoyment. -/
def pollution (altersQuality harmful impairsUse : Bool) : Bool :=
  altersQuality && (harmful || impairsUse)

/-- § 2.37: a representative storm event is greater than 0.1 inch and occurs at
least 72 hours after the previous measurable (greater than 0.1 inch) event.
`rain` in hundredths of an inch; `hoursSincePrevious` since the last event of
more than 0.1 inch. -/
def representativeStorm (rain hoursSincePrevious : Nat) : Bool :=
  decide (rain > 10) && decide (hoursSincePrevious ≥ 72)

/-- § 2.38: sewage — primarily organic, biodegradable waste originating as
human, animal or plant waste. -/
def sewage (organicBiodegradable humanAnimalOrPlant : Bool) : Bool :=
  organicBiodegradable && humanAnimalOrPlant

/-- The facts § 2.23 asks about a parcel. -/
structure Parcel where
  /-- Parcel area, hundredths of an acre. -/
  area : Nat
  /-- Undeveloped before the project. -/
  undeveloped : Bool := true
  /-- Undivided (for exception (1)). -/
  undivided : Bool := true
  /-- Exception (1): one single-family dwelling unit and accessory structures only. -/
  oneHomeAndAccessories : Bool := false
  /-- Exception (1) lapses if the use "at any time changes to a commercial use,
  including further subdividing". -/
  changedToCommercial : Bool := false
  /-- Exception (2): a single-family residential subdivision. -/
  sfSubdivision : Bool := false
  /-- (2)(a): the largest impervious cover of any lot, whole percent. -/
  maxLotImperviousPct : Nat := 0
  /-- (2)(b): on-site detention for water quantity is required by the County or HCFCD. -/
  detentionRequired : Bool := false
  /-- (2)(c): every lot fronts on and takes direct access from an existing public road. -/
  allLotsFrontPublicRoad : Bool := false
  /-- Exception (3): built within waters of the United States and not associated
  with subdivisions, roads or other commercial development. -/
  inWOTUSNotCommercial : Bool := false
  /-- Exception (4): no impervious surface on the land disturbed. -/
  noImperviousResult : Bool := false
  deriving DecidableEq, Repr

/-- § 2.23 exception (1). -/
def exc1 (p : Parcel) : Bool :=
  p.undivided && decide (p.area ≥ 5_00) && p.oneHomeAndAccessories && !p.changedToCommercial

/-- § 2.23 exception (2): all three conditions. -/
def exc2 (p : Parcel) : Bool :=
  p.sfSubdivision && decide (p.maxLotImperviousPct ≤ 20) && !p.detentionRequired &&
    p.allLotsFrontPublicRoad

/-- § 2.23: new development — development of an undeveloped parcel of five acres
or larger, "without regard to the amount of land that will actually be
disturbed", except the four listed cases. -/
def newDevelopment (p : Parcel) : Bool :=
  p.undeveloped && decide (p.area ≥ 5_00) &&
    !(exc1 p || exc2 p || p.inWOTUSNotCommercial || p.noImperviousResult)

/-- § 2.39: significant redevelopment — an increase of impervious surface on a
*previously developed* parcel of five acres or more so that the total is one
acre or more; only additions after October 1, 2001 count toward the one acre.
`addedSince2001` in hundredths of an acre. -/
def significantRedevelopment (parcelArea : Nat) (previouslyDeveloped : Bool)
    (addedSince2001 : Nat) : Bool :=
  previouslyDeveloped && decide (parcelArea ≥ 5_00) && decide (addedSince2001 ≥ 1_00)

/-- § 2.41: Stormwater Discharges Associated with Construction Activity —
clearing, grading, excavation, demolition — except disturbance of less than
five acres not part of a larger common plan, and except activities excluded
from NPDES by 40 CFR Part 122 (a fact supplied by the caller). -/
def constructionDischarge (disturbed : Nat) (partOfLargerPlan excludedBy40CFR122 : Bool) : Bool :=
  (decide (disturbed ≥ 5_00) || partOfLargerPlan) && !excludedBy40CFR122

/-- § 2.42: Stormwater Discharges Associated with Industrial Activity — as
defined in 40 CFR 122.26(b)(14), except the activities of subsection (x). The
federal definition is not in the data: `in14` says whether the facility is
within it, `subX` whether its activity is listed in (b)(14)(x). -/
def industrialDischarge (in14 subX : Bool) : Bool := in14 && !subX

/-- § 2.20: an Industrial Activity Certification covers new development or
significant redevelopment at a facility that has, or will have, industrial
permit coverage from EPA or TCEQ. -/
def iacAvailable (newDevOrRedev hasOrWillHaveIndustrialCoverage : Bool) : Bool :=
  newDevOrRedev && hasOrWillHaveIndustrialCoverage

/-- § 2.46: a SWQMP must be prepared by an engineer licensed in Texas in
accordance with Part B, § 2. -/
def validSWQMP (preparedByTexasEngineer followsPartBSec2 : Bool) : Bool :=
  preparedByTexasEngineer && followsPartBSec2

/-- § 2.47: a SWQ Permit means the operator has submitted and obtained approval
of the necessary plans "and given the proper notices". -/
def swqPermitIssuable (plansApproved noticesGiven : Bool) : Bool := plansApproved && noticesGiven

/-- § 2.32: the permittee is the holder of the SWQ Permit. -/
def permittee (holdsSWQPermit : Bool) : Bool := holdsSWQPermit

/-- § 2.43: a SWPPP is a plan required to comply with federal, state or county
rules for construction or industrial stormwater discharges. -/
def swpppRequired (construction industrial : Bool) : Bool := construction || industrial

/-- The facts §§ 2.52–2.53 ask about a facility. -/
structure Facility where
  municipalLandfill : Bool := false
  hazardousWasteTDR : Bool := false
  /-- Subject to 42 U.S.C. § 11023 (toxic release inventory). -/
  toxicReleaseInventory : Bool := false
  industrial : Bool := false
  /-- Harris County has determined (or "believes") the facility contributes a
  substantial pollutant loading to the MS4. -/
  substantialLoading : Bool := false
  deriving DecidableEq, Repr

/-- § 2.52: Type 1 — municipal landfills, hazardous waste treatment, disposal
and recovery facilities, TRI facilities, and any other *industrial* facility the
county determines is contributing a substantial pollutant loading. -/
def type1 (f : Facility) : Bool :=
  f.municipalLandfill || f.hazardousWasteTDR || f.toxicReleaseInventory ||
    (f.industrial && f.substantialLoading)

/-- Type 1 without any county determination (Part D § 1.06: "automatically"). -/
def automaticType1 (f : Facility) : Bool :=
  f.municipalLandfill || f.hazardousWasteTDR || f.toxicReleaseInventory

/-- § 2.53: Type 2 — any facility other than a Type 1 facility (municipal waste
facilities, POTWs, transfer stations, incinerators, any industrial or
commercial facility or category) the county believes is contributing a
substantial pollutant loading. -/
def type2 (f : Facility) : Bool := !type1 f && f.substantialLoading

/-- § 2.55: waters of the United States, reduced to its exclusion: waste
treatment systems, ponds or lagoons designed to meet the Clean Water Act are
never included. `withinFederal` is the rest of the definition (commerce waters,
interstate waters, impoundments, tributaries, adjacent wetlands, 40 CFR 122.2). -/
def watersOfUS (withinFederal treatmentSystem : Bool) : Bool := withinFederal && !treatmentSystem

/-- § 2.56: wetlands are inundated or saturated often and long enough to
support, and normally supporting, a prevalence of hydrophytic vegetation. -/
def wetland (saturatedEnough supportsVegetation : Bool) : Bool := saturatedEnough && supportsVegetation

/-- § 2.18: what the Hearing Examiner hears. -/
inductive ExaminerMatter where
  | revocation | suspension | denial | typeDesignation | substantialLoading
  deriving DecidableEq, Repr

/-- § 2.18: the Hearing Examiner hears every matter on its list. -/
def examinerHears (_ : ExaminerMatter) : Bool := true

/-! ## 3. Statements and proofs -/

/-- § 2.29/2.51: NPDES and TPDES permits come from different issuers. -/
theorem issuers_differ : Program.NPDES.issuer ≠ Program.TPDES.issuer := by decide

/-- Only the County Engineer's certificates can be recorded. -/
theorem recorded_only_county (c : Certificate) (h : c.mayBeRecorded = true) :
    c.issuedByCountyEngineer = true := by
  cases c <;> simp_all [Certificate.mayBeRecorded, Certificate.issuedByCountyEngineer]

/-- § 1.05: the prevailing ceiling and floor satisfy both requirements. -/
theorem stringent_satisfies_both (a b : Nat) :
    prevailingCeiling a b ≤ a ∧ prevailingCeiling a b ≤ b ∧
      a ≤ prevailingFloor a b ∧ b ≤ prevailingFloor a b := by
  simp [prevailingCeiling, prevailingFloor]
  omega

/-- § 1.01: with a five-member court (the usual Texas commissioners court, not
stated in the text) three votes are a majority, two are not; federal approval
is needed either way. -/
example : amendmentValid 5 3 true = true ∧ amendmentValid 5 2 true = false ∧
    amendmentValid 5 5 false = false := by decide

/-- § 1.06: permit action and penalties may always be combined. -/
theorem remedies_cumulative :
    remediesAllowed { permitAction := true, civilPenalty := true, criminalPenalty := true, injunction := true } = true := rfl

/-- § 1.04: only "shall" is mandatory. -/
theorem only_shall_mandatory (m : Modal) : m.mandatory = true ↔ m = .shall := by
  cases m <;> simp [Modal.mandatory]

/-- § 1.07: Hearing Examiners and the County Attorney are not among those who
may enter; nobody may enter at unreasonable times. -/
theorem entry_limits :
    mayEnter .hearingExaminer true = false ∧ mayEnter .countyAttorney true = false ∧
      ∀ b, mayEnter b false = false := by
  refine ⟨rfl, rfl, ?_⟩
  intro b; rfl

/-- **Two houses on one lot fit neither residential class.** § 2.40 needs one
building; § 2.21 needs three dwelling units. A lot with two single-unit
buildings is neither — and not "commercial use" either. -/
theorem two_houses_gap :
    let u : Use := { buildings := 2, dwellingUnits := 2 }
    singleFamily u = false ∧ multiFamily u = false ∧ commercialUse u = false := by decide

/-- Single- and multi-family never overlap. -/
theorem sf_mf_disjoint (u : Use) : !(singleFamily u && multiFamily u) = true := by
  simp [singleFamily, multiFamily]
  omega

/-- A triplex is multi-family and so a commercial use (§§ 2.10, 2.21). -/
example : commercialUse { buildings := 1, dwellingUnits := 3 } = true := by decide

/-- **Type 1 and Type 2 are disjoint** (§ 2.53 "excluding a Type 1 facility"). -/
theorem type1_type2_disjoint (f : Facility) : !(type1 f && type2 f) = true := by
  cases h : type1 f <;> simp [type2, h]

/-- Automatic Type 1 facilities are Type 1. -/
theorem automatic_is_type1 (f : Facility) (h : automaticType1 f = true) : type1 f = true := by
  simp [automaticType1, type1] at *
  rcases h with (h | h) | h <;> simp [h]

/-- **The same finding gives different types.** Once the county finds a
substantial loading, an industrial facility is Type 1 and a commercial one is
Type 2; "substantial" is not defined. -/
theorem substantial_loading_splits :
    type1 { industrial := true, substantialLoading := true } = true ∧
    type2 { industrial := false, substantialLoading := true } = true ∧
    type1 { industrial := false, substantialLoading := true } = false := by decide

/-- Without a substantial-loading finding, a non-automatic facility is neither type. -/
theorem no_finding_no_type (f : Facility) (h1 : automaticType1 f = false)
    (h2 : f.substantialLoading = false) : type1 f = false ∧ type2 f = false := by
  simp [automaticType1, type1, type2, h2] at *
  exact h1

/-- **A five-acre single-family subdivision can avoid the SWQ Permit.** With
lots at 20% impervious cover or less, no detention required and every lot on
an existing public road, § 2.23(2) takes it out of "new development". -/
theorem low_cover_subdivision_exempt :
    newDevelopment { area := 40_00, sfSubdivision := true, maxLotImperviousPct := 20, allLotsFrontPublicRoad := true } = false ∧
    newDevelopment { area := 40_00, sfSubdivision := true, maxLotImperviousPct := 21, allLotsFrontPublicRoad := true } = true := by decide

/-- **A change to commercial use undoes exception (1).** -/
theorem commercial_change_undoes_exception :
    newDevelopment { area := 10_00, oneHomeAndAccessories := true } = false ∧
    newDevelopment { area := 10_00, oneHomeAndAccessories := true, changedToCommercial := true } = true := by decide

/-- Under five acres there is never new development, whatever is built. -/
theorem under_five_acres (p : Parcel) (h : p.area < 5_00) : newDevelopment p = false := by
  simp [newDevelopment]
  intro _ h'
  omega

/-- **Old pavement never counts** toward significant redevelopment (§ 2.39):
however much was added before October 1, 2001, only later additions are
measured. -/
theorem old_pavement_never_counts (area : Nat) (added : Nat) (h : added < 1_00) :
    significantRedevelopment area true added = false := by
  simp [significantRedevelopment]
  omega

/-- § 2.41: a four-acre site that is not part of a larger plan has no
construction stormwater discharge; the same site within a larger plan does. -/
example : constructionDischarge 4_00 false false = false ∧
    constructionDischarge 4_00 true false = true := by decide

/-- § 2.37: exactly 0.1 inch is not a representative storm; 0.11 inch after 72
hours is; after 71 hours it is not. -/
example : representativeStorm 10 100 = false ∧ representativeStorm 11 72 = true ∧
    representativeStorm 11 71 = false := by decide

/-- § 2.55: a treatment lagoon is never waters of the United States. -/
theorem lagoon_not_wotus (w : Bool) : watersOfUS w true = false := by cases w <;> rfl

/-- § 2.22: a sewer that carries sewage is not an MS4. -/
theorem sanitary_not_ms4 (o : MS4Owner) (a b : Bool) : isMS4 o a b true = false := by
  simp [isMS4]

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(36, "Sec_1.01_Authority_Stormwater_Regulations"),
   (36, "Sec_1.02_Area_Covered_By_Stormwater_Regulations"),
   (36, "Sec_1.04_Construction_Of_Stormwater_Regulations"),
   (36, "Sec_1.05_Abrogation_And_Greater_Restrictions_-_Stormwater_Regulations"),
   (36, "Sec_1.06_Remedies_Not_Exclusive"),
   (36, "Sec_1.07_Access_To_Facilities"),
   (36, "2.01_-_Accessory_Structure"), (36, "2.02_-_Applicant"),
   (36, "2.03_-_As-Built_Certification"), (36, "2.04_-_Best_Management_Practices_(Bmp)"),
   (36, "2.05_-_Certificate_Of_Compliance"), (36, "2.06_-_Certificate_Of_Non-Compliance"),
   (36, "2.07_-_Certificate_Of_Proper_Operation"), (36, "2.08_-_CFR"),
   (36, "2.09_-_Clean_Water_Act"), (36, "2.10_-_Commercial_Use"),
   (36, "2.11_-_County_Engineer"), (36, "2.12_-_Development"), (36, "2.13_-_Discharge"),
   (36, "2.14_-_Discharger"), (36, "2.15_-_Dwelling_Unit"), (36, "2.16_-_EPA"),
   (36, "2.17_-_Harris_County_Pollution_Control"), (36, "2.18_-_Hearing_Examiner"),
   (36, "2.19_-_Impervious_Surface"), (36, "2.20_-_Industrial_Activity_Certification"),
   (36, "2.21_-_Multi-Family_Residential"),
   (36, "2.22_-_Municipal_Separate_Storm_Sewer_System_(MS4)"),
   (36, "2.23_-_New_Development"), (36, "2.24_-_Non-Structural_Controls"),
   (36, "2.25_-_Notice_Of_Change_(NOC)"), (36, "2.26_-_Notice_Of_Intent_(NOI)"),
   (36, "2.27_-_Notice_Of_Termination_(NOT)"), (36, "2.28_-_NPDES"),
   (36, "2.29_-_NPDES_Permit"), (36, "2.30_-_One-Stop_Shop"), (36, "2.31_-_Parcel"),
   (36, "2.32_-_Permittee"), (36, "2.33_-_Person"), (36, "2.34_-_Pollutant(s)"),
   (36, "2.35_-_Pollution"), (36, "2.36_-_Property_Owners'_Association"),
   (36, "2.37_-_Representative_Storm_Event"), (36, "2.38_-_Sewage"),
   (36, "2.39_-_Significant_Redevelopment"), (36, "2.40_-_Single-Family_Residential"),
   (36, "2.41_-_Stormwater_Discharges_Associated_With_Construction_Activity"),
   (36, "2.42_-_Stormwater_Discharges_Associated_With_Industrial_Activity"),
   (36, "2.43_-_Stormwater_Pollution_Prevention_Plan_(SWPPP)"),
   (36, "2.44_-_Stormwater_Quality_Engineer"), (36, "2.45_-_Stormwater_Quality_Features"),
   (36, "2.46_-_Stormwater_Quality_Management_Plan_(SWQMP)"),
   (36, "2.47_-_Stormwater_Quality_Permit_(SWQ_Permit)"), (36, "2.48_-_Structural_Control"),
   (36, "2.49_-_TCEQ"), (36, "2.50_-_TPDES"), (36, "2.51_-_TPDES_Permit"),
   (36, "2.52_-_Type_1_Facility"), (36, "2.53_-_Type_2_Facility"),
   (36, "2.54_-_Unincorporated_Area"), (36, "2.55_-_Waters_Of_The_United_States"),
   (36, "2.56_-_Wetlands")]

#guard countyCitesExist countyCites

/-- State sections the regulations rest on or cite: Local Government Code ch.
573 (§ 1.01's authority; § 573.001 reaches a county of 2.8 million or more,
§ 573.003 sets the $1,000-a-day civil penalty the enforcement sections repeat)
and the Code Construction Act (§ 1.04; § 311.016 on "shall"). -/
def cites : List (Code × String) :=
  [(.LG, "573.001"), (.LG, "573.002"), (.LG, "573.003"), (.GV, "311.016")]

#guard citesExist cites

end TxLaw.Harris.Rules.EnvironmentStormwaterDefs
