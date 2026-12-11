import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 5, Subchapter 5A: impoundment, licences, dangerous dogs

A rules block for three parts of the county's animal regulations, written from
the county code text as downloaded (`data/derived/harris/text.jsonl`):

* **§ 4, Restraint and Impoundment** – the redemption fees of 4.11 (licensed
  animals) and 4.12 (unlicensed animals), the boarding fee "for each day or
  portion of day", and the three-working-day hold of 4.14–4.15 (set beside the
  ten-working-day hold for wild animals in Subchapter 5B, § 9J).
* **§ 5, Rabies Vaccination and License** – who must be licensed (5.1, 5.13),
  the fee schedule of 5.3–5.9, when a licence expires, the late fee of 5.11 and
  the veterinarian's processing charge of 5.14; with the two definitions of
  "currently vaccinated" from § 3.
* **§ 8, Regulations for Dangerous Dogs** – what registration needs (8.1), the
  deadlines of 8.1, 8.4 and 8.5, the leash and enclosure rules of 8.3, and the
  grade of the offense in § 9.1.

Three passes, as in `TxLaw.Rules.Theft`: 1. types, 2. the text clause by clause,
3. statements and proofs, then worked cases.

Units: money in cents (`$10.00` is `10_00`), ages in months, periods in days,
except the 48-hour attack notice (hours) and the boarding fee, which counts
"each day or portion of day" and so starts from hours.

Choices the text leaves open are named where they are made. The findings:

* 4.11(3), read literally, never applies to a licensed animal, so a licensed,
  unneutered animal impounded for the first time has no fee at all
  (`s4_11_literal_gap`). 4.11(3) also cites "subsection (a)" where the
  subsections are numbered, and 4.11(2) cites "subsection (1)".
* 4.12(1) and 4.12(2) both fit a neutered first-time animal, at $40 and $30
  (`s4_12_overlap`); and 4.12 has no clause for medical costs, which 4.11 has.
* 5.3 and 5.5 both fit a spayed animal, at $60 and $20 (`s5_3_and_5_5_overlap`).
* The $5 veterinarian's charge of 5.14 is more than the $2 senior fee it is to
  be taken out of (`vet_charge_can_exceed_fee`).
* "Currently vaccinated" has two definitions, and a dog with one 3-year shot
  given 13 months ago meets one and not the other (`st_not_hc`).
* The licence late fee starts after 60 days, the dangerous-dog late fee at 60
  days (`late_fee_boundaries_differ`).
* "not less than nine gauge chain link" can be read two opposite ways
  (`gauge_readings_disagree`).
* 5.11(b) speaks of the date a dog or cat "is first brought into the city", in
  a county regulation; 8.3 cites "Section 8.1(b)" though § 8.1 has no
  lettered subsections. Both are left as written.

Not modelled: impoundment authority and entry (4.3–4.9), fee waivers for
hardship (4.13, discretionary), quarantine (§ 6), tethering (§§ 13–14), the
first offender program (§ 15), and the wild animal rules of Subchapter 5B
beyond its holding period. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.Animals

open TxLaw.Rules
open TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- What §§ 4.11–4.12 ask about an impounded dog or cat. -/
structure Impounded where
  /-- Licensed by HCPH VPH: 4.11 if so, 4.12 if not. -/
  licensed : Bool := false
  /-- Earlier impoundments of this animal; `0` is "the first impoundment". -/
  priorImpoundments : Nat := 0
  /-- "neutered/spayed at the time of impoundment" -/
  neutered : Bool := false
  /-- "Currently Vaccinated-HC or Currently Vaccinated-ST" (4.11(1)) -/
  currentlyVaccinated : Bool := false
  /-- "wearing identification" (4.11(1)) -/
  wearingId : Bool := false
  /-- "a biting dog or cat" (4.11(6), 4.12(5)) -/
  biting : Bool := false
  /-- "pending a hearing or after the animal has been determined to be
  dangerous" (4.11(7), 4.12(6)) -/
  dangerous : Bool := false
  /-- Time impounded, in hours. -/
  hours : Nat := 0
  /-- "the cost of medical/surgical procedures performed ... during the impoundment" (4.11(9)) -/
  medicalCost : Cents := 0
  /-- "the cost of the license and vaccination for the animal" (4.12) -/
  licenseAndVaccinationCost : Cents := 0
  deriving DecidableEq, Repr

/-- The two licence terms of §§ 5.3–5.9. (The "Lifetime License" of § 3 and
5.10 is no longer issued under § 5 and has no fee.) -/
inductive Term where
  | oneYear | threeYear
  deriving DecidableEq, Repr

