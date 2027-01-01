import TxLaw.Rules.Core

/-!
# Government Code §§ 501.014 and 508.149: inmate money, and who may not be
released to mandatory supervision

Written from the official text as downloaded (current through the 89th
Legislature, 2025), with the version notes on § 508.149(a)(25).

**Modelled.**

* § 501.014(a)–(g), with (e-1): the trust account, a deceased inmate's money,
  escheat, forfeiture on escape, withdrawals ordered by courts and their six
  priorities, holds, and the order between court orders and the health care fee.
* § 501.063(a)(3), only as far as (g) turns on it: half of each deposit goes to
  an unpaid health care fee.
* § 508.149(a)–(d), with (a-1): the listed offenses, the parole panel's own
  bar, written reasons, and reconsideration.
* § 508.147(a), (a-1): the release that § 508.149 is the exception to.
* § 508.1411: the written statement that goes with a denial.

**Versions.** § 508.149(a) has grown by amendment, and the acts of 2007 to 2025
that added to its list apply only to offenses committed on or after their
effective dates. Each clause carries that date, and the list is read as of the day the holding
offense was committed (*Ex parte Thompson*). Holding offenses committed before
1 September 1999 get no answer (`eligibility` returns `none`): the earlier
texts are not modelled. The two subdivisions both numbered (25), added by two
acts of 2025, are both given effect (§ 311.025(b)).

