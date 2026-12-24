import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 40, Articles XIV–XVII: network facilities
# franchises, alleys, sitting and lying on sidewalks, and sidewalk and roadway
# obstructions

Written from the printed code (Supplement No. 92), §§ 40-331 to 40-378. Written out:
the network facilities franchise requirement and its exemptions (§§ 40-331, 40-333,
40-334), the annual fee, its late interest "compounded daily" and the 30-day
notices (§ 40-335), the 24-hour and 15-day notices of § 40-336, back fees for
unauthorized use (§ 40-337); the alley rules: scope (§ 40-340), the 75 percent
petition and the width rules (§ 40-342), the 51 and 100 percent acceptance
petitions (§ 40-342.1), the permit and bond (§§ 40-344, 40-345), private access
(§ 40-346); the sitting and lying ban, its hours, defenses and warning
(§ 40-352), the petition to designate an area (§ 40-353) and the ten-day notice
of rules (§ 40-354); and the obstruction article: peak hours and the general
permit (§ 40-361), inspectors (§ 40-361.2), the offense and its sixteen defenses
(§ 40-362), the 15-day inactivity limit (§ 40-363), public work (§ 40-365), the
fine (§ 40-367), the fee split and general-permit lane rules (§ 40-371), the
ten-business-day application (§ 40-372), review (§ 40-373), insurance (§ 40-375),
emergencies (§ 40-376), posting (§ 40-377) and abatement (§ 40-378).

What the text leaves open. The theorems named record only this file's own lists,
numbers and definitions; what another section says, or does not say, is read from
its text and is not proved:

* **"An emergency as defined in section 40-376".** § 40-362(b)(16) makes an
  emergency a defense "as defined in section 40-376"; § 40-376 defines nothing,
  and "Emergency" is defined in § 40-361 (`emergency_defined_elsewhere`). Read
  as pointing to § 40-361's definition and § 40-376's procedure, the defense
  works; § 40-376(b) gives it again, limited to the time before a permit
  application is due or denied.
* **"Street function authorized under section 40-27".** § 40-362(b)(8) excuses
  a street function so authorized; § 40-27 authorizes nothing, though its (f)
  refers to a city authorization under Transportation Code § 552.0071(a)
  (`defense_8_listed`).
* **Posting "in accordance with the regulations issued under section 40-365".**
  § 40-377(a) points to § 40-365 (public work); the article's regulations are
  issued under § 40-366. § 40-365(c) does order regulations, but only for public
  employees' coordination (`posting_rules_cross_reference`).
* **"No work ... on any excavation".** § 40-375(b), copied from § 40-147(b),
  bars work "on any excavation" while proof of insurance is missing; read
  literally, an obstruction that is not an excavation may go on uninsured,
  although its permit is void by the first sentence (`uninsured_obstruction_reading`).
* **"Above the age of 18 years old".** A designation petition needs 100 citizens
  "each of whom was above the age of 18 years old when signing" (§ 40-353(c)(3)).
  On the day of an 18th birthday the signer is 18, and "above" may exclude
  them; both readings are modelled (`age_18_readings`).
* **Fees add up.** § 40-371(4)'s 85 and 15 percent shares make 100, and a fee in
  whole dollars splits without loss (`fee_split_adds_up`).
* **Width rules agree.** § 40-342(c) needs ten feet of right-of-way and paves
  eight feet below 15 and twelve from 15: the paving always fits the
  right-of-way (`alley_paving_fits`).

Choices, each marked "**A choice:**" where made: "within N days" includes day N;
"Between the hours of 7:00 a.m. and 11:00 p.m." includes both ends; holidays are
an input; a § 1-2 calendar year is counted by `plusYears`; the general-permit
lane minimums hold at peak too where § 40-371(3)a does not bar the work.

