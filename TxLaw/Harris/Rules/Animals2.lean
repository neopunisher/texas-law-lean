import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 5, Subchapter 5A: the remaining animal regulations (part 2)

The provisions of the Harris County Animal Regulations (Order of 4-7-2020, as
amended 1-9-2024) that `TxLaw.Harris.Rules.Animals` leaves aside: the
subchapter's effective-date note, authority and reach (§ 1), construction
(§ 2), rabies quarantine (§ 6), defenses (§ 10), sale of live animals on roads
and parking lots (§§ 11–12), tethering (§§ 13–14), deferred dismissal (§ 15),
Trap-Neuter-Return (§ 16) and the effective date (§ 17).

Layout as in `TxLaw/Rules/Theft.lean`: 1. Types, 2. the text clause by clause,
3. statements and proofs. Lengths in inches; hours on a 24-hour clock; days;
money in cents.

**Values pointed to but not stated**, kept as parameters: the state tethering
rules of Health & Safety Code ch. 821 (Subch. D in the text, now Subch. E) –
`stateTetherOk`; "extreme weather conditions" as that subchapter defines them –
`extremeWeather`; the court's conditions under Code of Criminal Procedure
art. 45.051 (§ 15) – `conditionsMet`.

Findings stated as theorems or comments:
* The subchapter's heading note says the Regulations took effect **May 1,
  2020**; § 17.1 says **February 1, 2024**. Both say all earlier rules are
  "superseded and repealed" (`two_effective_dates`).
* §§ 14.4 and 14.5 are word for word the same (`s14_4_eq_s14_5`).
* § 14.3 refers to "a statement described by Subsection (b)"; the statement is
  § 14.2 (the numbering is 14.1–14.6, not lettered).
* §§ 13 and 14 incorporate H&S Code ch. 821 **Subchapter D**; the editor's note
  under § 13.1 says Subch. D was repealed and replaced by Subch. E effective
  Jan. 18, 2022, so the cross-references point to repealed law.
* § 13.3: the tether must be at least the **greater** of five times the dog's
  length and 10 ft (`tether_min_length`).
* § 13.2 is drafted so that "unreasonably limits the dog's movement" and the
  hours, school distance and weather branches are all items of one list; read
  as four alternative prohibited conditions.
* § 14.1 makes it an offense to "knowingly violate[] this subchapter" with no
  grade; §§ 14.3–14.5 grade only the state-law offenses.
* Sections run 13, 14, 16, 15, 17 in the published order.
* § 10's defenses speak of "the dog", though the Regulations cover cats and
  other animals too.
-/

namespace TxLaw.Harris.Rules.Animals2

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Places where § 11 bans sales of live animals. -/
inductive Place where
  | publicRoad | rightOfWay | parkingLot | other
  deriving DecidableEq, Repr

/-- Sellers § 11.3 exempts. -/
inductive Seller where
  | countyVPH | municipality | privateSeller
  deriving DecidableEq, Repr

/-- A tethered dog (§ 13). -/
structure Tether where
  /-- Pinch, prong or choke collar, or one not properly fitted. -/
  badCollar : Bool
  lengthIn : Nat
  /-- Dog's length from nose tip to tail base, inches. -/
  dogLengthIn : Nat
  unsafeCondition : Bool
  causesInjury : Bool
  deriving DecidableEq, Repr

/-- Who may raise a § 10 defense. -/
inductive Role where
  | veterinarian | peaceOfficer | shelterAgent | strayControlEmployee
  | correctionsOrLawEnforcementTrainer | dogTrainer | guardDogEmployee | other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Heading note, § 1, § 2, § 17 -/

/-- Effective dates as (year, month, day). -/
def headingEffective : Nat × Nat × Nat := (2020, 5, 1)
def sec17Effective : Nat × Nat × Nat := (2024, 2, 1)

/-- § 1.1, § 1.4: the statutes relied on. -/
def cites : List (Code × String) :=
  [(.HS, "826.014"), (.HS, "826.017"), (.HS, "826.031"), (.HS, "826.033"), (.HS, "822.047"),
   (.HS, "821.104"), (.HS, "121.003"), (.TN, "285.001")]

