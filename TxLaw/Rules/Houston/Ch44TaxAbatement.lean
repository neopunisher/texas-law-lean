import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 44, Article IV: tax abatement

Written from the printed code (Supplement No. 92; Article IV as readopted by
Ord. No. 2024-624), in three passes:

1. **Types** – a project (kind, place, value added, jobs), money in cents
   (`Cents`), years and days, calendar days (`Day`).
2. **The text, clause by clause** – the program requirements of § 44-120(c)
   (hiring, training, affordable units, the enhanced abatement), the
   definitions that carry numbers (§ 44-121: full-time equivalent, permanent
   employee, deteriorated/demolished property), reinvestment zones and their
   notice and term (§ 44-122), the application (§ 44-123), variances
   (§ 44-125), hearing and notice periods (§ 44-126), the economic development
   abatement (§§ 44-127, 44-128), brownfields (§§ 44-129, 44-130), LEED
   (§ 44-131), green stormwater infrastructure (§ 44-132),
   deteriorated/demolished property (§§ 44-133, 44-134), default and recapture
   (§ 44-135), inspections (§ 44-136), assignment (§ 44-137) and the sunset
   (§ 44-138).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The guidelines have expired.** § 44-138: they "will expire at 12:00 a.m.
  on August 28th, 2026"; on 11 December 2026 they are past that, unless
  readopted after Supplement No. 92 (`guidelines_expired`). Agreements made
  before keep their force.
* **Three broken cross-references.** §§ 44-127(e)(5) and 44-133(d)(12) exclude
  "Property receiving a historic site exemption as provided in section 44-29";
  the "historic site" exemption is § 44-5 (§ 44-29 is the significant historic
  structure exemption). Either the name or the number is wrong: § 44-29(g)
  itself bars structures under a "tax abatement agreement", which suggests the
  number may be meant and the name is loose; § 44-5 has no such bar. § 44-134(7) allows amendment "pursuant to section
  44-134(d)", which does not exist; the remedy is § 44-135(d). § 44-135(a)(5)
  speaks of "an inspection under section 44-135"; inspections are § 44-136(b)
  (`abatement_cross_references_broken`).
* **The economic qualifications overlap.** § 44-127(g) yields to (h)–(k). (h)
  applies in an enterprise zone where the city has created no reinvestment
  zone, or to a qualified business; such a project can also sit in a complete
  community and a qualifying census tract, and (h)–(k) do not say which
  governs. Read as "every
  applicable test must be met", a project meeting (i) and (j) can still fail
  (h)'s requirement that the jobs go to zone residents; read as "any one", it
  passes (`special_tests_overlap`).
* **§ 44-133(b)(5) can swallow the redevelopment abatement.** A
  deteriorated/demolished property facility must "not [be] a facility eligible
  for economic development abatement pursuant to section 44-127", and § 44-127(a)
  lists "residential facility", which every "deteriorated/demolished property
  redevelopment" (homes of four or fewer units) is. If "eligible" means only
  the authorized-facility list, no redevelopment ever qualifies under § 44-133
  (`redevelopment_excluded_by_type`); if it means meeting all of § 44-127, a
  project below the value test that applies to it ($1,000,000 under (g),
  $500,000 in a complete community or qualifying tract under (i), (j)) does
  (`redevelopment_ok_if_eligible_means_qualifies`).
* **The green stormwater cap: per year or in all?** § 44-132(b) abates 100
  percent of the increase but "the amount of abatement shall not exceed the
  total green stormwater infrastructure cost". Per year, ten years of a
  $50,000 increase on $35,000 of infrastructure abate $350,000; in all, $35,000
  (`stormwater_cap_two_readings`). § 44-132(e)(2) puts the same cap on "the
  estimated value to be abated", which suggests a cap on abated value, not on tax
  forgone; the tax-dollar reading is a third one, not modelled.
* **"Affidavit required by item (9)".** § 44-130(10) speaks of the affidavit of
  item (9), which is a written statement, not an affidavit; it would be read as
  the item (9) statement.

Checked and found consistent: the brownfield scale adds to two and a half years
of value (`brownfield_scale_sum`); every abatement term stays within the ten-year
ceiling of §§ 44-125 and 44-127(f) (`terms_within_ten`); the LEED scale rises with
the level (`leed_scale_monotone`).

Choices, each marked "**A choice:**" where made: "not later than the seventh
day before" counts the hearing day as day 0; a zone is still active on the
fifth anniversary of its designation; on the full-qualification reading of
§ 44-133(b)(5), a project under two special tests must meet both; percentages of
money round down to the cent.

