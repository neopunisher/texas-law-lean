import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 31: oil and gas wells

Written from the printed code (Supplement No. 92; Chapter 31, the "City of
Houston Oil and Gas Well Ordinance", Code 1968 ch. 30 as amended), in three
passes:

1. **Types** – a well's production, the Lambert grid of § 31-3 (blocks and
   drilling units, in feet), a site, a permit application.
2. **The text, section by section** – the § 31-2 split between oil and gas
   wells; the § 31-3 grid; the one-well rule and substitutes of § 31-4; the
   distance and public-property rules of § 31-5; the exemptions of §§ 31-6 to
   31-12 and 31-14; the permit rules of Article II (§§ 31-23 to 31-34, 31-36);
   the drilling and operating rules of Article III (§§ 31-48 to 31-68).
   Chapter 31 names no penalty of its own, so § 1-6 applies: a fine "not
   exceeding $500.00", each day a separate offense.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **A corner called by the wrong name.** The South Houston Field description
  (§ 31-9) runs "North 2640.00 feet to the northeast corner of Drilling Unit 3
  in Block S8-E8, said corner having coordinates of X = 3,189,600.00". On the
  § 31-3 grid that point is the *northwest* corner of unit 3 (the northeast
  corner of unit 2); unit 3's northeast corner is at X = 3,190,920
  (`south_houston_corner_misnamed`). The coordinates and distances agree with
  each other (`south_houston_calls_consistent`) and every other named corner is
  right (`south_houston_other_corners_right`), so the coordinates control and
  the boundary is not in doubt.
* **A unit listed twice, one left out.** § 31-11 lists Block S12-E10 as units
  "1, ..., 9, 11, 11, 12, ..., 16": unit 11 twice and unit 10 not at all
  (`webster_s12e10_duplicate`). Blocks S10-E10, S10-E11, S11-E10, S11-E11 and
  S12-E11 list all sixteen units, so unit 10 was likely meant (S13-E11, which
  omits only unit 13, shows that not every block is whole); as printed, unit 10
  is not in the exempt field. § 31-12 lists "S9-E15-E14", which names no unit
  (`west_clear_lake_bad_label`); unit 14 was likely meant. (§ 31-11's
  "S15E-14-3" and "S15E-14-6" are transposed but readable as S15-E14-3 and -6.)
* **Addicks and Barker: a proviso overtaken.** § 31-5(b) (as amended 1978)
  lets wells be drilled on federal land in the Addicks and Barker Reservoirs
  "upon the written authorization of the building official pursuant to article
  II"; § 31-14 (added 1980–81) says "The provisions of this chapter shall not
  apply to any federally-owned surface estate" there
  (`addicks_barker_conflict`). The proviso is a permission, not a command, and
  the later, more specific § 31-14 controls, so this is not a live
  contradiction: the § 31-5(b) proviso is a dead letter on federally owned
  surface.
* **No deadline to appeal a denial.** § 31-30 lets a denied applicant appeal
  "by filing written notice of appeal with the city council", to be heard
  "within thirty (30) days after the filing date", but sets no time for filing
  (`appeal_has_no_filing_deadline`).
* **Two applicants with equal acreage.** § 31-32 grants the application of "the
  person holding the greater area"; when the areas are equal it names no one
  (`equal_areas_unresolved`).

What adds up, also proved: blocks of 640 acres 5,280 feet square and units of
40 acres 1,320 feet square, sixteen to a block (`grid_arithmetic`); oil and
gas wells partition every producing well (`oil_or_gas_exactly_one`); a
permittee never posts more than two $50,000 drilling bonds however many wells
(`drilling_bonds_capped`); the casing test and the cement rules at their
boundaries.

Choices, each marked "**A choice:**" where made: "between" includes both ends;
"within N feet" and "nearer than N feet" are read as written (≤ N and < N).

Not modelled: the exhibits to Ord. Nos. 59-1887 and 61-109 (the block and
field maps), beyond what the text itself states; what a "reasonably prudent
operator" would do (§§ 31-2(8), 31-51), "densely populated" (§ 31-63),
"daylight hours" (§ 31-52) and fire hazards (§ 31-56), which enter as Bool
inputs; pipeline easements (§ 31-46); the state rules § 31-69 adopts. A reading
aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch31OilGas

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The chapter cites no state section; the city enforces it under the
municipal-ordinance enforcement statute. -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["31-2", "31-3", "31-4", "31-5", "31-6", "31-7", "31-8", "31-9", "31-10", "31-11", "31-12",
   "31-14",
   "31-23", "31-24", "31-25", "31-26", "31-27", "31-28", "31-29", "31-30", "31-31", "31-32",
   "31-33", "31-34", "31-36",
   "31-48", "31-49", "31-50", "31-51", "31-52", "31-53", "31-54", "31-55", "31-56", "31-57",
   "31-58", "31-59", "31-60", "31-61", "31-62", "31-63", "31-64", "31-65", "31-66", "31-67",
   "31-68", "31-69"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Penalty -/

/-- § 1-6(a): Chapter 31 states no penalty, so each violation is punished by "a
fine of not exceeding $500.00", and "Each day any violation ... shall continue
shall constitute a separate offense." That is Common's `generalMaxFine`. -/
example : generalMaxFine 1 = dollars 500 := rfl

/-! ## 2. Oil wells and gas wells: § 31-2 -/

/-- A well's production over some period: barrels of oil and cubic feet of gas. -/
structure Production where
  barrels : Nat
  cubicFeet : Nat
  deriving Repr

/-- § 31-2(4): "An 'oil well' is any well which produces one barrel or more of
oil ... to each 100,000 cubic feet of gas". **A choice:** a well producing oil
and no gas is an oil well. -/
def Production.isOilWell (p : Production) : Bool :=
  decide (0 < p.barrels) && decide (p.cubicFeet ≤ 100_000 * p.barrels)

/-- § 31-2(2): "A 'gas well' is a well producing gas ... and which produces no
oil ... or less than one barrel of oil to each 100,000 cubic feet of gas." -/
def Production.isGasWell (p : Production) : Bool :=
  decide (0 < p.cubicFeet) && decide (100_000 * p.barrels < p.cubicFeet)

/-! ## 3. The grid: § 31-3 -/

/-- An acre in square feet. -/
def acre : Nat := squareFeetPerAcre

/-- § 31-3: blocks "containing 640 acres and being 5,280 feet square". -/
def blockSide : Int := 5_280

/-- § 31-3: an oil drilling unit "shall contain 40 acres and be 1,320 feet square". -/
def unitSide : Int := 1_320

/-- § 31-3: blocks are counted from "the intersection of coordinate
X = 3,150,000 and Y = 720,000". -/
def originX : Int := 3_150_000
def originY : Int := 720_000

/-- A block: "the number of blocks distant it is located ... north and west,
north and east, south and east, or south and west". `north`: north (else
south); `east`: east (else west). "S 10 W 5" is `⟨false, 10, false, 5⟩`. -/
structure Block where
  north : Bool
  ns : Nat
  east : Bool
  ew : Nat
  deriving DecidableEq, Repr