**Not modelled.** There is no § 501.0141 in the corpus. § 501.015 (what a
released inmate is handed, including the trust money) and § 501.017 (the
department's claim for the cost of confinement). The amount of the health care
fee and its yearly cap (§ 501.063(a)(1)) and the rest of § 501.063. Withdrawals
under other statutes (Civ. Prac. & Rem. Code § 14.006). Garnishment. How
consecutive sentences combine (§ 508.150; *Ex parte Forward*): release on one
sentence, the holding offense's, is judged at a time. Street-time credit on revocation
(§ 508.283(c)), which borrows § 508.149(a) as of the day of revocation.
§ 508.148 (length of supervision). Whether Penal Code ch. 51 may be enforced is
a question of federal law this file does not reach. Whether a given conviction
is of a listed offense, or a predecessor of one, is a finding.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.InmateMoneyAndSupervision

/-! ## § 501.014(a): the account -/

/-- How money reaches the department. -/
inductive Receipt where
  /-- "that an inmate has on the inmate's person ... when the inmate arrives at
  a facility to be admitted". -/
  | onPersonAtAdmission
  /-- "or that is received with the inmate when the inmate arrives". -/
  | withInmateAtAdmission
  /-- "all money the inmate receives at the department during confinement". -/
  | duringConfinement
  /-- Any other money of the inmate's, such as a bank account outside. -/
  | elsewhere
  deriving DecidableEq, Repr

/-- (a): "The department shall take possession of" the money "and shall credit
the money to an account created for the inmate." -/
def s14a_mustCredit (r : Receipt) : Bool := r != .elsewhere

/-- (a): "The department may spend money from an inmate account on the written
order of the inmate in whose name the account is established or as required by
law or policy subject to restrictions on the expenditure established by law or
policy."

**A choice:** the closing "subject to restrictions" governs both grounds
(`CaseLaw.restrictionsReachWrittenOrders`). -/
def s14a_maySpend (writtenOrderOfInmate requiredByLawOrPolicy withinRestrictions : Bool) : Bool :=
  (writtenOrderOfInmate || requiredByLawOrPolicy) && withinRestrictions

/-- The account system a facility operated by or under contract with the
department runs. -/
inductive AccountSystem where
  | ownComplying
  | sharedComplying
  | noneComplying
  deriving DecidableEq, Repr

/-- (a): each facility "shall operate an account system that complies with this
section, but the department is not required to operate a separate account
system for or at each facility." -/
def s14a_facilityCompliant (s : AccountSystem) : Bool := s != .noneComplying

/-! ## § 501.014(b): an inmate who dies -/

/-- (b): "If an inmate with money in an account ... dies while confined in a
facility operated by or under contract with the department, the department
shall attempt to give notice of the account to a beneficiary or known
relative". -/
def s14b_mustAttemptNotice (hasMoney diedWhileConfinedThere : Bool) : Bool :=
  hasMoney && diedWhileConfinedThere

structure Claim where
  /-- "a notarized claim". -/
  notarized : Bool
  /-- "by a person entitled to the notice". -/
  byPersonEntitledToNotice : Bool
  /-- The money the claim asks for. -/
  sought : Cents
  deriving DecidableEq, Repr

/-- (b): "$2,500". -/
def s14b_limit : Cents := 2_500_00

/-- (b): "A claim for money in excess of $2,500 must be made under Chapter 205,
Estates Code, or another law, as applicable." -/
def s14b_mustUseOtherLaw (c : Claim) : Bool := s14b_limit < c.sought

/-- (b): the department "may pay any amount not exceeding $2,500 of the deceased
inmate's money held by the department to the claimant." `held` is the money
still held.

**A choice:** a "claim for money in excess of $2,500" is one that asks for more
than $2,500, whatever the account holds
(`CaseLaw.excessMeasuredByClaim`). The $2,500 is counted for each claim,
as "to the claimant" suggests, not once for the inmate
(`CaseLaw.limitPerClaimant`). -/
def s14b_mayPay (c : Claim) (pay held : Cents) : Bool :=
  c.notarized && c.byPersonEntitledToNotice && !s14b_mustUseOtherLaw c &&
    pay ≤ s14b_limit && pay ≤ c.sought && pay ≤ held

/-- (b): "The department is not liable for making a payment or failing to make a
payment under this subsection." -/
def s14b_departmentLiable (_paid : Bool) : Bool := false

/-! ## § 501.014(c): unclaimed money -/

/-- A day on which a period may not end: § 311.014(b). -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- The last day of the "two years" after a day: 24 months (§ 311.005(12)),
ending on the same numerical day (§ 311.014(c)). Used for § 501.014(c) and
§ 508.149(d).

**A choice:** § 311.014(b) extends a period ending on a weekend or legal holiday
to the next day that is neither
(`CaseLaw.unclaimedPeriodRollsOver`, `CaseLaw.reconsiderationPeriodRollsOver`). -/
def twoYearsAfter (holiday : Holidays) (from_ : Day) : Day :=
  (plusYears from_ 2).rollPast (closed holiday)

structure Unclaimed where
  /-- A beneficiary or relative is known. -/
  beneficiaryKnown : Bool
  /-- The day the department "gives or attempts to give notice", if it has. -/
  noticeGivenOrAttempted : Option Day := none
  /-- The day of the inmate's death. -/
  died : Day
  /-- The money has been claimed. -/
  claimed : Bool := false

/-- (c): the two years run from notice or attempted notice, "or ... after the
date of the death of an inmate whose beneficiary or relative is unknown". -/
def s14c_runsFrom (u : Unclaimed) : Option Day :=
  if u.beneficiaryKnown then u.noticeGivenOrAttempted else some u.died

/-- (c): "If money is unclaimed two years after ... the executive director, or
the executive director's designee, shall make an affidavit ... and send the
affidavit and money to the comptroller."

**A choice:** money is not "unclaimed two years after" until the two years have
run, last day included, so the duty first arises on the day after it
(`CaseLaw.dutyOnLastDay`). -/
def s14c_mustSend (holiday : Holidays) (u : Unclaimed) (today : Day) : Bool :=
  !u.claimed && (match s14c_runsFrom u with
    | some d => decide (twoYearsAfter holiday d < today)
    | none => false)

/-! ## § 501.014(d): escape and escheat -/

/-- (d): "An inmate who escapes or attempts to escape from the custody of the
department forfeits to the department all of the money held by the department in
the inmate's account at the time of the escape or attempted escape." The amount
forfeited, given the balance at that time. -/
def s14d_forfeited (escapes attemptsToEscape : Bool) (balanceThen : Cents) : Cents :=
  if escapes || attemptsToEscape then balanceThen else 0

/-- (d): "Money forfeited to the comptroller under Subsection (c) escheats to
the state." -/
def s14d_escheats (sentUnderC : Bool) : Bool := sentUnderC

/-! ## § 501.014(e), (e-1): withdrawals a court orders -/

/-- The six classes of (e)(1)–(6). -/
inductive OrderKind where
  /-- (1) "child support". -/
  | childSupport
  /-- (2) "restitution". -/
  | restitution
  /-- (3) "reimbursement of the Health and Human Services Commission for
  financial assistance provided for the child's health needs". -/
  | healthReimbursement
  /-- (4) "court fees and costs". -/
  | courtFeesAndCosts
  /-- (5) "fines". -/
  | fines
  /-- (6) "any other court order, judgment, or writ". -/
  | otherOrder
  deriving DecidableEq, Repr

/-- (e)(1)–(6): the "schedule of priorities"; 1 is paid first. -/
def s14e_priority : OrderKind → Nat
  | .childSupport => 1
  | .restitution => 2
  | .healthReimbursement => 3
  | .courtFeesAndCosts => 4
  | .fines => 5
  | .otherOrder => 6

/-- One order as it reaches the department. -/
structure Notice where
  kind : OrderKind
  /-- "On notification by a court". -/
  notifiedByCourt : Bool := true
  /-- "receipt of a valid court order requiring an inmate to pay child support",
  from the court "or another person". -/
  validCourtOrderReceived : Bool := false
  /-- What the inmate "is ordered to pay" and has not yet paid. -/
  due : Cents
  /-- (e-1): the amount of restitution the notification states. -/
  amountStated : Option Cents := none
  /-- (e-1): the restitution "owed on the date of notification". -/
  owedAtNotification : Cents := 0
  deriving DecidableEq, Repr

/-- (e-1): "Notification from a court under Subsection (e) of an order for
restitution must specify the amount of restitution owed on the date of
notification." -/
def s14e1_complies (n : Notice) : Bool :=
  n.kind != .restitution || n.amountStated == some n.owedAtNotification

/-- (e): "On notification by a court, the department shall withdraw ... any
amount the inmate is ordered to pay", and "On receipt of a valid court order
requiring an inmate to pay child support, the department shall withdraw the
appropriate amount ... regardless of whether the court order is provided by the
court or another person."

**A choice:** a restitution notification that does not comply with (e-1) does
not raise the duty (`CaseLaw.notificationWithoutAmount`). -/
def s14e_mustWithdraw (n : Notice) : Bool :=
  (n.notifiedByCourt && s14e1_complies n) ||
    (n.kind == .childSupport && n.validCourtOrderReceived)

inductive Payee where
  | court
  | partySpecifiedInOrder
  | someoneElse
  deriving DecidableEq, Repr

/-- (e): "to either the court or the party specified in the court order." -/
def s14e_mayPayTo (p : Payee) : Bool := p != .someoneElse

/-- (e): "The department is not liable for withdrawing or failing to withdraw
money or making payments or failing to make payments under this subsection." -/
def s14e_departmentLiable (_withdrew _paid : Bool) : Bool := false

/-- The orders in priority order, keeping the order received within a class.

**A choice:** the schedule does not say how two orders of one class share a
balance too small for both; the one received first is paid first
(`CaseLaw.twoOrdersOfOneClass`). -/
def byPriority (ns : List Notice) : List Notice :=
  (List.range 6).flatMap fun p => ns.filter fun n => s14e_priority n.kind == p + 1

/-- Each order "as payment in full" in turn, while money lasts. -/
def payOut (balance : Cents) : List Notice → List (OrderKind × Cents)
  | [] => []
  | n :: ns => (n.kind, min n.due balance) :: payOut (balance - min n.due balance) ns

/-- (e): what the department withdraws from a balance for each order it has a
duty to pay. -/
def s14e_withdrawals (balance : Cents) (ns : List Notice) : List (OrderKind × Cents) :=
  payOut balance (byPriority (ns.filter s14e_mustWithdraw))

/-- The sum of the amounts withdrawn. -/
def total (paid : List (OrderKind × Cents)) : Cents := (paid.map Prod.snd).sum

/-- Due process for an (e) withdrawal, as *Harrell v. State* holds
(`CaseLaw.noticeBeforeWithdrawal_ruling`): notice and a chance to be heard,
"but neither need occur before the funds are withdrawn". The statute's words
say nothing of either. -/
def s14e_dueProcessMet (noticeGiven opportunityToBeHeard _beforeWithdrawal : Bool) : Bool :=
  noticeGiven && opportunityToBeHeard

/-! ## § 501.014(f): holds -/

/-- The eight grounds of (f)(1)–(8), with the facts each asks about. -/
inductive HoldGround where
  /-- (1) "to restore amounts withdrawn by the inmate against uncollected
  money". -/
  | withdrawnAgainstUncollected
  /-- (2) "to correct accounting errors". -/
  | accountingError
  /-- (3) "to make restitution for wrongful withdrawals made by an inmate from
  the account of another inmate". -/
  | wrongfulWithdrawalFromAnother
  /-- (4) "to cover deposits until cleared". -/
  | depositNotCleared
  /-- (5) "as directed by court order in accordance with Subsection (e)". -/
  | courtOrder (inAccordanceWithE : Bool)
  /-- (6) "as part of an investigation by the department of inmate conduct
  involving the use of the account or an investigation in which activity or
  money in the inmate's account is evidence". -/
  | investigation (departmentIntoConductUsingAccount accountIsEvidence : Bool)
  /-- (7) "to transfer money deposited in violation of law or department
  policy". -/
  | improperDeposit (violatesLaw violatesPolicy : Bool)
  /-- (8) "to recover money the inmate owes the department for indigent
  supplies, medical copayments, destruction of state property, or other
  indebtedness". -/
  | debt (owedToDepartment : Bool)
  /-- A reason (f) does not give. -/
  | otherReason
  deriving DecidableEq, Repr

/-- (f): "The department may place a hold on money in or withdraw money from an
inmate account" for these. -/
def s14f_mayHoldOrWithdraw : HoldGround → Bool
  | .withdrawnAgainstUncollected => true
  | .accountingError => true
  | .wrongfulWithdrawalFromAnother => true
  | .depositNotCleared => true
  | .courtOrder ok => ok
  | .investigation conduct evidence => conduct || evidence
  | .improperDeposit law policy => law || policy
  | .debt toDepartment => toDepartment
  | .otherReason => false

/-! ## § 501.014(g) and § 501.063(a)(3): court orders before the health fee -/

/-- What one deposit becomes. -/
structure Applied where
  orders : List (OrderKind × Cents)
  healthFee : Cents
  left : Cents
  deriving DecidableEq, Repr

/-- (g): withdrawals under (e) are made "before the department applies a deposit
to that account toward any unpaid balance owed to the department by the inmate
under Section 501.063." § 501.063(a)(3): "50 percent of each deposit to the
fund shall be applied toward the balance owed until the total amount owed is
paid." `deposit` goes into an empty account.

**A choice:** the 50 percent is measured on the whole deposit, not on what the
court orders leave, and taken from what they leave; an odd cent is not taken
(`CaseLaw.halfOfWholeDeposit`). -/
def s14g_apply (deposit : Cents) (ns : List Notice) (feeOwed : Cents) : Applied :=
  let paid := s14e_withdrawals deposit ns
  let rest := deposit - total paid
  let fee := min (min (deposit / 2) rest) feeOwed
  ⟨paid, fee, rest - fee⟩

/-! ## § 508.149(a): the listed offenses -/

/-- The statute of an offense, as far as § 508.149 names it. -/
inductive Statute where
  | pc1501 | pc1503 | pc1902 | pc1903 | pc2004 | pc20A02 | pc20A03 | pc2102 | pc2103
  | pc2111 | pc2201 | pc22011 | pc2202 | pc22021 | pc2204 | pc2802 | pc2902 | pc2903
  | pc3002 | pc4305 | pc4325 | pc5103 | pc5104 | pc7102 | pc71023 | hs4811123
  /-- Any other offense. -/
  | other
  deriving DecidableEq, Repr

/-- The punishment subsections of Health and Safety Code § 481.1123. -/
inductive Punishment1123 where
  | b | c | d | e | f
  deriving DecidableEq, Repr

/-- What the list asks about one conviction. -/
structure Conviction where
  statute : Statute
  /-- The degree of the offense. **A choice:** an enhancement of the punishment
  range (Penal Code § 12.42) does not change it
  (`CaseLaw.enhancedPunishmentKeepsDegree`). -/
  grade : Grade
  /-- (1): "the judgment contains an affirmative finding under Article
  42A.054(c) or (d)" (a deadly weapon, or a firearm); before 2017, under the
  former art. 42.12, § 3g(a)(2). -/
  deadlyWeaponFinding : Bool := false
  /-- (14): "the punishment is increased under Section 481.134". -/
  increasedUnder481134 : Bool := false
  /-- (14): "or 481.140". -/
  increasedUnder481140 : Bool := false
  /-- (22): the subsection of § 481.1123 the offense is punished under. -/
  punished1123 : Option Punishment1123 := none
  /-- (24): the number of the paragraph of § 22.01(b) it is punished under. -/
  punished2201b : Option Nat := none
  /-- (25), attempt: "punished under Subsection (e)" of § 15.01. -/
  punishedUnder1501e : Bool := false
  deriving DecidableEq, Repr

/-- The subdivisions of § 508.149(a). -/
inductive Clause where
  | a1 | a2 | a3 | a4 | a5 | a6 | a7 | a8 | a9 | a10 | a11 | a12 | a13 | a14 | a15
  | a16 | a17 | a18 | a19 | a20 | a21 | a22 | a23 | a24
  /-- (25) as added by Acts 2025, ch. 557 (H.B. 1422). -/
  | a25ContinuousAbuse
  /-- (25) as added by Acts 2025, ch. 570 (H.B. 1871). -/
  | a25Attempt
  deriving DecidableEq, Repr

def allClauses : List Clause :=
  [.a1, .a2, .a3, .a4, .a5, .a6, .a7, .a8, .a9, .a10, .a11, .a12, .a13, .a14, .a15,
   .a16, .a17, .a18, .a19, .a20, .a21, .a22, .a23, .a24, .a25ContinuousAbuse, .a25Attempt]

/-- The earliest text modelled: Acts 1999, ch. 62, in force 1 September 1999. -/
def floor : Day := date 1999 9 1

/-- The holding offense must be committed on or after this day for the clause to
apply: the effective date of the act that added it. -/
def s149a_addedOn : Clause → Day
  | .a15 | .a16 => date 2007 9 1        -- H.B. 8, 80th Leg.
  | .a17 => date 2009 9 1               -- S.B. 1832, 81st Leg.
  | .a18 | .a19 | .a20 => date 2011 9 1 -- S.B. 24 and H.B. 3000, 82nd Leg.
  | .a21 => date 2013 9 1               -- S.B. 549, 83rd Leg.
  | .a22 => date 2021 9 1               -- S.B. 768, 87th Leg.
  | .a23 | .a24 => date 2023 9 1        -- H.B. 1577, 88th Leg.
  | .a25ContinuousAbuse | .a25Attempt => date 2025 9 1
  | _ => floor

/-- Whether conviction `c` is what clause `cl` describes, in the text for a
holding offense committed on `on_`. The words of (5), (6) and (14) changed:
before 1 September 2007, (5) read "a second degree felony or a third degree
felony under Section 21.11" and (6) "a second degree felony under Section
22.011"; (14) gained § 481.140 on 14 June 2001. -/
def s149a_describes (on_ : Day) (cl : Clause) (c : Conviction) : Bool :=
  match cl with
  -- (1) "an offense for which the judgment contains an affirmative finding under Article 42A.054(c) or (d)"
  | .a1 => c.deadlyWeaponFinding
  -- (2) "a first degree felony or a second degree felony under Section 19.02"
  | .a2 => c.statute == .pc1902 && (c.grade == .first || c.grade == .second)
  -- (3) "a capital felony under Section 19.03"
  | .a3 => c.statute == .pc1903 && c.grade == .capital
  -- (4) "a first degree felony or a second degree felony under Section 20.04"
  | .a4 => c.statute == .pc2004 && (c.grade == .first || c.grade == .second)
  -- (5) "an offense under Section 21.11"
  | .a5 => c.statute == .pc2111 &&
      (decide (date 2007 9 1 ≤ on_) || c.grade == .second || c.grade == .third)
  -- (6) "a felony under Section 22.011"
  | .a6 => c.statute == .pc22011 &&
      (if date 2007 9 1 ≤ on_ then c.grade.isFelony else c.grade == .second)
  -- (7) "a first degree felony or a second degree felony under Section 22.02"
  | .a7 => c.statute == .pc2202 && (c.grade == .first || c.grade == .second)
  -- (8) "a first degree felony under Section 22.021"
  | .a8 => c.statute == .pc22021 && c.grade == .first
  -- (9) "a first degree felony under Section 22.04"
  | .a9 => c.statute == .pc2204 && c.grade == .first
  -- (10) "a first degree felony under Section 28.02"
  | .a10 => c.statute == .pc2802 && c.grade == .first
  -- (11) "a second degree felony under Section 29.02"
  | .a11 => c.statute == .pc2902 && c.grade == .second
  -- (12) "a first degree felony under Section 29.03"
  | .a12 => c.statute == .pc2903 && c.grade == .first
  -- (13) "a first degree felony under Section 30.02"
  | .a13 => c.statute == .pc3002 && c.grade == .first
  -- (14) "a felony for which the punishment is increased under Section 481.134 or 481.140"
  | .a14 => c.grade.isFelony &&
      (c.increasedUnder481134 || (decide (date 2001 6 14 ≤ on_) && c.increasedUnder481140))
  -- (15) "an offense under Section 43.25"
  | .a15 => c.statute == .pc4325
  -- (16) "an offense under Section 21.02"
  | .a16 => c.statute == .pc2102
  -- (17) "a first degree felony under Section 15.03"
  | .a17 => c.statute == .pc1503 && c.grade == .first
  -- (18) "an offense under Section 43.05"
  | .a18 => c.statute == .pc4305
  -- (19) "an offense under Section 20A.02"
  | .a19 => c.statute == .pc20A02
  -- (20) "an offense under Section 20A.03"
  | .a20 => c.statute == .pc20A03
  -- (21) "a first degree felony under Section 71.02 or 71.023"
  | .a21 => (c.statute == .pc7102 || c.statute == .pc71023) && c.grade == .first
  -- (22) "an offense under Section 481.1123 ... punished under Subsection (d), (e), or (f)"
  | .a22 => c.statute == .hs4811123 &&
      (c.punished1123 == some .d || c.punished1123 == some .e || c.punished1123 == some .f)
  -- (23) "a second degree felony under Section 22.01"
  | .a23 => c.statute == .pc2201 && c.grade == .second
  -- (24) "an offense under Section 22.01 ... punished under Subsection (b)(2), (7), or (8)"
  | .a24 => c.statute == .pc2201 &&
      (c.punished2201b == some 2 || c.punished2201b == some 7 || c.punished2201b == some 8)
  -- (25) "an offense under Section 21.03"
  | .a25ContinuousAbuse => c.statute == .pc2103
  -- (25) "an offense under Section 15.01 ... punished under Subsection (e)"
  | .a25Attempt => c.statute == .pc1501 && c.punishedUnder1501e

/-- (a): the conviction is on the list that governs a holding offense committed
on `on_`. -/
def s149a_listed (on_ : Day) (c : Conviction) : Bool :=
  allClauses.any fun cl => decide (s149a_addedOn cl ≤ on_) && s149a_describes on_ cl c

/-- An earlier conviction. -/
structure Prior where
  /-- The conviction classified by its "essential characteristics (the criminal
  conduct, mental state, and accompanying circumstances)" under the law in force
  when the holding offense was committed, not by its old title
  (`CaseLaw.priorJudgedByConduct_ruling`). -/
  conduct : Conviction
  /-- The day of the earlier conviction. -/
  convictedOn : Day
  deriving DecidableEq, Repr

