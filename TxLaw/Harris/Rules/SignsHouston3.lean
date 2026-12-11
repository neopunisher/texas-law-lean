import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42, Subchapter 42D: Houston sign code §§ 4607–4609

The City of Houston sign code as reproduced in Subchapter 42D: maintenance,
dangerous ("Unsafe Signs") and unlawful signs and their removal (§ 4607); the special rules for
Christmas displays, political signs, signs on public and private property,
obstruction, spectacular signs, the visibility triangle and flag signs
(§ 4608); and the structural, size, height, electrical, plastics and fire
rules (§ 4609, with Table I). Written from `data/derived/harris/text.jsonl`.

1. **Types** – sign kinds, rights-of-way and the Table I categories.
2. **The text, clause by clause**.
3. **Statements and proofs**, and worked examples.

**Units.** Lengths and heights in *inches* (42-1/2 ft = `510`); small
diameters in *eighths of an inch* (3/8 in = `3`); areas in square feet; wind
pressure in pounds per square foot; time in hours or days as named; money in
cents; burn rates in hundredths of an inch per minute. Stresses, moments and
loads are in any one consistent unit; only their ratios matter.

**Definitions.** § 4602 terms (on-premise, spectacular, portable, major
thoroughfare, freeway, highway, local street) are modelled locally as
constructors or `Bool` facts; § 4602 itself is encoded by another block.

Findings stated as theorems:
* § 4607(c) gives portable, banner and temporary signs 72 hours (24 in an
  emergency) to comply, but § 4607(d) starts removal only after ten days
  (`portable_notice_gap`).
* § 4608(m)(2) allows one animated name/logo sign per business, but
  § 4608(m)(4)(ii) prohibits "all other" spectacular signs except time, date,
  temperature, weather and stock reports (`animated_logo_conflict`).
* § 4609(a)1 caps wire ropes and steel guy rods at one-fourth of tensile
  strength, § 4609(a)3 caps chains, cables, guys and steel rods at one-fifth
  (`guy_rod_stress_conflict`).
* The wind table in § 4609(a)2 lists whole-foot bands, leaving heights such as
  30.5 ft unassigned (`wind_table_gap`).
* Two § 4609 "Roof Signs" paragraphs: one demands no visible space under the
  sign, the other a 6 ft clear space (`roof_space_conflict`).
* Table I lets multi-tenant signs reach 400–750 sq ft and flag signs 60 ft,
  above the 300 sq ft and 42-1/2 ft limits it is said to restrict further
  (`tableI_exceeds_size_cap`, `flag_C_exceeds_height_cap`).
* A highway that is not a freeway fits no Table I category
  (`highway_has_no_category`).
* A double-faced off-premise sign is capped at 75 sq ft a face, while a V-type
  (double-faced) sign rule contemplates faces over 300 sq ft
  (`vtype_large_face_unreachable_off_premise`).
* The plastic-area formula is overtaken by the 550 sq ft cap above 900 sq ft
  (`plastic_cap_binds_above_900`).
* § 4609 Anchorage refers to "safe values stated in Section 4609(a)1" for soil
  bearing, which states none; and "Glass thickness and area limitations shall
  be as follows:" is followed by nothing. Both are parameters.
* Back-to-back signs with a face over 300 sq ft have no spacing limit
  (`back_to_back_large_unregulated`).

Not modelled: the Building, Fire and Electrical Codes, NESC clearances, ASTM
D 635 testing, the NAAMM flag pole standard, and the missing visibility
triangle figure (all parameters or `Bool` facts). Reading aid, not legal or
engineering advice.
-/

namespace TxLaw.Harris.Rules.SignsHouston3

open TxLaw.Rules

/-! ## 1. Types -/

/-- Sign kinds, as far as these sections distinguish them. -/
inductive Kind where
  | ground | wall | roof | projecting | marquee | portable | banner | temporary | flag | other
  deriving DecidableEq, Repr

/-- Street classes from § 4602, as Table I uses them. -/
inductive Street where
  | local | majorThoroughfare | freeway | highway
  deriving DecidableEq, Repr

/-- A right-of-way a sign fronts on and is visible from. -/
structure RightOfWay where
  street : Street
  predominantlyResidential : Bool := false
  scenicOrHistorical : Bool := false
  deriving DecidableEq, Repr

/-- Table I categories, least to most permissive. -/
inductive Category where
  | A | B | C
  deriving DecidableEq, Repr

def Category.rank : Category → Nat
  | .A => 0 | .B => 1 | .C => 2

/-- Table I sign types. -/
inductive SignType where
  | single | multi2or3 | multi4plus | flag
  deriving DecidableEq, Repr

/-- Values the text leaves to other documents. -/
structure Params where
  /-- Safe soil bearing value; § 4609 Anchorage points to § 4609(a)1, which
  states none. -/
  safeSoilBearing : Nat
  /-- Maximum glass area (sq ft) for a glass thickness (in 1/32 in); the table
  in § 4609 is empty in the source. -/
  maxGlassArea : Nat → Nat
  /-- Wind pressure required by Chapter 23 of the Building Code at a height
  (inches): § 4609(a)2 requires that standard and the table below it. -/
  ch23Pressure : Nat → Nat

