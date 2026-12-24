import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 8: automotive dealers and auto wreckers

Written from the printed code (Supplement No. 92; Chapter 8 as amended through
Ord. No. 2022-151), in three passes:

1. **Types** – a fine range, days and hours, a few small records (a tow, a
   wrecker driver applicant, a lot).
2. **The text, clause by clause** – Article II (definitions, the automotive
   board, dealer duties and reports, the § 8-30 lot standards, dealer's and
   salesman's licenses, the body shop with storage privileges) and Article III
   (wrecker definitions and penalty, freeway towing, wrecker registration,
   wrecker slips, nonconsent tows, police scenes, towing charges, reports,
   PATSA and Tow and Go agreements, wrecker driver licenses, nonconsent storage
   lots).
3. **Statements and proofs**, each next to the rule it is about.

Judgment standards ("reasonable time", "safe place", "insofar as may be
practicable", "presently fit") are Bool inputs or left out.

What the text leaves open, each stated as a theorem:

* **Annual appointments, four-year terms.** § 8-17(b): "Appointments ... shall
  be made on or before January 2nd of each year", and "Each member ... shall
  serve for a term of four years"; the section never says which seats are
  filled in a given year. Read literally, a seat filled every year has four
  members at once (`annual_appointments_four_year_terms`); the natural reading,
  appointments to seats whose terms end, has one.
* **"Prior to and within five days".** § 8-22 requires a sworn filing "prior to
  and within five days of the date of such sale": in the five days before the
  sale, or before or up to five days after it (`filing_readings_differ`).
* **Sold before reported.** § 8-23 lets a dealer resell a used part 48 hours
  after acquiring it; § 8-25(b) lets a Friday acquisition be reported as late as
  11 a.m. Monday, so the part can be gone before the police hear of it
  (`friday_part_sold_before_report`).
* **No schedule of combination licenses.** § 8-58(c) says "The following shall
  constitute the schedule of combination licenses", and nothing follows
  (`combination_schedule_empty`); the fees were moved to the city fee
  schedule, and the list of combinations went with them or was lost.
* **Early filing or a grace period?** § 8-136(a) says a wrecker driver license
  "may be renewed by filing ... at least 30 days prior to the expiration", yet
  says "No license shall be renewed more than 30 days after the date of its
  expiration". If the filing rule is a condition, a renewal filed after
  expiration can never qualify, and the 30-day limit matters only for an
  application filed on time and granted late; if the filing rule is only the
  permitted route for an on-time renewal ("may"), late renewal within 30 days
  stands, as it does for dealer licenses under § 8-58(f), which has the same
  grace and no filing rule (`late_renewal_readings`).
* **Inspect for what?** § 8-111(d) inspects a wrecker "to determine compliance
  with the requirements of subsection (d)", itself; the requirements are in (e)
  (`wrecker_inspection_reference`).
* **Free storage: 48 hours by day, 24 by night.** § 8-127(5) sends a stalled
  shoulder vehicle whose owner cannot pay to a lot that charges nothing "for the
  first 48 hours"; (6), between 10 p.m. and 6 a.m., to one that charges nothing
  "for the first 24 hours". At night both apply (`free_storage_overlap`); a lot
  that waives 48 hours meets both, so the overlap is harmless, but an owner who
  can pay gets only 24 free hours at night under (6). Both are terms the
  agreements must contain, not rules addressed to the public.
* **Extra wreckers at a police scene.** § 8-118 forbids a wrecker to stop where
  wreckers already equal wrecked vehicles, "provided, that no more than two
  additional auto wreckers may remain ... when no law enforcement officer is
  present": a permission for two more, or a cap on those who stay
  (`extra_wrecker_readings`).
* **Report weeks share their boundary.** § 8-182(b) lists tows "between 8:00
  a.m. on the Monday immediately preceding ... and 8:00 a.m. on the Monday on
  which the report is made"; a tow at exactly 8:00 a.m. Monday is in two
  reports (`monday_eight_in_two_reports`), on the choice that "between"
  includes both ends; read exclusively, it is in none. Only a half-open week
  puts it in exactly one.
* **A cited chapter that is gone.** § 8-177 turns on "a hearing ... pursuant to
  chapter 685 of the Texas Transportation Code", none of which is in the corpus
  (the tow-hearing provisions are now Occupations Code § 2308.451 and following)
  (`chapter685Cited`).
* **Penalty floors differ by division.** Article II and Article III fine "not
  less than $200.00"; but Division 4 of Article II (§ 8-94(c)) and Division 3 of
  Article III (§ 8-188) send violations to § 1-6, which has no floor
  (`penalty_floors`).

Choices, each marked "**A choice:**" where made: times are whole hours or
minutes; "within N" includes N; a month is a calendar month counted by index; a
year counted from a date ends on its anniversary (§ 1-2 "calendar year",
`plusYears`).

Corrected on review: the § 8-183(b) storage-day count now applies Occupations
Code § 2303.155(d)'s rule that no more than one day is charged for a stay under
12 hours; the § 8-131(d)(3) defensive-driving course is required only of initial
applicants. The storage fee also applies § 2303.155(e)'s five-day limit on days
before notice. The $20 and $35 are the statute's base amounts, which the
commission may adjust each odd-numbered year (§ 2303.1552); any adjusted figures
are in 16 TAC, not in the corpus, so `maxStorageFee` takes them as inputs.

Not modelled: the fee schedule's amounts; the contents of application forms and
records beyond their deadlines and retention (§§ 8-24, 8-25(b)(1)–(13), 8-26,
8-52, 8-143(c), 8-146(a)); the § 8-135 fitness standards; sales of abandoned
vehicles under Transportation Code chapter 683 (§ 8-185); release under
Occupations Code § 2303.160 (§ 8-178). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch08AutoDealersWreckers

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Chapter 8 cites. -/
def cites : List (Code × String) :=
  [(.OC, "2303.155"), (.OC, "2303.1552"), (.OC, "2303.160"), (.OC, "2302.251"), (.OC, "2308.001"),
   (.OC, "2308.201"), (.OC, "2308.451"), (.OC, "53.021"), (.OC, "2301.002"), (.TN, "501.091"),
   (.TN, "547.001"), (.TN, "683.001"), (.CP, "132.001"), (.FI, "371.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["8-16", "8-17", "8-18", "8-19", "8-20", "8-21", "8-22", "8-23", "8-24", "8-25", "8-26",
   "8-27", "8-30", "8-31", "8-51", "8-52", "8-53", "8-54", "8-55", "8-57", "8-58", "8-59",
   "8-60", "8-61", "8-62", "8-64", "8-66", "8-81", "8-82", "8-86", "8-87", "8-88", "8-89",
   "8-91", "8-92", "8-93", "8-94", "8-101", "8-102", "8-103", "8-111", "8-112", "8-113",
   "8-114", "8-115", "8-116", "8-117", "8-118", "8-119", "8-120", "8-121", "8-122",
   "8-123", "8-124", "8-125", "8-126", "8-127", "8-128", "8-129", "8-131", "8-132",
   "8-133", "8-134", "8-136", "8-137", "8-141", "8-142", "8-143", "8-144", "8-145",
   "8-146", "8-147", "8-171", "8-172", "8-173", "8-174", "8-176", "8-177", "8-179",
   "8-180", "8-181", "8-182", "8-183", "8-186", "8-188"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Penalties -/

/-- § 8-31: "a fine of not less than $200.00 nor more than $500.00", unless the
offense is also a state penal offense; for an unlicensed used parts seller, a separate
offense "for each sale". -/
def articleIIFine : FineRange := ⟨dollars 200, dollars 500⟩

/-- § 8-102: "not less than $200.00 nor more than $500.00 ... Each day that any
violation continues shall constitute ... a separate offense." -/
def articleIIIFine : FineRange := ⟨dollars 200, dollars 500⟩

/-- § 1-6(a), reached by § 8-94(c) for Division 4 of Article II and by § 8-188 for
Division 3 of Article III: "a fine of not exceeding $500.00". -/
def section1_6Fine : FineRange := ⟨0, generalFineCap⟩

/-- Where a provision sits. -/
inductive Place where
  | artII | artIIDiv4 | artIII | artIIIDiv3
  deriving DecidableEq, Repr

/-- The fine for one offense (one day, for Article III). §§ 8-31, 8-102: "if the person
is convicted of an offense under this article that is also a violation of the penal laws of
the state, the person shall be subject to the penalties set out in the ... penal laws for
the offense". `statePenalty` is the state law's fine range when the offense is also a state
offense (any jail term it carries is not held here). It is not applied in the two divisions
that send violations to § 1-6, whose own state-law proviso is read in
`Ch01GeneralProvisions`. -/
def fineFor (p : Place) (statePenalty : Option FineRange := none) : FineRange :=
  match p with
  | .artII => statePenalty.getD articleIIFine
  | .artIIDiv4 => section1_6Fine
  | .artIII => statePenalty.getD articleIIIFine
  | .artIIIDiv3 => section1_6Fine

/-- An Article III offense that is also a state offense with a fine up to $4,000 takes the
state's range, not $200 to $500. -/
example : fineFor .artIII (some ⟨0, dollars 4_000⟩) = ⟨0, dollars 4_000⟩ ∧
    fineFor .artIII = ⟨dollars 200, dollars 500⟩ := by decide

/-- Finding: the floor is $200 in Articles II and III, but none in their divisions that
refer to § 1-6; the ceilings agree (for an offense that is not also a state offense). -/
theorem penalty_floors :
    (fineFor .artII).lo = dollars 200 ∧ (fineFor .artIIDiv4).lo = 0 ∧
    (fineFor .artIII).lo = dollars 200 ∧ (fineFor .artIIIDiv3).lo = 0 ∧
    ∀ p, (fineFor p).hi = dollars 500 := by
  refine ⟨rfl, rfl, rfl, rfl, ?_⟩
  intro p; cases p <;> rfl

/-- An unlicensed seller's five sales: five offenses, $1,000 to $2,500. -/
def perTransaction (sales : Nat) : FineRange := ⟨perDay (dollars 200) sales, perDay (dollars 500) sales⟩

example : perTransaction 5 = ⟨dollars 1_000, dollars 2_500⟩ := by decide

/-! ## 2. Article II, Division 1: generally -/

/-- § 8-16: "established" means arrangements for premises "for at least three months";
"temporary" means no such arrangement. Months of arranged premises. -/
def established (monthsArranged : Nat) : Bool := decide (3 ≤ monthsArranged)
def temporary (monthsArranged : Nat) : Bool := decide (monthsArranged < 3)

/-- The two definitions meet: every business is exactly one. -/
theorem established_or_temporary (m : Nat) : established m = !temporary m := by
  simp only [established, temporary]; by_cases h : 3 ≤ m <;> simp [h] <;> omega

/-- § 8-16 "Demonstrator": a vehicle "which has been used by any new motor vehicle dealer
in effectuating the sales and which has been driven more than 150 miles". -/
def demonstrator (miles : Nat) (usedByNewDealerInSales : Bool) : Bool :=
  usedByNewDealerInSales && decide (150 < miles)

example : demonstrator 200 true = true ∧ demonstrator 200 false = false ∧
    demonstrator 150 true = false := by decide

/-- § 8-16 "Used parts and used accessories seller": a person reported under § 8-25(b)
"on more than three occasions ... over a 12-month period". -/
def usedPartsSeller (reports12mo : Nat) : Bool := decide (3 < reports12mo)

example : usedPartsSeller 3 = false ∧ usedPartsSeller 4 = true := by decide

/-- § 8-17(a), (d): 11 members, two ex officio non-voting (positions 10 and 11); "Five
members ... (excluding ex officio members) present ... shall constitute a quorum"; "not
less than one nor more than three regular meetings each calendar month"; (c) "$25.00 per
diem", which a city employee gets only for "meetings not held during, or which continue
beyond, his regular working hours". `outsideHours` counts those of the `meetings`. -/
def boardVoting : Nat := 11 - 2
def boardQuorum : Nat := 5
def boardMeetingsOk (regular : Nat) : Bool := decide (1 ≤ regular) && decide (regular ≤ 3)
def perDiem (meetings : Nat) (cityEmployee : Bool := false) (outsideHours : Nat := 0) : Cents :=
  dollars 25 * (if cityEmployee then min meetings outsideHours else meetings)

example : perDiem 1 = dollars 25 ∧ perDiem 1 true 0 = 0 ∧ perDiem 3 true 2 = dollars 50 := by decide

/-- Five is a bare majority of the nine voting members. -/
theorem board_quorum_majority : boardQuorum = boardVoting / 2 + 1 := by decide

/-- § 8-17(b): members serve four years. Given the years a seat was filled, how many
terms run in year `y`. -/
def termYears : Nat := 4
def sittingIn (appointed : List Nat) (y : Nat) : Nat :=
  appointed.countP fun a => decide (a ≤ y) && decide (y < a + termYears)

/-- Finding: read as an appointment to every seat "on or before January 2nd of each
year", four-year terms put four members in one seat. Read as appointing only to
expiring seats (the natural reading; the text just never staggers the seats), one. -/
theorem annual_appointments_four_year_terms :
    sittingIn [2023, 2024, 2025, 2026] 2026 = 4 ∧ sittingIn [2022, 2026] 2026 = 1 := by decide

/-- § 8-18 and § 8-19: a list of salesmen and license numbers posted on the premises, and
reported to the police chief "by the tenth day of each month". -/
def salesmenReportOnTime (dayOfMonth : Nat) : Bool := decide (dayOfMonth ≤ 10)

/-- § 8-20: a windshield sticker "of not less than three inches in diameter" on vehicles
brought from outside the city, "showing the point outside of the city from which the motor
vehicle was driven or towed, together with the approximate distance ..., and the point at
which purchased", and marked "demonstrator" where so. Inches. -/
def stickerOk (diameterIn : Nat) (isDemonstrator saysDemonstrator showsOrigin showsDistance
    showsPurchasePoint : Bool) : Bool :=
  decide (3 ≤ diameterIn) && showsOrigin && showsDistance && showsPurchasePoint &&
  (!isDemonstrator || saysDemonstrator)

/-- A blank 3-inch sticker does not comply. -/
example : stickerOk 3 false false false false false = false ∧
    stickerOk 3 false false true true true = true ∧
    stickerOk 3 true false true true true = false := by decide

/-- § 8-21(b): an applicant refused a permit to sell an unregistered vehicle may appeal
"within five days". § 8-21(a): without the filing and permit, the sale is unlawful. -/
def unregisteredSaleOffense (unregistered filedAndPermitted : Bool) : Bool :=
  unregistered && !filedAndPermitted
def permitAppealTimely (days : Nat) : Bool := decide (days ≤ 5)

/-- § 8-22: a sworn filing about altered identification numbers "prior to and within five
days of the date of such sale". Day numbers of sale and filing. Reading 1: in the five
days before the sale. -/
def filingBeforeWithin5 (sale filed : Nat) : Bool := decide (filed ≤ sale) && decide (sale ≤ filed + 5)

/-- Reading 2: any time before the sale, or up to five days after. -/
def filingBeforeOrAfter5 (sale filed : Nat) : Bool := decide (filed ≤ sale + 5)

/-- Finding: a filing three days after the sale satisfies only reading 2; so does one
filed ten days before. -/
theorem filing_readings_differ :
    filingBeforeWithin5 100 103 = false ∧ filingBeforeOrAfter5 100 103 = true ∧
    filingBeforeWithin5 100 90 = false ∧ filingBeforeOrAfter5 100 90 = true ∧
    filingBeforeWithin5 100 97 = true ∧ filingBeforeOrAfter5 100 97 = true := by decide

/-- Reading 1 is the stricter: whatever it allows, reading 2 allows. -/
theorem filing_reading1_stricter (sale filed : Nat) (h : filingBeforeWithin5 sale filed = true) :
    filingBeforeOrAfter5 sale filed = true := by
  simp only [filingBeforeWithin5, filingBeforeOrAfter5, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- § 8-23: no resale of a used part "until 48 hours after the time and date he in fact
acquired" it. Hours since the start of the acquiring week (Monday 0:00). -/
def mayResell (acquiredHour nowHour : Nat) : Bool := decide (acquiredHour + 48 ≤ nowHour)

/-- § 8-25(b): the report is due "not later than 11:00 a.m. on the day following", but for
an acquisition "on a Friday or Saturday ... not later than 11:00 a.m. on the following
Monday". Day of the week, Monday 0 to Sunday 6; the deadline in hours from Monday 0:00
of the acquiring week. -/
def reportDeadlineHour (weekday : Nat) : Nat :=
  if weekday = 4 ∨ weekday = 5 then 7 * 24 + 11 else (weekday + 1) * 24 + 11

/-- Finding: a part bought Friday at 9 a.m. may be resold Sunday at 9 a.m., a day before
the report is due Monday at 11 a.m. -/
theorem friday_part_sold_before_report :
    let bought := 4 * 24 + 9
    mayResell bought (bought + 48) = true ∧ bought + 48 < reportDeadlineHour 4 := by decide

/-- On other weekdays the report is due before resale is allowed. -/
theorem weekday_report_before_resale (w : Nat) (hw : w < 4) (h : Nat) (hh : h < 24) :
    reportDeadlineHour w < w * 24 + h + 48 := by
  simp only [reportDeadlineHour]; split <;> omega

/-- § 8-25(a): out-of-state vehicles reported "within 48 hours after" they are brought
in. § 8-24: the buyer's statement "Prior to or at the time of the delivery". -/
def outOfStateReportOnTime (hours : Nat) : Bool := decide (hours ≤ 48)
def statementOnTime (deliveredBeforeStatement : Bool) : Bool := !deliveredBeforeStatement

/-- § 8-26(c): a board regulation adding parts to the record "shall expire on the second
anniversary of its adoption unless extended by the automotive board, and is again supported
by clear and convincing evidence". The day of adoption and the day asked about. -/
def boardPartRuleInForce (adopted today : Day) (extended againSupported : Bool) : Bool :=
  decide (today < plusYears adopted 2) || (extended && againSupported)

/-- Extended without new evidence, the rule still expires; 28 February 2029 is 730 days
after 1 March 2027 but before the second anniversary. -/
example : boardPartRuleInForce (date 2027 3 1) (date 2029 5 9) true false = false ∧
    boardPartRuleInForce (date 2027 3 1) (date 2029 5 9) true true = true ∧
    boardPartRuleInForce (date 2027 3 1) (date 2029 2 28) false false = true ∧
    boardPartRuleInForce (date 2027 3 1) (date 2029 3 1) false false = false := by decide

/-- § 8-26(d): the affirmative defenses: both parties city- and state-licensed used-parts
dealers with a chapter 2302 record; or "the transferee is a city licensed dealer in used
parts and used accessories" and an out-of-town supplier delivered by common carrier, with
its inventory or taxpayer number recorded. § 8-27: records are "retained permanently". -/
def recordsDefense (bothLicensed documented carrierFromAfar numberRecorded : Bool)
    (transfereeLicensed : Bool := false) : Bool :=
  (bothLicensed && documented) || (transfereeLicensed && carrierFromAfar && numberRecorded)

example : recordsDefense false false true true = false ∧
    recordsDefense false false true true true = true := by decide

/-! ### § 8-30: used parts, rebuilder and repair lots -/

/-- § 8-30(d): a solid fence "at least eight feet in height" on a side "which extends
generally parallel to, and within 100 feet of any public street right-of-way" (`parallel`,
`streetFt`), and "at least six feet in height" on "All sides of the lot not included" in
that; (e)(3) "within three inches of the ground". Inches; feet to the street. **A choice:**
"within 100 feet" includes 100. -/
def fenceOk (heightIn gapIn streetFt : Nat) (parallel : Bool := true) : Bool :=
  decide ((if parallel && decide (streetFt ≤ 100) then 96 else 72) ≤ heightIn) && decide (gapIn ≤ 3)

/-- A six-foot fence is enough on a side that runs up to the street but not along it. -/
example : fenceOk 72 0 0 false = true ∧ fenceOk 72 0 0 = false := by decide

/-- § 8-30(h): the defense of "one unfenced rectangular area not exceeding ten feet by 100
feet". Feet. -/
def displayAreaOk (w l : Nat) : Bool := decide (min w l ≤ 10) && decide (max w l ≤ 100)

/-- § 8-30(i)(2): stored "at least six inches above the surface", with an affirmative defense
for parts that "were in process of disassembly and were situated within a 'disassembly
area'"; (j) vegetation not "more than nine inches". Inches. -/
def storedHighEnough (in_ : Nat) (inDisassemblyArea : Bool)
    (inProcessOfDisassembly : Bool := false) : Bool :=
  decide (6 ≤ in_) || (inProcessOfDisassembly && inDisassemblyArea)

example : storedHighEnough 0 true = false ∧ storedHighEnough 0 true true = true ∧
    storedHighEnough 0 false true = false := by decide
def vegetationOk (in_ : Nat) : Bool := decide (in_ ≤ 9)

/-- § 8-30(i)(3): a disassembly area "not to exceed 20 percent of the unimproved area
within the lot, or 21,780 square feet within the lot, whichever designation is smaller". -/
def disassemblyMax (unimprovedSqFt : Nat) : Nat := min (unimprovedSqFt / 5) 21_780

/-- The cap of 21,780 square feet (half an acre) binds from 108,900 square feet (two and
a half acres) of unimproved lot. -/
theorem disassembly_breakeven (a : Nat) : disassemblyMax a = 21_780 ↔ 108_900 ≤ a := by
  simp only [disassemblyMax]; constructor <;> intro h <;> omega

/-- § 8-30(o): "For automotive repair facilities", a defense to (c) and (d) for "a wrecked or
disabled vehicle" that is "owned by a person other than the owner" of the facility, "is being
stored at the automotive repair facility for the purpose of its repair there" and has been
there "for 30 days or less"; § 8-91(e): not for a body shop with storage privileges. -/
def repairStorageDefense (customersCar : Bool) (days : Nat)
    (bodyShopLicense forRepairThere repairFacility wreckedOrDisabled : Bool) : Bool :=
  repairFacility && wreckedOrDisabled && customersCar && forRepairThere && decide (days ≤ 30) &&
  !bodyShopLicense

example : repairStorageDefense true 30 false true true true = true ∧
    repairStorageDefense true 31 false true true true = false ∧
    repairStorageDefense true 10 true true true true = false ∧
    repairStorageDefense true 10 false false true true = false ∧
    repairStorageDefense true 10 false true false true = false ∧
    repairStorageDefense true 10 false true true false = false := by decide

/-! ## 3. Article II, Divisions 2 and 3: dealer's and salesman's licenses -/

/-- § 8-51 and § 8-58(g): a business defined in § 8-16 needs a license; § 8-64: only for
the business "specifically licensed"; § 8-54: one license per address; § 8-55: one per
person dealing at a place. -/
def licensesNeeded (addresses persons : Nat) : Nat := addresses * persons

def unlicensedOffense (inBusiness licensedForIt : Bool) : Bool := inBusiness && !licensedForIt

/-- § 8-52(d)–(f): a certificate of occupancy (or a receipt, for an initial or amended
license) for each structure, except for mobile repair businesses. -/
def occupancyOk (mobile initial certificate receipt : Bool) : Bool :=
  mobile || certificate || (initial && receipt)

/-- § 8-53(b): a mobile repair business delivers documentation "within 48 hours of the
inspection request". -/
def mobileDocsOnTime (hours : Nat) : Bool := decide (hours ≤ 48)

/-- § 8-57(b): an appeal to council "within ten days after the action of the automotive
board"; none if the denial rests on a § 1-10 conviction. § 8-66(c), § 8-82, § 8-89 use
the same appeal. -/
def councilAppealAllowed (section1_10 : Bool) (days : Nat) : Bool :=
  !section1_10 && decide (days ≤ 10)

/-- § 8-59: issuance needs approval, the fee and compliance. -/
def mayIssueLicense (approved paid complies : Bool) : Bool := approved && paid && complies

/-- § 8-60: "valid for one year from the date of issuance"; § 8-58(f): "No license ... may
be renewed more than 30 days after the date of its expiration". § 1-2: a year is a calendar
year. **A choice:** the license expires on the anniversary (`plusYears`, which takes 29
February to 28 February). -/
def dealerLicenseValid (issued today : Day) : Bool := decide (today < plusYears issued 1)
def dealerRenewable (issued renewed : Day) : Bool := decide (renewed ≤ (plusYears issued 1).plus 30)

/-- Issued 1 March 2027, the license is still good 365 days later, on 29 February 2028. -/
example : dealerLicenseValid (date 2027 3 1) (date 2028 2 29) = true ∧
    dealerLicenseValid (date 2027 3 1) (date 2028 3 1) = false ∧
    dealerRenewable (date 2027 3 1) (date 2028 3 31) = true ∧
    dealerRenewable (date 2027 3 1) (date 2028 4 1) = false := by decide

/-- § 8-58(c): "The following shall constitute the schedule of combination licenses". The
schedule, as printed. -/
def combinationSchedule : List String := []

/-- Finding: the schedule § 8-58(c) announces is empty as printed (the fees are in the
city fee schedule, which may also list the combinations). -/
theorem combination_schedule_empty : combinationSchedule.length = 0 := rfl

/-- § 8-62: an amended license "shall expire on the date of the expiration of the license
which it replaces"; a change of location reported "within 30 days". § 8-61: displayed. -/
def amendedExpiry (originalExpiry : Nat) : Nat := originalExpiry
def locationReportOnTime (days : Nat) : Bool := decide (days ≤ 30)

/-- § 8-66(a)(5): how a violation was committed: "either willfully or maliciously or by
reason of incompetence", or otherwise. -/
inductive ViolationManner where
  | willful | malicious | incompetence | otherwise
  deriving DecidableEq, Repr

/-- § 8-66(a)(5): violation "on more than one occasion, either willfully or maliciously or by
reason of incompetence" (one entry per occasion); (a)(1)–(4), (6)–(10) are other grounds
(Bool). -/
def revocationGround (violations : List ViolationManner) (otherGround : Bool) : Bool :=
  decide (1 < violations.countP (· != .otherwise)) || otherGround

/-- § 8-66(d): no new license of the same type "for a period of one year from the date of
revocation". -/
def mayReapply (revoked today : Day) : Bool := decide (plusYears revoked 1 ≤ today)

example : revocationGround [.willful] false = false ∧
    revocationGround [.willful, .incompetence] false = true ∧
    revocationGround [.otherwise, .otherwise] false = false := by decide
example : mayReapply (date 2027 3 1) (date 2028 2 29) = false ∧
    mayReapply (date 2027 3 1) (date 2028 3 1) = true := by decide

/-- § 8-81: a salesman's license to sell vehicles, trailers or used parts, "or to engage as a
storage lot operator"; § 8-86: shown "upon demand"; § 8-88: after a change of employer,
endorsed for a fee. -/
def salesmanOffense (sells licensed endorsedForEmployer : Bool)
    (operatesStorageLot : Bool := false) : Bool :=
  (sells || operatesStorageLot) && !(licensed && endorsedForEmployer)

example : salesmanOffense false false false true = true ∧ salesmanOffense false false false = false ∧
    salesmanOffense false true true true = false := by decide

/-- § 8-82: a photograph "not less than 1 1/2 inches by two inches". Eighths of an inch. -/
def photoOk (w h : Nat) : Bool := decide (12 ≤ w) && decide (16 ≤ h)

/-- § 8-87(a)–(b): a salesman's license expires "on the last day of the month of the
anniversary of the license holder's date of birth"; the first "on the last day of the
month of ... date of birth following the expiration of one year from issuance". Months
counted from year 0 (month `m` is calendar month `m % 12`). The month the first license
ends. -/
def firstExpiryMonth (issuedMonth birthMonth : Nat) : Nat :=
  let start := issuedMonth + 12
  start + (birthMonth + 12 - start % 12) % 12

/-- The first license runs from twelve to twenty-three months. -/
theorem first_license_length (i b : Nat) (hb : b < 12) :
    12 ≤ firstExpiryMonth i b - i ∧ firstExpiryMonth i b - i ≤ 23 ∧
    firstExpiryMonth i b % 12 = b := by
  simp only [firstExpiryMonth]; omega

/-- § 8-87(d): "No license that has lapsed for 90 days or more shall be renewed except upon
re-examination". -/
def needsReexamination (daysLapsed : Nat) : Bool := decide (90 ≤ daysLapsed)

/-! ## 4. Article II, Division 4: body shop with storage privileges -/

/-- § 8-92: (2) storage fees not "more than 25 percent of all income"; (3) "not less than
five parking spaces for every 1,000 square feet of gross floor area"; (5) a storage area
"not larger than seven and one-half marked parking spaces per 1,000 square feet"; "directly
across" means "50 percent or more of the tract frontages ... are parallel". -/
def bodyShopQualifies (storageIncome totalIncome parking storageSpaces gfaSqFt parallelPct : Nat)
    (equipped abutsMajor signs sameOrContiguous : Bool) : Bool :=
  equipped && decide (4 * storageIncome ≤ totalIncome) && decide (5 * gfaSqFt ≤ 1000 * parking) &&
  decide (2000 * storageSpaces ≤ 15 * gfaSqFt) && abutsMajor && signs &&
  (sameOrContiguous || decide (50 ≤ parallelPct))

/-- A 10,000 square foot shop needs 50 parking spaces and may store up to 75 vehicles. -/
example : bodyShopQualifies 25 100 50 75 10_000 0 true true true true = true ∧
    bodyShopQualifies 25 100 50 76 10_000 0 true true true true = false ∧
    bodyShopQualifies 26 100 50 75 10_000 0 true true true true = false := by decide

/-- § 8-93: (2) registration and inspection "current or not more than two months
expired"; (3) only in the storage enclosure, and the vehicles stored may not "exceed the
number of authorized storage spaces"; (4) out of outside storage "Within 30 days from the
date of its receipt"; (5) a fee "of not more than $11.00 per calendar day, or any portion of
a calendar day"; (6) notice mailed "within five days". `expired` is the last day the
sticker was good; § 1-2: calendar months. -/
def bodyShopStoreOk (expired today : Day) (daysStored : Nat) (consent inEnclosure : Bool)
    (vehiclesStored authorizedSpaces : Nat) : Bool :=
  consent && inEnclosure && decide (today ≤ plusMonths expired 2) && decide (daysStored ≤ 30) &&
  decide (vehiclesStored ≤ authorizedSpaces)

/-- A 76th vehicle in 75 authorized spaces is not allowed; two months from
31 December 2027 run to 29 February 2028 and no further. -/
example : bodyShopStoreOk (date 2027 12 31) (date 2028 2 29) 1 true true 75 75 = true ∧
    bodyShopStoreOk (date 2027 12 31) (date 2028 3 1) 1 true true 75 75 = false ∧
    bodyShopStoreOk (date 2027 12 31) (date 2028 2 29) 1 true true 76 75 = false := by decide

def bodyShopMaxFee (calendarDays : Nat) : Cents := perDay (dollars 11) calendarDays

def bodyShopNoticeOnTime (days : Nat) (signedWorkOrder : Bool) : Bool :=
  decide (days ≤ 5) || signedWorkOrder

/-- The most a body shop may charge for 30 days' storage: $330. -/
example : bodyShopMaxFee 30 = dollars 330 := by decide

/-- § 8-94(a): records kept "for two years from the date of their creation"; (b) a fee may
be charged only in full compliance. The day a record was created and the day it was
discarded. -/
def bodyShopRecordsKept (created discarded : Day) : Bool := decide (plusYears created 2 ≤ discarded)

example : bodyShopRecordsKept (date 2027 3 1) (date 2029 2 28) = false ∧
    bodyShopRecordsKept (date 2027 3 1) (date 2029 3 1) = true := by decide
def mayChargeStorage (fullyCompliant : Bool) : Bool := fullyCompliant

/-! ## 5. Article III, Division 1: wreckers, generally -/

/-- § 8-101 "Heavy-duty wrecker": a chassis "rated at five tons or greater" and a winch
"capable of lifting a minimum of 30,000 pounds". Pounds. -/
def heavyDuty (chassisLb winchLb : Nat) : Bool := decide (10_000 ≤ chassisLb) && decide (30_000 ≤ winchLb)

/-- § 8-101 "Nearest place of safety": from 10:00 p.m. to 6:00 a.m., a lighted lot manned
around the clock with a telephone; otherwise any licensed lot or safe place. Hour of day. -/
-- unlike Common.inWindow, the closing hour is excluded: 6:00 a.m. is not in the window
def nightWindow (hour : Nat) : Bool := decide (22 ≤ hour) || decide (hour < 6)

/-- Who may tow from a freeway, § 8-103(c). -/
inductive FreewayTower where
  | towAndGo | patsaCalledByPolice | ownerCalled | other
  deriving DecidableEq, Repr

/-- § 8-103(c)–(d): the owner's wrecker only if it "arrives at the location ... before the
law enforcement officer in charge ... directs the removal"; others have the (d) defenses
(police direction, a heavy-duty wrecker summoned, a traffic warning). -/
def freewayTowOffense (t : FreewayTower) (arrivedBeforeDirection defense : Bool) : Bool :=
  match t with
  | .towAndGo | .patsaCalledByPolice => false
  | .ownerCalled => !arrivedBeforeDirection && !defense
  | .other => !defense

/-! ## 6. Article III, Division 2: auto wreckers -/

/-- § 8-111(e)(2): except a heavy-duty wrecker, a chassis "rated at no less than one ton"
with dual rear wheels; mud flaps "no more than eight inches from the surface". (a): state
registration for a wrecker "used to perform any nonconsent tow" (`nonconsent`); (b): city
registration for one "used to perform any nonconsent tow on private property"
(`privateNonconsent`); (d): unlawful to "operate an auto wrecker without the proof of
registration being so attached". **A choice:** the medallion, which (d) issues as "proof of
registration", is asked only of a wrecker that (b) requires registered, although (d) says
"an auto wrecker": Occupations Code § 2308.201(b) bars a city from requiring registration of
a consent tow truck whose owner has no place of business there, and (f) renews registration
for wreckers that perform "non-consent tows". The (e)(2) equipment is still asked of every
wrecker ("Each auto wrecker"), though (e) is headed "Requirements for city registration".
The medallion a PATSA wrecker carries under § 8-126(b-1)(1) is not asked here. -/
def wreckerOk (heavy : Bool) (chassisLb : Nat) (dualRear lightsCushions : Bool) (flapIn : Nat)
    (stateReg cityReg medallion : Bool) (nonconsent : Bool := true)
    (privateNonconsent : Bool := true) : Bool :=
  (heavy || (decide (2_000 ≤ chassisLb) && dualRear)) && lightsCushions && decide (flapIn ≤ 8) &&
  (!(nonconsent || privateNonconsent) || stateReg) &&
  (!privateNonconsent || (cityReg && medallion))

/-- A consent-only wrecker needs neither registration nor, on the choice above, a medallion;
one making nonconsent tows from public places only needs the state's registration and not
the city's; one towing from private property without consent needs all three. -/
example : wreckerOk false 2000 true true 8 false false false false false = true ∧
    wreckerOk false 2000 true true 8 false false false true false = false ∧
    wreckerOk false 2000 true true 8 true false false true false = true ∧
    wreckerOk false 2000 true true 8 true false true true true = false ∧
    wreckerOk false 2000 true true 8 true true false true true = false ∧
    wreckerOk false 2000 true true 8 true true true true true = true := by decide

/-- The subsections of § 8-111. -/
inductive Sub8_111 where
  | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Which subsection states the requirements a wrecker must meet. -/
def Sub8_111.statesRequirements : Sub8_111 → Bool
  | .e => true
  | _ => false

/-- § 8-111(d): the police inspect "to determine compliance with the requirements of
subsection (d)". -/
def inspectionRefersTo : Sub8_111 := .d

/-- Finding: (d) points at itself; the requirements are in (e). -/
theorem wrecker_inspection_reference :
    inspectionRefersTo.statesRequirements = false ∧ Sub8_111.e.statesRequirements = true := by
  decide

/-- § 8-113: before a consent tow from a police scene, a written slip with (1) the exact
fee and terms, (2) the company, (3) the driver's name and license, (4) the wrecker's plate,
(5) the destination, (6) the vehicle. Count of items given. -/
def consentSlipOk (itemsGiven : Nat) (copiesToOfficerAndOwner : Bool) : Bool :=
  decide (6 ≤ itemsGiven) && copiesToOfficerAndOwner

/-- § 8-114: if the owner cannot be told, certified mail "within 48 hours", or, if a Monday
federal holiday prevents it, "within two hours of the time the post office reopens". -/
def diversionNoticeOnTime (hoursAfterTow : Nat) (mondayHoliday : Bool) (hoursAfterReopen : Nat) :
    Bool :=
  decide (hoursAfterTow ≤ 48) || (mondayHoliday && decide (hoursAfterReopen ≤ 2))

/-- § 8-115: no nonconsent tow from a public street or park except under an officer's
direction; § 8-116: no such tow without the officer's wrecker slip, and "No fee shall be
charged ... unless the wrecker driver has obtained a completed wrecker slip". -/
def publicTowOffense (fromPublic consent officerDirected slip : Bool) : Bool :=
  fromPublic && !consent && (!officerDirected || !slip)

def mayChargePoliceTow (slip : Bool) : Bool := slip

/-- § 8-117(d)(3): for a police-authorized tow unloaded "more than twenty miles from the
site", a mileage fee of "the number of miles in excess of twenty miles" times "not greater
than two percent of the applicable service charge". Cents. -/
def maxMileageFee (miles : Nat) (serviceCharge : Cents) : Cents := (miles - 20) * serviceCharge * 2 / 100

/-- Thirty miles on a $200 tow: at most $40 more; twenty miles, nothing. -/
example : maxMileageFee 30 20_000 = 4_000 ∧ maxMileageFee 20 20_000 = 0 := by decide

/-- § 8-117(a)–(e): a nonconsent tow needs a city wrecker driver license, goes straight to
a lot in the city, and is unloaded elsewhere only for (1) safety or breakdown, (2) a
transfer within 100 feet when the truck is needed, or (3) the owner's chosen place; no
fee for a transfer. -/
def unloadOk (atCityLot safetyTransfer nearTransfer ownerChoice : Bool) : Bool :=
  atCityLot || safetyTransfer || nearTransfer || ownerChoice

/-- § 8-118: "It is a defense to prosecution under this section that the vehicle is operated
by a law enforcement officer or is parked as directed by a law enforcement officer at the
scene." -/
def parkingDefense (operatedByOfficer parkedAsDirected : Bool) : Bool :=
  operatedByOfficer || parkedAsDirected

/-- § 8-118: "He shall not park his vehicle within a distance of 100 feet from a wrecked or
stalled vehicle". Feet. -/
def parkingOffense (feet : Nat) (directed : Bool) (operatedByOfficer : Bool := false) : Bool :=
  decide (feet ≤ 100) && !parkingDefense operatedByOfficer directed

example : parkingOffense 50 false true = false ∧ parkingOffense 50 false = true := by decide

/-- § 8-118: a wrecker may not stop where wreckers present equal wrecked vehicles,
"provided, that no more than two additional auto wreckers may remain ... when no law
enforcement officer is present". Reading 1: a permission for two more when no officer is
there. -/
def mayStopPermission (present vehicles : Nat) (officer : Bool) : Bool :=
  decide (present < vehicles) || (!officer && decide (present < vehicles + 2))

/-- Reading 2: a cap; the general rule governs, and the proviso only limits those who
remain. -/
def mayStopCap (present vehicles : Nat) (_officer : Bool) : Bool := decide (present < vehicles)

/-- Finding: with one wrecked car, one wrecker there and no officer, a second wrecker may
stop on reading 1 and not on reading 2. -/
theorem extra_wrecker_readings :
    mayStopPermission 1 1 false = true ∧ mayStopCap 1 1 false = false := by decide

/-- § 8-118: "an affirmative defense to prosecution that a law enforcement officer was present
and in control of the police scene at the time that the wrecker driver arrived and had called
the wrecker driver to the police scene or had asked the wrecker driver to cause his auto
wrecker to remain". **A choice:** it answers the stopping rule it follows, not the 100-foot
parking rule. -/
def calledByOfficerDefense (officerInControlOnArrival called askedToRemain : Bool) : Bool :=
  officerInControlOnArrival && (called || askedToRemain)

/-- § 8-118, the stopping rule: stopping where `mayStop` (either reading above) does not allow
it, with neither defense. -/
def stoppingOffense (mayStop calledByOfficer operatedByOfficer parkedAsDirected : Bool) : Bool :=
  !mayStop && !calledByOfficer && !parkingDefense operatedByOfficer parkedAsDirected

/-- A second wrecker the officer in control called commits no offense on either reading. -/
example : stoppingOffense (mayStopPermission 1 1 true) (calledByOfficerDefense true true false)
      false false = false ∧
    stoppingOffense (mayStopCap 1 1 true) (calledByOfficerDefense true false true)
      false false = false ∧
    stoppingOffense (mayStopCap 1 1 true) (calledByOfficerDefense true false false)
      false false = true := by decide

/-- § 8-119: no match or flame "within a distance of 50 feet in any direction" of an
accident. -/
def flameOffense (feet : Nat) : Bool := decide (feet ≤ 50)

/-- § 8-120: no hooking up without personally inspecting a legible, unaltered VIN, unless
carrying a written police transport authorization (a § 8-116 slip is not one). -/
def vinOffense (inspected legibleUnaltered transportAuthorization : Bool) : Bool :=
  !(inspected && legibleUnaltered) && !transportAuthorization

/-- § 8-121(d): "The provisions of this section shall not apply to vehicles detained for
police investigation or other purposes", "to vehicles towed from residential parking permit
areas pursuant to section 26-298", "or to tows on freeways conducted pursuant to section
8-127". -/
inductive Exempt8_121 where
  | detainedVehicle | residentialPermitArea | towAndGoFreeway
  deriving DecidableEq, Repr

/-- § 8-121(a): no removal or hook-up at a police scene until an officer authorizes, unless
(d) takes the tow out of § 8-121; § 8-128: no soliciting "until such time as all law
enforcement officers have departed"; § 8-129: obey lawful orders and do not knowingly
interfere. **A choice:** a detained vehicle is out of § 8-121 whoever hooks it up. The same
sentence of (d) goes on, "which may be removed by police department auto wreckers or as
otherwise directed by the law enforcement officer in charge of the police scene", which could
instead confine the exemption to those removals. -/
def sceneOffense (hookedBeforeAuthorization solicitedWhileOfficerPresent disobeyed : Bool)
    (exempt : Option Exempt8_121 := none) : Bool :=
  (hookedBeforeAuthorization && exempt.isNone) || solicitedWhileOfficerPresent || disobeyed

/-- A Tow and Go hook-up needs no officer's authorization; § 8-128 still applies to it. -/
example : sceneOffense true false false (some .towAndGoFreeway) = false ∧
    sceneOffense true false false = true ∧
    sceneOffense true true false (some .towAndGoFreeway) = true := by decide

/-- § 8-122: nonconsent tow fees "are inclusive of glass, parts, and debris cleanup ... for
services other than tows requiring heavy-duty wreckers". -/
def debrisChargeAllowed (nonconsent heavy : Bool) : Bool := !nonconsent || heavy

/-! ### § 8-123: towing charges -/

/-- § 8-123(c): a heavy-duty nonconsent tow is billed by the hour, "with a minimum charge of
two hours", counting the trip to the scene but not the return. Quarter hours. -/
def heavyBilledQuarters (toSceneQ onSceneQ _returnQ : Nat) : Nat := max 8 (toSceneQ + onSceneQ)

/-- The return trip never adds to the bill. -/
theorem return_not_billed (a b r r' : Nat) : heavyBilledQuarters a b r = heavyBilledQuarters a b r' := rfl

/-- § 8-123(f): an owner present before the vehicle is hooked up pays nothing; once
"lawfully hooked up ... but not towed from the scene", one-half the fee. "This section shall
not apply where the vehicle owner is unable to remove the vehicle from the scene immediately",
so then the ordinary fee stands: there is no free or half-price release, and the result is
the fee for the tow that goes ahead, whatever `hookedUp` and `towed` say when the owner asks.
**A choice:** "This section" means subsection (f); read as all of § 8-123 it would lift the
rate limits too. Cents. -/
def dropFee (hookedUp towed : Bool) (fee : Cents) (ownerCanRemove : Bool := true) : Cents :=
  if !ownerCanRemove then fee else if !hookedUp then 0 else if !towed then fee / 2 else fee

example : dropFee false false 10_000 false = 10_000 ∧ dropFee true false 10_000 false = 10_000 ∧
    dropFee false false 10_000 = 0 ∧ dropFee true false 10_000 = 5_000 := by decide

/-- § 8-123(g): a vehicle and its trailer "shall constitute two separate tows". -/
def towsCharged (withTrailer : Bool) : Nat := if withTrailer then 2 else 1

/-- § 8-123(d)(2): the annual adjustment weights: "one-half" for the all-items CPI and
"one-sixth each" for three others. In sixths, they add to one. -/
def weightsInSixths : List Nat := [3, 1, 1, 1]

theorem weights_add_up : weightsInSixths.foldl (· + ·) 0 = 6 := by decide

/-- § 8-123(d)(2): "rounded to the nearest increment of $0.50". Cents. -/
def roundToHalfDollar (amount : Cents) : Cents := (amount + 25) / 50 * 50

example : roundToHalfDollar 27_224 = 27_200 ∧ roundToHalfDollar 27_225 = 27_250 := by decide

/-- § 8-124: an oral or electronic report "within one hour" of a tow authorized by someone
other than the owner; § 8-125: for a repossession, a verbal report "within one hour" and a
written one "Within 72 hours". § 8-124 "shall not apply" to a tow authorized by a police
officer, parking compliance officer or designee (`officerAuthorized`) when the driver "has
signed the copy of the wrecker slip" the police keep. Minutes. -/
def thirdPartyReportOk (minutes : Nat) (officerAuthorized signedSlip : Bool := false) : Bool :=
  (officerAuthorized && signedSlip) || decide (minutes ≤ 60)
def repoReportsOk (verbalMin writtenHours : Nat) (electronic : Bool) : Bool :=
  (electronic || decide (verbalMin ≤ 60)) && decide (writtenHours ≤ 72)

example : thirdPartyReportOk 180 true true = true ∧ thirdPartyReportOk 180 true false = false ∧
    thirdPartyReportOk 180 = false := by decide

/-! ### §§ 8-126, 8-127: PATSA and Tow and Go -/

/-- § 8-126(b): the chief may refuse an operator with an agreement "terminated for cause
within the preceding period of five years". Years since. -/
def mayRefusePatsa (yearsSinceTermination : Option Nat) : Bool :=
  (yearsSinceTermination.map fun y => decide (y < 5)).getD false

/-- § 8-126(b-1)(4): the equipment minimums. "Three flares" seen at "not less than 600 feet"
or "Three emergency reflective triangles"; "A container to carry glass and debris"; broom
handle "not less than 36 inches" and head "not less than 18 inches"; "No less than five
gallons" of sand; shovel edge "not less than nine inches", handle 36; bar 36 inches; "one
ten pound fire extinguisher or two five pound". -/
structure Kit where
  flares : Nat
  /-- the distance at which each flare can be seen -/
  flareFt : Nat
  /-- reflective triangles meeting Federal Motor Vehicle Safety Standard No. 125 -/
  triangles : Nat
  debrisContainer : Bool
  broomHandleIn : Nat
  broomHeadIn : Nat
  sandGal : Nat
  shovelEdgeIn : Nat
  shovelHandleIn : Nat
  barIn : Nat
  /-- extinguisher weights, pounds -/
  extinguishers : List Nat
  deriving DecidableEq, Repr

def Kit.ok (k : Kit) : Bool :=
  ((decide (3 ≤ k.flares) && decide (600 ≤ k.flareFt)) || decide (3 ≤ k.triangles)) &&
  decide (36 ≤ k.broomHandleIn) && decide (18 ≤ k.broomHeadIn) &&
  decide (5 ≤ k.sandGal) && k.debrisContainer &&
  decide (9 ≤ k.shovelEdgeIn) && decide (36 ≤ k.shovelHandleIn) && decide (36 ≤ k.barIn) &&
  (k.extinguishers.any (10 ≤ ·) || decide (2 ≤ k.extinguishers.countP (5 ≤ ·)))

/-- Three triangles serve in place of flares; one flare does not, nor a truck with no debris
container. -/
example :
    let k : Kit := ⟨0, 0, 3, true, 36, 18, 5, 9, 36, 36, [10]⟩
    k.ok = true ∧ ({ k with triangles := 0, flares := 3, flareFt := 600 } : Kit).ok = true ∧
    ({ k with triangles := 0, flares := 1, flareFt := 600 } : Kit).ok = false ∧
    ({ k with debrisContainer := false } : Kit).ok = false := by decide

/-- § 8-126(e)(1): "No tow hereunder shall exceed a maximum distance of 20 miles unless the
tow destination is located within the zone." -/
def patsaDistanceOk (miles : Nat) (destInZone : Bool) : Bool := destInZone || decide (miles ≤ 20)

/-- § 8-127(2): a Tow and Go term "shall not exceed five years". -/
def towAndGoTermOk (years : Nat) : Bool := decide (years ≤ 5)

/-- § 8-127(5): a stalled shoulder vehicle whose owner cannot pay goes to a lot that "will
not charge any storage-related fees for the first 48 hours"; (6) "during the period each
day from 10:00 p.m. to 6:00 a.m.", with no safe place, to one that charges nothing "for
the first 24 hours". The free hours each clause requires. -/
def freeHours (ownerCannotPay : Bool) (hour : Nat) (noSafePlace : Bool) : List Nat :=
  (if ownerCannotPay then [48] else []) ++ (if nightWindow hour && noSafePlace then [24] else [])

/-- Finding: at 11 p.m., a shoulder vehicle whose owner cannot pay and for which there is no
safe place falls under both, with 48 and 24 free hours; by day the same owner gets 48, by
night under (6) alone only 24. -/
theorem free_storage_overlap :
    freeHours true 23 true = [48, 24] ∧ freeHours true 14 true = [48] ∧
    freeHours false 23 true = [24] := by decide

/-! ### §§ 8-131 to 8-137: wrecker driver licenses -/

/-- A wrecker driver applicant. -/
structure Applicant where
  age : Nat
  stateLicenses : Bool
  /-- an initial application (§ 8-131(d)(3) asks the course only of these) -/
  initial : Bool
  /-- the day of a TEA-approved defensive driving course -/
  defensiveDrivingCourse : Option Day
  section1_10Conviction : Bool
  /-- the day of each at-fault accident -/
  atFaultAccidents : List Day
  warrants : Bool
  /-- days before the application that the drug screen was given -/
  drugTestDaysBefore : Option Nat
  /-- the day of the application -/
  applied : Day
  /-- a PATSA wrecker driver (§ 8-132(d)) -/
  patsaDriver : Bool := false
  /-- subject to random drug tests (§ 8-132(d)) -/
  randomDrugTests : Bool := false
  deriving DecidableEq, Repr

/-- § 8-131(d)(5): "Not have been involved in more than two motor vehicle accidents within
any 12 month period during the preceding 36 months" at fault, by the days of the
accidents. § 1-2: calendar months. **A choice:** an accident counts until the day
36 months after it, and each 12 months starts on one of those accidents and stops
short of the day 12 months later. -/
def accidentsOk (accidents : List Day) (applied : Day) : Bool :=
  let recent := accidents.filter fun d => applied < plusMonths d 36
  recent.all fun d => decide ((recent.filter fun e => d ≤ e && e < plusMonths d 12).length ≤ 2)

/-- § 8-132(d): a drug screen is "required for original applicants and all renewals;
provided, however, that a PATSA wrecker driver who is subject to random drug tests is not
required to submit a drug test for a license renewal". -/
def drugScreenRequired (a : Applicant) : Bool := a.initial || !(a.patsaDriver && a.randomDrugTests)

/-- § 8-131(d): the qualifications for a wrecker driver license ((3): "For the initial
application", a defensive driving course "within the preceding 12 months"), with
§ 8-132(a)(5), (d): a drug screen "within the 30 days preceding the date of the
application", where `drugScreenRequired`. The 12 months are calendar months
(§ 1-2). **A choice:** the course counts through the same date a year on, though
(d)(5)'s "preceding 36 months" leaves that day out (`accidentsOk`,
`CaseLaw.courseTwelveMonths`). -/
def driverQualified (a : Applicant) : Bool :=
  decide (18 ≤ a.age) && a.stateLicenses &&
  (!a.initial ||
    (a.defensiveDrivingCourse.map fun c => decide (a.applied ≤ plusMonths c 12)).getD false) &&
  !a.section1_10Conviction && accidentsOk a.atFaultAccidents a.applied && !a.warrants &&
  (!drugScreenRequired a || (a.drugTestDaysBefore.map fun d => decide (d ≤ 30)).getD false)

/-- A PATSA driver under random testing renews without a new screen; the same driver's
initial application needs one. -/
example :
    let a : Applicant := ⟨30, true, false, none, false, [], false, none, date 2028 3 1, true, true⟩
    driverQualified a = true ∧
    driverQualified { a with initial := true, defensiveDrivingCourse := some (date 2028 2 1) }
      = false ∧
    driverQualified { a with randomDrugTests := false } = false := by decide

/- A course on 1 March 2027 is within the preceding 12 months on 1 March 2028,
366 days later, and not the day after. -/
example :
    let a : Applicant :=
      ⟨30, true, true, some (date 2027 3 1), false, [], false, some 1, date 2028 3 1, false, false⟩
    driverQualified a = true ∧ driverQualified { a with applied := date 2028 3 2 } = false := by
  decide

/-- § 8-131(e): a trainee needs only items (1), (2), (4) and (6). -/
def traineeQualified (a : Applicant) : Bool :=
  decide (18 ≤ a.age) && a.stateLicenses && !a.section1_10Conviction && !a.warrants

/-- Every qualified driver is a qualified trainee. -/
theorem driver_is_trainee (a : Applicant) (h : driverQualified a = true) :
    traineeQualified a = true := by
  simp only [driverQualified, traineeQualified, Bool.and_eq_true] at *
  obtain ⟨⟨⟨⟨⟨⟨h1, h2⟩, _⟩, h4⟩, _⟩, h6⟩, _⟩ := h
  exact ⟨⟨⟨h1, h2⟩, h4⟩, h6⟩

/-- Three at-fault accidents within twelve months disqualify; three spread over three
years do not. 1 March 2027 to 29 February 2028 is one twelve-month period. -/
example :
    accidentsOk [date 2027 12 1, date 2027 8 1, date 2027 3 1] (date 2028 1 1) = false ∧
    accidentsOk [date 2027 12 1, date 2026 11 1, date 2025 10 1] (date 2028 1 1) = true ∧
    accidentsOk [date 2027 3 1, date 2027 6 1, date 2028 2 29] (date 2028 6 1) = false ∧
    accidentsOk [date 2027 3 1, date 2027 6 1, date 2028 3 1] (date 2028 6 1) = true := by decide

/-- § 8-132(c): a trainee license "shall expire on the sixty-first day after the date of
issuance and may not be renewed"; a reduced-fee driver application "within 90 days after
the expiration" (§ 8-133: "has, or has had within past 90 days"). Days since issuance. -/
def traineeValid (days : Nat) : Bool := decide (days < 61)
def reducedFee (daysSinceTraineeExpired : Nat) : Bool := decide (daysSinceTraineeExpired ≤ 90)

/-- § 8-134(a)(3): denial if a license was "revoked during the preceding one year
period" (a calendar year, § 1-2); (e) the appeal "within 15 days after the date that notice
... is placed in the United States mail". The day of revocation, if any, and of the
application. -/
def deniedForRevocation (revoked : Option Day) (applied : Day) : Bool :=
  (revoked.map fun r => decide (applied < plusYears r 1)).getD false

example : deniedForRevocation (some (date 2027 3 1)) (date 2028 2 29) = true ∧
    deniedForRevocation (some (date 2027 3 1)) (date 2028 3 1) = false := by decide
def driverAppealOnTime (daysAfterMailing : Nat) : Bool := decide (daysAfterMailing ≤ 15)

/-- § 8-134(b): the chief "may consider an applicant to have been convicted" when "charged
with an offense listed in section 1-10 of this Code pertaining to wrecker drivers"
(`listedWreckerOffense`) and a plea of guilty or nolo contendere was followed by deferred
adjudication, supervision, and dismissal. Whether he may, not that he must. -/
def mayTreatAsConvicted (plea deferred dismissed : Bool)
    (listedWreckerOffense : Bool := false) : Bool :=
  listedWreckerOffense && plea && deferred && dismissed

/-- § 8-134(b): in those instances, "and in accordance with Texas Occupations Code section
53.021", he "may propose denial" on "his determination that the applicant may pose a continued
threat to public safety", or that the job would give "an opportunity to repeat the prohibited
conduct". § 53.021(c)–(d): after such a dismissal the person may be considered convicted only
if the offense is one "described by Article 62.001(5)", or supervision was completed "less
than five years before the date the person applied", or a conviction would make the person
ineligible "by operation of law"; (e): (c) does not apply to a license to provide law
enforcement, health, education, safety or certain financial services (`exemptLicense`).
`completedAgo`: months from the end of supervision to the application. -/
def mayProposeDenial (mayTreat continuedThreat opportunityToRepeat : Bool) (completedAgo : Nat)
    (art62Offense ineligibleByLaw exemptLicense : Bool := false) : Bool :=
  mayTreat && (exemptLicense || art62Offense || decide (completedAgo < 60) || ineligibleByLaw) &&
  (continuedThreat || opportunityToRepeat)

example : mayTreatAsConvicted true true true = false ∧ mayTreatAsConvicted true true true true = true ∧
    mayProposeDenial true false false 24 = false ∧ mayProposeDenial true true false 24 = true := by
  decide

/-- Ten years after supervision ended, a threat finding is not enough for an offense outside
art. 62.001(5) that would not disqualify by law. -/
example : mayProposeDenial true true true 120 = false ∧
    mayProposeDenial true true false 120 true = true := by decide

/-- § 8-136(a): a wrecker driver license "may be renewed by filing an application ... at
least 30 days prior to the expiration". Day numbers. -/
def renewalFiledInTime (expiry filed : Nat) : Bool := decide (filed + 30 ≤ expiry)

/-- § 8-136(a): "No license shall be renewed more than 30 days after the date of its
expiration." -/
def renewalNotTooLate (expiry renewed : Nat) : Bool := decide (renewed ≤ expiry + 30)

/-- Reading 1: the filing rule is a condition of every renewal. -/
def renewableStrict (expiry filed renewed : Nat) : Bool :=
  renewalFiledInTime expiry filed && renewalNotTooLate expiry renewed

/-- Reading 2: "may be renewed by filing ... at least 30 days prior" is the route for an
on-time renewal; a late one is allowed up to 30 days after expiration, as § 8-58(f)
allows for dealer licenses. -/
def renewableGrace (expiry _filed renewed : Nat) : Bool := renewalNotTooLate expiry renewed

/-- An application filed after expiration never meets the filing rule. -/
theorem late_filing_never_timely (expiry filed : Nat) (h : expiry < filed) :
    renewalFiledInTime expiry filed = false := by
  simp only [renewalFiledInTime]
  exact decide_eq_false (by omega)

/-- Finding: a renewal filed and granted ten days after expiration fails reading 1 and
passes reading 2. On reading 1 the "30 days after" clause still limits an application filed
on time: it may be granted ten days after expiration, not thirty-one. -/
theorem late_renewal_readings :
    renewableStrict 100 110 110 = false ∧ renewableGrace 100 110 110 = true ∧
    renewableGrace 100 131 131 = false ∧
    renewableStrict 100 70 110 = true ∧ renewableStrict 100 70 131 = false := by decide

/-- § 8-137(b): a driver whose state license is suspended or revoked notifies the chief
"within three days"; the city license is revoked automatically. -/
def stateSuspensionNoticeOnTime (days : Nat) : Bool := decide (days ≤ 3)

/-! ## 7. Article III, Division 3: nonconsent storage lots

Every rule of the division is for a lot to which the division applies
(`division3Applies`). -/

/-- § 8-141(b): "The provisions of this division do not apply to a vehicle storage facility
operated by a person licensed under the Texas Motor Vehicle Commission Code (chapter 2301,
Texas Occupations Code)." -/
def division3Applies (chapter2301Licensee : Bool) : Bool := !chapter2301Licensee

/-- § 8-141(c): "not less than 1.25 acres of contiguous space"; lots operated on or before
February 23, 2022 are exempt if never lapsed "longer than 90 days". Square feet. -/
def lotAreaOk (sqFt : Nat) (operatedSince : Day) (longestLapseDays : Nat)
    (chapter2301Licensee : Bool := false) : Bool :=
  !division3Applies chapter2301Licensee || decide (54_450 ≤ sqFt) ||
  (decide (operatedSince ≤ date 2022 2 23) && decide (longestLapseDays ≤ 90))

/-- A 20,000 square foot lot opened in 2024 is too small, unless a chapter 2301 licensee
runs it. -/
example : lotAreaOk 20_000 (date 2024 1 1) 0 = false ∧
    lotAreaOk 20_000 (date 2024 1 1) 0 true = true := by decide

/-- 1.25 acres is 54,450 square feet. -/
example : 43_560 * 5 / 4 = 54_450 := by decide

/-- § 8-142: only lots with a PPSLA may store tows made under a city officer's authority;
§ 8-145: only at the state-licensed location; § 8-171(a): operated only by the owner and the
operator. -/
def storeOffense (policeTow ppsla atLicensedLocation : Bool) : Bool :=
  (policeTow && !ppsla) || !atLicensedLocation

/-- § 8-171(b): "Except for nonconsent storage lot owners, all individuals who release
vehicles at nonconsent storage lots must have a storage lot operator's license". -/
def mayRelease (lotOwner operatorLicense : Bool) : Bool := lotOwner || operatorLicense

example : mayRelease true false = true ∧ mayRelease false false = false := by decide

/-- § 8-143(b): refusal if a PPSLA was terminated or a state license revoked "within the
preceding five-year period"; (c)(1)c. of a corporation, list "each person owning a
controlling interest", and only "If no single person owns a controlling interest" each
"person who owns 20 percent or more". -/
def mustList (pct : Nat) (ownsControl : Bool := false) (someoneControls : Bool := false) : Bool :=
  ownsControl || (!someoneControls && decide (20 ≤ pct))

/-- § 8-143(c)(1)c: if an entity holds the controlling interest, also "each individual who
owns 20 percent or more of the interest in any such entity". -/
def mustListOfControllingEntity (pctOfEntity : Nat) : Bool := decide (20 ≤ pctOfEntity)

/-- Owners of 75 and 25 percent: only the controlling owner is listed. -/
example : mustList 75 true true = true ∧ mustList 25 false true = false ∧ mustList 25 = true := by
  decide

/-- § 8-143(c)(6): convicted "within the five years immediately preceding the application
date", or in "jail or prison within the five years" due to a conviction; convictions for
traffic offenses no greater than Class C are not listed. **A choice:** that exception covers
jail for such a conviction too. The closing sentence ("convicted of any offense required to
be listed on the application or been in jail or prison due to a conviction") puts "required
to be listed" on the first limb only, which leans the other way. -/
def convictionListed (yearsAgo : Nat) (classCTraffic : Bool)
    (yearsSinceJail : Option Nat := none) : Bool :=
  !classCTraffic && (decide (yearsAgo < 5) ||
    (yearsSinceJail.map fun y => decide (y < 5)).getD false)

/-- Convicted seven years ago and released two years ago: listed. -/
example : convictionListed 7 false (some 2) = true ∧ convictionListed 7 false = false := by decide

/-- § 8-144(a): the bond is for an "owner who has not executed a current, valid PPSLA". -/
def bondRequired (currentPpsla : Bool) (chapter2301Licensee : Bool := false) : Bool :=
  !currentPpsla && division3Applies chapter2301Licensee

/-- § 8-144(b): a new lot's bond is "$5,000 for the first year"; later, "the average of the
previous 12 months of release fees". Release fees per month. Zero where § 8-144 asks no
bond: of a PPSLA holder (whose bond is set in the agreement, § 8-143(g)) or a chapter 2301
licensee (§ 8-141(b)). -/
def bondAmount (firstYear : Bool) (monthlyFees : List Cents) (currentPpsla : Bool := false)
    (chapter2301Licensee : Bool := false) : Cents :=
  if !bondRequired currentPpsla chapter2301Licensee then 0
  else if firstYear then dollars 5_000 else monthlyFees.foldl (· + ·) 0 / 12

example : bondAmount true [] = dollars 5_000 ∧ bondAmount true [] true = 0 ∧
    bondAmount true [] false true = 0 := by decide

/-- § 8-144(c), § 8-183(e): the § 8-123(e) fees are remitted "not later than the 15th day of
the month following the month the fees are collected"; (d) a surety gives "not less than
30 calendar days written notice of cancellation". -/
def remittedOnTime (dayOfNextMonth : Nat) : Bool := decide (dayOfNextMonth ≤ 15)
def cancellationNoticeOk (days : Nat) : Bool := decide (30 ≤ days)

/-- § 8-146: records produced by someone who arrives "within 30 minutes" of a request, and
kept "for two years from the date of the last transaction"; § 8-173: a corrected plate or
VIN reported "within 30 minutes" of delivery. -/
def recordsProducedOnTime (minutes : Nat) : Bool := decide (minutes ≤ 30)
def recordsKept (lastTransaction discarded : Day) : Bool :=
  decide (plusYears lastTransaction 2 ≤ discarded)

example : recordsKept (date 2027 3 1) (date 2029 2 28) = false ∧
    recordsKept (date 2027 3 1) (date 2029 3 1) = true := by decide

/-- § 8-147: no police department member may own a nonconsent lot or a PATSA tow company;
other officials only where a conflict exists; members of the automotive board are exempt. -/
def conflictOffense (police boardMember ownsLotOrPatsa otherOfficialWithConflict : Bool) : Bool :=
  !boardMember && ((police && ownsLotOrPatsa) || otherOfficialWithConflict)

/-- § 8-17 puts a tow company owner and a storage lot owner on the board (positions five
and six); § 8-147 does not reach them. -/
example : conflictOffense false true true false = false := by decide

/-- § 8-172(a): notice of a name change "at least ten days before"; (b)(5) the phone
message must say vehicles "will be released within one hour after a request"; (b)(1) the
§ 8-30 fence, unless first under a PPSLA "on or before December 18, 2013" and never lapsed
"longer than 90 days". -/
def nameChangeNoticeOk (daysBefore : Nat) : Bool := decide (10 ≤ daysBefore)
def releasePromiseOk (minutes : Nat) : Bool := decide (minutes ≤ 60)
def fenceRequired (firstPpsla : Day) (longestLapseDays : Nat) : Bool :=
  !(decide (firstPpsla ≤ date 2013 12 18) && decide (longestLapseDays ≤ 90))

/-- § 8-174: towed vehicles kept inside the fence; § 8-176: an owner may inspect the
wrecker slip without paying; § 8-180: the payment window clear and untinted. -/
def lotConductOk (insideFence slipShownFree windowClear : Bool) : Bool :=
  insideFence && slipShownFree && windowClear

/-- § 8-177: a release or waiver may be requested only if the vehicle is released "without
any charges" and no hearing was held "pursuant to chapter 685 of the Texas Transportation
Code". -/
def waiverAllowed (charges : Nat) (hearingHeld : Bool) : Bool := charges == 0 && !hearingHeld

/-- The chapter § 8-177 cites. Finding: none of it is in the corpus. -/
def chapter685Cited : List (Code × String) := [(.TN, "685.001"), (.TN, "685.002")]

#guard !(citesExist chapter685Cited)

/-- § 8-179(b), (d): no accepting a vehicle with a missing, illegible or altered VIN, unless
an auto theft officer authorizes in writing. § 8-181: no "nonconsent tow" from a driver
without a city wrecker license, unless the tow is for another government or another police
agency. -/
def acceptOffense (vinBad theftAuthorization unlicensedDriver otherAgency : Bool)
    (nonconsent : Bool := true) : Bool :=
  (vinBad && !theftAuthorization) || (nonconsent && unlicensedDriver && !otherAgency)

/-- A consent tow from a driver with no city license is not a § 8-181 offense. -/
example : acceptOffense false false true false false = false ∧
    acceptOffense false false true false = true := by decide

/-- § 8-182(b): every Monday, tows "between 8:00 a.m. on the Monday immediately preceding
the date of the report and 8:00 a.m. on the Monday on which the report is made". Hours
since a Monday 0:00; report `k` covers this. **A choice:** "between" includes both ends. -/
def inReport (k hour : Nat) : Bool :=
  decide (168 * k + 8 ≤ hour) && decide (hour ≤ 168 * (k + 1) + 8)

/-- Finding: a tow delivered at exactly 8:00 a.m. Monday is on two weekly reports (on the
inclusive choice; read exclusively, on none). -/
theorem monday_eight_in_two_reports : inReport 0 176 = true ∧ inReport 1 176 = true := by decide

/-- Every other hour is on exactly one. -/
theorem other_hours_one_report (k h : Nat) (h1 : 168 * k + 8 < h) (h2 : h < 168 * (k + 1) + 8) :
    inReport k h = true ∧ inReport (k + 1) h = false := by
  constructor
  · simp only [inReport, Bool.and_eq_true, decide_eq_true_eq]; omega
  · have hn : ¬ (168 * (k + 1) + 8 ≤ h) := by omega
    simp [inReport, hn]

/-- § 8-183(b), Occupations Code § 2303.155(b)(3), (d): storage "for each day or portion of
a day", $20 for a vehicle not longer than 25 feet and $35 if longer, a day running "at
midnight" to "the next following midnight"; but "a daily storage fee may not be charged
for more than one day if the vehicle remains at the facility for less than 12 hours".
Minutes since a midnight. -/
def daysCharged (inMin outMin : Nat) : Nat :=
  if outMin - inMin < hm 12 0 then 1 else outMin / minutesPerDay - inMin / minutesPerDay + 1

/-- Occupations Code § 2303.155(e), which by (g) "controls over any conflicting municipal
ordinance" (and is the stricter, § 8-141(e)): the fee runs "for not more than five days
before the date notice is mailed or published" (for a car of another state, before the
request for owner information is sent) and "for each day ... after". `noticeMin` is when
that was done, `none` if never. **A choice:** the day of the notice itself, neither "before"
nor "after" it, is charged; so are the days between an out-of-state request and the notice,
which (e)(3), counting from the notice, does not reach on its face. The later start that § 2303.151(f)(2) puts on a late notice is
not modelled. -/
def chargeableDays (inMin outMin : Nat) (noticeMin : Option Nat) : Nat :=
  let total := daysCharged inMin outMin
  let before := match noticeMin with
    | none => total
    | some n => min total (n / minutesPerDay - inMin / minutesPerDay)
  min before 5 + (total - before)

/-- `shortFee` and `longFee` are the daily fees in effect: by default the statute's base
amounts, which the commission may adjust (§ 2303.1552). -/
def maxStorageFee (lengthFt inMin outMin : Nat) (noticeMin : Option Nat := none)
    (shortFee : Cents := dollars 20) (longFee : Cents := dollars 35) : Cents :=
  perDay (if lengthFt ≤ 25 then shortFee else longFee) (chargeableDays inMin outMin noticeMin)

/-- Thirty days held: with no notice, five days, $100; notice on the third day, all 30. For a
car of another state whose request for owner information goes out on the eleventh day (its
notice is due by the fourteenth after receipt, § 2303.151(b)), 25 days. For a Texas car an
eleventh-day notice is late (§ 2303.151(a)), and § 2303.151(f)(2), not modelled, cuts the
$500 further. -/
example : maxStorageFee 15 0 (29 * minutesPerDay + hm 12 0) = dollars 100 ∧
    maxStorageFee 15 0 (29 * minutesPerDay + hm 12 0) (some (10 * minutesPerDay)) = dollars 500 ∧
    maxStorageFee 15 0 (29 * minutesPerDay + hm 12 0) (some (2 * minutesPerDay)) = dollars 600 := by
  decide

/-- A car stored from 11:50 p.m. to 12:10 a.m. crosses midnight but stays under 12 hours:
one day, $20. From 11:50 p.m. to 1:00 p.m. the next day, two days, $40. -/
example : maxStorageFee 15 (hm 23 50) (minutesPerDay + hm 0 10) = dollars 20 ∧
    maxStorageFee 15 (hm 23 50) (minutesPerDay + hm 13 0) = dollars 40 := by decide

/-- § 8-93(5) and § 8-183(b) compared: a body shop's $11 a day against the state's $20. -/
example : bodyShopMaxFee 1 < maxStorageFee 15 0 1 := by decide

/-- § 8-186(a): vehicles towed with consent are not auctioned; (b)(2) if the operator
cancels an auction, "all storage charges ... will be suspended and shall not accrue". -/
def auctionable (nonconsent : Bool) : Bool := nonconsent
def storageAccrues (operatorCancelledAuction : Bool) : Bool := !operatorCancelledAuction

/-! ### Questions for case law -/

namespace CaseLaw

def priorToAndWithin : OpenQuestion where
  sections := [(.TN, "501.091")]
  question := "Houston Code § 8-22: does 'prior to and within five days of the date of such \
    sale' require the filing in the five days before the sale, or allow it before the sale \
    or up to five days after?"
  assumed := "Both readings are modelled (`filingBeforeWithin5`, `filingBeforeOrAfter5`)."

def extraWreckers : OpenQuestion where
  sections := [(.OC, "2308.001")]
  question := "Houston Code § 8-118: does 'no more than two additional auto wreckers may \
    remain at a police scene when no law enforcement officer is present' permit two \
    wreckers beyond the number of wrecked vehicles, or only cap those that remain?"
  assumed := "Both readings are modelled (`mayStopPermission`, `mayStopCap`)."

def boardTerms : OpenQuestion where
  sections := [(.OC, "2301.002")]
  question := "Houston Code § 8-17(b): with four-year terms, are appointments 'on or before \
    January 2nd of each year' made to every position or only to positions whose terms end?"
  assumed := "Only to expiring positions; the literal reading is shown in \
    `annual_appointments_four_year_terms`."

def lateRenewal : OpenQuestion where
  sections := [(.OC, "2308.001")]
  question := "Houston Code § 8-136(a): may a wrecker driver license be renewed up to 30 days \
    after expiration when the renewal must be filed at least 30 days before it?"
  assumed := "Both readings are modelled (`renewableStrict`, `renewableGrace`); the grace \
    reading matches § 8-58(f) and lets the 'more than 30 days after' clause reach late \
    filings as well as late approvals."

def officerCalledDefenseReach : OpenQuestion where
  sections := [(.OC, "2308.001")]
  question := "Houston Code § 8-118: does the affirmative defense for a wrecker driver whom \
    an officer in control called or asked to remain reach the 100-foot parking rule, or only \
    the rule on the number of wreckers at the scene?"
  assumed := "Only the number rule (`calledByOfficerDefense`, `stoppingOffense`)."

def medallionConsentOnly : OpenQuestion where
  sections := [(.OC, "2308.201")]
  question := "Houston Code § 8-111(d)-(e): do the medallion (d) and the equipment list (e)(2) \
    reach a wrecker that (b) does not require to be registered with the city, such as one used \
    only for consent tows?"
  assumed := "The medallion no, as it is proof of registration (Occupations Code § 2308.201(b) \
    limits registering consent tow trucks); the equipment yes, as (e)(2) says 'Each auto \
    wrecker' (`wreckerOk`)."

def detainedVehicleRemoval : OpenQuestion where
  sections := [(.OC, "2308.001")]
  question := "Houston Code § 8-121(d): is a vehicle detained for police investigation outside \
    § 8-121 whoever removes it, or only when removed by a police wrecker or as the officer in \
    charge directs?"
  assumed := "Whoever removes it (`sceneOffense`, `Exempt8_121.detainedVehicle`)."

def dropFeeException : OpenQuestion where
  sections := [(.OC, "2308.001")]
  question := "Houston Code § 8-123(f): does 'This section shall not apply where the vehicle \
    owner is unable to remove the vehicle' lift only subsection (f) or all of § 8-123?"
  assumed := "Only subsection (f) (`dropFee`)."

def noticeDayStorage : OpenQuestion where
  sections := [(.OC, "2303.155")]
  question := "Occupations Code § 2303.155(e), applied by Houston Code § 8-183(b): is the \
    daily storage fee chargeable for the day notice is mailed, which is neither 'before' nor \
    'after' that date, and for a car of another state for the days between the request for \
    owner information and the notice?"
  assumed := "Yes (`chargeableDays`)."

def classCJail : OpenQuestion where
  sections := [(.OC, "53.021")]
  question := "Houston Code § 8-143(c)(6): must an applicant list jail time served within \
    five years for a Class C traffic conviction, which itself need not be listed?"
  assumed := "No (`convictionListed`)."

def yearFromDate : OpenQuestion where
  sections := [(.OC, "2301.002")]
  question := "Houston Code §§ 1-2, 8-60, 8-66(d), 8-94(a), 8-134(a)(3), 8-146(d): on what \
    day does a period of one or two years counted from a date end, and is that day inside it?"
  assumed := "On the anniversary (`plusYears`: 28 February for a 29 February start), when a \
    license is no longer valid and a new application or disposal of records is allowed."

def accidentMonths : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 8-131(d)(5): when does an accident leave 'the preceding 36 \
    months', and where does 'any 12 month period' begin and end?"
  assumed := "It leaves on the day 36 months after it; a period starts on an accident and \
    stops short of the day 12 months later (`accidentsOk`)."

theorem accidentMonths_settled : Settled accidentMonths := sorry

def courseTwelveMonths : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 8-131(d)(3): is a course completed on the same date a year \
    before the application 'within the preceding 12 months'?"
  assumed := "Yes (`driverQualified`), while an accident on the matching day is outside \
    (d)(5)'s 36 months (`accidentsOk`)."

theorem courseTwelveMonths_settled : Settled courseTwelveMonths := sorry
theorem priorToAndWithin_settled : Settled priorToAndWithin := sorry
theorem extraWreckers_settled : Settled extraWreckers := sorry
theorem boardTerms_settled : Settled boardTerms := sorry
theorem lateRenewal_settled : Settled lateRenewal := sorry
theorem officerCalledDefenseReach_settled : Settled officerCalledDefenseReach := sorry
theorem medallionConsentOnly_settled : Settled medallionConsentOnly := sorry
theorem detainedVehicleRemoval_settled : Settled detainedVehicleRemoval := sorry
theorem dropFeeException_settled : Settled dropFeeException := sorry
theorem noticeDayStorage_settled : Settled noticeDayStorage := sorry
theorem classCJail_settled : Settled classCJail := sorry
theorem yearFromDate_settled : Settled yearFromDate := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch08AutoDealersWreckers