/-- The block's west and south edges. -/
def Block.west (b : Block) : Int :=
  if b.east then originX + (b.ew - 1 : Int) * blockSide else originX - (b.ew : Int) * blockSide
def Block.south (b : Block) : Int :=
  if b.north then originY + (b.ns - 1 : Int) * blockSide else originY - (b.ns : Int) * blockSide

/-- A corner of a square. -/
inductive Corner where
  | nw | ne | sw | se
  deriving DecidableEq, Repr

/-- § 31-3: units are numbered "starting with the northwest corner oil drilling
unit of each block and reading from left to right for four rows". The corner
of unit `k` (1 to 16) of block `b`, as (X, Y). -/
def unitCorner (b : Block) (k : Nat) (c : Corner) : Int × Int :=
  let row : Int := ((k - 1) / 4 : Nat)
  let col : Int := ((k - 1) % 4 : Nat)
  let w := b.west + col * unitSide
  let n := b.south + blockSide - row * unitSide
  match c with
  | .nw => (w, n) | .ne => (w + unitSide, n)
  | .sw => (w, n - unitSide) | .se => (w + unitSide, n - unitSide)

/-- Blocks S8-E8, S7-E8 and S6-E8, named in § 31-9. -/
def s8e8 : Block := ⟨false, 8, true, 8⟩
def s7e8 : Block := ⟨false, 7, true, 8⟩
def s6e8 : Block := ⟨false, 6, true, 8⟩

/-- A call in a metes-and-bounds description: a direction and distance, then the
named corner and its stated coordinates. -/
inductive Dir where
  | north | south | east | west
  deriving DecidableEq, Repr

structure Call where
  dir : Dir
  feet : Int
  block : Block
  unit : Nat
  corner : Corner
  x : Int
  y : Int
  deriving Repr

def Dir.step : Dir → Int → Int × Int → Int × Int
  | .north, d, (x, y) => (x, y + d)
  | .south, d, (x, y) => (x, y - d)
  | .east, d, (x, y) => (x + d, y)
  | .west, d, (x, y) => (x - d, y)

/-- § 31-9: "BEGINNING at the southwest corner of forty-acre Drilling Unit 7 in
Block S8-E8 ... X = 3,189,600.00 feet and Y = 680,400.00 feet." -/
def southHoustonStart : Int × Int := (3_189_600, 680_400)

/-- § 31-9: the calls that name a corner and give coordinates, in order. -/
def southHoustonCalls : List Call :=
  [ ⟨.north, 2_640, s8e8, 3, .ne, 3_189_600, 683_040⟩,   -- "northeast corner of Drilling Unit 3"
    ⟨.west, 1_320, s7e8, 14, .sw, 3_188_280, 683_040⟩,
    ⟨.north, 5_280, s7e8, 2, .nw, 3_188_280, 688_320⟩,
    ⟨.east, 1_320, s7e8, 2, .ne, 3_189_600, 688_320⟩,
    ⟨.north, 1_320, s6e8, 15, .nw, 3_189_600, 689_640⟩,
    ⟨.east, 2_640, s6e8, 16, .ne, 3_192_240, 689_640⟩,
    ⟨.south, 2_640, s7e8, 4, .se, 3_192_240, 687_000⟩ ]

/-- Each call's stated coordinates follow from the previous point by the
stated distance and direction. -/
def callsConsistent : Int × Int → List Call → Bool
  | _, [] => true
  | p, c :: cs => (c.dir.step c.feet p == (c.x, c.y)) && callsConsistent (c.x, c.y) cs

/-- Whether a call's named corner is where its coordinates say. -/
def Call.cornerRight (c : Call) : Bool := unitCorner c.block c.unit c.corner == (c.x, c.y)

/-! ### The exempt fields: §§ 31-7 to 31-12 -/

/-- § 31-8: the Clinton Field, blocks N1–N5 by E7–E11. -/
def clintonBlocks : List Block :=
  (List.range 5).flatMap fun i => (List.range 5).map fun j => ⟨true, i + 1, true, j + 7⟩