/-! ## 2. The text, clause by clause -/

/-! ### § 4607: maintenance, dangerous and unlawful signs, removal, non-use -/

/-- § 4607(a): maintenance. Painting is required unless galvanised or
noncorroding metal or treated wood. -/
structure Upkeep where
  goodRepair : Bool
  galvanisedOrTreated : Bool
  painted : Bool
  fasteningsSound : Bool
  withstandsWind : Bool
  deriving DecidableEq, Repr

def maintained (u : Upkeep) : Bool :=
  u.goodRepair && (u.galvanisedOrTreated || u.painted) && u.fasteningsSound && u.withstandsWind

/-- § 4607(a)–(b): notice must be given when a sign is not maintained or is
dangerous. -/
def noticeRequired (u : Upkeep) (isUnsafe : Bool) : Bool := !maintained u || isUnsafe

/-- § 4607(c): which sign an unlawful-sign notice concerns. -/
inductive NoticeClass where
  | portableBannerTemporary (immediateThreat : Bool)
  | otherSign
  | publicRightOfWay
  deriving DecidableEq, Repr

/-- § 4607(c): the period to alter or remove, in hours; `none` for signs on the
public right-of-way, which § 4608(c) governs. -/
def compliancePeriodHours : NoticeClass → Option Nat
  | .portableBannerTemporary false => some 72
  | .portableBannerTemporary true => some 24
  | .otherSign => some (10 * 24)
  | .publicRightOfWay => none

/-- § 4607(d): notice by certified mail or personal service. -/
def noticeServed (certifiedMail personal : Bool) : Bool := certifiedMail || personal

/-- § 4607(d): "If such order is not complied with within ten days", revocation
and removal proceedings begin. Hours since notice. -/
def removalProceedingsStart (hoursSinceNotice : Nat) (complied : Bool) : Bool :=
  !complied && 10 * 24 < hoursSinceNotice

/-- § 4607(d): the permit holder forfeits the § 4606(e) removal bond. -/
def bondForfeited (proceedingsStarted : Bool) : Bool := proceedingsStarted

/-- § 4607(e): an on-premise sign structure where no business operates must be
kept in repair, obsolete messages obliterated, and cabinets carry a blank face.
(The first sentence of (e) has no verb; the duties that follow are encoded.) -/
def nonUseCompliant (businessOperating goodRepair messageObliterated cabinetBlank : Bool) : Bool :=
  businessOperating || (goodRepair && messageObliterated && cabinetBlank)

/-! ### § 4608(a)–(b): Christmas displays, political signs -/

/-- § 4608(a): Christmas displays, § 40-30 banners and similar temporary
displays without advertising are outside the chapter (Fire Code still applies). -/
def outsideChapter (christmasOrSimilar withoutAdvertising : Bool) : Bool :=
  christmasOrSimilar && withoutAdvertising

/-- § 4608(b): a political sign needs no permit from 60 days before to 10 days
after the election, on private property, of lightweight material, at most
50 sq ft. `offset` is days relative to election day (negative before). -/
def politicalExempt (offset : Int) (privateProperty lightweight : Bool) (area : Nat) : Bool :=
  -60 ≤ offset && offset ≤ 10 && privateProperty && lightweight && area ≤ 50

/-! ### § 4608(c)–(d): public rights-of-way and private property -/

/-- § 4608(c)1: placing a sign on public property is unlawful unless lawfully
there before the effective date, consented to by City Council, a newspaper
vending device not impeding traffic, or on property leased for private business. -/
def publicPlacementLawful (preEffective councilConsent vendingNotImpeding leasedPrivate : Bool) :
    Bool :=
  preEffective || councilConsent || vendingNotImpeding || leasedPrivate

/-- § 4608(c)2: redemption fee: $50.00 hauling plus $10.00 per storage day. -/
def redemptionFee (daysStored : Nat) : Nat := 50_00 + 10_00 * daysStored

/-- § 4608(c)2: impounded signs are held "not more than 30 days"; stake-type
lightweight signs (developer, political, real estate, garage sale) are
disposed of immediately. -/
def holdDays (stakeType : Bool) : Nat := if stakeType then 0 else 30

/-- § 4608(c)2: an unredeemed sign "within 30 days" may go to auction. -/
def mayAuction (daysStored : Nat) (redeemed : Bool) : Bool := !redeemed && 30 ≤ daysStored

/-- § 4608(d): private property needs the owner's written consent. -/
def privatePlacementLawful (writtenConsent : Bool) : Bool := writtenConsent

/-! ### § 4608(e)–(l): resembling official signs, islands, obstruction, etc. -/

/-- § 4608(e). -/
def resemblesOfficialProhibited (resemblesMarker conflictsWithTraffic confusesEmergencyLights
    misleadingWords : Bool) : Bool :=
  resemblesMarker || conflictsWithTraffic || confusesEmergencyLights || misleadingWords

