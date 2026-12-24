import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article IX: excessive criminal activity at apartment communities

Written from the printed code (Supplement No. 92), §§ 28-281 to 28-294: which
properties are apartment communities, registration and its deadlines, which
crimes count, the two designations, the deadlines for meetings, notices and
redesignation, the offenses and the fine.

What the text leaves open, each stated as a theorem:

* **"Not less than ten calendar days after" sets no deadline.** § 28-286(a)
  requires the owner to ensure the police "received, not less than ten
  calendar days after the owner's receipt of the notice", a written choice.
  Read literally it must arrive on day 10 or later, so an answer on day 2 is
  too early and one on day 200 is on time (`ten_days_literal`); the evident
  meaning is "not more than" (`CaseLaw.notLessThanTen`).
* **"Not less than every two years" against "not sooner than six months".**
  § 28-288(a) has designations "redetermined ... not less than every two
  years"; (b) lets a remedial designation be redetermined "not sooner than
  six months" after the plan's last deadline. If (a) means "no more often than
  every two years", (b) can allow what (a) forbids
  (`redetermination_readings_conflict`); if (a) means "at least every two
  years", they agree.
* **The fine and the state cap.** § 28-291(b) allows $500 to $2,000 a day;
  Local Government Code § 54.001 allows more than $500 only for fire safety,
  zoning or public health and sanitation (`apartment_fine_needs_category`).

Because the fine tops $500 and § 28-291 states no mental state, § 1-6(b) adds
knowledge to the offense (`ownerOffense`).