/-- § 31-10: the Humble Field blocks, by column: E6 N15–N20, E7 N14–N20, E8
N14–N19, E9 N15–N20, E10 N18–N20 ("insofar as they lie within the corporate
limits"). §§ 31-7 (Pierce Junction and Mykawa, by exhibit) and 31-9 to 31-12
are the other exempt fields; a site's membership in one is the `exemptField`
input below. -/
def humbleBlocks : List Block :=
  let col (e lo hi : Nat) : List Block := (List.range (hi + 1 - lo)).map fun i => ⟨true, lo + i, true, e⟩
  col 6 15 20 ++ col 7 14 20 ++ col 8 14 19 ++ col 9 15 20 ++ col 10 18 20

/-- § 31-11, Block S12-E10 as printed: "S12-E10-1, ..., S12-E10-9,
S12-E10-11, S12-E10-11, S12-E10-12, ..., S12-E10-16". -/
def websterS12E10 : List Nat := [1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 11, 12, 13, 14, 15, 16]

/-- § 31-11, Block S10-E10, all sixteen. -/
def websterS10E10 : List Nat := (List.range 16).map (· + 1)

/-- § 31-12, Block S9-E15 as printed: "S9-E15-11, S9-E15-12, S9-E15-E14,
S9-E15-15, S9-E15-16". The unit number of each, `none` where the label
("E14") gives none. -/
def westClearLakeS9E15 : List (Option Nat) := [some 11, some 12, none, some 15, some 16]

/-- Where a proposed well is, for the exemptions. -/
structure Site where
  /-- §§ 31-7 to 31-12: in a field exempt from the well spacing provisions -/
  exemptField : Bool := false
  /-- § 31-14: federally owned surface (or minerals under it) in the Addicks and
  Barker Reservoirs -/
  federalReservoir : Bool := false
  /-- § 31-5(b): in a street, alley, park or other public property -/
  publicProperty : Bool := false
  /-- § 31-5(b): authorized by ordinance -/
  ordinanceAuthorized : Bool := false
  /-- § 31-5(a): feet to the nearest residence or building -/
  nearestBuildingFt : Nat
  /-- § 31-5(a): written permission of that building's owners -/
  ownerPermission : Bool := false
  /-- § 31-5(a): every other residence or building: its distance in feet, and
  whether its owners gave written permission -/
  otherBuildings : List (Nat × Bool) := []
  deriving Repr

/-- § 31-14: "The provisions of this chapter shall not apply" to federal
surface in the reservoirs. -/
def Site.chapterApplies (s : Site) : Bool := !s.federalReservoir

/-- § 31-5(b) proviso: on federal land in the reservoirs, wells may be drilled
"upon the written authorization of the building official pursuant to article
II". Whether that proviso calls for an authorization. -/
def Site.proviso5bRequiresAuthorization (s : Site) : Bool := s.federalReservoir

/-- § 31-5(a): "No well shall be drilled ... nearer than 400 feet from any
residence or building without ... the written permission of the owner or owners
thereof", unless in a field exempt from well spacing. Each building within 400
feet needs its own owners' permission. -/
def Site.distanceOk (s : Site) : Bool :=
  s.exemptField ||
    ((decide (400 ≤ s.nearestBuildingFt) || s.ownerPermission) &&
      s.otherBuildings.all fun (ft, permitted) => decide (400 ≤ ft) || permitted)

/-- § 31-5(b): no well in public property "unless authorized by an ordinance". -/
def Site.publicPropertyOk (s : Site) : Bool := !s.publicProperty || s.ordinanceAuthorized

/-- § 31-6: "any producing oil or gas well ... which was drilled and completed
prior to June 24, 1959" is outside the chapter, as are its equipment and its
re-working, plugging back, abandonment, or deepening down to the deepest
productive reservoir it reached. `producing`: it is a producing well. -/
def preJune1959Exempt (completed : Day) (producing : Bool) : Bool :=
  producing && decide (completed < date 1959 6 24)

/-! ## 4. One well per unit: § 31-4 -/

/-- § 31-4(a)–(d): a unit may have one well drilled after December 22, 1959
in operation at a time (the "one additional" well where wells were producing on
that date, and otherwise the single well), with a substitute when it is
abandoned; and, apart from that one, (d) allows a substitute for each well
producing on that date (an oil well: "producing, or capable of producing") that
is abandoned. Whether a new well may be drilled. `activePost1959`: wells on the
unit drilled after that date and not abandoned, not counting (d) substitutes.
`oldUnreplaced`: abandoned wells of the (d) kind with no substitute now in their
place: none yet drilled, or the substitute itself abandoned ((c): it was drilled
after that date). -/
def mayDrillInUnit (activePost1959 : Nat) (oldUnreplaced : Nat := 0) : Bool :=
  activePost1959 == 0 || decide (0 < oldUnreplaced)

/-- § 31-4(d): a substitute for a well producing on December 22, 1959 shall not
be drilled "to a deeper reservoir than the deepest productive reservoir of the
well for which such substitute well is drilled". Depths in feet. -/
def substituteDepthOk (substituteReservoirFt deepestProductiveFt : Nat) : Bool :=
  substituteReservoirFt ≤ deepestProductiveFt

/-- § 31-4(e): "an oil well cannot be substituted for a gas well and a gas well
cannot be substituted for an oil well", except under (d). -/
def substituteTypeOk (oldIsOil newIsOil forPre1959Well : Bool) : Bool :=
  forPre1959Well || oldIsOil == newIsOil

/-! ## 5. Article II: permits -/

/-- § 31-23(a)–(d): the permits a well needs. `oilZone`, `gasZone`: completed
in at least one oil zone, one gas zone; (b) a dual completion needs both. -/
def permitsNeeded (oilZone gasZone : Bool) : List String :=
  (if oilZone then ["oil"] else []) ++ (if gasZone then ["gas"] else [])

/-- § 31-24(b)(1): the plat shows distances to all parks, streets, public
property, residences, buildings and structures "within 400 feet of the well
location". -/
def mustShowOnPlat (distanceFt : Nat) : Bool := distanceFt ≤ 400

/-- § 31-25: notice by registered mail "At least ten days prior to the granting
or refusal of an application", and publication "in every issue of a daily
newspaper of the city for ten days prior". -/
def noticeOk (mailedDaysBefore issuesPublishedDays : Nat) : Bool :=
  10 ≤ mailedDaysBefore && 10 ≤ issuesPublishedDays

/-- § 31-26: the stage of the well a bond covers. -/
inductive Stage where
  | drilling | producing
  deriving DecidableEq, Repr

/-- § 31-26(a), (b): the bond for one well, and the total on file after which
"A permittee shall not be required to post additional bond": $50,000 up to
$100,000 for drilling, $15,000 up to $30,000 for a well producing after
drilling has ceased. -/
def bondTerms : Stage → Cents × Cents
  | .drilling => (dollars 50_000, dollars 100_000)
  | .producing => (dollars 15_000, dollars 30_000)

/-- The bond due for one more well, given what is on file. -/
def bondDue (s : Stage) (onFile : Cents) : Cents :=
  if (bondTerms s).2 ≤ onFile then 0 else (bondTerms s).1

/-- The total posted after permits for `n` wells at stage `s`. -/
def bondsPosted (s : Stage) : Nat → Cents
  | 0 => 0
  | n + 1 => bondsPosted s n + bondDue s (bondsPosted s n)

/-- § 31-27(a): "upon request of the surety" (taken as made), the surety may be
released "(1) If the permit has terminated and become inoperative", "(2) If the permittee has filed ... notice of his intention
to surrender his permit and abandon the premises", or "(3) After receipt of
written notice from the surety advising of cancellation no sooner than 15 days
after being mailed or delivered to the city"; and (b) not before the well is
plugged and abandoned as the chapter requires. `daysSinceNotice` is 0 where the
surety sent no notice. **A choice:** any one of the three conditions suffices;
the list joins them with neither "and" nor "or". -/
def suretyRelease (daysSinceNotice : Nat) (plugged : Bool)
    (permitTerminated : Bool := false) (surrenderFiled : Bool := false) : Bool :=
  (permitTerminated || surrenderFiled || decide (15 ≤ daysSinceNotice)) && plugged

/-- § 31-28(a): liability insurance "for bodily injury or death of one person
shall not be less than $100,000.00, and for any one accident, not less than
$300,000.00, and ... for damage to property of others ... not less than
$100,000.00", with "written notice of cancellation not less than 15 days prior". -/
def insuranceOk (perPerson perAccident property : Cents) (cancelNoticeDays : Nat) : Bool :=
  dollars 100_000 ≤ perPerson && dollars 300_000 ≤ perAccident && dollars 100_000 ≤ property &&
    15 ≤ cancelNoticeDays

/-- § 31-29: deepening a completed or dry well "to a greater depth than that
reached in the prior drilling operations" needs a supplemental permit, "but no
additional filing fee". § 31-34: other remedial work needs no permit. -/
def deepeningNeedsPermit (priorDepthFt proposedDepthFt : Nat) : Bool := priorDepthFt < proposedDepthFt

/-- § 31-30: an appeal of a denial "shall be heard by the city council within
thirty (30) days after the filing date". The latest hearing day, counted from
the day of filing. No deadline for filing the appeal is stated. -/
def appealHearingBy (filedDay : Nat) : Nat := filedDay + 30

/-- § 31-30 as written: whether an appeal filed `daysAfterDenial` days after the
denial is timely. -/
def appealTimely (_daysAfterDenial : Nat) : Bool := true

/-! ### § 31-31: owners and lessees not under the permittee's lease -/

/-- § 31-31(a)(1): a working interest takes production "in the proportion that
the number of square feet in area owned by him in the drilling unit bears to
the total number of square feet embraced in the unit". -/
def workingShare (production ownedSqFt unitSqFt : Nat) : Nat :=
  production * ownedSqFt / unitSqFt

/-- § 31-31(a)(2): a royalty interest takes "one-eighth of the proportion". -/
def royaltyShare (production ownedSqFt unitSqFt : Nat) : Nat :=
  production * ownedSqFt / (8 * unitSqFt)

/-- § 31-31(a): an owner who does not choose by written notice "within 30 days
after the issuance of a permit" is settled with on option (2), "a one-eighth
royalty". `elected`: the option chosen in time, if any. -/
def ownerSettlement (elected : Option Nat) : Nat :=
  match elected with
  | some 1 => 1
  | _ => 2

/-- § 31-31(b)(2): a lessee who does not elect to contribute within 30 days is
deemed to let the permittee reimburse himself "for twice the amount of such
other persons' proportionate part of the costs". -/
def nonConsentRecovery (cost : Cents) (heldSqFt unitSqFt : Nat) : Cents :=
  2 * (cost * heldSqFt / unitSqFt)

/-- § 31-32: among pending applications for one unit, "that application shall
be granted ... which shall be made by the person holding the greater area",
except that "this section shall not apply to the fields exempted from the well
spacing provisions of article I" (`exemptField`). `some true`: the first;
`some false`: the second; `none`: the section does not say. -/
def competingWinner (area1 area2 : Nat) (exemptField : Bool := false) : Option Bool :=
  if exemptField then none
  else if area2 < area1 then some true else if area1 < area2 then some false else none

/-- § 31-33(3): "drilling shall begin within 90 days from the date of the permit
or the permit shall be forfeited". -/
def permitForfeited (daysToSpud : Nat) : Bool := 90 < daysToSpud

/-- § 31-36: applicants in an exempt field are "also ... exempt from the
provisions of sections 31-25 and 31-31"; but "any remaining portion" of the
drilling block or unit not in an exempt field has "the same rights as if no
portion of said block or unit fell within such exempt field". Whether §§ 31-25
and 31-31 apply. `remainingPortion`: the rights asked about belong to land in
such a remaining portion. -/
def noticeAndPoolingApply (exemptField : Bool) (remainingPortion : Bool := false) : Bool :=
  !exemptField || remainingPortion

/-! ## 6. Article III: drilling and operating rules -/

/-- § 31-48: before drilling and setting casing, the permittee must get the
fresh-water-sands letters; "Failure to file a copy of the state board of water
engineers' letter shall be unlawful". -/
def lettersOk (cityLetter stateLetter stateLetterFiled : Bool) : Bool :=
  cityLetter && stateLetter && stateLetterFiled

/-- § 31-49: material and equipment "shall not be delivered to or removed from
the well site except between the hours of 7:00 a.m. and 7:00 p.m. of any day,
except in case of emergency". Minute of the day. **A choice:** both ends
included. -/
def deliveryAllowed (minuteOfDay : Nat) (emergency : Bool) : Bool :=
  emergency || inWindow (hm 7 0) (hm 19 0) minuteOfDay

/-- § 31-50: no "wooden derrick or steam powered rig"; no rig or derrick "on the
premises ... for a period longer than 60 days after completion or
abandonment"; effective mufflers. -/
def rigOk (wooden steam : Bool) (daysAfterCompletion : Nat) (rigOnSite mufflers : Bool) : Bool :=
  !wooden && !steam && (!rigOnSite || decide (daysAfterCompletion ≤ 60)) && mufflers

/-- § 31-51: the bore hole filled "at all times" with drilling fluid "of such
weight and viscosity as a reasonably prudent operator would use" (a judgment,
taken as input). -/
def drillingFluidOk (alwaysFull prudentWeight : Bool) : Bool := alwaysFull && prudentWeight