Not modelled: the policy and administration provisions (§§ 40-332, 40-341,
40-342.2, 40-361.1, 40-364, 40-366); the paving drawing (§ 40-343); hearings
(§ 40-368); metered parking permits under Chapter 26 (§ 40-374); the boundaries
of the designated areas (§ 40-351), given as an input. Judgment standards
("bona fide public purpose", "significant impediment", "substantially
inconvenience", "reasonably required to address an emergency") are Bool inputs.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch40TelecomAlleysObstructions

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 40-331 excludes services under Local Government Code chapter 283 and
Utilities Code chapter 66; § 40-361 defines a utility by chapter 283; the
release in § 40-372(10) defers to § 283.057. -/
def cites : List (Code × String) := [(.LG, "283.057"), (.LG, "283.001"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["1-2", "40-331", "40-333", "40-334", "40-335", "40-336", "40-337", "40-340", "40-342",
   "40-342.1", "40-344", "40-345", "40-346", "40-351", "40-352", "40-353", "40-354",
   "40-361", "40-361.2", "40-362", "40-363", "40-365", "40-367", "40-371", "40-372",
   "40-373", "40-375", "40-376", "40-377", "40-378"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Article XIV: network facilities franchises -/

/-- § 40-331: facilities "solely used to provide services under Chapter 283 ...
or ... Chapter 66" are not network facilities. § 40-334(a): network facilities
for a private or commercial purpose need a franchise; (c): not for one engaged
"solely in resale" or unbundled elements, "provided that the applicable network
facilities franchise covers the network facilities involved and the person does
not own or operate any network facilities in the public way"; (d): not for a
provider already specifically franchised. -/
structure ProviderFacts where
  solelyCh283OrCh66 : Bool := false
  privateOrCommercial : Bool := true
  resellerOnly : Bool := false
  /-- the applicable franchise covers the facilities resold over -/
  resaleCovered : Bool := true
  ownsFacilitiesInWay : Bool := true
  alreadyFranchised : Bool := false
  franchise : Bool := false
  deriving Repr

def franchiseOffense (p : ProviderFacts) : Bool :=
  !p.solelyCh283OrCh66 && p.privateOrCommercial &&
    !(p.resellerOnly && p.resaleCovered && !p.ownsFacilitiesInWay) &&
    !p.alreadyFranchised && !p.franchise

/-- § 40-334(c): "No facility shall be located, operated or used in any public
way in a manner not expressly stated in the network facilities franchise." A
franchise holder's use outside its terms. -/
def useInUnstatedManner (holdsFranchise statedInFranchise : Bool) : Bool :=
  holdsFranchise && !statedInFranchise

/-- § 40-335(c): fees are due on "the payment date", 1 January; late fees "incur
interest ... at the rate of twelve percent per annum, compounded daily".
Balance in cents after `days` days late, each day adding 12/36500 of the
balance, rounded down. **A choice:** a 365-day year and rounding down. -/
def lateBalance (principal : Cents) : Nat → Cents
  | 0 => principal
  | n + 1 => let b := lateBalance principal n; b + b * 12 / 36500

/-- Simple interest for comparison. -/
def simpleBalance (principal : Cents) (days : Nat) : Cents := principal + principal * 12 * days / 36500

/-- § 40-335(e)(1): the city told of any lease "within 30 days"; (e)(2): customers
told "within 30 days of the acquisition". A deadline after the event. -/
def thirtyDayNoticeOk (eventDay noticeDay : Nat) : Bool := noticeDay ≤ eventDay + 30

/-- § 40-335(b): records are subject to inspection "upon 30 days advance written
notice". A minimum notice before the inspection. -/
def recordsInspectionNoticeOk (noticeDay inspectionDay : Nat) : Bool := noticeDay + 30 ≤ inspectionDay

/-- § 40-336(4)c.: emergency repairs reported "within 24 hours following the
commencement"; (4)e.: a lost licence reported "within 15 days"; (10):
inspections "upon 24 hour written notice". Hours. -/
def emergencyRepairNoticeOk (hoursAfterStart : Nat) : Bool := hoursAfterStart ≤ 24
def licenseLossNoticeOk (daysAfter : Nat) : Bool := daysAfter ≤ 15
def inspectionNoticeOk (hoursBefore : Nat) : Bool := 24 ≤ hoursBefore

/-- § 40-336(4)d.: "The city is not required to grant any permit or approval ...
unless and until all fees due and payable ... have been paid in full." While fees
are unpaid the city may refuse; the clause neither forbids a grant nor, once they
are paid, requires one. -/
def mayWithholdForUnpaidFees (feesPaid : Bool) : Bool := !feesPaid

/-- § 40-336(3): the franchise fee includes permit and inspection fees; "no
additional fees shall be charged". -/
def additionalPermitFee : Cents := 0

/-- § 40-337: one using the way without consent is "liable for all fees ...
dating back to the inception of such use". Annual fee, years of use. -/
def backFees (annualFee : Cents) (yearsOfUse : Nat) : Cents := annualFee * yearsOfUse

/-! ## 2. Article XV: alleys -/

/-- § 40-340(b): the article does not apply to alleys "platted, dedicated, and/or
constructed subsequent to September 19, 1982", or conforming to Chapter 42. -/
def alleyArticleApplies (after19820919 chapter42 : Bool) : Bool := !after19820919 && !chapter42

/-- § 40-342(a)(2): a petition "signed by at least 75 percent of the property
owners abutting such alley". -/
def improvementPetitionOk (signers owners : Nat) : Bool := 3 * owners ≤ 4 * signers

/-- § 40-342(c): (1) "A minimum right-of-way width of ten feet"; (2) 20 feet or
less, one-way and connecting two streets; (5) paving width 12 feet for 15 feet
of right-of-way or more, 8 feet below. Feet. -/
def alleyPavingWidth (row : Nat) : Nat := if 15 ≤ row then 12 else 8

def alleyOneWay (row : Nat) : Bool := row ≤ 20

def alleyImprovable (row : Nat) (connectsTwoStreets : Bool) : Bool :=
  10 ≤ row && (!alleyOneWay row || connectsTwoStreets)

/-- § 40-342(b)(4): utilities unlikely to need the paving disturbed "within the
succeeding five years". -/
def utilityHorizonYears : Nat := 5

/-- § 40-342.1(e): acceptance petition by "51% of all persons owning property
abutting the alley" if dedicated by plat or instrument, "100%" if not. -/
def acceptancePetitionOk (dedicated : Bool) (signers owners : Nat) : Bool :=
  if dedicated then 100 * signers ≥ 51 * owners else signers ≥ owners

/-- § 40-342.1(h): after a denial, no new application "for at least one year",
unless waived. § 1-2 "Year, month": "year" means a calendar year. **A choice:**
`plusYears`, so a denial on 29 February runs to 28 February. -/
def reapplicationAllowed (deniedDay today : Day) (waived : Bool) : Bool :=
  waived || decide (plusYears deniedDay 1 ≤ today)

/-- § 40-342.1(i): the owner of private property "(other than property owned by
private utilities)" encroaching into the alley removes it "within 30 days
following acceptance". -/
def encroachmentLate (acceptedDay today : Nat) (removed : Bool) (privateUtilityOwned : Bool := false) :
    Bool :=
  !privateUtilityOwned && !removed && acceptedDay + 30 < today

/-- § 40-344, § 40-345: improving an alley for public use needs a permit and the
§ 40-59 bond or § 40-60 deposit first; § 40-346(f): no bond for private access. -/
def alleyWorkLawful (forPublicUse permit bondOrDeposit : Bool) : Bool :=
  !forPublicUse || (permit && bondOrDeposit)

/-- § 40-346(c)(5): signs, "which election may be made in the applicant's sole
discretion", must be of a size, color, wording and printing "approved by the city
engineer", "posted at both sides of the street entrance", and state that the
alley "is being used for private access and is not maintained by the city". -/
structure AlleySigns where
  approvedByCityEngineer : Bool
  atBothSidesOfEntrance : Bool
  statesPrivateNotCityMaintained : Bool
  deriving DecidableEq, Repr

/-- § 40-346(c): private access needs fee ownership of abutting land, a § 40-86
driveway permit, drainage kept off neighbors and carried to the street, and, if
signs are posted (`some`), signs that meet (c)(5). -/
def privateAccessOk (feeOwner drivewayPermit noRunoffOntoNeighbors drainsToStreet : Bool)
    (signs : Option AlleySigns := none) : Bool :=
  feeOwner && drivewayPermit && noRunoffOntoNeighbors && drainsToStreet &&
    match signs with
    | none => true
    | some s => s.approvedByCityEngineer && s.atBothSidesOfEntrance && s.statesPrivateNotCityMaintained

/-! ## 3. Article XVI: sitting and lying on sidewalks -/

/-- § 40-351: the area kinds. The CBD, the East Downtown and East End areas, and
designated areas with § 40-354 rules are banned at all hours; other designated
areas from 7 a.m. to 11 p.m. -/
inductive Area where
  | allHours | daytimeOnly | undesignated
  deriving DecidableEq, Repr

/-- § 40-352(a)(2), (b)(2): "Between the hours of 7:00 a.m. and 11:00 p.m."
Minute of the day. **A choice:** both ends included. -/
def sitBanned (a : Area) (minute : Nat) : Bool :=
  match a with
  | .allHours => true
  | .daytimeOnly => inWindow (hm 7 0) (hm 23 0) minute
  | .undesignated => false

/-- § 40-352(c): the six affirmative defenses. -/
inductive SitDefense where
  | medicalEmergency | mobilityDevice | permittedCommerce | lawfulEvent | bench | waiting
  deriving DecidableEq, Repr

/-- § 40-352(d): the officer first warns; "an affirmative defense ... that any
person so notified promptly ceased". -/
def sitConviction (a : Area) (minute : Nat) (defenses : List SitDefense) (warned ceasedPromptly : Bool) :
    Bool :=
  sitBanned a minute && defenses.isEmpty && warned && !ceasedPromptly

/-- § 40-353(c)–(f): a designation petition: (c)(1) "Describe the proposed area by
street boundaries"; owners of 20 percent of the area; 100 adult resident
signers; signatures within 60 days; (c)(5) "Indicate that the signatories thereon
desire the area to be designated"; filed within 90 days of the first; hearing
within 45 days of filing; notice posted 14 days before. -/
structure Petition where
  describesStreetBoundaries : Bool
  asksForDesignation : Bool
  ownersAreaPct : Nat
  adultResidentSigners : Nat
  collectionDays : Nat
  daysFirstSignatureToFiling : Nat
  deriving Repr

def petitionOk (p : Petition) : Bool :=
  p.describesStreetBoundaries && p.asksForDesignation && 20 ≤ p.ownersAreaPct &&
    100 ≤ p.adultResidentSigners && p.collectionDays ≤ 60 && p.daysFirstSignatureToFiling ≤ 90

def designationHearingOk (filedDay noticeDay hearingDay : Nat) : Bool :=
  hearingDay ≤ filedDay + 45 && noticeDay + 14 ≤ hearingDay

/-- § 40-353(c)(3): "above the age of 18 years old", two readings. Age in whole years. -/
def adultInclusive (age : Nat) : Bool := 18 ≤ age
def adultStrict (age : Nat) : Bool := 18 < age

/-- § 40-354(c): the director "shall publish notice of the rules and regulations on
the city's website and post in affected locations at least 10 days prior to
enforcement". Both are needed; `none`: not done. -/
def rulesEnforceable (publishedDay postedDay : Option Nat) (today : Nat) : Bool :=
  match publishedDay, postedDay with
  | some published, some posted => published + 10 ≤ today && posted + 10 ≤ today
  | _, _ => false

/-! ## 4. Article XVII: sidewalk and roadway obstructions -/

/-- § 40-361 "Peak traffic hours": on major collectors, major thoroughfares and
in the CBD, Monday to Friday, "6:00 a.m. to 9:00 a.m. and 4:00 p.m. to 7:00 p.m.",
excepting holidays on which city offices close, other than Veterans' Day.
Weekday 0 = Monday. **A choice:** both ends included. -/
def peakHours (majorStreetOrCBD : Bool) (weekday minute : Nat) (officeHoliday veteransDay : Bool) :
    Bool :=
  majorStreetOrCBD && weekday < 5 && (!officeHoliday || veteransDay) &&
    (inWindow (hm 6 0) (hm 9 0) minute || inWindow (hm 16 0) (hm 19 0) minute)

/-- § 40-361 "General permit": obstructions "less than 24 hours", not "at the
same location for more than seven consecutive days". -/
def generalPermitUseOk (hours consecutiveDays : Nat) : Bool := hours < 24 && consecutiveDays ≤ 7

/-- § 40-361.2(a): mobility inspectors issue citations but "shall not have the
power of arrest". -/
inductive Enforcer where
  | mobilityInspector | peaceOfficer
  deriving DecidableEq, Repr

def mayArrest : Enforcer → Bool
  | .mobilityInspector => false
  | .peaceOfficer => true

/-- § 40-362(b): the defenses, by number. (16) is "An emergency as defined in
section 40-376". -/
def obstructionDefenses : List Nat := List.range' 1 16

/-- § 40-362(a), (c): an obstruction without a permit is an offense unless a
defense applies, and a defense requires compliance with the official's rules. -/
def obstructionOffense (permit : Bool) (defense : Option Nat) (rulesComplied : Bool) : Bool :=
  !permit && match defense with
    | some n => !(obstructionDefenses.contains n && rulesComplied)
    | none => true

/-- § 40-363(a): no "period of 15 consecutive days or more during which the work
site is inactive", unless (b) force majeure or a stop order. -/
def inactivityViolation (inactiveDays : Nat) (excused : Bool) : Bool := 15 ≤ inactiveDays && !excused

/-- § 40-365(d): the traffic engineer "may issue a permit to a city department
necessary to perform departmental functions without requiring a permit fee,
release and indemnity provisions or evidence of insurance". Whether the engineer
may leave them out; nothing obliges the engineer to. -/
def permitConditionsWaivable (cityDepartment neededForDepartmentalFunctions : Bool) : Bool :=
  cityDepartment && neededForDepartmentalFunctions

/-- § 40-367(a): "a fine of not less than $200.00 nor more than $500.00"; (b): each
day of a continuing violation separate. Cents. -/
def obstructionFineRange (days : Nat) : Cents × Cents := (perDay (dollars 200) days, perDay (dollars 500) days)

/-- § 40-371(1): weekly fees, "not ... prorated for obstructions lasting less than
a full week", per lane, per hundred block "or portion thereof". Nothing is owed by
an applicant "exempt from paying a fee under city contract, ... franchise
agreement, or federal, state or local statutes or other applicable laws", and
§ 40-376(a): "Permit fees are waived for the duration of the emergency
obstruction." -/
def obstructionFee (weeklyRate : Cents) (days lanes hundredBlocks : Nat) (exempt : Bool := false)
    (emergency : Bool := false) : Cents :=
  if exempt || emergency then 0 else weeklyRate * ((days + 6) / 7) * lanes * hundredBlocks

/-- § 40-371(3): what a general permit allows. a.: not "during peak traffic hours in
the CBD and other high vehicle occupancy and transit corridors" (`corridor`); b.:
not below "two driving lanes in the CBD"; c.: outside it, not below "one lane in
each direction on roadways with four or more lanes, and not less than one lane on
two-lane roadways"; d.: not "in conflict with special events or parades"; e.: no
CBD sidewalk impairment. `openByDirection` has the lanes left open, one entry for
each direction the roadway carries. **A choice:** the minimums of c. also hold at
peak outside the CBD and the corridors, though c. speaks of off-peak hours. -/
def generalPermitLanesOk (inCBD corridor peak : Bool) (lanesTotal : Nat) (openByDirection : List Nat)
    (sidewalkInCBD eventConflict : Bool) : Bool :=
  !sidewalkInCBD && !eventConflict && !(peak && (inCBD || corridor)) &&
  (if inCBD then 2 ≤ openByDirection.sum
   else if 4 ≤ lanesTotal then !openByDirection.isEmpty && openByDirection.all (1 ≤ ·)
   else 1 ≤ openByDirection.sum)

/-- § 40-371(4): "85 percent ... to the transportation special revenue fund" and
"15 percent ... to the police special services fund". -/
def feeSplit (revenue : Cents) : Cents × Cents := (revenue * 85 / 100, revenue * 15 / 100)

/-- § 40-372: apply "at least ten business days before", unless the traffic
engineer approves less; (14) a schedule "if the work will occur for more than 14 days". -/
def applicationTimely (businessDaysBefore : Nat) (shorterApproved : Bool) : Bool :=
  shorterApproved || 10 ≤ businessDaysBefore

def scheduleRequired (workDays : Nat) : Bool := 14 < workDays

/-- § 40-373(a)–(b): issue unless incomplete or materially untruthful, avoidable by other
methods, or the inconvenience outweighs the benefit; not in peak hours if a
practicable alternative exists, unless mobility is unaffected. -/
def obstructionPermitIssuable (complete materiallyUntruthful avoidable inconvenienceOutweighs peak
    alternative mobilityUnaffected : Bool) : Bool :=
  complete && !materiallyUntruthful && !avoidable && !inconvenienceOutweighs &&
    (!peak || !alternative || mobilityUnaffected)

/-- § 40-375(a): "$100,000.00 for property damage, per occurrence, ...
$250,000.00, per person, and $500,000.00, per occurrence, for bodily injury";
"with an endorsement for any liability assumed under this article"; "a provision
designating the city as an additional insured"; 15 days' notice of cancellation.
Cents. -/
def obstructionInsuranceOk (property perPerson perOccurrence : Cents) (noticeDays : Nat)
    (assumedLiabilityEndorsed cityAdditionalInsured : Bool) : Bool :=
  dollars 100_000 ≤ property && dollars 250_000 ≤ perPerson && dollars 500_000 ≤ perOccurrence &&
    15 ≤ noticeDays && assumedLiabilityEndorsed && cityAdditionalInsured

/-- § 40-375(b): lapsed cover voids the permit; "No work may be performed on any
excavation" while proof is not on file. -/
def permitValidInsurance (coverMaintained : Bool) : Bool := coverMaintained
def workBarredLiteral (isExcavation proofOnFile : Bool) : Bool := isExcavation && !proofOnFile

/-- § 40-376(a): an emergency obstruction needs no permit "unless work continues
longer than 24 hours"; (b): the defense lasts only "pending the timely submission"
and fails "if the application is denied". -/
def emergencyExcused (hours : Nat) (applicationFiled denied : Bool) : Bool :=
  !denied && (hours ≤ 24 || applicationFiled)

/-- § 40-377(b): "it shall be presumed that no permit existed unless the permit is posted". -/
def presumedPermit (permit posted : Bool) : Bool := permit && posted

/-- § 40-378: items of "apparent value of $100.00 or more", not perishable, are
stored "for a period of 30 days". Dollars. -/
def mustStore (value : Nat) (perishable identifiableOwner : Bool) : Bool :=
  identifiableOwner && 100 ≤ value && !perishable

/-! ## 5. Statements and proofs -/

/-- § 40-334: a reseller owning nothing in the way needs no franchise; a provider
with fiber in the way and no franchise commits the offense. -/
example : franchiseOffense { resellerOnly := true, ownsFacilitiesInWay := false } = false := by decide
example : franchiseOffense {} = true := by decide
/-- Resale over facilities no franchise covers is not exempt. -/
example : franchiseOffense { resellerOnly := true, resaleCovered := false, ownsFacilitiesInWay := false } =
    true := by decide
example : useInUnstatedManner true false = true ∧ useInUnstatedManner true true = false := by decide

/-- § 40-335(b): inspection the day after notice is too soon; on day 30 it is not. -/
example : recordsInspectionNoticeOk 0 1 = false ∧ recordsInspectionNoticeOk 0 30 = true ∧
    thirtyDayNoticeOk 0 30 = true ∧ thirtyDayNoticeOk 0 31 = false := by decide

/-- § 40-336(4)d.: unpaid fees excuse a refusal. -/
example : mayWithholdForUnpaidFees false = true ∧ mayWithholdForUnpaidFees true = false := by decide

/-- § 40-342.1(h): a denial on 1 March 2027 bars a new application until 1 March
2028, 366 days on. -/
example : reapplicationAllowed (date 2027 3 1) (date 2028 2 29) false = false ∧
    reapplicationAllowed (date 2027 3 1) (date 2028 3 1) false = true := by decide

/-- § 40-342.1(i): a private utility's structure need not be moved. -/
example : encroachmentLate 0 31 false = true ∧ encroachmentLate 0 31 false true = false := by decide

/-- § 40-346(c)(5): signs are optional, but a sign on one side only fails. -/
example : privateAccessOk true true true true = true ∧
    privateAccessOk true true true true (some ⟨true, false, true⟩) = false ∧
    privateAccessOk true true true true (some ⟨true, true, true⟩) = true := by decide

/-- § 40-353(c)(1): a petition with no street-boundary description fails. -/
example : petitionOk ⟨false, true, 20, 100, 60, 90⟩ = false ∧
    petitionOk ⟨true, false, 20, 100, 60, 90⟩ = false ∧
    petitionOk ⟨true, true, 20, 100, 60, 90⟩ = true := by decide

/-- § 40-354(c): published but never posted on site is not enforceable. -/
example : rulesEnforceable (some 0) none 10 = false ∧ rulesEnforceable (some 0) (some 0) 10 = true ∧
    rulesEnforceable (some 0) (some 1) 10 = false := by decide

/-- § 40-365(d): only a permit needed for departmental functions can be waived. -/
example : permitConditionsWaivable true true = true ∧ permitConditionsWaivable true false = false := by
  decide

/-- § 40-373(a)(1): a materially untruthful application is refused though complete. -/
example : obstructionPermitIssuable true true false false false false false = false ∧
    obstructionPermitIssuable true false false false false false false = true := by decide

/-- § 40-375(a): the limits alone are not enough without the city as additional
insured. -/
example : obstructionInsuranceOk (dollars 100_000) (dollars 250_000) (dollars 500_000) 15 true false =
      false ∧
    obstructionInsuranceOk (dollars 100_000) (dollars 250_000) (dollars 500_000) 15 true true =
      true := by decide

set_option maxRecDepth 100000 in
/-- § 40-335(c): $10,000 late for a year at 12 percent compounded daily comes to
$11,272.80 (rounding down each day), $72.80 more than simple interest. -/
theorem compound_interest_year :
    lateBalance 10_000_00 365 = 1_127_280 ∧ simpleBalance 10_000_00 365 = 1_120_000 := by decide

/-- Compounding never yields less than the principal. -/
theorem late_balance_grows (p n : Nat) : p ≤ lateBalance p n := by
  induction n with
  | zero => exact Nat.le_refl p
  | succ n ih => show p ≤ lateBalance p n + lateBalance p n * 12 / 36500; omega

/-- § 40-337: five years of unauthorized use at $20,000 a year: $100,000 in back fees. -/
example : backFees 20_000_00 5 = 100_000_00 := by decide

/-- § 40-342(a)(2): 3 of 4 owners is 75 percent; 2 of 3 is not. -/
example : improvementPetitionOk 3 4 = true ∧ improvementPetitionOk 2 3 = false := by decide

/-- § 40-342.1(e): 51 of 100 owners for a dedicated alley; for an undedicated
one, 99 of 100 is not enough. -/
example : acceptancePetitionOk true 51 100 = true ∧ acceptancePetitionOk true 50 100 = false ∧
    acceptancePetitionOk false 99 100 = false := by decide

/-- § 40-342(c): the paving width never exceeds a lawful right-of-way. -/
theorem alley_paving_fits (row : Nat) (h : 10 ≤ row) : alleyPavingWidth row ≤ row := by
  unfold alleyPavingWidth; split <;> omega

/-- A 12-foot alley must be one-way and connect two streets; 25 feet need not. -/
example : alleyImprovable 12 false = false ∧ alleyImprovable 12 true = true ∧
    alleyImprovable 25 false = true ∧ alleyImprovable 9 true = false := by decide

/-- § 40-352: lying down at 3 a.m. is lawful in a daytime-only area and not in the CBD. -/
example : sitBanned .daytimeOnly (hm 3 0) = false ∧ sitBanned .allHours (hm 3 0) = true := by decide

/-- § 40-352(c)–(d): waiting for a bus, or stopping promptly after the warning,
defeats a conviction. -/
example : sitConviction .allHours 600 [.waiting] true false = false ∧
    sitConviction .allHours 600 [] true true = false ∧
    sitConviction .allHours 600 [] true false = true := by decide

/-- No conviction without the warning. -/
theorem no_sit_conviction_without_warning (a : Area) (m : Nat) (ds : List SitDefense) (c : Bool) :
    sitConviction a m ds false c = false := by
  simp [sitConviction]

/-- § 40-353: a petition filed day 0 is heard by day 45; notice by day 31. -/
example : designationHearingOk 0 31 45 = true ∧ designationHearingOk 0 32 45 = false ∧
    designationHearingOk 0 0 46 = false := by decide

/-- § 40-353(c)(3): a signer of exactly 18 counts on one reading and not the other. -/
theorem age_18_readings : adultInclusive 18 = true ∧ adultStrict 18 = false := by decide

/-- § 40-361: 8 a.m. Monday on a major thoroughfare is peak; on Veterans' Day too;
on another city holiday not. -/
example : peakHours true 0 (hm 8 0) false false = true ∧ peakHours true 0 (hm 8 0) true true = true ∧
    peakHours true 0 (hm 8 0) true false = false ∧ peakHours true 5 (hm 8 0) false false = false := by
  decide

/-- § 40-362(b)(16) cites § 40-376 for a definition of "emergency"; § 40-361 is
the section that defines it. The statement checks only that both are among the
sections read and that there are sixteen defenses; what either section contains
is read from the text, not proved. -/
theorem emergency_defined_elsewhere :
    houstonCites.contains "40-361" = true ∧ houstonCites.contains "40-376" = true ∧
    obstructionDefenses.length = 16 := by decide

/-- § 40-362(b)(8), which cites § 40-27 for a "street function" authorization, is
among the defenses. That § 40-27 authorizes no function is read from its text,
not proved. -/
theorem defense_8_listed : obstructionDefenses.contains 8 = true := by decide

/-- A defense helps only with the official's rules complied with. -/
example : obstructionOffense false (some 5) true = false ∧ obstructionOffense false (some 5) false = true ∧
    obstructionOffense false none true = true ∧ obstructionOffense true none false = false := by decide

/-- § 40-363: 14 idle days are allowed; 15 are not, unless excused. -/
example : inactivityViolation 14 false = false ∧ inactivityViolation 15 false = true ∧
    inactivityViolation 30 true = false := by decide

/-- § 40-367: a five-day obstruction: $1,000 to $2,500. -/
example : obstructionFineRange 5 = (dollars 1_000, dollars 2_500) := by decide

/-- § 40-371(1): an 8-day closure of one lane over a block and a half pays for two
weeks and two blocks. -/
example : obstructionFee 100_00 8 1 2 = 400_00 := by decide

/-- §§ 40-371, 40-376(a): an exempt applicant and an emergency obstruction pay
nothing. -/
example : obstructionFee 100_00 3 1 1 false true = 0 ∧ obstructionFee 100_00 3 1 1 true = 0 ∧
    obstructionFee 100_00 3 1 1 = 100_00 := by decide

/-- § 40-371(4): the shares add to the whole for revenue in whole dollars. -/
theorem fee_split_adds_up (d : Nat) : (feeSplit (100 * d)).1 + (feeSplit (100 * d)).2 = 100 * d := by
  show 100 * d * 85 / 100 + 100 * d * 15 / 100 = 100 * d
  omega

/-- § 40-371(3): a general permit cannot take a CBD lane at peak, nor leave a
four-lane road with one direction closed outside the CBD, even with two lanes
open the other way; a two-lane road keeps one. -/
example : generalPermitLanesOk true false true 4 [2, 1] false false = false ∧
    generalPermitLanesOk false false false 4 [2, 0] false false = false ∧
    generalPermitLanesOk false false false 4 [1, 1] false false = true ∧
    generalPermitLanesOk false false false 2 [1, 0] false false = true := by decide

/-- a. and d.: not at peak on a transit corridor outside the CBD, and never across
a parade. -/
example : generalPermitLanesOk false true true 4 [1, 1] false false = false ∧
    generalPermitLanesOk false false false 4 [1, 1] false true = false := by decide

/-- § 40-372: nine business days is late without approval. -/
example : applicationTimely 9 false = false ∧ applicationTimely 9 true = true := by decide

/-- § 40-375(b): read literally, an uninsured obstruction that is not an
excavation is not barred by the second sentence, though its permit is void. -/
theorem uninsured_obstruction_reading :
    workBarredLiteral false false = false ∧ permitValidInsurance false = false := by decide

/-- § 40-377(a) points to § 40-365 for posting rules; the regulations section is
§ 40-366, which this file does not write out (it only authorizes rules). The
statement checks only which of the two this file reads. -/
theorem posting_rules_cross_reference :
    houstonCites.contains "40-365" = true ∧ houstonCites.contains "40-366" = false := by decide

/-- § 40-376: 20 hours of emergency work are excused; 30 hours without an
application are not; a denied application ends the defense. -/
example : emergencyExcused 20 false false = true ∧ emergencyExcused 30 false false = false ∧
    emergencyExcused 30 true true = false := by decide

/-- § 40-378: a $99 cone is not stored; a $100 barricade with an owner is. -/
example : mustStore 99 false true = false ∧ mustStore 100 false true = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def emergencyCrossRef : OpenQuestion where
  sections := [(.LG, "283.001")]
  question := "Houston Code § 40-362(b)(16): does 'an emergency as defined in section \
    40-376' mean the § 40-361 definition, applied by the § 40-376 procedure?"
  assumed := "Yes; the defense is modelled as defense (16), subject to § 40-376(b)."

def adultAge : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 40-353(c)(3): does 'above the age of 18 years old' include \
    a signer who is exactly 18?"
  assumed := "Both readings are modelled (`adultInclusive`, `adultStrict`)."

def calendarYear : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 1-2, 40-342.1(h): when a calendar year runs from a \
    29 February, does it end on 28 February or on 1 March?"
  assumed := "On 28 February (`plusYears`)."

def peakLaneMinimum : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 40-371(3)c: outside the CBD and the corridors named in a., \
    do the lane minimums stated for off peak hours also bind at peak?"
  assumed := "Yes."

theorem calendarYear_settled : Settled calendarYear := sorry
theorem peakLaneMinimum_settled : Settled peakLaneMinimum := sorry
theorem emergencyCrossRef_settled : Settled emergencyCrossRef := sorry
theorem adultAge_settled : Settled adultAge := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch40TelecomAlleysObstructions
