import TxLaw.Rules.Core
import TxLaw.Rules.Houston.Common
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 18: ethics and financial disclosure

Written from the printed code (Supplement No. 92; Chapter 18 as amended through
Ord. No. 2026-650), in three passes:

1. **Types** – money in cents, calendar days and weekdays, election years, the facts
   of a contribution, a lobbyist's spending, a filing.
2. **The text, article by article** – Art. I: the § 18-2 definitions the rules
   use and the § 18-3 standards as a predicate; § 18-5. Art. II: the ethics
   commission's size, terms, quorum and vote (§§ 18-12 to 18-14, 18-16, 18-17).
   Art. III: who discloses, when, the $250 and $1,000 thresholds, the reporting
   categories, the filing-day rule and the fine (§§ 18-21, 18-23, 18-26). Art. IV:
   contribution cycles and limits, and the bans on contributions in city
   buildings, by litigants and by contractors (§§ 18-31 to 18-38, 18-41).
   Art. V: lobbying registration, defenses, reports, deadlines, the gift and loan
   ban, advertising, and the former-official rules (§§ 18-71 to 18-89). Art. VI:
   electronic filing (§§ 18-103 to 18-105).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The annual lobbying threshold never matters.** § 18-72(a)(1)–(2) require
  registration at "$200.00 or more in a calendar quarter, or $800.00 or more in
  a calendar year". Four quarters each below $200 total at most $796, so the
  annual test is met only when some quarterly test already is
  (`annual_threshold_redundant`).
* **"Any contract of any value" in a chapter where a contract is over
  $50,000.** § 18-3(a)(10) bars benefits from a contractor interested "in any
  contract of any value"; but § 18-2 defines "contract" as one "having a value
  in excess of $50,000.00" (`any_value_is_over_fifty_thousand`). With the
  defined term the words "of any value" add nothing; § 18-2's own escape,
  "where the context clearly indicates a different meaning", lets them reach a
  $10,000 contract instead. Both readings are modelled
  (`any_value_readings_differ`).
* **Two cross-references point to the wrong place.** § 18-89 ties the annual
  notice to "the notice to city employees required by section 18-16(d)"; the
  annual notice is § 18-16(k), (d) is about complaints
  (`notice_cross_reference_misdirected`). § 18-21(c) speaks of candidates who
  "have not filed by the filing date provided herein", but no date is provided
  in the article; Local Government Code § 145.004(c) supplies one (the earlier
  of 20 days after the ballot deadline and 5 days before the election), and is
  the natural reading (`candidate_deadline_from_state`).
* **§§ 18-85(c) and 18-86(c) say the same thing**, and § 18-86(c)'s "the
  notice" has no notice in § 18-86 to refer to (`twenty_one_days_twice`).
* **A bare quorum must be unanimous.** A quorum is four of seven (§ 18-14), and
  "majority vote ... shall mean the vote of at least four members"
  (§ 18-16(b)), so four members present can act only unanimously
  (`bare_quorum_unanimous`).
* **The first terms ended before the ordinance.** § 18-13: initial terms of
  positions 2, 4 and 6 "shall expire on December 31, 1986"; the text as it
  stands was enacted by Ord. No. 87-59 on January 14, 1987, which restated an
  earlier chapter (`initial_terms_spent`). Harmless now; the stagger it sets is
  still the rule (`terms_stagger`).
* **Which "maximum contribution"?** § 18-38(b) lets a candidate use money
  raised for another office up to "the maximum contribution that the
  candidate may accept from a single donor under subsection (a), regardless
  of category": $5,000 (a person) or $10,000 (a committee)
  (`CaseLaw.carryOverCap`).
* **The attorney exemption does not reach in-house lobbyists.** § 18-72(b)
  exempts lawyers, union representatives and owners only from (a)(1) and
  (a)(2); an employee lobbying for the employer under (a)(3) must register even
  when doing what only a lawyer may do (`in_house_attorney_registers`).
* **The weekend rule is wider than the Code's.** § 18-23 moves a deadline off
  Saturday, Sunday and city holidays; § 1-2's computation of time moves a last
  day only off Sunday and legal holidays (`saturday_deadline_moves`). There is
  no conflict: § 1-2 governs only periods counted "before any proceedings",
  not a fixed date such as April 30, and it yields to what the Code "otherwise
  provide[s]".

Choices, each marked "**A choice:**" where made.