Not modelled: the policy statements of § 44-120(a), (b); the cost/benefit
analysis (§ 44-124); the reinvestment zone criteria of § 44-122(d) (inputs);
the contents of the application beyond what decides eligibility. A reading
aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch44TaxAbatement

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 44-129(b)(3) requires "a voluntary cleanup agreement under Section 361.606
of the Texas Health & Safety Code"; § 44-129(e) runs from the certificate of
completion "under Section 361.609"; § 44-129(a) administers the program under
Tax Code Chapter 312 (§ 312.204 is the abatement agreement section; § 312.203,
the expiry of a reinvestment zone, is the state rule beside § 44-122(f), and
Government Code § 311.014, which Tax Code § 1.03 applies to it, says how the
five years are counted). -/
def cites : List (Code × String) :=
  [(.HS, "361.606"), (.HS, "361.609"), (.TX, "312.203"), (.TX, "312.204"), (.GV, "311.014")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["44-120", "44-121", "44-122", "44-123", "44-125", "44-126", "44-127", "44-128", "44-129",
   "44-130", "44-131", "44-132", "44-133", "44-134", "44-135", "44-136", "44-137", "44-138"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Program requirements and definitions (§§ 44-120, 44-121) -/

/-- § 44-120(c)(4): the evidence every applicant must give: b. "a minimum of ten
hours of OSHA-approved safety training" for construction workers; c. a safety
representative with "a minimum of 30 hours"; d. good faith toward "a minimum of
25 percent" of the labor force from census tracts below the city's average
income; e. a separate 25 percent from the project's own or an adjacent tract,
"for a tax abatement agreement described in subsection (c)(8) ... where the
project is located in, or adjacent to, a census tract described in subsection
(c)(4)d"; f. toward 30 percent from apprenticeship programs. Percents as whole
numbers. -/
structure Commitments where
  workerTrainingHours : Nat
  supervisorTrainingHours : Nat
  lowIncomeTractHirePct : Nat
  apprenticePct : Nat
  reentryPosting : Bool
  /-- e. hired from the project's census tract or an adjacent one -/
  sameOrAdjacentTractHirePct : Nat
  /-- e. the agreement is one "described in subsection (c)(8)" -/
  enhancedAbatement : Bool
  /-- e. the project is in, or adjacent to, a tract described in (c)(4)d -/
  inOrAdjacentLowIncomeTract : Bool
  deriving DecidableEq, Repr

def commitmentsOk (c : Commitments) : Bool :=
  c.reentryPosting && decide (10 ≤ c.workerTrainingHours ∧ 30 ≤ c.supervisorTrainingHours ∧
    25 ≤ c.lowIncomeTractHirePct ∧ 30 ≤ c.apprenticePct) &&
  (!(c.enhancedAbatement && c.inOrAdjacentLowIncomeTract) ||
    decide (25 ≤ c.sameOrAdjacentTractHirePct))

/-- § 44-120(c)(3): "Applications for tax abatement must include one or more of
the items listed in Table 44-1." The number of the table's items included. -/
def table441Ok (listedItems : Nat) : Bool := 1 ≤ listedItems

/-- § 44-120(c)(7): a residential project must commit "20% or more of the project
residential units for residents with income levels between 30% and 120% of area
median income". -/
def affordableOk (units reserved : Nat) : Bool := 5 * reserved ≥ units

/-- § 44-120(c)(8): "An enhanced abatement for no more than ten years and up to
90%", among others for "Transit-oriented development within 1,500 feet of
transportation corridors". -/
def enhancedOk (years pct : Nat) : Bool := years ≤ 10 && pct ≤ 90

def todDistanceOk (feet : Nat) : Bool := feet ≤ 1_500

/-- § 44-121 "Full-time equivalent means a job that is equivalent to 1,750 hours
of work annually". Jobs from hours, rounded down. -/
def fte (hours : Nat) : Nat := hours / 1_750

/-- § 44-121 "Permanent employee ... works a minimum of 35 hours in a seven-day
period, and reports to work in the reinvestment zone, excluding any contract
employee, seasonal employee or part-time employee". -/
def permanent (weeklyHours : Nat) (contractOrSeasonalOrPartTime reportsInZone : Bool) : Bool :=
  35 ≤ weeklyHours && !contractOrSeasonalOrPartTime && reportsInZone

/-- § 44-121 "Deteriorated/demolished property": in a zone under § 44-122(d)(1),
(2) or (3); "improvements subject to an order" (a demolition order under chapter
10, article IX) "were declared dangerous or were demolished not more than one
year before" the complete application, under a city demolition permit; and a
building permit applied for "no later than one year after". § 1-2: "year" means
a calendar year (`minusYears`, `plusYears`), so 366 days across a 29 February
is one year. -/
def deterioratedProperty (zoneItem123 subjectToOrder : Bool)
    (dangerousOrDemolished filed permitApplied : Day) (demolitionPermit : Bool) : Bool :=
  zoneItem123 && subjectToOrder && demolitionPermit &&
  decide (minusYears filed 1 ≤ dangerousOrDemolished ∧ dangerousOrDemolished ≤ filed ∧
    permitApplied ≤ plusYears filed 1)

/-! ## 2. Zones, applications, variances, hearings (§§ 44-122 to 44-126) -/

/-- § 44-122(c): notice of the zone hearing "not later than the seventh day
before the date of the hearing". § 44-126(a), (c): the same for the agreement
hearing and the notice to each eligible jurisdiction. § 44-126(d): the meeting
notice "at least 30 days before". **A choice:** the hearing day is day 0. -/
def sevenDayNotice (daysBefore : Nat) : Bool := 7 ≤ daysBefore

def meetingNoticeOk (daysBefore : Nat) : Bool := 30 ≤ daysBefore

/-- § 44-122(f): a zone "shall expire five years after the date of its
designation and may be renewed for periods not to exceed five years". Is the
zone active on day `d`? `renewalExpires` is the day the latest renewal expires.
**A choice:** the anniversary is the last day of the five years, and a renewal's
`renewalExpires` its last day, so the zone is active on both, as Government Code
§ 311.014 counts the same words of Tax Code § 312.203 (a period of months "ends
on the same numerical day"; "the last day is included") (`zoneAnniversary`). Tax
Code § 312.203 excepts a zone that is a state
enterprise zone, designated for as long as the enterprise zone; § 44-122(f) has
no such exception, and it is not modelled here. -/
def zoneActive (designated : Day) (renewalExpires : Option Day) (d : Day) : Bool :=
  decide (designated ≤ d) &&
  (decide (d ≤ plusYears designated 5) || renewalExpires.any fun e => decide (d ≤ e))

/-- § 44-123(i): no agreement "if ... the request for the abatement was filed
after the commencement of construction", and an applicant is ineligible if a
decision to proceed "has been formally announced on or before" the application. -/
def applicationTimely (filedDay constructionDay announcedDay : Nat) : Bool :=
  filedDay ≤ constructionDay && filedDay < announcedDay

/-- § 44-123(k): one fee for several kinds, "in the amount stated for the type
of tax abatement with the highest application fee". -/
def applicationFee : List Cents → Cents
  | [] => 0
  | f :: fs => max f (applicationFee fs)

/-- § 44-125: a variance needs "a three-fourths vote of the city council members
present", and "the total duration of an abatement shall in no instance exceed
ten years". -/
def varianceCarries (yes present : Nat) : Bool := 3 * present ≤ 4 * yes

def maxTermYears : Nat := 10

/-! ## 3. Economic development abatement (§§ 44-127, 44-128) -/

/-- § 44-127(a): authorized facilities. -/
inductive Facility where
  | manufacturing | mixedUse | regionalDistribution | regionalService | regionalEntertainment
  | research | researchAndDevelopment | residential | retail | otherBasic
  deriving DecidableEq, Repr

/-- A project, for § 44-127(g)–(k). Money in cents. -/
structure Project where
  valueAdded : Cents
  permanentJobs : Nat
  /-- jobs held by zone residents or the economically disadvantaged (h)(2) -/
  zoneResidentJobs : Nat
  abatementTotal : Cents
  deterioratedRedevelopment : Bool
  inEnterpriseZone : Bool
  inCompleteCommunity : Bool
  inQualifyingTract : Bool
  researchAndDevelopment : Bool
  /-- the judgments of (g)(1), (2) and (h)(3), (4) -/
  benefitAndNecessity : Bool
  /-- (h)(i) the city has created a reinvestment zone -/
  cityCreatedReinvestmentZone : Bool
  /-- (h)(ii) meets the Texas Enterprise Zone Act's criteria for a qualified business -/
  qualifiedBusiness : Bool
  deriving DecidableEq, Repr

/-- § 44-127(g): (3) value added "$1,000,000 for deteriorated/demolished property
redevelopment or $5,000,000 for other development"; (4) "at least 25 people" or
"a maximum investment of $500,000.00 per job". -/
def generalTest (p : Project) : Bool :=
  p.benefitAndNecessity &&
  decide ((if p.deterioratedRedevelopment then dollars 1_000_000 else dollars 5_000_000) ≤ p.valueAdded) &&
  (decide (25 ≤ p.permanentJobs) || decide (p.abatementTotal ≤ dollars 500_000 * p.permanentJobs))

/-- § 44-127(h) applies to property that "(i) is located in an area designated as
an enterprise zone and the city has not created a reinvestment zone or (ii) is
an authorized facility that meets the criteria established for a qualified
business pursuant to the Texas Enterprise Zone Act". -/
def enterpriseApplies (p : Project) : Bool :=
  (p.inEnterpriseZone && !p.cityCreatedReinvestmentZone) || p.qualifiedBusiness

/-- § 44-127(h): $500,000 value and five permanent jobs for enterprise zone
residents or the economically disadvantaged. -/
def enterpriseTest (p : Project) : Bool :=
  p.benefitAndNecessity && decide (dollars 500_000 ≤ p.valueAdded ∧ 5 ≤ p.zoneResidentJobs)

/-- § 44-127(i), (j): complete community or qualifying tract: $500,000
(redevelopment) or $1,000,000, and five permanent jobs. -/
def communityTest (p : Project) : Bool :=
  decide ((if p.deterioratedRedevelopment then dollars 500_000 else dollars 1_000_000) ≤ p.valueAdded ∧
    5 ≤ p.permanentJobs)

/-- § 44-127(k): research and development: $1,000,000 and five jobs. -/
def rdTest (p : Project) : Bool := decide (dollars 1_000_000 ≤ p.valueAdded ∧ 5 ≤ p.permanentJobs)

/-- The special tests that apply to a project. -/
def specialTests (p : Project) : List Bool :=
  (if enterpriseApplies p then [enterpriseTest p] else []) ++
  (if p.inCompleteCommunity then [communityTest p] else []) ++
  (if p.inQualifyingTract then [communityTest p] else []) ++
  (if p.researchAndDevelopment then [rdTest p] else [])

/-- Reading 1: "Except as provided in subsections (h), (i), (j). and (k)", every
applicable special test must be met; with none, the general test. -/
def qualifiesAll (p : Project) : Bool :=
  match specialTests p with
  | [] => generalTest p
  | ts => ts.all id

/-- Reading 2: any one applicable special test is enough. -/
def qualifiesAny (p : Project) : Bool :=
  match specialTests p with
  | [] => generalTest p
  | ts => ts.any id

/-- § 44-127(e): (1)–(4) land, supplies, tools, vehicles, vessels and aircraft;
(5) "a historic site exemption"; (6) "Deferred maintenance investments"; (7)
electrical generation or transmission improvements "not wholly consumed by a new
facility or expansion"; (8), (9) improvements "not integral to the operation of
the facility"; (10) "Property owned or used by the State of Texas or its
political subdivisions or by an organization owned, operated or directed by" one;
(11), and § 44-128(10), property "owned or leased at any time during the term
... by a member of city council or by a member of the city planning
commission". -/
def ineligibleProperty (land suppliesToolsVehicles councilOrPlanningOwned historicSiteExemption
    deferredMaintenance electricityNotWhollyConsumed notIntegral stateOwnedOrUsed : Bool) : Bool :=
  land || suppliesToolsVehicles || councilOrPlanningOwned || historicSiteExemption ||
  deferredMaintenance || electricityNotWhollyConsumed || notIntegral || stateOwnedOrUsed

/-- § 44-127(f), (k): the term is at most ten years (five for research and
development, at 100 percent). § 44-127(f): for a modernization replacing a
facility, the abated value is "the value of the new unit less the value of the
old unit(s)". -/
def termOk (years : Nat) (rd : Bool) : Bool := if rd then years ≤ 5 else years ≤ 10

def modernizationBase (newUnit oldUnits : Cents) : Cents := newUnit - oldUnits

/-- § 44-127(l): taxable each year: ineligible property, the base year value, and
the part of the new value not abated. Cents, percent abated. -/
def taxableValue (ineligible baseYear newValue : Cents) (pctAbated : Nat) : Cents :=
  ineligible + baseYear + (newValue - newValue * pctAbated / 100)

/-- § 44-128(9): contract and part-time employees may count on a full-time
equivalent basis only if the recipient "maintains a minimum of 25 permanent
employees". -/
def jobsCounted (permanentEmployees otherHours : Nat) : Nat :=
  permanentEmployees + (if 25 ≤ permanentEmployees then fte otherHours else 0)

/-- § 44-128(7), (11)–(13): the employee affidavit by February 1 (as of December
1), the compliance affidavit or statement by January 1; missing the January 1
filing is "automatic default ... for which no notice of default or opportunity to
cure shall be required". Days of the year, January 1 = 1. -/
def automaticDefault (complianceFiledDay : Option Nat) : Bool :=
  match complianceFiledDay with
  | some d => 1 < d
  | none => true

/-! ## 4. Brownfields, LEED, green stormwater, deteriorated property -/

/-- § 44-129(e): "Year 1 100%, 2 75%, 3 50%, 4 25%", none in a year when the use
changes in a way council finds riskier. -/
def brownfieldPct (year : Nat) (riskierUse : Bool) : Nat :=
  if riskierUse then 0 else
  match year with
  | 1 => 100 | 2 => 75 | 3 => 50 | 4 => 25 | _ => 0

/-- § 44-129(b): in a zone, not financed by tax increment bonds, under a
voluntary cleanup agreement. -/
def brownfieldFacility (inZone tifFinanced cleanupAgreement : Bool) : Bool :=
  inZone && !tifFinanced && cleanupAgreement

/-- § 44-131(b): "Silver 5%, Gold 10%, Platinum 15%" of the increase over base
year value; (a)(3) total project cost "at least $3,000,000". -/
inductive Leed where
  | silver | gold | platinum
  deriving DecidableEq, Repr

def leedPct : Leed → Nat
  | .silver => 5 | .gold => 10 | .platinum => 15

def leedEligible (newCommercial registered notStarted : Bool) (projectCost : Cents) : Bool :=
  newCommercial && registered && notStarted && decide (dollars 3_000_000 ≤ projectCost)

/-- The facts § 44-132(a), (c) and (d) turn on. -/
structure StormwaterProject where
  /-- (a)(1) "an authorized facility as described in section 44-127(a) ... or a brownfield facility" -/
  authorizedOrBrownfield : Bool
  /-- (a)(2) construction had not commenced before the application -/
  notStarted : Bool
  /-- (a)(3) reasonably expected total project cost -/
  projectCost : Cents
  /-- (a)(3) total green stormwater infrastructure cost -/
  gsiCost : Cents
  /-- (c) includes at least one type meeting (c)(i) or (ii) -/
  qualifyingType : Bool
  /-- (d)(1)(i) expected to mitigate flooding, reduce heat and so on -/
  expectedEnvironmentalBenefit : Bool
  /-- (d)(1)(ii) "designed in accordance with the design manual" and its criteria -/
  designedPerManual : Bool
  /-- (d)(2) "an economic benefit to the city" -/
  economicBenefit : Bool
  /-- (d)(3) "reasonably expected to increase the value" within the zone -/
  valueIncreaseExpected : Bool
  deriving DecidableEq, Repr

/-- § 44-132: eligible under (a) (cost "at least $735,000, with a minimum total
green stormwater infrastructure cost of $35,000"), and "To be eligible for
abatement" it "must include" a type under (c) and meet (d)(1)–(3). -/
def stormwaterEligible (s : StormwaterProject) : Bool :=
  s.authorizedOrBrownfield && s.notStarted &&
  decide (dollars 735_000 ≤ s.projectCost ∧ dollars 35_000 ≤ s.gsiCost) &&
  s.qualifyingType && s.expectedEnvironmentalBenefit && s.designedPerManual &&
  s.economicBenefit && s.valueIncreaseExpected

/-- § 44-132(b), reading 1: the cap applies to each year's abatement. Total over
`years` years of a yearly increase. -/
def stormwaterPerYear (increase gsiCost : Cents) (years : Nat) : Cents := years * min increase gsiCost

/-- Reading 2: the cap applies to the whole abatement. -/
def stormwaterInAll (increase gsiCost : Cents) (years : Nat) : Cents := min (years * increase) gsiCost

/-- § 44-133(e): "the amount of abatement shall not exceed 90% for properties
located in a target area and shall not exceed 50% for properties not located in
a target area", absent extraordinary conditions. -/
def deterioratedMaxPct (targetArea : Bool) : Nat := if targetArea then 90 else 50

/-- § 44-133(f)(2): the value must rise by "the lesser of $1,000,000.00 or 1.5 ×
the value of the demolished improvements". -/
def deterioratedValueTest (increase demolishedValue : Cents) : Bool :=
  min (dollars 1_000_000) (3 * demolishedValue / 2) ≤ increase

/-- § 44-133(b)(5), reading 1: "eligible for economic development abatement"
means an authorized facility type under § 44-127(a). A redevelopment is a
residential facility. -/
def excludedByType (isRedevelopment : Bool) : Bool := isRedevelopment

/-- Reading 2: it means meeting § 44-127 in full: (g), or "as provided in
subsections (h), (i), (j). and (k)" the special test, under which a
redevelopment in a complete community or qualifying tract needs $500,000, not
$1,000,000. **A choice:** where two special tests apply, all must be met
(`qualifiesAll`; `overlappingTests`). -/
def excludedIfQualifies (p : Project) : Bool := qualifiesAll p

/-! ## 5. Default, inspection, assignment, sunset -/

/-- § 44-135(b), (c): a curable default must be cured "within 30 days after the
date of the notice"; job creation and investment failures are "incurable".
§ 44-128(13), § 44-130(10): failure to file the January 1 affidavit or statement
is "automatic default ... for which no notice of default or opportunity to cure
shall be required" (`missedFiling`, see `automaticDefault`). -/
def remediesAvailable (incurable : Bool) (daysSinceNotice : Nat) (cured : Bool)
    (missedFiling : Bool := false) : Bool :=
  missedFiling || (30 < daysSinceNotice && (incurable || !cured))

/-- § 44-135(d)(2): recaptured taxes are due "within 30 days after the city's
written demand"; late taxes "bear interest at the rate of 12% annually". Simple
interest, cents, days late. -/
def recaptureInterest (taxes : Cents) (daysLate : Nat) : Cents := taxes * 12 * daysLate / (100 * 365)

/-- § 44-136(b): inspections "only after the giving of 24 hours' notice". Hours. -/
def inspectionOk (hoursNotice : Nat) : Bool := 24 ≤ hoursNotice

/-- § 44-137: assignment needs the director's consent; "No assignment shall be
approved if either the assignor or the assignee is indebted to the city"; for an
affiliate, the assignor must be in compliance; "Any assignment shall provide that
the assignee shall irrevocably and unconditionally assume all the duties and
obligations of the assignor"; and it "shall be to an entity that contemplates the
same improvements or repairs ..., except to the extent such improvements or
repairs have been completed". -/
def assignmentOk (consent assignorOwes assigneeOwes affiliate assignorCompliant assumesAllDuties
    contemplatesRemainingImprovements : Bool) : Bool :=
  consent && !assignorOwes && !assigneeOwes && (!affiliate || assignorCompliant) &&
  assumesAllDuties && contemplatesRemainingImprovements

/-- § 44-138: the guidelines "will expire at 12:00 a.m. on August 28th, 2026". -/
def sunset : Day := date 2026 8 28

def guidelinesInForce (d : Day) : Bool := decide (d < sunset)

/-- The cross-references of Article IV that miss: (citing place, cited, intended). -/
def abatementRefs : List (String × String × String) :=
  [ ("44-127(e)(5) historic site exemption", "44-29", "44-5"),
    ("44-133(d)(12) historic site exemption", "44-29", "44-5"),
    ("44-134(7) amendment in lieu of termination", "44-134(d)", "44-135(d)"),
    ("44-135(a)(5) inspection", "44-135", "44-136(b)") ]

/-! ## 6. Statements and proofs -/

/-- On 11 December 2026 the guidelines are past their sunset; on 27 August 2026
they were in force. -/
theorem guidelines_expired :
    guidelinesInForce (date 2026 12 11) = false ∧ guidelinesInForce (date 2026 8 27) = true := by
  decide

/-- Each listed reference names a section other than the intended one. -/
theorem abatement_cross_references_broken :
    abatementRefs.all (fun r => r.2.1 != r.2.2) = true := by decide

/-- A project in a complete community and a qualifying tract, also in an
enterprise zone with no city reinvestment zone, with $1,200,000 of value and six jobs, none held by zone
residents: it fails if every test must be met, passes if any may be. -/
theorem special_tests_overlap :
    let p : Project := ⟨(dollars 1_200_000), 6, 0, (dollars 3_000_000), false, true, true, true, false, true, false, false⟩
    qualifiesAll p = false ∧ qualifiesAny p = true := by decide

/-- With no special location, a $4,000,000 project fails the general test; $5,000,000 with 25 jobs passes. -/
example : qualifiesAll ⟨(dollars 4_000_000), 30, 0, 0, false, false, false, false, false, true, false, false⟩ = false ∧
    qualifiesAll ⟨(dollars 5_000_000), 25, 0, 0, false, false, false, false, false, true, false, false⟩ = true := by
  decide

/-- (h) does not reach a project in an enterprise zone where the city has created
a reinvestment zone, unless it is a qualified business; a qualified business
reaches it outside any enterprise zone. -/
example :
    qualifiesAny ⟨(dollars 600_000), 5, 5, 0, false, true, false, false, false, true, true, false⟩ = false ∧
    qualifiesAll ⟨(dollars 600_000), 5, 5, 0, false, true, false, false, false, true, false, false⟩ = true ∧
    qualifiesAll ⟨(dollars 600_000), 5, 5, 0, false, false, false, false, false, true, false, true⟩ = true := by
  decide

/-- The $500,000-per-job alternative: $5,000,000 abated over 10 jobs qualifies. -/
example : generalTest ⟨(dollars 6_000_000), 10, 0, (dollars 5_000_000), false, false, false, false, false, true, false, false⟩ = true ∧
    generalTest ⟨(dollars 6_000_000), 10, 0, (dollars 5_000_001), false, false, false, false, false, true, false, false⟩ = false := by
  decide

/-- The two readings agree when at most one special test applies. -/
theorem readings_agree_single (p : Project) (h : (specialTests p).length ≤ 1) :
    qualifiesAll p = qualifiesAny p := by
  unfold qualifiesAll qualifiesAny
  match hs : specialTests p with
  | [] => rfl
  | [b] => cases b <;> rfl
  | _ :: _ :: _ => rw [hs] at h; simp at h

/-- On the type reading, every redevelopment is excluded from § 44-133. -/
theorem redevelopment_excluded_by_type : excludedByType true = true := rfl

/-- On the full-qualification reading, a $600,000 redevelopment in no special
location is not eligible under § 44-127 ((g) needs $1,000,000), so § 44-133 is
open to it. -/
theorem redevelopment_ok_if_eligible_means_qualifies :
    excludedIfQualifies ⟨(dollars 600_000), 0, 0, (dollars 100_000), true, false, false, false, false, true, false, false⟩ = false := by
  decide

/-- The same redevelopment with five jobs in a complete community meets (i), so
on that reading it is eligible under § 44-127 and excluded from § 44-133. -/
example : excludedIfQualifies
    ⟨(dollars 600_000), 5, 0, (dollars 100_000), true, false, true, false, false, true, false, false⟩ = true := by
  decide

/-- Ten years of a $50,000 yearly increase on $35,000 of green infrastructure:
$350,000 abated per year capped, $35,000 capped in all. -/
theorem stormwater_cap_two_readings :
    stormwaterPerYear (dollars 50_000) (dollars 35_000) 10 = dollars 350_000 ∧
    stormwaterInAll (dollars 50_000) (dollars 35_000) 10 = dollars 35_000 := by
  decide

/-- The in-all reading never abates more than the per-year one. -/
theorem in_all_le_per_year (i g : Cents) (y : Nat) (hy : 1 ≤ y) :
    stormwaterInAll i g y ≤ stormwaterPerYear i g y := by
  unfold stormwaterInAll stormwaterPerYear
  rcases Nat.le_total i g with h | h
  · rw [Nat.min_eq_left h]
    exact Nat.min_le_left _ _
  · rw [Nat.min_eq_right h]
    calc min (y * i) g ≤ g := Nat.min_le_right _ _
      _ = 1 * g := (Nat.one_mul g).symm
      _ ≤ y * g := Nat.mul_le_mul_right g hy

/-- The brownfield scale adds to 250 percent: two and a half years of value. -/
theorem brownfield_scale_sum : ([1, 2, 3, 4, 5].map fun y => brownfieldPct y false).sum = 250 := by
  decide

/-- The LEED scale rises with the level. -/
theorem leed_scale_monotone : leedPct .silver < leedPct .gold ∧ leedPct .gold < leedPct .platinum := by
  decide

/-- The longest terms the article allows are within the ten-year ceiling. -/
theorem terms_within_ten :
    termOk 10 false = true ∧ termOk 11 false = false ∧ termOk 6 true = false ∧
    enhancedOk 10 90 = true ∧ enhancedOk 11 90 = false := by decide

/-- A $2,999,999 LEED project is too small. -/
example : leedEligible true true true (dollars 2_999_999) = false ∧
    leedEligible true true true (dollars 3_000_000) = true := by
  decide

/-- Green infrastructure of $34,999 is too little; with no economic benefit to
the city the facility is not eligible. -/
example :
    let s : StormwaterProject := ⟨true, true, dollars 735_000, dollars 35_000, true, true, true, true, true⟩
    stormwaterEligible s = true ∧ stormwaterEligible { s with gsiCost := dollars 34_999 } = false ∧
    stormwaterEligible { s with economicBenefit := false } = false ∧
    stormwaterEligible { s with qualifyingType := false } = false := by decide

/-- Demolished improvements worth $400,000: the new value must rise $600,000;
worth $2,000,000: $1,000,000. -/
example : deterioratedValueTest (dollars 600_000) (dollars 400_000) = true ∧
    deterioratedValueTest (dollars 599_999) (dollars 400_000) = false ∧
    deterioratedValueTest (dollars 1_000_000) (dollars 2_000_000) = true := by decide

/-- Outside a target area, at most 50 percent. -/
example : deterioratedMaxPct false = 50 ∧ deterioratedMaxPct true = 90 := by decide

/-- 24 permanent employees: contract hours do not count; 25: they do. -/
example : jobsCounted 24 17_500 = 24 ∧ jobsCounted 25 17_500 = 35 := by decide

/-- A compliance affidavit filed on January 2 is an automatic default. -/
example : automaticDefault (some 1) = false ∧ automaticDefault (some 2) = true ∧
    automaticDefault none = true := by decide

/-- A cured default ends the matter; an incurable one does not, after 30 days. -/
example : remediesAvailable false 31 true = false ∧ remediesAvailable true 31 true = true ∧
    remediesAvailable true 30 false = false := by decide

/-- A missed January 1 filing needs no notice and no time to cure. -/
example : remediesAvailable false 0 false (automaticDefault none) = true := by decide

/-- $100,000 of recaptured taxes paid a year late: $12,000 interest. -/
example : recaptureInterest (dollars 100_000) 365 = dollars 12_000 := by decide

/-- 20 percent of 100 units is 20; 19 reserved is not enough. -/
example : affordableOk 100 20 = true ∧ affordableOk 100 19 = false := by decide

/-- Twelve of sixteen present carry a variance; eleven do not. -/
example : varianceCarries 12 16 = true ∧ varianceCarries 11 16 = false := by decide

/-- A zone designated 15 December 2020 runs through the fifth anniversary unless
renewed. -/
example : zoneActive (date 2020 12 15) none (date 2025 1 10) = true ∧
    zoneActive (date 2020 12 15) none (date 2025 12 15) = true ∧
    zoneActive (date 2020 12 15) none (date 2025 12 16) = false ∧
    zoneActive (date 2020 12 15) (some (date 2030 12 15)) (date 2027 6 1) = true := by decide

/-- Notice six days before the hearing is late; seven is on time. -/
example : sevenDayNotice 6 = false ∧ sevenDayNotice 7 = true ∧ meetingNoticeOk 29 = false := by decide

/-- Fees of $1,000, $2,500 and $1,500 for three kinds: one fee of $2,500. -/
example : applicationFee [dollars 1_000, dollars 2_500, dollars 1_500] = dollars 2_500 := by decide

/-- Applying after construction began, or after the announcement, is too late. -/
example : applicationTimely 10 5 20 = false ∧ applicationTimely 10 15 10 = false ∧
    applicationTimely 10 15 20 = true := by decide

/-- Taxable value: $1,000,000 base, $4,000,000 new at 75 percent abated, $50,000
ineligible: $2,050,000. -/
example : taxableValue (dollars 50_000) (dollars 1_000_000) (dollars 4_000_000) 75 =
    dollars 2_050_000 := by decide

/-- No assignment while the assignee owes the city, without the assumption of
duties, or to an entity planning other improvements. -/
example : assignmentOk true false true false true true true = false ∧
    assignmentOk true false false false true false true = false ∧
    assignmentOk true false false false true true false = false ∧
    assignmentOk true false false false true true true = true := by decide

/-- 3,500 contract hours are two full-time equivalents. -/
example : fte 3_500 = 2 ∧ permanent 35 false true = true ∧ permanent 34 false true = false ∧
    permanent 40 false false = false := by decide

/-- One calendar year on each side, 366 days across 29 February 2028: in time;
a day more on either side, or no demolition order, is not. -/
example :
    deterioratedProperty true true (date 2027 3 1) (date 2028 3 1) (date 2028 3 11) true = true ∧
    deterioratedProperty true true (date 2027 3 1) (date 2028 3 2) (date 2028 3 11) true = false ∧
    deterioratedProperty true true (date 2027 2 1) (date 2027 3 1) (date 2028 3 1) true = true ∧
    deterioratedProperty true true (date 2027 2 1) (date 2027 3 1) (date 2028 3 2) true = false ∧
    deterioratedProperty true false (date 2027 2 1) (date 2027 3 1) (date 2027 6 1) true = false := by
  decide

/-- Commitments meeting the minimums pass; an enhanced abatement in a low-income
tract also needs the (c)(4)e hiring; an application needs a Table 44-1 item. -/
example : commitmentsOk ⟨10, 30, 25, 30, true, 0, false, false⟩ = true ∧
    commitmentsOk ⟨9, 30, 25, 30, true, 0, false, false⟩ = false ∧
    commitmentsOk ⟨10, 30, 25, 30, true, 0, true, true⟩ = false ∧
    commitmentsOk ⟨10, 30, 25, 30, true, 25, true, true⟩ = true ∧
    table441Ok 0 = false ∧ table441Ok 1 = true := by decide

/-- Inspection on 23 hours' notice is too short. -/
example : inspectionOk 23 = false := by decide

/-- A brownfield is not one if financed by tax increment bonds. -/
example : brownfieldFacility true true true = false := by decide

/-- A modernization replacing a $3,000,000 unit with an $8,000,000 one abates on $5,000,000. -/
example : modernizationBase (dollars 8_000_000) (dollars 3_000_000) = dollars 5_000_000 := by decide

/-- Council- or planning-commission-owned property is always excluded. -/
example : ineligibleProperty false false true false false false false false = true := by decide

/-- So is State-owned property. -/
example : ineligibleProperty false false false false false false false true = true := by decide

/-- TOD within 1,500 feet. -/
example : todDistanceOk 1_500 = true ∧ todDistanceOk 1_501 = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def overlappingTests : OpenQuestion where
  sections := [(.TX, "312.204")]
  question := "Houston Code § 44-127(g)–(k): when a project falls under more than one of \
    the special economic qualifications (enterprise zone, complete community, qualifying \
    census tract, research and development), must it meet all of them or any one?"
  assumed := "Both readings are modelled (`qualifiesAll`, `qualifiesAny`)."

def redevelopmentExclusion : OpenQuestion where
  sections := [(.TX, "312.204")]
  question := "Houston Code § 44-133(b)(5): is a facility 'eligible for economic development \
    abatement pursuant to section 44-127' when it is of a listed type, or only when it \
    meets all of § 44-127's qualifications?"
  assumed := "Both readings are modelled (`excludedByType`, `excludedIfQualifies`)."

def stormwaterCap : OpenQuestion where
  sections := [(.TX, "312.204")]
  question := "Houston Code § 44-132(b): does 'the amount of abatement shall not exceed the \
    total green stormwater infrastructure cost' cap each year's abatement or the whole?"
  assumed := "Both readings are modelled (`stormwaterPerYear`, `stormwaterInAll`)."

def zoneAnniversary : OpenQuestion where
  sections := [(.TX, "312.203"), (.GV, "311.014")]
  question := "Houston Code § 44-122(f): a zone 'shall expire five years after the date of \
    its designation'. Is it still active on the fifth anniversary itself?"
  assumed := "Yes: it is the last day of the five years (`zoneActive`)."

theorem zoneAnniversary_settled : Settled zoneAnniversary := sorry
theorem overlappingTests_settled : Settled overlappingTests := sorry
theorem redevelopmentExclusion_settled : Settled redevelopmentExclusion := sorry
theorem stormwaterCap_settled : Settled stormwaterCap := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch44TaxAbatement
