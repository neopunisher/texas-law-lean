import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 10, Articles X–XIV: cleanup, nuisances, rats, junked vehicles, graffiti

Written from the printed code (Supplement No. 92), Chapter 10, Article X
(Cleanup after Demolition, §§ 10-441 to 10-444), Article XI (Neighborhood
Nuisances, §§ 10-451 to 10-458), Article XII (Rat Control, §§ 10-481 to 10-506),
Article XIII (Junked Vehicles, §§ 10-531 to 10-539) and Article XIV (Visual
Blight, §§ 10-541 to 10-550.1).

What is written out: the 30-day cleanup and its $250–$2,000 daily fine; the
nuisance list with its numbers (400 and 150 cubic feet of air, weeds over nine
inches, brush under seven feet, the 14-foot and curbline extension, natural-area
mowing at ten and five feet), the graduated fines and the state-law penalty
provisos (§§ 10-451(d), 10-486), notice, city and summary abatement, the 48-inch
summary weed rule and its 10-, 30-, 20- and 7-day clocks, the lien with ten
percent interest, contracts of a year at most; rat control: the 18-inch racks and 14-day
storage, the $100–$2,000 and $100–$4,000 fines, the 15-day notices, the
materials of § 10-502 by gauge and mesh, the ten-foot tree rule; junked vehicles
by the Transportation Code's 72-hour and 30-day tests and $200 fine; graffiti:
ten business days, the hearing, paint, hardship relief, minors under 17 and
markers a quarter-inch wide, the 50-foot infrastructure rule, and the sign.

Findings, each stated as a theorem:

* **A broken cross-reference.** § 10-451(b)(4) yields to "the requirements ...
  established in section 10-331"; § 10-331 is now "Authority of the hearing
  officer" and sets no requirement. The overcrowding standard Article IX now
  carries is the § 10-317 definition (`broken_10_331`).
* **Teenagers have no air.** § 10-451(b)(4) gives 400 cubic feet "to each adult"
  and 150 "to each child under 12 years of age"; a 12- to 17-year-old is neither
  (`teen_gap`). Read "adult" as everyone not a child under 12, and 12-year-olds
  need 400.
* **Is day two the second violation?** § 10-451(d) escalates fines for "the second
  violation by the same person" and "the third and any subsequent", while "Each day
  any violation ... continues shall constitute a separate offense". Read as
  successive daily offenses, a weed lot left three days reaches the third-violation
  range on day 3 (floor $200); read as prior convictions, it stays at $50
  (`escalation_two_readings`).
