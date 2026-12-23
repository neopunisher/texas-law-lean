import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42, Subchapter 42D: Houston sign code, Secs 4610–4612

Chapter 42 of the county code reproduces the City of Houston sign code
(Chapter 46 of the Houston Building Code). This block covers:

* **Sec 4610** – designation of scenic or historical rights-of-way or
  districts by citizen petition: the petition tests, the 90/45/14-day clocks,
  the Council's four findings, effective dates and the one-year bar on a
  repeated petition.
* **Sec 4611** – on-premise signs: the number limits per business, wall and
  projecting sign limits, containment on the premises, the extra limits on
  residential and scenic rights-of-way, business purpose, relocation after a
  public taking, special employment districts and identifying numbers.
* **Sec 4612** – off-premise signs: the ban on new permits and its real estate
  exception, location, spacing (text and Table No. 4612), set-back, removal
  from scenic areas, column counts, the visibility triangle, abandonment and
  the annual list.

Written from the text in `data/derived/harris/text.jsonl`, in three passes as
in `TxLaw.Rules.Theft`: 1. types, 2. the text clause by clause, 3. statements
and proofs. Lengths are in feet, areas in square feet, periods in days unless
a doc comment says otherwise. Definitions from Sec 4602/4603 (on-premise,
off-premise, scenic or historical right-of-way, commercial activity) are
modelled locally as Boolean facts; another block encodes Sec 4602.

The source text carries no subsection letters; letters used in cross-references
are inferred from paragraph order, e.g. Sec 4611(a) = general rights-of-way,
4611(b) = residential/scenic, 4612(e) = removal from scenic areas, which
matches the way the text cites itself.

Findings stated as theorems rather than settled silently:
* Sec 4610 says designation is effective for off-premise signs "immediately
  ... consistent with Section 4612(e)", but Sec 4612(e) and the next sentence
  of Sec 4610 itself give six years (`offPremise_effective_conflict`).
* Sec 4610's criterion "has scenic or historical significance" is implied by
  the next one, "significance sufficient to justify preservation"
  (`criterion2_redundant`).
* Sec 4610's hearing must be at least 14 days after the posted notice and
  within 45 days of filing, so it falls in days 14–45 after filing
  (`hearing_window`); a petition's signatures can span 60 days but it may be
  filed up to 90 days after the first one (`collection_then_filing`).
* Sec 4611(a) lists two sets of number limits for general rights-of-way. The
  first caps ground + projecting + fence + flag signs at two per business, so
  the second list's "three on premise projecting signs" can never be used
  (`three_projecting_unreachable`); its roof + wall cap of four is tighter than
  the second list's 3 + 3 (`roof_wall_four_binds`).
* Sec 4611(b) for ground signs reads "comply with ... Table I of Section
  4609 of this Code.not exceed 12 feet in height or 75 square feet" – two
  versions run together. Table I is not in this block; the 12 ft / 75 sq ft
  figures are encoded and Table I is a parameter.
* Sec 4611(d) lists acquisition by "the City, the state, or any political
  subdivision" (item 1) *and* acquisition "by the city" (item 2) as joint
  conditions, so a state taking never qualifies (`state_taking_fails_4611d`).
* Sec 4612(c) spacing: "from 100 to 300" and "up to 100" both cover a
  100 sq ft face (`hundred_square_feet_overlap`); Table No. 4612 puts 300 sq ft
  in both its "100-300" row and its "300-900" column
  (`table_300_ambiguous`), and gives 500 ft for Interstate signs that the text
  exempts from spacing altogether (`interstate_table_vs_text`). Otherwise the
  table is the larger of the two signs' text distances (`table_is_max_of_text`).
* Sec 4612(i): a list "as of January 1" must be filed "on or before January 1"
  (`list_only_on_jan1`).