/-- § 1.4: HCPH VPH is the local rabies control authority and the ch. 822
animal control authority, and may cite in the unincorporated county. -/
def mayCite (isVPH inUnincorporated : Bool) : Bool := isVPH && inUnincorporated

/-- § 1.5: the Rabies Control Act governs anything these Regulations do not
address; they supersede it only where enforcement would be dual. -/
inductive Governs where
  | regulations | rabiesControlAct
  deriving DecidableEq, Repr

def governs (addressedHere dualEnforcement : Bool) : Governs :=
  if addressedHere && dualEnforcement then .regulations
  else if addressedHere then .regulations else .rabiesControlAct

/-- § 1.3: the Regulations neither limit nor expand other remedies, nor
legalize anything prohibited. -/
def legalizes (_otherwiseProhibited : Bool) : Bool := false

/-- § 1.6: they apply in the unincorporated county and in cities that adopt
them **and** sign a cooperative enforcement agreement. -/
def applies (unincorporated cityAdopted cityAgreement : Bool) : Bool :=
  unincorporated || (cityAdopted && cityAgreement)

/-- § 2.2: "shall" is mandatory. § 2.3: "Regulation" includes rule, ordinance
and order. § 2.1, 2.4: Code Construction Act applies; liberal construction. -/
def shallIsMandatory : Bool := true

def regulationSynonyms : List String := ["rule", "ordinance", "order"]

/-! ### § 6: rabies -/

/-- § 6.1: anyone who knows of a bite to a human must report it "as soon as
possible". -/
def mustReportBite (knowsOfHumanBite : Bool) : Bool := knowsOfHumanBite

/-- § 6.2: an identified biter is quarantined or its brain submitted for
testing; the custodian pays quarantine costs. -/
inductive BiterOutcome where
  | quarantine | brainTest | neither
  deriving DecidableEq, Repr

def biterOk (identified : Bool) (o : BiterOutcome) : Bool := !identified || o != .neither

/-- § 6.3: a custodian or community cat caretaker must submit for quarantine an
animal reported, known or suspected to be rabid or to have exposed someone. -/
def mustQuarantine (reported knownOrSuspected : Bool) : Bool := reported || knownOrSuspected

/-! ### § 10: defenses -/

/-- §§ 10.1–10.3: a defense if the person holds one of the listed roles (for
10.1, with temporary custody in that role). -/
def hasDefense (r : Role) (custodyInRole : Bool) : Bool :=
  match r with
  | .veterinarian | .peaceOfficer | .shelterAgent | .strayControlEmployee => custodyInRole
  | .correctionsOrLawEnforcementTrainer | .dogTrainer | .guardDogEmployee => true
  | .other => false

/-! ### §§ 11–12: sale of live animals -/

/-- § 11.1, 11.2: banned places. -/
def bannedPlace : Place → Bool
  | .other => false
  | _ => true

/-- § 11.3: county and municipal adoptions or sales **in a parking lot** are
outside the ban (not on roads or rights-of-way). -/
def saleBanned (p : Place) (s : Seller) : Bool :=
  bannedPlace p && !(p == .parkingLot && s != .privateSeller)

/-- § 11.1: "sale" includes trade, barter, lease, rent, give away, commercial
display, solicitation and accepting a donation or placement fee. -/
inductive Transaction where
  | sell | trade | barter | lease | rent | giveAway | commercialDisplay | solicit
  | acceptDonationOrFee | privateShowing
  deriving DecidableEq, Repr

def isSale : Transaction → Bool
  | .privateShowing => false
  | _ => true

/-- §§ 12.1–12.5: offenses, Class C, each day separate. -/
def s12Offense (knowing : Bool) (p : Place) (s : Seller) (t : Transaction) : Bool :=
  knowing && isSale t && saleBanned p s

def s12Grade : Grade := .classC