/-- § 4608(f): a traffic island is an area under 5,000 sq ft entirely bounded by
curb lines, or any area whose curb lines are less than 50 ft (600 in) apart. -/
def isTrafficIsland (area : Nat) (boundedByCurbs : Bool) (minCurbDistanceIn : Nat) : Bool :=
  (area < 5000 && boundedByCurbs) || minCurbDistanceIn < 600

/-- § 4608(g): obstruction. A projecting sign over a counterbalanced fire-escape
section needs 7 ft (84 in) clearance. -/
structure Obstruction where
  blocksEgressLightVentOrRoof : Bool
  onStairwayOrFireEscape : Bool
  interferesWithCounterbalance : Bool
  /-- `some h`: projecting sign over a counterbalanced section with clearance h. -/
  projectingClearance : Option Nat
  blocksUpperWindow : Bool
  deriving DecidableEq, Repr

def obstructionOk (o : Obstruction) : Bool :=
  !o.blocksEgressLightVentOrRoof && !o.onStairwayOrFireEscape && !o.interferesWithCounterbalance &&
    (match o.projectingClearance with | some h => 84 ≤ h | none => true) && !o.blocksUpperWindow

/-- § 4608(h): no stereopticon or motion picture machine. -/
def motionPictureOk (usesProjector : Bool) : Bool := !usesProjector

/-- § 4608(i): a permit for a sign over public street/sidewalk/alley creates no
easement and is revocable by City Council at any time without damages. -/
def councilMayRevoke (overPublicWay : Bool) : Bool := overPublicWay
def damagesOnRevocation : Nat := 0

/-- § 4608(j): changing ornament, wiring or display needs no new sign permit,
except the advertising display of a spectacular sign. -/
def changePermitRequired (spectacular displayChange : Bool) : Bool := spectacular && displayChange

/-- § 4608(k): signs must not block a driver's clear view for 250 ft (3000 in). -/
def viewOk (clearViewIn : Nat) (obscuresTrafficDevice : Bool) : Bool :=
  3000 ≤ clearViewIn && !obscuresTrafficDevice

/-- § 4608(l): unshielded lights causing glare are prohibited. -/
def lightingOk (shielded glare : Bool) : Bool := shielded || !glare

/-! ### § 4608(m): spectacular signs -/

/-- What a spectacular sign does. -/
inductive Spectacle where
  /-- (m)1: date, time, temperature, weather, stock quotations. -/
  | infoLights
  /-- (m)2: animated business name or logo (no moving, rotating, chasing,
  flashing, blinking, strobe or spot lights). -/
  | animatedNameLogo
  /-- Glaring or rotating strobe or spot lights, (m)4(i). -/
  | strobe
  | otherSpectacle
  deriving DecidableEq, Repr

/-- Facts about the premises and business. -/
structure SpectacleSite where
  /-- Frontage on a major thoroughfare or freeway. -/
  majorFrontage : Bool
  /-- That frontage lies in a scenic or historical right-of-way or district. -/
  inScenic : Bool
  /-- Animated signs the business already has. -/
  otherAnimated : Nat
  deriving DecidableEq, Repr

/-- § 4608(m)1–3 read together. -/
def spectacularAllowedM123 (s : Spectacle) (site : SpectacleSite) : Bool :=
  match s with
  | .infoLights => site.majorFrontage
  | .animatedNameLogo => site.majorFrontage && !site.inScenic && site.otherAnimated == 0
  | _ => false

/-- § 4608(m)4 read alone: strobes prohibited; "all other spectacular signs
shall be prohibited", except time, date, temperature, weather or stock reports. -/
def spectacularAllowedM4 : Spectacle → Bool
  | .infoLights => true
  | _ => false

/-! ### § 4608(n)–(o): visibility triangle, flag signs -/

/-- § 4608(n): within the (missing) triangle or within 45 ft of an
intersection, no part of a sign face lower than 8 ft (96 in) above street grade. -/
def visibilityOk (inTriangle : Bool) (distanceToIntersectionIn faceBottomIn : Nat) : Bool :=
  !(inTriangle || distanceToIntersectionIn ≤ 45 * 12) || 96 ≤ faceBottomIn

/-- § 4608(o): flag signs exempt from the § 4611(a) totals and from operating
permits: one per frontage, at most two per business. -/
def flagSignsExempt (frontages : Nat) : Nat := min frontages 2

/-! ### § 4609(a): design -/

/-- § 4609(a)1: overturning moment at most two thirds of the dead-load
resisting moment. -/
def overturningOk (overturning resisting : Nat) : Bool := 3 * overturning ≤ 2 * resisting

/-- § 4609(a)1: wire ropes and steel guy rods at most one-fourth of rated
tensile strength. -/
def ropeStressOk (stress rated : Nat) : Bool := 4 * stress ≤ rated

/-- § 4609(a)3: chains, cables, guys, steel rods at most one-fifth of ultimate
strength. -/
def chainStressOk (stress ultimate : Nat) : Bool := 5 * stress ≤ ultimate

