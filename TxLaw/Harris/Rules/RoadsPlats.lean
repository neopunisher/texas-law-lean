import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42, Subchapter 42A: preliminary provisions, terms, plats, construction plans

The front half of the *Regulations of Harris County, Texas for the Approval and
Acceptance of Infrastructure* (Subchapter 42A, adopted 12-18-2018, amended
through 10-10-2023): the Preface, §§ 1.01–1.02 (authority, area), § 2 (Use of
Terms), §§ 3.01–3.02 (administration), §§ 4.01–4.05 and 4.07–4.09 (plats) and
§§ 5.01–5.06 (construction plans). § 4.06 (recordation, fees, surety) and the
design sections are in `TxLaw.Harris.Rules.Infrastructure`; this block does
not repeat them. Written from the text in `data/derived/harris/text.jsonl`, in
three passes as in `TxLaw.Rules.Theft`:

1. **Types** – tracts, lots, divisions of land, plan sets, projects.
2. **The text, clause by clause** – each clause its own definition, named
   after its section.
3. **Statements and proofs**, including where the text disagrees with itself
   or with the statute it describes.

**Units.** Lengths in whole feet (sheet sizes in inches); areas in hundredths
of an acre; annual probabilities in tenths of a percent (`10` is 1 %); money in
cents. Values the text leaves to another document (the County Planning
Criteria, the fee for a single-family permit, the Thoroughfare Amendment
Study, the Pavement Geometric Design Guidelines) are parameters.

Findings stated as theorems:
* § 2 says its terms are for "Subchapter 42B of the Harris County Code"; in the
  code these regulations are Subchapter 42A and 42B is the Residential Building
  Code Standards (checked by `#guard` at the end).
* § 2.09 ties design rainfall to TP-40; the Preface says the Regulation "has
  been adjusted" to NOAA Atlas 14 (`rainfall_source_conflict`).
* § 2.11 measures Elevation above mean sea level on NAVD 88; § 2.20 defines
  mean sea level by the 1929 Coast and Geodetic Survey datum
  (`elevation_datum_conflict`).
* § 2.22 gives the 3-year storm a "33%" chance; every other row is exactly
  1/N (`rainfall_table_exact_but_three_year`).
* An AASHTO-only laboratory is an "Accredited Laboratory" (§ 2.01) but cannot
  serve a "Geotechnical Engineer" outside roadway design (§ 2.14)
  (`aashto_lab_accredited_but_not_geotechnical`).
* § 2.14.a's Floodplain Easement is the part of a residential lot in the
  floodplain; §§ 4.03 and 4.07 trigger it only when the *buildable area* is in
  the floodplain (`easement_definition_wider_than_trigger`). § 2 also numbers
  two definitions "2.14" (2.14.a and 2.14).
* § 2.27 takes divisions into parcels "of ten acres or more" out of
  "Subdivision"; § 4.04 (and LG § 232.0015(f)) except lots "more than 10
  acres". Exactly-10-acre lots are no subdivision under § 2.27 and no exception
  under § 4.04 (`ten_acre_lots`).
* § 4.02 makes any unplatted subdivision unlawful, with no reference to the
  § 4.04 exceptions under which the county "may not require" a plat
  (`s402_ignores_s404`).
* § 4.04, a "brief description" of LG § 232.0015, drops the statute's
  no-public-parts condition for veterans' land board sales
  (`veterans_exception_wider_than_statute`), its "any lot" test for a sale to a
  non-relative (`relatives_any_lot_vs_tract`), and § 232.0015(d), under which
  an agricultural exception ends when the use ends (`agricultural_use_ends`).
* § 4.05 sends ETJ plats to the municipality first; § 4.09 says a plat using
  the County criteria "will be reviewed by the County first"
  (`s405_s409_review_order`). § 4.05 says dedicatory language is "set forth in
  Section 4.07"; § 4.07 is Floodplain Easements and the language is in § 4.08
  (`s405_wrong_cross_reference`). § 4.05 also starts the county's review on
  two different events (`two_review_starts`).
* § 4.07's procedure abandons a Floodplain Easement only on a LOMR or LOMA;
  the easement text it prescribes says "if the buildable area ... is determined
  to be outside" the floodplain, by any means (`abandonment_narrower_than_dedication`).
* § 4.09 says "Projects following the below County Planning Criteria"; nothing
  follows. The criteria are a parameter (`CountyCriteria`).
* § 5.02 requires a cover sheet at three or more plan and profile sheets;
  § 5.03 requires general layouts at *more than* three (`three_sheet_gap`).
* § 5.02 delineates the floodplain on plans when the property "lies below the
  base flood level"; § 4.06 delineates it on plats when it lies "within the
  100-year floodplain as shown on the most recent FIRM" (`plan_and_plat_floodplain_tests_differ`).
* § 5.06 makes TxDOT approval depend on encroaching "HCTRA right-of-way", the
  same trigger as HCTRA's own approval (`txdot_trigger_is_hctra`).
* § 1.01 "a majority of Commissioners Court" reads two ways (`amendment_readings_differ`);
  § 4.01 "if required" reads two ways (`s401_readings_differ`).

Not modelled: the Preface's and § 1.03's statements of purpose (narrative);
the appendices' certificate texts; § 4.06 (see `Infrastructure`). This is a
reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.RoadsPlats

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Sources of design rainfall the text names. -/
inductive RainfallSource where
  /-- "Technical Paper No. 40, U. S. Weather Bureau" (§ 2.09). -/
  | tp40
  /-- NOAA Atlas 14 precipitation frequency analysis (Preface). -/
  | atlas14
  deriving DecidableEq, Repr

/-- Vertical datums the text names. -/
inductive Datum where
  /-- North American Vertical Datum of 1988 (2001 Adjusted), § 2.11. -/
  | navd88_2001
  /-- The 1929 datum of the U.S. Coast and Geodetic Survey, § 2.20. -/
  | cgs1929
  deriving DecidableEq, Repr

/-- A laboratory's accreditations (§§ 2.01, 2.14). -/
structure Lab where
  /-- A2LA, construction materials testing (§ 2.01). -/
  a2la : Bool
  /-- AASHTO, construction materials testing (§ 2.01). -/
  aashto : Bool
  /-- A2LA accreditation covering the geotechnical soils tests requested (§ 2.14). -/
  a2laGeotechForTests : Bool
  deriving DecidableEq, Repr

/-- A lot on a plat, for §§ 2.04, 2.14.a, 2.24, 4.03, 4.07, 4.08. -/
structure Lot where
  /-- A single-family dwelling or multi-family structure may lawfully be placed (§ 2.24). -/
  residential : Bool
  /-- Some part of the lot lies in the mapped 100-year floodplain. -/
  anyPartInFloodplain : Bool
  /-- The buildable area (§ 2.04) lies, wholly or partly, in the 100-year floodplain. -/
  buildableInFloodplain : Bool
  deriving DecidableEq, Repr