/-- § 31-52: swabbing and drill stem tests only "during daylight hours", and a
test only through a separator to tanks with the pipe flushed. -/
def drillStemTestOk (daylight throughSeparator flushed : Bool) : Bool :=
  daylight && throughSeparator && flushed

/-- § 31-53(a), (c): cement "shall be allowed to stand for a period of 12 hours
before drilling plug". -/
def cementCured (hours : Nat) : Bool := 12 ≤ hours

/-- § 31-53(c): producing-string cement fills the annulus "to a point at least
600 feet above the shoe or the highest productive zone". -/
def productionCementOk (cementTopAboveShoeFt : Nat) : Bool := 600 ≤ cementTopAboveShoeFt

/-- § 31-53(c): test pressure, psi: "the length of the producing string by
two-tenths". Lengths in feet; the pressure in tenths of a psi, so it is exact. -/
def testPressureTenths (stringFt : Nat) : Nat := 2 * stringFt

/-- § 31-53(c): "If at the end of 30 minutes the pressure shows a drop of ten
percent or more of the above required test pressure, the casing shall be
condemned." The drop in tenths of a psi. -/
def casingCondemned (stringFt dropTenths : Nat) : Bool :=
  testPressureTenths stringFt ≤ 10 * dropTenths

/-- § 31-53(b): with multi-stage cementing, "if the survey shows that the top of
the cement is less than one-third of the distance from the shoe of the surface
casing to the surface, then corrective measures must be taken". Heights above
the shoe, in feet. -/
def correctiveNeeded (shoeDepthFt cementRiseFt : Nat) : Bool := 3 * cementRiseFt < shoeDepthFt

