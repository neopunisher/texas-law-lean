import TxLaw.Rules.Core
import TxLaw.Rules.Houston.Common
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 15: business programs (Articles V, VI, XI, XII)

Written from the printed code (Supplement No. 92; Chapter 15 as amended through
Ord. No. 2025-378). The rest of the chapter is in `Ch15Contracts.lean`.

Written out:

* Article V, minority, women and small business enterprises: the five-year
  review (§ 15-81); goal-oriented and regulated contracts, the 51 percent
  ownership tests and the "more than 50 percent" commercially useful function
  (§ 15-82); the exceptions (§ 15-83); three-year certification and the
  subcontracting limit (§ 15-84); department plans above $3,000,000 and their
  deadlines (§ 15-84.1); the plan before execution (§ 15-85); suspension up to
  five years (§ 15-86); the size review and its 20 business days (§ 15-87); the
  60-day appeal and waiver, the ten-day hearing request, the 30-day hearing, the
  55 percent sales test and two of four criteria (§ 15-88); ineligibility after
  a year and reinstatement (§ 15-89);
* Article VI, persons with disabilities: the definitions (§ 15-91), the program
  (§ 15-92), certification and its 30-day hearing (§ 15-93), three-year terms
  and dual certification (§ 15-94), confidentiality (§ 15-95);
* Article XI, Hire Houston First: principal place of business (§ 15-176), the
  three and five percent preferences (§§ 15-177 to 15-179), points (§ 15-180),
  exceptions (§ 15-181), the effective date (§ 15-182);
* Article XII, veteran-owned businesses: the definitions (§ 15-184), the
  program (§ 15-185), certification (§ 15-186), the preferences (§§ 15-187 to
  15-189), points (§ 15-190), exceptions (§ 15-191), the effective date
  (§ 15-192).

Findings, each stated as a theorem:

* **Broken cross-references.** §§ 15-187, 15-188 and 15-189 make the veteran
  preferences "subject to the provisions of section 15-98", which is reserved;
  the exceptions are in § 15-191 (`veteran_exceptions_in_15_191`). § 15-190(a)
  certifies veterans "in accordance with Section 15-93", the disability
  certification; veteran certification is § 15-186 (unless (a) means only to
  borrow § 15-93's procedure). § 15-89(g) speaks of
  "reinstatement under subsection (b)(4)"; (b) has no (4), and the waiver ground
  is (d)(4) (`reinstatement_ground_is_d4`). § 15-93(e) cites "section
  15-84(8)(a)"; the grievance procedure is § 15-84(b)(8)a.
* **False forms are not the debarment ground cited.** §§ 15-180(e) and 15-190(e)
  make a false form "grounds for debarment per section 15-103(1)(c)", which is
  failing to pay employees or theft of services (`false_form_not_15_103_1c`); a
  false form fits § 15-103(3) or (4) instead.
* **Fifty percent exactly.** § 15-82 counts a firm's work toward a goal only if
  it performs "more than 50 percent"; § 15-84(b)(8)d.(i) lets it subcontract "no
  more than 50 percent". A firm that does exactly half meets the second and fails
  the first (`exactly_half`), if "performing" means with its own forces; § 15-82
  also counts work it is "actively supervising on-site", which can close the
  seam.
* **Goal-oriented and regulated contracts are disjoint, and leave a gap.** One
  needs bids "required by law", the other "not required"; a $500,000
  construction contract that must be bid is neither (`goal_and_regulated_gap`).
  The gap is construction over $100,000 (bids required) up to $1,000,000; it may
  be by design.
* **The two local preferences can conflict.** § 15-178 requires a preference for
  a local business and § 15-188 one for a veteran-owned business; when the
  lowest bidder is neither and one of each is within three percent, at most one
  preference can be honoured (`preferences_conflict`).
* **Hire Houston First's services preference reaches past the state
  statutes.** Local Government Code § 271.9051, which § 15-181(c) invokes, lets
  a city prefer a local bidder within five percent for construction under
  $100,000 and other purchases under $500,000; § 271.905 allows three percent
  on purchases of real or personal property of any size. Both let the local
  bidder win only if the governing body determines in writing that it offers
  the best combination of price and economic development, which §§ 15-177 and
  15-178 do not ask for. So § 15-177(a)'s three percent on goods of $100,000 or
  more is within § 271.905's margin and subject matter (with that
  determination), but
  § 15-178(a)(2)'s three percent on construction services of $100,000 or more,
  and other services of $500,000 or more, is covered by neither
  (`hhf_beyond_271_9051`). Other authority may support it; this file does not
  decide that.
* **$100,000 exactly.** The three-percent tier of §§ 15-177, 15-178 starts at
  "$100,000.00 or more", but § 15-181(b) asks for a written determination only
  for "purchases over $100,000.00" (`hundred_thousand_seam`).
* **A range and a misprint in § 15-184.** A disabled veteran has a rating
  "between zero and one-hundred percent": read inclusively every rating is in
  it (`rating_range_vacuous`); read exclusively it would shut out veterans rated
  0 or 100 percent (`rating_range_exclusive_reading`). A service-disabled
  veteran-owned business is one owned by "service-owned veterans", a term
  defined nowhere (the stock alternative says "service-disabled veterans").

