import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42, Subchapter 42A: infrastructure approval and acceptance

The *Regulations of Harris County, Texas for the Approval and Acceptance of
Infrastructure* (adopted 12-18-2018, amended through 10-10-2023) as they appear
in the county code. In the source this is **Subchapter 42A**; Subchapter 42B is
the residential building code standards. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – street classes, outfalls, units.
2. **The text, clause by clause** – recordation (§ 4.06: title report, tax
   receipts, administrative fees, financial surety); drainage design (§ 6.02:
   runoff coefficients, pipe and easement sizes, gutter runs, slab elevation,
   ponding, roadside ditches); storm water detention (§ 6.03: exemptions,
   storage rates, drain time, basin and restrictor sizes); pavement (§ 7.02
   Table 7-2, § 7.03 mix and Table 7.3, § 7.04 deficient thickness, § 7.05
   geometry); acceptance (§§ 11.01–11.02: review clocks, re-inspection, the
   one-year period, surety forfeiture, re-inspection fee); and landscaping
   (§§ 13.02–13.07: visibility triangle, caliper, street and parking lot
   trees, shrubs, buffers, residential lot trees).
3. **Statements and proofs**.

**Units.** Lengths in whole feet or inches as each definition says; where the
text uses decimals, hundredths (of a foot or an inch). Grades and slopes in
*hundredths of a percent* (`30` is 0.30 %, `100` is 1 %). Side slopes as
tenths of a foot horizontal per foot vertical (`30` is 3:1). Detention storage
rates in hundredths of an acre-foot per acre (`75` is 0.75). Runoff
coefficients in thousandths (`350` is 0.35). Areas in square feet or hundredths
of an acre. Money in cents. Days are counted as whole days.

Findings stated as theorems:
* § 6.02 sets a roadside ditch minimum grade of 0.1 ft per 100 ft (0.1 %);
  § 7.05 sets 1.0 % for ditches (`ditch_grade_conflict`). § 6.02 caps ditch
  side slopes at 2:1; § 7.05 allows steeper ones with approval and no cap
  (`ditch_slope_conflict`).
* § 6.02 limits gutter runs to 700 ft on local and collector streets ("700
  hundred feet" in the text), 400 ft in cul-de-sacs; § 7.05 limits curb runs
  to 300 ft on streets in commercial developments (`gutter_run_limits_differ`).
* § 7.03 says how to build "cold construction joints"; § 7.05 says
  ""Cold" joints in pavement are prohibited" (`cold_joint_conflict`).
* § 7.02's standard flexible section has 1.5 in of asphalt; its own parameter
  table sets a 2 in minimum surface course (`flexible_surface_conflict`).
* Table 7.3: the 45 ft row and both major thoroughfare rows do not add up to
  their stated widths; the first major row fits 65 ft, not 25
  (`table73_layout`).
* § 11.01 makes a developer who has the surety *retained* liable for latent
  defects only; § 11.02 says the developer is liable only for latent defects
  if the surety is *released* (`latent_defect_conflict`).
* § 13.05 lists "apartment complexes" among Public Buildings and Commercial
  Establishments and then excludes "apartment buildings" (`apartment_conflict`).
* § 6.03: storm sewer outfalls have no floor under a Method 2 analysis,
  unlike every other case (`storm_sewer_method2_no_floor`); and a non-frontage
  roadside outfall keeps 1.0 ac-ft/ac even where Method 2 would allow 0.75
  (`nonfrontage_overrides_method2`).
* § 4.06: the $10/$20 administrative fee is charged on plats "not dedicating
  any public rights-of-way", but the surety NOTE says it is "Included" in the
  surety, which is required only of plats dedicating public streets; and the
  $20 is per 100 ft of "plat boundary adjoining road right-of-way" in one
  place, per 100 ft "of pavement" in the other. The surety always covers it
  (`surety_covers_admin_fee`).

Wrong or doubtful cross-references and odd words, noted where they occur:
§ 6.03 cites "6.03.1.B", "Section 6.03(4)(A)", "D(1) and D(2)", "D(2) and
D(3)" and "Section 6.02(2)(B)", none of which matches the printed numbering;
§ 6.03 says "The outfall orifice shall be designed using the following
equation:" and gives none; § 7.03 cites "Section 7.02 B" where § 7.02 has a
"6. Pavement Thickness"; § 7.02's history note reads "§ 7.01"; § 6.02 asks for
soil borings "at a depth of less than three feet below the flow line".

Not modelled: plat criteria and review (§§ 4.01–4.05, 4.07–4.09), construction
plan procedure (§ 5), the Rational and Manning formulas beyond their constants
(Tc = 10·A^0.1761 + 15 needs real powers), structures and testing (§§ 8–9),
traffic (§ 12), variances and vested rights (§§ 14–20), the appendices, the
on-site sewage facility rules (another block), and every rule that is not a
quantity. Fees set by Commissioners Court outside this text are parameters.
This is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.Infrastructure

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Street classes the regulations use (definitions in § 12, not modelled). -/
inductive StreetClass where
  | «local» | collector | major
  deriving DecidableEq, Repr

/-- Where a development's drainage outfalls, § 6.03. -/
inductive Outfall where
  | roadsideDitch | stormSewer
  deriving DecidableEq, Repr

/-- Division rounding up. -/
def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-! ## 2. The text, clause by clause -/

/-! ### § 4.06 Recordation requirements -/

/-- § 4.06: the title report "shall not have been executed more than 60 days
prior to the time the final plat is received". -/
def titleReportCurrent (daysBeforeReceipt : Nat) : Bool := daysBeforeReceipt ≤ 60

/-- § 4.06: a plat "filed after September 1 of a year" must also carry a
receipt (or a not-yet-calculated statement) for the current year's taxes.
Day of the year, 1 January = 1; 1 September = 244 in a common year. **A
choice:** leap years are a parameter. -/
def currentYearTaxReceiptRequired (dayOfYear : Nat) (leap : Bool := false) : Bool :=
  dayOfYear > (if leap then 245 else 244)

/-- Kinds of plat § 4.06 distinguishes for the subdivision name letter. -/
inductive PlatKind where
  | firstSection | laterSection | replat | amendingPlat | streetDedicationByName
  deriving DecidableEq, Repr

/-- § 4.06: the Tax Assessor-Collector's name letter "applies to the first
section of multi-section subdivisions, all re-plats, and amending plats and is
not applicable to street dedication plats designated by a street name". A
later section is not named either way; it is read as not required. -/
def nameLetterRequired : PlatKind → Bool
  | .firstSection | .replat | .amendingPlat => true
  | .laterSection | .streetDedicationByName => false

/-- § 4.06: "a non-refundable administrative fee ... in the amount of $10.00
per lot" (plats not dedicating public rights-of-way). Cents. -/
def adminFeeLots (lots : Nat) : Nat := lots * 10_00

/-- § 4.06: reserves, "$20.00 per 100 feet of plat boundary adjoining road
right-of-way rounded to the next highest increment of $20.00". Feet. -/
def adminFeeReserves (boundaryFt : Nat) : Nat := 20_00 * ceilDiv boundaryFt 100

/-- § 4.06, minimum financial surety: "$2,500.00". -/
def suretyMinimum : Nat := 2_500_00

/-- § 4.06, residential subdivisions: "$50 per lot with average road frontage
less than 100 feet", "$75 per lot with average road frontage 100 feet or
greater", never under the minimum. Cents. -/
def residentialSurety (lots avgFrontageFt : Nat) : Nat :=
  max suretyMinimum (lots * (if avgFrontageFt < 100 then 50_00 else 75_00))

/-- § 4.06, commercial and street dedication subdivisions: "$75 per 100 feet of
proposed pavement. The fee shall be rounded to the next 100 feet." -/
def streetSurety (pavementFt : Nat) : Nat :=
  max suretyMinimum (75_00 * ceilDiv pavementFt 100)

/-- § 4.06 NOTE: the administrative fee "Included" in a commercial or street
dedication surety, "$20 per 100 ft. of pavement". **A choice:** rounded up as
the surety is. -/
def adminFeePavement (pavementFt : Nat) : Nat := 20_00 * ceilDiv pavementFt 100

/-- § 4.06: in the 100-year floodplain the floodplain "must be delineated
graphically on the final plat", with a Floodplain Easement on residential
lots whose buildable area is in it. -/
def floodplainEasementRequired (in100yr residential buildableInFloodplain : Bool) : Bool :=
  in100yr && residential && buildableInFloodplain

/-! ### § 6.02 Drainage design -/

/-- Land uses of § 6.02 Figure 1. Residential lot size in hundredths of an
acre; multi-family density in dwelling units per acre. -/
inductive LandUse where
  | residential (lotHundredthsAcre : Nat)
  | multiFamily (duPerAcre : Nat)
  | business | lightIndustrial | heavyIndustrial | railroadYard | parks
  deriving DecidableEq, Repr

/-- § 6.02 Figure 1, minimum runoff coefficient "C", thousandths. Lots "more
than 3/4 acres" 0.35, "1/4 - 3/4 acre" 0.45 (read inclusive at both ends),
"less than 1/4 acre" 0.55; multi-family "Less than 20 DU/AC" 0.65, "20 DU/AC
or Greater" 0.80; business 0.80; light industrial 0.65, heavy 0.75; railroad
yard 0.30; parks / open 0.18. -/
def cMin : LandUse → Nat
  | .residential a => if a > 75 then 350 else if a ≥ 25 then 450 else 550
  | .multiFamily d => if d < 20 then 650 else 800
  | .business => 800
  | .lightIndustrial => 650
  | .heavyIndustrial => 750
  | .railroadYard => 300
  | .parks => 180

/-- § 6.02: "C = 0.6Ia + 0.2", Ia the impervious fraction. With Ia in percent
and C in thousandths this is exact: C = 6·Ia + 200. -/
def cFormula (imperviousPct : Nat) : Nat := 6 * imperviousPct + 200

/-- § 6.02: "The Rational Method shall be used for designs on all areas served
by storm sewer up to 600 acres in size." -/
def rationalMethod (acres : Nat) : Bool := acres ≤ 600

/-- § 6.02: "Rainfall runoff modeling shall be applied to areas greater than
600 acres in size or any areas that are drained by an open channel". -/
def runoffModeling (acres : Nat) (openChannel : Bool) : Bool := acres > 600 || openChannel

/-- § 6.02 E: 2-year velocities "should not be less than three feet per second"
and "should not exceed eight feet per second". Feet per second. -/
def velocityOk (fps : Nat) : Bool := 3 ≤ fps && fps ≤ 8

/-- § 6.02 F: soil borings for storm sewers "equal to or greater than 72
inches in diameter", "at intervals not to exceed 500 linear feet". (The text
also says "at a depth of less than three feet below the flow line", which
reads as a slip for "not less than"; not encoded.) -/
def soilBoringsOk (diameterIn intervalFt : Nat) : Bool := diameterIn < 72 || intervalFt ≤ 500

