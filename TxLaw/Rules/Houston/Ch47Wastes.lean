import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 47, Article XI: transportation and treatment of certain wastes

Written from the printed code (Supplement No. 92), Article XI (§§ 47-411 to
47-600): generators (grease traps, lift stations, car wash grit traps),
transporters, biological pretreatment services and disposers; in three passes:

1. **Types** – days, months, dollars in cents, a few physical measures.
2. **The text, clause by clause** – penalties (§§ 47-414, 47-415, 47-464,
   47-514, 47-515), defenses (§§ 47-413, 47-421, 47-471, 47-522, 47-532,
   47-544), permit terms and deadlines (§§ 47-423 to 47-425, 47-435, 47-437,
   47-439, 47-440, 47-473 to 47-478, 47-484, 47-485), vehicle and drying-bed
   standards (§§ 47-453, 47-482), cleaning (§§ 47-512, 47-513), discharge
   limits (§ 47-514), manifests (§§ 47-502, 47-522, 47-523, 47-531, 47-533,
   47-534, 47-551, 47-552), storage and spills (§§ 47-542, 47-543), and
   inspections (§§ 47-561 to 47-563).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **A Class C misdemeanor with a $1,000 minimum.** § 47-515(b): a generator
  that blocks a sewer line gets "a minimum fine of $1,000.00 for the first
  violation and $1,500.00 for a second"; the same subsection says "Violation of
  any provision of this division shall be a Class C misdemeanor". PE § 12.23:
  a Class C misdemeanor is punished "by a fine not to exceed $500". No fine
  satisfies both (`class_c_minimum_impossible`).