/-- § 31-54: "Two dual controlled, fluid operated blowout preventers with
working pressures equal to the maximum anticipated wellhead pressures shall be
used for all drilling or completion operations involving the use of drill pipe
or tubing after the surface casing has been set", checked "every 24 hours".
`preventers`: how many of that kind; `pipeOrTubing`: the drilling or completion
operation uses drill pipe or tubing. -/
def blowoutOk (preventers ratedPsi anticipatedPsi hoursSinceCheck : Nat)
    (surfaceCasingSet : Bool := true) (pipeOrTubing : Bool := true) : Bool :=
  !(surfaceCasingSet && pipeOrTubing) ||
    (2 ≤ preventers && anticipatedPsi ≤ ratedPsi && hoursSinceCheck ≤ 24)

/-- § 31-55: Christmas tree fittings "with a rated working pressure equal to or
greater than the surface shut-in pressure of the well". -/
def christmasTreeOk (ratedPsi shutInPsi : Nat) : Bool := shutInPsi ≤ ratedPsi

/-- § 31-56: no gas "to escape or be vented into the air unless such gas is
flared and burned". -/
def ventingOk (venting flared : Bool) : Bool := !venting || flared

/-- § 31-57: "adequate provisions for the disposal of salt water or other
impurities ... in such a manner as not to contaminate the water supply of the
city or destroy vegetation" (adequacy a judgment, taken as input). -/
def saltWaterOk (adequate contaminates destroysVegetation : Bool) : Bool :=
  adequate && !contaminates && !destroysVegetation