/-- § 6.02 F: storm sewer and inlet lead "a minimum of 24 inch inside
diameter"; box conduits "a minimum of two feet by two feet". Inches. -/
def pipeSizeOk (diameterIn : Nat) : Bool := diameterIn ≥ 24
def boxSizeOk (widthIn heightIn : Nat) : Bool := widthIn ≥ 24 && heightIn ≥ 24

/-- § 6.02 F: storm sewer easement width "two times the depth plus the
diameter of the pipe rounded up to the next highest five foot increment. The
minimum shall never be less than 20 feet." Hundredths of a foot. **A
choice:** an exact multiple of five feet is not raised further. -/
def easementWidth (depth diameter : Nat) : Nat :=
  max 20_00 (ceilDiv (2 * depth + diameter) 5_00 * 5_00)

/-- § 6.02 H: manholes/junction boxes "At a maximum space of 700 feet". -/
def manholeSpacingOk (ft : Nat) : Bool := ft ≤ 700

/-- § 6.02 I: maximum gutter run to an inlet. Local and collector: "a gutter
run of 700 hundred feet" — read as 700 ft (taken literally it would be 70,000);
cul-de-sac or partial cul-de-sac sections 400 ft; major thoroughfares 300 ft. -/
def gutterRun602 (c : StreetClass) (culDeSac : Bool) : Nat :=
  match c with
  | .major => 300
  | _ => if culDeSac then 400 else 700

/-- § 6.02 I: "a maximum of 1,400 feet of pavement draining towards any one
inlet location". -/
def pavementToInletOk (ft : Nat) : Bool := ft ≤ 1_400

/-- § 6.02(3): minimum slab elevation "18 inches above the 1 percent 100-year
floodplain, one-foot above the ponding depth within a 10 foot radius of the
proposed buildable area, or at or above the 500-year floodplain elevation ...,
whichever is applicable and greater". Hundredths of a foot. All three are
taken to apply. -/
def minSlab (bfe ponding e500 : Nat) : Nat := max (bfe + 150) (max (ponding + 100) e500)

/-- § 6.02(3), extreme event: ponding "six inches above top of curb" at high
points, "18 inches" at low points; "three inches" along a major thoroughfare
median gutter. Inches above top of curb. -/
def pondingOk (atHighPoint : Bool) (inches : Nat) : Bool :=
  if atHighPoint then inches ≤ 6 else inches ≤ 18
def medianPondingOk (inches : Nat) : Bool := inches ≤ 3

/-- § 6.02(5): "Roadside ditch design is permissible only for commercial areas
equal to or less than one acre or for single-family residential lots."
Hundredths of an acre. -/
def roadsideDitchPermitted (singleFamilyLot : Bool) (commercialHundredthsAcre : Nat) : Bool :=
  singleFamilyLot || commercialHundredthsAcre ≤ 1_00

/-- § 6.02(5): 2-year design capacity "no less than 0.5 feet below the edge of
pavement or the natural ground at the right-of-way line, whichever is lower".
Hundredths of a foot. -/
def ditchCapacityOk (waterSurface edgeOfPavement groundAtRow : Nat) : Bool :=
  waterSurface + 50 ≤ min edgeOfPavement groundAtRow

/-- § 6.02(5): grass-lined design velocity at most four feet per second;
erosion control and invert protection above that. -/
def grassVelocityOk (fps : Nat) : Bool := fps ≤ 4
def invertProtectionRequired (fps : Nat) : Bool := fps > 4

/-- § 6.02(5): side slopes "no steeper than three horizontal to one vertical
(3:1)"; steeper "when the existing right-of-way is limited or other
construction features dictate"; "The steepest slope shall not exceed two
horizontal to one vertical (2:1)". Tenths of a foot horizontal per foot. -/
def ditchSlope602 (h : Nat) (constrained : Bool) : Bool := h ≥ 30 || (constrained && h ≥ 20)

/-- § 6.02(5): "The minimum grade for roadside ditches shall be 0.1 foot per
100 feet" — 0.1 %. Hundredths of a percent. -/
def ditchGrade602 (g : Nat) : Bool := g ≥ 10

/-- § 6.02(5): Manning's n, 0.04 earthen and 0.025 paved inverts. Thousandths. -/
def manningDitch (paved : Bool) : Nat := if paved then 25 else 40

/-- § 6.02(5): culverts at least 18 inches for driveways; headloss "not ...
more than 0.20 feet" over the normal profile (hundredths of a foot). -/
def culvertOk (diameterIn headloss : Nat) : Bool := diameterIn ≥ 18 && headloss ≤ 20

