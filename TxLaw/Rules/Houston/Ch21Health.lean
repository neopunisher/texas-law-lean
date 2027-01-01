import TxLaw.Rules.Core
import TxLaw.Rules.Houston.Common
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 21: health

Written from the printed code (Supplement No. 92; Chapter 21 as amended
through Ord. No. 2022-233), in three passes:

1. **Types** – small records of the facts each rule turns on: a vending
   machine's place, an encampment, a facility's kind and size, a crushing
   site's surroundings, a smoking location, an idling truck.
2. **The text, section by section** – Article I (§§ 21-8, 21-13, 21-14,
   21-16, 21-17); Article III, encampments (§§ 21-61 to 21-64); Article VI,
   air pollution source registration (§§ 21-161 to 21-164, 21-166) and
   concrete crushing sites (§§ 21-167 to 21-171, 21-174 to 21-176, 21-178);
   Article VIII, vital statistics fees (§§ 21-222, 21-225); Article IX,
   smoking (§§ 21-236 to 21-244, 21-247); Article X, idling (§§ 21-301 to
   21-304). Where a section names no penalty, § 1-6 (a fine "not exceeding
   $500.00", each day a separate offense) is used.
3. **Statements and proofs.**

Money is in cents (`Cents`); the fees the chapter leaves to "the city fee
schedule" are parameters.

What the text leaves open, each stated as a theorem:

* **A sewage plant of exactly 500,000 gallons a day is in no fee bracket.**
  § 21-166(a)(7) lists "Less than 500,000" and "500,001 to 9,999,999"
  (`sewage_bracket_gap`); every other capacity is in exactly one bracket
  (`sewage_bracket_elsewhere`).
* **The gasoline-site defense disagrees with itself at exactly 10,000
  gallons.** § 21-162(b) gives the defense to a site that dispensed "less
  than 10,000 gallons" every month, then withdraws it only from a site that
  "exceeded 10,000 gallons"; a month of exactly 10,000 fails the first test
  and passes the second (`ten_thousand_gallons_split`). Read as written, the
  first sentence is the condition and the defense is lost.
* **The protest period can close before the decision it protests.** For a
  concrete crushing permit, notice must be mailed by the 10th day and
  published by the 7th (§ 21-174(c), (d)); a hearing must be requested by the
  15th day after the later of them (§ 21-175(a)), so by day 25 at the latest;
  the director has until the 30th day to issue a preliminary approval
  (§ 21-171(e)), which becomes final "on the business day next following the
  close of the protest period" – a day that may already have passed
  (`protest_closes_before_decision_deadline`). Neighbours must ask for a hearing
  before they can know the outcome; read sensibly, a late preliminary approval
  is final on its next business day.
* **Expansions of existing crushing sites: an apparent tension, resolved.**
  § 21-168 says expansions of existing operations "shall meet the location
  requirements", and in the next sentence that the location requirements
  "shall not apply to existing operations". Only if an expansion were itself an
  "existing operation" would the sentences conflict
  (`expansion_readings_conflict`). It is not: § 21-167 defines an existing
  operation as "a site" holding a TCEQ permit on or before May 9, 2007, and an
  expansion as "an increase", and § 21-170 bars permits for "the expansion of
  any existing operation" in the listed places. The narrow reading is
  modelled; this is not a contradiction.

§ 21-175(a) counts from "the latter of the date of publication or mailing of
notices as provided in section 21-174(c)". Publication is in § 21-174(d), but
the reference attaches to "mailing of notices", and the sentence names both
dates, so the period runs from the later of them (`protestCloses`). This is
not counted as a finding.
* **"Bar" means two things in one chapter.** § 21-17 (vending machines): 50
  percent of revenue from alcohol; § 21-236 (smoking): 60 percent. A place at
  55 percent is a bar for one and not the other (`bar_definitions_differ`).
  Each definition is scoped to its own section or article, so this is not a
  contradiction, but the word does not travel.
* **A tobacco bar is never a retail tobacco store** (`tobacco_bar_not_retail_store`):
  a "bar" takes at least 60 percent of its revenue from alcohol, a retail
  tobacco store at most 40 percent from anything but tobacco.
* **The armored-vehicle exception to the idling rule is vacuous.** § 21-303(4)
  excuses idling "in an armored vehicle ... while the vehicle is being loaded
  or unloaded", but § 21-301 already excludes "vehicles being actively loaded
  or unloaded" from "motor vehicle" (`armored_exception_vacuous`). This
  reads "being loaded" and "being actively loaded" alike; only a pause in
  loading that is not "active" would give (4) work to do.
* **"Affirmative defenses" that read as exceptions.** § 21-303 is headed
  "Affirmative defenses" but says § 21-302 does "not apply". Who must prove
  them is a question for case law (`CaseLaw.idlingDefensesBurden`).
* **A plaza beside a door: two fines.** Smoking in a pedestrian plaza within 25
  feet of a building entrance breaks § 21-237.1 (fine up to $500) and § 21-241
  (fine up to $2,000) (`plaza_near_door_two_caps`).
* **A required sign is also a prohibition.** § 21-244(a) requires a sign "in
  every place where smoking is prohibited", and § 21-243 prohibits smoking
  wherever such a sign is posted. Counted twice, every signed plaza would carry
  a $2,000 cap beside § 21-247(c)'s $500 (`CaseLaw.signSecondOffense`).

Choices, each marked "**A choice:**" where made: "within N feet" includes N;
"between" includes both ends; §§ 21-237 and 21-238 are counted once; a posted
sign is not a second violation where another section already prohibits smoking;
the § 21-161(b) exclusion reaches a State or federal concrete crushing site.

Not modelled: the department's organisation and duties (§§ 21-2 to 21-7,
21-11, 21-146, 21-221); the air-pollution rules adopted by reference
(§ 21-164(a)); vital statistics law adopted by reference (§§ 21-223, 21-224);
whether a site "may not reasonably be expected to cause a nuisance"
(§ 21-175(b)) and other judgment standards, which enter as Bool inputs; permit
contents and rules (§§ 21-172, 21-173); enforcement and inspection
(§§ 21-178(b)–(d), 21-245, 21-246). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch21Health

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections the chapter names: the health authority (§ 21-3(c)),
the Texas Clean Air Act (§§ 21-146, 21-161), suits to enjoin (§ 21-178(b)),
and vital statistics fees (§ 21-225). -/
def cites : List (Code × String) :=
  [(.HS, "121.033"), (.HS, "382.002"), (.LG, "217.042"), (.HS, "191.0045"), (.HS, "191.022")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["21-8", "21-13", "21-14", "21-16", "21-17",
   "21-61", "21-62", "21-63", "21-64",
   "21-161", "21-162", "21-163", "21-164", "21-166",
   "21-167", "21-168", "21-169", "21-170", "21-171", "21-174", "21-175", "21-176", "21-178",
   "21-222", "21-225",
   "21-236", "21-237", "21-237.1", "21-238", "21-239", "21-240", "21-241", "21-242",
   "21-243", "21-244", "21-247",
   "21-301", "21-302", "21-303", "21-304"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Penalties shared across the chapter

§ 1-6(a)'s general fine over a run of days is `Common.generalMaxFine`; the
§ 1-6(b) knowledge rule is `Common.knowledgeRequired`. -/

/-! ## 2. Article I: in general -/

/-- § 21-8: "Any person interfering with or refusing to permit such
examination shall be guilty of a misdemeanor." No penalty is stated, so § 1-6
applies: up to $500 a day. -/
def medicalExamOffenseMax (days : Nat) : Cents := generalMaxFine days

/-- § 21-13: the travel vaccination fee is "an amount equal to the city's
cost of purchase of the vaccine plus the fee stated for this provision in the
city fee schedule". -/
def travelVaccineFee (vaccineCost scheduleFee : Cents) : Cents := vaccineCost + scheduleFee

/-- § 21-14(b): the laboratory fund keeps "four months of the average of the
previous three fiscal years' audited expenditures"; only the balance above that
may be moved to the general fund. Four months of a three-year average is a
ninth of the three years' total. **A choice:** "less debt" is read as reducing
the balance before the comparison. -/
def labFundTransferable (balance debt e1 e2 e3 : Cents) : Cents :=
  balance - debt - (e1 + e2 + e3) * 4 / 36

/-- § 21-14(b): the transfer is decided "By 60 days following the end of each
fiscal year". -/
def labTransferTimely (daysAfterYearEnd : Nat) : Bool := daysAfterYearEnd ≤ 60

/-- § 21-16(b): an intern may start only with "a professional liability
insurance policy in the amount of $300,000.00 per occurrence" on file, unless
the director waived it because the intern "will have no patient contact". -/
def internMayStart (waived policyOnFile : Bool) (perOccurrence : Cents) : Bool :=
  waived || (policyOnFile && decide (dollars 300_000 ≤ perOccurrence))

/-- § 21-16(b): the director may require the policy "14 days prior to the
start of the internship program". `daysBefore`: days between filing and start. -/
def policyFiledInTime (daysBefore : Nat) : Bool := 14 ≤ daysBefore

/-! ### § 21-17: cigarette vending machines -/

/-- § 21-17(a)(1): "Bar means an establishment that derives 50 percent or more
of its gross revenues from the sale of alcoholic beverages for on-premises
consumption." Percent of revenue. -/
def isBar21_17 (alcoholPct : Nat) : Bool := 50 ≤ alcoholPct

/-- Where a vending machine stands, for § 21-17(c). -/
inductive VendingPlace where
  | hotel | motel | bar | restaurantBar | workplace | other
  deriving DecidableEq, Repr

/-- The facts § 21-17 turns on. -/
structure Vending where
  place : VendingPlace
  /-- (a)(3): "in storage, in transit or otherwise not set up for use" -/
  notSetUp : Bool := false
  /-- (a)(3): "situated on a train, bus or other public conveyance" -/
  onConveyance : Bool := false
  /-- (c)(1): "entry by any person under 18 years of age is prohibited by law" -/
  minorsBarred : Bool := false
  /-- (c)(3): "with the permission of the employer" -/
  employerPermits : Bool := false
  /-- (c)(3): the youngest person employed at the workplace -/
  youngestEmployeeAge : Nat := 18
  /-- (c)(3): "persons other than those employed at the workplace are not
  permitted to have access" to its location -/
  employeesOnly : Bool := false
  deriving Repr

/-- § 21-17(a)(3): what is a "cigarette vending machine" at all. -/
def Vending.isMachine (v : Vending) : Bool := !v.notSetUp && !v.onConveyance

/-- § 21-17(c): the three defenses. -/
def Vending.defense (v : Vending) : Bool :=
  v.minorsBarred ||                                                    -- (c)(1)
  (match v.place with
   | .hotel | .motel | .bar | .restaurantBar => true                    -- (c)(2)
   | _ => false) ||
  (v.place == .workplace && v.employerPermits &&                       -- (c)(3)
    decide (18 ≤ v.youngestEmployeeAge) && v.employeesOnly)

/-- § 21-17(b): "it shall be unlawful for any person either to own or to suffer
or allow the display or use of any cigarette vending machine", subject to (c). -/
def Vending.offense (v : Vending) : Bool := v.isMachine && !v.defense

/-- § 21-17(d): "a class C misdemeanor as defined by the Texas Penal Code". -/
def vendingMaxFine : Cents := dollars (maxFine .classC)

/-! ## 3. Article III: encampments -/

/-- § 21-61 "Encampment": property "that would not fit in a container three
feet high, three feet wide, and three feet deep". Dimensions in inches;
**A choice:** the property fits when each dimension is at most 36 inches. -/
def fitsInCube (l w h : Nat) : Bool := l ≤ 36 && w ≤ 36 && h ≤ 36

/-- The facts § 21-61 turns on. -/
structure Camp where
  /-- the use is "unauthorized" -/
  unauthorized : Bool
  /-- (a) a tent or other temporary structure "for living accommodation purposes" -/
  tent : Bool := false
  /-- (b) "a camp stove, grill, heater, or other container or device capable of
  generating or containing an open flame" -/
  heatingDevice : Bool := false
  /-- (c) the personal property other than "durable medical equipment", in inches -/
  goods : Nat × Nat × Nat := (0, 0, 0)
  /-- "Public place": an outdoor area of the city open to the public -/
  publicPlace : Bool
  deriving Repr

/-- § 21-61 "Encampment means any one or more of the following" (a)–(c). -/
def Camp.isEncampment (c : Camp) : Bool :=
  c.unauthorized && (c.tent || c.heatingDevice || !fitsInCube c.goods.1 c.goods.2.1 c.goods.2.2)

/-- § 21-62(a): "Encampment in a public place in the city is unlawful." -/
def Camp.offense (c : Camp) : Bool := c.isEncampment && c.publicPlace

/-- § 21-62(b): "punished as provided in section 1-6". -/
def encampmentMaxFine (days : Nat) : Cents := generalMaxFine days

/-- What an officer has done, for § 21-63. Judgment calls ("reasonable time",
"reasonable efforts", "may be in need") are Bool inputs. -/
structure Encounter where
  /-- (a)(1) a written warning tendered -/
  warned : Bool
  /-- (a)(2) a reasonable time to comply given, and not complied -/
  reasonableTimeNoCompliance : Bool
  /-- (c)(2) attempted to ascertain need for emergency treatment or services -/
  assessed : Bool
  /-- (c)(2) the officer concluded the person may be in need -/
  mayNeed : Bool
  /-- (c)(2) reasonable efforts to get the outreach team -/
  soughtOutreach : Bool
  /-- (c)(3)a. the officer was able "to obtain the assistance contemplated by
  subsection (c)(2)" -/
  assistanceObtained : Bool
  /-- (c)(3)b. outreach evaluated and found no immediate need -/
  outreachFoundNoNeed : Bool
  /-- (c)(3)c. outreach found a need, directed the person, who did not accept -/
  outreachDirectedRefused : Bool
  deriving Repr

/-- § 21-63(a): conditions for a citation. -/
def Encounter.mayCite (e : Encounter) : Bool := e.warned && e.reasonableTimeNoCompliance

/-- § 21-63(c): conditions for an arrest. -/
def Encounter.mayArrest (e : Encounter) : Bool :=
  e.warned && e.reasonableTimeNoCompliance &&                       -- (c)(1)
  e.assessed && (!e.mayNeed || e.soughtOutreach) &&                 -- (c)(2)
  ((e.mayNeed && e.soughtOutreach && !e.assistanceObtained) ||     -- (c)(3) a.
    e.outreachFoundNoNeed || e.outreachDirectedRefused)            -- (c)(3) b., c.

/-- § 21-64: on conflict "the more restrictive provision shall govern, except
that Chapter 32 ... shall govern over this article without regard to the
restrictive nature". Which provision governs, given the other's chapter and
whether it is the more restrictive. -/
def governsOverArticleIII (otherChapter : Nat) (otherMoreRestrictive : Bool) : Bool :=
  otherChapter == 32 || otherMoreRestrictive

/-! ## 4. Article VI: air pollution -/

/-! ### Division 2: source registration -/

/-- The kinds of facility § 21-161 names. -/
inductive FacilityKind where
  | bodyShop | dryCleaner | gasStation | sewagePlant | usedCarLot | otherSource
  deriving DecidableEq, Repr

/-- A facility. Emissions in pounds a year (a ton is 2,000 pounds). -/
structure Facility where
  kind : FacilityKind
  emissionsLb : Nat
  /-- a dry cleaner whose devices are coin-operated is not a "dry cleaning plant" -/
  coinOperated : Bool := false
  /-- § 21-161(b): "owned and operated by the State of Texas or the United States" -/
  stateOrFederal : Bool := false
  deriving Repr

/-- § 21-161 "Facility means an automotive body repair shop, dry cleaning
plant, gasoline dispensing site, sewage treatment plant, used vehicle sales lot
or any facility or source ... that emits one ton per year or more". Read with
the one-ton clause on the last item only (the last-antecedent reading). -/
def Facility.covered (f : Facility) : Bool :=
  !f.stateOrFederal &&
  match f.kind with
  | .dryCleaner => !f.coinOperated
  | .otherSource => 2_000 ≤ f.emissionsLb
  | _ => true

/-- The same, with the one-ton clause on every item. -/
def Facility.coveredIfTonAppliesToAll (f : Facility) : Bool :=
  f.covered && decide (2_000 ≤ f.emissionsLb)

/-- § 21-162(b): the defense for a gasoline site that "has dispensed less than
10,000 gallons per month in each calendar month" since January 1991. -/
def gasDefenseFirstSentence (monthlyGallons : List Nat) : Bool :=
  monthlyGallons.all (· < 10_000)

/-- § 21-162(b), second sentence: a site that "exceeded 10,000 gallons" in any
month "is not subject to this affirmative defense". -/
def gasExcludedSecondSentence (monthlyGallons : List Nat) : Bool :=
  monthlyGallons.any (10_000 < ·)

/-- § 21-162(a): operating a facility without a registration is unlawful,
subject to the (b) defense for gasoline sites. -/
def registrationOffense (f : Facility) (registered : Bool) (monthlyGallons : List Nat) : Bool :=
  f.covered && !registered && !(f.kind == .gasStation && gasDefenseFirstSentence monthlyGallons)

/-- §§ 21-162(c), 21-164(e): "upon first conviction by a fine of not less than
$250.00 nor more than $1,000.00"; "If the violator has been previously
convicted under this section", "not less than $1,000.00 nor more than
$2,000.00". Each section counts only its own priors (`priorUnderThisSection`). -/
def airFineRange (priorUnderSameSection : Bool) : Cents × Cents :=
  if priorUnderSameSection then (dollars 1_000, dollars 2_000) else (dollars 250, dollars 1_000)

/-- The two sections that carry this range. -/
inductive AirSection where
  | s21_162 | s21_164
  deriving DecidableEq, Repr

/-- "previously convicted under this section": `priors` are the sections of the
violator's earlier convictions. -/
def priorUnderThisSection (charged : AirSection) (priors : List AirSection) : Bool :=
  priors.contains charged

/-- A prior under § 21-162 does not enhance a first charge under § 21-164. -/
example : airFineRange (priorUnderThisSection .s21_164 [.s21_162]) = (dollars 250, dollars 1_000) ∧
    airFineRange (priorUnderThisSection .s21_164 [.s21_164]) = (dollars 1_000, dollars 2_000) := by
  decide

/-- §§ 21-162(d), 21-164(f): "Each day that any violation ... continues shall
constitute a separate offense." Highest total for `days` days. -/
def airMaxTotal (priorConviction : Bool) (days : Nat) : Cents := perDay (airFineRange priorConviction).2 days

/-- § 21-164(c), (d): operating a facility out of compliance with the adopted
state rules is unlawful, unless the condition was "Approved or authorized by
the Act, state rule or state order" and the facility complies with it. -/
def stateRulesOffense (compliant authorized compliesWithAuthorization : Bool) : Bool :=
  !compliant && !(authorized && compliesWithAuthorization)

/-- § 21-163: "A registration shall be valid for one year commencing on the
date of its issuance." Valid on day `d` if `d` is before the anniversary. -/
def registrationValid (issued d : Day) : Bool :=
  decide (issued ≤ d) && decide (d < anniversary issued 1)

/-- § 21-166(a)(2): gasoline sites by nozzles; where "two or more nozzles
dispensing different types or grades of fuel are attached to one meter", they
count as one. `nozzlesPerMeter` lists the meters. **A choice:** the nozzles on
any one meter are taken to dispense different grades, so each meter counts
once. Bracket 1: 1–6; 2: 7 or more. -/
def gasBracket (nozzlesPerMeter : List Nat) : Option Nat :=
  let n := (nozzlesPerMeter.filter (0 < ·)).length
  if n = 0 then none else if n ≤ 6 then some 1 else some 2

/-- § 21-166(a)(3): dry cleaners by employees: "Fewer than 6", "6 to 10",
"11 or more". -/
def dryCleanerBracket (employees : Nat) : Nat :=
  if employees < 6 then 1 else if employees ≤ 10 then 2 else 3

/-- § 21-166(a)(4): used car lots by vehicles offered: "1—5", "6—100",
"101 or more". -/
def usedLotBracket (vehicles : Nat) : Option Nat :=
  if vehicles = 0 then none else if vehicles ≤ 5 then some 1
  else if vehicles ≤ 100 then some 2 else some 3

/-- § 21-166(a)(5): other facilities by tons a year: "1 ton or more but less
than 5 tons", "5 tons or more but less than 10 tons", "10 tons or more".
In pounds. -/
def emissionsBracket (lb : Nat) : Option Nat :=
  if lb < 2_000 then none else if lb < 10_000 then some 1
  else if lb < 20_000 then some 2 else some 3

/-- § 21-166(a)(7): sewage plants by design capacity in gallons a day: "Less
than 500,000", "500,001 to 9,999,999", "10,000,000 to 39,999,999",
"40,000,000 or more". -/
def sewageBracket (gpd : Nat) : Option Nat :=
  if gpd < 500_000 then some 1
  else if 500_001 ≤ gpd ∧ gpd ≤ 9_999_999 then some 2
  else if 10_000_000 ≤ gpd ∧ gpd ≤ 39_999_999 then some 3
  else if 40_000_000 ≤ gpd then some 4
  else none

/-- § 21-166(b): with several facilities on one premises, "the total of all
applicable fees shall be payable up to a maximum of the equivalent of a fee for
the four facilities with the highest fees". -/
def premisesFee (fees : List Cents) : Cents :=
  ((sortDesc fees).take 4).sum

/-- § 21-166(c): "Facilities owned and operated by a county, and city
facilities that are operated with general fund revenues, shall be exempt from
payment of the fees but shall be required to be registered." -/
def feeExempt (countyOwned cityGeneralFund : Bool) : Bool := countyOwned || cityGeneralFund

/-! ### Division 3: concrete crushing sites -/

/-- § 21-167 "Designated area means an area determined by creating a closed
curve with a radius of 1500 feet from the property line of each site ... Each
tract that is wholly or partially located within the area" is in it.
`nearestFt`: the nearest point of the tract to the site's property line.
**A choice:** "within" includes 1,500. -/
def inDesignatedArea (nearestFt : Nat) : Bool := nearestFt ≤ 1_500

/-- § 21-167 "Residential area means an area 50 percent or more of which
consists of tracts" residential or multi-family. -/
def isResidentialArea (residentialPct : Nat) : Bool := 50 ≤ residentialPct

/-- What kind of operation applies (§ 21-167): an existing operation (TCEQ
permit on or before May 9, 2007), a new one, or an expansion of an existing one. -/
inductive CrushOp where
  | existing | expansionOfExisting | new
  deriving DecidableEq, Repr

/-- § 21-168: whether the § 21-170 location rules apply. Narrow reading: an
"existing operation" does not include its expansion. Temporary crushing at a
demolition site "primarily for use at the demolition site" is exempt. -/
def locationRulesApply (op : CrushOp) (temporaryDemolition : Bool) : Bool :=
  !temporaryDemolition && op != .existing

/-- § 21-168, second sentence alone: "Expansions of existing operations and
new operations shall meet the location requirements". -/
def secondSentenceRequires (op : CrushOp) : Bool := op != .existing

/-- § 21-168, third sentence, on the broad reading that an expansion of an
existing operation is an "existing operation": the location rules "shall not
apply to existing operations". -/
def thirdSentenceExemptsBroad (op : CrushOp) : Bool := op != .new

/-- The surroundings of a proposed site, for § 21-170. -/
structure Surroundings where
  deedRestricted : Bool
  /-- percent of the designated area that is residential -/
  residentialPct : Nat
  /-- a child care facility, hospital, nursing home, place of worship, public
  park, school or crushing site in the designated area -/
  sensitiveUse : Bool
  deriving Repr

/-- § 21-170: "The director shall not issue a permit" (1) where deed
restrictions forbid it, or (2) "In any designated area that is a residential
area or contains" a listed use. -/
def Surroundings.locationOk (s : Surroundings) : Bool :=
  !s.deedRestricted && !isResidentialArea s.residentialPct && !s.sensitiveUse

/-- § 21-169: the four prohibited acts. § 21-161(b): "This article shall not be
applicable to a facility that is owned and operated by the State of Texas or
the United States of America." **A choice:** a concrete crushing site is such a
"facility" (§ 21-178(b) calls one that), so the exclusion, worded for all of
Article VI, reaches Division 3 (`CaseLaw.stateCrushingSite`). -/
structure CrushConduct where
  operatesWithoutPermit : Bool
  expandsWithoutPermit : Bool
  violatesPermitTerm : Bool
  failsToPostSigns : Bool
  /-- "owned and operated by the State of Texas or the United States" -/
  stateOrFederal : Bool := false
  deriving Repr

def CrushConduct.offense (c : CrushConduct) : Bool :=
  !c.stateOrFederal &&
  (c.operatesWithoutPermit || c.expandsWithoutPermit || c.violatesPermitTerm || c.failsToPostSigns)

/-- § 21-178(a): "a fine of not less than $500.00 or more than $2,000.00 for
each violation. Each and every day ... shall constitute a separate offense." -/
def crushFineRange : Cents × Cents := (dollars 500, dollars 2_000)

def crushMaxTotal (days : Nat) : Cents := perDay crushFineRange.2 days

/-- The applicant's notices, in days after the complete application was filed
(day 0). -/
structure CrushNotice where
  /-- § 21-174(a): sign posted "no later than the sixth calendar day" -/
  signDay : Nat
  /-- how many days the sign stayed up -/
  signDays : Nat
  /-- § 21-174(a): each sign "a minimum of four by eight feet"; in feet -/
  signW : Nat
  signH : Nat
  /-- § 21-174(a): "no more than 15 feet from the public right-of-way" -/
  signSetbackFt : Nat
  /-- § 21-174(d): published "not later than the seventh calendar day" -/
  publishDay : Nat
  /-- § 21-174(c): mailed "no later than the tenth calendar day" -/
  mailDay : Nat
  deriving Repr

/-- § 21-174(a), (c), (d): the notice deadlines and sign sizes. -/
def CrushNotice.compliant (n : CrushNotice) : Bool :=
  n.signDay ≤ 6 && 30 ≤ n.signDays &&
  ((4 ≤ n.signW && 8 ≤ n.signH) || (8 ≤ n.signW && 4 ≤ n.signH)) &&
  n.signSetbackFt ≤ 15 && n.publishDay ≤ 7 && n.mailDay ≤ 10

/-- § 21-175(a): a hearing request must be received "on or before the
fifteenth day following the latter of the date of publication or mailing of
notices as provided in section 21-174(c)". The reference to (c) attaches to
mailing; publication is under § 21-174(d). The last day for a request. -/
def protestCloses (n : CrushNotice) : Nat := max n.publishDay n.mailDay + 15

/-- § 21-171(e): "On or before the 30th calendar day following the filing of
the complete application, the director shall issue ... a written notice of
disapproval or preliminary approval". -/
def decisionDeadline : Nat := 30

/-- § 21-175(d): an applicant denied by the director may appeal "within 15 days
following the date that notice of the denial is mailed". -/
def crushAppealTimely (daysAfterMailing : Nat) : Bool := daysAfterMailing ≤ 15

/-- § 21-176: "Any site where there are facilities that are required to
register under division 2 ... is exempt from the payment of any permit
application fee". -/
def crushFeeExempt (hasDiv2Facility : Bool) : Bool := hasDiv2Facility

/-! ## 5. Article VIII: vital statistics -/

/-- § 21-222(a): the registrar forwards the month's certificates "prior to the
tenth of the following month". -/
def forwardedInTime (dayOfNextMonth : Nat) : Bool := dayOfNextMonth < 10

/-- § 21-225(a): the certificate fee is the state fee "or the amount authorized
by subsection (g) of section 191.0045 ..., whichever is greater". -/
def certificateFee (stateFee hsFee : Cents) : Cents := max stateFee hsFee

/-- § 21-225(a), (g): `copies` certificates in one request, with the
preservation fee on each record and the expedited fee once per request
("regardless of the number of different documents or the number of copies").
(f): the § 191.0045(e) fee, as "stated for this provision in the city fee
schedule", is also collected for each certified copy or wallet certification of
a birth certificate: `birthFee`, left 0 for death and fetal death records. -/
def requestCost (copies : Nat) (stateFee hsFee preservation expediteFee extras : Cents)
    (expedited : Bool) (birthFee : Cents := 0) : Cents :=
  copies * (certificateFee stateFee hsFee + preservation + birthFee) + extras +
    (if expedited then expediteFee else 0)

/-- § 21-225(b): a search fee is paid first; "If the record is found, the fee
shall be credited to the copy charge. If the record is not found, the fee shall
be retained". What remains due after the search. -/
def dueAfterSearch (found : Bool) (searchFee copyCharge : Cents) : Cents :=
  if found then copyCharge - searchFee else 0

/-- § 21-225(b), (f): collected before a search: the search fee, and for "a
search for a certificate of birth" the (f) fee (`birthFee`, 0 otherwise). Only
the (b) search fee is what (b) credits to the copy charge. -/
def searchFeesUpFront (searchFee : Cents) (birthFee : Cents := 0) : Cents := searchFee + birthFee

/-! ## 6. Article IX: smoking -/

/-- An establishment's gross revenue by source, in percent (summing to 100). -/
structure Revenue where
  alcohol : Nat
  /-- tobacco products, electronic smoking devices and accessories -/
  tobacco : Nat
  other : Nat
  deriving Repr

/-- § 21-236 "Bar means an establishment ... [that] derives at least 60 percent
of gross revenues from the sale of alcoholic beverages for on premise
consumption". -/
def isBar (r : Revenue) : Bool := 60 ≤ r.alcohol

/-- § 21-236 "Retail tobacco store means any retail establishment ... in which
the sale of other products, including food and beverages, does not exceed 40
percent of gross revenues." -/
def isRetailTobaccoStore (r : Revenue) : Bool := r.alcohol + r.other ≤ 40

/-- § 21-236 "Tobacco bar means a bar in which the on site sales ... of tobacco
products ... exceeds 20 percent of gross revenues and into which entry is
restricted to individuals 18 years of age and above." -/
def isTobaccoBar (r : Revenue) (adultsOnly : Bool) : Bool :=
  isBar r && decide (20 < r.tobacco) && adultsOnly

/-- The § 21-242 exemptions from §§ 21-237 and 21-238. -/
inductive Exemption where
  /-- (1) "Private residences, except when used as a childcare, adult day care,
  or health care facility" -/
  | residence (usedAsCareFacility : Bool)
  /-- (2) designated smoking rooms; "not more than 35 percent of rooms rented to
  guests"; contiguous on each floor -/
  | hotelRoom (smokingRooms rooms : Nat) (contiguous noInfiltration : Bool)
  /-- (3) nursing-home rooms whose occupants are all smokers who asked in writing -/
  | nursingRoom (allSmokersRequested noInfiltration : Bool)
  /-- (4) retail tobacco stores with no on-premise alcohol and no infiltration -/
  | retailTobacco (r : Revenue) (onPremiseAlcohol noInfiltration : Bool)
  /-- (5) tobacco bars in operation on or before September 1, 2006, with
  ventilation, health insurance and a permit -/
  | tobaccoBar (r : Revenue) (adultsOnly openBySep2006 ventilation insurance permit : Bool)
  /-- (6) designated meeting areas in use for a private function -/
  | meetingArea (designatedInWriting enclosed inUseForPrivateFunction noInfiltration : Bool)
  /-- (8) theater stages where smoking is "an integral part of a theatrical performance" -/
  | stage (integral : Bool)
  | none
  deriving Repr

/-- § 21-242: whether the claimed exemption holds. -/
def Exemption.holds : Exemption → Bool
  | .residence care => !care
  | .hotelRoom s n contig noInf => decide (s * 100 ≤ 35 * n) && contig && noInf
  | .nursingRoom ok noInf => ok && noInf
  | .retailTobacco r alc noInf => isRetailTobaccoStore r && !alc && noInf
  | .tobaccoBar r adults opened vent ins permit =>
      isTobaccoBar r adults && opened && vent && ins && permit
  | .meetingArea d e u noInf => d && e && u && noInf
  | .stage integral => integral
  | .none => false

/-- Where someone is smoking. -/
structure SmokeSpot where
  /-- § 21-237: an enclosed public place -/
  enclosedPublicPlace : Bool := false
  /-- § 21-238: an enclosed area within a place of employment -/
  enclosedWorkplace : Bool := false
  /-- § 21-237.1: a public pedestrian plaza -/
  plaza : Bool := false
  /-- § 21-239: seating areas and covered concourses of outdoor arenas,
  stadiums and amphitheaters; bleachers and grandstands -/
  outdoorEventSeating : Bool := false
  /-- § 21-240: a covered public transportation facility -/
  coveredTransit : Bool := false
  /-- § 21-241: feet to the nearest entrance, exit, ramp, operable window or
  ventilation intake of an enclosed no-smoking area, if any -/
  feetFromOpening : Option Nat := none
  /-- § 21-241: "restaurant and bar outdoor seating areas" -/
  restaurantOutdoorSeating : Bool := false
  /-- § 21-243: a conforming "No Smoking" sign is posted -/
  noSmokingSignPosted : Bool := false
  exemption : Exemption := .none
  deriving Repr

/-- § 21-237 and § 21-238(a), each "except as provided in section 21-242". -/
def SmokeSpot.breaks237or238 (s : SmokeSpot) : Bool :=
  (s.enclosedPublicPlace || s.enclosedWorkplace) && !s.exemption.holds

/-- § 21-241: "Smoking is prohibited within 25 feet outside entrances ...
This section shall not apply to restaurant and bar outdoor seating areas."
**A choice:** "within 25 feet" includes 25. -/
def SmokeSpot.breaks241 (s : SmokeSpot) : Bool :=
  match s.feetFromOpening with
  | some ft => decide (ft ≤ 25) && !s.restaurantOutdoorSeating
  | none => false

/-- Smoking is prohibited by a section that reaches the place itself
(§§ 21-237 to 21-241), sign or no sign. -/
def SmokeSpot.breaksPlaceBan (s : SmokeSpot) : Bool :=
  s.breaks237or238 || s.plaza || s.outdoorEventSeating || s.coveredTransit || s.breaks241

/-- Is smoking here prohibited by any section of Article IX (§ 21-243: also
wherever a conforming sign is posted)? -/
def SmokeSpot.prohibited (s : SmokeSpot) : Bool := s.breaksPlaceBan || s.noSmokingSignPosted

/-- § 21-247(c): "a fine not to exceed $2,000.00; provided that the penalty for
violation of section 21-237.1 of this Code shall be a fine not to exceed
$500.00." The caps for one act of smoking, one per place ban it breaks ("Each
violation shall constitute ... a separate offense"). **A choice:** §§ 21-237
and 21-238 are counted once. **A choice:** the § 21-243 sign counts only where
nothing else prohibits smoking; where § 21-244(a) requires the sign, it is not a
second violation (`CaseLaw.signSecondOffense`). -/
def SmokeSpot.fineCaps (s : SmokeSpot) : List Cents :=
  (if s.breaks237or238 then [dollars 2_000] else []) ++ (if s.plaza then [dollars 500] else []) ++
  (if s.outdoorEventSeating then [dollars 2_000] else []) ++
  (if s.coveredTransit then [dollars 2_000] else []) ++
  (if s.breaks241 then [dollars 2_000] else []) ++
  (if s.noSmokingSignPosted && !s.breaksPlaceBan then [dollars 2_000] else [])

/-- § 21-247(b): the person in control commits an offense by a "knowing or
intentional failure" to ask a person "known to be smoking" to put it out. -/
def controllerOffense (smokingProhibited knownSmoking asked knowingFailure : Bool) : Bool :=
  smokingProhibited && knownSmoking && !asked && knowingFailure

/-- § 21-244(a)–(c): the duties of the person in control of a public place or
place of employment: signs where smoking is prohibited, signs at every
entrance, and no ashtrays. -/
def signDutiesMet (signsWhereProhibited signsAtEntrances ashtraysRemoved : Bool) : Bool :=
  signsWhereProhibited && signsAtEntrances && ashtraysRemoved

/-- § 21-238(b): "An employer shall communicate this prohibition to all
prospective employees upon their application for employment." -/
def employerNoticeDuty (applicantsTold applicants : Nat) : Bool := applicantsTold == applicants

/-! ## 7. Article X: idling -/

/-- § 21-303(1): the kind of engine. -/
inductive IdlingEngine where
  | heavyDutyDiesel | liquefiedOrCompressedNaturalGas | other
  deriving DecidableEq, Repr

/-- § 21-302: "an owner or operator". -/
inductive IdlingParty where
  | owner | operator
  deriving DecidableEq, Repr

/-- The facts §§ 21-301 to 21-303 turn on. -/
structure Truck where
  /-- "gross vehicle weight rating of more than 14,000 pounds" -/
  gvwrLb : Nat
  /-- "four or more wheels in contact with the ground" -/
  wheels : Nat
  /-- "is required to be registered under the Texas Transportation Code" -/
  registrationRequired : Bool := true
  /-- military, emergency or law enforcement, or METRO for health and safety -/
  excludedUse : Bool := false
  /-- "vehicles being actively loaded or unloaded" -/
  beingLoaded : Bool := false
  /-- consecutive minutes the primary propulsion engine idled while not in motion -/
  idleMinutes : Nat
  /-- (1) 2008 or later engine certified at no more than this many grams of NOx
  an hour when idling, if any -/
  certifiedNoxGramsPerHour : Option Nat := none
  /-- (1) "heavyduty diesel engine or liquefied or compressed natural gas engine" -/
  engine : IdlingEngine := .heavyDutyDiesel
  /-- (2) forced to remain motionless by traffic -/
  stuckInTraffic : Bool := false
  /-- (3) heat or air conditioning for passengers in commercial or public
  passenger transportation or transit -/
  passengerComfort : Bool := false
  /-- (4) armored vehicle guarded while being loaded or unloaded -/
  armoredGuarded : Bool := false
  /-- (5)–(9) the other listed uses -/
  otherException : Bool := false
  /-- who is charged -/
  charged : IdlingParty := .operator
  /-- (10) "rented or leased to a person that operates the vehicle and is not
  employed by the owner" -/
  rentedToNonEmployee : Bool := false
  /-- (11) sleeper berth rest; miles to the nearest facility with available
  external connections, if any -/
  sleeperBerth : Bool := false
  milesToConnections : Option Nat := none
  deriving Repr

/-- § 21-301 "Motor vehicle". -/
def Truck.isMotorVehicle (t : Truck) : Bool :=
  decide (14_000 < t.gvwrLb) && decide (4 ≤ t.wheels) && t.registrationRequired &&
  !t.excludedUse && !t.beingLoaded

/-- § 21-303 (1)–(11). (10) excuses "The owner" of the rented vehicle, not the
person operating it. -/
def Truck.excepted (t : Truck) : Bool :=
  (t.engine != .other &&
    match t.certifiedNoxGramsPerHour with | some g => decide (g ≤ 30) | none => false) ||
  (t.charged == .owner && t.rentedToNonEmployee) ||
  t.stuckInTraffic ||
  (t.passengerComfort && decide (t.idleMinutes ≤ 30)) ||
  t.armoredGuarded || t.otherException ||
  (t.sleeperBerth &&
    match t.milesToConnections with | some m => decide (2 < m) | none => true)

/-- § 21-302: "idle for more than five consecutive minutes when the motor
vehicle is not in motion". -/
def Truck.offense (t : Truck) : Bool :=
  t.isMotorVehicle && decide (5 < t.idleMinutes) && !t.excepted

/-- § 21-304(a): "a fine of not less than $500.00 nor more than $1,000.00 for
each violation. Each day ... shall constitute a separate offense." -/
def idlingFineRange : Cents × Cents := (dollars 500, dollars 1_000)

/-! ## 8. Statements and proofs -/

/-! ### Article I -/

/-- § 21-8 and § 21-62 carry the § 1-6 fine: $500 a day; three days, $1,500. -/
example : medicalExamOffenseMax 3 = dollars 1_500 ∧ encampmentMaxFine 3 = dollars 1_500 := by decide

/-- A $40 vaccine with a $25 scheduled fee costs $65. -/
example : travelVaccineFee (dollars 40) (dollars 25) = dollars 65 := by decide

/-- With $9 million spent in each of three years, the fund keeps $3 million;
of a $5 million balance, $2 million may be moved. -/
example : labFundTransferable (dollars 5_000_000) 0 (dollars 9_000_000) (dollars 9_000_000)
    (dollars 9_000_000) = dollars 2_000_000 := by decide

/-- The insurance minimum is a floor; a waiver dispenses with it. -/
example : internMayStart false true (dollars 299_999) = false ∧
    internMayStart false true (dollars 300_000) = true ∧
    internMayStart true false 0 = true := by decide

/-- A bar at 55 percent alcohol: a bar for § 21-17, not for § 21-236. -/
theorem bar_definitions_differ :
    isBar21_17 55 = true ∧ isBar ⟨55, 0, 45⟩ = false := by decide

/-- A machine in a bar is lawful; in a store, unlawful; in a workplace closed to
the public, lawful only if no employee is under 18. -/
example : Vending.offense { place := .bar } = false := by decide
example : Vending.offense { place := .other } = true := by decide
example : Vending.offense
    { place := .workplace, employerPermits := true, employeesOnly := true,
      youngestEmployeeAge := 17 } = true := by decide
example : Vending.offense
    { place := .workplace, employerPermits := true, employeesOnly := true,
      youngestEmployeeAge := 18 } = false := by decide
/-- A machine in storage is not a "cigarette vending machine". -/
example : Vending.offense { place := .other, notSetUp := true } = false := by decide
example : vendingMaxFine = dollars 500 := by decide

/-! ### Article III -/

/-- Goods too large for the three-foot cube in any dimension make an
encampment even with no tent or stove. -/
example : Camp.offense { unauthorized := true, goods := (40, 10, 10), publicPlace := true } = true := by
  decide
example : Camp.offense { unauthorized := true, goods := (36, 36, 36), publicPlace := true } = false := by
  decide

/-- Goods of more than 27 cubic feet (46,656 cubic inches) never fit. -/
theorem big_goods_never_fit (l w h : Nat) (hv : 46_656 < l * w * h) :
    fitsInCube l w h = false := by
  unfold fitsInCube
  by_cases hl : l ≤ 36 <;> by_cases hw : w ≤ 36 <;> by_cases hh : h ≤ 36 <;> simp [hl, hw, hh]
  have := Nat.mul_le_mul (Nat.mul_le_mul hl hw) hh
  omega

/-- Every case where § 21-63 allows an arrest is one where it allows a
citation: the arrest conditions add to the citation conditions. -/
theorem arrest_implies_citation (e : Encounter) (h : e.mayArrest = true) : e.mayCite = true := by
  simp only [Encounter.mayArrest, Encounter.mayCite] at *
  cases hw : e.warned <;> cases ht : e.reasonableTimeNoCompliance <;> simp_all

/-- No warning, no citation and no arrest. -/
theorem no_warning_no_enforcement (e : Encounter) (h : e.warned = false) :
    e.mayCite = false ∧ e.mayArrest = false := by
  simp [Encounter.mayCite, Encounter.mayArrest, h]

/-- If outreach found no need, the officer may arrest after warning, time and
assessment. -/
example : Encounter.mayArrest ⟨true, true, true, true, true, true, true, false⟩ = true := by decide

/-- Outreach came, found an immediate need and directed the person, who accepted:
none of (c)(3) a.–c. exists, so no arrest. Had outreach not come, a. would. -/
example : Encounter.mayArrest ⟨true, true, true, true, true, true, false, false⟩ = false ∧
    Encounter.mayArrest ⟨true, true, true, true, true, false, false, false⟩ = true := by decide

/-- Chapter 32 governs over Article III even when less restrictive. -/
example : governsOverArticleIII 32 false = true ∧ governsOverArticleIII 28 false = false := by decide

/-! ### Article VI, Division 2 -/

/-- Exactly 500,000 gallons a day is in no § 21-166(a)(7) bracket. -/
theorem sewage_bracket_gap : sewageBracket 500_000 = none := by decide

/-- Every other capacity is in a bracket. -/
theorem sewage_bracket_elsewhere (g : Nat) (h : g ≠ 500_000) : (sewageBracket g).isSome := by
  unfold sewageBracket
  split
  · rfl
  · split
    · rfl
    · split
      · rfl
      · split
        · rfl
        · omega

/-- The used-car and emissions brackets cover every case they should. -/
theorem emissions_bracket_covers (lb : Nat) (h : 2_000 ≤ lb) : (emissionsBracket lb).isSome := by
  unfold emissionsBracket
  split <;> (try split) <;> (try split) <;> simp_all <;> omega

theorem used_lot_bracket_covers (v : Nat) (h : 0 < v) : (usedLotBracket v).isSome := by
  unfold usedLotBracket
  split <;> (try split) <;> (try split) <;> simp_all <;> omega

/-- Six meters are bracket 1 however many nozzles each carries; a seventh
meter moves the site to bracket 2. -/
example : gasBracket [3, 3, 3, 3, 3, 3] = some 1 ∧ gasBracket [1, 1, 1, 1, 1, 1, 1] = some 2 := by
  decide

/-- Dry cleaners: 5, 6, 10 and 11 employees. -/
example : (dryCleanerBracket 5, dryCleanerBracket 6, dryCleanerBracket 10, dryCleanerBracket 11) =
    (1, 2, 2, 3) := by decide

/-- A site that dispensed exactly 10,000 gallons in a month fails the first
sentence of § 21-162(b) and is not excluded by the second. -/
theorem ten_thousand_gallons_split :
    gasDefenseFirstSentence [9_000, 10_000] = false ∧
    gasExcludedSecondSentence [9_000, 10_000] = false := by decide

/-- Outside that boundary the sentences agree: if no month was exactly 10,000,
the defense holds exactly when the site is not excluded. -/
theorem gas_sentences_agree (ms : List Nat) (h : ∀ m ∈ ms, m ≠ 10_000) :
    gasDefenseFirstSentence ms = !gasExcludedSecondSentence ms := by
  induction ms with
  | nil => rfl
  | cons m ms ih =>
    have hm := h m (List.mem_cons_self ..)
    have ih := ih (fun x hx => h x (List.mem_cons_of_mem _ hx))
    simp only [gasDefenseFirstSentence, gasExcludedSecondSentence, List.all_cons, List.any_cons] at *
    rw [ih]
    by_cases hlt : m < 10_000
    · have : ¬ 10_000 < m := by omega
      simp [hlt, this]
    · have : 10_000 < m := by omega
      simp [hlt, this]

/-- The two fine ranges meet at $1,000; a repeat violator's least fine is the
first offender's greatest. -/
theorem air_ranges_meet : (airFineRange false).2 = (airFineRange true).1 := by decide

/-- These fines exceed $500 and § 21-162 states no mental state, so § 1-6(b)
requires knowledge. -/
example : knowledgeRequired (airFineRange false).2 false = true := by decide

/-- Thirty days without a registration, after a prior conviction: up to $60,000. -/
example : airMaxTotal true 30 = dollars 60_000 := by decide

/-- Body shops: on the last-antecedent reading a shop emitting half a ton is a
"facility"; on the other reading it is not. -/
theorem ton_clause_matters :
    Facility.covered ⟨.bodyShop, 1_000, false, false⟩ = true ∧
    Facility.coveredIfTonAppliesToAll ⟨.bodyShop, 1_000, false, false⟩ = false := by decide

/-- A state or federal facility is never covered. -/
theorem state_facility_exempt (f : Facility) (h : f.stateOrFederal = true) : f.covered = false := by
  simp [Facility.covered, h]

/-- A registration issued 1 March 2024 is valid on 28 February 2025 and not on
1 March 2025. -/
example : registrationValid (date 2024 3 1) (date 2025 2 28) = true ∧
    registrationValid (date 2024 3 1) (date 2025 3 1) = false := by decide

/-- § 21-166(b): five facilities with fees 50, 400, 100, 300, 200 pay the four
highest, 1,000, not 1,050. -/
example : premisesFee [dollars 50, dollars 400, dollars 100, dollars 300, dollars 200] = dollars 1_000 := by
  decide
example : premisesFee [dollars 100, dollars 200] = dollars 300 := by decide

/-! ### Article VI, Division 3 -/

/-- Only on the broad reading (an expansion is an "existing operation"), which
§§ 21-167 and 21-170 rule out, would § 21-168's second and third sentences give
opposite answers for an expansion of an existing operation. -/
theorem expansion_readings_conflict :
    secondSentenceRequires .expansionOfExisting = true ∧
    thirdSentenceExemptsBroad .expansionOfExisting = true := by decide

/-- On the narrow reading modelled, only existing operations (and temporary
demolition crushing) escape the location rules. -/
example : locationRulesApply .expansionOfExisting false = true ∧
    locationRulesApply .existing false = false ∧ locationRulesApply .new true = false := by decide

/-- A designated area half residential bars a permit; 49 percent does not. -/
example : Surroundings.locationOk ⟨false, 50, false⟩ = false ∧
    Surroundings.locationOk ⟨false, 49, false⟩ = true := by decide

/-- Under compliant notice the protest period closes by day 25, before the
director's day-30 deadline for a preliminary approval. -/
theorem protest_closes_before_decision_deadline (n : CrushNotice) (h : n.compliant = true) :
    protestCloses n ≤ 25 ∧ protestCloses n < decisionDeadline := by
  simp only [CrushNotice.compliant, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [protestCloses, decisionDeadline]
  omega

/-- When the paper runs after the letters go out, the period runs from
publication: mailed day 3, published day 7, closes day 22. -/
example : protestCloses ⟨1, 30, 4, 8, 10, 7, 3⟩ = 22 := by decide

/-- A sign three by eight feet is too small. -/
example : CrushNotice.compliant ⟨1, 30, 3, 8, 10, 7, 10⟩ = false := by decide

/-- Ten days of unpermitted crushing: up to $20,000, at least $5,000. -/
example : crushMaxTotal 10 = dollars 20_000 ∧ perDay crushFineRange.1 10 = dollars 5_000 := by decide

/-! ### Article VIII -/

/-- The certificate fee follows the higher of the state fee and the § 191.0045
amount. -/
theorem certificate_fee_at_least (a b : Cents) : a ≤ certificateFee a b ∧ b ≤ certificateFee a b :=
  ⟨Nat.le_max_left a b, Nat.le_max_right a b⟩

/-- Three expedited copies pay the expedited fee once. -/
example : requestCost 3 (dollars 23) (dollars 22) (dollars 1) (dollars 10) 0 true =
    3 * dollars 24 + dollars 10 := by decide

/-- One birth certificate at a $22 state fee, $1 preservation and the $2 birth
fee is $25, and a birth search adds the $2 to the search fee. -/
example : requestCost 1 (dollars 22) (dollars 22) (dollars 1) (dollars 10) 0 false (dollars 2) =
    dollars 25 ∧ searchFeesUpFront (dollars 22) (dollars 2) = dollars 24 := by decide

/-- A found record: the search fee counts toward the copy; not found: kept. -/
example : dueAfterSearch true (dollars 20) (dollars 23) = dollars 3 ∧
    dueAfterSearch false (dollars 20) (dollars 23) = 0 := by decide

example : forwardedInTime 9 = true ∧ forwardedInTime 10 = false := by decide

/-! ### Article IX -/

/-- No establishment is both a tobacco bar and a retail tobacco store, so the
§ 21-242(4) and (5) exemptions never meet. -/
theorem tobacco_bar_not_retail_store (r : Revenue) (a : Bool) :
    !(isTobaccoBar r a && isRetailTobaccoStore r) = true := by
  simp only [isTobaccoBar, isBar, isRetailTobaccoStore]
  by_cases h1 : 60 ≤ r.alcohol <;> by_cases h2 : r.alcohol + r.other ≤ 40 <;> simp_all <;> omega

/-- A tobacco bar has under 20 percent of revenue from anything but alcohol
and tobacco. -/
theorem tobacco_bar_little_else (r : Revenue) (h100 : r.alcohol + r.tobacco + r.other = 100)
    (h : isTobaccoBar r true = true) : r.other < 20 := by
  simp only [isTobaccoBar, isBar, Bool.and_eq_true, decide_eq_true_eq, and_true] at h
  omega

/-- Hotels: 35 of 100 rooms may be smoking rooms; 36 may not. -/
example : (Exemption.hotelRoom 35 100 true true).holds = true ∧
    (Exemption.hotelRoom 36 100 true true).holds = false := by decide

/-- The § 21-242 exemptions reach only §§ 21-237 and 21-238: an exempt hotel
room still may not be smoked in once a "No Smoking" sign is posted (§ 21-243). -/
example : SmokeSpot.prohibited
    { enclosedPublicPlace := true,
      exemption := .hotelRoom 10 100 true true } = false := by decide
example : SmokeSpot.prohibited
    { enclosedPublicPlace := true, noSmokingSignPosted := true,
      exemption := .hotelRoom 10 100 true true } = true := by decide

/-- 25 feet from a door is within the rule; 26 is not; a restaurant patio is
outside it at any distance. -/
example : SmokeSpot.prohibited { feetFromOpening := some 25 } = true ∧
    SmokeSpot.prohibited { feetFromOpening := some 26 } = false ∧
    SmokeSpot.prohibited { feetFromOpening := some 3, restaurantOutdoorSeating := true } = false := by
  decide

/-- Smoking in a plaza 10 feet from a building entrance breaks § 21-237.1 and
§ 21-241, with caps of $500 and $2,000. -/
theorem plaza_near_door_two_caps :
    SmokeSpot.fineCaps { plaza := true, feetFromOpening := some 10 } = [dollars 500, dollars 2_000] := by
      decide

/-- A properly signed plaza carries only § 21-237.1's $500; a signed restaurant,
one $2,000 cap; a signed exempt hotel room, § 21-243's. -/
example : SmokeSpot.fineCaps { plaza := true, noSmokingSignPosted := true } = [dollars 500] ∧
    SmokeSpot.fineCaps { enclosedPublicPlace := true, noSmokingSignPosted := true } = [dollars 2_000] ∧
    SmokeSpot.fineCaps
      { enclosedPublicPlace := true, noSmokingSignPosted := true,
        exemption := .hotelRoom 10 100 true true } = [dollars 2_000] := by decide

/-- The § 21-247 fine can reach $2,000 and § 21-247(a) states no mental state,
so § 1-6(b) asks for knowledge; § 21-247(b) states its own ("knowing or
intentional"). -/
example : knowledgeRequired (dollars 2_000) false = true ∧ knowledgeRequired (dollars 2_000) true = false := by
  decide

example : controllerOffense true true false true = true ∧ controllerOffense true true true true = false := by
  decide

/-! ### Article X -/

/-- Five minutes is allowed; six is not. -/
example : Truck.offense { gvwrLb := 30_000, wheels := 10, idleMinutes := 5 } = false := by decide
example : Truck.offense { gvwrLb := 30_000, wheels := 10, idleMinutes := 6 } = true := by decide

/-- A pickup of 14,000 pounds is outside the article. -/
example : Truck.offense { gvwrLb := 14_000, wheels := 4, idleMinutes := 60 } = false := by decide

/-- A bus may idle for passengers' comfort up to 30 minutes, not 31. -/
example : Truck.offense
    { gvwrLb := 30_000, wheels := 6, idleMinutes := 30,
      passengerComfort := true } = false := by decide
example : Truck.offense
    { gvwrLb := 30_000, wheels := 6, idleMinutes := 31,
      passengerComfort := true } = true := by decide

/-- A driver resting in a sleeper berth within two miles of available
connections has no excuse; three miles away, he does. -/
example : Truck.offense
    { gvwrLb := 30_000, wheels := 18, idleMinutes := 60, sleeperBerth := true,
      milesToConnections := some 2 } = true := by decide
example : Truck.offense
    { gvwrLb := 30_000, wheels := 18, idleMinutes := 60, sleeperBerth := true,
      milesToConnections := some 3 } = false := by decide

/-- § 21-303(4) never matters: every vehicle it would excuse is "being loaded
or unloaded" and so not a "motor vehicle" under § 21-301. -/
theorem armored_exception_vacuous (t : Truck) (h : t.beingLoaded = true) :
    t.offense = false ∧ ({ t with armoredGuarded := false }).offense = false := by
  simp [Truck.offense, Truck.isMotorVehicle, h]

/-- A certified clean engine (30 g NOx an hour) may idle; 31 g may not. -/
example : Truck.offense
    { gvwrLb := 30_000, wheels := 6, idleMinutes := 20,
      certifiedNoxGramsPerHour := some 30 } = false := by decide
example : Truck.offense
    { gvwrLb := 30_000, wheels := 6, idleMinutes := 20,
      certifiedNoxGramsPerHour := some 31 } = true := by decide

/-- (1) reaches diesel and natural gas engines, not others. -/
example : Truck.offense
    { gvwrLb := 30_000, wheels := 6, idleMinutes := 20,
      certifiedNoxGramsPerHour := some 20, engine := .other } = true := by decide

/-- A vehicle not required to be registered is not a "motor vehicle". -/
example : Truck.offense
    { gvwrLb := 30_000, wheels := 6, idleMinutes := 10,
      registrationRequired := false } = false := by decide

/-- A rented truck: the owner is excused, the renter who idles it is not. -/
example : Truck.offense
    { gvwrLb := 30_000, wheels := 6, idleMinutes := 20, rentedToNonEmployee := true } = true := by
  decide
example : Truck.offense
    { gvwrLb := 30_000, wheels := 6, idleMinutes := 20, rentedToNonEmployee := true,
      charged := .owner } = false := by decide

/-- A State crushing site without a permit breaks no part of Article VI. -/
example : CrushConduct.offense ⟨true, false, false, false, true⟩ = false ∧
    CrushConduct.offense ⟨true, false, false, false, false⟩ = true := by decide

/-- Three days of idling: $1,500 to $3,000. -/
example : perDay idlingFineRange.1 3 = dollars 1_500 ∧ perDay idlingFineRange.2 3 = dollars 3_000 := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def tonClause : OpenQuestion where
  sections := [(.HS, "382.002")]
  question := "Houston Code § 21-161: does 'that emits one ton per year or more' qualify \
    every listed facility (body shops, dry cleaners, gasoline sites, sewage plants, used car \
    lots) or only 'any facility or source as those terms are defined in the Texas Clean Air Act'?"
  assumed := "Only the last item (`Facility.covered`); the other reading is \
    `Facility.coveredIfTonAppliesToAll` (`ton_clause_matters`)."

def idlingDefensesBurden : OpenQuestion where
  sections := [(.LG, "217.042")]
  question := "Houston Code § 21-303 is headed 'Affirmative defenses' but says § 21-302 does \
    'not apply' to the listed vehicles. Must the defendant prove them, or the city disprove them?"
  assumed := "They are modelled as exceptions to the offense (`Truck.excepted`); the burden \
    is not modelled."

def lateApprovalFinality : OpenQuestion where
  sections := [(.LG, "217.042")]
  question := "Houston Code §§ 21-171(e), 21-175(a): when the director issues a preliminary \
    approval after the protest period has closed, on what day does it become final?"
  assumed := "Not modelled; `protest_closes_before_decision_deadline` shows the case arises."

def signSecondOffense : OpenQuestion where
  sections := [(.LG, "217.042")]
  question := "Houston Code §§ 21-243, 21-244(a), 21-247: is smoking where § 21-244(a) \
    requires a 'No Smoking' sign a second violation, of § 21-243, beside that of the section \
    that prohibits smoking there?"
  assumed := "No: § 21-243 counts only where the sign is the sole prohibition \
    (`SmokeSpot.fineCaps`)."

def stateCrushingSite : OpenQuestion where
  sections := [(.HS, "382.002")]
  question := "Houston Code § 21-161(b): does 'This article shall not be applicable to a \
    facility that is owned and operated by the State of Texas or the United States' reach a \
    concrete crushing site under Division 3?"
  assumed := "Yes: the site is a 'facility' and the exclusion covers all of Article VI \
    (`CrushConduct.offense`)."

theorem tonClause_settled : Settled tonClause := sorry
theorem signSecondOffense_settled : Settled signSecondOffense := sorry
theorem stateCrushingSite_settled : Settled stateCrushingSite := sorry
theorem idlingDefensesBurden_settled : Settled idlingDefensesBurden := sorry
theorem lateApprovalFinality_settled : Settled lateApprovalFinality := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch21Health