/-- What §§ 5.3–5.9 ask about a licence application. -/
structure LicenseApp where
  term : Term
  /-- "proof that the animal is spayed or neutered" -/
  altered : Bool := false
  /-- Age of the applicant, in years; 5.7–5.8 apply at 60 or older. -/
  ownerAgeYears : Nat := 30
  /-- 5.9: a certified assistance, hearing or seeing dog used by the applicant.
  5.9 also needs the dog to be sterilized: see `altered`. -/
  assistanceDog : Bool := false
  /-- A renewal rather than a first licence (matters only to 5.9). -/
  renewal : Bool := false
  deriving DecidableEq, Repr

/-- What § 5.13 asks about the animal and its stay in the county. -/
structure LicenseFacts where
  /-- Completed months of age. -/
  ageMonths : Nat
  /-- The custodian is an animal shelter (5.1 excludes them). -/
  shelter : Bool := false
  /-- `some n`: owned by a nonresident whose stay in the county will be `n` days. -/
  nonresidentStayDays : Option Nat := none
  /-- `some (b, a)`: brought in for a show, now `b` days before it or `a` days
  after the animal's participation (whichever applies; the other is 0). -/
  showDays : Option (Nat × Nat) := none
  /-- "licensed in a municipality located in Harris County" -/
  municipalLicense : Bool := false
  deriving DecidableEq, Repr

/-- A rabies vaccination history, for the definitions in § 3. -/
structure Vaccination where
  /-- Vaccinated "with and according to the label recommendations of a
  [USDA] approved vaccine". -/
  usdaPerLabel : Bool := true
  /-- Number of rabies vaccinations given. -/
  count : Nat
  daysSinceInitial : Nat
  daysSinceMostRecent : Nat
  /-- The most recent of at least two was given "using a vaccine with a
  3-year duration of immunity". -/
  latestIsThreeYear : Bool := false
  /-- The label's duration of immunity for the most recent vaccine, in days. -/
  labelDays : Nat
  deriving DecidableEq, Repr

/-- What § 8.1 needs before a dangerous dog is registered. -/
structure DangerousDogReg where
  feePaid : Cents
  sterilized : Bool := false
  /-- HCPH VPH or a licensed veterinarian "confirms in writing" the dog is past
  breeding age or that spaying or neutering is inadvisable. -/
  sterilizationExcused : Bool := false
  /-- Liability insurance or financial responsibility, in cents. -/
  insurance : Cents
  microchipReported : Bool := false
  enclosureApproved : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

### § 4.11: redeeming a licensed animal -/

/-- "if it is the first impoundment of the animal" -/
def firstImpoundment (a : Impounded) : Bool := a.priorImpoundments == 0

/-- 4.11(1): a $10.00 per day boarding fee and no impounding fee, for a first
impoundment of an animal that is currently vaccinated, licensed, wearing
identification and neutered/spayed. -/
def s4_11_1 (a : Impounded) : Bool :=
  firstImpoundment a && a.currentlyVaccinated && a.licensed && a.wearingId && a.neutered

/-- 4.11(2): $30.00, first impoundment, "neutered/spayed ... but does not meet
the other requirements set forth in subsection (1)". Read as: fails at least
one of them. -/
def s4_11_2 (a : Impounded) : Bool :=
  firstImpoundment a && a.neutered && !(a.currentlyVaccinated && a.licensed && a.wearingId)

/-- 4.11(3), literally: $40.00, first impoundment, and the animal "does not
meet any of the other requirements set forth in subsection (a)", that is, none
of the requirements of (1). -/
def s4_11_3_literal (a : Impounded) : Bool :=
  firstImpoundment a && !a.neutered && !a.currentlyVaccinated && !a.licensed && !a.wearingId

/-- 4.11(3) as this file reads it: a first impoundment that is not neutered.
**A choice**, made because the literal clause cannot apply under 4.11 (see
`s4_11_literal_gap`); it is the reading that leaves (1)–(3) covering every
first impoundment once (`s4_11_first_exactly_one`). -/
def s4_11_3 (a : Impounded) : Bool := firstImpoundment a && !a.neutered

/-- 4.11(4): $80.00, "the second impoundment of the animal" -/
def s4_11_4 (a : Impounded) : Bool := a.priorImpoundments == 1

/-- 4.11(5): $120.00, "the third or more impoundment of the animal" -/
def s4_11_5 (a : Impounded) : Bool := 2 ≤ a.priorImpoundments

/-- The impounding fee under 4.11(1)–(5), before 4.11(6). -/
def impoundFeeLicensed (a : Impounded) : Cents :=
  if s4_11_5 a then 120_00
  else if s4_11_4 a then 80_00
  else if s4_11_1 a then 0
  else if s4_11_2 a then 30_00
  else 40_00

/-! ### § 4.12: redeeming an unlicensed animal -/

/-- 4.12(1): $40.00, "if it is the first impoundment of the animal" -/
def s4_12_1 (a : Impounded) : Bool := firstImpoundment a

/-- 4.12(2): $30.00, "if it is the first impoundment of the animal and if the
dog or cat is neutered/spayed at the time of impoundment" -/
def s4_12_2 (a : Impounded) : Bool := firstImpoundment a && a.neutered