Choices, each marked "**A choice:**" where made: shares and percentages are in
hundredths of a percent; "within three percent" of a bid includes three percent
exactly.

Not modelled: the OBO's procedures, reports and register (§§ 15-83(a)–(b),
15-84(b)), whether a firm is in fact "owned, controlled and managed", whether
efforts were in "good faith", and what an impairment "substantially limits"
(Bool inputs). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch15BusinessPrograms

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections the programs rest on or invoke: the local-preference
statute, competitive purchasing, professional services, and historically
underutilized businesses. -/
def cites : List (Code × String) :=
  [(.LG, "271.9051"), (.LG, "271.905"), (.LG, "252.021"), (.LG, "252.0215"), (.GV, "2254.004")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["15-81", "15-82", "15-83", "15-84", "15-84.1", "15-85", "15-86", "15-87", "15-88", "15-89",
   "15-91", "15-92", "15-93", "15-94", "15-95",
   "15-176", "15-177", "15-178", "15-179", "15-180", "15-181", "15-182",
   "15-184", "15-185", "15-186", "15-187", "15-188", "15-189", "15-190", "15-191", "15-192"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## Article V: MWSBE -/

/-- § 15-81(b): "At least every five years the city shall make its best efforts
to initiate a review". Years since the last review. -/
def reviewDue (yearsSinceLast : Nat) : Bool := 5 ≤ yearsSinceLast

/-- The kind of a contract for § 15-82. -/
inductive Kind where
  | construction | goodsOrServices | professional
  deriving DecidableEq, Repr

/-- § 15-82 "Goal-oriented contract": "anticipated for construction work in
excess of $1,000,000.00 and for the supply of goods or nonpersonal or
nonprofessional services in excess of $100,000.00: a. For which competitive bids
are required by law; b." not within a federal program; "c." with significant
subcontracting potential. Cents. -/
def goalOriented (k : Kind) (c : Cents) (bidsRequired federal potential : Bool) : Bool :=
  (match k with
   | .construction => 1_000_000_00 < c
   | .goodsOrServices => 100_000_00 < c
   | .professional => false) && bidsRequired && !federal && potential

/-- § 15-82 "Regulated contract": "a. For which competitive bids are not required
by law; b." not federal; "c." with potential or enough MWSBE primes. -/
def regulated (bidsRequired federal potentialOrPrimes : Bool) : Bool :=
  !bidsRequired && !federal && potentialOrPrimes

/-- Never both. -/
theorem goal_regulated_disjoint (k : Kind) (c : Cents) (b f p q : Bool) :
    ¬ (goalOriented k c b f p = true ∧ regulated b f q = true) := by
  intro ⟨h1, h2⟩
  cases b <;> simp_all [goalOriented, regulated]

/-- **Finding.** A $500,000 construction contract that must be bid is neither. -/
theorem goal_and_regulated_gap :
    goalOriented .construction 500_000_00 true false true = false ∧
    regulated true false true = false := by decide

/-- § 15-82 MBE and WBE: "A sole proprietorship in which the owner is a minority
person [a woman] who owns, controls and manages the business"
(`soleOwnerQualifies`); for any other form, "at least 51 percent of the stock or
... assets ... owned, controlled and managed" by minority persons or women; or
certified elsewhere; and the majority owner's net worth within the OBO threshold.
Shares in hundredths of a percent. -/
def ownershipTest (soleProprietor soleOwnerQualifies : Bool) (qualifyingShareBp : Nat)
    (certifiedElsewhere netWorthOk : Bool) : Bool :=
  ((if soleProprietor then soleOwnerQualifies else decide (5_100 ≤ qualifyingShareBp)) ||
    certifiedElsewhere) && netWorthOk

example : ownershipTest false false 5_100 false true = true ∧
    ownershipTest false false 5_099 false true = false := by decide

/-- Being a sole proprietorship is not enough: the owner must be a minority
person (or a woman) who owns, controls and manages it. -/
example : ownershipTest true false 0 false true = false ∧
    ownershipTest true true 10_000 false true = true := by decide

/-- § 15-82 "Commercially useful function": "MWSBEs shall be responsible for
performing more than 50 percent of the task or group of tasks being counted
toward the applicable participation goal unless ... a waiver". -/
def countsTowardGoal (performedBp : Nat) (waiver : Bool) : Bool := waiver || 5_000 < performedBp

/-- § 15-84(b)(8)d.(i): "no more than 50 percent of their work may be
subcontracted, without a specific waiver". -/
def subcontractingOk (subcontractedBp : Nat) (waiver : Bool) : Bool := waiver || subcontractedBp ≤ 5_000

/-- **Finding.** Performing exactly half with its own forces: allowed by
§ 15-84, not counted by § 15-82 (unless the subcontracted half is work it is
"actively supervising on-site", which § 15-82 also counts). -/
theorem exactly_half :
    subcontractingOk 5_000 false = true ∧ countsTowardGoal (10_000 - 5_000) false = false := by decide

/-- § 15-83(c)(1): MWSBE provisions need not apply if "a. A public or
administrative emergency exists"; "b." the work is specialized; "c." an
unwarranted burden or risk, undue delay, or not in the city's best interest;
"d." negligible participation; and the department director "shall certify that
determination in writing prior to the award ..., and submit the determination to
the OBO director for review and approval". -/
def provisionsMayBeSkipped (emergency specialized burden negligible certifiedBeforeAward
    oboApproved : Bool) : Bool :=
  (emergency || specialized || burden || negligible) && certifiedBeforeAward && oboApproved

/-- An emergency certified in time is not enough if the OBO director refuses. -/
example : provisionsMayBeSkipped true false false false true false = false ∧
    provisionsMayBeSkipped true false false false true true = true := by decide

/-- § 15-84(c): certification "valid for a period of three years from the date of
certification", reviewed "on an annual basis"; § 15-94(a) the same for PDBEs.
§ 1-2: "year" is "a calendar year" (`plusYears`), here and in § 15-89.
**A choice:** from 29 February a year ends on 28 February (`plusYears`), not 1
March. -/
def certificationValid (certifiedDay day : Day) : Bool :=
  decide (certifiedDay ≤ day ∧ day < plusYears certifiedDay 3)

/-- Certified 1 March 2027: still valid on 28 February 2030, across the leap day
of 2028. -/
example : certificationValid (date 2027 3 1) (date 2030 2 28) = true ∧
    certificationValid (date 2027 3 1) (date 2030 3 1) = false := by decide

/-- § 15-84(c): reviews "on an annual basis" during the three-year term. -/
def annualReviewsDuringTerm : Nat := 3

/-- § 15-84.1(b): a department that procured "in excess of three million dollars
during the fiscal year ending on June 30th of the preceding calendar year" files
a plan for the fiscal year beginning July 1, "not later than June 15th"; (e):
amendments reach council "not less than 30 days prior to the proposed date of
implementation". Dates as (month, day). -/
def planRequired (priorYearSpend : Cents) : Bool := 3_000_000_00 < priorYearSpend

/-- § 15-84.1(b): plans "not later than June 15th"; a date as (month, day). -/
def planTimely (filed : Nat × Nat) : Bool := filed.1 < 6 || (filed.1 = 6 && filed.2 ≤ 15)

/-- § 15-84.1(e): amendments to council "not less than 30 days prior to the proposed date of implementation". -/
def amendmentTimely (submittedDay implementDay : Nat) : Bool := submittedDay + 30 ≤ implementDay

/-- § 15-84.1(b): "the fiscal year ending on June 30th of the preceding calendar
year", for a plan due by June 15 of `planYear`. -/
def measuredFiscalYearEnd (planYear : Nat) : Date := ⟨planYear - 1, 6, 30⟩

/-- § 15-84.1(b): the plan is for the fiscal year "commencing on July 1st" of the
year it is due. -/
def planFiscalYearStart (planYear : Nat) : Date := ⟨planYear, 7, 1⟩

/-- A whole fiscal year lies between the year measured and the year planned: the
plan year begins one year after the day following the measured year. -/
theorem measured_year_lags (planYear : Nat) (h : 1 ≤ planYear) :
    (measuredFiscalYearEnd planYear).next.plusYears 1 = planFiscalYearStart planYear := by
  simp [measuredFiscalYearEnd, planFiscalYearStart, Date.next, Date.plusYears, daysInMonth]
  omega

/-- The first plans, due June 15, 2014, measure the year ended June 30, 2013. -/
example : measuredFiscalYearEnd 2014 = ⟨2013, 6, 30⟩ ∧ planFiscalYearStart 2014 = ⟨2014, 7, 1⟩ := by
  decide

/-- § 15-85: "Before execution of any contract ... for which a MWSBE goal has
been established, a bidder ... shall submit a plan ... or documentation
demonstrating its proof of good faith efforts"; afterwards it follows the plan
unless the OBO director approves a deviation. "it is not a requirement that a
contractor meet its goal". -/
def contractorCompliant (planBeforeExecution followsPlan deviationApproved goodFaith : Bool) : Bool :=
  planBeforeExecution && (followsPlan || deviationApproved) && goodFaith

/-- Missing the goal is no breach if efforts were in good faith. -/
example : contractorCompliant true true false true = true := rfl

/-- § 15-86(a): suspension "for a period up to, but not to exceed, five years".
Months. -/
def suspensionOk (months : Nat) : Bool := months ≤ 60

/-- § 15-87(a): size by "the average of the gross receipts for the prior three
years and the average number of employees for the 12 calendar months
immediately preceding". (d): at or above the SBA standard, the firm is an
established business enterprise. -/
def averageReceipts (r1 r2 r3 : Nat) : Nat := (r1 + r2 + r3) / 3

/-- § 15-87(d): a firm "whose size meets or exceeds the size standard" is an established business enterprise. -/
def established (avgReceipts sbaStandard : Nat) : Bool := sbaStandard ≤ avgReceipts

/-- "meets or exceeds": at the standard is established. -/
example : established (averageReceipts 9 10 11) 10 = true := by decide

/-- § 15-87(c): documents "not later than 20 business days following the date of
mailing of the request". **A choice:** "business day", which the Code does not
define here, is Monday to Friday and not a legal holiday; the case supplies the
holidays. -/
def documentsTimely (mailedDay producedDay : Day) (holiday : Holidays := noHolidays) : Bool :=
  mailedDay ≤ producedDay && businessDaysBetween holiday mailedDay producedDay ≤ 20

/-- Mailed Monday, March 2, 2026, the 20th business day is Monday, March 30, four weeks on. -/
example : documentsTimely (date 2026 3 2) (date 2026 3 30) = true ∧
    documentsTimely (date 2026 3 2) (date 2026 3 31) = false := by decide

/-- Mailed Friday, November 20, 2026, with November 26 and 27 holidays, December
22 is the 20th business day. -/
example : documentsTimely (date 2026 11 20) (date 2026 12 22)
      (fun d => d == date 2026 11 26 || d == date 2026 11 27) = true ∧
    documentsTimely (date 2026 11 20) (date 2026 12 22) = false := by decide

/-- § 15-88(c)–(d): an appeal or waiver request "no later than 60 days following
the date of mailing of the notice"; after a notice that the classification
stands, a hearing request "within ten days"; (e): the hearing "not later than 30
days following receipt of the request" (extendable for cause). -/
def appealTimely (mailedDay filedDay : Nat) : Bool := mailedDay ≤ filedDay && filedDay ≤ mailedDay + 60

/-- § 15-88(c): a hearing request "within ten days of the date of mailing of the notice". -/
def hearingRequestTimely (mailedDay filedDay : Nat) : Bool := mailedDay ≤ filedDay && filedDay ≤ mailedDay + 10

/-- § 15-88(e): the hearing "not later than 30 days following receipt of the request", unless extended "for good and sufficient cause". -/
def hearingTimely (receivedDay hearingDay : Nat) (extendedForCause : Bool) : Bool :=
  extendedForCause || hearingDay ≤ receivedDay + 30

/-- § 15-88(d): the four waiver criteria, of which (f) requires "at least two";
(d)(2): "55 percent or more of the enterprise's sales ... are not related to city
contracts". -/
structure WaiverFacts where
  profitability : Bool
  nonCitySalesBp : Nat
  bonding : Bool
  positiveComparison : Bool

/-- § 15-88(d)(2): "55 percent or more of the enterprise's sales ... are not related to city contracts". -/
def salesCriterion (w : WaiverFacts) : Bool := 5_500 ≤ w.nonCitySalesBp

/-- § 15-88(d)(1)–(4): how many of the four waiver criteria are shown. -/
def criteriaMet (w : WaiverFacts) : Nat :=
  [w.profitability, salesCriterion w, w.bonding, w.positiveComparison].countP id

/-- § 15-88(f): a waiver "justified by at least two of the criteria". -/
def waiverJustified (w : WaiverFacts) : Bool := 2 ≤ criteriaMet w

example : waiverJustified ⟨true, 5_500, false, false⟩ = true ∧
    waiverJustified ⟨true, 5_499, false, false⟩ = false := by decide

/-- The fastest statutory path through § 15-88 ends within a year of the notice,
before § 15-89(a)'s ineligibility: 60 days to appeal, 10 to ask for a hearing, 30
to hold it. The director's own decision times and extensions are not bounded. -/
theorem appeal_path_fits_in_year (notice : Day) : notice.plus (60 + 10 + 30) < plusYears notice 1 := by
  have h : (notice.plus 365).n ≤ (plusMonths notice 12).n := (plusMonths_bounds notice).2.2.2.1.1
  show notice.n + 100 < (plusMonths notice 12).n
  simp only [Day.plus] at h; omega

/-- § 15-89(a): "Upon the expiration of one year following the notice of
classification ..., and in the absence of any withdrawal ..., each certified
MWSBE so classified shall be ineligible". A calendar year (§ 1-2). -/
def ineligible (noticeDay day : Day) (withdrawn : Bool) : Bool :=
  !withdrawn && decide (plusYears noticeDay 1 ≤ day)

/-- Notice on 1 March 2027: on 29 February 2028 the year has not expired. -/
example : ineligible (date 2027 3 1) (date 2028 2 29) false = false ∧
    ineligible (date 2027 3 1) (date 2028 3 1) false = true := by decide

/-- § 15-89(d): reinstatement "No sooner than one year following the date of
program ineligibility", on one of four grounds; (f): decided "Within 30 days",
a denial set for hearing "within 30 days"; (h): notice "within ten days" after
the hearing; no new application "until the expiration of one year from the date
of the denial". -/
def reinstatementMayApply (ineligibleDay day : Day) (lastDenial : Option Day) : Bool :=
  decide (plusYears ineligibleDay 1 ≤ day) &&
  match lastDenial with
  | some d => decide (plusYears d 1 ≤ day)
  | none => true

/-- Both one-year waits are calendar years, not 365 days. -/
example : reinstatementMayApply (date 2027 3 1) (date 2028 2 29) none = false ∧
    reinstatementMayApply (date 2027 3 1) (date 2028 3 1) none = true ∧
    reinstatementMayApply (date 2025 1 1) (date 2028 2 29) (some (date 2027 3 1)) = false := by decide

/-- The paragraphs of § 15-89 and their items. -/
def items15_89 : List (Char × Nat) := [('d', 1), ('d', 2), ('d', 3), ('d', 4)]

/-- **Finding.** § 15-89(g) speaks of "reinstatement under subsection (b)(4)";
only (d) has a (4), the waiver ground. -/
theorem reinstatement_ground_is_d4 : ('b', 4) ∉ items15_89 ∧ ('d', 4) ∈ items15_89 := by decide

/-! ## Article VI: persons with disabilities -/

/-- § 15-91 "Person with a disability": "a disabled veteran or citizen or legal
resident alien ... who has a presently existing, medically determined physical or
mental impairment of a chronic or permanent character which substantially limits
one or more of his or her major life activities", not currently using illegal
drugs or abusing alcohol. -/
structure Applicant where
  disabledVeteran : Bool
  citizenOrResident : Bool
  medicallyDetermined : Bool
  chronic : Bool
  substantiallyLimits : Bool
  currentAbuse : Bool

/-- § 15-91 "Person with a disability". **A choice:** "who has ... [an]
impairment ... which substantially limits" governs the disabled veteran as well
as the citizen or alien. § 15-93(b) excepts a veteran with a VA rating letter or
DoD determination from the listed criteria for determining the impairment (the
diagnostic study and the rest), not from the definition. -/
def personWithDisability (a : Applicant) : Bool :=
  !a.currentAbuse && (a.disabledVeteran || a.citizenOrResident) &&
  a.medicallyDetermined && a.chronic && a.substantiallyLimits

/-- § 15-93(b)(3): "The existence of a physical or mental impairment alone,
without substantial and continuing functional limitations ..., does not satisfy
the requirements". -/
example : personWithDisability ⟨false, true, true, true, false, false⟩ = false := by decide

/-- A disabled veteran with no substantially limiting impairment is not within
the definition; with one, is, citizen or not. -/
example : personWithDisability ⟨true, false, false, false, false, false⟩ = false ∧
    personWithDisability ⟨true, false, true, true, true, false⟩ = true := by decide

/-- § 15-91 PDBE: "A sole proprietorship in which the owner is a person with a
disability who owns, controls and manages the business", or the same 51 percent
test as § 15-82 (without certification elsewhere). -/
def pdbe (soleProprietor soleOwnerQualifies : Bool) (shareBp : Nat) (netWorthOk : Bool) : Bool :=
  ownershipTest soleProprietor soleOwnerQualifies shareBp false netWorthOk

/-- A sole proprietor without a disability is not a PDBE. -/
example : pdbe true false 0 true = false ∧ pdbe true true 10_000 true = true := by decide

/-- § 15-92(c): "Percentage goals for PDBEs shall be separate and apart from
percentage goals ... with MWSBEs"; § 15-94(c): a dual-certified firm "shall not
be permitted to participate in both a MWSBE goal and a PDBE goal in the same
contract". The goals a firm's participation counts toward in one contract. -/
def goalsCounted (mwsbe pdbeCert : Bool) (choosePdbe : Bool) : List String :=
  if mwsbe && pdbeCert then (if choosePdbe then ["PDBE"] else ["MWSBE"])
  else (if mwsbe then ["MWSBE"] else []) ++ (if pdbeCert then ["PDBE"] else [])

theorem dual_counts_once (c : Bool) : (goalsCounted true true c).length = 1 := by
  cases c <;> decide

/-- § 15-93(e): when questions exist, a hearing "not later than 30 days following
the date of mailing of the notice". -/
def pdbeHearingTimely (mailedDay hearingDay : Nat) : Bool := hearingDay ≤ mailedDay + 30

/-- § 15-95: PDBE application information "may be disclosed ... only pursuant to
the requirements of a statute or the order of a court". -/
def disclosureOk (statute courtOrder : Bool) : Bool := statute || courtOrder

/-! ## Article XI: Hire Houston First -/

/-- § 15-176 "Principal place of business": headquartered in the city (or local
area), or "an established place or places of business ... from which 20% or more
of the entity's workforce are regularly based, and from which a substantial role
in the entity's performance of a commercially useful function or a substantial
part of its operations is conducted"; not a mail drop. Workforce shares in
hundredths of a percent. -/
def principalPlace (headquartered : Bool) (workforceBp : Nat) (substantialRole mailDropOnly : Bool)
    (substantialOperations : Bool := false) : Bool :=
  !mailDropOnly &&
    (headquartered || (2_000 ≤ workforceBp && (substantialRole || substantialOperations)))

/-- A substantial part of operations serves in place of the substantial role;
neither does without the 20 percent. -/
example : principalPlace false 2_500 false false true = true ∧
    principalPlace false 2_500 false false false = false ∧
    principalPlace false 1_999 false false true = false := by decide

/-- Where a business is, for the preferences. -/
inductive Locale where
  | city | localArea | outside
  deriving DecidableEq, Repr

/-- `bid` is within `pct` percent of `lowest`. **A choice:** inclusive. -/
def within (pct : Nat) (bid lowest : Cents) : Bool := 100 * bid ≤ (100 + pct) * lowest

/-- §§ 15-177, 15-178(a): "within three percent" for contracts "of $100,000.00 or
more", "within five percent" for those under. -/
def marginPct (value : Cents) : Nat := if 100_000_00 ≤ value then 3 else 5

/-- § 15-177: for personal property, if a city business bids within the margin of
the lowest bid from a non-city business, the city "shall ... enter into a
contract ... with: (1) The lowest bidder; or (2) The bidder that is a city
business". The bidders the city may choose. -/
def goodsChoices (value lowest cityBid : Cents) (lowestIsCity : Bool) : List String :=
  if !lowestIsCity && within (marginPct value) cityBid lowest then ["lowest", "city business"]
  else ["lowest"]

example : goodsChoices 50_000_00 100_00 105_00 false = ["lowest", "city business"] ∧
    goodsChoices 50_000_00 100_00 106_00 false = ["lowest"] ∧
    goodsChoices 200_000_00 100_00 104_00 false = ["lowest"] := by decide

/-- § 15-178(a): for services, the department "shall ... grant a preference to a
local business. In no event shall a contract for services be granted to a local
business that is not within" the margin. -/
def servicesMayPreferLocal (value lowest localBid : Cents) : Bool := within (marginPct value) localBid lowest

/-- § 15-179: under $50,000, not on a blanket order, the city "shall ... select
vendors ... with a principal place of business in the local area, provided that
any such vendor's bid is no more than five percent greater than the lowest bid",
when the lowest is neither city nor local. -/
def smallPurchaseMustPreferLocal (value lowest localBid : Cents) (blanket lowestIsLocal : Bool) : Bool :=
  value < 50_000_00 && !blanket && !lowestIsLocal && within 5 localBid lowest

/-- § 15-180(d): points "the highest number ... to a city business, the next
higher number ... to a local business, and no points to a business located
outside". Any increasing scale; here 2, 1, 0. -/
def hhfPoints : Locale → Nat
  | .city => 2
  | .localArea => 1
  | .outside => 0

/-- § 15-181(a): no preference where "the federal government participates ... or
the city acts as a conduit for federal money"; (b): none where the department
determines it would "unduly interfere"; "In cases of purchases over $100,000.00,
such determination shall be made in writing, expressly approved by the department
director, and furnished in advance to the MOBO"; (c): none for
telecommunications or information services. -/
def hhfApplies (federal unduly writtenAndApproved furnishedInAdvance telecom : Bool) (value : Cents) :
    Bool :=
  !federal && !telecom &&
    !(unduly && (value ≤ 100_000_00 || (writtenAndApproved && furnishedInAdvance)))

/-- Over $100,000, a written and approved determination never furnished to the
MOBO does not take the purchase out. -/
example : hhfApplies false true true false false 200_000_00 = true ∧
    hhfApplies false true true true false 200_000_00 = false := by decide

/-- **Finding.** At exactly $100,000 the three-percent tier applies, yet an
opt-out needs no writing. -/
theorem hundred_thousand_seam :
    marginPct 100_000_00 = 3 ∧ hhfApplies false true false false false 100_000_00 = false ∧
    hhfApplies false true false false false 100_000_01 = true := by decide

/-- § 15-182: "effective as to solicitations for procurements published on or
after September 1, 2011". -/
def hhfInForce (published : Day) : Bool := decide (date 2011 9 1 ≤ published)

/-- Local Government Code § 271.9051(b): a city may prefer a bidder whose
principal place of business is in the city "within five percent of the lowest
bid" for "a contract for construction services in an amount of less than
$100,000 or a contract for other purchases in an amount of less than $500,000".
Only the amounts: (b)(2) also asks for the governing body's written
determination before the local bidder may win. -/
def statuteAllowsLocalPreference (construction : Bool) (value : Cents) : Bool :=
  if construction then value < 100_000_00 else value < 500_000_00

/-- Local Government Code § 271.905(b): for "real property or personal property
that is not affixed to real property", a local bidder "within three percent of
the lowest bid", in any amount; services are not covered. May the contract go to
that local bidder? Only "if the governing body of the local government
determines, in writing, that the local bidder offers the local government the
best combination of contract price and additional economic development
opportunities" ((b)(2)). -/
def statute905Allows (propertyPurchase : Bool) (bid lowest : Cents) (writtenDetermination : Bool) :
    Bool :=
  propertyPurchase && within 3 bid lowest && writtenDetermination

/-- Within three percent but with no written determination: the statute does not
let the local bidder win, though § 15-177 offers it. -/
example : statute905Allows true 103_00 100_00 false = false ∧
    goodsChoices 600_000_00 100_00 103_00 false = ["lowest", "city business"] := by decide

/-- **Finding.** Hire Houston First prefers within three percent on a $2,000,000
construction contract and a $600,000 services contract, beyond § 271.9051(b)
and outside § 271.905; a $600,000 purchase of goods within three percent is
beyond § 271.9051(b) but within § 271.905(b), if the written determination is
made. -/
theorem hhf_beyond_271_9051 :
    servicesMayPreferLocal 2_000_000_00 100_00 103_00 = true ∧
    statuteAllowsLocalPreference true 2_000_000_00 = false ∧
    servicesMayPreferLocal 600_000_00 100_00 103_00 = true ∧
    statuteAllowsLocalPreference false 600_000_00 = false ∧
    statute905Allows false 103_00 100_00 true = false ∧
    goodsChoices 600_000_00 100_00 103_00 false = ["lowest", "city business"] ∧
    statute905Allows true 103_00 100_00 true = true := by decide

/-! ## Article XII: veteran-owned businesses -/

/-- § 15-184 "Disabled veteran": a VA "service-connected disability rating
between zero and one-hundred percent". Ratings run 0 to 100. -/
def ratingInRange (pct : Nat) : Bool := pct ≤ 100

/-- **Finding.** Every rating the VA can give is in the range, so read
inclusively the range adds nothing beyond having a rating. -/
theorem rating_range_vacuous : (List.range 101).all ratingInRange = true := by decide

/-- "between zero and one-hundred percent" read exclusively. -/
def ratingStrictlyBetween (pct : Nat) : Bool := 0 < pct && pct < 100

/-- Read exclusively, a veteran rated 100 percent (or 0) would not be a "disabled veteran". -/
theorem rating_range_exclusive_reading :
    ratingStrictlyBetween 100 = false ∧ ratingStrictlyBetween 0 = false ∧
    ratingStrictlyBetween 50 = true := by decide

/-- § 15-184 VOSB: an SBE "not less than fifty-one (51) percent owned,
controlled and managed by one or more veterans", or for a public company 51
percent of the stock. -/
def vosb (isSBE : Bool) (veteranShareBp : Nat) : Bool := isSBE && 5_100 ≤ veteranShareBp

/-- § 15-184 SDVOSB: an SBE "not less than fifty-one (51) percent owned,
controlled and managed by one or more service-owned veterans", or for a public
company 51 percent of the stock "owned by one or more service-disabled
veterans". **A choice:** "service-owned veterans", defined nowhere, is read as
service-disabled veterans. -/
def sdvosb (isSBE : Bool) (serviceDisabledShareBp : Nat) : Bool :=
  isSBE && 5_100 ≤ serviceDisabledShareBp

/-- A firm wholly owned by veterans, none service-disabled, is a VOSB and not an
SDVOSB. -/
example : vosb true 10_000 = true ∧ sdvosb true 0 = false := by decide

/-- § 15-185(a): the Article V program applies to VOSBs "in the same manner as to
MWSBEs"; § 15-186(a): the city "may rely on a party's inclusion in the dataset
... maintained by the U.S. Small Business Administration"; (c): false
documentation "is grounds for suspension or debarment". -/
def vosbCertified (oboMethodology sbaDataset otherEntity : Bool) : Bool :=
  oboMethodology || sbaDataset || otherEntity

/-- Where Chapter 15 states the veteran preferences' exceptions. -/
def isReserved (n : Nat) : Bool := 96 ≤ n && n ≤ 99

/-- **Finding.** §§ 15-187 to 15-189 are "subject to the provisions of section
15-98", a reserved number; the exceptions are § 15-191. -/
theorem veteran_exceptions_in_15_191 : isReserved 98 = true ∧ isReserved 191 = false := by decide

/-- § 15-189: under $50,000, not on a blanket order, the city "shall ... select
VOSB or SDVOSB provided that any such vendor's bid is no more than five percent
greater than the lowest bid", when the lowest is from neither. -/
def smallPurchaseMustPreferVet (value lowest vetBid : Cents) (blanket lowestIsVet : Bool) : Bool :=
  value < 50_000_00 && !blanket && !lowestIsVet && within 5 vetBid lowest

/-- The bidders the city may choose: §§ 15-187, 15-188 give the same three and
five percent margins for a VOSB or SDVOSB; where § 15-189 applies it leaves only
the veteran business. -/
def veteranChoices (value lowest vetBid : Cents) (lowestIsVet blanket : Bool) : List String :=
  if smallPurchaseMustPreferVet value lowest vetBid blanket lowestIsVet then ["veteran business"]
  else if !lowestIsVet && within (marginPct value) vetBid lowest then ["lowest", "veteran business"]
  else ["lowest"]

/-- $40,000, veteran bid four percent over: the veteran business must be
selected; on a blanket order, or at $50,000, the city may still take the
lowest. -/
example : veteranChoices 40_000_00 100_00 104_00 false false = ["veteran business"] ∧
    veteranChoices 40_000_00 100_00 104_00 false true = ["lowest", "veteran business"] ∧
    veteranChoices 50_000_00 100_00 104_00 false false = ["lowest", "veteran business"] ∧
    veteranChoices 40_000_00 100_00 106_00 false false = ["lowest"] := by decide

/-- § 15-190(d): "the highest number of points to a VOSB or SDVOSB and no points
to a business that is not". -/
def vetPoints (isVet : Bool) : Nat := if isVet then 1 else 0

/-- § 15-191: the federal and "unduly interfere" exceptions of § 15-181, without
the telecommunications exception; over $100,000 the determination is "made in
writing, expressly approved by the department director, and furnished in advance
to the OBO". -/
def vetApplies (federal unduly writtenAndApproved furnishedInAdvance : Bool) (value : Cents) : Bool :=
  !federal && !(unduly && (value ≤ 100_000_00 || (writtenAndApproved && furnishedInAdvance)))

/-- Not furnished to the OBO, the determination does not take a $200,000 purchase
out. -/
example : vetApplies false true true false 200_000_00 = true ∧
    vetApplies false true true true 200_000_00 = false := by decide

/-- § 15-192: "effective as to solicitations for procurements published on or
after July 1, 2025". -/
def vetInForce (published : Day) : Bool := decide (date 2025 7 1 ≤ published)

/-- A service bid, for the conflict between §§ 15-178 and 15-188. -/
structure ServiceBid where
  amount : Cents
  isLocal : Bool
  isVeteran : Bool

/-- The preferences the two articles each demand for a bid list: Hire Houston
First names a local bidder within the margin; Article XII a veteran bidder. -/
def mandatedWinners (value : Cents) (lowest : Cents) (bids : List ServiceBid) :
    List ServiceBid × List ServiceBid :=
  (bids.filter fun b => b.isLocal && within (marginPct value) b.amount lowest,
   bids.filter fun b => b.isVeteran && within (marginPct value) b.amount lowest)

/-- **Finding.** Lowest $100 from a bidder that is neither; a local
non-veteran at $102 and a non-local veteran at $103: each article requires its
own preference, and no single award satisfies both. -/
theorem preferences_conflict :
    let bids : List ServiceBid := [⟨100_00, false, false⟩, ⟨102_00, true, false⟩, ⟨103_00, false, true⟩]
    let (loc, vet) := mandatedWinners 200_000_00 100_00 bids
    loc.length = 1 ∧ vet.length = 1 ∧
    (loc.all fun b => !b.isVeteran) = true ∧ (vet.all fun b => !b.isLocal) = true := by
  decide

/-- What §§ 15-180(e) and 15-190(e) cite: § 15-103(1)(c), "Failing to pay its
employees as required by law or otherwise engaging in theft of services". -/
inductive Ground103 where
  | breachLaws | breachPayment | failingToPayEmployees | collusion
  | usingDebarred | integrityConviction | otherConduct
  deriving DecidableEq, Repr

/-- The § 15-103 ground a false certification form falls under, if any is read
as covering it. -/
def coversFalseForm : Ground103 → Bool
  | .integrityConviction | .otherConduct => true
  | _ => false

/-- **Finding.** The cited ground, (1)(c), does not describe a false form. -/
theorem false_form_not_15_103_1c : coversFalseForm .failingToPayEmployees = false := rfl

/-! ### Questions for case law -/

namespace CaseLaw

def preferenceOrder : OpenQuestion where
  sections := [(.LG, "271.9051")]
  question := "Houston Code §§ 15-178, 15-188: when a local business and a veteran-owned \
    business are both within the margin of a lowest bid that is neither, which preference \
    governs, and does § 15-181 or § 15-191 decide it?"
  assumed := "Neither; the file shows only that both cannot be honoured \
    (`preferences_conflict`)."

def exactlyHalf : OpenQuestion where
  sections := [(.LG, "252.0215")]
  question := "Houston Code §§ 15-82, 15-84(b)(8)d.(i): does an MWSBE that performs exactly half \
    of its work, subcontracting the other half, perform a commercially useful function?"
  assumed := "No for counting toward a goal (§ 15-82, 'more than 50 percent'); yes for the \
    subcontracting limit (§ 15-84)."

def leapDayYear : OpenQuestion where
  sections := [(.LG, "252.0215")]
  question := "Houston Code §§ 1-2, 15-84(c), 15-89: does a 'calendar year' running from \
    29 February end on 28 February or on 1 March?"
  assumed := "On 28 February (`plusYears`)."

def businessDayHolidays : OpenQuestion where
  sections := [(.LG, "252.0215")]
  question := "Houston Code § 15-87(c): is a legal holiday on which city offices are closed \
    one of the '20 business days'?"
  assumed := "No: a business day is Monday to Friday and not a holiday (`documentsTimely`)."

def disabledVeteranElements : OpenQuestion where
  sections := [(.LG, "252.0215")]
  question := "Houston Code §§ 15-91, 15-93(b): must a disabled veteran with a VA rating \
    letter or DoD determination also have a chronic impairment that substantially limits a \
    major life activity, or does the letter alone qualify the veteran?"
  assumed := "The definition's elements apply to the veteran too; the letter only excuses \
    § 15-93(b)'s criteria of proof (`personWithDisability`)."

def serviceOwnedVeterans : OpenQuestion where
  sections := [(.LG, "252.0215")]
  question := "Houston Code § 15-184: what are the 'service-owned veterans' who must own, \
    control and manage 51 percent of an SDVOSB?"
  assumed := "Service-disabled veterans (`sdvosb`)."

theorem preferenceOrder_settled : Settled preferenceOrder := sorry
theorem exactlyHalf_settled : Settled exactlyHalf := sorry
theorem leapDayYear_settled : Settled leapDayYear := sorry
theorem businessDayHolidays_settled : Settled businessDayHolidays := sorry
theorem disabledVeteranElements_settled : Settled disabledVeteranElements := sorry
theorem serviceOwnedVeterans_settled : Settled serviceOwnedVeterans := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch15BusinessPrograms