structure Inmate where
  /-- The offense of the sentence being served. -/
  holding : Conviction
  /-- The day the holding offense was committed. -/
  committedOn : Day
  /-- The day of the "holding conviction", the one for the sentence being
  served. -/
  holdingConvictedOn : Day
  priors : List Prior := []
  /-- The offenses of other sentences being served at the same time. -/
  alsoServing : List Conviction := []

/-- (a): "previously convicted of". *Ex parte Keller* states the test both as a
conviction "before committing the holding offense" and as one "obtained before
the holding conviction". A conviction after the holding conviction is not
previous (`CaseLaw.laterConvictionNotPrevious_ruling`).

**A choice:** for a conviction entered from the day the holding offense was
committed up to the holding conviction, where the two statements part, the
first is followed: it is not previous
(`CaseLaw.convictionBeforeHoldingConviction`). -/
def s149a_previous (i : Inmate) (p : Prior) : Bool := decide (p.convictedOn < i.committedOn)

/-- The other statement: a conviction "obtained before the holding
conviction". -/
def s149a_previous_beforeHoldingConviction (i : Inmate) (p : Prior) : Bool :=
  decide (p.convictedOn < i.holdingConvictedOn)

/-- (a): "An inmate may not be released to mandatory supervision if the inmate
is serving a sentence for or has been previously convicted of" a listed
offense.