/-- 4.12(3): $80.00, the second impoundment -/
def s4_12_3 (a : Impounded) : Bool := a.priorImpoundments == 1

/-- 4.12(4): $120.00, the third or more -/
def s4_12_4 (a : Impounded) : Bool := 2 ≤ a.priorImpoundments

/-- The impounding fee under 4.12(1)–(4). **A choice:** where (1) and (2) both
apply (`s4_12_overlap`), the narrower (2) governs, matching 4.11(2). -/
def impoundFeeUnlicensed (a : Impounded) : Cents :=
  if s4_12_4 a then 120_00
  else if s4_12_3 a then 80_00
  else if s4_12_2 a then 30_00
  else 40_00

/-! ### Biting and dangerous animals, boarding, and the total -/

/-- 4.11(6), 4.12(5): "an additional $35.00 to the impounding fee for a biting
dog or cat". 4.11(7), 4.12(6) add nothing to the impounding fee for a dangerous
animal: "the applicable impounding fee". -/
def impoundFee (a : Impounded) : Cents :=
  (if a.licensed then impoundFeeLicensed a else impoundFeeUnlicensed a)
    + (if a.biting then 35_00 else 0)

/-- The daily boarding fee: $10.00, or "$12.00 per day or partial day" for a
biting animal (4.11(6), 4.12(5)) or one pending a hearing or found dangerous
(4.11(7), 4.12(6)). Both clauses name $12.00, so they are not added together. -/
def boardRate (a : Impounded) : Cents := if a.biting || a.dangerous then 12_00 else 10_00

/-- "each day or portion of day the dog or cat has been impounded". **A choice:**
a day is a 24-hour period from impoundment and any part of one counts in full;
the text does not say whether it means calendar days. -/
def boardDays (hours : Nat) : Nat := (hours + 23) / 24

/-- What the custodian pays to redeem the animal. 4.11 adds "the cost of
medical/surgical procedures" (4.11(9)); 4.12 adds "the cost of the license and
vaccination" instead. 4.12 says nothing of medical costs, and this follows it. -/
def redemptionCost (a : Impounded) : Cents :=
  impoundFee a + boardDays a.hours * boardRate a
    + (if a.licensed then a.medicalCost else a.licenseAndVaccinationCost)

/-! ### §§ 4.14–4.15: the holding period -/

/-- 4.14: "HCPH VPH shall keep all healthy unclaimed dogs and cats for a period
of three working days." 4.15 says the same of "any animal impounded". -/
def s4_14_holdWorkingDays : Nat := 3

/-- Subchapter 5B § 9J: wild or dangerous animals are kept "for a period of 10
working days". -/
def s5B_9J_holdWorkingDays : Nat := 10

/-- May an unclaimed dog or cat be adopted out, sold, transferred or euthanized
after `held` working days? 4.14 binds only "healthy" animals, and community
cats returned to where they came from "are not subject to the three-day hold".
(The same sentence says "three working days" and "three-day hold"; this reads
both as working days.) -/
def s4_14_mayDispose (held : Nat) (healthy communityCatReturned : Bool) : Bool :=
  communityCatReturned || !healthy || s4_14_holdWorkingDays ≤ held

/-! ### § 5: who must be licensed -/

/-- 5.1: a dog or cat "over three (3) months of age" must be licensed, unless
its custodian is an animal shelter. **A choice:** age is counted in completed
months, and "over three months" is read as having reached three months; then
5.1 and the exemption of 5.13(1) meet exactly (`s5_1_and_5_13_1_partition`). -/
def s5_1 (f : LicenseFacts) : Bool := !f.shelter && 3 ≤ f.ageMonths

/-- 5.13(1): "Any dog or cat under three (3) months of age." -/
def s5_13_1 (f : LicenseFacts) : Bool := f.ageMonths < 3

/-- 5.13(2): nonresidents "whose stay in this county will not exceed thirty (30) days" -/
def s5_13_2 (f : LicenseFacts) : Bool :=
  match f.nonresidentStayDays with
  | some n => n ≤ 30
  | none => false

/-- 5.13(3): in the county for a show, from "not more than seven (7) days
before" to "not more than seven (7) days after the animal's participation". -/
def s5_13_3 (f : LicenseFacts) : Bool :=
  match f.showDays with
  | some (before, after) => before ≤ 7 && after ≤ 7
  | none => false

/-- 5.13(4): "Dogs and cats licensed in a municipality located in Harris County." -/
def s5_13_4 (f : LicenseFacts) : Bool := f.municipalLicense

/-- Must the custodian license this animal? 5.1, less the exemptions of 5.13. -/
def mustBeLicensed (f : LicenseFacts) : Bool :=
  s5_1 f && !(s5_13_1 f || s5_13_2 f || s5_13_3 f || s5_13_4 f)