/-- § 31-58: it is unlawful to permit waste to escape "into any adjoining lots
upon which the permittee does not have leases or other contractual rights to use
the surface, or upon leases not owned by the permittee, or into the alleys,
streets, gutters or sewers of the city". -/
def wasteEscapeOffense (escaped ontoLotWithoutRights intoPublicWay : Bool)
    (ontoLeaseNotOwned : Bool := false) : Bool :=
  escaped && (ontoLotWithoutRights || ontoLeaseNotOwned || intoPublicWay)

/-- § 31-59: "Only portable steel slush tanks for mud or water shall be
permitted". -/
def slushTanksOk (portable steel : Bool) : Bool := portable && steel

/-- A crude oil storage tank of § 31-60: its capacity and what its fire wall
holds, in barrels, and how tank and wall are built. -/
structure StorageTank where
  capacity : Nat
  wallCapacity : Nat
  steel : Bool
  vaporTight : Bool
  earthenWall : Bool
  deriving Repr

/-- § 31-60: at most "two steel tanks for oil storage, not exceeding 500-barrel
capacity each, and so constructed and maintained as to be vapor tight and each
surrounded with an earthen fire wall" that holds "at least one and one-half
times the maximum capacity of such tank". -/
def storageOk (tanks : List StorageTank) : Bool :=
  decide (tanks.length ≤ 2) && tanks.all fun t =>
    t.steel && t.vaporTight && t.earthenWall && decide (t.capacity ≤ 500) &&
      decide (3 * t.capacity ≤ 2 * t.wallCapacity)

/-- § 31-61: secondary recovery, pressure maintenance or automatic lease
equipment may be installed if the person "complies with all safety requirements
of this chapter and of the state railroad commission". -/
def secondaryRecoveryOk (chapterSafety commissionSafety : Bool) : Bool :=
  chapterSafety && commissionSafety

/-- § 31-62: no "fired vessel or open flame nearer than 150 feet to any well or
storage tank". -/
def flameOk (feet : Nat) : Bool := 150 ≤ feet

/-- § 31-63: a fence is needed "within a densely populated area or nearer than
100 feet to a public street", unless the whole lease or tract is fenced. -/
def fenceNeeded (denselyPopulated : Bool) (feetToStreet : Nat) (tractFenced : Bool) : Bool :=
  (denselyPopulated || decide (feetToStreet < 100)) && !tractFenced

/-- § 31-64: the cleared radius: "100 feet around any oil tank or tanks, or
producing wells, or to the limits of the premises, whichever is the lesser". -/
def clearRadius (feetToPremisesLimit : Nat) : Nat := min 100 feetToPremisesLimit

/-- § 31-65: "No prime movers ... for the purpose of pumping wells, except
electric motors." -/
def primeMoverOk (electric : Bool) : Bool := electric

/-- § 31-66: "DANGER, NO SMOKING ALLOWED" signs "on each well, storage tank or
battery of tanks". Whether every such facility has one. -/
def smokingSignsOk (facilities signed : Nat) : Bool := facilities ≤ signed

/-- § 31-67: on abandonment, "cut the surface casing off at least six feet below
the surface", "place at least a 25 foot cement plug", weld the top shut and
fill the hole. -/
def abandonmentOk (cutDepthFt plugFt : Nat) (welded filled : Bool) : Bool :=
  6 ≤ cutDepthFt && 25 ≤ plugFt && welded && filled

/-- § 31-68: mud and materials removed "Within 15 days after the completion or
abandonment". -/
def mudRemovedInTime (days : Nat) : Bool := days ≤ 15

/-- § 31-69: a violation of state law or of a state or federal regulator's rules
on wells "shall also be a violation of this article". -/
def article3Violation (localRuleBroken stateRuleBroken : Bool) : Bool :=
  localRuleBroken || stateRuleBroken

/-! ## 7. Statements and proofs -/

/-- § 31-3's arithmetic: a 5,280-foot square is 640 acres, a 1,320-foot square
is 40, and a block holds sixteen units. -/
theorem grid_arithmetic :
    5_280 * 5_280 = 640 * acre ∧ 1_320 * 1_320 = 40 * acre ∧ (5_280 / 1_320) ^ 2 = 16 := by decide

/-- Every producing well is exactly one of an oil well and a gas well. -/
theorem oil_or_gas_exactly_one (p : Production) (h : 0 < p.barrels ∨ 0 < p.cubicFeet) :
    p.isOilWell = !p.isGasWell := by
  simp only [Production.isOilWell, Production.isGasWell]
  by_cases hb : 0 < p.barrels <;> by_cases hg : 0 < p.cubicFeet <;>
    by_cases hr : p.cubicFeet ≤ 100_000 * p.barrels <;> simp_all <;> omega

/-- 2 barrels with 150,000 cubic feet: an oil well; 1 barrel with 150,000: gas. -/
example : Production.isOilWell ⟨2, 150_000⟩ = true ∧ Production.isGasWell ⟨1, 150_000⟩ = true := by
  decide

/-- § 31-3's own example: S 10 W 5 is the tenth block south and fifth west. -/
example : (Block.west ⟨false, 10, false, 5⟩, Block.south ⟨false, 10, false, 5⟩) =
    (3_150_000 - 26_400, 720_000 - 52_800) := by decide

/-- The South Houston description's beginning point is where § 31-9 says: the
southwest corner of unit 7 of Block S8-E8. -/
theorem south_houston_start_right : unitCorner s8e8 7 .sw = southHoustonStart := by decide

/-- Distances, directions and coordinates in § 31-9 agree with one another. -/
theorem south_houston_calls_consistent : callsConsistent southHoustonStart southHoustonCalls = true := by
  decide