/-- § 6.02(5): ditch depth at most four feet below the road centerline "There
may be instances" with "specific written prior approval"; bottom "at least two
feet wide" unless approved; two feet from the right-of-way line to the bank.
Hundredths of a foot. -/
def ditchDimensionsOk (depth bottom rowToBank : Nat) (approved : Bool) : Bool :=
  (depth ≤ 4_00 || approved) && (bottom ≥ 2_00 || approved) && rowToBank ≥ 2_00

/-! ### § 6.03 Storm water detention -/

/-- Facts that § 6.03(1) exemptions turn on. -/
structure DetentionSite where
  /-- Outfalls directly into an HCFCD channel and HCFCD charges an impact fee. -/
  hcfcdImpactFee : Bool := false
  /-- Redevelopment without more impervious cover or outfall capacity. -/
  redevelopmentNoIncrease : Bool := false
  /-- One single family residence, no major drainage changes, not part of a
  larger project. -/
  singleResidence : Bool := false
  /-- Single-family lots fronting County roads, no change to the rest of the lot. -/
  countyRoadLots : Bool := false
  /-- Depth of the developed area from the road, feet. -/
  developedDepthFt : Nat := 0
  /-- Lot width along the County road, feet. -/
  lotWidthFt : Nat := 0
  /-- Total impervious area, square feet. -/
  imperviousSqFt : Nat := 0
  deriving DecidableEq, Repr

/-- § 6.03(1): when no detention is required by the County: an HCFCD impact
fee, redevelopment without increase, a lone single family residence, or lots
fronting County roads whose developed area is "within the 150 foot lot depth"
or whose impervious area does not exceed 150 ft × the lot width. -/
def detentionExempt (s : DetentionSite) : Bool :=
  s.hcfcdImpactFee || s.redevelopmentNoIncrease || s.singleResidence ||
    (s.countyRoadLots && (s.developedDepthFt ≤ 150 || s.imperviousSqFt ≤ 150 * s.lotWidthFt))

/-- § 6.03(1)(B): on-site detention is required when commercial development
outfalls into a County roadside ditch, or when a storm sewer's allocated
capacity "is less than projected for the proposed development". -/
def detentionRequiredB (commercial : Bool) (o : Outfall) (allocated projected : Nat) : Bool :=
  (commercial && o == .roadsideDitch) || (o == .stormSewer && allocated < projected)

/-- § 6.03(1): "Where on-site detention is required under both criteria (B and
C), the largest detention storage rate determined under each criteria shall
apply." -/
def combinedRate (rateB rateC : Nat) : Nat := max rateB rateC

/-- A detention design for § 6.03(2). -/
structure Detention where
  outfall : Outfall
  /-- A pumped/gravity combination system. -/
  pumped : Bool := false
  /-- The rate a Method 2 analysis supports, if one was done. -/
  method2 : Option Nat := none
  /-- The tract fronts the roadside ditch it outfalls to. -/
  frontage : Bool := true
  deriving DecidableEq, Repr

/-- § 6.03(2)(D)–(E) and the "no frontage" paragraph: the minimum storage
rate, hundredths of an acre-foot per acre.
* Roadside ditch: 1.0 unless Method 2 "shows a lower rate", but "not ... less
  than 0.75" with Method 2.
* Storm sewer: 0.75 unless Method 2 shows a lower rate — no floor stated.
* Pumped/gravity: "not ... less than 1.0" (roadside ditch) or "0.75" (storm sewer).
* No frontage on the roadside ditch: "not ... less than 1.0".
Where the text gives two floors, the higher is taken. -/
def minRate (d : Detention) : Nat :=
  match d.outfall with
  | .roadsideDitch =>
    if d.pumped || !d.frontage then 100
    else match d.method2 with
      | none => 100
      | some r => max 75 (min 100 r)
  | .stormSewer =>
    let base := match d.method2 with
      | none => 75
      | some r => min 75 r
    if d.pumped then max 75 base else base

/-- § 6.03(2): volume is the rate times the gross area for new development, or
times the "area of increased impervious cover" for redevelopment. Rate in
hundredths of an acre-foot per acre, area in hundredths of an acre: the result
is in ten-thousandths of an acre-foot. -/
def detentionVolume (rate grossArea increasedImpervious : Nat) (redevelopment : Bool) : Nat :=
  rate * (if redevelopment then increasedImpervious else grossArea)

/-- § 6.03(2)(E): "the volume of pumped flow shall be limited to 50 percent of
total basin capacity". -/
def pumpedShareOk (pumped total : Nat) : Bool := 2 * pumped ≤ total

/-- § 6.03(2)(E): "Pumping cannot be resumed until the outfall has receded to
one-half the depth of the roadside ditch." -/
def pumpingMayResume (outfallDepth ditchDepth : Nat) : Bool := 2 * outfallDepth ≤ ditchDepth

/-- § 6.03(2) Figure 3: increase in detention volume by drain time, percent.
"Maximum drain time is four days"; 5 days 5 %, 6 days 15 %, 7 days 25 %;
beyond seven days the text says "consult with the County Engineer" (`none`).
Fractional days are not covered by the figure. -/
def drainTimeIncrease (days : Nat) : Option Nat :=
  if days ≤ 4 then some 0
  else if days = 5 then some 5
  else if days = 6 then some 15
  else if days = 7 then some 25
  else none

/-- § 6.03(2): ponding over a parking lot inlet grate at most nine inches. -/
def parkingPondingOk (inches : Nat) : Bool := inches ≤ 9

/-- § 6.03(3) basins: side slopes 3:1 or flatter (tenths of a foot horizontal
per foot); dry bottom traverse slope at least 0.75 % and pilot channel at least
0.1 % (hundredths of a percent). -/
def basinSideSlopeOk (h : Nat) : Bool := h ≥ 30
def dryBottomOk (traverse pilot : Nat) : Bool := traverse ≥ 75 && pilot ≥ 10

/-- § 6.03(3) wet bottom: "A minimum of six feet of permanent water depth ...
unless the wet bottom is for purposes of wetlands", and "A six-foot width
minimum shelf, one-foot above static water's surface". Hundredths of a foot.
"One-foot above" is read as at least one foot. -/
def wetBottomOk (depth shelfWidth shelfAbove : Nat) (wetlands : Bool) : Bool :=
  (wetlands || depth ≥ 6_00) && shelfWidth ≥ 6_00 && shelfAbove ≥ 1_00

/-- § 6.03(4) pro-rata share of a roadside ditch's capacity: "the ratio of the
detention pond service area ... divided by the total drainage area of the
roadside ditch upstream". Rounded down. -/
def proRataShare (capacity serviceArea totalArea : Nat) : Nat := capacity * serviceArea / totalArea

/-- § 6.03(4): "the pro-rata share of the existing capacity ... at the point
of outfall or any location downstream, whichever is less". -/
def allowableDitchDischarge (atOutfall downstream : List Nat) : Nat :=
  downstream.foldl min atOutfall.head!

/-- § 6.03(4): "The outfall pipe containing the restrictor shall be a minimum
of 18 inches or six inches greater than the restrictor pipe size, whichever is
larger." Inches. -/
def outfallPipeMin (restrictorIn : Nat) : Nat := max 18 (restrictorIn + 6)

/-- § 6.03(4): pump system entrance velocity into the roadside ditch "shall
not exceed three feet per second". -/
def pumpEntranceOk (fps : Nat) : Bool := fps ≤ 3

/-! ### § 7.02 Pavement thickness, Table 7-2 -/