/-- § 4609(a)2 wind table. Height above average ground in *tenths of a foot*;
`none` where no band applies. Bands: 0–30: 20; 31–50: 25; 51–99: 35;
100–199: 45; 200–299: 50; 300–399: 55; 400–500: 60; 501–800: 70; over 800: 77
(psf). "Over 800" is read as any height above 800 ft. -/
def windPressure (h : Nat) : Option Nat :=
  if h ≤ 300 then some 20
  else if 310 ≤ h && h ≤ 500 then some 25
  else if 510 ≤ h && h ≤ 990 then some 35
  else if 1000 ≤ h && h ≤ 1990 then some 45
  else if 2000 ≤ h && h ≤ 2990 then some 50
  else if 3000 ≤ h && h ≤ 3990 then some 55
  else if 4000 ≤ h && h ≤ 5000 then some 60
  else if 5010 ≤ h && h ≤ 8000 then some 70
  else if 8000 < h then some 77
  else none

/-- § 4609(a)2: a design pressure must meet both Chapter 23 and the table. -/
def windDesignOk (p : Params) (heightTenthsFt heightIn designPsf : Nat) : Bool :=
  p.ch23Pressure heightIn ≤ designPsf &&
    match windPressure heightTenthsFt with
    | some t => t ≤ designPsf
    | none => true

/-! ### § 4609(b): construction and anchorage -/

/-- § 4609(b) Anchorage: soil bearing within the safe value, and pullout
resistance at least 25 percent above the required overturning resistance. -/
def anchorageOk (p : Params) (bearing pullout requiredOverturning : Nat) : Bool :=
  bearing ≤ p.safeSoilBearing && 5 * requiredOverturning ≤ 4 * pullout

/-- § 4609(b) Supports on private property. -/
def supportsOk (onPrivateProperty : Bool) : Bool := onPrivateProperty

/-- § 4609(b) Wooden blocks: wood anchorage only for signs on wood framing;
embedded wood must be pressure treated. -/
def woodAnchorageOk (woodAnchors onWoodFraming : Bool) : Bool := !woodAnchors || onWoodFraming

/-- § 4609(b): no support on an unbraced parapet unless designed as the
Building Code requires. -/
def parapetOk (onUnbracedParapet parapetDesigned : Bool) : Bool :=
  !onUnbracedParapet || parapetDesigned

/-- § 4609(b) Glass: area within the (empty) table for the thickness. -/
def glassOk (p : Params) (thickness area : Nat) : Bool := area ≤ p.maxGlassArea thickness

/-! ### § 4609(c): electrical -/

/-- § 4609(c)2: bulbs in the face ≤ 150 W, lighting circuits ≤ 120 V, a
sunshade screen dimmer, no reflectorised lights; except § 4611(b)3 signs. -/
structure Electric where
  exempt4611b3 : Bool
  faceBulbWatts : Nat
  volts : Nat
  dimmer : Bool
  reflectorised : Bool
  deriving DecidableEq, Repr

def electricOk (e : Electric) : Bool :=
  e.exempt4611b3 || (e.faceBulbWatts ≤ 150 && e.volts ≤ 120 && e.dimmer && !e.reflectorised)

/-! ### § 4609(d): plastics -/

/-- § 4609(d)2: "approved plastics" burn at most 2-1/2 in/min (250 hundredths)
in 0.060 in sheets under ASTM D 635-1974; usable only in a noncombustible structure. -/
def approvedPlastic (burnRate : Nat) : Bool := burnRate ≤ 250

def plasticUseOk (burnRate : Nat) (structureNoncombustible : Bool) : Bool :=
  approvedPlastic burnRate && structureNoncombustible

/-- § 4609(d)3–4: plastic area on a display surface of `total` sq ft: at most
200 + half the excess over 200, never above 550; each facing at most 200. -/
def plasticAreaOk (plastic total largestFacing : Nat) : Bool :=
  largestFacing ≤ 200 && plastic ≤ 550 && plastic ≤ total &&
    (total ≤ 200 || 2 * plastic ≤ 400 + (total - 200))

/-! ### § 4609(e): height and size -/

/-- Overall ground sign height limit, 42-1/2 ft. -/
def groundHeightCap : Nat := 510

/-- On-premise non-wall face-area cap (sq ft). -/
def onPremiseFaceCap : Nat := 300

/-- § 4609(e)1: roof and projecting heights. Inches above the roof line or grade. -/
def onPremiseRoofOk (aboveRoof : Nat) : Bool := aboveRoof ≤ 96

def roofSignHeightOk (aboveRoof : Nat) (openPercent : Nat) : Bool :=
  if 40 ≤ openPercent then aboveRoof ≤ 480 else aboveRoof ≤ 288

def projectingHeightOk (aboveGrade : Nat) : Bool := 168 ≤ aboveGrade

/-- § 4609(e)2: Central Business District: 42-1/2 ft above grade; wall sign at
most 8 ft above the roof line. -/
def cbdOk (height aboveRoof : Nat) (wall : Bool) : Bool :=
  height ≤ 510 && (!wall || aboveRoof ≤ 96)

/-- § 4609(e)3: wall signs at most 50% of the wall. -/
def wallCoverageOk (signArea wallArea : Nat) : Bool := 2 * signArea ≤ wallArea

