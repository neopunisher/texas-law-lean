import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 10, Article IX: Houston Building Standards Code

Written from the printed code (Supplement No. 92), Chapter 10, Article IX
(§§ 10-316 to 10-412), as adopted by Ord. No. 2011-108 and amended.

What is written out: the § 10-317 definitions that carry numbers ("dwelling",
"family", "overcrowded" with its 150/100/70/50 square feet and its counting of
children, "record proceeding" over $250,000); entry and warrants (§ 10-320);
the $200–$2,000 daily fine and its defense (§ 10-324); hearings before the
hearing officer: records kept three years, the recording rules, one
postponement, who may be heard (§ 10-332); the commission: two panels of five,
eight alternates, two-year staggered terms, the quorum of 14 and the panel vote
of three (§ 10-342); the minimum standards: owners' and occupants' duties, the
congregate-living fixture table, handrails over 30 inches, ventilation of 1½
square feet per 25 feet of wall, hot water at 120°F, heat of 70°F at 20°F
outside, cooling to 80°F or 20 below outside, windows of 10% (skylights 15%) of
floor area, 40% openable, and the affirmative defenses (§§ 10-361 to 10-366);
dangerous buildings: the ¼-inch-per-foot lean, the 33% and 50% damage tests, a
vacant building unsecured more than seven days in any 30, the placards and their
48 hours (§§ 10-371 to 10-375); securing (§§ 10-381, 10-382); emergencies and the
15-, 30- and 90-day notice and hearing clock (§§ 10-391 to 10-394); and the Fire
Code appeals and their 30- and 90-day clocks (§§ 10-411, 10-412).

Findings, each stated as a theorem:

* **The whole commission cannot meet without alternates.** A quorum "of the
  commission as a whole consists of a total of 14 members"; there are ten regular
  members, so at least four alternates must attend, and at most four of the
  eighteen may be absent (`quorum_needs_alternates`).
* **A three-member panel must be unanimous.** A panel quorum is three, and an order
  needs "an affirmative vote of three members", so with three present one "no"
  defeats it (`three_member_panel_unanimous`).
* **Thirty days from issue, or from service.** § 10-394(a)(6) runs the owner's 30
  days to request a hearing from the day the notice was *issued*; §§ 10-411(a) and
  10-412(b) run theirs from the day the person was *served*. A notice of corrective
  action mailed and served ten days after issue leaves 20 days
  (`issue_clock_shorter`).
* **Overcrowding by the numbers.** Two adults and a three-year-old need 300 square
  feet, not 350 (`overcrowding_example`); a room under a ceiling below seven feet
  counts for nothing.
* **Cooling never below 80°F.** § 10-363(d)(8)'s "20 degrees Fahrenheit lower than
  the outside temperature or 80 degrees Fahrenheit, whichever is warmer" requires
  80°F up to 100°F outside, and 20 below thereafter (`cooling_target`).
  Air-conditioning is required only "if screens are not provided", and screens
  only where there is no refrigerated air: a unit must have one or the other
  (`screens_or_cooling`).
* **Seven days, not consecutive.** § 10-371(a)(8) counts a vacant building
  unsecured "for more than seven days (which days need not be consecutive) in any
  30-day period": eight scattered days in 30 make it dangerous, eight spread over
  31 do not (`unsecured_window`).
* **"Hearing official".** §§ 10-411(b)(2), (c)(5) and 10-412(c)(2), (d)(4) speak of
  a "hearing official", a term the article does not define; its defined term is
  "hearing officer", and §§ 10-411(c), 10-412(d) assign the hearing to him. Read
  as the hearing officer (`CaseLaw.hearingOfficialIsOfficer`).
* **The no-show rules differ by hearing.** If no interested person appears, a
  § 10-332 hearing-officer proceeding (and so a commission proceeding,
  § 10-344(d)) and a § 10-394 emergency hearing proceed, a § 10-411 appeal is
  dismissed, and a § 10-412 hearing ends in a presumption that the action was
  lawful (`no_show_outcomes`).

Choices, each marked "**A choice:**" where made: a household of one
half-resident needs the first resident's 150 square feet; crawl-space
ventilation is prorated for part of 25 feet; § 10-394(b)(1)'s ninety days limit
the date the notice of hearing states, not the date of a postponed hearing
(`CaseLaw.postponedPastNinety`); after a denial of entry, another person's
consent does not serve (`CaseLaw.consentAfterDenial`); § 10-364(b)'s
"preceding six months" run back from the day asked about
(`CaseLaw.pestSixMonthsAnchor`).

The congregate-living fixture table (§ 10-362(a)) is, on the printed page,
toilets 1 per 8, lavatories 1 per 12, tubs or showers 1 per 8; the text
extraction scrambles only its column heads.