/-- Table 7-2: (concrete thickness in., 28-day strength psi, stabilization
depth in.) for local and collector streets: 6/3000/6 and 7/3000/8. -/
def table72 : StreetClass → List (Nat × Nat × Nat)
  | .«local» => [(6, 3000, 6)]
  | .collector => [(7, 3000, 8)]
  /- The major thoroughfare row prints "8¹ 10¹ 4500 3000 8 8": two
  thicknesses, both footnoted "For major thoroughfares in excess of 30,000
  VPD", and two strengths. Read as 8 in at 4500 psi or 10 in at 3000 psi;
  the footnote on both leaves open which applies below 30,000 VPD. -/
  | .major => [(8, 4500, 8), (10, 3000, 8)]

/-- Does a concrete section meet a Table 7-2 row? -/
def concreteSectionOk (c : StreetClass) (thick psi stab : Nat) : Bool :=
  (table72 c).any fun (t, p, s) => thick ≥ t && psi ≥ p && stab ≥ s

/-- § 7.02, standard flexible section: "a minimum of a six-inch stabilized
subgrade, eight inches of base course, one and one-half inches hot mixed, hot
laid asphalt". Hundredths of an inch: (subgrade, base, surface). -/
def flexibleStandard : Nat × Nat × Nat := (6_00, 8_00, 1_50)

/-- § 7.02 parameter table, "Minimum acceptable recommended thickness":
surface 2 in, base 4 in, sub-base 4 in. Hundredths of an inch. -/
def flexibleMinimums : Nat × Nat × Nat := (4_00, 4_00, 2_00)

/-- § 7.02: "Mr = 1500 X CBR; CBR estimated as 20", stated as 30,000 psi. -/
def resilientModulus (cbr : Nat) : Nat := 1500 * cbr

/-- § 7.02: structural number Σ aᵢ·Dᵢ, coefficients in hundredths and
thicknesses in hundredths of an inch (ten-thousandths of an SN unit). "An
alternative pavement design may be considered provided the equivalent
structural number is met or exceeded." Drainage coefficients are left out. -/
def structuralNumber (layers : List (Nat × Nat)) : Nat :=
  layers.foldl (fun acc (a, d) => acc + a * d) 0

/-- § 7.02: major thoroughfare intersections "shall not exceed one percent
algebraic grade difference". Hundredths of a percent. -/
def majorIntersectionGradeOk (diff : Nat) : Bool := diff ≤ 100

/-! ### § 7.03 Materials -/

/-- § 7.03 mix: "five sacks of cement per cubic yard with no Fly Ash", or fly
ash and cement with "cementitious content of not less than five and one half
sacks" and fly ash "not ... exceed 25 percent by weight". Tenths of a sack;
**a choice:** "five sacks" is read as a minimum. -/
def mixOk (sacksTenths flyAshPct : Nat) : Bool :=
  (flyAshPct == 0 && sacksTenths ≥ 50) || (flyAshPct > 0 && sacksTenths ≥ 55 && flyAshPct ≤ 25)

/-- § 7.03: "a minimum design and in place compressive strength of 3000 psi at
28 days". -/
def strengthOk (psi : Nat) : Bool := psi ≥ 3000

/-- § 7.03: minimum lap length, #4 bars 22 inches, #5 bars 24 inches. -/
def lapMin (barSize : Nat) : Option Nat :=
  if barSize = 4 then some 22 else if barSize = 5 then some 24 else none

/-- A row of Table 7.3: thickness (in), width (ft), longitudinal bars,
spacing and end bar spacing (hundredths of an inch). -/
structure BarRow where
  thick : Nat
  widthFt : Nat
  bars : Nat
  spacing : Nat
  endSpacing : Nat
  deriving DecidableEq, Repr