/-- § 4609(e)4: on-premise non-wall sign: face ≤ 300 sq ft, ≤ 15 ft high,
≤ 30 ft wide (both versions of the merged sentence are applied). -/
def onPremiseFaceOk (area heightIn widthIn : Nat) : Bool :=
  area ≤ 300 && heightIn ≤ 180 && widthIn ≤ 360

/-- § 4609(e)4: off-premise face ≤ 672 sq ft (the text says "672 feet"). A
double-faced off-premise sign needs each face ≤ 75 sq ft, abutting on one edge. -/
def offPremiseOk (faces : List Nat) (abutting : Bool) : Bool :=
  match faces with
  | [a] => a ≤ 672
  | [a, b] => a ≤ 75 && b ≤ 75 && abutting
  | _ => false

/-- Table I categories by right-of-way. `none`: not in any category. -/
def categoryOf (r : RightOfWay) : Option Category :=
  if r.predominantlyResidential || r.scenicOrHistorical then some .A
  else match r.street with
    | .local => some .A
    | .majorThoroughfare => some .B
    | .freeway => some .C
    | .highway => none

/-- A sign on several rights-of-way: "the least restrictive" category applies. -/
def governingCategory (rs : List RightOfWay) : Option Category :=
  (rs.filterMap categoryOf).foldl
    (fun acc c => match acc with
      | none => some c
      | some a => if a.rank < c.rank then some c else some a) none

/-- Sign type by number of businesses on the structure. -/
def signTypeOf (businesses : Nat) : Option SignType :=
  if businesses = 0 then none
  else if businesses = 1 then some .single
  else if businesses ≤ 3 then some .multi2or3
  else some .multi4plus

/-- Table I heights (inches). -/
def tableHeight : SignType → Category → Nat
  | .single, .A => 168 | .single, .B => 288 | .single, .C => 510
  | .multi2or3, .A => 228 | .multi2or3, .B => 360 | .multi2or3, .C => 510
  | .multi4plus, .A => 288 | .multi4plus, .B => 432 | .multi4plus, .C => 510
  | .flag, .A => 240 | .flag, .B => 480 | .flag, .C => 720

/-- Table I sizes (sq ft per side, all faces); flags have none ("-"). -/
def tableSize : SignType → Category → Option Nat
  | .single, .A => some 100 | .single, .B => some 200 | .single, .C => some 300
  | .multi2or3, .A => some 200 | .multi2or3, .B => some 400 | .multi2or3, .C => some 525
  | .multi4plus, .A => some 300 | .multi4plus, .B => some 600 | .multi4plus, .C => some 750
  | .flag, _ => none

/-- An on-premise ground sign meets Table I. Grandfathered signs (lawfully
permitted or erected before the effective date) are exempt. No business may
have more area than a single-business sign would get. -/
def tableIOk (t : SignType) (c : Category) (height areaPerSide largestBusinessArea : Nat)
    (grandfathered : Bool) : Bool :=
  grandfathered ||
    (height ≤ tableHeight t c &&
      (match tableSize t c with | some s => areaPerSide ≤ s | none => true) &&
      (match tableSize .single c with | some s => largestBusinessArea ≤ s | none => true))

/-! ### § 4609(f)–(h): area, cabinets, clearances -/

/-- § 4609(f): area = sum of the circumscribing rectangles (each cabinet) plus
cutouts beyond them; each face of a double sign counted separately. -/
def faceArea (cabinets : List (Nat × Nat)) (cutouts : Nat) : Nat :=
  (cabinets.map fun (w, h) => w * h).sum + cutouts

/-- § 4609(f): a single-business on-premise ground sign: at most three cabinets. -/
def cabinetsOk (n : Nat) : Bool := n ≤ 3

/-- § 4609(h): 6 ft horizontal and 12 ft vertical from conductors over 750 V
(both distances required: a reading choice). Inches. -/
def powerLineOk (volts horizontal vertical : Nat) : Bool :=
  volts ≤ 750 || (72 ≤ horizontal && 144 ≤ vertical)

/-- § 4609(h): nothing projects into an alley below 14 ft. -/
def alleyOk (projectsIntoAlley : Bool) (heightIn : Nat) : Bool :=
  !projectsIntoAlley || 168 ≤ heightIn

/-! ### § 4609(i): fire prevention -/

/-- § 4609(i)3–5: is noncombustible construction required? (i)3 "notwithstanding
any other provision" lets a non-electrical sign on a non-rated building be
combustible; a building sign on a rated building must be noncombustible. -/
def noncombustibleRequired (k : Kind) (fireZone12 buildingSign rated electrical : Bool) : Bool :=
  if buildingSign && !electrical && !rated then false
  else if buildingSign && rated then true
  else match k with
    | .roof | .projecting | .marquee => true
    | .ground | .wall => fireZone12
    | _ => false

/-- The same without the (i)3 override: (i)4–5 alone. -/
def noncombustibleByKind (k : Kind) (fireZone12 : Bool) : Bool :=
  match k with
  | .roof | .projecting | .marquee => true
  | .ground | .wall => fireZone12
  | _ => false

