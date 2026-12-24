import TxLaw.Rules.Core
import TxLaw.Rules.Houston.Common
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 16: municipal courts

Written from the printed code (Supplement No. 92; Chapter 16 as amended through
Ord. No. 2023-909), in three passes:

1. **Types** – a judge's appointment, a fund and its uses, a crossing-guard
   application, an appointed counsel's appearances, a parking citation's
   timeline.
2. **The text, clause by clause** – Art. I: the 30 courts (§ 16-2), the judges'
   four- and two-year terms, holdover and vacancy (§ 16-3), the substitute's
   daily pay (§ 16-5), the child safety fund and its order of priority for
   crossing guards (§ 16-8), the four funds fed by the local consolidated fee
   and what each may pay for (§§ 16-9, 16-10, 16-13 to 16-15), court security
   officers (§ 16-11), the secure-area offense, defense and $100–$500 fine
   (§ 16-12). Art. II: the clerk's daily report (§ 16-23). Art. III: right to
   counsel and appointment (§ 16-43), the appointed counsel fee schedule
   (§ 16-44), city employees in the defense (§ 16-45), the docket (§ 16-46),
   failure to appear (§ 16-47), pleas (§ 16-48), jury pay of $6 a day or part of
   a day for one not exempted or excused (§ 16-49),
   installment payment and when jail is allowed (§§ 16-50, 16-51), remittance
   (§ 16-52), the commitment report (§ 16-53), the free first copy of the rules
   (§ 16-55). Art. IV: parking adjudication: jurisdiction (§ 16-61), the 30-day
   hearing and online windows, default, the added fine after 30 days, the
   30-day appeal, the bond that stays enforcement and the grounds of reversal
   (§§ 16-64 to 16-68).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **§ 16-68 cites the wrong subsection.** It enforces "the added fine amount
  for delayed payment as provided in section 16-66(g)"; the added fine is in
  § 16-66(f), and (g) is court costs (`added_fine_reference_off_by_one`).
  § 16-66(f) itself still cites "subsection (f)" for the admission of liability,
  which the printer corrected to "(e)".
* **The 30-day windows meet at one day.** A person may appear for a hearing on
  the 30th day (§ 16-64(c)), and the added fine falls due if the citation "or
  fine ordered by an adjudication hearing officer is not fully satisfied within
  30 days from the date of issuance of the citation" (§ 16-66(f)). One who uses
  the whole hearing window and is found liable on day 30 has that day alone to
  pay (`full_window_leaves_one_day`); the 30-day appeal runs to day 60, but
  without a bond it does not stay enforcement (§ 16-67(a)), so an appeal does
  not hold off the added fine (`appeal_does_not_stop_added_fine`).
* **Equal shares and the cost cap.** § 16-8(c)(4) apportions a short fund
  "equally on the basis of the total number" of crossings, yet no school or
  district may be paid "greater than its actual service costs". A school whose
  crossings cost less than their equal shares leaves money that the text does
  not redistribute: not to the elementary schools still short, and not to
  secondary crossings, which take only what remains "after full payment" of the
  elementary costs (`equal_share_strands_money`). The money stays in the fund;
  § 16-8(c)(1) lets a "surplus" go to other uses only once crossing guards "have
  been funded", which they have not.
* **One fee per half day.** § 16-44(c) lets appointed counsel take one fee for
  each half day in court, whatever the number of cases, so a third appearance in
  a day pays nothing (`third_appearance_unpaid`), and the most for a day is
  twice the highest fee for the kind of appearance.
* **The secure-area fine defers to state law** for "any conduct that also
  constitutes a violation of state law" (§ 16-12(d)), so the $100–$500 range
  governs only conduct that is no state offense (`secure_area_state_law_displaces`).

Choices, each marked "**A choice:**" where made: days are counted from the
day of issuance (day 0); "within 30 days" includes day 30; a 30th day that is a
Sunday or closed-office holiday is not carried over by § 1-2 (the other reading
is `contestTimelyExtended` and the definitions after it); failure to pay, without
a stated refusal, can be enough for jail, and inability to pay in full bars it
(`mayJail`). For the appeal alone a state statute gives its own count, from the
filing of the order and past a Saturday, Sunday or holiday
(`appealTimelyStateStatute`, `appeal_counts_differ`).