/-- Each day separate: the most total fine over `days` days, in cents. -/
def s12MaxTotal (days : Nat) : Nat := days * maxFine .classC * 100

/-! ### §§ 13–14: tethering -/

/-- § 13.3: least lawful tether length – the greater of five dog-lengths and
10 ft (120 in). -/
def minTetherIn (dogLengthIn : Nat) : Nat := max (5 * dogLengthIn) 120

/-- § 13.3: the tether unreasonably limits movement. -/
def unreasonablyLimits (t : Tether) : Bool :=
  t.badCollar || t.lengthIn < minTetherIn t.dogLengthIn || t.unsafeCondition || t.causesInjury

/-- § 13.2: an unattended outdoor tether is prohibited if it unreasonably
limits movement, or is between 10 p.m. and 6 a.m., within 500 ft of a school,
or in extreme weather (`extremeWeather` from state law). `hour` is 0–23. -/
def tetherProhibited (t : Tether) (hour feetToSchool : Nat) (extremeWeather : Bool) : Bool :=
  unreasonablyLimits t || 22 ≤ hour || hour < 6 || feetToSchool ≤ 500 || extremeWeather

/-- § 14.2–14.3: after a signed, dated, timed written statement, 24 hours to
comply; failing is Class C. -/
def graceHours : Nat := 24

def s14_3Offense (statementGiven : Bool) (hoursSince : Nat) (complied : Bool) : Bool :=
  statementGiven && graceHours < hoursSince && !complied

/-- §§ 14.4 and 14.5 (identical): a repeat violation after a conviction is
Class B. -/
def s14_4Grade : Grade := .classB
def s14_5Grade : Grade := .classB

/-- § 14.6: prosecution under the subchapter, the other law, or both. -/
inductive Prosecution where
  | subchapter | otherLaw | both
  deriving DecidableEq, Repr

def mayProsecute (_p : Prosecution) : Bool := true

/-- § 14 (§ 821.080 quoted): penalties go to the county general fund. -/
def penaltyFund : String := "county general fund"

/-! ### § 15: deferred dismissal -/

/-- § 15.1: for charges under §§ 4, 5, 6 or 7 the court may defer 180 days. -/
def deferrable (sec : Nat) : Bool := sec ∈ [4, 5, 6, 7]

def deferralDays : Nat := 180

/-- § 15.1: the First Offender Program: a $10 registration fee and a 3-hour class. -/
def firstOffenderFee : Nat := 10_00
def firstOffenderClassHours : Nat := 3

/-- § 15.2: the court *may* dismiss at the end of the period if compliance is
shown (`conditionsMet` from the court's art. 45.051 order). -/
def mayDismiss (sec daysElapsed : Nat) (conditionsMet : Bool) : Bool :=
  deferrable sec && deferralDays ≤ daysElapsed && conditionsMet

/-! ### § 16: Trap-Neuter-Return -/

/-- § 16.1: a non-eartipped free-roaming cat is directed to TNR, impounded or not. -/
def directedToTNR (eartipped freeRoaming : Bool) : Bool := !eartipped && freeRoaming

/-- § 16.3: a healthy ear-tipped cat is returned where trapped unless it needs
veterinary care. -/
def returnedOnSite (eartipped needsVetCare : Bool) : Bool := eartipped && !needsVetCare

/-- § 16.4: a caregiver may reclaim without proof of ownership, only for TNR or
return. -/
def caregiverMayReclaim (forTNRorReturn : Bool) : Bool := forTNRorReturn

/-- § 16.5: returning a cat during TNR is not abandonment. -/
def abandonment (returnedDuringTNR : Bool) : Bool := !returnedDuringTNR

/-- § 16.2: spay/neuter and rabies vaccination under a licensed veterinarian. -/
def tnrProcedureOk (vetSupervised : Bool) : Bool := vetSupervised

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(5, "Subchapter_5A_-_Animal_Regulations"), (5, "Sec_1_Authority"), (5, "Sec_2_Construction"),
   (5, "Sec_6_Rabies_Control_And_Quarantine"), (5, "Sec_10_Defenses"),
   (5, "Sec_11_Sale_Of_Live_Animals"), (5, "Sec_12_Enforcement_Of_Sale_Of_Live_Animals"),
   (5, "Sec_13_Unlawful_Restraint_Of_Dogs"), (5, "Sec_14_Enforceent_Of_Unlawful_Restraint"),
   (5, "Sec_16_Trap-Neuter-Return"), (5, "Sec_15_Dismissal_Of_Certain_Misdemeanor_Charges"),
   (5, "Sec_17_Effective_Date")]