/-- A division of a tract, for § 2.27 and § 4.04. -/
structure Division where
  /-- Number of parts the tract is divided into. -/
  parts : Nat
  /-- Area of the smallest part, hundredths of an acre. -/
  smallestPartAcres100 : Nat
  /-- The tract lies outside the limits of a municipality. -/
  outsideCity : Bool
  /-- Owner lays out streets, alleys, squares, parks or other parts dedicated to
  public use or for use of lots fronting on them (LG § 232.001(a)(3)). -/
  laysOutPublicParts : Bool
  /-- New streets, alleys or easements of access (§ 2.27 wording). -/
  newStreetsOrAccess : Bool
  /-- Land to be used primarily for agricultural, farm, ranch, wildlife
  management or timber production use. -/
  agricultural : Bool
  /-- Number of parts transferred to someone not related to the owner within the
  third degree by consanguinity or affinity (Gov't Code ch. 573). -/
  partsToNonRelatives : Nat
  /-- All lots sold to veterans through the Veterans' Land Board program. -/
  allToVeterans : Bool
  /-- Owner is the state, a state agency, board or commission, or the
  permanent school fund. -/
  ownerIsState : Bool
  /-- Owner is a political subdivision of the state. -/
  ownerIsPoliticalSubdivision : Bool
  /-- The land is in the floodplain. -/
  inFloodplain : Bool
  /-- The lots are sold to adjoining landowners. -/
  soldToAdjoining : Bool
  /-- One part retained, the other to a person who will further subdivide
  subject to plat approval. -/
  retainOneTransferOneToSubdivider : Bool
  /-- All parts go to persons who owned an undivided interest in the original
  tract, and a plat is filed before any further development. -/
  toUndividedOwnersPlatBeforeDevelopment : Bool
  deriving DecidableEq, Repr

/-- A baseline division: two parts, small, outside city, nothing special. -/
def Division.base : Division :=
  { parts := 2, smallestPartAcres100 := 100, outsideCity := true,
    laysOutPublicParts := false, newStreetsOrAccess := false, agricultural := false,
    partsToNonRelatives := 2, allToVeterans := false, ownerIsState := false,
    ownerIsPoliticalSubdivision := false, inFloodplain := false,
    soldToAdjoining := false, retainOneTransferOneToSubdivider := false,
    toUndividedOwnersPlatBeforeDevelopment := false }

/-- Agencies a plat or plan goes to. -/
inductive Agency where
  | municipality | hced | hcfcd | commissionersCourt | countyClerk
  deriving DecidableEq, Repr

/-- Sections of the regulations cited by number inside the text, with what
each is actually about (§§ 4.05–4.08 headings). -/
inductive Topic where
  | recordation | floodplainEasements | dedicatoryLanguage | alternativeCriteria
  deriving DecidableEq, Repr

/-- The topic of § 4.0n, from the headings of §§ 4.06–4.09. -/
def topicOf : Nat → Option Topic
  | 6 => some .recordation
  | 7 => some .floodplainEasements
  | 8 => some .dedicatoryLanguage
  | 9 => some .alternativeCriteria
  | _ => none

/-! ## 2. The text, clause by clause -/

/-! ### Preface -/

/-- Preface: the Regulation "has been adjusted" to reflect NOAA Atlas 14. -/
def prefaceRainfallBasis : RainfallSource := .atlas14

/-- Preface: under Atlas 14 "the updated 100-year frequency rainfall
approximates the current 500-year frequency rainfall": the return period, in
years, of the old storm that the new 100-year storm matches. -/
def prefaceUpdated100MatchesOld : Nat → Option Nat
  | 100 => some 500
  | _ => none

/-- Preface: on adoption of the MAAPnext FIRMs the Regulation "may require
adjustments" – a possibility, not a duty. -/
def mayNeedAdjustment (newFirmsAdopted : Bool) : Bool := newFirmsAdopted

/-! ### § 1.01 Authority -/

/-- § 1.01: the state statutes the authority is "derived from" (Chapter 232 is
cited by its first section here). The Harris County Road Law (1913, ch. 17) and
the Flood Control and Insurance Act are special laws outside the corpus. -/
def authorityStatutes : List (Code × String) :=
  [(.LG, "232.001"), (.LG, "240.901"), (.TN, "251.001"), (.TN, "251.059"),
   (.TN, "254.001"), (.TN, "254.019")]

/-- § 1.01: "These Regulations may be amended at any time by a majority of
Commissioners Court." Reading A: a majority of the Court's members.
`members` is the Court's size (set by state law, not this text). -/
def mayAmendOfMembers (members votesFor : Nat) : Bool := 2 * votesFor > members

/-- § 1.01, reading B: a majority of those voting at a meeting. -/
def mayAmendOfVoting (votesCast votesFor : Nat) : Bool := 2 * votesFor > votesCast

/-- § 1.01: the adopting body acts both for Harris County and for the Harris
County Flood Control District. -/
def adoptedFor : List String := ["Harris County", "Harris County Flood Control District"]

/-! ### § 1.02 Area covered -/

/-- § 1.02: the Regulations apply "in all unincorporated areas of Harris County,
Texas, and those areas where Harris County maintains the rights-of-way". -/
def regulationsApply (unincorporated countyMaintainsRow : Bool) : Bool :=
  unincorporated || countyMaintainsRow

/-! ### § 2 Use of Terms -/

/-- § 2.01: an Accredited Laboratory is accredited by A2LA or AASHTO in
construction materials testing. -/
def accreditedLab (l : Lab) : Bool := l.a2la || l.aashto

/-- § 2.01.a: Administratively Complete – submitted to the County Engineer with
all required fees and every document on the checklist; it is then "ready for
technical review". -/
def administrativelyComplete (feesPaid checklistDocsIncluded : Bool) : Bool :=
  feesPaid && checklistDocsIncluded

/-- § 2.01.a: only an Administratively Complete application is ready for
technical review. -/
def readyForTechnicalReview (feesPaid checklistDocsIncluded : Bool) : Bool :=
  administrativelyComplete feesPaid checklistDocsIncluded

/-- § 2.02: a Special Flood Hazard Area is subject to the base flood, "one
percent or greater probability" a year. Tenths of a percent. -/
def inSfha (annualChanceTenthsPct : Nat) : Bool := annualChanceTenthsPct ≥ 10

/-- § 2.05: a Coastal Area borders bays, estuaries or other tidal waterways and
is subject to tidal, surge or storm flooding; "not necessarily in a 'V' Zone".
Where it is doubtful the Department refers to the FEMA Flood Insurance Study,
given here as `fisSays`. -/
def coastalArea (bordersTidal subjectToTidalFlooding doubtful fisSays : Bool) : Bool :=
  if doubtful then fisSays else bordersTidal && subjectToTidalFlooding

/-- § 2.07 (and § 3.01): "County Engineer" includes the employee the County
Engineer designates. -/
inductive Official where
  | countyEngineer
  /-- A member of the Engineering Department; `delegated` if given the authority. -/
  | departmentMember (delegated : Bool)
  | other
  deriving DecidableEq, Repr

/-- §§ 2.07, 3.01: whose action counts as the County Engineer's. -/
def actsAsCountyEngineer : Official → Bool
  | .countyEngineer => true
  | .departmentMember d => d
  | .other => false

/-- § 2.09: design rainfall "shall apply to 'Technical Paper No. 40, U. S.
Weather Bureau'". (The text calls it a U.S. Weather Bureau paper "published by
the U. S. Department of Agriculture, Soil Conservation Service".) -/
def designStormSource : RainfallSource := .tp40

/-- § 2.11: elevations are on NAVD 1988 (2001 Adjusted). -/
def elevationDatum : Datum := .navd88_2001

/-- § 2.20: Mean Sea Level "as was established by the United States Coastal
and Geodetic Survey in 1929". -/
def meanSeaLevelDatum : Datum := .cgs1929

/-- § 2.11: Elevation "means height above mean sea level" – measured, by
§ 2.20, from the 1929 datum. -/
def elevationDefinedFrom : Datum := meanSeaLevelDatum

/-- § 2.12: an Extreme Event exceeds the Design Storm Event "up-to and
including the 100-year frequency". Return periods in years. -/
def extremeEvent (designYears eventYears : Nat) : Bool :=
  designYears < eventYears && eventYears ≤ 100

/-- § 2.14: a Geotechnical Engineer is a Texas PE with a Texas-registered firm
whose lab holds A2LA accreditation for the specific soils tests; for design of
a roadway project AASHTO accreditation "may be utilized in lieu". -/
def geotechnicalEngineer (texasPe firmRegistered roadwayDesign : Bool) (l : Lab) : Bool :=
  texasPe && firmRegistered && (l.a2laGeotechForTests || (roadwayDesign && l.aashto))

/-- § 2.14.a: the Floodplain Easement is "the area of a residential lot ...
within the 100-year floodplain" – any part of the lot. -/
def easementAreaByDefinition (l : Lot) : Bool := l.residential && l.anyPartInFloodplain

/-- § 2.18: a Latent Defect does not comply with the documents or design
intent, cannot be found by reasonable inspection at construction or
substantial completion, and manifests over time. -/
def latentDefect (nonconforming discoverableByReasonableInspection manifestsOverTime : Bool) : Bool :=
  nonconforming && !discoverableByReasonableInspection && manifestsOverTime

/-- § 2.19: "Lot" means any platted lot, parcel, or reserve. -/
inductive LotKind where
  | lot | parcel | reserve
  deriving DecidableEq, Repr

/-- § 2.19: every platted lot, parcel or reserve is a Lot. -/
def isLot (_ : LotKind) (platted : Bool) : Bool := platted

/-- § 2.21: "Person" includes individuals, groups, corporations, partnerships,
associations, other organized groups, and State and Local governments. -/
inductive PersonKind where
  | individual | group | corporation | partnership | association | organization | government
  deriving DecidableEq, Repr

/-- § 2.21: every listed kind is a Person. -/
def isPerson (_ : PersonKind) : Bool := true

/-- § 2.22: annual probability the text states for each design frequency, in
tenths of a percent. -/
def statedProbability : Nat → Option Nat
  | 2 => some 500 | 3 => some 330 | 5 => some 200 | 10 => some 100
  | 25 => some 40 | 100 => some 10 | 500 => some 2
  | _ => none

/-- The frequencies § 2.22 lists, in years. -/
def rainfallFrequencies : List Nat := [2, 3, 5, 10, 25, 100, 500]

/-- § 2.24.A: a Residential Subdivision has recorded restrictions limiting "a
majority of the land, excluding streets, common areas, and public areas" to
single-family homes, townhomes or duplexes. Areas in hundredths of an acre. -/
def residentialSubdivision (recorded : Bool) (restrictedArea netArea : Nat) : Bool :=
  recorded && 2 * restrictedArea > netArea

/-- § 2.27: a Subdivision divides a tract into two or more parts, but not "in
parcels or tracts of ten acres or more and not involving any new streets,
alleys or easements of access". -/
def isSubdivision (d : Division) : Bool :=
  d.parts ≥ 2 && !(d.smallestPartAcres100 ≥ 10_00 && !d.newStreetsOrAccess)

/-- § 2.28: a Substantial Modification increases impervious cover, or the
volume or peak discharge of runoff, or otherwise affects volume or peak
discharge so as to cause adverse off-site impacts. -/
def substantialModification
    (increasesImpervious increasesVolumeOrPeak affectsRunoffWithAdverseOffsite : Bool) : Bool :=
  increasesImpervious || increasesVolumeOrPeak || affectsRunoffWithAdverseOffsite

/-- § 2.29: the Unincorporated Area is outside cities and outside the Port of
Houston Authority's jurisdiction, "that area within 2,500 feet of the thread of
the Houston Ship Channel". -/
def unincorporatedArea (inCity : Bool) (ftFromShipChannelThread : Nat) : Bool :=
  !inCity && ftFromShipChannelThread > 2_500

/-! ### §§ 3.01–3.02 Administration -/

/-- § 3.01: the County Engineer's responsibilities. -/
inductive Duty where
  | administration | planApproval | enforcement | records
  deriving DecidableEq, Repr

/-- § 3.01: all four duties are the County Engineer's. -/
def countyEngineerDuties : List Duty := [.administration, .planApproval, .enforcement, .records]

/-- § 3.02: the Department decides; it "may seek" the assistance of other
county and HCFCD officials but "is not required to conform to the
recommendations of others". The decision is the Department's own. -/
def departmentDecision {α : Type} (own : α) (_recommendation : Option α) : α := own

/-! ### § 4.01 Approval required -/

/-- § 4.01, reading A: "if required" qualifies only the plans or plat; a
floodplain development permit is always needed. -/
def developmentAllowedA (plansOrPlatRequired approvedPlansOrPlat permitRequired permit : Bool) : Bool :=
  let _ := permitRequired
  (!plansOrPlatRequired || approvedPlansOrPlat) && permit

/-- § 4.01, reading B: "if required" qualifies the permit too. -/
def developmentAllowedB (plansOrPlatRequired approvedPlansOrPlat permitRequired permit : Bool) : Bool :=
  (!plansOrPlatRequired || approvedPlansOrPlat) && (!permitRequired || permit)

/-! ### § 4.02 Enforcement -/

/-- § 4.02: "It shall be unlawful for any person to lay out, subdivide or plat
any land ... within the unincorporated area" not platted "in accordance with
these rules and regulations". -/
def unlawful402 (unincorporated subdivides platted : Bool) : Bool :=
  unincorporated && subdivides && !platted

/-! ### § 4.03 Plat criteria -/

/-- § 4.03: in a city's ETJ the city's requirements apply, but where the
city's are "less restrictive" the county's standards apply. For a minimum
(a width, a setback) the more restrictive is the larger. -/
def effectiveMinimum (county city : Nat) : Nat := if city < county then county else city

/-- § 4.03: the county's own list applies to tracts outside any ETJ, or where
the city has certified under LG ch. 212 that no plat is required. -/
def countyListApplies (inEtj cityCertifiedNoPlat : Bool) : Bool :=
  !inEtj || cityCertifiedNoPlat

/-- § 4.03: lots must be large enough for on-site sewage under TCEQ 285.4,
"unless served by public water and/or sewage". **A choice:** "and/or" read as
either service sufficing. -/
def lotSizeOk (meetsOssfMinimum publicWater publicSewer : Bool) : Bool :=
  meetsOssfMinimum || publicWater || publicSewer

/-- § 4.03: public road rights-of-way a minimum fifty feet wide (and in
conformance with the Pavement Geometric Design Guidelines, `meetsGuidelines`). -/
def rowOk (widthFt : Nat) (meetsGuidelines : Bool) : Bool := widthFt ≥ 50 && meetsGuidelines

/-- Tract use for § 4.03 setbacks. -/
inductive TractUse where
  | singleFamily | other
  deriving DecidableEq, Repr

/-- Where the setback is measured, § 4.03. **A choice:** "side lots of
single-family residential lots" read as the side of a lot facing a road. -/
inductive SetbackSide where
  | front | culDeSacOrKnuckle | side
  deriving DecidableEq, Repr

/-- § 4.03: building setback from the road right-of-way, feet: 25 for
single-family; 20 on cul-de-sacs and knuckles; 10 on side lots; 10 on all
other tracts. -/
def minSetback : TractUse → SetbackSide → Nat
  | .singleFamily, .front => 25
  | .singleFamily, .culDeSacOrKnuckle => 20
  | .singleFamily, .side => 10
  | .other, _ => 10

/-- The County Planning Criteria (§§ 4.03, 4.09): not in the text. A
modification of a setback "may" be made if it complies. -/
structure CountyCriteria where
  /-- The setback the Criteria allow for a use and side, if they modify it. -/
  setback : TractUse → SetbackSide → Option Nat

/-- § 4.03: the setback that applies, given the Criteria. -/
def setbackApplies (c : CountyCriteria) (u : TractUse) (s : SetbackSide) : Nat :=
  (c.setback u s).getD (minSetback u s)

/-- § 4.03: delineate the floodplain and designate a Floodplain Easement on
residential lots "where the buildable area is within the 100-year floodplain". -/
def easementRequired403 (l : Lot) : Bool := l.residential && l.buildableInFloodplain

/-- How thoroughfare alignment and ROW width are planned outside an ETJ, § 4.03. -/
inductive ThoroughfarePlanning where
  /-- The Thoroughfare Amendment Study for Unincorporated and Non-ETJ Areas. -/
  | study
  /-- "reviewed on a case-by-case basis". -/
  | caseByCase
  deriving DecidableEq, Repr

/-- § 4.03: the Study governs unless its requirement conflicts with LG
§ 232.0033(c), which then "shall not apply". -/
def thoroughfarePlanning (conflictsWith2320033c : Bool) : ThoroughfarePlanning :=
  if conflictsWith2320033c then .caseByCase else .study

/-- What a plat to which § 4.03's county list applies must show or carry. -/
structure Plat403 where
  lotSizeOk : Bool
  rowWidthFt : Nat
  rowMeetsGuidelines : Bool
  setbacksOk : Bool
  roadsToSpecification : Bool
  /-- Floodplain limits delineated and easement designated where § 4.03 needs one. -/
  floodplainShown : Bool
  /-- Certification that no part violates, alters, amends or removes Restrictions. -/
  restrictionsCertified : Bool
  /-- Cash deposit, bond or letter of credit under LG § 232.004 or § 232.0045. -/
  financialSurety : Bool
  thoroughfareFollowed : Bool
  deriving DecidableEq, Repr

/-- § 4.03: the county list, item by item. -/
def meets403 (p : Plat403) : Bool :=
  p.lotSizeOk && rowOk p.rowWidthFt p.rowMeetsGuidelines && p.setbacksOk &&
    p.roadsToSpecification && p.floodplainShown && p.restrictionsCertified &&
    p.financialSurety && p.thoroughfareFollowed

/-! ### § 4.04 Exceptions (LG § 232.0015 as the county describes it) -/

/-- § 4.04 ¶1: agricultural, farm, ranch, wildlife or timber use, two or more
parts, no public parts. -/
def exAgricultural (d : Division) : Bool :=
  d.outsideCity && d.parts ≥ 2 && !d.laysOutPublicParts && d.agricultural

/-- § 4.04 ¶2: four or fewer parts, no public parts, all to relatives within the
third degree; "If the tract is transferred to another who is not related ...
the platting requirements ... shall apply". -/
def exRelatives (d : Division) : Bool :=
  d.outsideCity && d.parts ≤ 4 && !d.laysOutPublicParts && d.partsToNonRelatives == 0

/-- § 4.04 ¶3: two or more parts, all lots more than 10 acres, no public parts. -/
def exLargeLots (d : Division) : Bool :=
  d.outsideCity && d.parts ≥ 2 && d.smallestPartAcres100 > 10_00 && !d.laysOutPublicParts

/-- § 4.04 ¶4: all lots sold to veterans through the Veterans' Land Board
program (no condition on public parts in the county text). -/
def exVeterans (d : Division) : Bool := d.outsideCity && d.allToVeterans

/-- § 4.04 ¶5: owner is the state or a state agency, board, commission or the
permanent school fund, unless it lays out public parts (no location test). -/
def exState (d : Division) : Bool := d.ownerIsState && !d.laysOutPublicParts

/-- § 4.04 ¶6: owner a political subdivision, land in the floodplain, lots sold
to adjoining landowners. -/
def exPoliticalSubdivision (d : Division) : Bool :=
  d.outsideCity && d.parts ≥ 2 && d.ownerIsPoliticalSubdivision && d.inFloodplain &&
    d.soldToAdjoining

/-- § 4.04 ¶7: two parts, no public parts, one retained and one to a person who
will subdivide under plat approval. -/
def exRetainAndTransfer (d : Division) : Bool :=
  d.outsideCity && d.parts == 2 && !d.laysOutPublicParts && d.retainOneTransferOneToSubdivider

/-- § 4.04 ¶8: two or more parts, no public parts, all to prior undivided
owners, plat filed before further development. -/
def exUndividedOwners (d : Division) : Bool :=
  d.outsideCity && d.parts ≥ 2 && !d.laysOutPublicParts && d.toUndividedOwnersPlatBeforeDevelopment

/-- § 4.04: the county "may not require" a plat. -/
def platExempt (d : Division) : Bool :=
  exAgricultural d || exRelatives d || exLargeLots d || exVeterans d || exState d ||
    exPoliticalSubdivision d || exRetainAndTransfer d || exUndividedOwners d

/-- LG § 232.0015(g), for comparison: the statute's veterans exception also
needs two or more parts and no public parts. -/
def statuteVeterans (d : Division) : Bool :=
  d.outsideCity && d.parts ≥ 2 && !d.laysOutPublicParts && d.allToVeterans

/-- LG § 232.0015(e), for comparison: platting applies "If any lot" goes to a
non-relative. § 4.04's "If the tract is transferred to another" read as the
whole tract going to non-relatives. -/
def s404RelativesLost (d : Division) : Bool := d.partsToNonRelatives == d.parts

/-- LG § 232.0015(e)'s test. -/
def statuteRelativesLost (d : Division) : Bool := d.partsToNonRelatives > 0

/-- LG § 232.0015(d): an agricultural exception ends when the agricultural use
ends. § 4.04 has no such clause: whether the exception holds is tested only on
the facts at division (`agriculturalNow` is the current use). -/
def statuteAgriculturalStillExempt (d : Division) (agriculturalNow : Bool) : Bool :=
  exAgricultural d && agriculturalNow

/-! ### § 4.05 Review procedures -/

/-- § 4.05: who the owner first submits the plat and application to. In an ETJ,
the municipality; otherwise, "simultaneously" HCED and HCFCD. -/
def firstRecipients (inEtj : Bool) : List Agency :=
  if inEtj then [.municipality] else [.hced, .hcfcd]

/-- § 4.05: in an ETJ the owner must also "ensure" HCED and HCFCD receive copies. -/
def ownerEnsuresCopiesTo (inEtj : Bool) : List Agency :=
  if inEtj then [.hced, .hcfcd] else []

/-- § 4.05: whose dedicatory language: the municipality's in its ETJ; outside,
"Section 4.07" (as printed) and Appendix "A" for certificates. -/
def dedicatoryLanguageSection (inEtj : Bool) : Option Nat :=
  if inEtj then none else some 7

/-- § 4.05 (non-ETJ ¶): HCED and HCFCD "will begin their review" on the
simultaneous submission. -/
def reviewStartsOnSubmission (inEtj submitted : Bool) : Bool := !inEtj && submitted

/-- § 4.05 (All Plats ¶): HCED begins its review on receipt of the original
mylar executed by the owners, approved by the Planning Commission "as
applicable", with the § 4.06 documents. -/
def reviewStartsOnMylar (mylarExecuted commissionApprovalIfApplicable docs406 : Bool) : Bool :=
  mylarExecuted && commissionApprovalIfApplicable && docs406

/-- Outcome of the county's review, § 4.05. -/
inductive ReviewOutcome where
  /-- Comments to the owner under LG § 232.0025. -/
  | comments
  /-- The County Engineer signs; next available Commissioners Court agenda. -/
  | signAndAgenda
  deriving DecidableEq, Repr

/-- § 4.05: if the plat meets all of § 4, the Engineer signs and it goes on the
next available agenda; otherwise comments. -/
def reviewOutcome (meetsSection4 : Bool) : ReviewOutcome :=
  if meetsSection4 then .signAndAgenda else .comments

/-- § 4.05: after Court approval the Clerk calculates fees and notifies the
applicant; the plat is recorded "Upon receipt of such fees". -/
def recorded (courtApproved feesPaid : Bool) : Bool := courtApproved && feesPaid

/-! ### § 4.07 Floodplain easements on plats -/

/-- § 4.07: where the buildable area of a lot, parcel or reserve is intended
for single- or multi-family units and is proposed in the mapped 100-year
floodplain, the plat shows a Floodplain Easement. -/
def easementRequired407 (l : Lot) : Bool := l.residential && l.buildableInFloodplain

/-- § 4.07: the easement is "congruent with the limits of the 100-year
floodplain within the plat boundary". Areas in hundredths of an acre. -/
def easementCongruent (easementArea floodplainAreaInPlat : Nat) : Bool :=
  easementArea == floodplainAreaInPlat

/-- The fee for a single-family residence permit outside the floodplain is set
elsewhere (the floodplain regulations' fee schedule); § 4.07 gives the current
figure. Cents. -/
structure FeeSchedule where
  sfrPermitOutsideFloodplain : Nat

/-- § 4.07: "currently $75.00". -/
def currentFees : FeeSchedule := ⟨75_00⟩

/-- § 4.07: the abandonment fee is "the same as a permit for a single family
residence outside the floodplain". -/
def abandonmentFee (s : FeeSchedule) : Nat := s.sfrPermitOutsideFloodplain

/-- How a lot left the mapped floodplain. -/
inductive MapChange where
  | lomr | loma | otherDetermination
  deriving DecidableEq, Repr

/-- § 4.07 procedure: Form 1226 with LOMR or LOMA proof; fee; County Engineer
approval; Commissioners Court order; then the Engineer files the abandonment. -/
def abandonmentFiled (form1226 : Bool) (how : MapChange) (feePaid ceApproved courtApproved : Bool) : Bool :=
  form1226 && (how == .lomr || how == .loma) && feePaid && ceApproved && courtApproved

/-- § 4.07 sample dedication: the easement "may be abandoned ... if the
buildable area of a residential lot is determined to be outside the 100-year
floodplain by submitting County Engineer's Form 1226, with the applicable
documentation and fee". -/
def abandonableByDedication (form1226 : Bool) (_how : MapChange) (feePaid : Bool) : Bool :=
  form1226 && feePaid

/-! ### § 4.08 Dedicatory language and certificates (non-ETJ plats) -/

/-- § 4.08: the drainage dedication is fifteen feet "on each side of the center
line" of natural drainage courses. -/
def drainageEasementEachSideFt : Nat := 15

/-- § 4.08: total width of that drainage easement, feet. -/
def drainageEasementWidthFt : Nat := 2 * drainageEasementEachSideFt

/-- § 4.08: abutting property may not drain into the easement "except by
means of an approved drainage structure". -/
def directDrainageAllowed (viaApprovedStructure : Bool) : Bool := viaApprovedStructure

/-- § 4.08: the surveyor's floodplain certificate. -/
inductive FloodCertificate where
  | buildableOutside | buildableInFloodplain
  deriving DecidableEq, Repr

/-- § 4.08, "Outside" form: true when the buildable areas for *all*
residential lots are outside. Each entry: buildable area in floodplain. -/
def outsideFormTrue (lots : List Bool) : Bool := lots.all (· == false)

/-- § 4.08, "In the Floodplain" form: true when "all or some" are within. -/
def inFormTrue (lots : List Bool) : Bool := lots.any (· == true)

/-- § 4.08: the certificate a plat carries. -/
def certificateFor (lots : List Bool) : FloodCertificate :=
  if inFormTrue lots then .buildableInFloodplain else .buildableOutside

/-- What § 4.08 requires on the face of a non-ETJ plat. -/
structure Dedication408 where
  drainageEasement : Bool
  keepClearCovenant : Bool
  roadLawCertification : Bool
  floodplainCertificate : Bool
  floodplainEasementLanguage : Bool
  deriving DecidableEq, Repr

/-- § 4.08: the three paragraphs and the certificate always; the easement
language "if a Floodplain Easement is required in accordance with Section 4.07". -/
def complete408 (easementRequired : Bool) (d : Dedication408) : Bool :=
  d.drainageEasement && d.keepClearCovenant && d.roadLawCertification &&
    d.floodplainCertificate && (!easementRequired || d.floodplainEasementLanguage)

/-! ### § 4.09 Alternative planning criteria -/

/-- § 4.09: the County criteria govern in a city's ETJ when more stringent. -/
def countyCriteriaGovern (countyMoreStringent : Bool) : Bool := countyMoreStringent

/-- § 4.09: a plat using the County criteria "will be reviewed by the County
first", and on compliance the County Engineer issues a letter for the city. -/
def reviewOrder409 (usesCountyCriteria : Bool) : List Agency :=
  if usesCountyCriteria then [.hced, .municipality] else [.municipality, .hced]

/-- § 4.09: the County Engineer's letter issues when the plat meets the
County Criteria. -/
def letterIssues (usesCountyCriteria meetsCountyCriteria : Bool) : Bool :=
  usesCountyCriteria && meetsCountyCriteria

/-! ### § 5.01 Submittal procedures -/

/-- Stages of plan review, § 5.01. -/
inductive PlanStage where
  | preliminarySubmitted | returnedWithComments | finalReview | approved
  deriving DecidableEq, Repr

/-- § 5.01: the preliminary set goes with a County Routing Slip (paper or the
online system). -/
def preliminaryAccepted (planSet routingSlip : Bool) : Bool := planSet && routingSlip

/-- § 5.01: final review needs the marked-up preliminary set, a reproducible
set and the routing slip, after all comments are addressed. -/
def finalReviewReady (commentsAddressed markedUpSet reproducibleSet routingSlip : Bool) : Bool :=
  commentsAddressed && markedUpSet && reproducibleSet && routingSlip

/-- § 5.01: at final review the plans are approved or more comments made. -/
def afterFinalReview (acceptable : Bool) : PlanStage :=
  if acceptable then .approved else .returnedWithComments

/-! ### § 5.02 Construction plans – general -/

/-- A construction plan set, §§ 5.02–5.04. -/
structure PlanSet where
  /-- Number of plan and profile sheets. -/
  planProfileSheets : Nat
  /-- Every sheet sealed, dated and signed by a Texas PE; the seal reproduces. -/
  sealedEachSheet : Bool
  coverSheet : Bool
  vicinityMap : Bool
  /-- Street or public improvement plans in rights-of-way or easements. -/
  publicImprovement : Bool
  /-- Sheet size, inches. -/
  widthIn : Nat
  heightIn : Nat
  reproducible : Bool
  northArrowOnAllSheets : Bool
  datumMatchesFirm : Bool
  graphicStandardsAppendixC : Bool
  floodplainDelineatedOnAllSheets : Bool
  deriving DecidableEq, Repr

/-- § 5.02: a cover sheet "for all projects involving three or more plan and
profile sheets". -/
def coverSheetRequired (sheets : Nat) : Bool := sheets ≥ 3

/-- § 5.02: public improvement plans are 22 in by 34 in; site plans "may" be
larger. -/
def sheetSizeOk (p : PlanSet) : Bool :=
  !p.publicImprovement || (p.widthIn == 22 && p.heightIn == 34)

/-- § 5.02: floodplain delineated on all sheets "If the property lies below
the base flood level". Elevations in hundredths of a foot. -/
def planFloodplainRequired (groundElev bfe : Nat) : Bool := groundElev < bfe

/-- § 4.06 (the plat test, for comparison): the property "lies within the
100-year floodplain as shown on the most recent FIRM". -/
def platFloodplainRequired (mappedIn100yr : Bool) : Bool := mappedIn100yr

/-- § 5.02, all items (the vicinity map is "should always", read as required). -/
def meets502 (p : PlanSet) (groundElev bfe : Nat) : Bool :=
  p.sealedEachSheet && (!coverSheetRequired p.planProfileSheets || p.coverSheet) &&
    p.vicinityMap && sheetSizeOk p && p.reproducible && p.northArrowOnAllSheets &&
    p.datumMatchesFirm && p.graphicStandardsAppendixC &&
    (!planFloodplainRequired groundElev bfe || p.floodplainDelineatedOnAllSheets)

/-! ### § 5.03 Plan layout requirements -/

/-- A project, for §§ 5.03–5.06. -/
structure Project where
  planProfileSheets : Nat
  pavingOrUtility : Bool
  earthworkChangesTopography : Bool
  residentialLots : Bool
  existingRoadway : Bool
  commercialSitePlan : Bool
  inPublicRow : Bool
  esplanadeOrTurnLane : Bool
  in10yrFloodplain : Bool
  in100yrFloodplain : Bool
  in500yrFloodplain : Bool
  encroachesHctraRow : Bool
  encroachesTxdotRow : Bool
  trafficImpactAnalysisRequired : Bool
  encroachesPipelineEasement : Bool
  utilityConnections : Bool
  encroachesWetlands : Bool
  corpsPermitRequired : Bool
  nonStandardItemsInRow : Bool
  affectsCapitalProject : Bool
  deriving DecidableEq, Repr

/-- Items § 5.03 asks for. -/
inductive LayoutItem where
  | generalLayouts | drainageAreaMap | lotGradingPlan | contours1ft | sheetIndex
  | matchLines | existingRoadwayLabel | proposedExistingLabels | fireLane | landscapePlan
  deriving DecidableEq, Repr

/-- § 5.03: general construction layouts for paving and utility projects
"involving more than three plan and profile sheets". -/
def generalLayoutRequired (pavingOrUtility : Bool) (sheets : Nat) : Bool :=
  pavingOrUtility && sheets > 3

/-- § 5.03: the items a project's plans must have. -/
def layoutItems (p : Project) : List LayoutItem :=
  (if generalLayoutRequired p.pavingOrUtility p.planProfileSheets then [.generalLayouts] else []) ++
  [.drainageAreaMap] ++
  (if p.residentialLots && p.earthworkChangesTopography then [.lotGradingPlan] else []) ++
  [.contours1ft, .sheetIndex, .matchLines] ++
  (if p.existingRoadway then [.existingRoadwayLabel] else []) ++
  [.proposedExistingLabels] ++
  (if p.commercialSitePlan then [.fireLane, .landscapePlan] else [])

/-- § 5.03: match lines are "not in the intersections of two streets or
cul-de-sac knuckles". -/
def matchLineOk (atIntersection atKnuckle : Bool) : Bool := !atIntersection && !atKnuckle

/-- § 5.03: contour interval, feet. -/
def contourIntervalFt : Nat := 1

/-! ### § 5.04 Standard detail sheets -/

/-- § 5.04: special structure details are drawn with "horizontal and vertical
scales equal". -/
def specialDetailScaleOk (horizontal vertical : Nat) : Bool := horizontal == vertical

/-- § 5.04: the Express Review Sheet goes with each set, completed with the
HCAD account number; standard sheets are incorporated by reference in the
specifications and by plan notes. -/
def meets504 (standardSheetsIncorporated expressReviewSheet hcadNumber : Bool) : Bool :=
  standardSheetsIncorporated && expressReviewSheet && hcadNumber

/-! ### § 5.05 Standard notes -/

/-- Appendices of construction notes, § 5.05. -/
inductive NotesAppendix where
  | D | E | F | G
  deriving DecidableEq, Repr

/-- § 5.05: D for all projects; E for paving or utilities in public ROW; F for
esplanade openings and turn lanes; G within the 10 %, 1 % or 0.2 % floodplain. -/
def requiredNotes (p : Project) : List NotesAppendix :=
  [.D] ++ (if p.inPublicRow && p.pavingOrUtility then [.E] else []) ++
  (if p.esplanadeOrTurnLane then [.F] else []) ++
  (if p.in10yrFloodplain || p.in100yrFloodplain || p.in500yrFloodplain then [.G] else [])

/-! ### § 5.06 Supplemental requirements -/

/-- Approvals § 5.06 requires before final plan approval. -/
inductive Approval where
  | hcfcd | hctra | txdot | trafficImpact | pipelineOwner | utilityOwner | corps
  | maintenanceAgreement | cipNoObjection
  deriving DecidableEq, Repr

/-- § 5.06: the approvals, "Unless otherwise directed by the County Engineer"
(`waived`). TxDOT is triggered, as printed, by encroaching "HCTRA right-of-way". -/
def approvalTriggers (p : Project) : List (Approval × Bool) :=
  [(.hcfcd, true), (.hctra, p.encroachesHctraRow), (.txdot, p.encroachesHctraRow),
   (.trafficImpact, p.trafficImpactAnalysisRequired), (.pipelineOwner, p.encroachesPipelineEasement),
   (.utilityOwner, p.utilityConnections), (.corps, p.encroachesWetlands && p.corpsPermitRequired),
   (.maintenanceAgreement, p.nonStandardItemsInRow), (.cipNoObjection, p.affectsCapitalProject)]

/-- § 5.06: the approvals required, less those the County Engineer waives. -/
def requiredApprovals (p : Project) (waived : Approval → Bool) : List Approval :=
  (approvalTriggers p).filterMap fun (a, t) => if t && !waived a then some a else none

/-- § 5.06: final approval needs every required approval in hand. -/
def finalApprovalAllowed (p : Project) (waived : Approval → Bool) (have_ : Approval → Bool) : Bool :=
  (requiredApprovals p waived).all have_

/-! ## 3. Statements and proofs -/

/-- Preface vs § 2.09: the Regulation says it has been adjusted to Atlas 14,
but § 2.09 still points design rainfall at TP-40. -/
theorem rainfall_source_conflict : designStormSource ≠ prefaceRainfallBasis := by decide

/-- §§ 2.11 and 2.20: Elevation is height above mean sea level, defined on
the 1929 datum, but elevations "shall" use NAVD 88. -/
theorem elevation_datum_conflict : elevationDefinedFrom ≠ elevationDatum := by decide

/-- § 2.22: every stated probability is exactly 1/N (tenths of a percent)
except the 3-year storm, given as 33 % for 33⅓ %. -/
theorem rainfall_table_exact_but_three_year :
    (rainfallFrequencies.filter fun n => statedProbability n != some (1000 / n)) = [3] := by
  decide

/-- §§ 2.02, 2.22: the base flood (1 %) is the 100-year frequency. -/
theorem base_flood_is_100_year : statedProbability 100 = some 10 ∧ inSfha 10 = true := by
  decide

/-- § 2.12 with the Preface: a 500-year event is not an Extreme Event, though
the Preface says today's 100-year rainfall is the old 500-year rainfall. -/
theorem five_hundred_year_not_extreme (d : Nat) :
    extremeEvent d 500 = false ∧ prefaceUpdated100MatchesOld 100 = some 500 := by
  simp [extremeEvent, prefaceUpdated100MatchesOld]

/-- §§ 2.01, 2.14: an AASHTO-only lab is an Accredited Laboratory but cannot
support a Geotechnical Engineer except on roadway design. -/
theorem aashto_lab_accredited_but_not_geotechnical :
    let l : Lab := ⟨false, true, false⟩
    accreditedLab l = true ∧ geotechnicalEngineer true true false l = false ∧
      geotechnicalEngineer true true true l = true := by decide

/-- § 2.01.a: no technical review without the fees. -/
theorem no_review_without_fees (docs : Bool) : readyForTechnicalReview false docs = false := by
  cases docs <;> rfl

/-- §§ 2.07, 3.01: an undelegated department member's act is not the County
Engineer's; a delegated one's is. -/
theorem delegation_needed :
    actsAsCountyEngineer (.departmentMember false) = false ∧
      actsAsCountyEngineer (.departmentMember true) = true := by decide

/-- § 3.02: a recommendation never changes the Department's decision. -/
theorem recommendation_not_binding {α : Type} (own : α) (r : Option α) :
    departmentDecision own r = own := rfl

/-- § 2.14.a vs §§ 4.03, 4.07: a residential lot with floodplain only outside
its buildable area is within the defined easement area, but no easement is
required. -/
theorem easement_definition_wider_than_trigger :
    let l : Lot := ⟨true, true, false⟩
    easementAreaByDefinition l = true ∧ easementRequired403 l = false ∧
      easementRequired407 l = false := by decide

/-- §§ 4.03 and 4.07 trigger the easement on the same facts. -/
theorem s403_s407_agree (l : Lot) : easementRequired403 l = easementRequired407 l := rfl

/-- § 2.27 vs § 4.04: lots of exactly 10 acres with no streets are not a
"Subdivision" under § 2.27, yet no § 4.04 exception covers them; at 10.01
acres both agree that no plat is needed. -/
theorem ten_acre_lots :
    let d := { Division.base with smallestPartAcres100 := 10_00 }
    isSubdivision d = false ∧ platExempt d = false ∧
      platExempt { d with smallestPartAcres100 := 10_01 } = true := by decide

/-- § 4.02 vs § 4.04: a division that § 4.04 says the county "may not
require" to be platted is, read literally, unlawful under § 4.02. -/
theorem s402_ignores_s404 :
    let d := { Division.base with agricultural := true }
    platExempt d = true ∧ isSubdivision d = true ∧ unlawful402 true true false = true := by
  decide

/-- § 4.04 vs LG § 232.0015(g): the county's veterans exception has no
public-parts condition. -/
theorem veterans_exception_wider_than_statute :
    let d := { Division.base with allToVeterans := true, laysOutPublicParts := true }
    exVeterans d = true ∧ statuteVeterans d = false := by decide

/-- § 4.04 vs LG § 232.0015(e): one of three lots sold to a stranger ends the
statutory exception; § 4.04's "the tract is transferred to another" does not
reach it. -/
theorem relatives_any_lot_vs_tract :
    let d := { Division.base with parts := 3, partsToNonRelatives := 1 }
    s404RelativesLost d = false ∧ statuteRelativesLost d = true := by decide

/-- § 4.04 omits LG § 232.0015(d): on the county's text the agricultural
exception is unchanged when the use stops; under the statute it ends. -/
theorem agricultural_use_ends :
    let d := { Division.base with agricultural := true }
    exAgricultural d = true ∧ statuteAgriculturalStillExempt d false = false := by decide

/-- § 4.04 ¶5: the state's exception has no location test, unlike the others. -/
theorem state_exception_inside_city :
    platExempt { Division.base with outsideCity := false, ownerIsState := true } = true := by
  decide

/-- § 4.04: laying out public parts defeats every exception except the
veterans' one. -/
theorem public_parts_defeat_all_but_veterans (d : Division) (h : d.laysOutPublicParts = true)
    (hv : d.allToVeterans = false) (hp : d.ownerIsPoliticalSubdivision = false) :
    platExempt d = false := by
  simp [platExempt, exAgricultural, exRelatives, exLargeLots, exVeterans, exState,
    exPoliticalSubdivision, exRetainAndTransfer, exUndividedOwners, h, hv, hp]

/-- § 4.03: the effective minimum is never below the county's. -/
theorem effective_at_least_county (county city : Nat) : county ≤ effectiveMinimum county city := by
  unfold effectiveMinimum; split <;> omega

/-- § 4.03: a city minimum stricter than the county's governs. -/
theorem stricter_city_governs (county city : Nat) (h : county ≤ city) :
    effectiveMinimum county city = city := by
  unfold effectiveMinimum; split <;> omega

/-- § 4.03: a 40-ft right-of-way fails whatever the Guidelines say. -/
theorem forty_foot_row_fails (g : Bool) : rowOk 40 g = false := by cases g <;> rfl

/-- § 4.03: with no modification under the County Criteria, single-family
setbacks run 25 / 20 / 10 ft and never exceed 25. -/
theorem setbacks (u : TractUse) (s : SetbackSide) :
    setbackApplies ⟨fun _ _ => none⟩ u s = minSetback u s ∧ minSetback u s ≤ 25 := by
  cases u <;> cases s <;> decide

/-- § 4.03: a conflict with LG § 232.0033(c) moves thoroughfare planning to
case-by-case review. -/
theorem thoroughfare_conflict : thoroughfarePlanning true = .caseByCase := rfl

/-- § 4.03: a plat without the restrictions certification fails, whatever else. -/
theorem restrictions_cert_required (p : Plat403) (h : p.restrictionsCertified = false) :
    meets403 p = false := by
  simp [meets403, h]

/-- § 4.05 vs § 4.09: in an ETJ the municipality is first under § 4.05; a
plat on County criteria goes to the County first under § 4.09. -/
theorem s405_s409_review_order :
    firstRecipients true = [.municipality] ∧ reviewOrder409 true = [.hced, .municipality] := by
  decide

/-- § 4.05: the dedicatory-language reference names § 4.07, which is about
Floodplain Easements; the language is in § 4.08. -/
theorem s405_wrong_cross_reference :
    (dedicatoryLanguageSection false).bind topicOf = some .floodplainEasements ∧
      topicOf 8 = some .dedicatoryLanguage := by decide

/-- § 4.05: the non-ETJ paragraph starts the review on submission; the "All
Plats" paragraph starts it only on the executed mylar and § 4.06 papers. -/
theorem two_review_starts :
    reviewStartsOnSubmission false true = true ∧ reviewStartsOnMylar false true true = false := by
  decide

/-- § 4.05: nothing is recorded until the Clerk's fees are paid. -/
theorem no_recording_without_fees (c : Bool) : recorded c false = false := by cases c <;> rfl

/-- § 4.05: a plat that does not meet § 4 gets comments, never a signature. -/
theorem failing_plat_gets_comments : reviewOutcome false = .comments := rfl

/-- § 4.07: the abandonment fee is whatever the single-family permit fee is;
today $75. -/
theorem abandonment_fee (s : FeeSchedule) :
    abandonmentFee s = s.sfrPermitOutsideFloodplain ∧ abandonmentFee currentFees = 75_00 :=
  ⟨rfl, rfl⟩

/-- § 4.07: the procedure needs a LOMR or LOMA; the prescribed dedication
language accepts any determination with Form 1226 and the fee. -/
theorem abandonment_narrower_than_dedication :
    abandonableByDedication true .otherDetermination true = true ∧
      abandonmentFiled true .otherDetermination true true true = false := by decide

/-- § 4.07: no abandonment without the Court. -/
theorem abandonment_needs_court (f : Bool) (m : MapChange) (p c : Bool) :
    abandonmentFiled f m p c false = false := by
  cases f <;> cases p <;> cases c <;> simp [abandonmentFiled]

/-- § 4.08: the natural drainage easement is 30 ft wide in all. -/
theorem drainage_easement_width : drainageEasementWidthFt = 30 := rfl

/-- § 4.08: exactly one of the two surveyor certificates is true of any plat. -/
theorem exactly_one_certificate (lots : List Bool) :
    outsideFormTrue lots = !inFormTrue lots := by
  induction lots with
  | nil => rfl
  | cons b t ih => cases b <;> simp_all [outsideFormTrue, inFormTrue]

/-- § 4.08: the certificate chosen is the true one. -/
theorem certificate_is_true (lots : List Bool) :
    (certificateFor lots = .buildableOutside) = (outsideFormTrue lots = true) := by
  rw [exactly_one_certificate]; unfold certificateFor
  cases inFormTrue lots <;> simp

/-- § 4.08: the easement language is needed exactly when § 4.07 needs an
easement. -/
theorem easement_language_when_required :
    complete408 false ⟨true, true, true, true, false⟩ = true ∧
      complete408 true ⟨true, true, true, true, false⟩ = false := by decide

/-- § 5.02 vs § 5.03: three plan and profile sheets need a cover sheet but no
general construction layouts; four need both. -/
theorem three_sheet_gap :
    coverSheetRequired 3 = true ∧ generalLayoutRequired true 3 = false ∧
      generalLayoutRequired true 4 = true := by decide

/-- § 5.02 vs § 4.06: a lot mapped in the floodplain whose ground is above the
BFE (in hundredths of a foot) is delineated on the plat but not on the plans;
an unmapped lot below the BFE the reverse. -/
theorem plan_and_plat_floodplain_tests_differ :
    platFloodplainRequired true = true ∧ planFloodplainRequired 50_10 50_00 = false ∧
      platFloodplainRequired false = false ∧ planFloodplainRequired 49_90 50_00 = true := by
  decide

/-- An 11 by 17 inch public improvement plan set, for § 5.02. -/
def halfSizeSet : PlanSet :=
  { planProfileSheets := 1, sealedEachSheet := true, coverSheet := false,
    vicinityMap := true, publicImprovement := true, widthIn := 11, heightIn := 17,
    reproducible := true, northArrowOnAllSheets := true, datumMatchesFirm := true,
    graphicStandardsAppendixC := true, floodplainDelineatedOnAllSheets := false }

/-- § 5.02: an 11 by 17 sheet fails for public improvements. -/
theorem half_size_fails : sheetSizeOk halfSizeSet = false := by decide

/-- A sample project for the § 5.03–5.06 examples. -/
def sampleProject : Project :=
  { planProfileSheets := 5, pavingOrUtility := true, earthworkChangesTopography := true,
    residentialLots := true, existingRoadway := false, commercialSitePlan := false,
    inPublicRow := true, esplanadeOrTurnLane := false, in10yrFloodplain := false,
    in100yrFloodplain := false, in500yrFloodplain := true, encroachesHctraRow := false,
    encroachesTxdotRow := true, trafficImpactAnalysisRequired := false,
    encroachesPipelineEasement := false, utilityConnections := true, encroachesWetlands := false,
    corpsPermitRequired := false, nonStandardItemsInRow := false, affectsCapitalProject := false }

/-- § 5.03: the sample residential paving project needs layouts and a grading plan. -/
example : layoutItems sampleProject =
    [.generalLayouts, .drainageAreaMap, .lotGradingPlan, .contours1ft, .sheetIndex,
     .matchLines, .proposedExistingLabels] := by decide

/-- § 5.03: every project needs a drainage area map. -/
theorem drainage_map_always (p : Project) : LayoutItem.drainageAreaMap ∈ layoutItems p := by
  simp [layoutItems]

/-- § 5.05: every project carries Appendix D notes. -/
theorem appendix_d_always (p : Project) : NotesAppendix.D ∈ requiredNotes p := by
  simp [requiredNotes]

/-- § 5.05: the sample project (in the 500-year floodplain, paving in ROW)
carries D, E and G. -/
example : requiredNotes sampleProject = [.D, .E, .G] := by decide

/-- § 5.06 as printed: encroaching TxDOT right-of-way alone triggers no TxDOT
approval; encroaching HCTRA right-of-way triggers both HCTRA and TxDOT. -/
theorem txdot_trigger_is_hctra :
    Approval.txdot ∉ requiredApprovals sampleProject (fun _ => false) ∧
      Approval.txdot ∈ requiredApprovals { sampleProject with encroachesHctraRow := true }
        (fun _ => false) := by decide

/-- § 5.06: HCFCD approval is required unless the County Engineer directs
otherwise. -/
theorem hcfcd_unless_waived (p : Project) :
    Approval.hcfcd ∈ requiredApprovals p (fun _ => false) := by
  simp [requiredApprovals, approvalTriggers]

/-- § 5.06: without the HCFCD approval no final approval. -/
theorem no_final_without_hcfcd (p : Project) (have_ : Approval → Bool)
    (h : have_ .hcfcd = false) : finalApprovalAllowed p (fun _ => false) have_ = false := by
  simp only [finalApprovalAllowed, List.all_eq_false]
  exact ⟨.hcfcd, hcfcd_unless_waived p, by simp [h]⟩

/-- § 1.01: with three of five members present, two votes are a majority of
those voting but not of the Court. -/
theorem amendment_readings_differ :
    mayAmendOfVoting 3 2 = true ∧ mayAmendOfMembers 5 2 = false := by decide

/-- § 1.02: a county-maintained right-of-way inside a city is covered. -/
theorem city_row_covered : regulationsApply false true = true := rfl

/-- § 2.29: land within 2,500 ft of the Ship Channel thread is not in the
Unincorporated Area, even outside any city. -/
theorem ship_channel_strip : unincorporatedArea false 2_500 = false := rfl

/-- § 4.01: development with no plan or plat required and no permit-required
finding: reading A forbids it without a permit, reading B allows it. -/
theorem s401_readings_differ :
    developmentAllowedA false false false false = false ∧
      developmentAllowedB false false false false = true := by decide

/-- § 2.24.A: exactly half the net land restricted is not a majority. -/
theorem half_is_not_majority : residentialSubdivision true 50 100 = false := rfl

/-- § 2.28: increasing impervious cover alone is a Substantial Modification. -/
theorem impervious_is_substantial : substantialModification true false false = true := rfl

/-- § 5.04: a detail at 1" = 10' horizontal and 1" = 5' vertical fails. -/
theorem unequal_scales_fail : specialDetailScaleOk 10 5 = false := rfl

/-- § 5.01: final review is not ready while comments are unaddressed. -/
theorem final_needs_comments_addressed (a b c : Bool) :
    finalReviewReady false a b c = false := rfl

/-! ## Citations -/

/-- County provisions this block encodes. -/
def countyCites : List (Nat × String) :=
  [(42, "Preface_To_Infrastructure_Regulations"),
   (42, "Sec_1.01_Authority_For_Infrastructure_Regulations"),
   (42, "Sec_1.02_-_Area_Covered_By_Infrastructure_Regulations"),
   (42, "Sec_2_Use_Of_Terms"),
   (42, "Sec_3.01_Administration_By_County_Engineer_Of_Infrastructure_Regulations"),
   (42, "Sec_3.02_Responsibility_Of_Other_Officials_Concerning_Infrastructure_Regulations"),
   (42, "Sec_4.01_Approval_Required"),
   (42, "Sec_4.02_Enforcement"),
   (42, "Sec_4.03_Plat_Criteria"),
   (42, "Sec_4.04_Exceptions"),
   (42, "Sec_4.05_Review_Procedures"),
   (42, "Sec_4.07_-_Floodplain_Easements_On_Plats"),
   (42, "Sec_4.08_Dedicatory_Language_And_Certificates_Required_On_Plats_Of_Property_Located_In_The_Unincorporated_Area_Of_Harris_County"),
   (42, "Sec_4.09_-_Alternative_Planning_Criteria"),
   (42, "Sec_5.01_Submittal_Procedures"),
   (42, "Sec_5.02_Construction_Plans_-_General"),
   (42, "Sec_5.03_-_Plan_Layout_Requirements"),
   (42, "Sec_5.04_-_Standard_Detail_Sheets"),
   (42, "Sec_5.05_Standard_Note_Requirements"),
   (42, "Sec_5.06_Supplemental_Requirements")]

#guard countyCitesExist countyCites

-- § 2 names "Subchapter 42B" as these regulations; in the code 42B is the
-- Residential Building Code Standards and these regulations are 42A.
#guard countyCitesExist [(42, "Subchapter_42B_-_Residential_Building_Code_Standards")]
#guard !countyCitesExist [(42, "Subchapter_42B_-_Infrastructure_Approval_And_Acceptance")]

/-- State sections the provisions rely on or cite: § 1.01's authority, § 4.03
(LG ch. 212, §§ 232.004, 232.0045, 232.0033), § 4.04 (LG § 232.0015, Gov't
Code ch. 573), § 4.05 (LG § 232.0025), § 2.14.a (Water Code § 16.315), § 2.29
(LG § 43.136). -/
def cites : List (Code × String) :=
  authorityStatutes ++
  [(.LG, "212.001"), (.LG, "232.004"), (.LG, "232.0045"), (.LG, "232.0033"),
   (.LG, "232.0015"), (.GV, "573.002"), (.LG, "232.0025"), (.WA, "16.315"), (.LG, "43.136")]

#guard citesExist cites

end TxLaw.Harris.Rules.RoadsPlats