Not modelled: the judgments "safe", "sanitary", "reasonably likely" are Bool
inputs. The oath, the written order's contents and the notice of it
(§§ 10-332(i), (k), (l), 10-394(c)(4)) are procedural. A reading aid, not legal
advice.
-/

namespace TxLaw.Rules.Houston.Ch10BuildingStandards

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections the article rests on: Local Government Code § 214.001
(substandard buildings), § 214.0011 (securing and notice), § 214.002 (emergency
action), § 214.0015 (liens), §§ 54.033–54.035 (the commission), Property Code
§ 92.331 (retaliation, incorporated by § 10-365). -/
def cites : List (Code × String) :=
  [(.LG, "214.001"), (.LG, "214.0011"), (.LG, "214.002"), (.LG, "214.0015"),
   (.LG, "54.033"), (.LG, "54.034"), (.LG, "54.035"), (.PR, "92.331")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["10-317", "10-318", "10-320", "10-321", "10-322", "10-324", "10-332", "10-342", "10-344",
   "10-361", "10-362", "10-363", "10-364", "10-365", "10-366", "10-371", "10-372", "10-373", "10-374",
   "10-375", "10-381", "10-382", "10-391", "10-392", "10-393", "10-394", "10-411", "10-412"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## § 10-317: definitions that carry numbers -/

/-- § 10-317 "Dwelling means a property containing not more than two dwelling
units." -/
def isDwelling (dwellingUnits : Nat) : Bool := dwellingUnits ≤ 2

/-- § 10-317 "Family means an individual; or two or more individuals related by
blood or by marriage; or a group of not more than ten individuals" living together. -/
def isFamily (members : Nat) (allRelated : Bool) : Bool :=
  decide (members = 1) || allRelated || decide (members ≤ 10)

/-- § 10-317 "Record proceeding": a property "with an appraised value exceeding
$250,000.00" and a request for an order or a § 10-394 hearing. Dollars. -/
def isRecordProceeding (appraised : Nat) (orderRequested is10_394 : Bool) : Bool :=
  decide (250_000 < appraised) && (orderRequested || is10_394)

/-- § 10-317 "Overcrowded": "children younger than one year old shall not be
considered residents; children at least one year old but younger than six years
old shall be considered one-half of one resident". Half-residents for one person. -/
def halves (age : Nat) : Nat := if age < 1 then 0 else if age < 6 then 1 else 2

/-- Half-residents in a household. -/
def householdHalves (ages : List Nat) : Nat := (ages.map halves).sum

/-- § 10-317 "Overcrowded" (1): "at least 150 square feet of net floor area for
the first resident and at least 100 square feet of additional net floor area for
each additional resident". In half-residents: 150 for the first whole resident,
50 per further half. **A choice:** a household of only one half-resident needs
the first resident's 150. -/
def requiredArea (h : Nat) : Nat :=
  if h = 0 then 0 else if h ≤ 2 then 150 else 150 + 50 * (h - 2)

/-- Floor area that counts: "floor area in a room with a ceiling height of less
than seven feet shall not be included". Rooms as (square feet, ceiling inches). -/
def netArea (rooms : List (Nat × Nat)) : Nat :=
  ((rooms.filter fun r => 84 ≤ r.2).map Prod.fst).sum

/-- § 10-317 "Overcrowded" (1). -/
def overcrowdedByArea (ages : List Nat) (rooms : List (Nat × Nat)) : Bool :=
  netArea rooms < requiredArea (householdHalves ages)

/-- § 10-317 "Overcrowded" (2), (3), for a unit of two or more rooms: a bedroom
"occupied by one resident" needs 70 square feet; one "occupied by more than one
resident" needs 50 per resident. Square feet and half-residents sleeping there. -/
def bedroomOvercrowded (sqft sleeperHalves : Nat) : Bool :=
  if sleeperHalves ≤ 2 then decide (0 < sleeperHalves) && decide (sqft < 70)
  else decide (2 * sqft < 50 * sleeperHalves)

/-- Two adults and a three-year-old: 2½ residents, 300 square feet, not 350; an
infant adds nothing. -/
theorem overcrowding_example :
    requiredArea (householdHalves [30, 30, 3]) = 300 ∧
    requiredArea (householdHalves [30, 30, 0]) = 250 ∧
    requiredArea (householdHalves [30, 30, 8]) = 350 := by decide

/-- A 400-square-foot apartment whose 200-square-foot loft has a 6½-foot ceiling
is overcrowded for three adults. -/
example : overcrowdedByArea [30, 30, 30] [(200, 96), (200, 78)] = true := by decide

/-- Every additional whole resident adds exactly 100 square feet. -/
theorem area_per_resident (h : Nat) (hh : 2 ≤ h) : requiredArea (h + 2) = requiredArea h + 100 := by
  unfold requiredArea
  have h1 : h + 2 ≠ 0 := by omega
  have h0 : h ≠ 0 := by omega
  by_cases h2 : h ≤ 2
  · have : h = 2 := by omega
    subst this; simp
  · have h3 : ¬ h + 2 ≤ 2 := by omega
    simp [h0, h2, h3]; omega

/-! ## § 10-320: entry -/

/-- How the official may enter, under § 10-320. -/
inductive Entry where
  | vacantNoDenial
  | permission
  | warrant
  /-- (c) the official "reasonably believes that a serious and immediate hazard
  exists" -/
  | emergency
  deriving DecidableEq, Repr

/-- § 10-320(a)–(c): entry is lawful. Vacant property without damage and with no
denial; occupied property with permission, unless (b) "the building standards
official is denied permission to enter", when "entry shall be made only under
authority of a warrant"; or an emergency, "only for such time as is reasonably
necessary". **A choice:** once permission has been denied, another person's
consent does not serve, though (a)(2) lets "an owner, manager, or other person
who reasonably appears to be in control" give it
(`CaseLaw.consentAfterDenial`). -/
def entryLawful (e : Entry) (vacant damages denied permitted warrantIssued hazardBelief
    withinNecessaryTime : Bool) : Bool :=
  match e with
  | .vacantNoDenial => vacant && !damages && !denied
  | .permission => permitted && !denied
  | .warrant => warrantIssued
  | .emergency => hazardBelief && withinNecessaryTime

/-- Once permission to enter is denied, only a warrant or an emergency opens the
property, vacant or occupied: another person's consent does not. -/
theorem denial_needs_warrant (e : Entry) (v d p w h t : Bool)
    (ok : entryLawful e v d true p w h t = true) :
    (e = .warrant ∧ w = true) ∨ (e = .emergency ∧ h = true ∧ t = true) := by
  cases e <;> simp_all [entryLawful]

example : entryLawful .permission false false true true false false false = false ∧
    entryLawful .permission false false false true false false false = true := by decide

/-! ## § 10-322 and § 10-324: leases and penalty -/

/-- § 10-322: "no provision of a lease or other agreement shall be construed to
excuse compliance". -/
def violationDespiteLease (violation _leaseSays : Bool) : Bool := violation

/-- § 10-324: "not less than $200.00 nor more than $2,000.00", each day separate.
In cents, over `days`. -/
def fineRange (days : Nat) : Cents × Cents := (perDay (dollars 200) days, perDay (dollars 2_000) days)

example : fineRange 3 = (600_00, 6_000_00) := rfl

/-- § 10-324: an affirmative defense that compliance "was prevented as a result of
the time for review and appeal" of a certificate of appropriateness under § 33-249. -/
def convictable (violation preventedByCoaReview : Bool) : Bool := violation && !preventedByCoaReview

/-! ## § 10-332: hearings before the hearing officer -/

/-- § 10-332(b): records kept "for at least three years after the records are
created". Years since creation. -/
def mayDiscardRecords (years : Nat) : Bool := 3 ≤ years

/-- § 10-332(d), (f): the proceeding is recorded when the official will request an
order; a record proceeding needs a certified court reporter. -/
inductive Recording where
  | none | anyMeans | certifiedReporter
  deriving DecidableEq, Repr

def recordingRequired (orderRequested recordProceeding : Bool) : Recording :=
  if recordProceeding then .certifiedReporter else if orderRequested then .anyMeans else .none

/-- § 10-332(g), § 10-394(c)(2), §§ 10-411(c)(2), 10-412(d)(2): "may be postponed
once for good cause shown". -/
def mayPostpone (postponementsSoFar : Nat) (goodCause : Bool) : Bool :=
  decide (postponementsSoFar = 0) && goodCause

/-- § 10-332(h)(1)–(6): who may present evidence and cross-examine. -/
inductive Participant where
  | official | ownerOrResident | lienholder | neighbor | attorney | helpful | other
  deriving DecidableEq, Repr

def mayBeHeard (p : Participant) : Bool := p != .other

/-- § 10-332(e): a member of the public may record only after giving name, address
and photo identification, and without disruption. "This subsection is not
applicable to persons recording the proceeding at the request of the hearing
officer." -/
def mayRecord (gaveNameAddress showedPhotoId disruptive : Bool)
    (atOfficerRequest : Bool := false) : Bool :=
  atOfficerRequest || (gaveNameAddress && showedPhotoId && !disruptive)

example : mayRecord false false false true = true ∧ mayRecord false false false = false := by decide

/-- § 10-332(m): a release of the order, without a hearing, on payment of fees and a
certificate of compliance or a satisfactory inspection report. -/
def releaseIssued (feePaid certificate inspectionReport : Bool) : Bool :=
  feePaid && (certificate || inspectionReport)

/-! ## § 10-342: the commission -/

/-- § 10-342(a), (b): "two commission panels, each ... composed of five regular
members", and "eight alternate members". -/
def regularMembers : Nat := 2 * 5
def alternateMembers : Nat := 8

/-- § 10-342(d): "A quorum of the commission as a whole consists of a total of 14
members". -/
def wholeQuorum (regularPresent alternatesPresent : Nat) : Bool := 14 ≤ regularPresent + alternatesPresent

/-- With every regular member present, four alternates are still needed; at most
four of all eighteen may be absent. -/
theorem quorum_needs_alternates :
    wholeQuorum regularMembers 3 = false ∧ wholeQuorum regularMembers 4 = true ∧
    regularMembers + alternateMembers - 14 = 4 := by decide

/-- § 10-342(e): a panel quorum is three; "An affirmative vote of three members ...
is required"; "A tie vote shall be treated as a vote to deny". -/
def panelOrders (present yes : Nat) : Bool := decide (3 ≤ present) && decide (3 ≤ yes)

/-- With three present, the order needs all three. -/
theorem three_member_panel_unanimous : panelOrders 3 3 = true ∧ panelOrders 3 2 = false := by decide

/-- A 2–2 tie with four voting denies relief. -/
example : panelOrders 4 2 = false := by decide

/-- § 10-342(c): two-year terms; even-numbered positions begin "on the first day of
each even-numbered year", odd-numbered ones in odd years. -/
def termBegins (position year : Nat) : Bool := position % 2 == year % 2

/-- In any year, the terms of two or three of a panel's five positions begin. -/
theorem staggered (y : Nat) :
    let n := ((List.range 5).map (· + 1)).filter (termBegins · y) |>.length
    n = 2 ∨ n = 3 := by
  have : y % 2 = 0 ∨ y % 2 = 1 := by omega
  rcases this with h | h <;> simp only [termBegins, h] <;> decide

/-! ## §§ 10-361 to 10-366: minimum standards -/

/-- § 10-361(d): open storage of refuse, building material or an "inoperable" motor
vehicle, boat, refrigerator or stove; an affirmative defense if "licensed by a
proper authority to store the item" that way. -/
def openStorageOffense (storedOpenly licensed : Bool) : Bool := storedOpenly && !licensed

/-- § 10-362(a): congregate-living fixtures: toilets "1 for each 8", lavatories "1
for each 12", tubs or showers "1 for each 8" individuals, read as the least whole
number covering every individual. -/
def fixturesNeeded (perEach individuals : Nat) : Nat := (individuals + perEach - 1) / perEach

def congregateFixturesOk (individuals toilets lavatories baths : Nat) : Bool :=
  decide (fixturesNeeded 8 individuals ≤ toilets) && decide (fixturesNeeded 12 individuals ≤ lavatories) &&
  decide (fixturesNeeded 8 individuals ≤ baths)

/-- Seventeen residents need three toilets, two lavatories, three tubs or showers. -/
example : congregateFixturesOk 17 3 2 3 = true ∧ congregateFixturesOk 17 2 2 3 = false := by decide

/-- § 10-363(c)(3): handrails for "stairways, ramps, balconies, and porches more
than 30 inches above grade". -/
def handrailRequired (inchesAboveGrade : Nat) : Bool := 30 < inchesAboveGrade

/-- § 10-363(c)(7): cross-ventilation "of not less than 1 1/2 square feet for each
25 linear feet of wall", for a crawl space not mechanically ventilated. Square
inches of vent and feet of wall (216 square inches per 25 feet). **A choice:** a
part of 25 feet is prorated. -/
def ventilationOk (ventSqIn wallFeet : Nat) : Bool := 216 * wallFeet ≤ 25 * ventSqIn

/-- 100 feet of crawl-space wall needs six square feet (864 square inches). -/
example : ventilationOk 864 100 = true ∧ ventilationOk 863 100 = false := by decide

/-- § 10-363(d)(4): hot water "at a minimum temperature of 120 degrees". -/
def hotWaterOk (degreesF : Nat) : Bool := 120 ≤ degreesF

/-- § 10-363(d)(7): heat "capable of maintaining a minimum inside temperature of 70
degrees Fahrenheit when it is 20 degrees Fahrenheit outside". -/
def heatingOk (insideAt20F : Nat) : Bool := 70 ≤ insideAt20F

/-- § 10-363(d)(8): cooling to "a maximum inside temperature 20 degrees Fahrenheit
lower than the outside temperature or 80 degrees Fahrenheit, whichever is
warmer". The inside target for an outside temperature. -/
def coolingTarget (outsideF : Nat) : Nat := max (outsideF - 20) 80

theorem cooling_target (o : Nat) :
    (o ≤ 100 → coolingTarget o = 80) ∧ (100 < o → coolingTarget o = o - 20) := by
  constructor <;> intro h <;> simp [coolingTarget] <;> omega

/-- § 10-363(d)(8), (e)(2): refrigerated air required "if screens are not
provided", screens required where the unit is "not cooled with refrigerated air". -/
def screensAndCoolingOk (screens cooling : Bool) : Bool := screens || cooling

theorem screens_or_cooling : screensAndCoolingOk false false = false ∧
    screensAndCoolingOk true false = true ∧ screensAndCoolingOk false true = true := by decide

/-- § 10-363(d)(10): each habitable space has "either two wall-type convenience
outlets or one wall-type convenience outlet and one ceiling-type light fixture
with a wall switch". `wallSwitch`: the ceiling fixture has one. The sentence
closing § 10-363(d): "existing plumbing and electrical equipment ... that at the
time of installation were in compliance with the then-existing Construction Code
are permissible, provided the equipment or facility is in good operating
condition and capable of being used in a safe manner". `existingCompliant`: the
fixture without a switch is such equipment, all of that true. -/
def outletsOk (wallOutlets ceilingLights : Nat) (wallSwitch : Bool)
    (existingCompliant : Bool := false) : Bool :=
  decide (2 ≤ wallOutlets) ||
    (decide (1 ≤ wallOutlets) && decide (1 ≤ ceilingLights) && (wallSwitch || existingCompliant))

/-- A pull-chain ceiling light does not stand in for the second outlet, unless
it is existing equipment that complied when installed. -/
example : outletsOk 1 1 false = false ∧ outletsOk 1 1 true = true ∧ outletsOk 2 0 false = true ∧
    outletsOk 1 1 false true = true ∧ outletsOk 1 0 false true = false := by
  decide

/-- § 10-363(f)(1), (2): window area at least "ten percent of the floor space"
(15% if the only window is a skylight), counting no window obstructed "less than
three feet" away above the ceiling; openable area "at least 40 percent of the
minimum"; (f)(2) "or, where the Construction Code does not require windows,
provide an approved ventilation system", an alternative to the openable area
only: (f)(1)'s window area still applies. Square inches. -/
def windowsOk (floorSqIn windowSqIn openableSqIn : Nat) (skylightOnly : Bool)
    (ccRequiresWindows : Bool := true) (approvedVentilation : Bool := false) : Bool :=
  let pct := if skylightOnly then 15 else 10
  decide (pct * floorSqIn ≤ 100 * windowSqIn) &&
    (decide (40 * pct * floorSqIn ≤ 100 * 100 * openableSqIn) ||
      (!ccRequiresWindows && approvedVentilation))

/-- A 10-by-12-foot bedroom (17,280 square inches) needs 1,728 square inches of
window, 691.2 of it openable. -/
example : windowsOk 17_280 1_728 692 false = true ∧ windowsOk 17_280 1_728 691 false = false := by decide

/-- Fixed glazing serves with approved ventilation where the Construction Code
requires no windows, not where it does. -/
example : windowsOk 17_280 1_728 0 false false true = true ∧
    windowsOk 17_280 1_728 0 false true true = false := by decide

/-- § 10-363(g): the owner's affirmative defenses: (i) new construction in
"reasonable and continuous progress"; (ii) for the utility items, a lawful
disconnection for nonpayment of rent where the tenant did not pay the utility and
the premises otherwise substantially complied; (iii) not discoverable on
reasonable inspection. -/
def ownerDefense (newConstructionProgressing utilityItem lawfulDisconnect tenantDidNotPay
    otherwiseCompliant undiscoverable : Bool) : Bool :=
  newConstructionProgressing ||
  (utilityItem && lawfulDisconnect && tenantDidNotPay && otherwiseCompliant) ||
  undiscoverable

/-- § 10-364(b): the resident keeps a dwelling free of pests if it was treated by a
licensed exterminator "within either (i) two weeks before the date the resident
took occupancy or (ii) the preceding six months if there has been more than one
residential lease during the preceding six months". Days before occupancy of the
treatment; the day of a treatment and the day asked about; leases in the last
six months (§ 1-2: calendar months). **A choice:** "the preceding six months"
are those before the day asked about, as "there has been" suggests; read after
(i), they could be those before the resident took occupancy, which is what
passing that day as `asked` computes (`CaseLaw.pestSixMonthsAnchor`). -/
def residentResponsibleForPests (daysTreatmentBeforeOccupancy : Nat) (treated asked : Day)
    (leasesInSixMonths : Nat) : Bool :=
  decide (daysTreatmentBeforeOccupancy ≤ 14) ||
  (decide (1 < leasesInSixMonths) && decide (minusMonths asked 6 ≤ treated) && decide (treated ≤ asked))

/-- 1 March to 1 September is 184 days and within six months. -/
example : residentResponsibleForPests 100 (date 2026 3 1) (date 2026 9 1) 2 = true ∧
    residentResponsibleForPests 100 (date 2026 3 1) (date 2026 9 2) 2 = false := by decide

/-- § 10-365: retaliation for reporting is unlawful, with the Property Code
subchapter H acts incorporated. -/
def retaliationOffense (reported adverseAction becauseOfReport : Bool) : Bool :=
  reported && adverseAction && becauseOfReport

/-- § 10-366: a criminal citation only after "a written warning affording a
reasonable opportunity to cure"; an administrative citation needs none. -/
def mayCiteCriminally (warned cureTimeElapsed stillViolating : Bool) : Bool :=
  warned && cureTimeElapsed && stillViolating

/-! ## §§ 10-371 to 10-375: dangerous buildings -/

/-- § 10-371(a)(1): walls that "list, lean, or buckle in excess of 1/4 inch of
horizontal measurement for each foot of vertical measurement". Eighths of an
inch of lean over a height in feet. -/
def leaning (leanEighths heightFeet : Nat) : Bool := 2 * heightFeet < leanEighths

/-- § 10-371(a)(2): "33 percent or more damage or deterioration of its supporting
members, or 50 percent or more" of non-supporting members or coverings. -/
def damaged (supportingPct otherPct : Nat) : Bool := decide (33 ≤ supportingPct) || decide (50 ≤ otherPct)

/-- § 10-371(a)(8): a vacant building "unsecured for more than seven days (which
days need not be consecutive) in any 30-day period". The days unsecured, by
number; some 30-day window holds eight or more. -/
def unsecuredTooLong (days : List Nat) : Bool :=
  days.any fun s => 7 < (days.filter fun d => decide (s ≤ d) && decide (d < s + 30)).length

/-- Eight scattered days within 30 make a dangerous building; the same eight
spread over 31 days do not, and seven never do. -/
theorem unsecured_window :
    unsecuredTooLong [0, 4, 8, 12, 16, 20, 24, 29] = true ∧
    unsecuredTooLong [0, 4, 8, 12, 16, 20, 24, 30] = false ∧
    unsecuredTooLong [0, 1, 2, 3, 4, 5, 6] = false := by decide

/-- § 10-371(a): the twelve kinds of dangerous building, each found as an input
except the counted ones. -/
structure Facts where
  leanEighths : Nat
  heightFeet : Nat
  supportingPct : Nat
  otherPct : Nat
  vacant : Bool
  unsecuredDays : List Nat
  overcrowded : Bool
  /-- (3)–(7), (9), (11), (12): weak floor or roof, loose parts, inadequate light
  or sanitation, unsafe wiring or gas, clustered vacant buildings, unenclosed
  pool, unfit for occupancy -/
  otherCondition : Bool
  deriving DecidableEq, Repr

def isDangerous (f : Facts) : Bool :=
  leaning f.leanEighths f.heightFeet || damaged f.supportingPct f.otherPct ||
  (f.vacant && unsecuredTooLong f.unsecuredDays) || f.overcrowded || f.otherCondition

/-- § 10-371(b), (c): it is unlawful "knowingly to allow" a dangerous building, and
to occupy or let property ordered vacated. -/
def dangerousOffense (f : Facts) (knowingly occupiesVacatedProperty : Bool) : Bool :=
  (isDangerous f && knowingly) || occupiesVacatedProperty

/-- A 10-foot wall leaning 2½ inches (20 eighths) is at the limit; 21 eighths over. -/
example : leaning 20 10 = false ∧ leaning 21 10 = true := by decide

/-- § 10-373: each city employee who enforces this Code, the Construction Code or the
Fire Code must report to 3-1-1 a property that "reasonably appears to be a dangerous
building". -/
def mustReportDangerous (enforcementEmployee appearsDangerous : Bool) : Bool :=
  enforcementEmployee && appearsDangerous

/-- § 10-321: a placard may be posted "in another manner reasonably likely to
accomplish the intent of the notice" if the prescribed manner "will present a
danger to any individual". -/
def alternativePostingOk (prescribedDangerous alternativeEffective : Bool) : Bool :=
  prescribedDangerous && alternativeEffective

/-- § 10-374: who hears it. A dwelling goes to the commission unless it cannot sit
in time, then the hearing officer; anything else to the hearing officer. -/
inductive Tribunal where
  | commission | hearingOfficer
  deriving DecidableEq, Repr

def tribunal (dwellingUnits : Nat) (commissionAvailable : Bool) : Tribunal :=
  if isDwelling dwellingUnits && commissionAvailable then .commission else .hearingOfficer

/-- § 10-374(c): no demolition hearing for a landmark or historic-district building
"without first obtaining a certificate of appropriateness". -/
def mayScheduleDemolition (historic certificateObtained : Bool) : Bool := !historic || certificateObtained

/-- § 10-375(a), (b): at least two placards in type "no smaller than 28 points";
(a) occupants vacate within 48 hours; (b) for a serious and immediate hazard,
entry is barred at once. Hours since posting; may a non-exempt person be inside? -/
def mayBeInside (seriousHazard : Bool) (hoursSincePosting : Nat) (cityAgentOrPermittedWorker : Bool) :
    Bool :=
  cityAgentOrPermittedWorker || (!seriousHazard && decide (hoursSincePosting ≤ 48))

def placardsOk (copies points : Nat) : Bool := decide (2 ≤ copies) && decide (28 ≤ points)

example : mayBeInside false 47 false = true ∧ mayBeInside false 49 false = false ∧
    mayBeInside true 0 false = false := by decide

/-- § 10-372: every dangerous building is a nuisance, to be vacated, secured,
repaired, removed, or demolished. -/
def isNuisance (f : Facts) : Bool := isDangerous f

/-! ## §§ 10-381, 10-382: securing -/

/-- § 10-381: the official secures a vacant building that appears dangerous and
can be secured at an expense "reasonably proportionate to the threat". -/
def officialSecures (vacant dangerous proportionate : Bool) : Bool := vacant && dangerous && proportionate

/-- § 10-382: anyone else securing a building needs a permit. -/
def securingPermitNeeded (byOfficial : Bool) : Bool := !byOfficial

/-! ## §§ 10-391 to 10-394: emergencies -/

/-- § 10-392(b): corrective action without notice when the official and the
hearing officer "agree that the condition constitutes a serious and immediate
hazard"; § 10-391: proportionate to the threat. -/
def emergencyActionAuthorized (officialConcludes officerAgrees proportionate : Bool) : Bool :=
  officialConcludes && officerAgrees && proportionate

/-- § 10-394: the deadlines, each in days.
(a) notice of corrective action "before the fifteenth day after the last day" of
the action; (a)(6) the request "received ... within 30 days after the day on which
the building standards official issued" the notice; (b) notice of hearing "No
later than 30 days after" receipt; the hearing "no later than ninety days after"
receipt; (c)(2) "The hearing may be postponed once for good cause shown".
**A choice:** the ninety days limit the date the notice states, and a
postponement may carry the hearing past them
(`CaseLaw.postponedPastNinety`). -/
structure EmergencyClock where
  /-- days after the last corrective action that the notice issued -/
  noticeIssued : Nat
  /-- days after issue that the request was received -/
  requestReceived : Nat
  /-- days after receipt that notice of hearing was given -/
  hearingNotice : Nat
  /-- days after receipt of the hearing date the notice of hearing states -/
  hearing : Nat
  /-- days after receipt of the date set by the one postponement, if any -/
  postponedTo : Option Nat := none
  deriving DecidableEq, Repr

/-- Days after receipt that the hearing is set to be held. -/
def EmergencyClock.heldOn (c : EmergencyClock) : Nat := c.postponedTo.getD c.hearing

def EmergencyClock.ok (c : EmergencyClock) : Bool :=
  decide (c.noticeIssued < 15) && decide (c.requestReceived ≤ 30) && decide (c.hearingNotice ≤ 30) &&
  decide (c.hearing ≤ 90) && decide (c.hearing ≤ c.heldOn)

/-- The longest lawful path from the last corrective action to the date the
notice of hearing states: 14 + 30 + 90 = 134 days. -/
theorem emergency_longest (c : EmergencyClock) (h : c.ok = true) :
    c.noticeIssued + c.requestReceived + c.hearing ≤ 134 := by
  simp [EmergencyClock.ok] at h; omega

/-- A hearing noticed for day 90 and postponed once to day 110 is lawful: 154
days from the last corrective action. -/
example : ({ noticeIssued := 14, requestReceived := 30, hearingNotice := 30, hearing := 90,
              postponedTo := some 110 } : EmergencyClock).ok = true ∧
    ({ noticeIssued := 14, requestReceived := 30, hearingNotice := 30, hearing := 90,
       postponedTo := some 110 } : EmergencyClock).heldOn = 110 := by decide

/-- Days left to the owner to request a hearing, given days between issue (or, in
§§ 10-411, 10-412, service) and the owner's receipt. § 10-394 counts from issue. -/
def daysLeftFromIssue (daysIssueToService : Nat) : Nat := 30 - daysIssueToService

/-- §§ 10-411(a), 10-412(b) count from service. -/
def daysLeftFromService (_daysIssueToService : Nat) : Nat := 30

/-- A notice served ten days after it issued leaves 20 days under § 10-394, 30 under
§§ 10-411, 10-412. -/
theorem issue_clock_shorter : daysLeftFromIssue 10 = 20 ∧ daysLeftFromService 10 = 30 := by decide

/-- § 10-393: a vacate order under this division is posted with a § 10-375(b)
placard. -/
def vacatePlacardOk (copies points : Nat) : Bool := placardsOk copies points

/-! ## §§ 10-411, 10-412: Fire Code hearings -/

/-- § 10-411(a): an appeal "received by the city secretary within thirty days after
the day on which the person ... was served"; otherwise the order "is final". (b)
notice of hearing within 30 days of receipt; hearing within 90. -/
def fireAppealTimely (daysAfterService : Nat) : Bool := daysAfterService ≤ 30

/-- § 10-412(a): notice of the right to a hearing "Before the fifteenth day after"
the permit revocation or summary abatement. -/
def revocationNoticeTimely (daysAfter : Nat) : Bool := daysAfter < 15

/-- What happens if no interested person appears. -/
inductive NoShow where
  | proceed | dismiss | presumedLawful
  deriving DecidableEq, Repr

/-- The article's hearings, by the section that says what a no-show does. -/
inductive Hearing where
  /-- § 10-332, before the hearing officer -/
  | officer
  /-- § 10-344(d), before the commission, "essentially in the same manner" -/
  | commission
  /-- § 10-394, after emergency corrective action -/
  | emergency
  /-- § 10-411, appeal of a fire code official's order -/
  | fireAppeal
  /-- § 10-412, after permit revocation or summary abatement -/
  | fireAction
  deriving DecidableEq, Repr

/-- § 10-332(j), § 10-344(d), § 10-394(c)(3), § 10-411(c)(3), § 10-412(d)(5). -/
def noShow : Hearing → NoShow
  | .officer | .commission | .emergency => .proceed
  | .fireAppeal => .dismiss
  | .fireAction => .presumedLawful

theorem no_show_outcomes :
    noShow .officer = .proceed ∧ noShow .commission = .proceed ∧ noShow .emergency = .proceed ∧
    noShow .fireAppeal = .dismiss ∧ noShow .fireAction = .presumedLawful := by decide

/-- What a §§ 10-411, 10-412 hearing is about. -/
inductive FireMatter where
  | appealedOrder | permitRevocation | summaryAbatement
  deriving DecidableEq, Repr

/-- § 10-411(c)(5): an order found unauthorized is withdrawn; § 10-412(d)(4): a
revoked permit found unauthorized is reissued. For a summary abatement
§ 10-412 provides only the declaration ((d)(3)d). -/
def fireCodeRelief (authorized : Bool) (m : FireMatter) : Option String :=
  if authorized then none
  else match m with
    | .appealedOrder => some "withdraw order"
    | .permitRevocation => some "reissue permit"
    | .summaryAbatement => none

example : fireCodeRelief false .summaryAbatement = none ∧
    fireCodeRelief false .appealedOrder = some "withdraw order" ∧
    fireCodeRelief false .permitRevocation = some "reissue permit" := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def hearingOfficialIsOfficer : OpenQuestion where
  sections := [(.LG, "214.001")]
  question := "Houston Code §§ 10-411, 10-412: is the undefined 'hearing official' the \
    'hearing officer' defined in § 10-317?"
  assumed := "Yes: the same sections assign the hearing to the hearing officer."

def overcrowdingHalfResident : OpenQuestion where
  sections := [(.LG, "214.001")]
  question := "Houston Code § 10-317 'Overcrowded': how much floor area does a unit \
    need whose only resident counts as one-half (a child of one to five)?"
  assumed := "The first resident's 150 square feet (`requiredArea`)."

def postponedPastNinety : OpenQuestion where
  sections := [(.LG, "214.002")]
  question := "Houston Code § 10-394(b)(1), (c)(2): may the one postponement carry the \
    hearing past the ninety days within which the date stated in the notice of hearing must \
    fall?"
  assumed := "Yes: the ninety days limit the stated date (`EmergencyClock.ok`)."

def consentAfterDenial : OpenQuestion where
  sections := [(.LG, "214.001")]
  question := "Houston Code § 10-320(a)(2), (b): after one person in control of a property \
    has denied the building standards official permission to enter, may he enter without a \
    warrant on the permission of another who owns, manages or appears to control it?"
  assumed := "No: (b) leaves only a warrant, or an emergency under (c) (`entryLawful`)."

def pestSixMonthsAnchor : OpenQuestion where
  sections := [(.LG, "214.001")]
  question := "Houston Code § 10-364(b)(ii): are 'the preceding six months' those before the \
    time the resident's responsibility is in question, or those before the date the resident \
    took occupancy?"
  assumed := "Before the time in question (`residentResponsibleForPests`)."

theorem consentAfterDenial_settled : Settled consentAfterDenial := sorry
theorem pestSixMonthsAnchor_settled : Settled pestSixMonthsAnchor := sorry
theorem postponedPastNinety_settled : Settled postponedPastNinety := sorry
theorem hearingOfficialIsOfficer_settled : Settled hearingOfficialIsOfficer := sorry
theorem overcrowdingHalfResident_settled : Settled overcrowdingHalfResident := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch10BuildingStandards