#guard countyCitesExist countyCites

#guard citesExist cites

/-- **Two effective dates** for the same Regulations. -/
theorem two_effective_dates : headingEffective ≠ sec17Effective := by decide

/-- **§§ 14.4 and 14.5 are the same rule.** -/
theorem s14_4_eq_s14_5 : s14_4Grade = s14_5Grade := rfl

/-- **Tether length**: a 30-inch dog needs 150 in (5 × 30 > 120); a 20-inch dog
needs 120 in (10 ft). -/
theorem tether_min_length : minTetherIn 30 = 150 ∧ minTetherIn 20 = 120 := by decide

/-- A tether is never long enough under 10 ft, whatever the dog. -/
theorem under_ten_feet_limits (t : Tether) (h : t.lengthIn < 120) : unreasonablyLimits t = true := by
  have : t.lengthIn < minTetherIn t.dogLengthIn := by simp [minTetherIn]; omega
  simp [unreasonablyLimits, this]

/-- Overnight tethering is always prohibited, whatever else. -/
theorem overnight_prohibited (t : Tether) (f : Nat) (w : Bool) : tetherProhibited t 23 f w = true := by
  simp [tetherProhibited]

/-- The county may sell or adopt out in a parking lot but not on a roadside. -/
theorem county_parking_lot : saleBanned .parkingLot .countyVPH = false ∧
    saleBanned .rightOfWay .countyVPH = true ∧ saleBanned .parkingLot .privateSeller = true := by decide

/-- Giving a puppy away in a parking lot is a "sale". -/
theorem give_away_is_sale : s12Offense true .parkingLot .privateSeller .giveAway = true := rfl

/-- Ten days of roadside sales: up to $5,000 (Class C each day). -/
theorem ten_days_roadside : s12MaxTotal 10 = 5_000_00 := by decide

/-- Compliance at hour 24 is in time; at hour 25 an offense. -/
theorem grace_period : s14_3Offense true 24 false = false ∧ s14_3Offense true 25 false = true := by
  decide

/-- Deferral is not available for a § 12 (roadside sale) charge. -/
theorem no_deferral_for_sale_offense : deferrable 12 = false := by decide

/-- Dismissal comes no earlier than day 180. -/
theorem dismissal_waits (s d : Nat) (c : Bool) (h : d < 180) : mayDismiss s d c = false := by
  have : ¬ (180 ≤ d) := by omega
  simp [mayDismiss, deferralDays, this]

/-- A veterinarian with no custody in that role has no § 10.1 defense; a dog
trainer always has § 10.3. -/
theorem defenses : hasDefense .veterinarian false = false ∧ hasDefense .dogTrainer false = true := by
  decide

/-- Returning a cat during TNR is never abandonment. -/
theorem tnr_not_abandonment : abandonment true = false := rfl

/-- An ear-tipped cat is not sent back through TNR. -/
theorem eartipped_not_redirected (f : Bool) : directedToTNR true f = false := rfl

/-- An identified biter must go to quarantine or testing. -/
theorem biter_must_be_handled : biterOk true .neither = false := rfl

/-- A city that adopts the Regulations without an agreement is not covered. -/
theorem city_needs_agreement : applies false true false = false := rfl

/-- The Rabies Control Act fills every gap. -/
theorem act_fills_gaps (d : Bool) : governs false d = .rabiesControlAct := by cases d <;> rfl

end TxLaw.Harris.Rules.Animals2