/-- Table 7.3 as printed: local/collector (#4 bars) then major thoroughfare
(#5 bars; the second row "Applies to ... 160 feet expansion joint spacing
only", though the table heading says 80 ft maximum). -/
def table73 : List BarRow :=
  [⟨6, 28, 17, 20_50, 4_00⟩, ⟨7, 25, 17, 18_25, 4_00⟩, ⟨7, 35, 24, 18_00, 3_00⟩,
   ⟨7, 36, 25, 17_75, 3_00⟩, ⟨7, 37, 25, 18_25, 3_00⟩, ⟨7, 41, 28, 18_00, 3_00⟩,
   ⟨7, 45, 31, 17_75, 3_00⟩, ⟨10, 25, 44, 18_00, 3_00⟩, ⟨10, 25, 86, 9_00, 3_00⟩]

/-- Do the bars fill the width: (bars − 1) gaps plus two end spaces equal the
pavement width? -/
def BarRow.fits (r : BarRow) : Bool :=
  (r.bars - 1) * r.spacing + 2 * r.endSpacing == r.widthFt * 12_00

/-! ### § 7.04 Deficient pavement thickness -/

/-- What § 7.04 does with one core. -/
inductive CoreResult where
  | acceptable | recore | unacceptable
  deriving DecidableEq, Repr

/-- § 7.04: a core is acceptable if "not deficient by more than 0.30 inches";
"more than 0.30 inches but less than 0.5 inches" allows further coring; "0.5
or more inches is unacceptable". Deficiency in hundredths of an inch. -/
def coreResult (deficiency : Nat) : CoreResult :=
  if deficiency ≤ 30 then .acceptable
  else if deficiency < 50 then .recore
  else .unacceptable

/-- § 7.04(1): the pavement is acceptable if the new cores on either side are
acceptable and "the average of the three cores is not more than 0.30 inches
less than the original plan thickness". -/
def threeCoreOk (d0 d1 d2 : Nat) : Bool :=
  coreResult d1 == .acceptable && coreResult d2 == .acceptable && d0 + d1 + d2 ≤ 3 * 30

/-! ### § 7.05 Geometric requirements -/

/-- § 7.05: gutter grade at least 0.30 %; cul-de-sac gutters at least 0.60 %;
around the longest radius of an L-type intersection at least 0.40 %.
Hundredths of a percent. -/
def gutterGradeMin (culDeSac lType : Bool) : Nat :=
  if culDeSac then 60 else if lType then 40 else 30

/-- § 7.05: "The maximum drop of grade tangents from opposite directions to a
common inlet shall be 1.5 feet." Hundredths of a foot. -/
def inletDropOk (drop : Nat) : Bool := drop ≤ 1_50

/-- § 7.05: maximum curb run to an inlet, "700 feet in one direction for
residential streets and 300 feet ... for major thoroughfares or streets within
commercial developments". -/
def curbRun705 (major commercial : Bool) : Nat := if major || commercial then 300 else 700

/-- § 7.05: "Vertical curves shall be installed when algebraic difference in
grades exceeds one percent." -/
def verticalCurveRequired (diff : Nat) : Bool := diff > 100

/-- § 7.05: through vertical curves "A minimum differential of 0.03 feet on 10
foot intervals". As a grade in hundredths of a percent: 0.03/10 = 0.30 %. -/
def vcDifferentialGrade : Nat := 3 * 100 * 100 / (10 * 100)

/-- § 7.05: cul-de-sac radius at least 42 ft residential, 50 ft commercial,
to face of curb. -/
def culDeSacRadiusMin (commercial : Bool) : Nat := if commercial then 50 else 42

/-- § 7.05: a major thoroughfare centerline radius "less than 2,000 feet will
require a variance". -/
def radiusNeedsVariance (radiusFt : Nat) : Bool := radiusFt < 2_000

/-- § 7.05: tangents to vertical curves at railroad crossings at most 3.5 %;
at bridges, box culverts and pedestrian tunnels 4 %. -/
def tangentMax (railroad : Bool) : Nat := if railroad then 350 else 400

/-- § 7.05 cross slopes, eighths of an inch per foot: boulevards "one-fourth
inch", turn lanes and crossovers "one-eighth inch"; fill toward the curb "a
minimum of three-eighths inch". -/
def boulevardCrossSlope (turnLane : Bool) : Nat := if turnLane then 1 else 2
def fillSlopeMin : Nat := 3

/-- § 7.05, roadway sections with ditches: "The minimum grade on ditches shall
be one percent (1.0%)". -/
def ditchGrade705 (g : Nat) : Bool := g ≥ 100

/-- § 7.05: unimproved ditch side slopes not steeper than 3:1; steeper "may be
allowed" with prior written approval — no limit stated. -/
def ditchSlope705 (h : Nat) (approved : Bool) : Bool := h ≥ 30 || approved

/-- § 7.05: "If ditches exceed four feet in depth, with side slopes steeper
than 5 to 1, guard rails shall be required or ditches piped". Depth in
hundredths of a foot, slope in tenths. -/
def guardRailRequired (depth h : Nat) : Bool := depth > 4_00 && h < 50

/-- § 7.05: curb height 6 in standard or a 4 in by 12 in roll-over; islands 6 in. -/
def curbOk (heightIn : Nat) (rollOver island : Bool) : Bool :=
  heightIn == 6 || (rollOver && !island && heightIn == 4)

/-- § 7.05: crest vertical curve sight distance, at least 45 mph for major
thoroughfares and 40 mph for all others. -/
def sightDistanceMph (major : Bool) : Nat := if major then 45 else 40

/-- § 7.05: median noses six inches thick, six feet deep, curbs "at least four
feet in width face to face". Inches. -/
def medianNoseOk (thickIn deepIn widthIn : Nat) : Bool :=
  thickIn ≥ 6 && deepIn ≥ 72 && widthIn ≥ 48

/-- § 7.05: horizontal tie bars, #6, 24 in long, 24 in centers, 12 in embedded. -/
def tieBarOk (size lengthIn centersIn embedIn : Nat) : Bool :=
  size == 6 && lengthIn ≥ 24 && centersIn ≤ 24 && embedIn ≥ 12

/-- § 7.03: cold construction joints are built with "four-foot, Grade 40
L-bars spaced at 24-inch centers". § 7.05: ""Cold" joints in pavement are
prohibited." -/
def coldJointAllowed703 : Bool := true
def coldJointAllowed705 : Bool := false

/-! ### § 11.01 Acceptance procedures -/

/-- § 11.01: homebuilders may obtain development permits "Upon the earlier of
(1) verification that the submittal documents meet all of Harris County's
minimum criteria (2) the passage of 10 business days from package receipt
without a rejection or return of the package". (Earlier the text says "the 10
day review process" begins at package completion, not receipt, and does not
say business days.) -/
def permitsReleased (verified rejected : Bool) (businessDaysSinceReceipt : Nat) : Bool :=
  verified || (!rejected && businessDaysSinceReceipt ≥ 10)

/-- § 11.01: "Each homebuilder may obtain one permit for a model home prior to
the initial inspection". -/
def modelHomePermitsBeforeInspection (builders : Nat) : Nat := builders

/-- § 11.01: the engineer "must apply for re-inspection and pass the initial
inspection within 90 days of the original inspection date"; "an additional day
will be added to the 90 day time frame for every day the County missed the
deadline". -/
def reinspectionDeadline (countyMissedDays : Nat) : Nat := 90 + countyMissedDays

/-- § 11.01: the County Engineer "may ... suspend the issuance of any or all
County permits" when the initial inspection is not passed in time. -/
def maySuspendPermits (passedOnDay : Option Nat) (today countyMissedDays : Nat) : Bool :=
  let dl := reinspectionDeadline countyMissedDays
  match passedOnDay with
  | some d => d > dl && today > dl
  | none => today > dl

/-- § 11.01: "Any inspection requests after 90 days of the previous inspection
shall be subject to a complete re-inspection of all facilities." Note the
measuring point differs from the deadline above: "previous" not "original",
and no County-delay days are added. -/
def completeReinspection (daysSincePrevious : Nat) : Bool := daysSincePrevious > 90

/-- § 11.01: "The County will schedule re-inspections within two weeks". -/
def reinspectionScheduledInTime (days : Nat) : Bool := days ≤ 14

/-- What the developer's "Directive for Financial Assurance Form" asks. -/
inductive Directive where
  | retain | release
  deriving DecidableEq, Repr

/-- What the developer then answers for. -/
inductive Liability where
  | latentOnly | allDeficient
  deriving DecidableEq, Repr

/-- § 11.01: retain — "the developer shall be responsible for latent defects
only"; release — "the developer will be responsible to fix all deficient items". -/
def liability1101 : Directive → Liability
  | .retain => .latentOnly
  | .release => .allDeficient

/-- § 11.02: "The developer will only be held responsible for latent defects if
they release the Financial Surety for deficient work." -/
def liability1102 : Directive → Liability
  | .release => .latentOnly
  | .retain => .allDeficient

/-- § 11.01: failing to submit the final inspection request and directive
"within 45 days after the one-year anniversary" of passing the record drawing
inspection is a violation of a condition of the surety (hold and referral).
Days after the anniversary. -/
def lateFinalRequest (submittedDay : Option Nat) (today : Nat) : Bool :=
  match submittedDay with
  | some d => d > 45
  | none => today > 45

/-- § 11.01: failing "to complete and pass all inspections within six months
after the one-year anniversary" forfeits the surety. Days after the
anniversary; six months is a parameter (181–184 days by calendar). -/
def suretyForfeited (passedDay : Option Nat) (today sixMonths : Nat) : Bool :=
  match passedDay with
  | some d => d > sixMonths
  | none => today > sixMonths

/-! ### § 11.02 Re-inspection fee -/

/-- § 11.02: "A re-inspection fee in the amount of $1,000.00". Cents. -/
def reinspectionFee : Nat := 1_000_00

/-- The events of § 11.02 that trigger the fee. -/
structure InspectionEvent where
  incompleteWork : Bool := false
  partialApproved : Bool := false
  deficienciesUnaddressed : Bool := false
  cancelled : Bool := false
  /-- Working days of notice given before cancelling. -/
  noticeWorkingDays : Nat := 0
  severeWeather : Bool := false
  /-- Lids not opened or fire plugs not flushed when plugs are present and charged. -/
  notReady : Bool := false
  deriving DecidableEq, Repr

/-- § 11.02: the fee is charged on incomplete work (unless partial inspection
was approved), unaddressed deficiencies, cancellation "without giving three
working days notice unless affected by severe weather", or a project not ready. -/
def feeDue (e : InspectionEvent) : Nat :=
  if (e.incompleteWork && !e.partialApproved) || e.deficienciesUnaddressed ||
      (e.cancelled && e.noticeWorkingDays < 3 && !e.severeWeather) || e.notReady
  then reinspectionFee else 0

/-! ### §§ 13.02–13.07 Landscaping, treescape and screening -/

/-- § 13.02 "Visibility Triangle": legs of 25 feet for a Major Thoroughfare or
Collector Street and 15 feet for a Local Street, measured along each street.
(For two streets of different classes the text is read per street.) -/
def visibilityLeg : StreetClass → Nat
  | .major | .collector => 25
  | .«local» => 15

/-- §§ 13.02 and 13.04: landscaping in the triangle no higher than 30 inches. -/
def triangleHeightOk (inches : Nat) : Bool := inches ≤ 30

/-- § 13.02 "Caliper": measured six inches above grade for trees "up to and
including four inches in diameter", 12 inches for "exceeding four inches but
not exceeding eight inches", 54 inches for "greater than eight inches".
Diameter in tenths of an inch. (The diameter that picks the height is itself
the caliper being measured; the text does not say where to take it first.) -/
def caliperHeight (diameterTenths : Nat) : Nat :=
  if diameterTenths ≤ 40 then 6 else if diameterTenths ≤ 80 then 12 else 54

/-- § 13.02 "Specimen Tree": "a minimum caliper of 1 1/2 inches" (tenths). -/
def specimenSize (caliperTenths : Nat) : Bool := caliperTenths ≥ 15

/-- § 13.04: landscaping that interferes must be altered "no later than 30
days after notice". -/
def alterationTimely (daysAfterNotice : Nat) : Bool := daysAfterNotice ≤ 30

/-- Kinds of building § 13.05 names. -/
inductive Building where
  | restaurant | school | church | hospital | office | warehouse | shoppingCenter
  | apartmentComplex | apartmentBuilding | industrialWithFireBrigade
  deriving DecidableEq, Repr

/-- § 13.05: the "includes" list (abridged to the kinds above). -/
def pbceIncluded : Building → Bool
  | .apartmentBuilding | .industrialWithFireBrigade => false
  | _ => true

/-- § 13.05: "Not included in this definition is an industrial facility having
a fire brigade ... or apartment buildings." -/
def pbceExcluded : Building → Bool
  | .apartmentBuilding | .industrialWithFireBrigade => true
  | _ => false

/-- § 13.05 street trees: "dividing by 30 the total length of all public street
frontage measured in feet". The text does not round; **a choice:** up. -/
def streetTrees (frontageFt : Nat) : Nat := ceilDiv frontageFt 30

/-- The same count rounded down, to measure what the choice changes. -/
def streetTreesDown (frontageFt : Nat) : Nat := frontageFt / 30

/-- § 13.05 parking lot trees: "divide by 10; and round up or down, unless less
than one. A minimum of one tree". **A choice:** to the nearest, halves up. -/
def parkingTrees (spaces : Nat) : Nat := max 1 ((spaces + 5) / 10)

/-- § 13.05 shrubs: "equal to ten times the number of street trees". -/
def shrubsRequired (frontageFt : Nat) : Nat := 10 * streetTrees frontageFt

/-- § 13.05: "No less than 75% of the shrubs ... along the perimeter of the
parking lot adjacent to the public street". -/
def shrubPlacementOk (alongStreet required : Nat) : Bool := 4 * alongStreet ≥ 3 * required

/-- § 13.05: trees beneath a utility line "shall not have a mature height of
greater than 25 feet"; shrubs at least 18 inches. -/
def underUtilityOk (matureFt : Nat) : Bool := matureFt ≤ 25

/-- § 13.05 buffer: "a six-foot tall wood or masonry fence", or evergreen
screen "at least six feet in height within three years". Feet, years. -/
inductive Buffer where
  | fence (heightFt : Nat)
  | evergreen (heightFt yearsToReach : Nat)
  deriving DecidableEq, Repr

def bufferOk : Buffer → Bool
  | .fence h => h ≥ 6
  | .evergreen h y => h ≥ 6 && y ≤ 3

/-- § 13.06: lots "greater than 5,000 square feet" two trees, lots "smaller or
equal to 5,000" one, each at least 1.5 caliper inches. -/
def lotTrees (sqft : Nat) : Nat := if sqft > 5_000 then 2 else 1

/-- § 13.07: preserved trees "may be counted ... on a caliper inch basis". Each
required tree is 1.5 caliper inches (15 tenths); the trees still to plant. -/
def treesStillRequired (required preservedCaliperTenths : Nat) : Nat :=
  required - preservedCaliperTenths / 15

/-! ## 3. Statements and proofs -/

/-! ### § 4.06 fees and surety -/

/-- The surety is never under $2,500. -/
theorem surety_floor (lots f p : Nat) :
    residentialSurety lots f ≥ 2_500_00 ∧ streetSurety p ≥ 2_500_00 := by
  simp only [residentialSurety, streetSurety, suretyMinimum]
  constructor <;> omega

/-- The surety always covers the administrative fee the NOTE says is included
in it, by lots or by pavement. -/
theorem surety_covers_admin_fee (lots f p : Nat) :
    adminFeeLots lots ≤ residentialSurety lots f ∧ adminFeePavement p ≤ streetSurety p := by
  simp only [adminFeeLots, residentialSurety, adminFeePavement, streetSurety, suretyMinimum]
  constructor
  · split <;> omega
  · omega

/-- Up to 33 lots the minimum governs whatever the frontage; at $50 a lot it
governs up to 50 lots. -/
theorem surety_minimum_governs (lots f : Nat) (h : lots ≤ 33) :
    residentialSurety lots f = 2_500_00 := by
  simp only [residentialSurety, suretyMinimum]
  split <;> omega

/-- More lots never lower the residential surety. -/
theorem surety_monotone (a b f : Nat) (h : a ≤ b) :
    residentialSurety a f ≤ residentialSurety b f := by
  simp only [residentialSurety, suretyMinimum]
  have := Nat.mul_le_mul_right (if f < 100 then 50_00 else 75_00) h
  omega

/-- Frontage is a cliff: 100 lots at 99 ft average pay $5,000, at 100 ft $7,500. -/
theorem frontage_cliff :
    residentialSurety 100 99 = 5_000_00 ∧ residentialSurety 100 100 = 7_500_00 := by decide

/-! ### § 6.02 drainage -/

/-- Residential "C" never rises with lot size: the three bands of Figure 1
partition every lot size, and larger lots get no larger coefficient. -/
theorem cMin_residential_antitone (a b : Nat) (h : a ≤ b) :
    cMin (.residential b) ≤ cMin (.residential a) := by
  simp only [cMin]
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- The alternative formula never goes below 0.2, so it can never produce the
0.18 Figure 1 sets for parks; at no impervious cover it gives exactly the 0.2
§ 6.03(4) assumes for a roadside ditch outfall rate. -/
theorem cFormula_floor (ia : Nat) :
    cFormula ia ≥ 200 ∧ cFormula 0 = 200 ∧ cMin .parks < cFormula ia := by
  refine ⟨by simp only [cFormula]; omega, rfl, ?_⟩
  show 180 < 6 * ia + 200
  omega

/-- For a storm sewer area not drained by an open channel, the Rational Method
and runoff modeling partition at 600 acres. -/
theorem rational_or_modeling (acres : Nat) :
    rationalMethod acres = !runoffModeling acres false := by
  simp only [rationalMethod, runoffModeling, Bool.or_false]
  by_cases h : acres ≤ 600 <;> simp [h] <;> omega

/-- An open-channel area of 600 acres or less falls under both. -/
theorem rational_and_modeling_overlap :
    rationalMethod 100 = true ∧ runoffModeling 100 true = true := by decide

/-- The easement width is a multiple of five feet and at least 20 feet. -/
theorem easement_shape (d dia : Nat) :
    easementWidth d dia % 5_00 = 0 ∧ easementWidth d dia ≥ 20_00 := by
  simp only [easementWidth, ceilDiv, Nat.max_def]
  split <;> omega

/-- The easement is always at least the 2·depth + diameter it is built from. -/
theorem easement_covers (d dia : Nat) : easementWidth d dia ≥ 2 * d + dia := by
  simp only [easementWidth, ceilDiv, Nat.max_def]
  split <;> omega

/-- The slab rule of § 6.02(3) always clears the 500-year elevation, and clears
the BFE by at least 18 inches. -/
theorem minSlab_clears (bfe ponding e500 : Nat) :
    minSlab bfe ponding e500 ≥ e500 ∧ minSlab bfe ponding e500 ≥ bfe + 150 := by
  simp only [minSlab]
  omega

/-! ### §§ 6.02 and 7.05 on ditches and gutters -/

/-- **Ditch grade conflict.** A ditch at 0.5 % meets § 6.02's 0.1 ft per 100 ft
and fails § 7.05's 1.0 %. -/
theorem ditch_grade_conflict : ditchGrade602 50 = true ∧ ditchGrade705 50 = false := by decide

/-- § 7.05 implies § 6.02 for grade: the 1 % rule is the binding one. -/
theorem ditch_grade_705_stricter (g : Nat) (h : ditchGrade705 g = true) :
    ditchGrade602 g = true := by
  simp [ditchGrade705, ditchGrade602] at *
  omega

/-- **Ditch slope conflict.** With approval § 7.05 allows a 1.5:1 side slope;
§ 6.02 never allows anything steeper than 2:1. -/
theorem ditch_slope_conflict :
    ditchSlope705 15 true = true ∧ ∀ c, ditchSlope602 15 c = false := by
  refine ⟨by decide, ?_⟩
  intro c; cases c <;> decide

/-- Without approval of a deeper ditch, § 6.02 caps depth at four feet, so the
§ 7.05 guard rail rule (depth over four feet) never applies. -/
theorem guardrail_needs_deep_ditch (depth bottom row h : Nat)
    (hok : ditchDimensionsOk depth bottom row false = true) :
    guardRailRequired depth h = false := by
  simp [ditchDimensionsOk, guardRailRequired] at *
  omega

/-- **Gutter runs differ.** A local street in a commercial development: § 6.02
allows 700 ft, § 7.05 300 ft. A residential cul-de-sac: § 6.02 400 ft, § 7.05
700 ft. -/
theorem gutter_run_limits_differ :
    gutterRun602 .«local» false = 700 ∧ curbRun705 false true = 300 ∧
    gutterRun602 .«local» true = 400 ∧ curbRun705 false false = 700 := by decide

/-- On major thoroughfares the two sections agree at 300 ft. -/
theorem gutter_run_major_agree (cds com : Bool) :
    gutterRun602 .major cds = curbRun705 true com := by
  simp [gutterRun602, curbRun705]

/-- The vertical curve differential of 0.03 ft per 10 ft is the 0.30 % gutter
minimum. -/
theorem vc_differential_is_gutter_min : vcDifferentialGrade = gutterGradeMin false false := by decide

/-- A major thoroughfare intersection that meets § 7.02 (≤ 1 %) never needs a
vertical curve under § 7.05 (> 1 %). -/
theorem intersection_no_vertical_curve (d : Nat) (h : majorIntersectionGradeOk d = true) :
    verticalCurveRequired d = false := by
  simp [majorIntersectionGradeOk, verticalCurveRequired] at *
  omega

/-! ### § 6.03 detention -/

/-- **No floor for storm sewers under Method 2.** A Method 2 analysis can take
a gravity storm sewer outfall to any rate, even zero. -/
theorem storm_sewer_method2_no_floor :
    minRate { outfall := .stormSewer, method2 := some 0 } = 0 := by decide

/-- Every other case keeps a floor of 0.75 ac-ft/ac. -/
theorem floor_otherwise (d : Detention) (h : d.outfall = .roadsideDitch ∨ d.pumped = true) :
    minRate d ≥ 75 := by
  rcases d with ⟨o, p, m, f⟩
  simp at h
  cases o <;> cases p <;> cases f <;> cases m <;> simp_all [minRate] <;> omega

/-- A Method 2 analysis never raises the rate. -/
theorem method2_only_lowers (o : Outfall) (p f : Bool) (r : Nat) :
    minRate { outfall := o, pumped := p, method2 := some r, frontage := f } ≤
      minRate { outfall := o, pumped := p, method2 := none, frontage := f } := by
  cases o <;> cases p <;> cases f <;> simp [minRate] <;> omega

/-- **Two floors meet.** A tract without frontage on the ditch keeps 1.0
ac-ft/ac even with a Method 2 analysis at 0.75, which for a fronting tract
would set the rate at 0.75. The text does not say which governs. -/
theorem nonfrontage_overrides_method2 :
    minRate { outfall := .roadsideDitch, method2 := some 75, frontage := false } = 100 ∧
    minRate { outfall := .roadsideDitch, method2 := some 75 } = 75 := by decide

/-- Figure 3 rises with drain time, and stops at seven days. -/
theorem drain_time_table :
    drainTimeIncrease 4 = some 0 ∧ drainTimeIncrease 5 = some 5 ∧
    drainTimeIncrease 6 = some 15 ∧ drainTimeIncrease 7 = some 25 ∧
    ∀ d, d > 7 → drainTimeIncrease d = none := by
  refine ⟨by decide, by decide, by decide, by decide, ?_⟩
  intro d h
  simp [drainTimeIncrease, show ¬ d ≤ 4 by omega, show d ≠ 5 by omega,
    show d ≠ 6 by omega, show d ≠ 7 by omega]

/-- The restrictor rule: for restrictors of 12 inches or more the "six inches
greater" branch governs; below that, 18 inches. -/
theorem outfall_pipe_branches (r : Nat) :
    (r ≥ 12 → outfallPipeMin r = r + 6) ∧ (r ≤ 12 → outfallPipeMin r = 18) := by
  simp only [outfallPipeMin]
  constructor <;> intro h <;> omega

/-- A pro-rata share never exceeds the ditch's capacity. -/
theorem proRata_le_capacity (c s t : Nat) (h : s ≤ t) : proRataShare c s t ≤ c := by
  simp only [proRataShare]
  rcases Nat.eq_zero_or_pos t with ht | ht
  · simp [ht]
  · exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm t c]; exact Nat.mul_le_mul_left c h)