/-- § 4609(i)2(iii)–(iv): combustible facing per face ≤ 100 sq ft, total
≤ 200; wood posts only for signs ≤ 10 ft 6 in (126 in) found nonhazardous. -/
def combustibleFacingOk (perFace : List Nat) : Bool :=
  perFace.all (· ≤ 100) && perFace.sum ≤ 200

def woodPostsOk (surfaceHeightIn : Nat) (nonhazardous : Bool) : Bool :=
  surfaceHeightIn ≤ 126 && nonhazardous

/-- § 4609(i)1: nothing more flammable than wood or approved plastic. -/
def materialAllowed (moreFlammableThanWoodOrPlastic : Bool) : Bool := !moreFlammableThanWoodOrPlastic

/-! ### § 4609(j)–(o): ground, wall, roof, projecting, marquee signs -/

/-- § 4609(j): the lot around a ground sign kept clean. -/
def groundSiteOk (clean rigid : Bool) : Bool := clean && rigid

/-- § 4609(k): wall-sign anchors at least 3/8 in (3 eighths) in diameter,
embedded at least 5 in; not on an unbraced parapet. -/
def wallAnchorOk (diameter embedIn : Nat) (unbracedParapet : Bool) : Bool :=
  3 ≤ diameter && 5 ≤ embedIn && !unbracedParapet

/-- § 4609 first "Roof Signs": no visible space under the sign (inches). -/
def roofNoSpace (gap : Nat) : Bool := gap == 0

/-- § 4609 second "Roof Signs": clear space at least 6 ft, and 5 ft between
vertical supports. -/
def roofClearSpace (gap supportSpacing : Nat) : Bool := 72 ≤ gap && 60 ≤ supportSpacing

/-- § 4609: roof signs entirely of steel (outside Fire Zones 1–2, wood ornament
and lattice allowed); on a rated building entirely steel. -/
def roofSteelOk (allSteelStructure woodOrnament rated fireZone12 : Bool) : Bool :=
  allSteelStructure && (!woodOrnament || (!rated && !fireZone12))

/-- § 4609 projecting signs. Diameters in eighths of an inch; angles in degrees. -/
structure Projecting where
  area : Nat
  supportDiameter : Nat
  deadLoadAngle : Nat
  windAngle : Nat
  supportsPerSide : Nat
  supportSpacingIn : Nat
  boltDiameter : Nat
  turnbuckles : Bool
  stapledOrNailed : Bool
  deriving DecidableEq, Repr

def projectingOk (p : Projecting) : Bool :=
  3 ≤ p.supportDiameter && 45 ≤ p.deadLoadAngle && 45 ≤ p.windAngle &&
    5 ≤ p.boltDiameter && p.turnbuckles && !p.stapledOrNailed &&
    (p.area ≤ 30 || (2 ≤ p.supportsPerSide && p.supportSpacingIn ≤ 96))

/-- § 4609: a projecting sign may rise above the roof/cornice only if at a right
angle, no wider than 18 in, and at most 2 ft (24 in) above. -/
def projectingAboveRoofOk (aboveRoof : Nat) (rightAngle : Bool) (widthIn : Nat) : Bool :=
  aboveRoof == 0 || (rightAngle && widthIn ≤ 18 && aboveRoof ≤ 24)

/-- § 4609 marquee signs: lowest point ≥ 8 ft; ≤ 6 ft above and ≤ 1 ft below
the marquee; vertical dimension ≤ 8 ft; noncombustible. -/
def marqueeOk (lowest above below vertical : Nat) (noncombustible : Bool) : Bool :=
  96 ≤ lowest && above ≤ 72 && below ≤ 12 && vertical ≤ 96 && noncombustible

/-! ### § 4609(p): portable signs -/

/-- No new construction permit for a portable sign. -/
def portableConstructionPermit : Bool := false

/-- A legally permitted on-premise portable sign may be relocated to another
business, paying fees and meeting on-premise rules. -/
def portableRelocationOk (legallyPermittedOnPremise feesPaid compliant : Bool) : Bool :=
  legallyPermittedOnPremise && feesPaid && compliant

def portableEquipmentOk (hitchAndLock inTransit anchored : Bool) : Bool :=
  hitchAndLock && (inTransit || anchored)

/-- Portable signs are ground signs, but a portable-specific provision controls
over a conflicting ground-sign one. -/
def governingRule (portableRule groundRule : Option Bool) : Option Bool :=
  match portableRule with
  | some r => some r
  | none => groundRule

/-! ### § 4609(q)–(r): V-type and back-to-back; flag poles -/

/-- V-type: angle ≤ 45°; apex distance ≤ 18 in if each face ≤ 300 sq ft, else
≤ 42 in. -/
def vTypeOk (angle faceA faceB apexIn : Nat) : Bool :=
  angle ≤ 45 && (if faceA ≤ 300 && faceB ≤ 300 then apexIn ≤ 18 else apexIn ≤ 42)

/-- Back-to-back: common supports; if each face ≤ 300 sq ft, backs at most
5 ft (60 in) plus the upright diameter apart. For larger faces the text sets no
limit (`none`). -/
def backToBackLimit (faceA faceB uprightIn : Nat) : Option Nat :=
  if faceA ≤ 300 && faceB ≤ 300 then some (60 + uprightIn) else none