* **The third offense can cost less than the second.** § 47-515(b): later
  violations within 12 months are fined "not more than $2,000.00" with no
  minimum of their own (at most § 47-415's general $250), so a third may be
  fined below the second's $1,500 floor (`third_can_be_lighter`).
* **Amendments the city must finish the day they are due.** § 47-425: a holder
  applies "within 15 days after the occurrence of an event"; the amended permit
  is issued "no later than 15 days following the occurrence of the event". An
  application filed on day 15 leaves the city no days (`amendment_zero_days`).
* **A term for the wrong document.** § 47-484, in the car-wash drying-bed
  division, makes "a registration certificate ... of perpetual duration", but
  that division issues only a "generator permit" (§§ 47-481, 47-483, 47-485 to
  47-488); generator permits elsewhere last 12 months (§ 47-424). Whether the
  drying-bed permit is perpetual or annual is open (`drying_bed_term_readings`).
* **An expired compliance schedule.** § 47-514(a)(1)a.: a generator "may
  request a three-year schedule" to meet 200 mg/L, but must comply "No later
  than December 2, 2023" – the option no longer gives any time
  (`fog_schedule_over`).
* **Fines above the state ceiling.** §§ 47-414(c), 47-464(c), 47-514(b) fine up
  to $4,000; LG § 54.001(b) allows $4,000 only for "the dumping of refuse",
  otherwise $2,000 for public health and sanitation. Whether discharging grease
  into the sewer is "dumping of refuse" is open (`above_health_cap`).
* **Waiver of the 90-day rule is only half a waiver.** § 47-512(e) waives the
  90-day evacuation of subsection (b), but (f) still requires evacuation "at
  least once every 180 days" (`waiver_floor`).

Choices, each marked "**A choice:**" where made.

Not modelled: definitions not used in a rule (§ 47-411), application contents
(§§ 47-422, 47-433, 47-472), forms (§§ 47-501, 47-504), regulations and
procedures (§§ 47-419, 47-566), hearings (§ 47-418), enforcement remedies
(§ 47-416); and, though touched by the text above, the purpose, scope,
personal-permit, posting, decal, vehicle, fee and inspection-content sections
(§§ 47-412, 47-417, 47-426, 47-427, 47-431, 47-432, 47-438, 47-451, 47-452,
47-454, 47-456, 47-465, 47-477, 47-481, 47-483, 47-486 to 47-488, 47-511,
47-521, 47-541, 47-564, 47-565), which are not written out here. A reading
aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch47Wastes

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections: the Class C fine ceiling and the municipal fine
ceilings. -/
def cites : List (Code × String) := [(.PE, "12.23"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["47-413", "47-414", "47-415", "47-421", "47-423", "47-424", "47-425", "47-435", "47-437",
   "47-439", "47-440", "47-453", "47-464", "47-471", "47-473", "47-474", "47-475", "47-476",
   "47-478", "47-482", "47-484", "47-485", "47-502", "47-512", "47-513", "47-514", "47-515",
   "47-522", "47-523", "47-531", "47-532", "47-533", "47-534", "47-542", "47-543", "47-544",
   "47-545", "47-551", "47-552", "47-561", "47-562", "47-563"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Penalties -/

/-- § 47-415: "a fine of not less than $250.00 nor more than $2,000.00", each
day a separate offense. -/
def generalFineOk (fine : Cents) : Bool := 250_00 ≤ fine && fine ≤ 2_000_00

/-- §§ 47-414(c), 47-464(c), 47-514(b): "a fine of not more than $4,000.00". -/
def specialMax : Cents := 4_000_00

/-- § 47-515(b): blockage fines by the number of the violation within 12
months: first at least $1,000, second at least $1,500, later at most $2,000.
`(floor, ceiling)`; the general § 47-415 range ($250 to $2,000) fills in what
§ 47-515(b) leaves unsaid. **A choice:** the later violations keep § 47-415's
$250 floor (the result below holds with no floor too). -/
def blockageRange : Nat → Cents × Cents
  | 0 => (0, 0)
  | 1 => (1_000_00, 2_000_00)
  | 2 => (1_500_00, 2_000_00)
  | _ => (250_00, 2_000_00)

/-- PE § 12.23: Class C, "a fine not to exceed $500". -/
def classCMax : Cents := 500_00

def blockageFineOk (n : Nat) (fine : Cents) (asClassC : Bool) : Bool :=
  (blockageRange n).1 ≤ fine && fine ≤ (blockageRange n).2 && (!asClassC || fine ≤ classCMax)

/-! ## 2. Defenses -/

/-- § 47-413(a): a defense if regulated by the U.S. Secretary of Transportation
under 49 U.S.C. ch. 51, or subject to federal manifest rules; (b) sewage sludge
fit for land application. -/
def federalDefense (dotRegulated federalManifest sludgeForLand : Bool) : Bool :=
  dotRegulated || federalManifest || sludgeForLand

/-- § 47-421(c): a defense to acting without a permit that the waste "contains
no city-regulated waste". -/
def unpermittedGenerator (needsPermit hasPermit containsRegulated : Bool) : Bool :=
  needsPermit && !hasPermit && containsRegulated

/-- § 47-471(e)–(g): surfactants etc. are unlawful in an interceptor, except
(f) "incidental to normal personal hygiene"; (g) by "the owner or operator of
the site ..., or an employee or agent of the owner or operator", with the
service "being performed under the direction of a biological pretreatment
service permit holder" and "all notices and reports ... timely filed"; or at
a site "used exclusively for residential purposes". -/
def surfactantOffense (introduced hygiene residential : Bool)
    (siteOwnerOrAgent underPermitHolder noticesFiled : Bool := false) : Bool :=
  introduced && !hygiene && !residential &&
    !(siteOwnerOrAgent && underPermitHolder && noticesFiled)

example : surfactantOffense true false false true true true = false ∧
    surfactantOffense true false false true true false = true := by decide

/-- § 47-544(b): mixing is defended only if all four hold. -/
def mixingDefense (noReaction facilityAuthorized transporterAuthorized vehicleOk : Bool) : Bool :=
  noReaction && facilityAuthorized && transporterAuthorized && vehicleOk

/-- § 47-532: it is "an affirmative defense ... that the waste consists
exclusively of portable toilet waste". -/
def portableToiletDefense (onlyPortable : Bool) : Bool := onlyPortable

/-- § 47-522 (keeping manifests): its defense also needs the toilets to be the
transporter's: "exclusively of portable toilet waste from portable toilets
provided by the transporter". -/
def retentionDefense (onlyPortable providedByTransporter : Bool) : Bool :=
  onlyPortable && providedByTransporter

example : retentionDefense true false = false ∧ retentionDefense true true = true := by decide

/-! ## 3. Permits -/

/-- § 47-423(b): issue or deny "within 30 days after receipt of a completed
application"; § 47-435(a): five days for a temporary transporter permit, 30 for
a transporter permit; § 47-473(a): 30 days. -/
def decisionDays (temporaryTransporter : Bool) : Nat := if temporaryTransporter then 5 else 30

/-- § 47-424(a): valid "for a period of 12 months from the date it is issued". -/
def generatorTermMonths : Nat := 12

/-- § 47-425: the holder applies within 15 days of the event; the city issues
no later than 15 days after the event. Days the city has, given the filing day. -/
def cityDaysLeft (filedOnDay : Nat) : Nat := 15 - filedOnDay

/-- §§ 47-425, 47-439(a), 47-476(a), 47-485: "Failure to timely submit an
application for an amendment shall cause the ... permit ... to become void",
timely being "within 15 days" of the event, so a later filing does not undo
it. §§ 47-439(b), 47-476(b): the 15 days do not apply to adding drivers,
vehicles or persons, or (§ 47-439(b)) "the changing of the transporter's
manager"; they simply may not act until added. `addingPerson`: the amendment is
one of these. `filedOnDay`: the day after the event on which the application was
filed, if it was. -/
def permitVoid (daysSinceEvent : Nat) (filedOnDay : Option Nat) (addingPerson : Bool) : Bool :=
  !addingPerson && 15 < daysSinceEvent && !filedOnDay.any (· ≤ 15)

example : permitVoid 30 (some 20) false = true ∧ permitVoid 30 (some 15) false = false ∧
    permitVoid 15 none false = false ∧ permitVoid 30 none true = false := by decide

/-- § 47-435(a)(4), § 47-473(a)(4): denial if a permit was "revoked or refused for
renewal for cause within one calendar year" of the application's filing. § 1-2:
"year" means "a calendar year", so the year runs to the same date a year after
the revocation (`plusYears`), that date included. -/
def deniedForPriorRevocation (revoked : Option Day) (filed : Day) : Bool :=
  match revoked with
  | some r => decide (filed ≤ plusYears r 1)
  | none => false

/-- §§ 47-437, 47-474: a transporter or biological pretreatment permit "shall
expire on January 31 of the year following the calendar year during which it
was issued". -/
def expiresOn (issued : Day) : Day := date (issued.ymd.1 + 1) 1 31

/-- § 47-437: "not ... more than three one-month permits during any permit
year". -/
def oneMonthPermitAllowed (alreadyThisYear : Nat) : Bool := alreadyThisYear < 3

/-- § 47-440(b): revocation "shall be mandatory" when already suspended once in
the term; (c) surrender "Within seven days". -/
def revocationMandatory (suspensionsThisTerm : Nat) (newGround : Bool) : Bool :=
  newGround && 1 ≤ suspensionsThisTerm

def surrenderTimely (days : Nat) : Bool := days ≤ 7

/-- § 47-453(a)(4): letters "at least three inches high" with "a brush stroke
width of at least 3/8-inch". Sixteenths of an inch. -/
def lettersOk (heightSixteenths strokeSixteenths : Nat) : Bool :=
  48 ≤ heightSixteenths && 6 ≤ strokeSixteenths

/-- § 47-475: "a minimum coverage of $250,000.00 per occurrence, with
$500,000.00 aggregate", with "30 days' advance written notice" of cancellation. -/
def insuranceOk (perOccurrence aggregate : Cents) (noticeDays : Nat) : Bool :=
  250_000_00 ≤ perOccurrence && 500_000_00 ≤ aggregate && 30 ≤ noticeDays

/-- § 47-478(b): monthly report "On or before the fifteenth day of each calendar
month"; § 47-534(a) the same for transporters. -/
def monthlyReportTimely (dayOfMonth : Nat) : Bool := dayOfMonth ≤ 15

/-- § 47-482: the drying bed's berm "not less than two feet in height" with "at
least one foot of freeboard"; cover "shall not be more than eight inches nor less
than four inches in height above the wall", extending "at least one foot beyond" the berm;
"at least ten feet from any property boundary"; (5) "All construction must
comply with the Construction Code". Inches. -/
def dryingBedOk (bermIn freeboardIn coverAboveIn overhangIn setbackIn : Nat)
    (imperviousBase imperviousBerm covered ventilated returnsToTrap constructionCode : Bool) :
    Bool :=
  imperviousBase && imperviousBerm && covered && ventilated && returnsToTrap && constructionCode &&
  24 ≤ bermIn && 12 ≤ freeboardIn && 4 ≤ coverAboveIn && coverAboveIn ≤ 8 &&
  12 ≤ overhangIn && 120 ≤ setbackIn

/-- § 47-484(a) "a registration certificate shall be of perpetual duration";
§ 47-424(a) generator permits last 12 months. The two readings of a drying-bed
generator permit's term, in months (`none` = no end). -/
def dryingBedTermPerpetualReading : Option Nat := none
def dryingBedTermAnnualReading : Option Nat := some generatorTermMonths

/-! ## 4. Cleaning, interceptors and discharges -/

/-- § 47-512(b): evacuated "at least once every 90 days", unless a notice of
waiver is in effect (e); (c) "more frequently than once every 90 days" when 25
percent or more of the wetted height holds solids or grease, the discharge
exceeds the limits, or there is a history of non-compliance; (f) "In any event
... at least once every 180 days". Days since the last full evacuation. (a):
none of this applies to "generators whose city-regulated waste consists solely
of residential septic tank waste" (`septicOnly`). **A choice:** (c) names no
shorter interval, so on one of its grounds an interceptor is overdue only once
the interval can no longer be shorter than 90 days: from day 90. Not tested
here: (a)'s own duty to clean "as often as necessary to comply with the effluent
discharge parameters" and so that no fat, oil or grease shows in the sample
well, which can be broken before day 90. -/
def cleaningOverdue (days : Nat) (waiver : Bool) (pctWettedHeight : Nat)
    (exceeds history : Bool) (septicOnly : Bool := false) : Bool :=
  !septicOnly && (180 < days || (!waiver && 90 < days) ||
    (90 ≤ days && (25 ≤ pctWettedHeight || exceeds || history)))

/-- § 47-512(e): a revoked waiver may not be resubmitted "until six months from
the date of revocation". -/
def mayResubmit (monthsSinceRevocation : Nat) : Bool := 6 ≤ monthsSinceRevocation

/-- § 47-513(a), (c): an interceptor for commercial, institutional and
industrial facilities whose building permit application is submitted "after
August 31, 2006"; not for single or multi-family residential units. -/
def interceptorRequired (applied : Day) (residential : Bool) : Bool :=
  !residential && decide (date 2006 8 31 < applied)

/-- § 47-514(a)(1)a.: FOG may not "Exceed on analysis an average of 200
milligrams per liter", the schedule ending "No later than December 2, 2023". -/
def fogLimit : Nat := 200
def fogDeadline : Day := date 2023 12 2

def fogViolation (mgPerL : Nat) (onSchedule : Bool) (today : Day) : Bool :=
  fogLimit < mgPerL && !(onSchedule && decide (today ≤ fogDeadline))

/-! ## 5. Manifests and handling -/

/-- §§ 47-502(e), 47-533: the return copy back "within 15 days"; § 47-523: if
not, the generator files an affidavit "within ten business days after the
expiration of 15 days". -/
def returnTimely (days : Nat) : Bool := days ≤ 15

def affidavitDue (returnedByDay15 : Bool) : Bool := !returnedByDay15

/-- §§ 47-478(c), 47-502(f), 47-522, 47-534(b), 47-552(b): records kept five
years. -/
def retentionYears : Nat := 5

/-- § 47-534(b): manifests returned to the transporter "within 60 days following
receipt of the report". -/
def manifestsReturnedTimely (days : Nat) : Bool := days ≤ 60

/-- § 47-531: a transporter may not remove waste unless the generator's portion
is complete, signed and the copy left. -/
def removalLawful (generatorPart signedByTransporter copyLeft : Bool) : Bool :=
  generatorPart && signedByTransporter && copyLeft

/-- § 47-551: a disposer may not accept unless the manifest is accurate, the
vehicle is marked, and the signed manifest tendered. -/
def acceptanceLawful (accurate marked tendered : Bool) : Bool := accurate && marked && tendered

/-- § 47-542(a): clean-up costs paid "within 30 days after the date of written
notice"; § 47-543: waste stored "not ... for more than four days". -/
def cleanupPaymentTimely (days : Nat) : Bool := days ≤ 30
def storageOk (days : Nat) (mobileClosed : Bool) : Bool := mobileClosed && days ≤ 4

/-- §§ 47-512(h), 47-545: the "entire contents" must be removed. -/
def partialRemovalUnlawful (allRemoved : Bool) : Bool := !allRemoved

/-! ## 6. Inspections -/

/-- § 47-561(a): generators inspected "not less than once a year"; § 47-562: a
vehicle released "no later than the close of business on the same day" unless
agreed; § 47-563: a compliant truck not detained "longer than one hour".
**A choice:** "once a year" is read as within a calendar year (§ 1-2) of the
`last` inspection, not once in each January to December
(`CaseLaw.onceAYear`). -/
def inspectionOverdue (last today : Day) : Bool := decide (plusYears last 1 < today)
def detentionOk (minutes : Nat) (compliant : Bool) : Bool := !compliant || minutes ≤ 60

/- § 1-2: a "year" is a calendar year; the one from 1 March 2027 is 366 days. -/
example : inspectionOverdue (date 2027 3 1) (date 2028 3 1) = false ∧
    inspectionOverdue (date 2027 3 1) (date 2028 3 2) = true := by decide

/-! ## 7. Statements and proofs -/

/-- § 47-515(b) with PE § 12.23: no fine is both at least the first-offense
minimum and within a Class C misdemeanor. -/
theorem class_c_minimum_impossible (fine : Cents) : blockageFineOk 1 fine true = false := by
  simp only [blockageFineOk, blockageRange, classCMax, Bool.not_true, Bool.false_or]
  by_cases h : 1_000_00 ≤ fine
  · have : ¬ fine ≤ 500_00 :=
      Nat.not_le.mpr (Nat.lt_of_lt_of_le (by decide : (500_00 : Nat) < 1_000_00) h)
    simp [this]
  · simp [h]

/-- The same holds for the second violation. -/
theorem class_c_second_impossible (fine : Cents) : blockageFineOk 2 fine true = false := by
  simp only [blockageFineOk, blockageRange, classCMax, Bool.not_true, Bool.false_or]
  by_cases h : 1_500_00 ≤ fine
  · have : ¬ fine ≤ 500_00 :=
      Nat.not_le.mpr (Nat.lt_of_lt_of_le (by decide : (500_00 : Nat) < 1_500_00) h)
    simp [this]
  · simp [h]

/-- A third violation may be fined $500, below the second's $1,500 floor. -/
theorem third_can_be_lighter :
    blockageFineOk 3 500_00 false = true ∧ blockageFineOk 2 500_00 false = false := by decide

/-- § 47-425: filed on day 15, the city has zero days to issue. -/
theorem amendment_zero_days : cityDaysLeft 15 = 0 := rfl

/-- And at any lawful filing day the city's time is what the holder did not use. -/
theorem amendment_shared (d : Nat) (h : d ≤ 15) : d + cityDaysLeft d = 15 := by
  unfold cityDaysLeft; omega

/-- § 47-484 vs § 47-424: the two readings differ. -/
theorem drying_bed_term_readings : dryingBedTermPerpetualReading ≠ dryingBedTermAnnualReading := by
  decide

/-- § 47-514: on a schedule, 250 mg/L today is still a violation. -/
theorem fog_schedule_over : fogViolation 250 true (date 2026 12 11) = true := by decide +kernel

example : fogViolation 250 true (date 2023 12 1) = false ∧ fogViolation 200 false (date 2026 1 1) = false := by
  decide +kernel

/-- The $4,000 ceilings exceed the state's health and sanitation cap (LG
§ 54.001(b)(1), $2,000) and equal it only if the conduct is "dumping of refuse"
(§ 54.001(b)(2), $4,000). -/
theorem above_health_cap :
    stateCap .publicHealthSanitation < specialMax ∧ stateCap .dumpingRefuse = specialMax := by decide

/-- § 47-415's range sits inside the health and sanitation cap. -/
theorem general_fine_within_cap (f : Cents) (h : generalFineOk f = true) :
    f ≤ stateCap .publicHealthSanitation := by
  simp only [generalFineOk, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2

/-- § 47-512: with a waiver, day 181 is still overdue; without one, day 91. -/
theorem waiver_floor :
    cleaningOverdue 181 true 0 false false = true ∧ cleaningOverdue 150 true 0 false false = false ∧
    cleaningOverdue 91 false 0 false false = true := by decide

/-- Whatever the waiver, a trap § 47-512 covers is never lawfully left past 180
days. -/
theorem never_past_180 (d p : Nat) (w e h : Bool) (hd : 180 < d) :
    cleaningOverdue d w p e h = true := by
  simp [cleaningOverdue, hd]

/-- § 47-512(a): for residential septic tank waste alone, nothing is overdue. -/
theorem septic_only_exempt (d p : Nat) (w e h : Bool) :
    cleaningOverdue d w p e h true = false := by
  simp [cleaningOverdue]

/-- § 47-512(c): a ground shortens the interval; it does not make a trap
evacuated yesterday overdue. -/
example : cleaningOverdue 1 false 0 false true = false ∧ cleaningOverdue 89 false 25 false false = false ∧
    cleaningOverdue 90 false 25 false false = true ∧ cleaningOverdue 90 false 0 false false = false := by
  decide

/-- §§ 47-437, 47-474: a permit issued March 5, 2026 expires January 31, 2027. -/
example : expiresOn (date 2026 3 5) = date 2027 1 31 := by decide +kernel

/-- § 47-437: a fourth one-month permit in a permit year is refused. -/
example : oneMonthPermitAllowed 2 = true ∧ oneMonthPermitAllowed 3 = false := by decide

/-- § 47-440(b): a second ground after one suspension means revocation. -/
example : revocationMandatory 1 true = true ∧ revocationMandatory 0 true = false := by decide

/-- § 47-453: three-inch letters with a quarter-inch stroke fail. -/
example : lettersOk 48 6 = true ∧ lettersOk 48 4 = false := by decide

/-- § 47-475: $250,000 / $500,000 / 30 days passes; $250,000 aggregate fails. -/
example : insuranceOk 250_000_00 500_000_00 30 = true ∧ insuranceOk 250_000_00 250_000_00 30 = false := by
  decide

/-- § 47-482: a 24-inch berm with 12 inches of freeboard, cover 6 inches up and a
foot beyond, 10 feet from the line, passes; a 9-inch cover gap fails. -/
example : dryingBedOk 24 12 6 12 120 true true true true true true = true ∧
    dryingBedOk 24 12 9 12 120 true true true true true true = false ∧
    dryingBedOk 24 12 6 12 120 true true true true true false = false := by decide

/-- § 47-513: a restaurant permit applied for September 1, 2006 needs an
interceptor; one on August 31 does not. -/
example : interceptorRequired (date 2006 9 1) false = true ∧
    interceptorRequired (date 2006 8 31) false = false := by decide +kernel

/-- § 47-544(b): every element is needed. -/
theorem mixing_needs_all (a b c d : Bool) (h : mixingDefense a b c d = true) :
    a = true ∧ b = true ∧ c = true ∧ d = true := by
  simp only [mixingDefense, Bool.and_eq_true] at h
  exact ⟨h.1.1.1, h.1.1.2, h.1.2, h.2⟩

/-- § 47-543: five days in storage is too long. -/
example : storageOk 4 true = true ∧ storageOk 5 true = false := by decide

/-- § 47-435(a)(4): a calendar year, here 366 days long, still bars the permit;
the next day it does not. -/
example : deniedForPriorRevocation (some (date 2027 3 1)) (date 2028 3 1) = true ∧
    deniedForPriorRevocation (some (date 2027 3 1)) (date 2028 3 2) = false := by
  decide +kernel

/-! ### Questions for case law -/

namespace CaseLaw

def classCBlockage : OpenQuestion where
  sections := [(.PE, "12.23")]
  question := "Houston Code § 47-515(b): may a sewer-blockage violation declared a Class C \
    misdemeanor carry a $1,000 or $1,500 minimum fine?"
  assumed := "Recorded only; `class_c_minimum_impossible` shows no fine satisfies both."

def greaseIsRefuse : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 47-414(c), 47-464(c), 47-514(b): is discharging grease or \
    portable toilet waste into the sewer 'the dumping of refuse' within LG § 54.001(b)(2), \
    so that a $4,000 fine is allowed?"
  assumed := "Both caps are modelled (Common's `stateCap`, `.publicHealthSanitation` and \
    `.dumpingRefuse`)."

def dryingBedTerm : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-484: does a car wash drying-bed generator permit last \
    perpetually, or 12 months like other generator permits under § 47-424?"
  assumed := "Both readings are modelled."

def shorterInterval : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-512(c): how much 'more frequently than once every 90 days' \
    must an interceptor be evacuated when one of the three grounds applies?"
  assumed := "No particular interval: overdue from day 90, not before."

theorem shorterInterval_settled : Settled shorterInterval := sorry
theorem classCBlockage_settled : Settled classCBlockage := sorry
theorem greaseIsRefuse_settled : Settled greaseIsRefuse := sorry
theorem dryingBedTerm_settled : Settled dryingBedTerm := sorry

def onceAYear : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-561(a): does 'not less than once a year' mean within a year \
    of the last inspection, or once in each calendar year?"
  assumed := "Within a calendar year of the last, through its anniversary \
    (`inspectionOverdue`)."

theorem onceAYear_settled : Settled onceAYear := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch47Wastes