**A choice:** a listed offense under any sentence being served bars, not only
the holding offense's, and it is measured by the list that governs the holding
offense (`CaseLaw.otherSentenceBeingServed`). -/
def s149a_bars (i : Inmate) : Bool :=
  (i.holding :: i.alsoServing).any (s149a_listed i.committedOn) ||
    i.priors.any fun p => s149a_previous i p && s149a_listed i.committedOn p.conduct

/-- (a-1): "An inmate serving a sentence for an offense under Section 51.03 or
51.04, Penal Code, may not be released to mandatory supervision." Only the
sentence being served counts; a previous conviction is not mentioned. -/
def s149a1_bars (i : Inmate) : Bool :=
  (i.holding :: i.alsoServing).any fun c => c.statute == .pc5103 || c.statute == .pc5104

/-- Eligible under (a) and (a-1); `none` where the governing text is older than
this file. -/
def eligibility (i : Inmate) : Option Bool :=
  if i.committedOn < floor then none else some (!s149a_bars i && !s149a1_bars i)

/-! ## § 508.149(b)–(d): the parole panel -/

structure PanelFindings where
  /-- (b)(1): "the inmate's accrued good conduct time is not an accurate
  reflection of the inmate's potential for rehabilitation". -/
  goodTimeNotAccurate : Bool
  /-- (b)(2): "the inmate's release would endanger the public". -/
  releaseEndangersPublic : Bool
  deriving DecidableEq, Repr

/-- (b): the panel's own bar needs (1) "and" (2). -/
def s149b_bars (f : PanelFindings) : Bool := f.goodTimeNotAccurate && f.releaseEndangersPublic

/-- (c): a panel that determines under (b) "shall specify in writing the reasons
for the determination." The text states no consequence of omitting them. -/
def s149c_complies (f : PanelFindings) (reasonsInWriting : Bool) : Bool :=
  !s149b_bars f || reasonsInWriting

/-- What a court may be asked to review. -/
inductive ReviewOf where
  /-- The determination itself. -/
  | determination
  /-- The procedures used to reach it. -/
  | procedures
  deriving DecidableEq, Repr

/-- (d): "A determination under Subsection (b) is not subject to administrative
or judicial review". *Ex parte Geiken* holds that this leaves a due process
challenge to the procedures (`CaseLaw.proceduresReviewable_ruling`). -/
def s149d_judicialReview : ReviewOf → Bool
  | .determination => false
  | .procedures => true

/-- (d): nor is the determination subject to "administrative" review. -/
def s149d_administrativeReview : Bool := false

/-- (d): the reconsiderations that fall "during the two years after the date of
the determination": after that date, through the end of the two years. -/
def s149d_within (holiday : Holidays) (determined : Day) (dates : List Day) : List Day :=
  dates.filter fun r => decide (determined < r) && decide (r ≤ twoYearsAfter holiday determined)

/-- (d): the same panel "shall reconsider the inmate ... at least twice during
the two years". `dates` are the days that panel reconsidered. -/
def s149d_complied (holiday : Holidays) (determined : Day) (dates : List Day) : Bool :=
  2 ≤ (s149d_within holiday determined dates).length

/-! ## § 508.147: the release itself -/

structure Time where
  /-- The inmate is on parole. -/
  onParole : Bool := false
  /-- "actual calendar time the inmate has served", in days. -/
  servedDays : Nat
  /-- "accrued good conduct time", in days. -/
  goodDays : Nat
  /-- "the term to which the inmate was sentenced", in days. -/
  termDays : Nat
  /-- (a-1): "punishable under Section 49.09(b-2)(2), Penal Code". Two
  subsections carry that number; see `PE.DwiGrading`. -/
  punishableUnder4909b22 : Bool := false
  /-- (a-1)(1): completed calendar years actually served. -/
  yearsServed : Nat := 0

/-- (a): "actual calendar time ... plus any accrued good conduct time equals the
term". -/
def s147a_reached (t : Time) : Bool := t.termDays ≤ t.servedDays + t.goodDays

/-- (a-1): such an inmate may not be released unless "actual calendar time
served, without consideration of good conduct time, equals at least 10 years".
Added by Acts 2025, ch. 939, for offenses committed on or after
1 September 2025. -/
def s147a1_bars (committedOn : Day) (t : Time) : Bool :=
  decide (date 2025 9 1 ≤ committedOn) && t.punishableUnder4909b22 && t.yearsServed < 10

/-- § 508.147(a): "Except as provided by Subsection (a-1) and Section 508.149, a
parole panel shall order the release of an inmate who is not on parole to
mandatory supervision" once the time is reached. `none` where the governing
list is older than this file. -/
def mustOrderRelease (i : Inmate) (t : Time) (panel : PanelFindings) : Option Bool :=
  (eligibility i).map fun ok =>
    ok && !s149b_bars panel && !s147a1_bars i.committedOn t && !t.onParole && s147a_reached t

/-! ## § 508.1411: the written statement -/

structure Statement where
  /-- (a)(1): "in clear and understandable language". -/
  clear : Bool
  /-- (a)(1)(A): explains "the decision". -/
  explainsDecision : Bool
  /-- (a)(1)(B): and the reasons, as far as they "relate specifically to the
  inmate". -/
  explainsReasons : Bool
  /-- (a)(2). -/
  copyToInmate : Bool
  /-- (a)(3). -/
  copyInFile : Bool
  /-- (c): the board keeps a copy "in a central location". -/
  copyCentral : Bool
  deriving DecidableEq, Repr

/-- § 508.1411(a), (c): what a decision "denying the release of an inmate on
mandatory supervision" requires. -/
def s1411_complies (s : Statement) : Bool :=
  s.clear && s.explainsDecision && s.explainsReasons && s.copyToInmate && s.copyInFile &&
    s.copyCentral

/-- § 508.1411(b): the panel "may withhold information" that is (1) confidential
under ch. 552 or (2) that it "considers to possibly jeopardize the health or
safety of any individual". -/
def s1411b_mayWithhold (confidentialUnder552 panelConsidersMayJeopardize : Bool) : Bool :=
  confidentialUnder552 || panelConsidersMayJeopardize

/-! ## Citations, examples, and what follows -/