* **The $4,000 fine and the state cap.** § 10-486 allows $4,000 for any § 10-482
  violation; Local Government Code § 54.001(b)(2) allows $4,000 only for "the
  dumping of refuse". § 10-482(b) reaches garbage "permitted to accumulate or remain
  in any building", which is not dumping and is capped at $2,000 by § 54.001(b)(1)
  (`accumulation_over_state_cap`), on the reading that the state cap goes by the
  conduct punished. Read by the section (§ 10-482 as a whole "governs the dumping
  of refuse"), the $4,000 is lawful throughout. § 10-486's own proviso does not
  decide between them.
* **Two ways to measure a half inch.** § 10-481(6) measures hardware-cloth mesh "in
  its greatest dimension"; § 10-502(j) measures light-well grill openings "in
  shortest dimension"; § 10-502(k) curtain-wall openings in "greatest width". A
  ½-by-3-inch slot passes (j) and fails (k) (`mesh_axis`). The two rules govern
  different openings, so this is an inconsistency of standard, not a
  contradiction: no one opening is subject to both.
* **Paint arrives late, the deadline does not move.** § 10-545 gives an owner "ten
  business days following receipt of the paint materials"; § 10-548 makes it
  unlawful to leave the blight "ten business days after receipt of notice". Paint
  received on business day 4 gives a § 10-545 deadline of day 14, four days after
  § 10-548 makes the blight an offense (`paint_deadline_conflict`).
* **One car, two fines.** An inoperable car with no plates on a private lot is, from
  day one, "open storage" under § 10-361(d) ($200–$2,000 a day, Chapter 10,
  Article IX) and, after 30 days, a junked vehicle; if it is also visible from a
  public place or right-of-way (Transportation Code § 683.072) and not one
  § 683.077(a) excludes, keeping it is an offense under § 10-533 ("not to exceed
  $200"). § 10-532(c) keeps both. The Article IX floor is the Article XIII ceiling
  (`junked_floor_is_ceiling`).
Also noted, without a theorem: the weed hearing has a clock and the graffiti
hearing does not. § 10-453(e)(3) sets the hearing "not later than 20 days" after
the request; § 10-543 sets only ten days' notice of it.

Stale references, noted: § 10-546(a) defines "very low income family" by "24 Code of
Federal Regulations Section 813.102", a part since removed; § 10-453(e)(3) calls
the chief of police "the director". Not modelled: the Transportation Code
procedures §§ 10-534, 10-536 adopt; the warrant applications of §§ 10-535(b) and
10-537(b) (only when property may be entered, with or without a warrant, is
written out).
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch10Nuisances

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections: Local Government Code § 54.001 (fine caps), Health and
Safety Code §§ 342.006–342.008 (weed notice, abatement and lien), Transportation
Code §§ 683.071–683.074, 683.077 (junked vehicles). -/
def cites : List (Code × String) :=
  [(.LG, "54.001"), (.HS, "342.006"), (.HS, "342.007"), (.HS, "342.008"), (.TN, "683.071"),
   (.TN, "683.072"),
   (.TN, "683.073"), (.TN, "683.074"), (.TN, "683.077")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["10-441", "10-442", "10-443", "10-444",
   "10-451", "10-452", "10-453", "10-454", "10-455", "10-456", "10-457", "10-458",
   "10-481", "10-482", "10-483", "10-484", "10-485", "10-486", "10-496", "10-497", "10-498",
   "10-499", "10-500", "10-501", "10-502", "10-503", "10-504", "10-505", "10-506",
   "10-531", "10-532", "10-533", "10-534", "10-535", "10-536", "10-537", "10-538", "10-539",
   "10-541", "10-542", "10-543", "10-544", "10-545", "10-546", "10-547", "10-548", "10-549",
   "10-550", "10-550.1"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## Article X: cleanup after demolition -/

/-- § 10-441(a)(1)–(5): the five items of cleanup. -/
structure Cleanup where
  debrisRemoved : Bool
  holesFilled : Bool
  materialsRemovedOrStored : Bool
  pipesHandled : Bool
  piersRemoved : Bool
  deriving DecidableEq, Repr

def Cleanup.done (c : Cleanup) : Bool :=
  c.debrisRemoved && c.holesFilled && c.materialsRemovedOrStored && c.pipesHandled && c.piersRemoved

/-- § 10-441(a): "Within 30 days after any building or structure is demolished or
removed". § 10-444: each day not done after that is an offense. Days since
demolition; the count of offense days. -/
def cleanupOffenseDays (daysSinceDemolition : Nat) (c : Cleanup) : Nat :=
  if c.done then 0 else daysSinceDemolition - 30

/-- § 10-443: the notice orders completion "within 30 days of service". -/
def noticeDeadlinePassed (daysSinceService : Nat) (c : Cleanup) : Bool :=
  decide (30 < daysSinceService) && !c.done

/-- § 10-444: "not less than $250.00, nor more than $2,000.00", each day separate.
Cents. -/
def cleanupFine (days : Nat) : Cents × Cents := (perDay (dollars 250) days, perDay (dollars 2_000) days)

/-- § 10-441 runs from demolition, not notice: an owner never noticed is already
liable for 15 days' fines on day 45. -/
example : cleanupOffenseDays 45 ⟨false, true, true, true, true⟩ = 15 ∧ cleanupFine 15 = (dollars 3_750, dollars 30_000) := by
  decide

/-- § 10-442: every city employee reports, in writing, a lot believed not cleaned. -/
def mustReport (believesIncomplete : Bool) : Bool := believesIncomplete

/-! ## Article XI: neighborhood nuisances -/

/-- § 10-451(b)(4): "less than 400 cubic feet of air to each adult, and 150 cubic
feet of air to each child under 12 years of age". Ages of the occupants; the air
required, with `none` where the text gives no figure for an occupant. -/
def airFor (age : Nat) (adultAge : Nat) : Option Nat :=
  if age < 12 then some 150 else if adultAge ≤ age then some 400 else none

/-- Ages 12 to 17 are neither "adult" (18) nor "child under 12". -/
theorem teen_gap : airFor 15 18 = none ∧ airFor 11 18 = some 150 ∧ airFor 18 18 = some 400 := by
  decide

/-- Read "adult" as anyone 12 or older, the gap closes. -/
theorem no_gap_if_adult_is_12 (a : Nat) : (airFor a 12).isSome := by
  unfold airFor; by_cases h : a < 12 <;> simp [h]; omega

/-- The air required for a room, on the reading that "adult" is anyone 12 or older. -/
def airRequired (ages : List Nat) : Nat := (ages.map fun a => (airFor a 12).getD 400).sum

def crowded (cubicFeet : Nat) (ages : List Nat) : Bool := cubicFeet < airRequired ages

/-- Two adults and two children need 1,100 cubic feet: a 10-by-12 room with an
8-foot ceiling (960) is a nuisance. -/
example : airRequired [35, 33, 8, 5] = 1_100 ∧ crowded 960 [35, 33, 8, 5] = true := by decide

/-- § 10-451(b)(4): "To the extent of any conflict between the requirements of this
item and those established in section 10-331 of this Code, the more restrictive
shall apply." What § 10-331 is now. -/
def section10_331Heading : String := "Authority of the hearing officer"

-- The code's § 10-331 bears that heading (checked against the parsed code).
#guard TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s =>
  s.label == "10-331" && s.heading == section10_331Heading

/-- § 10-451(b)(4) defers to "requirements ... established in section 10-331"; the
section it names confers the hearing officer's authority and sets no
requirement of air or floor area, so the comparison it orders has nothing to
compare. The requirement a current reader would use is § 10-317's
"overcrowded". -/
def requirementIn10_331 : Option Nat := none

theorem broken_10_331 :
    section10_331Heading = "Authority of the hearing officer" ∧ requirementIn10_331 = none :=
  ⟨rfl, rfl⟩

/-- § 10-451(b)(10): "weeds" include "all rank and uncultivated vegetable growth
or matter which has grown to more than nine inches in height or which, regardless
of height, is liable to become an unwholesome or decaying mass or a breeding place
for mosquitoes or vermin"; "brush" is uncultivated "trees or shrubbery under seven
feet". Inches. Ragweed is named under the item's other words, "any and all other
objectionable, unsightly, or insanitary matter", which are not modelled. -/
def isWeed (rank cultivated : Bool) (inches : Nat) (liableToDecayOrBreed : Bool) : Bool :=
  rank && !cultivated && (decide (9 < inches) || liableToDecayOrBreed)

/-- Four inches of rank growth breeding vermin is a weed; a cultivated foot-high
planting is not. -/
example : isWeed true false 4 true = true ∧ isWeed true true 12 false = false ∧
    isWeed true false 10 false = true ∧ isWeed true false 9 false = false := by decide

def isBrush (inches : Nat) (cultivated : Bool) : Bool := decide (inches < 84) && !cultivated

/-- § 10-451(b)(10): the lot extends beyond its line "to the curbline of adjacent
streets, where a curbline has been established, and 14 feet beyond the property
line where no curbline has been established", and "to the center of adjacent
alleys". Feet beyond the property line the owner answers for, on a street side. -/
def reachOnStreet (curbline : Option Nat) : Nat := curbline.getD 14

/-- § 10-451(b)(10): the natural-area defense: a § 32-10 permit, no imminent hazard,
and mowing "within ten feet of a public roadway and within five feet of a public
sidewalk". Feet of unmowed growth from each. -/
def naturalAreaDefense (permit noHazard : Bool) (unmowedFromRoad unmowedFromSidewalk : Nat) : Bool :=
  permit && noHazard && decide (10 ≤ unmowedFromRoad) && decide (5 ≤ unmowedFromSidewalk)

/-- § 10-451(c): an affirmative defense to (b)(12) (urine, feces, vomit) that it is
"specifically authorized or permitted by law". -/
def bodilyFluidsOffense (present authorized : Bool) : Bool := present && !authorized

/-- § 10-451(d): the city's fine range for the `n`th violation (1, 2, 3, ...), in
cents (`nuisancePenalty` adds the state-law proviso).
`item12`: the separate scale for (b)(12), whose third tier runs to "the maximum
amount allowed by law", here $2,000 (Local Government Code § 54.001(b)(1)). -/
def nuisanceFine (item12 : Bool) (n : Nat) : Cents × Cents :=
  if item12 then
    if n ≤ 1 then (dollars 200, dollars 1_000) else if n = 2 then (dollars 400, dollars 1_500)
    else (dollars 600, dollars 2_000)
  else
    if n ≤ 1 then (dollars 50, dollars 1_000) else if n = 2 then (dollars 100, dollars 1_500)
    else (dollars 200, dollars 2_000)

/-- The penalty on conviction: the city's range, or "the criminal penalties set
out in state law". -/
inductive Penalty where
  | cityFine (range : Cents × Cents)
  | stateLaw
  deriving DecidableEq, Repr

/-- The proviso §§ 10-451(d) and 10-486 share: an offense "which offense is also a
violation of the criminal provisions of any state law" takes the state penalties. -/
def penaltyFor (alsoStateOffense : Bool) (cityRange : Cents × Cents) : Penalty :=
  if alsoStateOffense then .stateLaw else .cityFine cityRange

/-- § 10-451(d), with its proviso. -/
def nuisancePenalty (item12 : Bool) (n : Nat) (alsoStateOffense : Bool) : Penalty :=
  penaltyFor alsoStateOffense (nuisanceFine item12 n)

example : nuisancePenalty false 1 true = .stateLaw ∧
    nuisancePenalty false 1 false = .cityFine (dollars 50, dollars 1_000) := by decide

/-- A violation continuing `d` days, read as successive violations (each day a
"violation"): day `k` is the `k`th. The sum of minimum fines. -/
def minTotalSuccessive (d : Nat) : Cents := ((List.range d).map fun k => (nuisanceFine false (k + 1)).1).sum

/-- Read as the person's first violation throughout, every day at the first tier. -/
def minTotalFirst (d : Nat) : Cents := perDay (nuisanceFine false 1).1 d

theorem escalation_two_readings :
    minTotalSuccessive 3 = dollars 350 ∧ minTotalFirst 3 = dollars 150 ∧
    (nuisanceFine false 3).1 = dollars 200 := by decide

/-- Every tier's ceiling is within § 54.001(b)(1)'s $2,000. -/
theorem tiers_within_state_cap (b : Bool) (n : Nat) :
    (nuisanceFine b n).2 ≤ stateCap .publicHealthSanitation := by
  unfold nuisanceFine
  cases b <;> simp only [Bool.false_eq_true, ↓reduceIte] <;>
    (by_cases h1 : n ≤ 1 <;> by_cases h2 : n = 2 <;> simp [h1, h2] <;> decide)

/-- § 10-452: written notice before abatement, except for § 10-453(e) weeds and
brush; § 10-456 also lets the director or health officer order a nuisance "likely
to have an immediate adverse effect" "summarily abated", with § 10-453(e) notice
(within ten days after) and hearing. `summaryOrdered`: such an order was made. -/
def noticeRequiredBeforeAbatement (weedsOver48 summaryOrdered : Bool) : Bool :=
  !weedsOver48 && !summaryOrdered

example : noticeRequiredBeforeAbatement false true = false ∧
    noticeRequiredBeforeAbatement false false = true := by decide

/-- § 10-453(b): the charge per lot is the tabulated cost, or the fee schedule's
minimum if more. Cents. -/
def abatementCharge (cost minimumFee : Cents) : Cents := max cost minimumFee

/-- § 10-453(c): the lien secures "the expenditure so made, plus ten percent
interest"; Health and Safety Code § 342.007(c) (which § 342.008(f) applies to the
48-inch weeds) secures "interest accruing at the rate of 10 percent on the amount
due from the date of payment by the municipality". Cents, days since the city
paid. **A choice:** 10 percent a year, simple, on a 365-day year, not a one-time
10 percent. -/
def lienAmount (expenditure : Cents) (daysSincePayment : Nat) : Cents :=
  expenditure + expenditure * daysSincePayment / 3650

/-- Nothing has accrued on the day of payment; three years add 30 percent. -/
example : lienAmount 1_000_00 0 = 1_000_00 ∧ lienAmount 1_000_00 365 = 1_100_00 ∧
    lienAmount 1_000_00 (3 * 365) = 1_300_00 := by decide

/-- § 10-453(e): "Weeds or brush higher than 48 inches" are abated without notice. -/
def summaryWeeds (inches : Nat) : Bool := 48 < inches

/-- § 10-453(e)(2)–(3): notice "Not later than the tenth day after" abatement; a
hearing request "within 30 days following the date of the abatement"; the hearing
"not later than 20 days after" the request; notice of it "at least seven days
prior", "Unless notice is waived by the owner". Days after abatement for notice
and request, after the request for the hearing and its notice. -/
structure WeedClock where
  noticeDay : Nat
  requestDay : Nat
  hearingAfterRequest : Nat
  hearingNoticeBefore : Nat
  /-- the owner waived notice of the hearing -/
  hearingNoticeWaived : Bool := false
  deriving DecidableEq, Repr

def WeedClock.ok (c : WeedClock) : Bool :=
  decide (c.noticeDay ≤ 10) && decide (c.requestDay ≤ 30) && decide (c.hearingAfterRequest ≤ 20) &&
  (c.hearingNoticeWaived ||
    (decide (7 ≤ c.hearingNoticeBefore) && decide (c.hearingNoticeBefore ≤ c.hearingAfterRequest)))

/-- With notice of the hearing waived, none need be given. -/
example : WeedClock.ok ⟨5, 10, 15, 0, true⟩ = true ∧ WeedClock.ok ⟨5, 10, 15, 0, false⟩ = false := by
  decide

/-- The latest hearing is day 50 after abatement, and unless waived its notice
must go out by day 13 after the request. -/
theorem weed_clock_bounds (c : WeedClock) (h : c.ok = true) :
    c.requestDay + c.hearingAfterRequest ≤ 50 ∧
    (c.hearingNoticeWaived = false → c.hearingAfterRequest - c.hearingNoticeBefore ≤ 13) := by
  cases hw : c.hearingNoticeWaived <;> simp [WeedClock.ok, hw] at h ⊢ <;> omega

/-- § 10-453(e)(4): no lien unless the hearing finds the weeds were over 48 inches. -/
def lienAuthorized (hearingHeld violationFound : Bool) : Bool := !hearingHeld || violationFound

/-- § 10-454: abatement contracts run "during a stipulated time not to exceed one
year". Months. -/
def contractTermOk (months : Nat) : Bool := months ≤ 12

/-- § 10-455: a vacant-lot owner may contract with the city for mowing at not less
than the minimum fee per lot. -/
def mowingChargeOk (charge minimumFee : Cents) : Bool := minimumFee ≤ charge

/-- § 10-456: summary abatement where a nuisance "is likely to have an immediate
adverse effect upon the public health or safety", with § 10-453(e) notice and
hearing. -/
def summaryAbatement (immediateEffect : Bool) : Bool := immediateEffect

/-- § 10-457: a release only when "the debt ... has been paid in full", and only for
the property paid for. -/
def mayRelease (paidInFull : Bool) : Bool := paidInFull

/-- § 10-458: the remedies are cumulative; a civil suit may recover expenses and
fees in addition. -/
def remediesCumulative : Bool := true

/-! ## Article XII: rat control -/

/-- Lumber, boxes, barrels or similar material left on a premises, lot or alley. -/
structure Stored where
  /-- "may be used as a harborage for rats" -/
  mayHarborRats : Bool
  onOpenRacks : Bool
  elevatedInches : Nat
  clearSpaceUnderneath : Bool
  daysStored : Nat
  /-- at an elevation the neighborhood protection official designated -/
  atDesignatedElevation : Bool
  deriving DecidableEq, Repr

/-- § 10-483: such material is unlawful "unless the same is placed on open racks
and elevated not less than 18 inches above the ground, with a clear intervening
space underneath"; not so when "stored temporarily, for a period not to exceed 14
days, at an elevation designated by the neighborhood protection official". -/
def lumberOffense (s : Stored) : Bool :=
  s.mayHarborRats &&
  !(s.onOpenRacks && decide (18 ≤ s.elevatedInches) && s.clearSpaceUnderneath) &&
  !(decide (s.daysStored ≤ 14) && s.atDesignatedElevation)

/-- Five days on the ground with no elevation designated is an offense, and so is
material raised 20 inches but not on open racks with clear space beneath; 14 days
at a designated elevation is not. -/
example : lumberOffense ⟨true, false, 0, false, 5, false⟩ = true ∧
    lumberOffense ⟨true, false, 20, false, 60, false⟩ = true ∧
    lumberOffense ⟨true, false, 0, false, 14, true⟩ = false ∧
    lumberOffense ⟨true, true, 18, true, 60, false⟩ = false := by decide

/-- § 10-484: non-commercial feed or grain outside a metal bin. -/
def feedOffense (commercial inMetalBin : Bool) : Bool := !commercial && !inMetalBin

/-- § 10-486: "$100.00 nor more than $2,000.00"; for § 10-482, "$100.00 nor more
than $4,000.00". Cents. The city's range (`ratPenalty` adds the state-law
proviso). -/
def ratFine (is10_482 : Bool) : Cents × Cents :=
  if is10_482 then (dollars 100, dollars 4_000) else (dollars 100, dollars 2_000)

/-- § 10-486, with its proviso. -/
def ratPenalty (is10_482 alsoStateOffense : Bool) : Penalty :=
  penaltyFor alsoStateOffense (ratFine is10_482)

example : ratPenalty true true = .stateLaw ∧
    ratPenalty true false = .cityFine (dollars 100, dollars 4_000) := by decide

/-- What § 10-482 covers. -/
inductive DumpKind where
  /-- (a) dumping food waste on land or water -/
  | dumping
  /-- (b) garbage "permitted to accumulate or remain" in a building -/
  | accumulation
  deriving DecidableEq, Repr

/-- Local Government Code § 54.001(b), read by the conduct: "the dumping of
refuse" ($4,000), or public health and sanitation otherwise ($2,000). -/
def DumpKind.subject : DumpKind → PenaltySubject
  | .dumping => .dumpingRefuse
  | .accumulation => .publicHealthSanitation

/-- A $3,000 fine for an accumulation is within § 10-486 but over the state cap,
on the reading that § 54.001(b) classifies by the conduct (an accumulation is not
"dumping"); on the reading that it classifies by the ordinance (§ 10-482 "governs
the dumping of refuse"), the $4,000 cap applies to all of § 10-482. -/
theorem accumulation_over_state_cap :
    (ratFine true).2 = dollars 4_000 ∧ dollars 3_000 ≤ (ratFine true).2 ∧
    stateCap DumpKind.accumulation.subject < dollars 3_000 ∧
    (ratFine true).2 ≤ stateCap DumpKind.dumping.subject := by decide

/-- § 10-498(b): the order gives "in no event less than 15 days"; § 10-500(a): the
council hearing "at any time after the expiration of 15 days after the mailing";
§ 10-501(a): measures "within 15 days after receipt of notice". -/
def ratOrderDaysOk (daysGiven : Nat) : Bool := 15 ≤ daysGiven
def councilHearingOk (daysAfterMailing : Nat) : Bool := 15 < daysAfterMailing
def occupantLate (daysAfterReceipt : Nat) (measuresBegun : Bool) : Bool :=
  decide (15 < daysAfterReceipt) && !measuresBegun

/-- §§ 10-496, 10-497, 10-505, 10-506: business buildings built ratproof, kept
rat-stopped and rat-free, breaks repaired, removed stoppage restored. -/
def businessBuildingOk (ratproofIfNew ratStopped ratFree breaksRepaired : Bool) : Bool :=
  ratproofIfNew && ratStopped && ratFree && breaksRepaired

/-- Sheet-metal gauge: a higher number is thinner, so "not less than 24-gauge
in thickness" means a gauge number of 24 or less. -/
def gaugeAtLeast (required actual : Nat) : Bool := actual ≤ required

/-- § 10-502(i): hardware cloth "not less than 19-gauge wire" with "a mesh of not
greater than one-half inch"; sheet metal "not less than 24-gauge". Mesh in
sixteenths of an inch. -/
def hardwareClothOk (gauge meshSixteenths : Nat) : Bool := gaugeAtLeast 19 gauge && decide (meshSixteenths ≤ 8)
def sheetMetalOk (gauge : Nat) : Bool := gaugeAtLeast 24 gauge

/-- § 10-502(f): doors' lower eight inches sheathed, and "the maximum clearance
between any door, door jambs, and sill shall not be greater than three-eighths of
an inch". Sixteenths. -/
def doorClearanceOk (sixteenths : Nat) : Bool := sixteenths ≤ 6

/-- An opening, its short and long sides in sixteenths of an inch. -/
structure Opening where
  short : Nat
  long : Nat
  deriving DecidableEq, Repr

/-- § 10-502(j)(1): openings "not to exceed one-half inch in shortest dimension". -/
def okShortest (o : Opening) : Bool := o.short ≤ 8

/-- § 10-481(6), § 10-502(k): "in its greatest dimension", "in greatest width". -/
def okGreatest (o : Opening) : Bool := o.long ≤ 8

/-- A ½-by-3-inch slot passes the light-well rule and fails the curtain-wall rule
(different openings: an inconsistency of standard, not a contradiction). -/
theorem mesh_axis : okShortest ⟨8, 48⟩ = true ∧ okGreatest ⟨8, 48⟩ = false := by decide

/-- The greatest-dimension test is the stricter. -/
theorem greatest_stricter (o : Opening) (h : o.short ≤ o.long) (g : okGreatest o = true) :
    okShortest o = true := by
  simp [okGreatest, okShortest] at *; omega

/-- § 10-502(k): buildings on piers with sills "less than 12 inches above the
surface" need a curtain wall "not less than four inches in thickness and 18 inches
in depth", a shelf "four inches thick" extending "eight inches", and vents "not
less than two square feet for each 20 lineal feet of wall". Inches; square inches
of vent per lineal feet of wall. -/
def curtainWallRequired (sillInches : Nat) : Bool := sillInches < 12

def curtainWallOk (thick depth shelfThick shelfOut ventSqIn wallFeet : Nat) : Bool :=
  decide (4 ≤ thick) && decide (18 ≤ depth) && decide (4 ≤ shelfThick) && decide (8 ≤ shelfOut) &&
  decide (288 * wallFeet ≤ 20 * ventSqIn)

/-- 100 feet of curtain wall needs ten square feet (1,440 square inches) of vents. -/
example : curtainWallOk 4 18 4 8 1_440 100 = true ∧ curtainWallOk 4 18 4 8 1_439 100 = false := by
  decide

/-- § 10-503: market display racks "not less than 18 inches above the floor
pavement", on a paved floor. -/
def marketRackOk (paved : Bool) (inches : Nat) : Bool := paved && decide (18 ≤ inches)

/-- § 10-504(c): no branch "closer than ten feet to any business building". Feet. -/
def treeClearanceOk (feet : Nat) : Bool := 10 ≤ feet

/-- § 10-504(a): nothing a rat could climb may lean against the building. -/
def climbingOffense (objectLeaning : Bool) : Bool := objectLeaning

/-- § 10-485, § 10-499: burrows treated as directed; inspections not refused. -/
def inspectionRefused (refused : Bool) : Bool := refused

/-! ## Article XIII: junked vehicles -/

/-- Transportation Code § 683.071(a), adopted by § 10-531: a self-propelled vehicle
that is wrecked, dismantled or discarded, or "inoperable" for "more than 72
consecutive hours, if the vehicle is on public property" or "30 consecutive days,
if ... on private property"; (b) for a motor vehicle, only with an expired or no
plate. -/
def isJunked (selfPropelled wrecked : Bool) (onPublic : Bool) (hoursInoperable : Nat)
    (plateCurrent : Bool) : Bool :=
  selfPropelled && !plateCurrent &&
  (wrecked || (if onPublic then decide (72 < hoursInoperable) else decide (30 * 24 < hoursInoperable)))

/-- §§ 10-532(a), (b), 10-533: the offense (§ 683.073(a)) is maintaining a public
nuisance that § 683.072 describes, "A junked vehicle, including a part of a junked
vehicle, that is visible at any time of the year from a public place or public
right-of-way"; the article does not apply to a vehicle § 683.077(a) describes. -/
def junkedNuisance (junked visibleFromPublic described683_077 : Bool) : Bool :=
  junked && visibleFromPublic && !described683_077

/-- § 10-533: the offense carries "a fine not to exceed $200" (§ 683.073(b)). -/
def junkedMaxFine : Cents := dollars 200

/-- § 10-361(d) (Article IX) bars open storage of "any inoperable motor vehicle",
fined by § 10-324 at $200–$2,000 a day. -/
def openStorageFine : Cents × Cents := (dollars 200, dollars 2_000)

/-- On day 10 the unplated car on a private lot is not yet junked but is already
open storage; after 30 days it is junked too, and a public nuisance if it can be
seen from a public place or right-of-way. The open-storage floor equals the
junked-vehicle ceiling. -/
theorem junked_floor_is_ceiling :
    isJunked true false false (10 * 24) false = false ∧
    isJunked true false false (31 * 24) false = true ∧
    junkedNuisance (isJunked true false false (31 * 24) false) true false = true ∧
    junkedNuisance (isJunked true false false (31 * 24) false) false false = false ∧
    openStorageFine.1 = junkedMaxFine := by decide

/-- § 10-532(b), § 683.077(a): the article does not apply to a vehicle enclosed in
a building out of view, or lawfully kept by a dealer, junkyard or collector,
orderly, healthy and screened. -/
def exempt683_077 (enclosedUnseen : Bool) (dealerOrCollector orderly noHazard screened : Bool) : Bool :=
  enclosedUnseen || (dealerOrCollector && orderly && noHazard && screened)

/-- §§ 10-535, 10-537: to investigate or to enforce an order, the official may enter
vacant property if he does not "alter or damage the property" and the entry is not
criminal trespass under Penal Code § 30.05, and occupied property only with
permission. (b) of each: if he "is denied permission ... or if entry would
constitute an offense under Section 30.05", "entry shall be made only" under a
warrant (an inspection or search warrant to investigate, an abatement warrant to
enforce). -/
def junkedEntryLawful (vacant damages trespass permission warrant : Bool)
    (denied : Bool := false) : Bool :=
  (!trespass && !denied && ((vacant && !damages) || (!vacant && permission))) || warrant

/-- Entry that would be trespass needs a warrant, vacant lot or not. -/
theorem trespass_needs_warrant (v d p denied : Bool) :
    junkedEntryLawful v d true p false denied = false := by
  cases v <;> cases d <;> cases p <;> cases denied <;> rfl

/-- So does entry on a vacant lot once permission has been refused. -/
example : junkedEntryLawful true false false false false true = false ∧
    junkedEntryLawful true false false false false = true ∧
    junkedEntryLawful false false true true false = false := by decide

/-- § 10-536(e), (i): one postponement for good cause; the vehicle "is presumed to
be inoperable, unless demonstrated otherwise by its registered owner". -/
def presumedInoperable (ownerShowsOperable : Bool) : Bool := !ownerShowsOperable

/-- § 10-536(b): records kept "for at least three years". -/
def mayDiscard (years : Nat) : Bool := 3 ≤ years

/-- § 10-538: reconstructing or making operable a removed junked vehicle is
unlawful. § 10-539(2): the contractor's final disposition "no later than one year
after the contractor takes possession"; § 1-2, a "year" is "a calendar year".
**A choice:** from 29 February the year ends on 28 February (`plusYears`). -/
def dispositionTimely (possession disposition : Day) : Bool :=
  disposition.n ≤ (plusYears possession 1).n

/-- A year spanning 29 February has 366 days, all within it. -/
example : dispositionTimely (date 2027 3 1) (date 2028 3 1) = true ∧
    dispositionTimely (date 2027 3 1) (date 2028 3 2) = false ∧
    daysBetween (date 2027 3 1) (date 2028 3 1) = 366 := by decide

/-- § 10-534(c): the official may cite criminally, cite administratively, or remove
the vehicle under §§ 683.074–683.075. -/
inductive JunkedRemedy where
  | criminal | administrative | removal
  deriving DecidableEq, Repr

/-! ## Article XIV: visual blight -/

/-- § 10-541: "Minor means any person under 17 years of age." -/
def isMinor (age : Nat) : Bool := age < 17

/-- § 10-541: a "permanent broad-tipped marker" has a non-water-soluble fluid and a
tip "1/4-inch or greater in width"; a "paint stick" leaves a mark "of at least
1/4-inch". Sixteenths. -/
def isBroadMarker (waterSoluble : Bool) (tipSixteenths : Nat) : Bool :=
  !waterSoluble && decide (4 ≤ tipSixteenths)

/-- § 10-541 "Unauthorized": lack of consent presumed on any of three
circumstances, unless the owner proves otherwise. -/
def presumedUnauthorized (noSpecificAuthorization inconsistentWithUse unknownPerson ownerProvesConsent : Bool) :
    Bool :=
  (noSpecificAuthorization || inconsistentWithUse || unknownPerson) && !ownerProvesConsent

/-- § 10-542: the time to abate "shall not be less than ten business days". -/
def abatementTimeOk (businessDays : Nat) : Bool := 10 ≤ businessDays

/-- § 10-543: a hearing request "within ten days following the date the city mails
or delivers" the notice; notice of the hearing "at least ten days prior". -/
def graffitiHearingRequestTimely (days : Nat) : Bool := days ≤ 10

/-- § 10-544: the city may abate if the owner neither abates nor requests a hearing,
or the hearing finds a nuisance. -/
def cityMayAbate (abated requested foundNuisance : Bool) : Bool :=
  (!abated && !requested) || foundNuisance

/-- § 10-548(a): unlawful to leave the blight "for a period of ten business days
after receipt of notice", with (c) a defense for a prior graffiti waiver. Business
days after receipt. -/
def blightOffense (businessDaysAfterNotice : Nat) (abated waiverFiled : Bool) : Bool :=
  decide (10 < businessDaysAfterNotice) && !abated && !waiverFiled

/-- § 10-545: "ten business days following receipt of the paint materials". The
last day, in business days after the notice. -/
def paintDeadline (paintReceivedDay : Nat) : Nat := paintReceivedDay + 10

/-- Paint received on business day 4: § 10-545 runs to day 14, but § 10-548 makes
the blight an offense from day 11. -/
theorem paint_deadline_conflict :
    paintDeadline 4 = 14 ∧ blightOffense 11 false false = true ∧ 11 ≤ paintDeadline 4 := by decide

/-- § 10-546(a): free abatement for a very-low-income homestead where no resident
family member can paint; (b) for a property with "at least two prior visual blight
incidents ... during the preceding 180 days" each abated "within ten business days".
Days since each prior incident and business days each took to abate. -/
def hardshipRelief (lowIncomeHomesteadUnable : Bool) (priors : List (Nat × Nat)) : Bool :=
  lowIncomeHomesteadUnable ||
  (let recent := priors.filter fun p => decide (p.1 ≤ 180)
   decide (2 ≤ recent.length) && recent.all fun p => decide (p.2 ≤ 10))

example : hardshipRelief false [(30, 5), (100, 10)] = true := by decide
example : hardshipRelief false [(30, 5), (200, 10)] = false := by decide
example : hardshipRelief false [(30, 5), (100, 11)] = false := by decide

/-- § 10-546(c): relief applications "within ten days following the date the city
mails or delivers" the notice. -/
def hardshipApplicationTimely (days : Nat) : Bool := days ≤ 10

/-- § 10-547: no lease excuses compliance. -/
def blightViolationDespiteLease (v _lease : Bool) : Bool := v

/-- Where a person is with a graffiti implement, for § 10-549. -/
inductive Place where
  | school | adjacentPublic | privateNoConsent | privateConsent
  | cityFacility
  /-- within this many feet of an underpass, bridge abutment, storm drain, etc. -/
  | nearInfrastructure (feet : Nat)
  | elsewhere
  deriving DecidableEq, Repr

/-- § 10-549(a): a minor with a graffiti implement on school, adjacent public or
non-consenting private property, except markers and paint sticks needed for a
class; (b) anyone in a city facility or "within 50 feet of any underpass", unless
the city authorizes it. -/
def implementOffense (age : Nat) (p : Place) (markerForClass cityAuthorized : Bool) : Bool :=
  match p with
  | .school | .adjacentPublic | .privateNoConsent => isMinor age && !markerForClass
  | .cityFacility => !cityAuthorized
  | .nearInfrastructure ft => decide (ft ≤ 50) && !cityAuthorized
  | _ => false

example : implementOffense 30 (.nearInfrastructure 50) false false = true := by decide
example : implementOffense 30 (.nearInfrastructure 51) false false = false := by decide
example : implementOffense 16 .school true false = false := by decide

/-- § 10-550: furnishing a broad marker or paint stick to a minor, by anyone not a
parent or guardian; (b) an employee's act is not the employer's if the employer
trains, the employee attended, and the employer did not encourage it. -/
def furnishingOffense (buyerAge : Nat) (isParent : Bool) : Bool := isMinor buyerAge && !isParent

def employerLiable (employeeViolated requiresTraining attended encouraged : Bool) : Bool :=
  employeeViolated && !(requiresTraining && attended && !encouraged)

/-- § 10-550.1: the sign states violators "can be fined up to $500.00". Cents. -/
def signStatedFine : Cents := dollars 500

/-- Article XIV names no penalty, so § 1-6(a)'s $500 ceiling (`generalFineCap`)
is the one the sign states. -/
theorem sign_matches_general_penalty : signStatedFine = generalFineCap := rfl

/-! ### Questions for case law -/

namespace CaseLaw

def secondViolation : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 10-451(d): does 'the second violation by the same person' \
    count a continuing violation's second day (each day being a separate offense), or \
    only a later, separate violation?"
  assumed := "Both readings are modelled (`minTotalSuccessive`, `minTotalFirst`); \
    neither is taken as the law."

def paintExtends : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 10-545, 10-548: does an owner's ten business days after \
    receiving city paint extend the ten business days after notice before the blight \
    becomes an offense?"
  assumed := "The two deadlines are modelled separately (`paintDeadline`, `blightOffense`)."

def lienInterest : OpenQuestion where
  sections := [(.HS, "342.007"), (.HS, "342.008")]
  question := "Houston Code § 10-453(c): is 'plus ten percent interest' added once, or \
    does it accrue at 10 percent a year from the city's payment, as Health and Safety \
    Code § 342.007(c) provides for the lien?"
  assumed := "10 percent a year, simple, on a 365-day year, from the day the city paid \
    (`lienAmount`)."

def yearFromLeapDay : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 1-2, 10-539(2): does 'one year after' possession taken on \
    29 February end on 28 February or 1 March?"
  assumed := "28 February (`dispositionTimely`, `plusYears`)."

theorem secondViolation_settled : Settled secondViolation := sorry
theorem lienInterest_settled : Settled lienInterest := sorry
theorem yearFromLeapDay_settled : Settled yearFromLeapDay := sorry
theorem paintExtends_settled : Settled paintExtends := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch10Nuisances