/-! ### § 5: licence fees

Each clause gives a fee when its conditions are met, `none` when not. -/

/-- 5.3: one-year vaccination, $60.00, one-year licence. -/
def s5_3 (l : LicenseApp) : Option Cents := if l.term = .oneYear then some 60_00 else none

/-- 5.4: three-year vaccination, $180, three-year licence. -/
def s5_4 (l : LicenseApp) : Option Cents := if l.term = .threeYear then some 180_00 else none

/-- 5.5: one-year, spayed or neutered, $20. -/
def s5_5 (l : LicenseApp) : Option Cents :=
  if l.term = .oneYear && l.altered then some 20_00 else none

/-- 5.6: three-year, spayed or neutered, $60. -/
def s5_6 (l : LicenseApp) : Option Cents :=
  if l.term = .threeYear && l.altered then some 60_00 else none

/-- 5.7: "Senior citizens 60 years of age or older", one-year, spayed or neutered, $2. -/
def s5_7 (l : LicenseApp) : Option Cents :=
  if l.term = .oneYear && l.altered && 60 ≤ l.ownerAgeYears then some 2_00 else none

/-- 5.8: senior, three-year, spayed or neutered, $6. -/
def s5_8 (l : LicenseApp) : Option Cents :=
  if l.term = .threeYear && l.altered && 60 ≤ l.ownerAgeYears then some 6_00 else none

/-- 5.9: a sterilized assistance, hearing or seeing dog is licensed "without
paying any fee therefor except a one (1) year license renewal fee of $2 or
three (3) year license renewal fee of $6". **A choice:** the first licence is
free and only renewals pay. -/
def s5_9 (l : LicenseApp) : Option Cents :=
  if l.assistanceDog && l.altered then
    some (if l.renewal then (if l.term = .oneYear then 2_00 else 6_00) else 0)
  else none

/-- Every fee the text gives for this application. -/
def applicableFees (l : LicenseApp) : List Cents :=
  [s5_3 l, s5_4 l, s5_5 l, s5_6 l, s5_7 l, s5_8 l, s5_9 l].filterMap id

/-- The licence fee. **A choice:** where several clauses apply
(`s5_3_and_5_5_overlap`), the applicant pays the lowest; nothing says so, but
5.5–5.9 would otherwise have no effect. `licenseFee_is_lowest` checks it. -/
def licenseFee (l : LicenseApp) : Cents :=
  if l.assistanceDog && l.altered then
    (if l.renewal then (if l.term = .oneYear then 2_00 else 6_00) else 0)
  else if l.altered && 60 ≤ l.ownerAgeYears then
    (if l.term = .oneYear then 2_00 else 6_00)
  else if l.altered then (if l.term = .oneYear then 20_00 else 60_00)
  else (if l.term = .oneYear then 60_00 else 180_00)

/-- The licence term in months: 12 or 36. -/
def termMonths : Term → Nat
  | .oneYear => 12
  | .threeYear => 36

/-- 5.3–5.9: the licence "will expire when the rabies vaccination expires or
within 12 [36] months of the license date, whichever occurs first in time".
Months are counted from a fixed origin. -/
def licenseExpiry (t : Term) (issueMonth vaccineExpiryMonth : Nat) : Nat :=
  min vaccineExpiryMonth (issueMonth + termMonths t)

/-- 5.11: a $10 late fee if the applicant does not obtain both a current
vaccination and a renewed licence "within 60 calendar days of the earliest"
of the dates in (a)–(e). `days` counts from that earliest date; day 60 is
still "within". -/
def s5_11_lateFee (days : Nat) : Cents := if 60 < days then 10_00 else 0

/-- 5.11: "the earliest of the following dates", as day numbers. With no
date given there is nothing to measure from. -/
def s5_11_earliest (dates : List Nat) : Option Nat := dates.min?

/-- 5.14: a veterinarian may charge "up to $5" for processing, and "the
applicable license fee due to HCPH VPH shall be reduced by a corresponding
amount". Natural-number subtraction stops at zero; the text does not say what
happens when the charge is larger than the fee (`vet_charge_can_exceed_fee`). -/
def s5_14_countyShare (fee vetCharge : Cents) : Cents := fee - vetCharge

/-- 5.14: the most a veterinarian may charge. -/
def s5_14_maxVetCharge : Cents := 5_00

/-! ### § 3: "currently vaccinated", twice -/

/-- "Currently Vaccinated-HC". **A choice:** "within the last 12 months" is
365 days. -/
def currentlyVaccinatedHC (v : Vaccination) : Bool :=
  v.usdaPerLabel && 1 ≤ v.count
    && (v.daysSinceMostRecent ≤ 365 || (2 ≤ v.count && v.latestIsThreeYear))
    && 30 ≤ v.daysSinceInitial
    && v.daysSinceMostRecent ≤ v.labelDays