/-- Both criteria: the larger rate, which is at least each. -/
theorem combined_rate_bounds (b c : Nat) : combinedRate b c ≥ b ∧ combinedRate b c ≥ c := by
  simp only [combinedRate]
  omega

/-! ### §§ 7.02–7.05 pavement -/

/-- **Flexible surface conflict.** The standard section's 1.5 in of asphalt is
less than the 2 in minimum surface course in the same section's table. -/
theorem flexible_surface_conflict : flexibleStandard.2.2 < flexibleMinimums.2.2 := by decide

/-- § 7.02's resilient modulus arithmetic checks out: 1500 × 20 = 30,000 psi. -/
theorem resilient_modulus_check : resilientModulus 20 = 30_000 := by decide

/-- Table 7-2's strengths all meet § 7.03's 3000 psi floor. -/
theorem table72_meets_703 (c : StreetClass) :
    (table72 c).all (fun (_, p, _) => strengthOk p) = true := by
  cases c <;> decide

/-- **Table 7.3 arithmetic.** The first six rows fill their widths exactly; the
45 ft row falls 1.5 in short; the major thoroughfare rows describe about 65 ft,
not 25 (the first exactly 65 ft). -/
theorem table73_layout :
    (table73.take 6).all BarRow.fits = true ∧
    (table73.drop 6).all (fun r => !r.fits) = true ∧
    (44 - 1) * 18_00 + 2 * 3_00 = 65 * 12_00 := by decide