/-- The first call's corner is misnamed: (3,189,600, 683,040) is the northwest
corner of unit 3 (and the northeast corner of unit 2); the northeast corner of
unit 3 is 1,320 feet east. -/
theorem south_houston_corner_misnamed :
    unitCorner s8e8 3 .ne = (3_190_920, 683_040) ∧
    unitCorner s8e8 3 .nw = (3_189_600, 683_040) ∧
    unitCorner s8e8 2 .ne = (3_189_600, 683_040) ∧
    (southHoustonCalls.map Call.cornerRight).head? = some false := by decide

/-- Every other named corner is right. -/
theorem south_houston_other_corners_right :
    (southHoustonCalls.drop 1).all Call.cornerRight = true := by decide

/-- § 31-8's Clinton Field is 25 blocks, § 31-10's Humble Field 28, and the two
share none. -/
example : clintonBlocks.length = 25 ∧ humbleBlocks.length = 28 ∧
    clintonBlocks.all (fun b => !humbleBlocks.contains b) = true := by decide

/-- § 31-11 lists unit 11 of Block S12-E10 twice and unit 10 not at all. -/
theorem webster_s12e10_duplicate :
    websterS12E10.count 11 = 2 ∧ 10 ∉ websterS12E10 ∧ websterS12E10.length = 16 ∧
    10 ∈ websterS10E10 := by decide

/-- § 31-12's "S9-E15-E14" is not a unit number. -/
theorem west_clear_lake_bad_label :
    westClearLakeS9E15.count none = 1 ∧ westClearLakeS9E15.reduceOption = [11, 12, 15, 16] := by decide

/-- For federal surface in the reservoirs, § 31-14 takes the site out of the
chapter while § 31-5(b) asks for an authorization under it. -/
theorem addicks_barker_conflict (s : Site) (h : s.federalReservoir = true) :
    s.chapterApplies = false ∧ s.proviso5bRequiresAuthorization = true := by
  simp [Site.chapterApplies, Site.proviso5bRequiresAuthorization, h]

/-- 399 feet from a house needs the owner's written permission; 400 does not
(and in an exempt field neither does). -/
example : Site.distanceOk { nearestBuildingFt := 399 } = false ∧
    Site.distanceOk { nearestBuildingFt := 400 } = true ∧
    Site.distanceOk { nearestBuildingFt := 50, exemptField := true } = true := by decide

/-- The nearest owner's permission does not cover a second house at 200 feet. -/
example :
    Site.distanceOk
      { nearestBuildingFt := 100
        ownerPermission := true
        otherBuildings := [(200, false)] } = false ∧
    Site.distanceOk
      { nearestBuildingFt := 100
        ownerPermission := true
        otherBuildings := [(200, true), (400, false)] } = true := by decide

/-- A producing well completed 1 June 1959 is exempt; one completed 1 July 1959
is not, nor is a dry hole of 1958. -/
example : preJune1959Exempt (date 1959 6 1) true = true ∧
    preJune1959Exempt (date 1959 7 1) true = false ∧
    preJune1959Exempt (date 1958 1 1) false = false := by decide

/-- The one-well rule: a second active post-1959 well is barred, a substitute
after abandonment is allowed. -/
example : mayDrillInUnit 1 = false ∧ mayDrillInUnit 0 = true := by decide

/-- With the "one additional" well still active, an abandoned 1959 producer may
have its (d) substitute. -/
example : mayDrillInUnit 1 1 = true := by decide

/-- A dual completion needs two permits (§ 31-23(b)). -/
example : permitsNeeded true true = ["oil", "gas"] := by decide

/-- However many drilling permits a permittee holds, he posts at most two
$50,000 bonds. -/
theorem drilling_bonds_capped (n : Nat) : bondsPosted .drilling n = min n 2 * dollars 50_000 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    match k, ih with
    | 0, _ => decide
    | 1, _ => decide
    | k + 2, ih =>
      have h1 : min (k + 2) 2 = 2 := Nat.min_eq_right (by omega)
      have h2 : min (k + 2 + 1) 2 = 2 := Nat.min_eq_right (by omega)
      show bondsPosted .drilling (k + 2) + bondDue .drilling (bondsPosted .drilling (k + 2)) = _
      rw [ih, h1, h2]; decide

/-- For producing wells the cap is two $15,000 bonds. -/
example : bondsPosted .producing 5 = dollars 30_000 := by decide

/-- § 31-28's insurance minimums, at the boundary. -/
example : insuranceOk (dollars 100_000) (dollars 300_000) (dollars 100_000) 15 = true ∧
    insuranceOk (dollars 100_000) (dollars 299_999) (dollars 100_000) 15 = false := by
  decide

/-- § 31-30 sets no filing deadline: an appeal filed a year after the denial
is, on the text, as timely as one filed the next day. -/
theorem appeal_has_no_filing_deadline : appealTimely 365 = true ∧ appealTimely 1 = true := by decide

/-- § 31-32 is silent when the areas are equal. -/
theorem equal_areas_unresolved (a : Nat) : competingWinner a a = none := by
  simp [competingWinner]

/-- 25 acres beats 15, except in an exempt field, where § 31-32 does not apply. -/
example : competingWinner 25 15 = some true ∧ competingWinner 25 15 true = none := by decide

/-- In an exempt field, §§ 31-25 and 31-31 still apply to the part of the unit
outside the field. -/
example : noticeAndPoolingApply true = false ∧ noticeAndPoolingApply true true = true := by decide

/-- A terminated permit or a surrender notice releases a surety who sent no
cancellation notice, once the well is plugged. -/
example : suretyRelease 0 true true = true ∧ suretyRelease 0 true false true = true ∧
    suretyRelease 0 false true = false ∧ suretyRelease 15 true = true ∧
    suretyRelease 14 true = false := by decide