/-- "Currently Vaccinated-ST", after 25 T.A.C. § 169.22: (A) USDA vaccine per
label, (B) 30 days since the initial vaccination, (C) not past the label. -/
def currentlyVaccinatedST (v : Vaccination) : Bool :=
  v.usdaPerLabel && 1 ≤ v.count && 30 ≤ v.daysSinceInitial && v.daysSinceMostRecent ≤ v.labelDays

/-! ### § 8: dangerous dogs -/

/-- 8.1: "Not later than the 30th day after" the person learns the dog is
dangerous, it must be registered. -/
def s8_1_registerWithinDays : Nat := 30

/-- 8.1(a): the annual registration fee. -/
def s8_1_fee : Cents := 50_00

/-- 8.1(a): insurance or financial responsibility "in an amount of at least $100,000.00". -/
def s8_1_minInsurance : Cents := 100_000_00

/-- 8.1: notify HCPH VPH of an attack "within 48 hours of the attack". -/
def s8_1_attackNoticeHours : Nat := 48

/-- 8.4: notify of a new location "not later than the seventh day after the
date of the transfer". -/
def s8_4_moveNoticeDays : Nat := 7

/-- 8.5(1): a new owner in Harris County registers "within 14 days of receipt
of the dog or notice that the dog has been previously declared dangerous
(whichever occurs first in time)". Days are counted from a fixed origin. -/
def s8_5_newOwnerDeadline (receiptDay noticeDay : Nat) : Nat := min receiptDay noticeDay + 14

/-- 8.1(a): may HCPH VPH register the dog? Fee paid, sterilized or excused in
writing, insured to $100,000, microchip implanted and reported, and the
enclosure approved under 8.3. -/
def s8_1_registrable (r : DangerousDogReg) : Bool :=
  s8_1_fee ≤ r.feePaid && (r.sterilized || r.sterilizationExcused)
    && s8_1_minInsurance ≤ r.insurance && r.microchipReported && r.enclosureApproved

/-- 8.1: "a late processing fee of $10 shall be added ... if submitted 60 days
or more after the registration expiration date". -/
def s8_1_lateFee (daysAfterExpiry : Nat) : Cents := if 60 ≤ daysAfterExpiry then 10_00 else 0

/-- 8.3: outside the secure enclosure, the dog must be on "a line or leash not
more than six feet in length", held by a person capable of controlling it, and
"humanely muzzled". -/
def s8_3_outsideOk (leashFeet : Nat) (capableHolder muzzled : Bool) : Bool :=
  leashFeet ≤ 6 && capableHolder && muzzled

/-- § 3, "Restraint" (a): "a line or leash not more than six feet in length"
held by a human being capable of controlling the dog. -/
def restraintByLeash (leashFeet : Nat) (capableHolder : Bool) : Bool :=
  leashFeet ≤ 6 && capableHolder

/-- 8.3: walls of "not less than nine gauge chain link", read literally: a
gauge number of 9 or more. Higher gauge numbers are thinner wire. -/
def s8_3_wallsLiteral (gauge : Nat) : Bool := 9 ≤ gauge

/-- 8.3: the same words read as "no thinner than 9 gauge": a gauge number of 9
or less. -/
def s8_3_wallsStrength (gauge : Nat) : Bool := gauge ≤ 9

/-- § 9.1: failing to comply with § 8 is a Class C misdemeanor, or Class B "if
it is shown at trial that the defendant has previously been convicted of a
violation identified in this section". -/
def s9_1_grade (priorConvictions : Nat) : Grade :=
  if 1 ≤ priorConvictions then .classB else .classC

/-- § 9.2: "Each and every day a person fails to comply ... is a separate violation." -/
def s9_2_violations (daysOutOfCompliance : Nat) : Nat := daysOutOfCompliance

/-- § 7: each rabies-control offense (vaccination, licence, restraint,
quarantine) "is a Class C misdemeanor". -/
def s7_grade : Grade := .classC

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(5, "Sec_3_Definitions"), (5, "Sec_4_Restraint_And_Impoundment"),
   (5, "Sec_5_Rabies_Vaccination_And_License"),
   (5, "Sec_7_Violations_And_Enforcement_Of_Rabies_Control"),
   (5, "Sec_8_Regulations_For_Dangerous_Dogs"), (5, "Sec_9_Dangerous_Dog_Restrictions"),
   (5, "Sec_9J_Holding_Period")]

-- Executable check: every provision cited above is in the county code.
#guard countyCitesExist countyCites

/-- **4.11(3), read literally, leaves a gap.** It applies only to an animal
that meets none of the requirements of (1), one of which is being licensed;
but 4.11 is only about licensed animals. A licensed, vaccinated, unneutered
dog impounded for the first time fits none of (1)–(5). -/
theorem s4_11_literal_gap :
    ∃ a : Impounded, a.licensed = true ∧ s4_11_1 a = false ∧ s4_11_2 a = false
      ∧ s4_11_3_literal a = false ∧ s4_11_4 a = false ∧ s4_11_5 a = false :=
  ⟨{ licensed := true, currentlyVaccinated := true }, by decide⟩