def cites : List (Code × String) :=
  [(.GV, "501.014"), (.GV, "501.063"), (.GV, "508.147"), (.GV, "508.149"),
   (.GV, "508.1411"), (.GV, "311.005"), (.GV, "311.014"), (.GV, "311.025"), (.CR, "42A.054"),
   (.PE, "15.01"), (.PE, "15.03"), (.PE, "19.02"), (.PE, "19.03"), (.PE, "20.04"),
   (.PE, "20A.02"), (.PE, "20A.03"), (.PE, "21.02"), (.PE, "21.03"), (.PE, "21.11"),
   (.PE, "22.01"), (.PE, "22.011"), (.PE, "22.02"), (.PE, "22.021"), (.PE, "22.04"),
   (.PE, "28.02"), (.PE, "29.02"), (.PE, "29.03"), (.PE, "30.02"), (.PE, "43.05"),
   (.PE, "43.25"), (.PE, "51.03"), (.PE, "51.04"), (.PE, "71.02"), (.PE, "71.023"),
   (.PE, "12.42"), (.PE, "49.09"), (.HS, "481.1123"), (.HS, "481.134"), (.HS, "481.140")]

#guard citesExist cites

/-! ### The account -/

#guard s14a_mustCredit .onPersonAtAdmission && s14a_mustCredit .withInmateAtAdmission &&
  s14a_mustCredit .duringConfinement && !s14a_mustCredit .elsewhere
#guard s14a_maySpend true false true && s14a_maySpend false true true &&
  !s14a_maySpend false false true && !s14a_maySpend true false false
#guard s14a_facilityCompliant .sharedComplying && !s14a_facilityCompliant .noneComplying
#guard s14b_mustAttemptNotice true true && !s14b_mustAttemptNotice true false &&
  !s14b_mustAttemptNotice false true

/-- A notarized claim for exactly $2,500 may be paid; one cent more goes to
other law. -/
example : s14b_mayPay ⟨true, true, 2_500_00⟩ 2_500_00 3_000_00 = true ∧
    s14b_mayPay ⟨true, true, 2_500_01⟩ 2_500_00 3_000_00 = false ∧
    s14b_mustUseOtherLaw ⟨true, true, 2_500_01⟩ = true ∧
    s14b_mayPay ⟨false, true, 100_00⟩ 100_00 100_00 = false := by decide

#guard !s14b_departmentLiable true && !s14b_departmentLiable false

/-- **Two claimants can together take more than $2,500** under the reading
taken. -/
theorem two_claims_exceed_limit :
    ∃ (c₁ c₂ : Claim) (p₁ p₂ held : Cents), s14b_mayPay c₁ p₁ held = true ∧
      s14b_mayPay c₂ p₂ (held - p₁) = true ∧ s14b_limit < p₁ + p₂ :=
  ⟨⟨true, true, 2_000_00⟩, ⟨true, true, 2_000_00⟩, 2_000_00, 2_000_00, 4_000_00, by decide⟩

-- Notice on Friday 15 March 2024; two years end on Sunday 15 March 2026, so Monday the 16th.
#guard twoYearsAfter noHolidays (date 2024 3 15) == date 2026 3 16
-- The money may still be claimed on the last day; the duty arises the day after.
#guard !s14c_mustSend noHolidays ⟨true, some (date 2024 3 15), date 2024 1 1, false⟩ (date 2026 3 16)
#guard s14c_mustSend noHolidays ⟨true, some (date 2024 3 15), date 2024 1 1, false⟩ (date 2026 3 17)
#guard !s14c_mustSend noHolidays ⟨false, none, date 2024 1 2, false⟩ (date 2026 1 2)
#guard s14c_mustSend noHolidays ⟨false, none, date 2024 1 2, false⟩ (date 2026 1 3)
#guard !s14c_mustSend noHolidays ⟨false, none, date 2024 1 2, true⟩ (date 2030 1 2)

/-- **Nothing goes to the comptroller on or before the last day of the two
years.** -/
theorem not_sent_within_two_years (holiday : Holidays) (u : Unclaimed) (d today : Day)
    (hd : s14c_runsFrom u = some d) (h : today ≤ twoYearsAfter holiday d) :
    s14c_mustSend holiday u today = false := by
  have : ¬ twoYearsAfter holiday d < today := Nat.not_lt.mpr h
  simp [s14c_mustSend, hd, this]

/-- **A known relative and no attempt at notice: the two years never start.** -/
theorem no_notice_no_escheat (holiday : Holidays) (died today : Day) (claimed : Bool) :
    s14c_mustSend holiday ⟨true, none, died, claimed⟩ today = false := by
  simp [s14c_mustSend, s14c_runsFrom]

#guard s14d_forfeited false true 75_00 == 75_00 && s14d_forfeited true false 75_00 == 75_00 &&
  s14d_forfeited false false 75_00 == 0
#guard s14d_escheats true && !s14d_escheats false

/-! ### Withdrawals -/

def support : Notice := { kind := .childSupport, due := 60_00 }
def costs : Notice := { kind := .courtFeesAndCosts, due := 300_00 }
def restitutionOrder : Notice :=
  { kind := .restitution, due := 80_00, amountStated := some 500_00, owedAtNotification := 500_00 }
def unstatedRestitution : Notice :=
  { kind := .restitution, due := 80_00, owedAtNotification := 500_00 }

#guard [OrderKind.childSupport, .restitution, .healthReimbursement, .courtFeesAndCosts,
  .fines, .otherOrder].map s14e_priority == [1, 2, 3, 4, 5, 6]
#guard s14e1_complies restitutionOrder && !s14e1_complies unstatedRestitution && s14e1_complies costs
#guard s14e_mustWithdraw costs && !s14e_mustWithdraw unstatedRestitution
-- Child support on a valid order handed in by someone other than the court.
#guard s14e_mustWithdraw { support with notifiedByCourt := false, validCourtOrderReceived := true }
-- No other kind of order raises the duty that way.
#guard !s14e_mustWithdraw { costs with notifiedByCourt := false, validCourtOrderReceived := true }
#guard s14e_mayPayTo .court && s14e_mayPayTo .partySpecifiedInOrder && !s14e_mayPayTo .someoneElse
#guard !s14e_departmentLiable true false && !s14e_departmentLiable false false

-- $100 against three orders: support first, then restitution, nothing for costs.
#guard s14e_withdrawals 100_00 [costs, restitutionOrder, support] ==
  [(.childSupport, 60_00), (.restitution, 40_00), (.courtFeesAndCosts, 0)]

theorem payOut_total (ns : List Notice) (balance : Cents) :
    total (payOut balance ns) = min balance (ns.map (·.due)).sum := by
  induction ns generalizing balance with
  | nil => simp [payOut, total]
  | cons n ns ih =>
    have h := ih (balance - min n.due balance)
    simp only [total] at h
    simp only [payOut, total, List.map_cons, List.sum_cons, h]
    have key : ∀ a b s : Nat, min a b + min (b - min a b) s = min b (a + s) := by
      intro a b s; omega
    exact key _ _ _

/-- **Never more than is there, and nothing held back while an order is
unpaid.** -/
theorem withdraws_all_it_can (balance : Cents) (ns : List Notice) :
    total (s14e_withdrawals balance ns) =
      min balance ((byPriority (ns.filter s14e_mustWithdraw)).map (·.due)).sum :=
  payOut_total _ _

theorem payOut_empty (ns : List Notice) : ∀ x ∈ payOut 0 ns, x.2 = 0 := by
  induction ns with
  | nil => simp [payOut]
  | cons n ns ih => simpa [payOut] using ih

/-- **"Payment in full" in turn**: while the first order in line takes the whole
balance, every later one gets nothing. -/
theorem later_orders_wait (balance : Cents) (n : Notice) (ns : List Notice) (h : balance ≤ n.due) :
    ∀ x ∈ payOut (balance - min n.due balance) ns, x.2 = 0 := by
  have key : ∀ a b : Nat, b ≤ a → b - min a b = 0 := by intro a b; omega
  have : balance - min n.due balance = 0 := key _ _ h
  rw [this]; exact payOut_empty ns