/-- Flag signs: NAAMM FP-1-86 flag pole requirements (a `Bool` fact). -/
def flagPoleOk (meetsNAAMM : Bool) : Bool := meetsNAAMM

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(42, "Sec_4607"), (42, "Sec_4608"), (42, "Sec_4609")]

#guard countyCitesExist countyCites

/-! ## 3. Statements and proofs -/

/-- **§ 4607(c)/(d) gap.** A portable sign has 72 hours to comply, but at
hour 100 after notice removal proceedings have still not begun: (d) waits ten days. -/
theorem portable_notice_gap :
    compliancePeriodHours (.portableBannerTemporary false) = some 72 ∧
      removalProceedingsStart 100 false = false ∧ removalProceedingsStart 241 false = true := by
  decide

/-- An immediate threat shortens the portable sign period to a third. -/
theorem threat_shortens : compliancePeriodHours (.portableBannerTemporary true) = some 24 ∧
    3 * 24 = 72 := by decide

/-- A political sign on day 61 before the election or day 11 after needs a permit. -/
example : politicalExempt (-61) true true 50 = false ∧ politicalExempt (-60) true true 50 = true ∧
    politicalExempt 11 true true 50 = false ∧ politicalExempt 0 true true 51 = false := by decide

/-- Redemption after 30 days of storage costs $350. -/
example : redemptionFee 30 = 350_00 := by decide

/-- The fee grows by $10 a day. -/
theorem redemption_daily (d : Nat) : redemptionFee (d + 1) = redemptionFee d + 10_00 := by
  simp [redemptionFee]; omega

/-- A 4,999 sq ft curbed island is a traffic island; 5,000 is not unless the
curbs are under 50 ft apart. -/
example : isTrafficIsland 4999 true 1000 = true ∧ isTrafficIsland 5000 true 600 = false ∧
    isTrafficIsland 5000 true 599 = true := by decide

/-- **§ 4608(m) conflict.** An animated logo sign on a non-scenic freeway
frontage, the business's only one, is allowed by (m)1–3 and prohibited by
(m)4(ii). -/
theorem animated_logo_conflict :
    spectacularAllowedM123 .animatedNameLogo ⟨true, false, 0⟩ = true ∧
      spectacularAllowedM4 .animatedNameLogo = false := by decide

/-- Strobes are prohibited under both readings. -/
theorem strobe_never (site : SpectacleSite) :
    spectacularAllowedM123 .strobe site = false ∧ spectacularAllowedM4 .strobe = false := by
  simp [spectacularAllowedM123, spectacularAllowedM4]

/-- Within 45 ft of an intersection a sign face 7 ft 11 in off the ground fails. -/
example : visibilityOk false 540 95 = false ∧ visibilityOk false 541 0 = true := by decide

/-- At most two flag signs are exempt however many frontages. -/
theorem flag_exempt_le_two (n : Nat) : flagSignsExempt n ≤ 2 := Nat.min_le_right _ _

/-- **Guy rod stress conflict.** A steel guy rod at 22 percent of its strength
passes § 4609(a)1 (one-fourth) and fails § 4609(a)3 (one-fifth). -/
theorem guy_rod_stress_conflict : ropeStressOk 22 100 = true ∧ chainStressOk 22 100 = false := by
  decide

/-- The one-fifth rule is the stricter: whatever passes it passes one-fourth. -/
theorem fifth_implies_fourth (s u : Nat) (h : chainStressOk s u = true) : ropeStressOk s u = true := by
  simp [chainStressOk, ropeStressOk] at *; omega

/-- **Wind table gap.** 30.5 ft and 50.5 ft fall between bands. -/
theorem wind_table_gap : windPressure 305 = none ∧ windPressure 505 = none := by decide

/-- Whole-foot heights always get a pressure. -/
theorem wind_whole_feet (f : Nat) : (windPressure (10 * f)).isSome = true := by
  unfold windPressure
  repeat' split
  all_goals first | rfl | (simp only [Bool.and_eq_true, decide_eq_true_eq] at *; omega)

/-- Two thirds: 200 against 300 passes, 201 fails. -/
example : overturningOk 200 300 = true ∧ overturningOk 201 300 = false := by decide

/-- **Plastic cap.** Above 900 sq ft the 550 sq ft ceiling is stricter than
the formula: on 1,000 sq ft the formula would allow 600. -/
theorem plastic_cap_binds_above_900 :
    (2 * 600 ≤ 400 + (1000 - 200)) ∧ plasticAreaOk 600 1000 200 = false ∧
      plasticAreaOk 550 1000 200 = true ∧ plasticAreaOk 550 900 200 = true := by decide

/-- **Roof space conflict.** No roof sign satisfies both "Roof Signs" paragraphs. -/
theorem roof_space_conflict (gap spacing : Nat) :
    ¬ (roofNoSpace gap = true ∧ roofClearSpace gap spacing = true) := by
  simp [roofNoSpace, roofClearSpace]; omega