Not modelled: the policy and the offices (§§ 18-1, 18-4, 18-11, 18-15, 18-22,
18-24, 18-25, 18-27, 18-76, 18-80, 18-87, 18-101); whether conduct "conflicts
with the discharge of official duties" and other § 18-3 judgments (Bool
inputs); the contents of disclosure statements beyond their thresholds.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch18Ethics

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- State law the chapter cites: Penal Code § 36.10 (benefits), Election Code
§ 251.001 (definitions) and ch. 254 (reports), Government Code § 553.002
(property interests), Local Government Code §§ 145.003–145.004 (municipal
financial statements) and § 171.004 (substantial interest), Business and
Commerce Code § 3.104 (negotiable instruments), Government Code § 551.002
(open meetings). -/
def cites : List (Code × String) :=
  [(.PE, "36.10"), (.EL, "251.001"), (.EL, "254.031"), (.GV, "553.002"),
   (.LG, "145.003"), (.LG, "145.004"), (.LG, "171.004"), (.BC, "3.104"), (.GV, "551.002")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["18-2", "18-3", "18-5", "18-12", "18-13", "18-14", "18-16", "18-17", "18-21", "18-23",
   "18-26", "18-31", "18-32", "18-33", "18-34", "18-36", "18-38", "18-41", "18-71",
   "18-72", "18-73", "18-74", "18-75", "18-77", "18-78", "18-79", "18-81", "18-82",
   "18-83", "18-84", "18-85", "18-86", "18-88", "18-89", "18-103", "18-104", "18-105"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-! Days after a day are `Day.plus`, weekends `isWeekend`, from `Common`. -/

/-! ## 2. The text -/

/-! ### Art. I: definitions and standards -/

/-- § 18-2 "Contract means each contract having a value in excess of
$50,000.00". -/
def isContract (value : Cents) : Bool := dollars 50_000 < value

/-- § 18-2 "Donated means provided without charge ... or for compensation of
$1.00 per year or less." Cents a year. -/
def donated (centsPerYear : Cents) : Bool := centsPerYear ≤ 1_00

/-- § 18-2 "Contractor": a partner "having an equity interest of ten percent or
more", a shareholder of "ten percent or more", officers and directors; and
subcontractors (but not in § 18-36, by (d)). Percent held. -/
def contractorByHolding (percent : Nat) (officerOrDirector : Bool) : Bool :=
  10 ≤ percent || officerOrDirector

/-- When a contract award period begins. -/
inductive AwardStart where
  /-- § 18-2: "the calendar day when the city takes formal action in publishing
  a request for a proposal or an invitation for formal bids" -/
  | publication
  /-- § 18-36(c): "the time of posting of the city council meeting agenda
  including an item for the award" -/
  | agendaPosting
  deriving DecidableEq, Repr

/-- §§ 18-2, 18-36(c): both periods end "upon the 30th day after the award ...
or a determination that the contract will not be awarded". Is day `t` inside
the period that starts at `start`? -/
def inAwardPeriod (start award t : Day) : Bool := start ≤ t && t ≤ award.plus 30

/-- § 18-3(a): the standards for every city official, as Bool facts. The
judgments ("conflicts", "substantial interest") are inputs. -/
structure Conduct where
  conflictingBusiness : Bool
  conflictingInvestment : Bool
  confidentialInfo : Bool
  privateUseOfPosition : Bool
  /-- (5) city employees used for private gain, unless off duty or on leave -/
  employeeOnDuty : Option Bool
  futureEmploymentWithInterested : Bool
  appearsBeforeOwnBody : Bool
  harassOrDiscriminate : Bool
  interfereWithInvestigation : Bool
  /-- (10) a benefit from a contractor during an award period, or while knowing
  the contractor is interested in a contract -/
  benefitFromContractor : Bool

def violates18_3a (c : Conduct) : Bool :=
  c.conflictingBusiness || c.conflictingInvestment || c.confidentialInfo ||
    c.privateUseOfPosition || c.employeeOnDuty == some true ||
    c.futureEmploymentWithInterested || c.appearsBeforeOwnBody ||
    c.harassOrDiscriminate || c.interfereWithInvestigation || c.benefitFromContractor

/-- § 18-3(a)(10): "Solicit, accept, or agree to accept a benefit from a
contractor during a contract award period or any time when the city official
knows the contractor is interested in any contract of any value." With
"contract" as § 18-2 defines it. -/
def contractorBenefitBarred (inPeriod knowsInterest : Bool) (contractValue : Cents) : Bool :=
  inPeriod || (knowsInterest && isContract contractValue)

/-- § 18-3(a)(10) read with "of any value" taking the context exception of
§ 18-2 ("where the context clearly indicates a different meaning"): any
contract, whatever its value. -/
def contractorBenefitBarredAnyValue (inPeriod knowsInterest : Bool) (_contractValue : Cents) : Bool :=
  inPeriod || knowsInterest

/-- § 18-3(c)(1): a salaried official may not represent a private interest
before a city agency, "except in matters of purely civic or public concern
when the official is acting without compensation". -/
def salariedRepresentationBarred (civicConcern compensated : Bool) : Bool :=
  !(civicConcern && !compensated)

/-- § 18-5 and Government Code § 553.002(a): a copy of the affidavit with the
city secretary within the state time, "within 10 days before the date on
which the property is to be acquired". **A choice:** no later than the tenth
day before acquisition. -/
def propertyAffidavitTimely (filed acquired : Day) : Bool := filed.n + 10 ≤ acquired.n

/-! ### Art. II: the commission -/

/-- § 18-12: "seven persons"; § 18-14: "Four members ... shall constitute a
quorum"; § 18-16(b): "majority vote, which shall mean the vote of at least four
members". -/
def members : Nat := 7
def quorum : Nat := 4
def votesToAct : Nat := 4

/-- § 18-16(b): the commission may act with `present` members and `yes` votes. -/
def mayAct (present yes : Nat) : Bool := quorum ≤ present && votesToAct ≤ yes && yes ≤ present

/-- § 18-12: a sponsoring body that "fails to do so within 30 days of the
request by the mayor" loses the nomination to council. -/
def councilNominates (daysSinceRequest : Nat) (nominated : Bool) : Bool :=
  !nominated && 30 < daysSinceRequest

/-- § 18-13: positions 1, 3, 5, 7 first expire December 31, 1987; 2, 4, 6
December 31, 1986; then "two years". The year a term ending in or after
`year` expires. -/
def expiresIn (position year : Nat) : Nat :=
  let first := if position % 2 == 1 then 1987 else 1986
  if year ≤ first then first else first + 2 * ((year - first + 1) / 2)

/-- Ord. No. 87-59, enacted January 14, 1987, which restated Chapter 18 with the
§ 18-13 terms. -/
def ordinance87_59 : Day := date 1987 1 14

/-- § 18-17(a): an advisory opinion "not later than the 60th day after the date
the commission receives the written request". -/
def opinionDue (received : Day) : Day := received.plus 60

/-! ### Art. III: financial disclosure -/

/-- § 18-21(b): "On or before April 30 of each calendar year", covering "the
previous calendar year". -/
def annualStatementDue (year : Nat) : Day := date year 4 30

/-- § 18-21(e): an appointee files "not later than 15 days following such
appointment", for "the 12 months preceding". -/
def appointeeDue (appointed : Day) : Day := appointed.plus 15

/-- § 18-21(f): statements kept "not less than five years". -/
def statementRetentionYears : Nat := 5

/-- Local Government Code § 145.004(c): a candidate's statement "not later than
the earlier of: (1) the 20th day after the deadline for filing an application
for a place on the ballot ...; or (2) the fifth day before the date of the
election". § 18-21(c) points to "the filing date provided herein" but gives
none. -/
def candidateDue (ballotDeadline election : Day) : Day :=
  let a := ballotDeadline.plus 20
  let b : Day := ⟨election.n - 5⟩
  if a.n ≤ b.n then a else b

/-- § 18-21(g): the dollar thresholds. -/
def incomeThreshold : Cents := dollars 250        -- (2), (4), (5), (6), (10) "in excess of $250.00"
def liabilityThreshold : Cents := dollars 1_000   -- (13) "in excess of $1,000.00"
def ownershipForClients : Nat := 20   -- (2) "at least a 20 percent interest"
def clientShareReported : Nat := 10   -- (2) "at least ten percent of ... gross income"

/-- § 18-21(g)(6): a gift "in excess of $250.00, or a series of gifts from the
same source, the total value of which exceeds $250.00", unless from a relative
within the second degree. -/
def giftReported (gifts : List Cents) (relative : Bool) : Bool :=
  !relative && incomeThreshold < gifts.foldl (· + ·) 0

/-- § 18-21(h)(1): the amount categories. Cents. -/
def amountCategory (v : Cents) : Nat :=
  if v < 1_000_00 then 1 else if v < 10_000_00 then 2 else if v < 50_000_00 then 3
  else if v < 100_000_00 then 4 else if v < 500_000_00 then 5 else if v < 1_000_000_00 then 6 else 7

/-- § 18-21(h)(1), each category's bounds as the text states them:
`(lower, upper)`, `none` for no bound. -/
def categoryBounds : Nat → Option Cents × Option Cents
  | 1 => (none, some 1_000_00) | 2 => (some 1_000_00, some 10_000_00)
  | 3 => (some 10_000_00, some 50_000_00) | 4 => (some 50_000_00, some 100_000_00)
  | 5 => (some 100_000_00, some 500_000_00) | 6 => (some 500_000_00, some 1_000_000_00)
  | _ => (some 1_000_000_00, none)

/-- § 18-21(h)(2): the interest-rate categories, in tenths of a percent.
"Not more than five", "greater than five ... not more than ten", ..., "more
than 20". -/
def rateCategory (tenths : Nat) : Nat :=
  if tenths ≤ 50 then 1 else if tenths ≤ 100 then 2 else if tenths ≤ 150 then 3
  else if tenths ≤ 200 then 4 else 5

/-- § 18-23: a deadline "on a Saturday or Sunday, or on an official city
holiday" moves "to 5:00 p.m. of the next day which is not". Up to a week ahead
(enough for any weekend and holiday run). -/
def filingDeadline (holidays : List Day) (d : Day) : Day :=
  let ok (x : Day) : Bool := !isWeekend x && !holidays.contains x
  match (List.range 8).find? (fun k => ok (d.plus k)) with
  | some k => d.plus k
  | none => d.plus 8

/-- Houston § 1-2, "Computation of time", for comparison: the last day moves
only if "a Sunday or a legal holiday". It governs periods counted before a
proceeding, not § 18-21's fixed dates. Unlike `Common.rollPastSunday`, holidays
are a list and the search gives up after 8 days (rollPastSunday: 31). -/
def codeDeadline (holidays : List Day) (d : Day) : Day :=
  let ok (x : Day) : Bool := !isSunday x && !holidays.contains x
  match (List.range 8).find? (fun k => ok (d.plus k)) with
  | some k => d.plus k
  | none => d.plus 8

/-- § 18-26: "not less than $100.00 nor more than $500.00 for each violation",
each day separate. -/
def disclosureFineRange : Cents × Cents := (dollars 100, dollars 500)

/-! ### Art. IV: contributions -/

/-- § 18-31(c)(1), for a general election in year `e` and the next in `e + 4`
(four-year terms): cycle a. "January 1 following a general municipal
election and ending on December 31 of the next year"; b. from January 1 after
that "and ending on December 31 following a general municipal election".
Years, inclusive. -/
def cycleA (e : Nat) : Nat × Nat := (e + 1, e + 2)
def cycleB (e : Nat) : Nat × Nat := (e + 3, e + 4)

/-- § 18-38(a): "No person shall make contributions to any single candidate in
excess of $5,000.00 per contribution cycle. No political committee ... in
excess of $10,000.00". -/
def contributionCap (politicalCommittee : Bool) : Cents :=
  if politicalCommittee then dollars 10_000 else dollars 5_000

def withinCap (politicalCommittee : Bool) (cycleTotal : Cents) : Bool :=
  cycleTotal ≤ contributionCap politicalCommittee

/-- § 18-38(b): carried-over funds "not to exceed the maximum contribution that
the candidate may accept from a single donor under subsection (a), regardless
of category". **A choice:** both readings are given, the person cap and the
larger cap. -/
def carryOverPersonReading : Cents := contributionCap false
def carryOverLargestReading : Cents := max (contributionCap false) (contributionCap true)

/-- § 18-38(b): in a run-off, the statement of intent "within three days after
the run-off election is called". -/
def runoffIntentDue (called : Day) : Day := called.plus 3

/-- § 18-32: no delivery or acceptance in a city building; defenses: carrier
delivery, or an authorized fundraiser under a written agreement. -/
def cityBuildingOffense (inCityBuilding byCarrier authorizedEvent : Bool) : Bool :=
  inCityBuilding && !byCarrier && !authorizedEvent

/-- § 18-33: a candidate may not accept a contribution solicited by a member of
the listed boards; a city employee may solicit only off duty or on leave. -/
def employeeSolicitationOffense (offDutyOrLeave : Bool) : Bool := !offDutyOrLeave

/-- § 18-34: no contribution from an adverse litigant, or a holder of "ten
percent or more" of one, if the suit "seeks recovery of an unspecified amount
or of an amount in excess of $50,000.00"; not the litigant's attorneys. -/
def litigantBarred (adverse : Bool) (ownershipPercent : Option Nat) (claim : Option Cents)
    (attorney : Bool) : Bool :=
  adverse && !attorney &&
    (match ownershipPercent with | some p => 10 ≤ p | none => true) &&
    (match claim with | some c => dollars 50_000 < c | none => true)

/-- §§ 18-34, 18-36(a): an unknowingly accepted contribution goes back "within
ten days after the candidate becomes aware". -/
def returnDue (aware : Day) : Day := aware.plus 10

/-- § 18-36(b): the list of awards posted "by the 14th day after a city council
meeting". -/
def awardListDue (meeting : Day) : Day := meeting.plus 14

/-! § 18-41, § 18-84(b), § 18-104(b): "punishable as provided in section 1-6",
a fine "not exceeding $500.00": `Common.generalFineCap`. -/

/-! ### Art. V: lobbying -/

/-- § 18-72(a)(1)–(2): spending or pay of "$200.00 or more in a calendar
quarter, or $800.00 or more in a calendar year". Cents for each quarter. -/
def thresholdMet (q1 q2 q3 q4 : Cents) : Bool :=
  200_00 ≤ q1 || 200_00 ≤ q2 || 200_00 ≤ q3 || 200_00 ≤ q4 || 800_00 ≤ q1 + q2 + q3 + q4

/-- The quarterly test alone. -/
def quarterlyMet (q1 q2 q3 q4 : Cents) : Bool :=
  200_00 ≤ q1 || 200_00 ≤ q2 || 200_00 ≤ q3 || 200_00 ≤ q4

/-- Why a person communicates. -/
inductive Basis where
  /-- (a)(1) spending -/
  | spends
  /-- (a)(2) paid by another -/
  | paid
  /-- (a)(3) regular employment for the employer -/
  | employee
  deriving DecidableEq, Repr

/-- § 18-72: must register. (b) exempts, for executive-branch administrative
action and bases (a)(1)–(2) only, an act only a lawyer may perform, a union
representative for one member, and an "owner". -/
def mustRegister (b : Basis) (thresholds executiveOnly lawyerAct unionRep owner : Bool) : Bool :=
  let reached := match b with
    | .spends | .paid => thresholds
    | .employee => true
  let exempt := match b with
    | .spends | .paid => executiveOnly && (lawyerAct || unionRep || owner)
    | .employee => false
  reached && !exempt

/-- § 18-73: the affirmative defenses to failure to register: news media,
public-hearing testimony only, urging one's members, paying a registrant,
attending a paid event, or event-only reimbursement. -/
def registrationDefense (news hearingOnly urgingMembers payingRegistrant eventOnly eventReimbursement :
    Bool) : Bool :=
  news || hearingOnly || urgingMembers || payingRegistrant || eventOnly || eventReimbursement

/-- § 18-74(a): register "not later than five working days after" the first
communication; (c) "A registration expires one year from the date of its
filing". Working days counted Monday to Friday, holidays ignored
(`plusBusinessDays noHolidays`). -/
def registrationDue (firstContact : Day) : Day := plusBusinessDays noHolidays firstContact 5

/-- § 18-75(a): reports "between the first and tenth day of April, July,
October and January". -/
def reportWindowOpen (d : Day) : Bool :=
  let (_, m, dd) := d.ymd
  [1, 4, 7, 10].contains m && 1 ≤ dd && dd ≤ 10

/-- § 18-75(a)(2)–(3): itemize operational expenditures "of $50.00 or more";
itemize gifts "of $250.00 or more"; aggregate those "less than $250.00 but more
than $25.00". -/
inductive GiftTreatment where
  | itemized | aggregated | notReported
  deriving DecidableEq, Repr

def giftTreatment (amount : Cents) : GiftTreatment :=
  if dollars 250 ≤ amount then .itemized else if dollars 25 < amount then .aggregated else .notReported

/-- § 18-75(b): records kept "for six years"; (c) information to the registrant
"at least five days before" the report is due; § 18-77(a): termination
notice "within 30 days"; § 18-78(b)(3)–(4): kept "at least six years",
removed from current files "after two years". -/
def recordsYears : Nat := 6
def infoLeadDays : Nat := 5
def terminationDays : Nat := 30
def currentFileYears : Nat := 2

/-- § 18-79: a mailed registration or report is timely if sent "by certified
first-class United States mail, return receipt requested, or by common or
contract carrier", properly addressed and prepaid, marked within the period,
and "in fact received". Compare § 18-23 for Art. III, which takes any deposit
"in the United States Post Office". -/
def mailedTimely (certifiedOrCarrier prepaid markedInTime received : Bool) : Bool :=
  certifiedOrCarrier && prepaid && markedInTime && received

/-- §§ 18-81, 18-82: a registrant may not give a member a loan or a gift of
cash or a negotiable instrument; defenses: a lender in business "for more than
one year", a relative "within the second degree", a political contribution. -/
def restrictedGiftOffense (loanOrCash : Bool) (lenderYears : Option Nat) (relativeDegree : Option Nat)
    (politicalContribution : Bool) : Bool :=
  loanOrCash &&
    !((match lenderYears with | some y => 1 < y | none => false) ||
      (match relativeDegree with | some d => d ≤ 2 | none => false) ||
      politicalContribution)

/-- § 18-83(a): legislative advertising must say so and name who contracted
(and, if printed, the address). -/
def adDisclosureOk (saysLegislative namesContractor printed hasAddress : Bool) : Bool :=
  saysLegislative && namesContractor && (!printed || hasAddress)

/-- § 18-84(a): an offense only if the person "intentionally or knowingly
violates". -/
def lobbyingOffense (violation intentionalOrKnowing : Bool) : Bool := violation && intentionalOrKnowing

/-- § 18-85(c): if the person has not filed "before the twenty-first day after
the date on which the notice was deposited in the mail", the city attorney
"shall file a sworn complaint". § 18-86(c) repeats it with "21st". -/
def complaintRequired85 (mailed filed : Day) : Bool := (mailed.plus 21).n ≤ filed.n
def complaintRequired86 (mailed filed : Day) : Bool := (mailed.plus 21).n ≤ filed.n

/-- § 18-88(a)–(b): for "the one year period following his departure date", no
contract with the city, no "more than a 20 percent interest" in a city
contractor, and no lobbying, except "primarily acting for his own benefit" or
an uncompensated civic communication. (d) The departure date is the last day
of leave if leave is taken. The year runs to the same date next year; unlike
`Common.plusYears`, 29 February maps to 1 March, not 28 February. -/
def departureDate (lastDayWorked : Day) (leaveEnds : Option Day) : Day :=
  match leaveEnds with | some l => l | none => lastDayWorked

def formerOfficialBarred (departed t : Day) (interestPercent : Nat) (contractsDirectly : Bool) : Bool :=
  t ≤ yearsAfter departed && (contractsDirectly || 20 < interestPercent)
where
  yearsAfter (d : Day) : Day := anniversary d 1

/-- § 18-88(f): a contractor that hires, within a year of the contract, an
employee with "substantial and personal involvement" may be barred "for a
period of three years". -/
def contractorBarYears : Nat := 3

/-- § 18-89 ties the annual notice to "section 18-16(d)". The subjects of
§ 18-16's subsections. -/
inductive Topic16 where
  | rules | vote | counsel | complaints | report | noReport | referral | suspend | rebuke
  | expeditious | annualNotice
  deriving DecidableEq, Repr

def topic18_16 : Char → Topic16
  | 'a' => .rules | 'b' => .vote | 'c' => .counsel | 'd' => .complaints | 'e' => .report
  | 'f' => .noReport | 'g' => .referral | 'h' => .suspend | 'i' => .rebuke
  | 'j' => .expeditious | _ => .annualNotice

/-! ### Art. VI: electronic filing -/

/-- § 18-103(b): occupation and employer for contributors whose contributions
"in the aggregate exceed $500.00 in a reporting period". -/
def occupationRequired (aggregate : Cents) : Bool := dollars 500 < aggregate

/-- § 18-103(c)(1): paper filing allowed with an affidavit of no computer
records and no more than $20,000 in contributions or expenditures a year. -/
def paperAllowed (affidavit usesComputer : Bool) (contributions expenditures : Cents) : Bool :=
  affidavit && !usesComputer && contributions ≤ dollars 20_000 && expenditures ≤ dollars 20_000

/-- § 18-105(a): the city secretary "shall, within two business days following
the date of each report's receipt, instruct" the IT director to post it. The
last day to instruct. -/
def postingDue (received : Day) : Day := plusBusinessDays noHolidays received 2

/-! ## 3. Statements and proofs -/

/-! ### Art. I -/

/-- Every "contract" is over $50,000, so "any contract of any value" adds nothing:
a $10,000 agreement is never a contract. -/
theorem any_value_is_over_fifty_thousand (v : Cents) (h : isContract v = true) : dollars 50_000 < v := by
  simpa [isContract] using h

/-- A benefit from a contractor known to want a $10,000 contract: allowed on the
defined-term reading, barred on the any-value reading; the readings agree above
$50,000. -/
theorem any_value_readings_differ :
    contractorBenefitBarred false true (dollars 10_000) = false ∧
    contractorBenefitBarredAnyValue false true (dollars 10_000) = true ∧
    contractorBenefitBarred false true (dollars 50_001) =
      contractorBenefitBarredAnyValue false true (dollars 50_001) := by
  decide

/-- § 18-2's award period starts at publication, § 18-36(c)'s at the agenda
posting; both end 30 days after award. A day between publication and agenda
posting is in the first period only. -/
example : inAwardPeriod (date 2026 1 5) (date 2026 3 4) (date 2026 2 1) = true ∧
    inAwardPeriod (date 2026 2 25) (date 2026 3 4) (date 2026 2 1) = false ∧
    inAwardPeriod (date 2026 2 25) (date 2026 3 4) (date 2026 4 3) = true ∧
    inAwardPeriod (date 2026 2 25) (date 2026 3 4) (date 2026 4 4) = false := by decide

/-- $1 a year is donated service; $1.01 is not. -/
example : donated 1_00 = true ∧ donated 1_01 = false := by decide

/-- Unpaid civic work before a city agency is allowed to a salaried official;
paid work is not. -/
example : salariedRepresentationBarred true false = false ∧
    salariedRepresentationBarred true true = true := by decide

/-! ### Art. II -/

/-- With four present, the commission can act only if all four vote yes. -/
theorem bare_quorum_unanimous (yes : Nat) : mayAct 4 yes = true ↔ yes = 4 := by
  unfold mayAct quorum votesToAct
  constructor
  · intro h; simp at h; omega
  · intro h; subst h; decide

/-- Four of seven is a majority of the full commission. -/
example : 2 * votesToAct > members ∧ 2 * (votesToAct - 1) < members := by decide

/-- The even positions' first terms ended December 31, 1986, two weeks before
Ord. No. 87-59 restated them. -/
theorem initial_terms_spent : date 1986 12 31 < ordinance87_59 := by decide

/-- Odd positions expire in odd years, even positions in even years; in 2026
positions 2, 4 and 6 expire, in 2027 positions 1, 3, 5 and 7. -/
theorem terms_stagger :
    expiresIn 2 2026 = 2026 ∧ expiresIn 4 2026 = 2026 ∧ expiresIn 6 2026 = 2026 ∧
    expiresIn 1 2026 = 2027 ∧ expiresIn 3 2026 = 2027 ∧ expiresIn 7 2027 = 2027 := by decide

/-- An opinion requested January 15, 2026 is due March 16. -/
example : opinionDue (date 2026 1 15) = date 2026 3 16 := by decide

/-! ### Art. III -/

/-- Is `v` within the bounds § 18-21(h)(1) states for category `c`? -/
def inBounds (v : Cents) (c : Nat) : Bool :=
  match categoryBounds c with
  | (lo, hi) => lo.all (· ≤ v) && hi.all (v < ·)

/-- The amount categories cover every amount, and each amount lies within the
bounds stated for its category. -/
theorem categories_partition (v : Cents) :
    1 ≤ amountCategory v ∧ amountCategory v ≤ 7 ∧ inBounds v (amountCategory v) = true := by
  unfold amountCategory
  repeat' split
  all_goals simp [inBounds, categoryBounds]
  all_goals (simp only [Cents] at *; omega)

/-- Boundaries: $999 is I, $1,000 is II, $999,999 is VI, $1,000,000 is VII. -/
example : amountCategory (dollars 999) = 1 ∧ amountCategory (dollars 1_000) = 2 ∧
    amountCategory (dollars 999_999) = 6 ∧ amountCategory (dollars 1_000_000) = 7 := by decide

/-- Interest of exactly 5 % is category I; 5.1 % is II; exactly 20 % is IV;
20.1 % is V. -/
example : rateCategory 50 = 1 ∧ rateCategory 51 = 2 ∧ rateCategory 200 = 4 ∧ rateCategory 201 = 5 := by
  decide

/-- Three $100 gifts from one source are reported; from a sibling, not. -/
example : giftReported [dollars 100, dollars 100, dollars 100] false = true ∧
    giftReported [dollars 100, dollars 100, dollars 100] true = false ∧
    giftReported [dollars 250] false = false := by decide

/-- April 30, 2028 is a Sunday: under § 18-23 the statement is due Monday,
May 1. -/
example : (date 2028 4 30).weekday = 6 ∧ filingDeadline [] (date 2028 4 30) = date 2028 5 1 := by
  decide

/-- April 30, 2033 is a Saturday: § 18-23 moves the deadline to Monday, May 2;
§ 1-2's rule, were it to apply, would not move it. -/
theorem saturday_deadline_moves :
    (date 2033 4 30).weekday = 5 ∧ filingDeadline [] (date 2033 4 30) = date 2033 5 2 ∧
    codeDeadline [] (date 2033 4 30) = date 2033 4 30 := by decide

/-- A candidate whose ballot deadline is August 18 and whose election is
November 3: the state statement is due September 7 (20 days), earlier than
October 29 (5 days before). -/
theorem candidate_deadline_from_state :
    candidateDue (date 2026 8 18) (date 2026 11 3) = date 2026 9 7 := by decide

/-- An appointee named June 1 files by June 16. -/
example : appointeeDue (date 2026 6 1) = date 2026 6 16 := by decide

/-- The disclosure fine is within § 1-6's ceiling and Class C's. -/
example : disclosureFineRange.2 ≤ generalFineCap ∧ generalFineCap = dollars (maxFine .classC) := by
  decide

/-! ### Art. IV -/

/-- The two cycles cover the four years between elections, back to back. -/
theorem cycles_tile (e : Nat) :
    (cycleA e).1 = e + 1 ∧ (cycleB e).1 = (cycleA e).2 + 1 ∧ (cycleB e).2 = e + 4 := by
  simp [cycleA, cycleB]

/-- A committee may give $10,000; a person $5,000. -/
example : withinCap false (dollars 5_000) = true ∧ withinCap false (dollars 5_001) = false ∧
    withinCap true (dollars 10_000) = true := by decide

/-- § 18-38(b)'s carry-over cap is $5,000 on one reading and $10,000 on the other. -/
theorem carry_over_readings :
    carryOverPersonReading = dollars 5_000 ∧ carryOverLargestReading = dollars 10_000 := by
  decide

/-- A litigant claiming exactly $50,000 may give; one claiming $50,001 or an
unspecified amount may not; a 9 % owner may. -/
example : litigantBarred true none (some (dollars 50_000)) false = false ∧
    litigantBarred true none (some (dollars 50_001)) false = true ∧
    litigantBarred true none none false = true ∧
    litigantBarred true (some 9) none false = false := by decide

/-- A contribution mailed to City Hall is no offense. -/
example : cityBuildingOffense true true false = false := by decide

/-! ### Art. V -/

/-- Four quarters each under $200 never reach $800: the annual test adds
nothing to the quarterly one. -/
theorem annual_threshold_redundant (q1 q2 q3 q4 : Cents) :
    thresholdMet q1 q2 q3 q4 = quarterlyMet q1 q2 q3 q4 := by
  simp only [thresholdMet, quarterlyMet]
  by_cases h1 : 200_00 ≤ q1 <;> by_cases h2 : 200_00 ≤ q2 <;> by_cases h3 : 200_00 ≤ q3 <;>
    by_cases h4 : 200_00 ≤ q4 <;> simp [h1, h2, h3, h4] <;> (simp only [Cents] at *; omega)

/-- An in-house lawyer lobbying an agency for the employer must register; an
outside lawyer paid to do the same act need not. -/
theorem in_house_attorney_registers :
    mustRegister .employee false true true false false = true ∧
    mustRegister .paid true true true false false = false := by decide

/-- A first contact on Friday, May 1, 2026: register by Friday, May 8. -/
example : (date 2026 5 1).weekday = 4 ∧ registrationDue (date 2026 5 1) = date 2026 5 8 := by decide

/-- April 10 is in the reporting window; April 11 is not. -/
example : reportWindowOpen (date 2026 4 10) = true ∧ reportWindowOpen (date 2026 4 11) = false := by
  decide

/-- A $250 gift is itemized, $26 aggregated, $25 not reported. -/
example : giftTreatment (dollars 250) = .itemized ∧ giftTreatment (dollars 26) = .aggregated ∧
    giftTreatment (dollars 25) = .notReported := by decide

/-- A bank loan from a lender in business two years is a defense; from one in
business for exactly one year, not. -/
example : restrictedGiftOffense true (some 2) none false = false ∧
    restrictedGiftOffense true (some 1) none false = true := by decide

/-- §§ 18-85(c) and 18-86(c) give the same rule. -/
theorem twenty_one_days_twice (m f : Day) : complaintRequired85 m f = complaintRequired86 m f := rfl

/-- A former official may hold 20 % of a city contractor; 21 % is barred in the
first year. -/
example : formerOfficialBarred (date 2026 1 31) (date 2026 6 1) 20 false = false ∧
    formerOfficialBarred (date 2026 1 31) (date 2026 6 1) 21 false = true ∧
    formerOfficialBarred (date 2026 1 31) (date 2027 2 1) 21 false = false := by decide

/-- Leave pushes the departure date to the end of the leave. -/
example : departureDate (date 2026 1 31) (some (date 2026 3 15)) = date 2026 3 15 := by decide

/-- § 18-89's "section 18-16(d)" is about complaints; the annual notice is (k). -/
theorem notice_cross_reference_misdirected :
    topic18_16 'd' = .complaints ∧ topic18_16 'k' = .annualNotice := by decide

/-! ### Art. VI -/

/-- $500 in a period does not require the occupation; $501 does. -/
example : occupationRequired (dollars 500) = false ∧ occupationRequired (dollars 501) = true := by
  decide

/-- A paper filer with $20,001 in contributions must file electronically. -/
example : paperAllowed true false (dollars 20_001) 0 = false ∧
    paperAllowed true false (dollars 20_000) 0 = true := by
  decide

/-- A report received Thursday is sent for posting by the next Monday. -/
example : (date 2026 12 10).weekday = 3 ∧ postingDue (date 2026 12 10) = date 2026 12 14 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def carryOverCap : OpenQuestion where
  sections := [(.EL, "251.001")]
  question := "Houston Code § 18-38(b): is the cap on carried-over contributions the \
    $5,000 limit for a person or the $10,000 limit for a political committee ('regardless \
    of category')?"
  assumed := "Both are modelled (`carryOverPersonReading`, `carryOverLargestReading`)."

def candidateFilingDate : OpenQuestion where
  sections := [(.LG, "145.004")]
  question := "Houston Code § 18-21(c): what is 'the filing date provided herein' for \
    candidates, which the article does not state?"
  assumed := "The Local Government Code § 145.004(c) date (`candidateDue`)."

def affidavitTiming : OpenQuestion where
  sections := [(.GV, "553.002")]
  question := "Houston Code § 18-5 and Government Code § 553.002(a): does 'within 10 days \
    before the date on which the property is to be acquired' mean no later than the tenth \
    day before, or at some time during the ten days before?"
  assumed := "No later than the tenth day before (`propertyAffidavitTimely`)."

theorem carryOverCap_settled : Settled carryOverCap := sorry
theorem candidateFilingDate_settled : Settled candidateFilingDate := sorry
theorem affidavitTiming_settled : Settled affidavitTiming := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch18Ethics