#guard s14e_dueProcessMet true true false && !s14e_dueProcessMet true false true

#guard s14f_mayHoldOrWithdraw .accountingError && s14f_mayHoldOrWithdraw (.courtOrder true) &&
  s14f_mayHoldOrWithdraw (.investigation false true) &&
  s14f_mayHoldOrWithdraw (.improperDeposit false true) && s14f_mayHoldOrWithdraw (.debt true)
#guard s14f_mayHoldOrWithdraw .withdrawnAgainstUncollected &&
  s14f_mayHoldOrWithdraw .wrongfulWithdrawalFromAnother && s14f_mayHoldOrWithdraw .depositNotCleared
#guard !s14f_mayHoldOrWithdraw (.courtOrder false) && !s14f_mayHoldOrWithdraw (.debt false) &&
  !s14f_mayHoldOrWithdraw (.investigation false false) && !s14f_mayHoldOrWithdraw .otherReason

-- A $100 deposit, $60 of support and a $70 fee balance: support first, and the
-- fee gets the $40 left rather than half of the deposit.
#guard s14g_apply 100_00 [support] 70_00 == ⟨[(.childSupport, 60_00)], 40_00, 0⟩
-- With no order the fee takes half.
#guard s14g_apply 100_00 [] 70_00 == ⟨[], 50_00, 50_00⟩

/-- **A large enough court order leaves the health fee nothing.** -/
theorem orders_before_fee (deposit feeOwed : Cents) (ns : List Notice)
    (h : total (s14e_withdrawals deposit ns) = deposit) :
    (s14g_apply deposit ns feeOwed).healthFee = 0 := by
  simp [s14g_apply, h]

/-! ### Mandatory supervision -/

def robbery : Conviction := { statute := .pc2902, grade := .second }
def theftBurglary : Conviction := { statute := .pc3002, grade := .second }

#guard s149a_listed (date 2020 1 1) robbery && !s149a_listed (date 2020 1 1) theftBurglary
#guard s149a_listed (date 2020 1 1) { theftBurglary with deadlyWeaponFinding := true }
-- One example for each clause, on a date when every clause applies.
#guard ([({ statute := .pc1902, grade := .second }, Clause.a2),
  ({ statute := .pc1903, grade := .capital }, .a3), ({ statute := .pc2004, grade := .first }, .a4),
  ({ statute := .pc2111, grade := .third }, .a5), ({ statute := .pc22011, grade := .stateJail }, .a6),
  ({ statute := .pc2202, grade := .second }, .a7), ({ statute := .pc22021, grade := .first }, .a8),
  ({ statute := .pc2204, grade := .first }, .a9), ({ statute := .pc2802, grade := .first }, .a10),
  (robbery, .a11), ({ statute := .pc2903, grade := .first }, .a12),
  ({ statute := .pc3002, grade := .first }, .a13),
  ({ statute := .other, grade := .third, increasedUnder481140 := true }, .a14),
  ({ statute := .pc4325, grade := .third }, .a15), ({ statute := .pc2102, grade := .first }, .a16),
  ({ statute := .pc1503, grade := .first }, .a17), ({ statute := .pc4305, grade := .first }, .a18),
  ({ statute := .pc20A02, grade := .second }, .a19), ({ statute := .pc20A03, grade := .first }, .a20),
  ({ statute := .pc71023, grade := .first }, .a21),
  ({ statute := .hs4811123, grade := .first, punished1123 := some .d }, .a22),
  ({ statute := .pc2201, grade := .second }, .a23),
  ({ statute := .pc2201, grade := .third, punished2201b := some 8 }, .a24),
  ({ statute := .pc2103, grade := .first }, .a25ContinuousAbuse),
  ({ statute := .pc1501, grade := .first, punishedUnder1501e := true }, .a25Attempt)] :
    List (Conviction × Clause)).all
  fun p => s149a_describes (date 2026 1 1) p.2 p.1 && s149a_listed (date 2026 1 1) p.1
-- (2) does not reach a lower degree, nor (22) punishment under (c).
#guard !s149a_listed (date 2026 1 1) { statute := .pc1902, grade := .stateJail }
#guard !s149a_listed (date 2026 1 1) { statute := .hs4811123, grade := .second, punished1123 := some .c }
-- An attempt punished under § 15.01(d) is not on the list.
#guard !s149a_listed (date 2026 1 1) { statute := .pc1501, grade := .second }
-- § 22.01 second degree: listed from 1 September 2023, not the day before.
#guard !s149a_listed (date 2023 8 31) { statute := .pc2201, grade := .second }
#guard s149a_listed (date 2023 9 1) { statute := .pc2201, grade := .second }
-- A first degree § 22.011 offense before (6) was widened.
#guard !s149a_listed (date 2006 1 1) { statute := .pc22011, grade := .first }
#guard s149a_listed (date 2007 9 1) { statute := .pc22011, grade := .first }