Not modelled: the creation of the department and offices (§§ 16-1, 16-4, 16-6,
16-7, 16-21, 16-22, 16-24), whose terms are administrative; what state law
provides on procedure, removal and appeal (§§ 16-41, 16-54); the amounts of the
local consolidated fee and the child safety fine, which are set by state law;
the presiding judge's procedures (§ 16-62); the crossing-guard application
notice (§ 16-8(c)(2)–(3)) beyond its mailing list. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch16MunicipalCourts

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Chapter 16 rests on: the child safety fund (Local
Government Code §§ 106.002, 106.003), the local consolidated fee and the funds
it feeds (§§ 134.103, 134.154), the filing, enforcement and appeal of parking
adjudication orders (Transportation Code §§ 682.009–682.011), computing a
period under that code (Government Code § 311.014) and jail for an unpaid fine
(Code of Criminal Procedure art. 45A.261). -/
def cites : List (Code × String) :=
  [(.LG, "106.002"), (.LG, "106.003"), (.LG, "134.103"), (.LG, "134.154"),
   (.TN, "682.009"), (.TN, "682.010"), (.TN, "682.011"), (.GV, "311.014"),
   (.CR, "45A.261")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["16-2", "16-3", "16-5", "16-8", "16-9", "16-10", "16-11", "16-12", "16-13", "16-14",
   "16-15", "16-23", "16-42", "16-43", "16-44", "16-45", "16-46", "16-47", "16-48",
   "16-49", "16-50", "16-51", "16-52", "16-53", "16-55", "16-61", "16-64",
   "16-64.1", "16-65", "16-66", "16-67", "16-68"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types and Article I -/

/-- § 16-2(a): "30 municipal courts of record ... numbers 1 through 30". -/
def courtNumbers : List Nat := (List.range 30).map (· + 1)

def isCourt (n : Nat) : Bool := courtNumbers.contains n

/-- § 16-3(a): full-time and substitute (associate) judges. -/
inductive JudgeKind where
  | fullTime | substitute
  deriving DecidableEq, Repr

/-- § 16-3(c): "a term of four years" for a full-time judge, "two years" for a
substitute, each beginning when council confirms. -/
def termYears : JudgeKind → Nat
  | .fullTime => 4
  | .substitute => 2

/-- § 16-3(c): a judge "shall continue in office after his term has expired until
he is reappointed or his successor has been appointed and qualified"; "no
holdover period ... shall ever be deemed a reappointment". Years since
confirmation; in office if in term or held over. -/
def inOffice (k : JudgeKind) (yearsSince : Nat) (successorQualified : Bool) : Bool :=
  decide (yearsSince < termYears k) || !successorQualified

/-- § 16-3(c): "If an office becomes vacant during a term, then a qualified person
shall be appointed and confirmed to the completion of the unexpired term." The
successor's years left. -/
def unexpiredYears (k : JudgeKind) (yearsServed : Nat) : Nat := termYears k - yearsServed

/-- § 16-3(b): the state qualifications, and residence in the city "at the time of
appointment and qualification". -/
def judgeEligible (stateQualified residentAtAppointment : Bool) : Bool :=
  stateQualified && residentAtAppointment

/-- § 16-5: a substitute is paid for each day served "an amount equal to the
minimum daily amount payable to a full-time municipal judge", only after the
presiding judge certifies the service. In cents. -/
def substitutePay (minDailyFullTime : Cents) (days : Nat) (certified : Bool) : Cents :=
  if certified then minDailyFullTime * days else 0

/-! ### § 16-8: the child safety fund -/

/-- § 16-8(c)(4): a crossing-guard application, with its approved allowable cost.
**A choice:** the cost cap is stated per "school district or school"; each crossing
here stands for a school with one crossing, so the cap falls on the crossing. -/
structure Crossing where
  elementary : Bool
  cost : Cents
  deriving DecidableEq, Repr

/-- The equal share and its cap: "apportioned equally on the basis of the total
number ... of crossings", and "No school district or school shall be reimbursed
an amount greater than its actual service costs". -/
def cappedShare (pool : Cents) (n : Nat) (c : Crossing) : Cents := min (pool / n) c.cost

/-- The payments to one tier (elementary or secondary): full costs if the pool
covers them, otherwise the capped equal share. -/
def payTier (pool : Cents) (cs : List Crossing) : List Cents :=
  let total := (cs.map (·.cost)).sum
  if total ≤ pool then cs.map (·.cost) else cs.map (cappedShare pool cs.length)

/-- § 16-8(c)(4): elementary first "to cover the full costs"; only "In the event
that the monies available in the fund are sufficient to pay the full costs of
elementary school crossing guard services" do "the funds remaining after full
payment" go to secondary crossings "in the same manner". Returns the two tiers'
payments. -/
def payGuards (fund : Cents) (cs : List Crossing) : List Cents × List Cents :=
  let el := cs.filter (·.elementary)
  let sec := cs.filter (!·.elementary)
  let elTotal := (el.map (·.cost)).sum
  let secPool := if elTotal ≤ fund then fund - elTotal else 0
  (payTier fund el, payTier secPool sec)

/-- § 16-8(c)(1): crossing guards are "the first priority"; nothing goes to
administrative expenses or other child services "unless a surplus of funding
exists after school crossing guard services have been funded". -/
def otherUsesAllowed (fund guardCosts : Cents) : Bool := guardCosts < fund

/-! ### The funds fed by the local consolidated fee -/

/-- The funds of §§ 16-8 to 16-14. -/
inductive Fund where
  | childSafety | youthDiversion | buildingSecurity | technology | jury
  deriving DecidableEq, Repr

/-- What a fund pays for. -/
inductive Use where
  | crossingGuards | childSafetyAdmin | otherChildServices | juvenileCaseManager
  | securityEquipment | securityServices | technology
  | jurorReimbursement | juryServices | general
  deriving DecidableEq, Repr

/-- §§ 16-9(d), 16-10(b), 16-13(b), 16-14(b): each fund "may only be used" (the
jury fund, "may be used only") for its purposes: "security equipment and
services"; "juror reimbursements and otherwise finance jury services".
§ 16-8(c)(1): the child safety fund pays crossing guards first; "administrative
expenses" and "other child services" only if "a surplus of funding exists after
school crossing guard services have been funded". `surplus`:
`otherUsesAllowed`. -/
def useAllowed (f : Fund) (u : Use) (surplus : Bool := false) : Bool :=
  match f, u with
  | .childSafety, .crossingGuards => true
  | .childSafety, .childSafetyAdmin => surplus
  | .childSafety, .otherChildServices => surplus
  | .youthDiversion, .juvenileCaseManager => true
  | .buildingSecurity, .securityEquipment => true
  | .buildingSecurity, .securityServices => true
  | .technology, .technology => true
  | .jury, .jurorReimbursement => true
  | .jury, .juryServices => true
  | _, _ => false

/-- § 16-15(a): "A person convicted of a nonjailable misdemeanor offense, including
a criminal violation of a municipal ordinance, shall pay a local consolidated fee
... in addition to all other costs". The amount is set by Local Government Code
§ 134.103, a parameter here. -/
def consolidatedFeeOwed (amount : Cents) (convicted nonjailable : Bool) : Cents :=
  if convicted && nonjailable then amount else 0

/-- § 16-11(c): court security officers "shall not be peace officers" nor police
officers nor marshals, nor classified under Local Government Code ch. 143. -/
def securityOfficerIsPeaceOfficer : Bool := false

/-! ### § 16-12: the secure area -/

/-- § 16-12(b), (c): entering or attempting to enter a secure area "without fully
complying with the provisions of the security system" is unlawful; "It is a
defense ... that the accused person is a peace officer of the city or ... a
contractor, officer or employee of the city who holds a valid security system
pass". -/
def secureAreaOffense (bypassed cityPeaceOfficer cityPassHolder : Bool) : Bool :=
  bypassed && !(cityPeaceOfficer || cityPassHolder)

/-- § 16-12(d): "a fine of not less than $100.00 nor more than $500.00 provided
that any conduct that also constitutes a violation of state law shall be
punishable as provided by state law". `none`: state law governs. -/
def secureAreaFine (alsoStateOffense : Bool) : Option (Cents × Cents) :=
  if alsoStateOffense then none else some (dollars 100, dollars 500)

/-! ## 2. Articles II and III -/

/-- § 16-23: the clerk's report is daily; § 16-53: the chief's report "daily,
except on legal holidays". -/
def reportDue (clerk : Bool) (legalHoliday : Bool) : Bool := clerk || !legalHoliday

/-- § 16-42: "The municipal courts shall hold no terms and shall be at all times
open for the transaction of business." -/
def courtOpen (_minuteOfWeek : Nat) : Bool := true

/-- A municipal court defendant, for § 16-43. -/
structure Defendant where
  moralTurpitude : Bool
  juvenileNonTraffic : Bool
  indigent : Bool
  /-- for a juvenile: "in the best interest of the juvenile" and "in the interest of
  justice", judgments of the court -/
  bestInterestAndJustice : Bool
  deriving DecidableEq, Repr

/-- § 16-43(b): the court must tell the defendant of the right to appointed
counsel before any plea if the charge involves moral turpitude or the
defendant is a juvenile charged with a non-traffic offense. -/
def mustInformOfAppointment (d : Defendant) : Bool := d.moralTurpitude || d.juvenileNonTraffic

/-- § 16-43(c): appointment is required for an indigent defendant charged with an
offense of moral turpitude; for a juvenile non-traffic defendant, also on the
court's findings of best interest and the interest of justice. -/
def mustAppoint (d : Defendant) : Bool :=
  d.indigent && (d.moralTurpitude || (d.juvenileNonTraffic && d.bestInterestAndJustice))

/-- § 16-44(a): the three kinds of paid service. -/
inductive Service where
  | appearance | juryTrial | appeal
  deriving DecidableEq, Repr

/-- § 16-44(a)(1)–(3): "not less than $50.00 nor more than $100.00" for an
appearance; $100 to $150 for a jury trial; $100 to $150 for an appeal to final
conclusion. -/
def feeRange : Service → Cents × Cents
  | .appearance => (dollars 50, dollars 100)
  | .juryTrial => (dollars 100, dollars 150)
  | .appeal => (dollars 100, dollars 150)

/-- § 16-44(b): "The minimum fee will be automatically allowed unless the
municipal judge ... orders a higher fee within five days of the attorney's
appearance." `order`: the day after the appearance and the amount ordered. -/
def feeAllowed (s : Service) (order : Option (Nat × Cents)) : Cents :=
  match order with
  | some (day, amt) =>
    if day ≤ 5 && (feeRange s).1 ≤ amt && amt ≤ (feeRange s).2 then amt else (feeRange s).1
  | none => (feeRange s).1

/-- § 16-44(c): an attorney "may not receive more than one fee for each one half day in
court, regardless of the number of cases". The fees paid for appearances in a day,
listed by half day (`false` morning, `true` afternoon). -/
def feesPaidForDay (halves : List Bool) : Nat :=
  (if halves.contains false then 1 else 0) + (if halves.contains true then 1 else 0)

/-- § 16-45: a person on the city payroll may not be "interested in the defense",
"except so far as may be necessary to give evidence". -/
def employeeDefenseOffense (cityPaid interestedInDefense onlyAsWitness : Bool) : Bool :=
  cityPaid && interestedInDefense && !onlyAsWitness

/-- § 16-46: the nine items of the docket. -/
def docketItems : Nat := 9

/-- § 16-47: "unlawful for any person knowingly to fail to appear for the
arraignment or trial". The general penalty, § 1-6: up to $500 (`generalFineCap`). -/
def failureToAppearOffense (knowing appeared : Bool) : Bool := knowing && !appeared

/-- § 16-48(b): a guilty plea only before a judge; a not-guilty plea goes to trial
"either by the court or by a jury, as the defendant may elect". -/
inductive Plea where
  | guilty | notGuilty
  deriving DecidableEq, Repr

inductive Next where
  | fineAndCosts | trialByCourt | trialByJury
  deriving DecidableEq, Repr

def afterPlea (p : Plea) (electsJury : Bool) : Next :=
  match p with
  | .guilty => .fineAndCosts
  | .notGuilty => if electsJury then .trialByJury else .trialByCourt

/-- § 16-49: "A person who responds to the process of the municipal courts and is
not exempted or excused from service, shall be entitled to compensation at the
rate of $6.00 per day or any portion of a day, regardless of whether the person is
actually selected". `minutesByDay`: minutes attended on each day; a day with any
attendance counts once, and parts of different days are not added together. -/
def juryPay (responded exemptedOrExcused : Bool) (minutesByDay : List Nat) : Cents :=
  if responded && !exemptedOrExcused then
    dollars 6 * (minutesByDay.filter (0 < ·)).length
  else 0

/-- § 16-51(c): "Only in the event that the defendant fails to pay the fine assessed
or fails to pay an installment after having signed an installment agreement, may
the defendant be incarcerated ... No person may be imprisoned because he cannot
pay the full amount". `failedToPay`: the fine assessed was not paid when due (one
keeping a deferral or an installment agreement has not failed), whether or not
he said he would not.
**A choice:** failure is enough for "may", as the first sentence says, although
the next one, "shall be incarcerated", speaks of one who "refuses to pay". And
inability to pay in full bars jail for that failure, a stated refusal included,
since jail "until the fine is fully satisfied" of one who cannot pay it is
imprisonment because he cannot pay. It does not bar jail for missing an
installment he signed for. Code of Criminal Procedure art. 45A.261 adds a
hearing and written findings, which are not modelled. -/
def mayJail (failedToPay missedInstallment unableToPayInFull : Bool) : Bool :=
  missedInstallment || (failedToPay && !unableToPayInFull)

/-- § 16-51(b): the six items of an installment petition. -/
def installmentPetitionItems : Nat := 6

/-- § 16-52: the presiding judge may remit "all or any part" of fines and costs. -/
def remitOk (owed remitted : Cents) : Bool := remitted ≤ owed

/-- § 16-55: copies of the rules at cost, but "no fee shall be imposed for the first
copy supplied to any indigent defendant who makes an affidavit". -/
def rulesCopyFee (cost : Cents) (indigentAffidavit firstCopy : Bool) : Cents :=
  if indigentAffidavit && firstCopy then 0 else cost

/-! ## 3. Article IV: adjudication of parking citations -/

/-- § 16-61: the chapter 26 articles over which the department has original
jurisdiction: II, IV, VI, XI, XII and division 1 of III (written `(3, 1)`), and
Fire Code parking offenses. -/
def parkingJurisdiction : List (Nat × Nat) := [(2, 0), (4, 0), (6, 0), (11, 0), (12, 0), (3, 1)]

/-- Days are counted from the day of issuance, day 0. -/
def windowDays : Nat := 30

/-- § 16-64(c): the instanter hearing, "by appearing in person ... within 30 days
from the date of issuance"; § 16-64.1: online "within 30 days of the issuance".
**A choice:** day 30 is inside. -/
def contestTimely (day : Nat) : Bool := day ≤ windowDays

/-- § 16-66(e): "Failure ... to appear ... within 30 days from the issuance of the
citation shall be considered an admission of liability". -/
def defaultAdmission (appearedDay : Option Nat) : Bool :=
  match appearedDay with
  | some d => windowDays < d
  | none => true

/-- § 16-66(f): an added fine "if a citation or fine ordered by an adjudication
hearing officer is not fully satisfied within 30 days from the date of issuance
of the citation". -/
def addedFineDue (paidDay : Option Nat) (today : Nat) : Bool :=
  match paidDay with
  | some p => windowDays < p && windowDays < today
  | none => windowDays < today

/-- § 16-67(a): notice of appeal "not later than thirty days after the date on which
the adjudication hearing officer entered the finding of liability". This is the
ordinance's count; the state statute's is `appealTimelyStateStatute`. -/
def appealTimely (findingDay filedDay : Nat) : Bool :=
  decide (findingDay ≤ filedDay ∧ filedDay ≤ findingDay + 30)

/-- § 16-67(a): "Unless the person, on or before the date of filing of the notice
of appeal, posts a bond in the amount of the civil penalty and any late fees, an
appeal does not stay the enforcement". A bond for more includes that amount. -/
def enforcementStayed (appealed : Bool) (bondDay filedDay : Option Nat)
    (bond civilPenalty lateFees : Cents) : Bool :=
  appealed && decide (civilPenalty + lateFees ≤ bond) && match bondDay, filedDay with
    | some b, some f => b ≤ f
    | _, _ => false

/-- § 16-67(a): "The appellate filing fee shall be refunded if the municipal court
overturns the hearing officer's finding". -/
def appealFeeRefund (fee : Cents) (overturned : Bool) : Cents := if overturned then fee else 0

/-- § 16-67(b): the court "shall not reverse" unless the decision is (1) in
violation of law, (2) not reasonably supported by substantial evidence, or (3)
arbitrary and capricious or an abuse of discretion. Each is a judgment input. -/
def mayReverse (violatesLaw noSubstantialEvidence arbitrary : Bool) : Bool :=
  violatesLaw || noSubstantialEvidence || arbitrary

/-- § 16-66(c): liable if the officer "determines by the preponderance of the
evidence that the violation was committed by the person charged". § 16-65(a)
presumes only who parked: the registered owner "is the person who parked or
stopped the vehicle". `violationShown`: a preponderance that the violation
happened; `byPersonShown`: a preponderance, without the presumption, that the
person charged committed it. -/
def liable (registeredOwner rebutted violationShown byPersonShown : Bool) : Bool :=
  violationShown && ((registeredOwner && !rebutted) || byPersonShown)

/-! ### The § 1-2 extension reading of the 30-day windows

§ 1-2 "Computation of time" counts the last day "unless it is a Sunday or a legal
holiday on which city offices are closed, in which event the period runs until the
end of the next day which is neither". It speaks of time "before any
proceedings"; whether it reaches periods running after an event is open
(`Common.withinDays`). **A choice:** the definitions above count strictly. These
take calendar days and give the other reading. -/

def contestTimelyExtended (holiday : Holidays) (issued appeared : Day) : Bool :=
  withinDays holiday issued appeared windowDays

def defaultAdmissionExtended (holiday : Holidays) (issued : Day) (appeared : Option Day) : Bool :=
  match appeared with
  | some d => !contestTimelyExtended holiday issued d
  | none => true

def addedFineDueExtended (holiday : Holidays) (issued : Day) (paid : Option Day)
    (today : Day) : Bool :=
  !withinDays holiday issued today windowDays &&
  match paid with
  | some p => !withinDays holiday issued p windowDays
  | none => true

def appealTimelyExtended (holiday : Holidays) (found filed : Day) : Bool :=
  decide (found.n ≤ filed.n) && withinDays holiday found filed 30

/-! ### The state statute's count for the appeal -/

/-- Transportation Code § 682.011(a): the appeal is filed "not later than the 30th
day after the date on which the order is filed". Government Code § 311.014(b),
which computes periods under that code: a last day that is "a Saturday, Sunday,
or legal holiday" extends to the next day that is none of them. § 1-2 itself
yields to "applicable statutes of the state". The ordinance counts from the day
the finding was entered instead. -/
def appealTimelyStateStatute (holiday : Holidays) (orderFiled filed : Day) : Bool :=
  decide (orderFiled.n ≤ filed.n) &&
  decide (filed.n ≤ ((orderFiled.plus 30).rollPast fun d => isWeekend d || holiday d).n)

/-- The lettered subsections of § 16-66 and what each states, for § 16-68. -/
def section16_66 : List (Char × String) :=
  [('a', "admit or deny"), ('b', "officer need not attend"), ('c', "preponderance"),
   ('d', "order"), ('e', "default"), ('f', "fines; added fine"), ('g', "court costs"),
   ('h', "recording")]

#guard TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s =>
  s.label == "16-66" && s.subdivisions == 8

/-! ## 4. Statements and proofs -/

/-- Thirty courts, numbered 1 to 30. -/
example : isCourt 1 = true ∧ isCourt 30 = true ∧ isCourt 0 = false ∧ isCourt 31 = false := by
  decide

/-- A full-time judge in year 5 without a qualified successor still holds office;
with one, not. A substitute's term is half a full-time judge's. -/
example : inOffice .fullTime 5 false = true ∧ inOffice .fullTime 5 true = false := by decide
theorem substitute_half_term : 2 * termYears .substitute = termYears .fullTime := by decide

/-- A successor to a full-time judge who left after one year serves three. -/
example : unexpiredYears .fullTime 1 = 3 := by decide

/-- No pay for a substitute's day without the presiding judge's certificate. -/
theorem substitute_needs_certificate (r : Cents) (d : Nat) : substitutePay r d false = 0 := rfl

/-- A fund that covers every elementary crossing pays them in full first. -/
example : payGuards 1_000 [⟨true, 300⟩, ⟨true, 300⟩, ⟨false, 600⟩] = ([300, 300], [400]) := by
  decide

/-- A short fund, $900 for three elementary schools with one crossing each, costing
$100, $500 and $600, and a secondary crossing costing $50: the equal share is $300,
capped at $100 for the cheap school, so $700 is paid; the $200 left over goes
neither to the two elementary schools still short nor, since elementary costs were
not met in full, to the secondary crossing. -/
theorem equal_share_strands_money :
    let cs : List Crossing := [⟨true, 100⟩, ⟨true, 500⟩, ⟨true, 600⟩, ⟨false, 50⟩]
    (payGuards 900 cs).1 = [100, 300, 300] ∧ (payGuards 900 cs).1.sum = 700 ∧
    (payGuards 900 cs).2 = [0] := by decide

/-- A tier never receives more than its pool when the pool is short, and each
crossing never more than its cost. -/
theorem capped_share_le_cost (p n : Nat) (c : Crossing) : cappedShare p n c ≤ c.cost :=
  Nat.min_le_right _ _

/-- Nothing for other child services when guard costs take the whole fund. -/
example : otherUsesAllowed 1_000 1_000 = false := by decide

/-- What each fund may pay for, without and with a child safety surplus. -/
theorem uses_of_each_fund :
    let all : List Use := [.crossingGuards, .childSafetyAdmin, .otherChildServices,
      .juvenileCaseManager, .securityEquipment, .securityServices, .technology,
      .jurorReimbursement, .juryServices, .general]
    all.filter (useAllowed .childSafety ·) = [.crossingGuards] ∧
    all.filter (useAllowed .childSafety · true) =
      [.crossingGuards, .childSafetyAdmin, .otherChildServices] ∧
    all.filter (useAllowed .youthDiversion ·) = [.juvenileCaseManager] ∧
    all.filter (useAllowed .buildingSecurity ·) = [.securityEquipment, .securityServices] ∧
    all.filter (useAllowed .technology ·) = [.technology] ∧
    all.filter (useAllowed .jury ·) = [.jurorReimbursement, .juryServices] := by decide

/-- $1,000 in the child safety fund against $600 of guard costs leaves a surplus
that other child services may take. -/
example : useAllowed .childSafety .otherChildServices
    (otherUsesAllowed (dollars 1_000) (dollars 600)) = true := by decide

/-- The jury fund may not buy technology; no fund is a general fund. -/
example : useAllowed .jury .technology = false := by decide
theorem no_general_use (f : Fund) (surplus : Bool) : useAllowed f .general surplus = false := by
  cases f <;> rfl

/-- A city peace officer who walks around the magnetometer has a defense; a
visitor does not, and the fine is $100–$500 unless it is also a state offense. -/
example : secureAreaOffense true true false = false ∧ secureAreaOffense true false false = true := by
  decide

theorem secure_area_state_law_displaces :
    secureAreaFine true = none ∧ secureAreaFine false = some (dollars 100, dollars 500) := by decide

/-- Every defendant who must have counsel appointed was owed the warning. -/
theorem appointment_implies_warning (d : Defendant) (h : mustAppoint d = true) :
    mustInformOfAppointment d = true := by
  cases d with
  | mk a b c e => cases a <;> cases b <;> cases c <;> cases e <;> simp_all [mustAppoint, mustInformOfAppointment]

/-- An indigent juvenile on a non-traffic charge without the court's findings need
not be given counsel, though she must be told of the right. -/
example : mustAppoint ⟨false, true, true, false⟩ = false ∧
    mustInformOfAppointment ⟨false, true, true, false⟩ = true := by decide

/-- The fee ranges are consistent, and jury trial and appeal fees start where an
appearance fee ends. -/
theorem fee_ranges_consistent (s : Service) : (feeRange s).1 ≤ (feeRange s).2 := by
  cases s <;> decide

theorem jury_floor_is_appearance_ceiling :
    (feeRange .juryTrial).1 = (feeRange .appearance).2 := by decide

/-- A higher fee ordered on day 6 is too late: the $50 minimum stands. -/
example : feeAllowed .appearance (some (6, dollars 100)) = dollars 50 ∧
    feeAllowed .appearance (some (5, dollars 100)) = dollars 100 := by
  decide

/-- Three appearances in one day, two in the morning and one in the afternoon: two fees. -/
theorem third_appearance_unpaid : feesPaidForDay [false, false, true] = 2 := by decide

/-- No day pays more than two fees. -/
theorem at_most_two_fees (hs : List Bool) : feesPaidForDay hs ≤ 2 := by
  simp only [feesPaidForDay]; split <;> split <;> omega

/-- A juror who attends 30 minutes is paid $6; eight hours on each of three days,
$18; one excused after 30 minutes, nothing. -/
example : juryPay true false [30] = dollars 6 ∧ juryPay true false [30, 30] = dollars 12 ∧
    juryPay true false [480, 480, 480] = dollars 18 ∧ juryPay true true [30] = 0 ∧
    juryPay true false [] = 0 := by decide

/-- § 16-51(c): one who cannot pay in full but keeps every installment may not be
jailed; one who misses an installment may. -/
example : mayJail false false true = false ∧ mayJail false true true = true := by decide

/-- One who can pay and simply does not may be jailed; one who fails to pay only
because he cannot pay in full may not. -/
example : mayJail true false false = true ∧ mayJail true false true = false := by decide

/-- An owner who does not dispute that he parked, where no violation is shown, is
not liable; where one is shown, the presumption supplies who parked. -/
example : liable true false false false = false ∧ liable true false true false = true ∧
    liable true true true false = false := by decide

/-- A not-guilty plea goes to the jury if the defendant elects it. -/
example : afterPlea .notGuilty true = .trialByJury := by decide

/-- Contest windows: day 30 is timely, day 31 is a default admission. -/
example : contestTimely 30 = true ∧ contestTimely 31 = false ∧
    defaultAdmission (some 31) = true ∧ defaultAdmission (some 30) = false := by decide

/-- The hearing and online windows and the default are the same 30 days: whoever
is too late to contest is in default. -/
theorem contest_and_default_meet (d : Nat) :
    contestTimely d = !defaultAdmission (some d) := by
  simp only [contestTimely, defaultAdmission]
  by_cases h : d ≤ windowDays <;> simp [h] <;> omega

/-- A person heard and found liable on day 30 must pay that day; on day 31 the
added fine is due. -/
theorem full_window_leaves_one_day :
    contestTimely 30 = true ∧ addedFineDue (some 30) 31 = false ∧
    addedFineDue none 31 = true ∧ addedFineDue (some 31) 31 = true := by decide

/-- Found liable on day 30 and appealing on day 50 without a bond: the appeal is
timely, enforcement is not stayed, and the added fine is due. -/
theorem appeal_does_not_stop_added_fine :
    appealTimely 30 50 = true ∧
    enforcementStayed true none (some 50) 0 (dollars 50) 0 = false ∧
    addedFineDue none 50 = true := by decide

/-- A bond posted on the day of filing stays enforcement; one posted a day later
does not, nor one that leaves out the late fee. -/
example :
    enforcementStayed true (some 50) (some 50) (dollars 75) (dollars 50) (dollars 25) = true ∧
    enforcementStayed true (some 51) (some 50) (dollars 75) (dollars 50) (dollars 25) = false ∧
    enforcementStayed true (some 50) (some 50) (dollars 50) (dollars 50) (dollars 25) = false := by
  decide

/-- A citation of Friday 6 November 2026: day 30 is a Sunday. Appearing on Monday
is late counted strictly and timely under the § 1-2 extension. -/
example : contestTimely 31 = false ∧ defaultAdmission (some 31) = true ∧
    contestTimelyExtended noHolidays (date 2026 11 6) (date 2026 12 7) = true ∧
    defaultAdmissionExtended noHolidays (date 2026 11 6) (some (date 2026 12 7)) = false ∧
    addedFineDueExtended noHolidays (date 2026 11 6) none (date 2026 12 7) = false ∧
    addedFineDueExtended noHolidays (date 2026 11 6) none (date 2026 12 8) = true ∧
    appealTimelyExtended noHolidays (date 2026 11 6) (date 2026 12 7) = true := by decide

/-- Order entered and filed on Friday 6 November 2026, appeal filed on Monday 7
December: late by the ordinance's strict count, timely by the state statute's. -/
theorem appeal_counts_differ :
    appealTimely 0 31 = false ∧
    appealTimelyStateStatute noHolidays (date 2026 11 6) (date 2026 12 7) = true ∧
    appealTimelyStateStatute noHolidays (date 2026 11 6) (date 2026 12 8) = false := by decide

/-- § 16-68 refers to "the added fine amount for delayed payment as provided in
section 16-66(g)"; (g) is court costs, and the added fine is (f). -/
theorem added_fine_reference_off_by_one :
    section16_66.lookup 'g' = some "court costs" ∧
    section16_66.lookup 'f' = some "fines; added fine" := by decide

/-- The appellate filing fee comes back only if the finding is overturned. -/
example : appealFeeRefund 25_00 true = 25_00 ∧ appealFeeRefund 25_00 false = 0 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def parkingWindowExtension : OpenQuestion where
  sections := [(.TN, "682.009"), (.TN, "682.011"), (.GV, "311.014")]
  question := "Houston Code §§ 16-64(c), 16-64.1, 16-66(e)-(f) and 16-67(a): when the \
    30th day is a Sunday or a holiday on which city offices are closed, does the \
    computation-of-time rule of § 1-2 carry the period to the next day?"
  assumed := "No; the days are counted strictly (`contestTimely`, `defaultAdmission`, \
    `addedFineDue`, `appealTimely`), and the other reading is modelled \
    (`contestTimelyExtended` and the definitions after it). For the appeal, \
    Transportation Code § 682.011(a) with Government Code § 311.014(b) counts from \
    the filing of the order and does carry the period (`appealTimelyStateStatute`)."

def jailForFailureToPay : OpenQuestion where
  sections := [(.CR, "45A.261")]
  question := "Houston Code § 16-51(c): may a defendant be jailed for failing to pay an \
    assessed fine without having refused to pay it, and does 'No person may be \
    imprisoned because he cannot pay the full amount' protect one who cannot pay \
    in full and refuses to pay?"
  assumed := "Yes to both: failure is enough, and inability to pay in full bars jail \
    except for missing a signed installment (`mayJail`)."

theorem parkingWindowExtension_settled : Settled parkingWindowExtension := sorry
theorem jailForFailureToPay_settled : Settled jailForFailureToPay := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch16MunicipalCourts