/-- § 7.04 cores: the three bands partition every deficiency. -/
theorem core_bands (d : Nat) :
    (coreResult d = .acceptable ↔ d ≤ 30) ∧ (coreResult d = .recore ↔ 30 < d ∧ d < 50) ∧
    (coreResult d = .unacceptable ↔ 50 ≤ d) := by
  simp only [coreResult]
  refine ⟨?_, ?_, ?_⟩ <;> split <;> (try split) <;> simp <;> omega

/-- A core in the re-coring band can be saved only if its neighbours together
are less than 0.60 in deficient. -/
theorem recore_needs_slack (d0 d1 d2 : Nat) (h0 : 30 < d0) (h : threeCoreOk d0 d1 d2 = true) :
    d1 + d2 < 60 := by
  simp [threeCoreOk] at h
  omega

/-- The fly-ash mix needs more cementitious material than the plain mix. -/
theorem fly_ash_needs_more (s : Nat) (h : mixOk s 10 = true) : mixOk s 0 = true := by
  simp [mixOk] at *
  omega

/-- **Cold joints.** § 7.03 provides for them; § 7.05 prohibits them. -/
theorem cold_joint_conflict : coldJointAllowed703 ≠ coldJointAllowed705 := by decide

/-! ### § 11 acceptance -/