Not modelled: the crime indices and thresholds themselves (computed under the
manual; both are inputs), F.A.S.T. referral under §§ 2-268 to 2-270, the
purpose (§ 28-281) and the manual's adoption (§ 28-294).
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28ApartmentCrime

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections §§ 28-283(h) and 28-291(c) name, and the fine cap. -/
def cites : List (Code × String) := [(.LG, "250.003"), (.LG, "250.004"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-282", "28-283", "28-284", "28-285", "28-286", "28-287", "28-288", "28-289", "28-290",
   "28-291", "28-292", "28-293"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions: § 28-282 -/

/-- "Apartment community": "ten or more separate living units" under common
ownership, not a Property Code chapter 81 or 82 condominium. -/
def isApartmentCommunity (units : Nat) (condo : Bool) : Bool := 10 ≤ units && !condo

/-- The UCR crimes § 28-282 names. -/
inductive Crime where
  | murder | rape | robbery | aggAssault | burglary | theft | autoTheft
  | otherAssault | narcotics | arson | vandalism | weapons | prostitution | gambling | disorderly
  | domesticViolence | forgery | fraud | embezzlement | stolenProperty | familyChildren | dwi
  | alcoholLaws | vagrancy | suicide
  /-- a narcotics offense other than delivery, possession or manufacture -/
  | otherNarcotics
  deriving DecidableEq, Repr

/-- Part 1 crimes. -/
def part1 : List Crime := [.murder, .rape, .robbery, .aggAssault, .burglary, .theft, .autoTheft]
/-- Part 2 crimes as counted (narcotics "restricted to those of delivery,
possession, or manufacture"). -/
def part2 : List Crime :=
  [.otherAssault, .narcotics, .arson, .vandalism, .weapons, .prostitution, .gambling, .disorderly]

/-- "Criminal activity": Part 1 or Part 2, with an offense report, and never
the excluded crimes. "All offenses involving domestic violence" are excluded
whatever their category (`domesticViolence`). `.narcotics` is delivery,
possession or manufacture only. -/
def counts (c : Crime) (offenseReport domesticViolence : Bool) : Bool :=
  offenseReport && !domesticViolence && (part1.contains c || part2.contains c)

/-- An aggravated assault counts, unless it involves domestic violence. -/
example : counts .aggAssault true false = true ∧ counts .aggAssault true true = false ∧
    counts .otherNarcotics true false = false := by decide

/-- "Remedial action eligible": "both CPCCIs are higher than the corresponding
CRTs". Indices as rates per 100,000. -/
def remedialEligible (cpcci1 crt1 cpcci2 crt2 : Nat) : Bool := crt1 < cpcci1 && crt2 < cpcci2

/-- "F.A.S.T. eligible": "the F.A.S.T. CPCCI exceeds the F.A.S.T. CRT". -/
def fastEligible (cpcci crt : Nat) : Bool := crt < cpcci

/-! ## 2. Registration: § 28-283 -/

/-- § 28-283(c), (d), (e), (f): no post-office box; ownership changes reported
"within 30 days"; new buildings "not later than the thirtieth day following
completion"; a copy of the statement "posted at all times" in the business
office, or else in an accessible common area (`statementPosted`). -/
def registrationOk (registered poBoxOnly statementPosted : Bool) : Bool :=
  registered && !poBoxOnly && statementPosted
def changeReportTimely (days : Nat) : Bool := days ≤ 30
def newBuildingTimely (days : Nat) : Bool := days ≤ 30

/-- Registered at a street address but nothing posted: not in compliance. -/
example : registrationOk true false false = false ∧ registrationOk true false true = true := by decide

/-! ## 3. Changing the method: § 28-284 -/

/-- § 28-284: notice "not later than 30 calendar days prior" to the hearing; a
panel of three; a "30 day comment period" before the hearing; a decision "no
later than 30 days from the date of such hearing". -/
def methodChangeOk (noticeDaysBefore panel commentDays decisionDaysAfter : Nat) : Bool :=
  30 ≤ noticeDaysBefore && panel == 3 && 30 ≤ commentDays && decisionDaysAfter ≤ 30

/-! ## 4. After designation: §§ 28-285 to 28-290 -/

/-- § 28-286(a), literally: the owner's answer received "not less than ten
calendar days after" receipt of the notice. -/
def answerTimelyLiteral (day : Nat) : Bool := 10 ≤ day

/-- The evident reading: within ten days. -/
def answerTimelyIntended (day : Nat) : Bool := day ≤ 10

/-- § 28-286(a): a late answer, or a waiver, is consent to the inspection and the fee. -/
def deemedConsent (answered waived : Bool) : Bool := !answered || waived

/-- § 28-288(a), reading 1: redeterminations at least two years apart.
Reading 2: at most two years apart. Calendar years (§ 1-2 "Year, month"). -/
def redeterminationOk1 (last now : Day) : Bool := (plusYears last 2).n ≤ now.n
def redeterminationOk2 (last now : Day) : Bool := now.n ≤ (plusYears last 2).n

/-- § 28-288(b): a remedial designation may be redetermined "not sooner than six
months following the final deadline" in the plan. Calendar months (§ 1-2). -/
def remedialRedeterminationOk (deadline now : Day) : Bool := (plusMonths deadline 6).n ≤ now.n

/-- Six months from 1 January 2027 end on 1 July (day 181); from 1 July, on
1 January 2028 (day 184). Two years from 1 January 2027 are 731 days. -/
example :
    remedialRedeterminationOk (date 2027 1 1) (date 2027 7 1) = true ∧
    remedialRedeterminationOk (date 2027 7 1) (date 2027 12 31) = false ∧
    redeterminationOk1 (date 2027 1 1) ((date 2027 1 1).plus 730) = false ∧
    redeterminationOk2 (date 2027 1 1) ((date 2027 1 1).plus 731) = true := by decide

/-- § 28-289(b): no second fee unless the designation was removed and then
imposed again. -/
def feeDueAgain (removedThenRedesignated : Bool) : Bool := removedThenRedesignated

/-- § 28-292(b): "at least 10 days prior written notice" before suit. -/
def suitNoticeOk (days : Nat) : Bool := 10 ≤ days

/-- § 28-293: notice "deemed to have been received ... not later than the third
business day after mailing". -/
def deemedReceivedBy (mailedBusinessDay : Nat) : Nat := mailedBusinessDay + 3

/-! ## 5. Offenses: § 28-291 -/

/-- § 28-283(g), § 28-291(b): "not less than $500.00 nor more than $2,000.00.
Each day of non-compliance shall constitute a separate violation." -/
def fineLo : Cents := dollars 500
def fineHi : Cents := dollars 2_000
def maxFineForDays (days : Nat) : Cents := perDay fineHi days


/-- § 28-291(a): an owner of a remedial-eligible community who refuses the
inspection, the remediation inspection, the second meeting, the plan's
measures, or the fee. -/
structure OwnerConduct where
  refusedInspection : Bool
  refusedRemediationInspection : Bool
  skippedMeeting : Bool
  measureNotImplemented : Bool
  feeUnpaid : Bool

/-- § 28-291(a) with § 1-6(b): the fine tops $500 and no mental state is
stated, so the owner must have "acted with knowledge with respect to the nature
of his conduct or to circumstances surrounding his conduct" (`knew`). The same
rule reaches a § 28-283(g) registration offense. -/
def ownerOffense (eligible : Bool) (c : OwnerConduct) (knew : Bool) : Bool :=
  eligible && (c.refusedInspection || c.refusedRemediationInspection || c.skippedMeeting ||
    c.measureNotImplemented || c.feeUnpaid) &&
  (!knowledgeRequired fineHi false || knew)

/-- A plan measure not implemented: an offense only if the owner knew. -/
example : ownerOffense true ⟨false, false, false, true, false⟩ false = false ∧
    ownerOffense true ⟨false, false, false, true, false⟩ true = true := by decide

/-! ## 6. Statements and proofs -/

theorem ten_days_literal :
    answerTimelyLiteral 2 = false ∧ answerTimelyLiteral 200 = true ∧
    answerTimelyIntended 2 = true ∧ answerTimelyIntended 200 = false := by decide

/-- The two readings agree only on day 10. -/
theorem ten_days_readings_meet (d : Nat) :
    (answerTimelyLiteral d = true ∧ answerTimelyIntended d = true) ↔ d = 10 := by
  simp [answerTimelyLiteral, answerTimelyIntended]; omega

/-- Under reading 1 of § 28-288(a), a redetermination a year after the last,
and six months after the plan's deadline, is allowed by (b) and barred by (a). -/
theorem redetermination_readings_conflict :
    remedialRedeterminationOk (date 2027 7 1) (date 2028 1 1) = true ∧
    redeterminationOk1 (date 2027 1 1) (date 2028 1 1) = false ∧
    redeterminationOk2 (date 2027 1 1) (date 2028 1 1) = true := by decide

/-- An offense involving domestic violence never counts, whatever its category. -/
theorem domestic_violence_excluded (c : Crime) (r : Bool) : counts c r true = false := by
  simp [counts]

/-- Nine units is not an apartment community; ten is. -/
example : isApartmentCommunity 9 false = false ∧ isApartmentCommunity 10 false = true := by decide

/-- A community above one threshold only is not remedial-eligible. -/
example : remedialEligible 120 100 80 100 = false ∧ remedialEligible 120 100 101 100 = true := by decide

/-- § 28-291: a $2,000 daily maximum fits Local Government Code § 54.001 only
as a fire safety, zoning, or public health and sanitation rule (or one on
dumping refuse, which this is not); as an ordinary rule the cap is $500. -/
theorem apartment_fine_needs_category :
    fineHi > stateCap .ordinary ∧ fineLo = stateCap .ordinary ∧
    withinStateCap .ordinary fineHi = false ∧
    withinStateCap .fireSafety fineHi = true ∧ withinStateCap .zoning fineHi = true ∧
    withinStateCap .publicHealthSanitation fineHi = true := by decide

/-- Thirty days of an unimplemented measure: up to $60,000, at least $15,000. -/
example : maxFineForDays 30 = dollars 60_000 ∧ perDay fineLo 30 = dollars 15_000 := by decide

/-- § 28-284: the shortest lawful method change runs 30 days of notice and
comment, then up to 30 more to decide. -/
example : methodChangeOk 30 3 30 30 = true ∧ methodChangeOk 29 3 30 30 = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def notLessThanTen : OpenQuestion where
  sections := [(.LG, "250.003")]
  question := "Houston Code § 28-286(a): must the owner's answer reach the police within \
    ten days of the notice, or no earlier than the tenth day?"
  assumed := "Both readings are modelled (`answerTimelyLiteral`, `answerTimelyIntended`)."

def everyTwoYears : OpenQuestion where
  sections := [(.LG, "250.003")]
  question := "Houston Code § 28-288(a): does 'not less than every two years' require a \
    redetermination at least every two years, or forbid one more often?"
  assumed := "Both readings are modelled (`redeterminationOk1`, `redeterminationOk2`)."

theorem notLessThanTen_settled : Settled notLessThanTen := sorry
theorem everyTwoYears_settled : Settled everyTwoYears := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28ApartmentCrime