/-- Indeed the literal (3) never applies to a licensed animal. -/
theorem s4_11_3_literal_never_licensed (a : Impounded) (h : a.licensed = true) :
    s4_11_3_literal a = false := by
  simp [s4_11_3_literal, h]

/-- Under this file's reading, (1), (2) and (3) cover every first impoundment
of a licensed animal exactly once. -/
theorem s4_11_first_exactly_one (a : Impounded) (hl : a.licensed = true)
    (hf : firstImpoundment a = true) :
    [s4_11_1 a, s4_11_2 a, s4_11_3 a].count true = 1 := by
  cases hn : a.neutered <;> cases hv : a.currentlyVaccinated <;> cases hw : a.wearingId <;>
    simp [s4_11_1, s4_11_2, s4_11_3, hl, hf, hn, hv, hw]

/-- **4.12(1) and (2) overlap.** A neutered unlicensed animal impounded for the
first time is charged $40 under (1) and $30 under (2). -/
theorem s4_12_overlap : ∃ a : Impounded, s4_12_1 a = true ∧ s4_12_2 a = true :=
  ⟨{ neutered := true }, by decide⟩

/-- Each further impoundment costs at least as much: the impounding fee never
falls as prior impoundments rise, other facts fixed. -/
theorem impoundFee_monotone (a : Impounded) (n : Nat) (h : a.priorImpoundments ≤ n) :
    impoundFee a ≤ impoundFee { a with priorImpoundments := n } := by
  rcases a with ⟨lic, p, neu, vac, tag, bit, dan, hrs, med, lv⟩
  simp only at h
  rcases p with _ | _ | p <;> rcases n with _ | _ | n <;>
    cases lic <;> cases bit <;> cases neu <;> cases vac <;> cases tag <;>
    simp_all [impoundFee, impoundFeeLicensed, impoundFeeUnlicensed, s4_11_1, s4_11_2, s4_11_4,
      s4_11_5, s4_12_2, s4_12_3, s4_12_4, firstImpoundment]