/-- On-premise roof signs (8 ft) are far below the general roof caps (24/40 ft). -/
example : onPremiseRoofOk 97 = false ∧ roofSignHeightOk 288 0 = true ∧ roofSignHeightOk 480 40 = true ∧
    roofSignHeightOk 480 39 = false := by decide

/-- **Table I exceeds the 300 sq ft cap.** § 4609(e)4 says Table I adds
"further restrictions", yet multi-tenant sizes reach 750 sq ft. -/
theorem tableI_exceeds_size_cap :
    tableSize .multi2or3 .B = some 400 ∧ tableSize .multi4plus .C = some 750 ∧
      onPremiseFaceOk 400 180 360 = false := by decide

/-- **Flag sign height.** A Category C flag sign may be 60 ft under Table I,
yet flag signs are ground signs (§ 4608(o)) and ground signs are capped at
42-1/2 ft "except as stated herein"; which governs is unsaid. -/
theorem flag_C_exceeds_height_cap : groundHeightCap < tableHeight .flag .C := by decide

/-- For every non-flag type, Table I never exceeds the 42-1/2 ft cap. -/
theorem tableI_heights_within_cap (t : SignType) (c : Category) (h : t ≠ .flag) :
    tableHeight t c ≤ groundHeightCap := by
  cases t <;> cases c <;> simp_all [tableHeight, groundHeightCap]

/-- Heights rise with category for every sign type. -/
theorem tableI_monotone (t : SignType) :
    tableHeight t .A ≤ tableHeight t .B ∧ tableHeight t .B ≤ tableHeight t .C := by
  cases t <;> decide

/-- **Highway gap.** A state highway that is not a freeway is in no Table I
category (§ 4602 excludes highways from "local street"). -/
theorem highway_has_no_category : categoryOf { street := .highway } = none := rfl

/-- A residential major thoroughfare is Category A. -/
example : categoryOf { street := .majorThoroughfare, predominantlyResidential := true } = some .A := rfl

/-- A corner lot on a local street and a freeway gets Category C. -/
example : governingCategory [{ street := .local }, { street := .freeway }] = some .C := by decide

/-- A three-business sign in Category B: 30 ft and 400 sq ft pass, but no one
business may have more than 200 sq ft. -/
example : tableIOk .multi2or3 .B 360 400 200 false = true ∧ tableIOk .multi2or3 .B 360 400 201 false = false := by
  decide

/-- **V-type vs double-faced off-premise cap.** Treating a V-type sign as
double-faced, the larger-face branch of the V-type rule (over 300 sq ft) can
never be used by an off-premise sign, and on-premise faces are capped at 300. -/
theorem vtype_large_face_unreachable_off_premise (a b : Nat) (h : offPremiseOk [a, b] true = true) :
    a ≤ 300 ∧ b ≤ 300 := by
  simp [offPremiseOk] at h; omega

/-- A single off-premise face may be 672 sq ft; a double-faced one only 75 per face. -/
example : offPremiseOk [672] false = true ∧ offPremiseOk [76, 10] true = false := by decide

/-- **Back-to-back gap.** With a 301 sq ft face, the text sets no spacing limit. -/
theorem back_to_back_large_unregulated (b u : Nat) : backToBackLimit 301 b u = none := by
  simp [backToBackLimit]

/-- Two cabinets 10×10 and 8×5 plus 6 sq ft of cutouts: 146 sq ft. -/
example : faceArea [(10, 10), (8, 5)] 6 = 146 := by decide

/-- **§ 4609(i)3 overrides (i)5.** A non-electrical wall sign on a non-rated
building in Fire Zone 1 may be combustible under (i)3 though (i)5 alone would
require noncombustible. -/
theorem notwithstanding_override :
    noncombustibleRequired .wall true true false false = false ∧
      noncombustibleByKind .wall true = true := by decide

/-- Roof, projecting and marquee signs not on a building-sign override are
always noncombustible. -/
theorem roof_always_noncombustible (z : Bool) :
    noncombustibleRequired .roof z false false false = true := by
  cases z <;> rfl

/-- Two 100 sq ft combustible faces pass; three do not. -/
example : combustibleFacingOk [100, 100] = true ∧ combustibleFacingOk [100, 100, 1] = false := by decide

/-- A 40 sq ft projecting sign with one support a side fails. -/
example : projectingOk ⟨40, 3, 45, 45, 1, 96, 5, true, false⟩ = false ∧
    projectingOk ⟨40, 3, 45, 45, 2, 96, 5, true, false⟩ = true := by decide

/-- A portable-specific rule displaces a conflicting ground-sign rule. -/
theorem portable_rule_controls (r g : Bool) : governingRule (some r) (some g) = some r := rfl

/-- Power lines: 6 ft horizontal is not enough without 12 ft vertical. -/
example : powerLineOk 7200 72 143 = false ∧ powerLineOk 750 0 0 = true := by decide

/-- Electrical sign worked case: 150 W, 120 V, dimmer, no reflectors. -/
example : electricOk ⟨false, 150, 120, true, false⟩ = true ∧ electricOk ⟨false, 151, 120, true, false⟩ = false := by
  decide

end TxLaw.Harris.Rules.SignsHouston3