Not modelled: the drawing of the visibility triangle ("triangular areas shown
below" – no drawing is in the data, so only the 45-foot rule is encoded), the
form of the petition and of the annual list beyond their items, and what is
"architecturally compatible". This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.SignsHouston4

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The kind of right-of-way a sign is on (Sec 4611(a), (b)). -/
inductive RowKind where
  | general | residential | scenicHistorical
  deriving DecidableEq, Repr

/-- The state and federal regimes Secs 4610(b), 4612(c), 4612(e) exempt:
"on the Federal Primary System and subject to ... Article IV of the Texas
Litter Abatement Act" or "subject to ... the Federal Highway Beautification
Act". -/
structure Protected where
  lawfulOnKeyDate : Bool
  onFederalPrimary : Bool
  subjectTexasAct : Bool
  subjectFederalAct : Bool
  deriving DecidableEq, Repr

/-- The exemption test (the same wording in Secs 4610(b), 4612(c)(4)(i), 4612(e)). -/
def Protected.exempt (p : Protected) : Bool :=
  p.lawfulOnKeyDate && ((p.onFederalPrimary && p.subjectTexasAct) || p.subjectFederalAct)

/-! ## 2. The text, clause by clause -/

/-! ### Sec 4610: scenic or historical rights-of-way or districts -/

/-- A citizen petition, Sec 4610(d)–(e). Days are counted from an arbitrary epoch. -/
structure Petition where
  /-- Front footage owned by signing owners along the right-of-way (feet). -/
  signedFrontage : Nat
  totalFrontage : Nat
  /-- Area owned by signing owners in a proposed district (any unit). -/
  signedArea : Nat
  totalArea : Nat
  /-- Signatures of citizens of the application area above the age of 18. -/
  adultCitizenSignatures : Nat
  firstSignatureDay : Nat
  lastSignatureDay : Nat
  /-- States the signatories' desire for designation. -/
  statesDesire : Bool
  filedDay : Nat
  deriving Repr

/-- Sec 4610(d)(1): owners representing 20 percent of the front footage *or*
20 percent of the total area. -/
def ownerShareMet (p : Petition) : Bool :=
  (p.totalFrontage > 0 && 5 * p.signedFrontage ≥ p.totalFrontage) ||
  (p.totalArea > 0 && 5 * p.signedArea ≥ p.totalArea)

/-- Sec 4610(d)(2): "at least 1,000 citizens ... above the age of 18 years old".
Whether an 18-year-old is "above the age of 18" is not said; the count given
here is of signers the reader counts as qualifying. -/
def citizenCountMet (p : Petition) : Bool := p.adultCitizenSignatures ≥ 1000

/-- Sec 4610(d)(3): collected "within a 60-calendar-day period". -/
def collectionMet (p : Petition) : Bool :=
  p.firstSignatureDay ≤ p.lastSignatureDay && p.lastSignatureDay - p.firstSignatureDay ≤ 60

/-- Sec 4610(e): submitted "within 90 calendar days of the date of the first signature". -/
def filingMet (p : Petition) : Bool :=
  p.firstSignatureDay ≤ p.filedDay && p.filedDay - p.firstSignatureDay ≤ 90

/-- Sec 4610(d)–(e): may the petition be considered at all. -/
def petitionValid (p : Petition) : Bool :=
  ownerShareMet p && citizenCountMet p && collectionMet p && p.statesDesire && filingMet p

/-- Sec 4610(f)–(g): the hearing within 45 days of filing, notice posted at
least 14 days before it. Notice is of "the filing", so it is posted on or
after the filing day. -/
def hearingTimely (filed notice hearing : Nat) : Bool :=
  filed ≤ notice && notice + 14 ≤ hearing && hearing ≤ filed + 45

/-- Sec 4610(h): the four determinations. -/
structure Findings where
  complies : Bool
  significance : Bool
  sufficientToPreserve : Bool
  servesPublic : Bool
  deriving DecidableEq, Repr

/-- Sec 4610(i): designate if a majority of Council finds all criteria met.
`votesFor` of `council` members find all four criteria met. -/
def designates (council votesFor : Nat) (f : Findings) : Bool :=
  2 * votesFor > council && f.complies && f.significance && f.sufficientToPreserve && f.servesPublic

/-- The model's reading: significance sufficient to justify preservation
presupposes significance. -/
def Findings.coherent (f : Findings) : Bool := !f.sufficientToPreserve || f.significance

/-- Sec 4610(i), first two sentences: when designation becomes effective for
existing signs, in years after designation. -/
def effectiveYears (onPremise : Bool) (readSixYearSentence : Bool) : Nat :=
  if onPremise then 6 else if readSixYearSentence then 6 else 0

/-- Sec 4610(i), last sentence: after designation no new off-premise signs, and
new on-premise signs only if they conform with Sec 4611(b). -/
def newSignAllowedAfterDesignation (offPremise conformsB : Bool) : Bool :=
  !offPremise && conformsB

/-- Sec 4610(j): a failed petition bars a new one for any portion of the same
area until one year from filing of the prior one (365 days in this model; the
text says "one year"). -/
def repeatPetitionConsidered (priorFiled newFiled : Nat) : Bool :=
  newFiled ≥ priorFiled + 365

/-- Sec 4610(b): exemption from the section. -/
def s4610Applies (p : Protected) : Bool := !p.exempt

/-- Sec 4610(k): Council may also designate without a petition. -/
def councilMayDesignateWithoutPetition : Bool := true

/-! ### Sec 4611: on-premise signs -/

/-- The on-premise signs of one business, by class. -/
structure OnPremise where
  ground : Nat := 0
  projecting : Nat := 0
  fence : Nat := 0
  flag : Nat := 0
  roof : Nat := 0
  wall : Nat := 0
  marquee : Nat := 0
  deriving DecidableEq, Repr

def OnPremise.total (s : OnPremise) : Nat :=
  s.ground + s.projecting + s.fence + s.flag + s.roof + s.wall + s.marquee

/-- The "ground sign, projecting sign, fence sign or flag sign" group of
Sec 4611(a)(1)(a). -/
def OnPremise.gpff (s : OnPremise) : Nat := s.ground + s.projecting + s.fence + s.flag

/-- Sec 4611(a)(1)(a): one ground/projecting/fence/flag sign per frontage, or two
along a frontage over 350 ft spaced at least 350 ft apart; never more than two
in all. `frontages` lists each frontage's length and, where two signs are on it,
their spacing. Read: per-frontage count ≤ 1, or ≤ 2 when the frontage is over
350 ft and the two are ≥ 350 ft apart. -/
structure Frontage where
  length : Nat
  signs : Nat
  spacing : Nat
  deriving DecidableEq, Repr

def frontageOk (f : Frontage) : Bool :=
  f.signs ≤ 1 || (f.signs == 2 && f.length > 350 && f.spacing ≥ 350)

/-- Sec 4611(a)(1) first list. -/
def firstListOk (s : OnPremise) (fs : List Frontage) : Bool :=
  s.total ≤ 5 && fs.all frontageOk && s.gpff ≤ 2 &&
  (fs.map (·.signs)).sum == s.gpff &&
  s.roof + s.wall ≤ 4 && s.marquee ≤ 3

/-- Sec 4611(a) second list ("Signs on General Rights-of-way"). -/
def secondListOk (s : OnPremise) : Bool :=
  s.total ≤ 5 && s.ground ≤ 2 && s.wall ≤ 3 && s.roof ≤ 3 && s.projecting ≤ 3 && s.marquee ≤ 3

/-- Physical limits of Sec 4611(a): wall signs ≤ 50 percent of wall surface and
not above the roofline; projecting signs not above the building's uppermost
portion unless Sec 4609(m)(5) allows (`exc4609m5`). -/
structure Placement where
  wallSignArea : Nat := 0
  wallSurface : Nat := 0
  wallAboveRoofline : Bool := false
  projectingAboveTop : Bool := false
  exc4609m5 : Bool := false
  deriving DecidableEq, Repr

def placementOk (p : Placement) : Bool :=
  2 * p.wallSignArea ≤ p.wallSurface && !p.wallAboveRoofline &&
  (!p.projectingAboveTop || p.exc4609m5)

/-- Sec 4611(a), containment: wholly within the premises, except signs lawfully
permitted or erected before the effective date; a projecting sign may reach up
to 10 ft out from the building and no closer than 2 ft behind the curb line.
`overRow` is how far (ft) it extends onto the right-of-way, `outFromBuilding`
its extension from the building, `behindCurb` its distance behind the curb. -/
def containmentOk (preEffective projecting : Bool) (overRow outFromBuilding behindCurb : Nat) : Bool :=
  preEffective || overRow == 0 || (projecting && outFromBuilding ≤ 10 && behindCurb ≥ 2)

/-- Sec 4611(a) and (b)(2): spectacular signs. Prohibited on general rights-of-way
except as Sec 4608(m) provides; prohibited outright on residential and scenic ones. -/
def spectacularAllowed (k : RowKind) (exc4608m : Bool) : Bool :=
  match k with
  | .general => exc4608m
  | _ => false

/-- Sec 4611(b)(1): ground sign limits on residential and scenic rights-of-way,
12 ft and 75 sq ft, plus whatever Table I of Sec 4609 allows (parameter
`tableI`, not in this block). -/
def groundOkB (tableI : Nat → Nat → Bool) (height area : Nat) : Bool :=
  tableI height area && height ≤ 12 && area ≤ 75

/-- Sec 4611(b)(3): electrical signs. -/
structure Electrical where
  bulbs : Nat
  maxBulbWatts : Nat
  volts : Nat
  indirectOnly : Bool
  deriving DecidableEq, Repr

def electricalOkB (e : Electrical) : Bool :=
  e.bulbs ≤ 10 && e.maxBulbWatts ≤ 100 && e.volts ≤ 120 && e.indirectOnly

/-- Sec 4611(b): all of (a) plus the extra limits, on residential and scenic
rights-of-way. -/
def onPremiseOk (k : RowKind) (s : OnPremise) (fs : List Frontage) (p : Placement)
    (spectaculars : Nat) (exc4608m : Bool) (groundB elecB : Bool) : Bool :=
  firstListOk s fs && secondListOk s && placementOk p &&
  (spectaculars == 0 || spectacularAllowed k exc4608m) &&
  (k == .general || (groundB && elecB))

/-- Sec 4611(c): a sign not connected with a business purpose is an off-premise sign. -/
def treatedAsOffPremise (claimedOnPremise businessPurpose : Bool) : Bool :=
  !claimedOnPremise || !businessPurpose

/-- Sec 4611(d): relocation of an oversize on-premise sign after a public taking. -/
inductive Acquirer where
  | city | state | politicalSubdivision | privateParty
  deriving DecidableEq, Repr

structure Relocation where
  validOperatingPermit : Bool
  exceedsHeightSize : Bool
  acquirer : Acquirer
  samePremises : Bool
  sameHeightSizeAsPermit : Bool
  noSubstantialMaterialChange : Bool
  otherwiseConforms : Bool
  deriving DecidableEq, Repr

/-- Item (1): taken by the City, the state or a political subdivision. -/
def item1 (r : Relocation) : Bool := r.acquirer != .privateParty
/-- Item (2): taken by the city. -/
def item2 (r : Relocation) : Bool := r.acquirer == .city

/-- Sec 4611(d): items (1)–(4) are joined by "and" (after (2) and (3)). -/
def mayRelocateNonconforming (r : Relocation) : Bool :=
  r.validOperatingPermit && r.exceedsHeightSize && r.samePremises &&
  item1 r && item2 r && r.sameHeightSizeAsPermit && r.noSubstantialMaterialChange &&
  r.otherwiseConforms

/-! #### Sec 4611(e): special employment districts -/

/-- Sec 4611(e)(1): "not ... on the average more than two on-premise ground signs per acre". -/
def sedDensityOk (groundSigns acres : Nat) : Bool := groundSigns ≤ 2 * acres

/-- Sec 4611(e)(2): a ground sign in a special employment district. -/
structure SedSign where
  directionsOrIdentifiesOnly : Bool
  identifiesDistrict : Bool
  graphicArea : Nat
  faceArea : Nat
  otherwiseComplies : Bool
  directorFindsTrafficHelped : Bool
  deriving DecidableEq, Repr

def sedSignOk (s : SedSign) : Bool :=
  s.directionsOrIdentifiesOnly && s.identifiesDistrict && 10 * s.graphicArea ≤ s.faceArea &&
  s.otherwiseComplies && s.directorFindsTrafficHelped

/-- Sec 4611(e)(3)(a): the petition. "The signatures of 90 percent of the
property owners of the total area of the tracts" is read as owners of
90 percent of the area (a choice; the words could also mean 90 percent of the
owners). -/
structure SedPetition where
  signingOwnersArea : Nat
  totalArea : Nat
  verifiedStatement : Bool
  surveyedPlat : Bool
  removalPlan : Bool
  landscapingPlanReviewed : Bool
  deriving DecidableEq, Repr

def sedPetitionOk (p : SedPetition) : Bool :=
  p.totalArea > 0 && 10 * p.signingOwnersArea ≥ 9 * p.totalArea &&
  p.verifiedStatement && p.surveyedPlat && p.removalPlan && p.landscapingPlanReviewed

/-- Sec 4611(e)(3)(b): the hearing is called within thirty days of filing a
compliant petition. -/
def sedHearingCalledTimely (filed called : Nat) : Bool := filed ≤ called && called ≤ filed + 30

/-- Sec 4611(e)(3)(c)–(d): the designation stands only while noncompliant signs
are removed and the landscaping is kept; on revocation after notice and
hearing, owners have six months (180 days in this model) to bring signs into
compliance. -/
def sedDesignationStands (signsRemoved landscapingKept : Bool) : Bool :=
  signsRemoved && landscapingKept

def sedComplianceDeadline (revokedDay : Nat) : Nat := revokedDay + 180

/-- Sec 4611(f): identifying number on at least one ground sign structure;
permanently affixed outside, contrasting colour, at least 3 inches. -/
structure IdNumber where
  postedOnSomeGroundSign : Bool
  permanentOutside : Bool
  contrasting : Bool
  heightInches : Nat
  distinctOnPremises : Bool
  deriving DecidableEq, Repr

def idNumberOk (hasGroundSign : Bool) (n : IdNumber) : Bool :=
  !hasGroundSign ||
  (n.postedOnSomeGroundSign && n.permanentOutside && n.contrasting && n.heightInches ≥ 3 &&
   n.distinctOnPremises)

/-! ### Sec 4612: off-premise signs -/

/-- Sec 4612(b): from the effective date no new construction permits for
off-premise signs, except real estate sale/rental signs of at most 40 sq ft,
"for a single three-year term". -/
def newOffPremisePermit (realEstate : Bool) (area : Nat) : Bool :=
  realEstate && area ≤ 40

def realEstateTermYears : Nat := 3

/-- Sec 4612(c)(1)–(3): general location. -/
def offPremiseLocationOk (feetToCommercial : Nat) (predominantlyResidential viewableFromScenic : Bool) :
    Bool :=
  feetToCommercial ≤ 800 && !predominantlyResidential && !viewableFromScenic

/-- Sec 4612(c)(4), text: the distance a sign of face area `a` (sq ft) must keep
from other off-premise signs on the same side. "Up to 100" and "from 100 to 300"
both cover 100; the larger figure (200) is used, a choice. -/
def textSpacing (a : Nat) : Nat :=
  if a > 300 then 400 else if a ≥ 100 then 200 else 100

/-- The other reading of a 100 sq ft face ("up to 100" → 100 ft). -/
def textSpacingAlt (a : Nat) : Nat :=
  if a > 300 then 400 else if a > 100 then 200 else 100

/-- Size classes of Table No. 4612. -/
inductive Band where
  | large | medium | small
  deriving DecidableEq, Repr

/-- Rows of Table No. 4612: "In excess of 300", "100-300", "Less than 100". -/
def rowBand (a : Nat) : Band := if a > 300 then .large else if a ≥ 100 then .medium else .small

/-- Columns of Table No. 4612: "Area 300-900", "Area 100-300", "Area less than 100". -/
def colBand (a : Nat) : Band := if a ≥ 300 then .large else if a ≥ 100 then .medium else .small

def Band.dist : Band → Nat
  | .large => 400 | .medium => 200 | .small => 100

/-- Table No. 4612: the matrix as printed. -/
def tableEntry : Band → Band → Nat
  | .large, _ => 400
  | .medium, .large => 400
  | .medium, _ => 200
  | .small, .large => 400
  | .small, .medium => 200
  | .small, .small => 100

/-- Last row of Table No. 4612: "All signs on Interstate and Freeway Primary System 500". -/
def tableInterstate : Nat := 500

/-- Sec 4612(c)(4): text spacing between two signs, the larger requirement of
the two (no sign of a size class "shall be located within" its distance "of
another off-premise sign"); no
spacing on the Interstate and Freeway Primary System. -/
def requiredSpacing (interstate : Bool) (a b : Nat) : Nat :=
  if interstate then 0 else max (textSpacing a) (textSpacing b)

/-- Sec 4612(c)(4)(i)–(iv): exceptions and counting rules. -/
structure SpacingCase where
  protected_ : Protected
  /-- Only one sign within the distances is visible at a time. -/
  obstructed : Bool
  /-- At an intersection, each viewed primarily from a separate street. -/
  separateStreets : Bool
  onCorner : Bool
  /-- Distance (ft) measured parallel to the street edge, same side. -/
  distance : Nat
  deriving DecidableEq, Repr

/-- Sec 4612(c)(4): spacing satisfied. Double-faced and V-type signs count as
one with the largest face governing, so callers pass the largest face.
**A choice:** "shall be located within 400 feet of another" is read as a spacing
of 400 feet, so a sign exactly 400 feet away passes; Table No. 4612 gives the
same figures as the "Distance to Other Signs in Feet". Read to the letter, a sign
at exactly 400 feet is within 400 feet and would fail. The corner rule says
"less than 25 feet", so 25 passes on either reading. -/
def spacingOk (interstate : Bool) (largestA largestB : Nat) (c : SpacingCase) : Bool :=
  c.protected_.exempt || c.obstructed ||
  (c.separateStreets && (!c.onCorner || c.distance ≥ 25)) ||
  c.distance ≥ requiredSpacing interstate largestA largestB

/-- Sec 4612(d): within the front building line (or property line) and at
least 20 ft from any curb. -/
def setbackOk (withinLine : Bool) (feetToCurb : Nat) : Bool := withinLine && feetToCurb ≥ 20

/-- Sec 4612(e): existing off-premise signs on scenic areas are removed six years
after designation unless protected. Returns the removal year, if any. -/
def scenicRemovalYear (p : Protected) (designationYear : Nat) : Option Nat :=
  if p.exempt then none else some (designationYear + 6)

/-- Sec 4612(f): maximum columns of a structure built after May 1, 1975 off the
Interstate system; `none` = no limit. -/
def maxColumns (builtAfterMay1975 interstate : Bool) (faceArea : Nat) : Option Nat :=
  if builtAfterMay1975 && !interstate then some (if faceArea > 300 then 3 else 2) else none

/-- Sec 4612(f), last sentence: conversions of side-by-side or stacked
structures are covered when their combined face is 700 sq ft or less. -/
def conversionCovered (combinedFace : Nat) : Bool := combinedFace ≤ 700

/-- Sec 4612(g): within 45 ft of an intersection (or the triangles drawn,
absent from the data), no part of the face lower than 8 ft above grade. -/
def visibilityOk (feetToIntersection faceBottom : Nat) : Bool :=
  feetToIntersection > 45 || faceBottom ≥ 8

/-- Sec 4612(h): abandonment – 120 consecutive days with no copy is a violation;
30 days after notice to restore or remove; then the Sec 4606(e) bond is forfeited. -/
def abandoned (blankDays : Nat) : Bool := blankDays ≥ 120

def bondForfeited (blankDays noticeDay today : Nat) (restoredOrRemoved : Bool) : Bool :=
  abandoned blankDays && !restoredOrRemoved && today > noticeDay + 30

/-- Sec 4612(i): the annual list, "as of January 1", filed "on or before
January 1". Day of year 1 = January 1. The list must reflect January 1 and be
filed no later than January 1 of the same year. -/
def listTimely (asOfDay filedDay : Nat) : Bool := asOfDay == 1 && filedDay ≤ 1 && filedDay ≥ asOfDay

/-- Sec 4612(i): the items each entry must give. -/
structure ListEntry where
  location : Bool
  type_ : Bool
  dimensions : Bool
  facing : Bool
  permitNumber : Bool
  deriving DecidableEq, Repr

def listEntryOk (e : ListEntry) : Bool :=
  e.location && e.type_ && e.dimensions && e.facing && e.permitNumber

/-! ## 3. Statements and proofs -/

/-- Sec 4610(i) contradicts itself on off-premise signs: "effective immediately"
by its second sentence, six years by its third and by Sec 4612(e). -/
theorem offPremise_effective_conflict :
    effectiveYears false false = 0 ∧ effectiveYears false true = 6 ∧
    scenicRemovalYear ⟨false, false, false, false⟩ 0 = some 6 := by decide

/-- Sec 4610(h): the second criterion adds nothing once the third is found. -/
theorem criterion2_redundant (f : Findings) (h : f.coherent = true)
    (h3 : f.sufficientToPreserve = true) : f.significance = true := by
  cases f; simp_all [Findings.coherent]

/-- Sec 4610(f)–(g): the hearing falls between day 14 and day 45 after filing. -/
theorem hearing_window (filed notice hearing : Nat) (h : hearingTimely filed notice hearing = true) :
    filed + 14 ≤ hearing ∧ hearing ≤ filed + 45 := by
  simp [hearingTimely] at h; omega

/-- A hearing cannot be timely if held within 13 days of filing. -/
theorem no_hearing_before_day14 (filed notice : Nat) :
    hearingTimely filed notice (filed + 13) = false := by
  simp [hearingTimely]; omega

/-- Sec 4610(d)(3), (e): a petition whose signatures took the full 60 days
still has 30 days to be filed; one filed later than 90 days after the first
signature fails however short the collection. -/
theorem collection_then_filing (p : Petition) (h : filingMet p = true) :
    p.filedDay ≤ p.firstSignatureDay + 90 := by
  simp [filingMet] at h; omega

/-- Sec 4610(i): a minority never designates, whatever the findings. -/
theorem minority_never_designates (c v : Nat) (f : Findings) (h : 2 * v ≤ c) :
    designates c v f = false := by
  simp [designates]; intro h'; omega

/-- Sec 4610(j): a petition refiled 364 days later is not considered. -/
theorem repeat_bar : repeatPetitionConsidered 0 364 = false ∧ repeatPetitionConsidered 0 365 = true := by
  decide

/-- Sec 4610(i): after designation no new off-premise sign, whatever else. -/
theorem no_new_offpremise (c : Bool) : newSignAllowedAfterDesignation true c = false := by
  simp [newSignAllowedAfterDesignation]

/-- Sec 4611(a): the second list's three projecting signs cannot be used,
because the first list caps ground + projecting + fence + flag at two. -/
theorem three_projecting_unreachable (s : OnPremise) (fs : List Frontage)
    (h : firstListOk s fs = true) : s.projecting ≤ 2 := by
  have h2 : decide (s.gpff ≤ 2) = true := by
    revert h; unfold firstListOk; cases decide (s.gpff ≤ 2) <;> simp
  have := of_decide_eq_true h2
  unfold OnPremise.gpff at this; omega

/-- Sec 4611(a): roof + wall ≤ 4 binds where the second list alone would allow 3 + 3 – 1 = 5. -/
theorem roof_wall_four_binds :
    secondListOk { roof := 3, wall := 2 } = true ∧ firstListOk { roof := 3, wall := 2 } [] = false := by
  decide

/-- Sec 4611(a): never more than five on-premise signs. -/
theorem at_most_five (s : OnPremise) (h : secondListOk s = true) : s.total ≤ 5 := by
  simp [secondListOk] at h; omega

/-- Sec 4611(a)(1)(a): a frontage of exactly 350 ft gets one sign only. -/
theorem frontage_350_one_sign : frontageOk ⟨350, 2, 400⟩ = false ∧ frontageOk ⟨351, 2, 350⟩ = true := by
  decide

/-- Sec 4611(a)/(b): spectacular signs are never allowed off general rights-of-way. -/
theorem spectacular_banned_off_general (k : RowKind) (e : Bool) (h : k ≠ .general) :
    spectacularAllowed k e = false := by
  cases k <;> simp_all [spectacularAllowed]

/-- Sec 4611(b)(1): a 13-ft ground sign fails on a residential right-of-way whatever Table I says. -/
theorem ground_13ft_fails (t : Nat → Nat → Bool) (a : Nat) : groundOkB t 13 a = false := by
  simp [groundOkB]

/-- Sec 4611(b)(3): 11 bulbs fail. -/
theorem eleven_bulbs_fail : electricalOkB ⟨11, 60, 120, true⟩ = false := by decide

/-- Sec 4611(c): a sign without a business purpose is off-premise. -/
theorem no_purpose_offpremise (c : Bool) : treatedAsOffPremise c false = true := by
  simp [treatedAsOffPremise]

/-- Sec 4611(d): items (1) and (2) are both required, so a taking by the state
(or a political subdivision other than the city) never allows nonconforming
relocation, although item (1) names them. -/
theorem state_taking_fails_4611d (r : Relocation) (h : r.acquirer = .state) :
    mayRelocateNonconforming r = false := by
  simp [mayRelocateNonconforming, item2, h]

/-- … and item (1) is then redundant: whatever item (2) admits, item (1) does too. -/
theorem item1_redundant (r : Relocation) (h : item2 r = true) : item1 r = true := by
  cases r with
  | mk a b c d e f g => cases c <;> simp_all [item1, item2]

/-- Sec 4611(e)(1): ten acres support at most twenty ground signs. -/
theorem sed_density : sedDensityOk 20 10 = true ∧ sedDensityOk 21 10 = false := by decide

/-- Sec 4611(e)(2): graphics over 10 percent of the face disqualify the sign. -/
theorem sed_graphics (s : SedSign) (h : 10 * s.graphicArea > s.faceArea) : sedSignOk s = false := by
  simp [sedSignOk]; intro _ _ h'; omega

/-- Sec 4611(e)(3)(a): owners of 89 percent of the area are not enough. -/
theorem sed_89_percent_fails : sedPetitionOk ⟨89, 100, true, true, true, true⟩ = false := by decide

/-- Sec 4611(f): a 2-inch number fails. -/
theorem id_two_inches_fails : idNumberOk true ⟨true, true, true, 2, true⟩ = false := by decide

/-- Sec 4612(b): no new off-premise permit for anything but a ≤ 40 sq ft real estate sign. -/
theorem only_real_estate_new (r : Bool) (a : Nat) (h : newOffPremisePermit r a = true) :
    r = true ∧ a ≤ 40 := by
  simp [newOffPremisePermit] at h; exact h

/-- Sec 4612(c)(4): "up to 100" and "from 100 to 300" overlap at exactly
100 sq ft; the two readings give 100 ft and 200 ft. -/
theorem hundred_square_feet_overlap : textSpacing 100 = 200 ∧ textSpacingAlt 100 = 100 := by decide

/-- Table No. 4612: a 300 sq ft sign is in the "100-300" row but the "300-900"
column, so its distance to a 150 sq ft sign depends on which sign is read
first (200 ft one way, 400 ft the other). -/
theorem table_300_ambiguous :
    tableEntry (rowBand 300) (colBand 150) = 200 ∧ tableEntry (rowBand 150) (colBand 300) = 400 := by
  decide

/-- Table No. 4612 for faces other than exactly 300 sq ft is the larger of the
two signs' text distances (using the 200-ft reading at 100 sq ft), except
when the column sign is exactly 300 sq ft. -/
theorem table_is_max_of_text (a b : Nat) (hb : b ≠ 300) :
    tableEntry (rowBand a) (colBand b) = max (textSpacing a) (textSpacing b) := by
  simp only [tableEntry, rowBand, colBand, textSpacing]
  by_cases h1 : a > 300 <;> by_cases h2 : a ≥ 100 <;> by_cases h3 : b ≥ 300 <;>
    by_cases h4 : b > 300 <;> by_cases h5 : b ≥ 100 <;> simp [h1, h2, h3, h4, h5] <;> omega

/-- Sec 4612(c)(4) exempts Interstate signs from spacing; Table No. 4612 gives
them 500 ft. -/
theorem interstate_table_vs_text (a b : Nat) :
    requiredSpacing true a b = 0 ∧ tableInterstate = 500 := by
  simp [requiredSpacing, tableInterstate]

/-- Sec 4612(c)(4)(iii): corner signs viewed from separate streets still need 25 ft. -/
theorem corner_25ft :
    spacingOk false 50 50 ⟨⟨false, false, false, false⟩, false, true, true, 24⟩ = false ∧
    spacingOk false 50 50 ⟨⟨false, false, false, false⟩, false, true, true, 25⟩ = true := by decide

/-- Sec 4612(f): a 300 sq ft face gets two columns, a 301 sq ft face three. -/
theorem columns_edge : maxColumns true false 300 = some 2 ∧ maxColumns true false 301 = some 3 := by
  decide

/-- Sec 4612(h): forfeiture only after 120 blank days and 30 days after notice. -/
theorem forfeit_needs_both (b n t : Nat) (h : bondForfeited b n t false = true) :
    b ≥ 120 ∧ t > n + 30 := by
  simp [bondForfeited, abandoned] at h; omega

/-- Sec 4612(i): the list can only be filed on January 1 itself. -/
theorem list_only_on_jan1 (a f : Nat) (h : listTimely a f = true) : a = 1 ∧ f = 1 := by
  simp [listTimely] at h; omega

/-! ### Examples -/

/-- A valid scenic petition: 25 percent of frontage, 1,200 signers over 40 days,
filed on day 80. -/
example : petitionValid ⟨250, 1000, 0, 0, 1200, 0, 40, true, 80⟩ = true := by decide

/-- Filed on day 91: too late. -/
example : petitionValid ⟨250, 1000, 0, 0, 1200, 0, 40, true, 91⟩ = false := by decide

/-- Two 120 sq ft signs need 200 ft; a 400 sq ft one near a 50 sq ft one needs 400 ft. -/
example : requiredSpacing false 120 120 = 200 ∧ requiredSpacing false 400 50 = 400 := by decide

/-- A business with 2 ground signs on a 400-ft frontage 360 ft apart, 2 wall
signs and 1 marquee sign. -/
example : firstListOk { ground := 2, wall := 2, marquee := 1 } [⟨400, 2, 360⟩] = true := by decide

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(42, "Sec_4610"), (42, "Sec_4611"), (42, "Sec_4612")]

#guard countyCitesExist countyCites

/-- Sec 4610 and 4612 name the Texas Litter Abatement Act, Art. 4477-9a, and the
Federal Highway Beautification Act, neither in the corpus. -/
def cites : List (Code × String) := []

#guard citesExist cites

end TxLaw.Harris.Rules.SignsHouston4