/-- Preventers are not yet required before the surface casing is set. -/
example : blowoutOk 0 0 1000 0 false = true ∧ blowoutOk 0 0 1000 0 = false := by decide

/-- Oil on another operator's lease, where the permittee may use the surface. -/
example : wasteEscapeOffense true false false true = true := by decide

/-- An owner of a fifth of a unit producing 8,000 barrels takes 1,600 as a
working interest or 200 as a royalty. -/
example : workingShare 8_000 1 5 = 1_600 ∧ royaltyShare 8_000 1 5 = 200 := by decide

/-- The royalty is never more than the working interest. -/
theorem royalty_le_working (p a u : Nat) : royaltyShare p a u ≤ workingShare p a u := by
  unfold royaltyShare workingShare
  rcases Nat.eq_zero_or_pos u with hu | hu
  · simp [hu]
  · exact Nat.div_le_div_left (by omega) hu

/-- Silence is a royalty. -/
example : ownerSettlement none = 2 ∧ ownerSettlement (some 1) = 1 := by decide

/-- A lessee holding a quarter of a unit whose well cost $400,000 who does not
elect pays $200,000 out of production. -/
example : nonConsentRecovery (dollars 400_000) 1 4 = dollars 200_000 := by decide

example : permitForfeited 90 = false ∧ permitForfeited 91 = true := by decide

/-- 7:00 a.m. and 7:00 p.m. are inside the delivery window; 7:01 p.m. is not,
except in an emergency. -/
example : deliveryAllowed (hm 7 0) false = true ∧ deliveryAllowed (hm 19 0) false = true ∧
    deliveryAllowed (hm 19 1) false = false ∧ deliveryAllowed (hm 19 1) true = true := by decide

/-- A 10,000-foot producing string is tested at 2,000 psi; a drop of 200 psi
(10 percent) condemns it, a drop of 199.9 does not. -/
example : testPressureTenths 10_000 = 20_000 ∧ casingCondemned 10_000 2_000 = true ∧
    casingCondemned 10_000 1_999 = false := by decide

/-- The casing test condemns exactly at a tenth of the test pressure, for any
length. -/
theorem condemned_iff (L d : Nat) : casingCondemned L d = true ↔ 2 * L ≤ 10 * d := by
  unfold casingCondemned testPressureTenths
  exact decide_eq_true_iff

/-- Cement risen 1,000 feet over a 3,000-foot shoe meets the one-third mark;
999 feet does not. -/
example : correctiveNeeded 3_000 1_000 = false ∧ correctiveNeeded 3_000 999 = true := by decide

/-- Two 500-barrel tanks in walls of 750 barrels pass; a third tank, a 501-barrel
tank, or a 749-barrel wall fails. -/
example : storageOk [⟨500, 750, true, true, true⟩, ⟨500, 750, true, true, true⟩] = true ∧
    storageOk [⟨500, 750, true, true, true⟩, ⟨500, 750, true, true, true⟩,
      ⟨10, 15, true, true, true⟩] = false ∧
    storageOk [⟨501, 800, true, true, true⟩] = false ∧
    storageOk [⟨500, 749, true, true, true⟩] = false := by decide

/-- A wooden, open-topped 400-barrel tank is unlawful whatever its wall holds. -/
example : storageOk [⟨400, 600, false, false, true⟩] = false := by decide

/-- The cleared radius is 100 feet unless the premises end sooner. -/
theorem clear_radius_le (d : Nat) : clearRadius d ≤ 100 ∧ clearRadius d ≤ d :=
  ⟨Nat.min_le_left _ _, Nat.min_le_right _ _⟩

example : fenceNeeded false 99 false = true ∧ fenceNeeded false 100 false = false ∧
    fenceNeeded true 500 true = false := by decide

example : abandonmentOk 6 25 true true = true ∧ abandonmentOk 5 25 true true = false := by decide

example : flameOk 150 = true ∧ flameOk 149 = false := by decide

example : smokingSignsOk 3 3 = true ∧ smokingSignsOk 3 2 = false ∧ saltWaterOk true true false = false := by
  decide

/-- A violation for ten days: up to $5,000 under § 1-6. -/
example : generalMaxFine 10 = dollars 5_000 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def addicksBarker : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 31-5(b), 31-14: does a well on federally owned surface in the \
    Addicks or Barker Reservoirs need the building official's written authorization under \
    article II, or is it outside Chapter 31 altogether?"
  assumed := "Both provisions are stated (`addicks_barker_conflict`); the later § 31-14 is \
    read as controlling, leaving the § 31-5(b) proviso nothing to do."

def appealDeadline : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 31-30: is there any time limit for filing an appeal of a permit \
    denial to the city council?"
  assumed := "None is stated, so none is modelled (`appeal_has_no_filing_deadline`)."

def suretyGrounds : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 31-27(a): does any one of the three listed conditions authorize \
    releasing the surety, or must more than one be met?"
  assumed := "Any one suffices (`suretyRelease`)."

def webster10 : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 31-11: is drilling unit S12-E10-10, omitted from the list (which \
    names S12-E10-11 twice), part of the exempt Webster and Olcott Fields?"
  assumed := "As printed it is not (`webster_s12e10_duplicate`)."

theorem addicksBarker_settled : Settled addicksBarker := sorry
theorem appealDeadline_settled : Settled appealDeadline := sorry
theorem webster10_settled : Settled webster10 := sorry
theorem suretyGrounds_settled : Settled suretyGrounds := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch31OilGas