/-- **An amendment only ever adds**: what is listed for an earlier holding
offense is listed for a later one. -/
theorem listed_mono (d e : Day) (h : d ≤ e) (c : Conviction) (hc : s149a_listed d c = true) :
    s149a_listed e c = true := by
  have up : ∀ x : Day, x ≤ d → x ≤ e := fun x hx => Nat.le_trans hx h
  simp only [s149a_listed, List.any_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hc ⊢
  obtain ⟨cl, hm, ha, hd⟩ := hc
  refine ⟨cl, hm, up _ ha, ?_⟩
  cases cl <;> try exact hd
  case a5 =>
    simp only [s149a_describes, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hd ⊢
    exact ⟨hd.1, hd.2.imp (Or.imp (up _) id) id⟩
  case a6 =>
    simp only [s149a_describes, Bool.and_eq_true] at hd ⊢
    refine ⟨hd.1, ?_⟩
    have h2 := hd.2
    by_cases hd7 : date 2007 9 1 ≤ d
    · rw [ite_eq_left hd7] at h2; rw [ite_eq_left (up _ hd7)]; exact h2
    · rw [ite_eq_right hd7] at h2
      have : c.grade = .second := by simpa using h2
      split <;> simp [this] <;> decide
  case a14 =>
    simp only [s149a_describes, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hd ⊢
    exact ⟨hd.1, hd.2.imp id (And.imp (up _) id)⟩

/-- *Ex parte Thompson*'s facts: a 2002 burglary after a 1987 burglary of a
habitation with intent to commit theft, then a first degree felony, now a second
degree one by its conduct. The two days of conviction are made up for the
examples. -/
def thompson : Inmate :=
  { holding := theftBurglary, committedOn := date 2002 10 10,
    holdingConvictedOn := date 2003 6 1,
    priors := [⟨theftBurglary, date 1988 1 1⟩] }

#guard eligibility thompson == some true
/-- A prior robbery convicted before the holding offense bars release. -/
example : eligibility { thompson with priors := [⟨robbery, date 2000 1 1⟩] } = some false := by decide
/-- The same conviction after the holding conviction does not (*Ex parte
Keller*). -/
example : eligibility { thompson with priors := [⟨robbery, date 2004 1 1⟩] } = some true := by decide
#guard !s149a_previous thompson ⟨robbery, date 2004 1 1⟩ &&
  !s149a_previous_beforeHoldingConviction thompson ⟨robbery, date 2004 1 1⟩
-- Between the holding offense and the holding conviction the two statements part.
#guard eligibility { thompson with priors := [⟨robbery, date 2003 1 1⟩] } == some true
#guard !s149a_previous thompson ⟨robbery, date 2003 1 1⟩ &&
  s149a_previous_beforeHoldingConviction thompson ⟨robbery, date 2003 1 1⟩
#guard s149a_previous thompson ⟨robbery, date 2002 10 9⟩ &&
  !s149a_previous thompson ⟨robbery, date 2002 10 10⟩

/-- **The two statements of "previously" differ only for a conviction entered
from the day of the holding offense up to the holding conviction.** -/
theorem previous_statements_differ_only_between (i : Inmate) (p : Prior)
    (h : i.committedOn ≤ i.holdingConvictedOn) :
    s149a_previous i p ≠ s149a_previous_beforeHoldingConviction i p ↔
      i.committedOn ≤ p.convictedOn ∧ p.convictedOn < i.holdingConvictedOn := by
  simp only [s149a_previous, s149a_previous_beforeHoldingConviction, ne_eq, decide_eq_decide,
    Day.le_def, Day.lt_def] at h ⊢
  omega

#guard eligibility { thompson with committedOn := date 1999 8 31 } == none
-- A robbery sentence being served beside the burglary one.
#guard eligibility { thompson with alsoServing := [robbery] } == some false
-- (a-1): serving for § 51.04 bars; having been convicted of it does not.
#guard eligibility
  { holding := { statute := .pc5104, grade := .second }, committedOn := date 2025 1 1,
    holdingConvictedOn := date 2025 6 1 } == some false
#guard eligibility
  { holding := theftBurglary, committedOn := date 2026 1 1, holdingConvictedOn := date 2026 6 1,
    priors := [⟨{ statute := .pc5104, grade := .second }, date 2025 1 1⟩] } == some true

/-- **A listed holding offense bars release whatever the history.** -/
theorem holding_listed_bars (i : Inmate) (h : s149a_listed i.committedOn i.holding = true) :
    s149a_bars i = true := by simp [s149a_bars, h]

/-- **Another prior conviction never makes an inmate eligible.** -/
theorem priors_only_bar (i : Inmate) (p : Prior) (h : s149a_bars i = true) :
    s149a_bars { i with priors := p :: i.priors } = true := by
  unfold s149a_bars at h ⊢
  rw [Bool.or_eq_true] at h ⊢
  refine h.imp id fun hp => ?_
  rw [List.any_cons, Bool.or_eq_true]
  exact Or.inr hp

#guard s149b_bars ⟨true, true⟩ && !s149b_bars ⟨true, false⟩ && !s149b_bars ⟨false, true⟩
#guard s149c_complies ⟨true, true⟩ true && !s149c_complies ⟨true, true⟩ false &&
  s149c_complies ⟨true, false⟩ false
#guard !s149d_judicialReview .determination && s149d_judicialReview .procedures
#guard !s149d_administrativeReview

-- Determination on 10 March 2025; the two years run through Wednesday 10 March 2027.
#guard s149d_complied noHolidays (date 2025 3 10) [date 2026 3 1, date 2027 3 10]
#guard !s149d_complied noHolidays (date 2025 3 10) [date 2026 3 1, date 2027 3 11]
#guard !s149d_complied noHolidays (date 2025 3 10) [date 2025 3 10, date 2026 3 1]

def served : Time := { servedDays := 1000, goodDays := 825, termDays := 1825 }

#guard s147a_reached served && !s147a_reached { served with goodDays := 824 }
#guard s147a1_bars (date 2025 9 1) { served with punishableUnder4909b22 := true, yearsServed := 9 }
#guard !s147a1_bars (date 2025 9 1) { served with punishableUnder4909b22 := true, yearsServed := 10 }
#guard !s147a1_bars (date 2025 8 31) { served with punishableUnder4909b22 := true, yearsServed := 9 }
#guard mustOrderRelease thompson served ⟨false, false⟩ == some true
#guard mustOrderRelease thompson served ⟨true, true⟩ == some false
#guard mustOrderRelease thompson { served with onParole := true } ⟨false, false⟩ == some false

/-- **The panel cannot release a listed inmate**: time served and good time make
no difference. -/
theorem barred_not_released (i : Inmate) (t : Time) (f : PanelFindings)
    (hf : ¬ i.committedOn < floor) (h : s149a_bars i = true) :
    mustOrderRelease i t f = some false := by
  simp [mustOrderRelease, eligibility, hf, h]

#guard s1411_complies ⟨true, true, true, true, true, true⟩ &&
  !s1411_complies ⟨true, true, true, false, true, true⟩
#guard s1411b_mayWithhold false true && s1411b_mayWithhold true false && !s1411b_mayWithhold false false

namespace CaseLaw

/-! ### Settled -/

def noticeBeforeWithdrawal : OpenQuestion where
  sections := [(.GV, "501.014")]
  question := "§ 501.014(e) says nothing of notice to the inmate. Must the inmate have notice \
    and a hearing before the department withdraws money under a court's order?"
  assumed := "No. Notice and an opportunity to be heard are due, but neither need come first \
    (`s14e_dueProcessMet`)."

def noticeBeforeWithdrawal_ruling : Ruling noticeBeforeWithdrawal where
  citation := "Harrell v. State, 286 S.W.3d 315, 319-21 (Tex. 2009)"
  opinion := 895122
  court := .highest
  words := "We hold an inmate is entitled to notice just as happened here (via copy of the \
    order, or other notification, from the trial court) and an opportunity to be heard just as \
    happened here (via motion made by the inmate) — but neither need occur before the funds are \
    withdrawn."
  holding := "Due process is met by notice and a hearing after the withdrawal. The proceeding is \
    civil, and an appeal lies."
  changed := false
  currency := "Harrell (5 June 2009) decided withdrawals for court costs and appointed counsel \
    fees. Acts 2009, ch. 767 (S.B. 865), in force 19 June 2009, added to (e) the sentence on \
    child support orders. Acts 2023, ch. 368 (H.B. 1221) struck 'as ordered by the court' from \
    the sentence on payment and added (e-1); payment to the party the order specifies was \
    already in (e), as Harrell's footnote 14 quotes it. None of this speaks to notice to the \
    inmate or a hearing."

def listInForceAtOffense : OpenQuestion where
  sections := [(.GV, "508.149")]
  question := "§ 508.149(a) has been amended many times. Which text decides an inmate's \
    eligibility: the one in force when the holding offense was committed, or a later one?"
  assumed := "The one in force when the holding offense was committed (`s149a_listed`)."

def listInForceAtOffense_ruling : Ruling listInForceAtOffense where
  citation := "Ex parte Thompson, 173 S.W.3d 458, 459 (Tex. Crim. App. 2005)"
  opinion := 1367482
  court := .highest
  words := "The statute in effect when the holding offense is committed determines an inmate's \
    eligibility for release on mandatory supervision or parole."
  holding := "The list in force on the day of the holding offense governs, and a prior \
    conviction is measured against that list."
  changed := false
  currency := "The acts of 2007 to 2025 that added to the list in (a) apply only to offenses \
    committed on or after their effective dates, which is the same rule."

def priorJudgedByConduct : OpenQuestion where
  sections := [(.GV, "508.149")]
  question := "Is an earlier conviction under a former statute, or under a statute that has \
    since been regraded, judged by its title and degree then, or by its conduct under the \
    current list?"
  assumed := "By its essential characteristics under the list that governs the holding offense \
    (`Prior.conduct`)."

def priorJudgedByConduct_ruling : Ruling priorJudgedByConduct where
  citation := "Ex parte Thompson, 173 S.W.3d 458, 461-62 (Tex. Crim. App. 2005); see Ex parte \
    Ervin, 187 S.W.3d 386 (Tex. Crim. App. 2005)"
  opinion := 1367482
  court := .highest
  words := "we look to whether the essential characteristics (the criminal conduct, mental \
    state, and accompanying circumstances) of the previous conviction, not the mere title, are \
    on the current list."
  holding := "Predecessors of listed offenses count (Ervin); an old first degree burglary with \
    intent to commit theft does not (Thompson)."
  changed := false
  currency := "No amendment to § 508.149 since speaks of former statutes or of how an earlier \
    conviction is classified."

def laterConvictionNotPrevious : OpenQuestion where
  sections := [(.GV, "508.149")]
  question := "Is a conviction that comes after the holding conviction one the inmate \"has been \
    previously convicted of\"?"
  assumed := "No (`s149a_previous`)."

def laterConvictionNotPrevious_ruling : Ruling laterConvictionNotPrevious where
  citation := "Ex parte Keller, 173 S.W.3d 492, 496 (Tex. Crim. App. 2005)"
  opinion := 1367499
  court := .highest
  words := "Under the plain language of § 508.149(a), a previous conviction is one obtained \
    before the holding conviction, not after the holding conviction."
  holding := "A conviction that comes after the holding conviction is not a previous one."
  changed := false
  currency := "The words \"has been previously convicted of\" are unchanged. Keller applied \
    them through § 508.283(c), and also says, at 497, that they mean a conviction 'before \
    committing the holding offense'. Ex parte Hernandez, 275 S.W.3d 895, 897 (Tex. Crim. App. \
    2009), states Keller's holding as a conviction that occurs before the 'holding conviction'. \
    Neither case had before it a conviction entered between the holding offense and the holding \
    conviction, and that point is left open here (`convictionBeforeHoldingConviction`)."

def proceduresReviewable : OpenQuestion where
  sections := [(.GV, "508.149")]
  question := "§ 508.149(d) bars review of a determination under (b). Does it also bar a due \
    process challenge to the procedures the panel used?"
  assumed := "No; only the determination itself is unreviewable (`s149d_judicialReview`)."

def proceduresReviewable_ruling : Ruling proceduresReviewable where
  citation := "Ex parte Geiken, 28 S.W.3d 553, 557-58, 560-61 (Tex. Crim. App. 2000)"
  opinion := 1755481
  court := .highest
  words := "We hold, therefore, that applicant can mount a due process challenge to the \
    procedures used by the parole board in considering whether to release applicant to \
    mandatory supervision."
  holding := "The procedures are reviewable; due process requires timely notice to the inmate \
    that he will be considered, before the review takes place."
  changed := false
  currency := "The amendments to § 508.149 since 2000 change subsection (a) or add (a-1), not \
    (b) or (d). § 508.1411 (2013) now also requires a written statement of a denial."

/-! ### Open -/

def otherSentenceBeingServed : OpenQuestion where
  sections := [(.GV, "508.149")]
  question := "An inmate serves an unlisted holding offense and, at the same time, a sentence \
    for a listed one that does not come before it. Is release on the first barred? Ex parte \
    Hernandez, 275 S.W.3d 895, 898 (Tex. Crim. App. 2009), counts such a sentence for the \
    street-time credit of § 508.283(c), which borrows this list; it did not decide a release."
  assumed :="Yes: he \"is serving a sentence for\" a listed offense (`s149a_bars`)."

theorem otherSentenceBeingServed_settled : Settled otherSentenceBeingServed := sorry

def restrictionsReachWrittenOrders : OpenQuestion where
  sections := [(.GV, "501.014")]
  question := "Do the restrictions at the end of § 501.014(a)'s second sentence limit spending \
    on the inmate's written order, or only spending required by law or policy?"
  assumed := "Both (`s14a_maySpend`)."

theorem restrictionsReachWrittenOrders_settled : Settled restrictionsReachWrittenOrders := sorry

def limitPerClaimant : OpenQuestion where
  sections := [(.GV, "501.014")]
  question := "Is § 501.014(b)'s $2,500 a limit on each claimant's payment or on all payments of \
    one deceased inmate's money?"
  assumed := "On each claim, so two claimants may together receive more \
    (`two_claims_exceed_limit`)."

theorem limitPerClaimant_settled : Settled limitPerClaimant := sorry

def notificationWithoutAmount : OpenQuestion where
  sections := [(.GV, "501.014")]
  question := "Must the department withdraw on a restitution notification that does not state \
    the amount owed, as (e-1) requires?"
  assumed := "No (`s14e_mustWithdraw`)."

theorem notificationWithoutAmount_settled : Settled notificationWithoutAmount := sorry

def twoOrdersOfOneClass : OpenQuestion where
  sections := [(.GV, "501.014")]
  question := "How do two orders of the same priority share a balance too small for both?"
  assumed := "The one received first is paid in full first (`byPriority`)."

theorem twoOrdersOfOneClass_settled : Settled twoOrdersOfOneClass := sorry

def halfOfWholeDeposit : OpenQuestion where
  sections := [(.GV, "501.014"), (.GV, "501.063")]
  question := "When court orders come out of a deposit first, is the health care fee's 50 \
    percent measured on the whole deposit or on what the orders leave?"
  assumed := "On the whole deposit, limited to what is left (`s14g_apply`)."

theorem halfOfWholeDeposit_settled : Settled halfOfWholeDeposit := sorry

def convictionBeforeHoldingConviction : OpenQuestion where
  sections := [(.GV, "508.149")]
  question := "A conviction is entered after the holding offense was committed but before the \
    holding conviction. Has the inmate been \"previously convicted\" of that offense? Ex parte \
    Keller says both 'before committing the holding offense' and 'before the holding \
    conviction'; Ex parte Hernandez repeats the second."
  assumed := "No: it must come before the holding offense was committed (`s149a_previous`)."

theorem convictionBeforeHoldingConviction_settled :
    Settled convictionBeforeHoldingConviction := sorry

def unclaimedPeriodRollsOver : OpenQuestion where
  sections := [(.GV, "501.014"), (.GV, "311.014")]
  question := "Does § 311.014(b) extend the two years of § 501.014(c) past a weekend or legal \
    holiday?"
  assumed := "Yes (`twoYearsAfter`)."

def unclaimedPeriodRollsOver_statute : StatuteAnswer unclaimedPeriodRollsOver where
  citation := "Tex. Gov't Code §§ 311.014(b), 501.014(c)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. The 'two years after' notice or death in § 501.014(c) is a period in a code to which \
    chapter 311 applies (§ 311.002), and § 311.014(b) reaches 'any period'. So a last day that \
    is a Saturday, Sunday, or legal holiday is extended to the next day that is not one. This \
    does not decide whether the duty to send the money arises on that last day or only after \
    it."
  changed := false

def reconsiderationPeriodRollsOver : OpenQuestion where
  sections := [(.GV, "508.149"), (.GV, "311.014")]
  question := "Does § 311.014(b) extend \"the two years\" of § 508.149(d) past a weekend or \
    legal holiday?"
  assumed := "Yes (`s149d_within`)."

def reconsiderationPeriodRollsOver_statute : StatuteAnswer reconsiderationPeriodRollsOver where
  citation := "Tex. Gov't Code §§ 311.014(b), 508.149(d)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. 'During the two years after the date of the determination' in § 508.149(d) is a \
    period within which the panel must act. Chapter 311 applies to the Government Code, and \
    (b) extends the last day of any period."
  changed := false

def dutyOnLastDay : OpenQuestion where
  sections := [(.GV, "501.014")]
  question := "Is money \"unclaimed two years after\" notice or death on the last day of the \
    two years, or only once that day has passed?"
  assumed := "Only once it has passed (`s14c_mustSend`)."

theorem dutyOnLastDay_settled : Settled dutyOnLastDay := sorry

def excessMeasuredByClaim : OpenQuestion where
  sections := [(.GV, "501.014")]
  question := "Is a \"claim for money in excess of $2,500\" measured by what the claim asks \
    for, or by the money the department holds that it could reach?"
  assumed := "By what it asks for, whatever the account holds (`s14b_mustUseOtherLaw`)."

theorem excessMeasuredByClaim_settled : Settled excessMeasuredByClaim := sorry

def enhancedPunishmentKeepsDegree : OpenQuestion where
  sections := [(.GV, "508.149"), (.PE, "12.42")]
  question := "Is a second degree felony whose punishment is enhanced to the first degree range \
    \"a first degree felony\" under the section § 508.149(a) names?"
  assumed := "No; the degree of the offense is what counts (`Conviction.grade`)."

theorem enhancedPunishmentKeepsDegree_settled : Settled enhancedPunishmentKeepsDegree := sorry

end CaseLaw

end TxLaw.Rules.GV.InmateMoneyAndSupervision