/-- Being unlicensed never lowers the impounding fee. -/
theorem unlicensed_never_cheaper (a : Impounded) :
    impoundFee { a with licensed := true } ≤ impoundFee { a with licensed := false } := by
  simp only [impoundFee, impoundFeeLicensed, impoundFeeUnlicensed, s4_11_1, s4_11_2, s4_11_4,
    s4_11_5, s4_12_2, s4_12_3, s4_12_4, firstImpoundment]
  cases a.biting <;> simp <;> (repeat' split) <;> simp_all

/-- A biting animal pays exactly $35 more to be impounded, whatever else is true. -/
theorem biting_adds_35 (a : Impounded) :
    impoundFee { a with biting := true } = impoundFee { a with biting := false } + 35_00 := by
  simp [impoundFee, impoundFeeLicensed, impoundFeeUnlicensed, s4_11_1, s4_11_2, s4_11_4,
    s4_11_5, s4_12_2, s4_12_3, s4_12_4, firstImpoundment]

/-- Any part of a day is a whole day of boarding: one hour is one day, 24 hours
one day, 25 hours two. -/
theorem boardDays_part_counts (h : Nat) (hpos : 0 < h) : 1 ≤ boardDays h ∧ h ≤ 24 * boardDays h := by
  simp only [boardDays]
  omega

/-- 5.1 and the exemption of 5.13(1) meet exactly, for an animal not kept by a
shelter: every age either requires a licence under 5.1 or is exempt. -/
theorem s5_1_and_5_13_1_partition (f : LicenseFacts) (h : f.shelter = false) :
    s5_1 f = !s5_13_1 f := by
  simp only [s5_1, s5_13_1, h]
  by_cases h3 : 3 ≤ f.ageMonths <;> simp [h3] <;> omega

/-- **5.3 and 5.5 overlap.** A spayed animal with a one-year vaccination meets
5.3 ($60) and 5.5 ($20); nothing in 5.3 limits it to unaltered animals. -/
theorem s5_3_and_5_5_overlap :
    ∃ l : LicenseApp, s5_3 l = some 60_00 ∧ s5_5 l = some 20_00 :=
  ⟨{ term := .oneYear, altered := true }, by decide⟩

/-- `licenseFee` is one of the fees the text gives, and no higher than any of them. -/
theorem licenseFee_is_lowest (l : LicenseApp) :
    licenseFee l ∈ applicableFees l ∧ ∀ x ∈ applicableFees l, licenseFee l ≤ x := by
  rcases l with ⟨t, alt, age, asst, ren⟩
  cases t <;> cases alt <;> cases asst <;> cases ren <;> by_cases ha : 60 ≤ age <;>
    simp [licenseFee, applicableFees, s5_3, s5_4, s5_5, s5_6, s5_7, s5_8, s5_9, ha]

/-- A three-year licence costs exactly three one-year licences, in every
category: the schedule gives no discount for the longer term. -/
theorem three_year_is_three_times (l : LicenseApp) :
    licenseFee { l with term := .threeYear } = 3 * licenseFee { l with term := .oneYear } := by
  rcases l with ⟨t, alt, age, asst, ren⟩
  cases alt <;> cases asst <;> cases ren <;> by_cases ha : 60 ≤ age <;> simp [licenseFee, ha]

/-- The senior rate needs a spayed or neutered animal: a 75-year-old licensing
an unaltered dog pays the full $60. -/
theorem senior_rate_needs_altered :
    licenseFee { term := .oneYear, ownerAgeYears := 75 } = 60_00 ∧
    licenseFee { term := .oneYear, ownerAgeYears := 75, altered := true } = 2_00 := by decide

/-- **The 5.14 processing charge can exceed the fee it comes out of.** A
senior's one-year fee is $2; a veterinarian may charge up to $5 and the
county's fee "shall be reduced by a corresponding amount". -/
theorem vet_charge_can_exceed_fee :
    ∃ l : LicenseApp, licenseFee l < s5_14_maxVetCharge :=
  ⟨{ term := .oneYear, altered := true, ownerAgeYears := 60 }, by decide⟩

/-- When the veterinarian's charge is no more than the fee, the owner pays the
same total either way. -/
theorem vet_total_unchanged (fee vet : Nat) (h : vet ≤ fee) :
    s5_14_countyShare fee vet + vet = fee := by
  show fee - vet + vet = fee
  omega

/-- A licence never outlives the vaccination it rests on, nor its term. -/
theorem license_within_vaccine_and_term (t : Term) (i v : Nat) :
    licenseExpiry t i v ≤ v ∧ licenseExpiry t i v ≤ i + termMonths t := by
  simp only [licenseExpiry]
  omega

/-- Currently Vaccinated-HC is the stricter definition: it implies -ST. -/
theorem hc_implies_st (v : Vaccination) (h : currentlyVaccinatedHC v = true) :
    currentlyVaccinatedST v = true := by
  simp only [currentlyVaccinatedHC, currentlyVaccinatedST, Bool.and_eq_true] at *
  exact ⟨⟨⟨h.1.1.1.1, h.1.1.1.2⟩, h.1.2⟩, h.2⟩

/-- **The two definitions part.** A dog with one three-year vaccine given 400
days ago is current under the state definition (the label runs three years)
but not under the county's: one vaccination, more than 12 months ago. 4.11(1)
accepts either; 5.2 and 5.3–5.9 say only "currently vaccinated". -/
theorem st_not_hc :
    ∃ v : Vaccination, currentlyVaccinatedST v = true ∧ currentlyVaccinatedHC v = false :=
  ⟨{ count := 1, daysSinceInitial := 400, daysSinceMostRecent := 400, labelDays := 1095 },
   by decide⟩

/-- **The two late fees start a day apart.** 5.11 charges after "60 calendar
days"; 8.1 charges at "60 days or more". On day 60 the licence is on time and
the dangerous-dog registration is late. -/
theorem late_fee_boundaries_differ : s5_11_lateFee 60 = 0 ∧ s8_1_lateFee 60 = 10_00 := by decide

/-- Lateness only grows: once either late fee is owed, it stays owed. -/
theorem late_fees_monotone (d e : Nat) (h : d ≤ e) :
    s5_11_lateFee d ≤ s5_11_lateFee e ∧ s8_1_lateFee d ≤ s8_1_lateFee e := by
  simp only [s5_11_lateFee, s8_1_lateFee]
  constructor <;> (repeat' split) <;> first | decide | omega

/-- Registration fails without the $100,000 of insurance, everything else in order. -/
theorem insurance_is_required (r : DangerousDogReg) (h : r.insurance < 100_000_00) :
    s8_1_registrable r = false := by
  have h' : ¬ (100_000_00 : Nat) ≤ r.insurance := Nat.not_le.mpr h
  simp [s8_1_registrable, s8_1_minInsurance, h']

/-- A new owner of a dog already declared dangerous has at most 14 days from
receiving it, and at most 14 from notice; a first-time finding allows 30. -/
theorem new_owner_deadline (r n : Nat) :
    s8_5_newOwnerDeadline r n ≤ r + 14 ∧ s8_5_newOwnerDeadline r n ≤ n + 14
      ∧ 14 < s8_1_registerWithinDays := by
  simp only [s8_5_newOwnerDeadline, s8_1_registerWithinDays]
  omega

/-- A dangerous dog handled as 8.3 requires outside its enclosure is also
under "restraint" as § 3 defines it. -/
theorem s8_3_implies_restraint (feet : Nat) (holder muzzled : Bool)
    (h : s8_3_outsideOk feet holder muzzled = true) : restraintByLeash feet holder = true := by
  simp only [s8_3_outsideOk, restraintByLeash, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨h.1.1, h.1.2⟩

/-- **"Not less than nine gauge" points two ways.** 11-gauge chain link (thinner)
passes the literal reading and fails the strength reading; 6-gauge (thicker)
the reverse. Only 9-gauge passes both. -/
theorem gauge_readings_disagree :
    s8_3_wallsLiteral 11 = true ∧ s8_3_wallsStrength 11 = false
      ∧ s8_3_wallsLiteral 6 = false ∧ s8_3_wallsStrength 6 = true := by decide

theorem gauge_readings_agree_only_at_9 (g : Nat) :
    (s8_3_wallsLiteral g && s8_3_wallsStrength g) = true ↔ g = 9 := by
  simp [s8_3_wallsLiteral, s8_3_wallsStrength]
  omega

/-- § 9.1 never goes past a Class B misdemeanor, and a first offense carries at
most the Class C fine of $500 (Penal Code § 12.23, via `maxFine`). -/
theorem s9_1_at_most_classB (p : Nat) : s9_1_grade p ≤ .classB ∧ maxFine (s9_1_grade 0) = 500 := by
  refine ⟨?_, by decide⟩
  show (s9_1_grade p).rank ≤ Grade.classB.rank
  unfold s9_1_grade
  split <;> decide

/-- The county's dangerous-animal hold under 5B is more than three times the
dog-and-cat hold of 4.14. -/
theorem wild_hold_longer : 3 * s4_14_holdWorkingDays < s5B_9J_holdWorkingDays := by decide

/-! ### Worked cases -/

-- A licensed, vaccinated, tagged, neutered dog, first time out, held 30 hours:
-- no impounding fee, two days of boarding at $10.
example : redemptionCost
    { licensed := true, currentlyVaccinated := true, wearingId := true, neutered := true,
      hours := 30 } = 20_00 := by decide

-- The same dog, unneutered: this file's reading of 4.11(3) gives $40 + $20.
example : redemptionCost
    { licensed := true, currentlyVaccinated := true, wearingId := true,
      hours := 30 } = 60_00 := by decide

-- An unlicensed biting cat on its second impoundment, three days, with a $25
-- licence-and-vaccination bill: $80 + $35, 3 × $12, $25.
example : redemptionCost
    { priorImpoundments := 1, biting := true, hours := 72,
      licenseAndVaccinationCost := 25_00 } = 176_00 := by decide

-- A dog pending a dangerous-dog hearing, licensed, third impoundment, 10 hours:
-- $120 and one day at $12.
example : redemptionCost
    { licensed := true, priorImpoundments := 2, dangerous := true, hours := 10 } = 132_00 := by
  decide

-- A healthy stray may be disposed of on the third working day, not the second.
example : s4_14_mayDispose 2 true false = false ∧ s4_14_mayDispose 3 true false = true := by
  decide

-- Licence fees: an unaltered dog for three years; a senior's neutered cat for
-- one; an assistance dog's first licence and its three-year renewal.
example : licenseFee { term := .threeYear } = 180_00 := by decide
example : licenseFee { term := .oneYear, altered := true, ownerAgeYears := 64 } = 2_00 := by decide
example : licenseFee { term := .oneYear, altered := true, assistanceDog := true } = 0 := by decide
example : licenseFee
    { term := .threeYear, altered := true, assistanceDog := true, renewal := true } = 6_00 := by
  decide

-- A one-year licence issued in month 10 on a vaccine expiring in month 18
-- expires in month 18, not 22.
example : licenseExpiry .oneYear 10 18 = 18 := by decide

-- A 2-month-old puppy need not be licensed; a 4-month-old must be, unless it is
-- visiting a show that is 5 days away.
example : mustBeLicensed { ageMonths := 2 } = false := by decide
example : mustBeLicensed { ageMonths := 4 } = true := by decide
example : mustBeLicensed { ageMonths := 4, showDays := some (5, 0) } = false := by decide

-- The late fee runs from the earliest date: a vaccine expiring on day 100 and a
-- dog brought in on day 120, applying on day 165, is 65 days late.
example : (s5_11_earliest [100, 120]).map (fun d => s5_11_lateFee (165 - d)) = some 10_00 := by
  decide

-- A dangerous dog, sterilization excused in writing, insured for $100,000.
example : s8_1_registrable
    { feePaid := 50_00, sterilizationExcused := true, insurance := 100_000_00,
      microchipReported := true, enclosureApproved := true } = true := by
  decide

-- A second § 8 violation is a Class B misdemeanor; ten days out of compliance
-- are ten violations.
example : s9_1_grade 1 = .classB ∧ s9_2_violations 10 = 10 := by decide

end TxLaw.Harris.Rules.Animals