/-- **Latent defect conflict.** For each directive, §§ 11.01 and 11.02 assign
the opposite liability. -/
theorem latent_defect_conflict (d : Directive) : liability1101 d ≠ liability1102 d := by
  cases d <;> decide

/-- County delay pushes the suspension deadline day for day. -/
theorem county_delay_extends (passed : Option Nat) (t m : Nat) (h : t ≤ 90 + m) :
    maySuspendPermits passed t m = false := by
  cases passed <;> simp [maySuspendPermits, reinspectionDeadline] <;> omega

/-- A late final request is a violation of the surety but not a forfeiture if
everything passes within six months. -/
theorem late_request_without_forfeiture :
    lateFinalRequest (some 50) 100 = true ∧ suretyForfeited (some 100) 100 181 = false := by
  decide

/-- Permits are released after 10 business days unless the package is rejected,
whether or not it has been verified. -/
theorem permits_by_lapse (v : Bool) (n : Nat) (h : n ≥ 10) : permitsReleased v false n = true := by
  cases v <;> simp [permitsReleased] <;> omega

/-- The fee is all or nothing: $1,000 or zero. -/
theorem fee_flat (e : InspectionEvent) : feeDue e = 0 ∨ feeDue e = 1_000_00 := by
  simp only [feeDue, reinspectionFee]
  split <;> simp

/-! ### § 13 landscaping -/

/-- **Apartments.** § 13.05 lists "apartment complexes" as included and
"apartment buildings" as excluded; an apartment complex is made of apartment
buildings, so the two clauses pull opposite ways. -/
theorem apartment_conflict :
    pbceIncluded .apartmentComplex = true ∧ pbceExcluded .apartmentBuilding = true := by decide

/-- The caliper heights partition every diameter and rise with it. -/
theorem caliper_monotone (a b : Nat) (h : a ≤ b) : caliperHeight a ≤ caliperHeight b := by
  simp only [caliperHeight]
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- At least one parking lot tree, whatever the lot. -/
theorem parking_tree_floor (n : Nat) : parkingTrees n ≥ 1 := by
  simp only [parkingTrees]
  omega

/-- The rounding choice for street trees changes the count by at most one. -/
theorem street_tree_rounding (f : Nat) :
    streetTreesDown f ≤ streetTrees f ∧ streetTrees f ≤ streetTreesDown f + 1 := by
  simp only [streetTrees, streetTreesDown, ceilDiv]
  omega

/-- Larger residential lots never need fewer trees. -/
theorem lot_trees_monotone (a b : Nat) (h : a ≤ b) : lotTrees a ≤ lotTrees b := by
  simp only [lotTrees]
  split <;> split <;> omega

/-- The visibility triangle and the specimen tree size agree across sections:
§ 13.02's and § 13.04's 30 in height, and the 1.5 in caliper of specimen and
street trees. -/
theorem triangle_height_shared : triangleHeightOk 30 = true ∧ triangleHeightOk 31 = false := by
  decide

/-! ### Worked examples -/

-- 40 lots with 60 ft frontage: $2,000 at $50 a lot, so the $2,500 minimum.
example : residentialSurety 40 60 = 2_500_00 := by decide
-- 2,350 ft of street pavement rounds to 2,400 ft: 24 × $75 = $1,800, so $2,500;
-- 5,010 ft rounds to 5,100: $3,825.
example : streetSurety 2_350 = 2_500_00 ∧ streetSurety 5_010 = 3_825_00 := by decide
-- Reserves with 230 ft of boundary on a road: three $20 increments.
example : adminFeeReserves 230 = 60_00 := by decide
-- A 6 ft deep, 3 ft pipe: 2·6 + 3 = 15 ft, so the 20 ft minimum; 10 ft deep, 4 ft pipe: 24 → 25 ft.
example : easementWidth 6_00 3_00 = 20_00 ∧ easementWidth 10_00 4_00 = 25_00 := by decide
-- BFE 50.00, ponding 50.20, 500-year 51.00: the slab goes to 51.50 (18 in over BFE).
example : minSlab 50_00 50_20 51_00 = 51_50 := by decide
-- A 0.4 acre lot: C at least 0.45; 50 % impervious by formula: 0.50.
example : cMin (.residential 40) = 450 ∧ cFormula 50 = 500 := by decide
-- 10 acres to a roadside ditch, new development, no Method 2: 1.0 ac-ft/ac, 10 ac-ft.
example : detentionVolume (minRate { outfall := .roadsideDitch }) 10_00 0 false = 10_00_00 := by decide
-- A core 0.45 in short with neighbours 0.20 and 0.20: average 0.283, accepted;
-- with neighbours 0.30 and 0.30, not.
example : threeCoreOk 45 20 20 = true ∧ threeCoreOk 45 30 30 = false := by decide
-- 400 ft of frontage: 14 street trees (rounded up), 140 shrubs, 105 along the street.
example : streetTrees 400 = 14 ∧ shrubsRequired 400 = 140 ∧ shrubPlacementOk 105 140 = true := by
  decide
-- 44 parking spaces: four trees; 45: five (halves up); 3: one.
example : parkingTrees 44 = 4 ∧ parkingTrees 45 = 5 ∧ parkingTrees 3 = 1 := by decide
-- A cancellation with two working days' notice costs $1,000; in severe weather nothing.
example : feeDue { cancelled := true, noticeWorkingDays := 2 } = 1_000_00 ∧
    feeDue { cancelled := true, noticeWorkingDays := 2, severeWeather := true } = 0 := by decide
-- Three preserved 2 in trees (60 tenths) cover four 1.5 in trees.
example : treesStillRequired 4 60 = 0 := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(42, "Subchapter_42A_-_Infrastructure_Approval_And_Acceptance"),
   (42, "Sec_4.06_Recordation_Requirements"),
   (42, "Sec_6.02_Design_Requirements"),
   (42, "Sec_6.03_Storm_Water_Detention"),
   (42, "Sec_7.02_-_Design_Requirements"),
   (42, "Sec_7.03_Materials_Requirements"),
   (42, "Sec_7.04_Specification_Requirements"),
   (42, "Sec_7.05_Geometric_Requirements"),
   (42, "Sec_11.01_Acceptance_Procedures"),
   (42, "Sec_11.02_Inspection_And_Re-Inspection_Fees"),
   (42, "Sec_13.02_Use_Of_Terms:"),
   (42, "Sec_13.04_Prohibited_Activity"),
   (42, "Sec_13.05_Treescape_And_Screening_Requirements_For_Commercial_Establishments_And_Public_Buildings"),
   (42, "Sec_13.06_Tree_Planting_Requirements_For_Single_Family_Residential_Lots"),
   (42, "Sec_13.07_Preservation_Of_Existing_Trees")]

#guard countyCitesExist countyCites

/-- State sections § 4.06 and § 6.02 cite. § 4.06 excepts property "acquired
by eminent domain" under Property Code § 12.002(e); the statute also covers a
taxing unit's acquisition "through ... voluntary sale", which § 4.06 omits.
§ 6.02 cites Water Code § 11.086 (overflow by diversion of water). -/
def cites : List (Code × String) := [(.PR, "12.002"), (.WA, "11.086")]

#guard citesExist cites

end TxLaw.Harris.Rules.Infrastructure
