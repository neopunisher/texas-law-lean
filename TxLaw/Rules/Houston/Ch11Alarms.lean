import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 11: burglar and fire alarms

Written from the printed code (Supplement No. 92; Chapter 11, Article II as
amended through Ord. No. 2010-1016, Article III as amended through Ord. No.
2019-189), in three passes:

1. **Types** – an alarm system's group or kind, its site, its count of false
   alarms, a permit term.
2. **The text, section by section** – Article II, fire alarms: the
   prohibitions of Division 1 (§§ 11-7 to 11-10); the groups, permits, fees,
   revocation and appeals of Division 2 (§§ 11-11 to 11-23). Article III,
   burglar, holdup and panic alarms: definitions (§ 11-51), the permit and its
   term, renewal, refund and transfer (§§ 11-52, 11-57 to 11-63.1), duties
   (§§ 11-64 to 11-67), the penalty tables and deadlines (§ 11-68), common
   cause (§ 11-69), revocation (§ 11-70), the owner's exclusion (§ 11-70.1),
   appeals (§ 11-71), verification (§ 11-72) and the criminal fines
   (§§ 11-21, 11-74).
3. **Statements and proofs.**

Money is in cents, since the § 11-68 tables are written to the cent.

What the text leaves open, each stated as a theorem:

* **The burglar-alarm table's last rows coincide with revocation.** § 11-68(a)
  charges "$100.00" for the "8th false alarm" and "Each additional"; § 11-70(a)(2)
  revokes a permit whose holder "accrues more than seven false alarms during the
  preceding 12-month period". Every alarm priced at $100 is also a ground for
  revocation (`eighth_alarm_is_revocation_ground`), after which the system is
  non-permitted (§ 11-70(b)) and each alarm notification, false or not, costs
  $116.75 at a home (§ 11-68(d)(1)). The rows are not vacuous – revocation
  takes the director's action and notice – but they price the interval before it.
* **Panic alarms cost less once the permit is gone.** A residential permit
  holder pays $560.39 for the fifth and each later false panic alarm; after
  revocation (more than six in twelve months, § 11-70(a)(3)) the § 11-68(d)(3)
  penalty is $308.21; at a business, $700.50 against $490.34
  (`panic_penalty_falls_after_revocation`). The § 11-74 fine for operating
  without a permit ($250 to $500) closes the gap at a business, and at a home
  except at the bottom of the range: $308.21 plus $250 is still $2.18 below
  $560.39 (`residential_gap_survives_minimum_fine`).
* **Fire alarms likewise.** § 11-19(a) charges a permit holder $360 for each
  false fire alarm over the group's allowance; § 11-19(c) charges a system
  without a permit $300 (`fire_unpermitted_fee_lower`). The § 11-21 fine (at
  least $250) closes it. Neither fee is owed for a system operated solely to
  protect one single-family dwelling (§ 11-12(d), `fireFeeOwed`).
* **The burglar table is over the state cap twice.** § 11-68(a) charges $75 for
  the sixth false alarm and $100 for the eighth; Local Government Code
  § 214.207(a) allows $50 with five other false alarms and $75 with seven
  (`burglar_table_over_state_cap`). With exactly three others § 214.207(a)
  permits a penalty and names no maximum (`stateBurglarCap`).
* **A collection fee on non-permitted penalties? The text points both ways.**
  § 11-68(l) adds 30 percent to "each false alarm penalty" unpaid on the 61st
  day. The § 11-68(d) penalty is charged "regardless of whether the alarm is
  false", and § 11-74(a) names "false alarm penalties" and "nonpermitted alarm
  penalties" as different things, which reads (d) penalties out
  (`no_collection_fee_on_unpermitted`, the reading modelled). But § 11-68(e)
  tells "the permit holder or owner of a non-permitted alarm system" to pay
  "Except for collection fees added pursuant to subsection (l)", which assumes
  such fees can reach the non-permitted owner. Recorded as
  `CaseLaw.unpermittedCollectionFee`.
* **Two ways to renew.** A fire alarm renewal runs "for the 12 month period from
  the date of renewal" (§ 11-14(b)); a burglar alarm renewal "for the 12-month
  period following the expiration date of the current permit" (§ 11-61(b)).
  Both require renewing at least ten business days early. If the "date of
  renewal" is the day the renewal is granted, a fire alarm permit holder who
  renews when required loses the overlap (`fire_renewal_loses_overlap`); if it
  is the day the renewed term begins, the two articles agree
  (`CaseLaw.fireRenewalStart`).
* **A notice that does not exist.** § 11-19(d) starts the 30 days to pay, and
  § 11-19(e) the 30 days to ask for a hearing, from "the date that the city
  places the false alarm confirmation notice in the mail"; the only notice the
  section creates is "the false alarm notice" (`confirmation_notice_undefined`).
  Read as the same notice.

What adds up, also proved: the fire alarm groups partition every system
(`groups_partition`); the panic-alarm revocation thresholds are consistent
across their windows; the deadlines to pay, to request a hearing and to add a
collection fee line up.

Choices, each marked "**A choice:**" where made: a "12-month period" ends on the
same day of the month a year later; where Local Government Code § 214.207(a)
names no maximum, the § 11-68(a) amount stands.

Not modelled: N.F.P.A. Pamphlet No. 71 (§ 11-8(b)); what a "reasonable belief"
or "reasonable time" is, which enter as Bool inputs; application contents beyond
the rules with numbers in them; the revenue rule of § 11-77. A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.Houston.Ch11Alarms

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state law this file reads: alarm companies' reports (Occupations Code
§ 1702.286), false reports (Penal Code § 42.06), and Local Government Code
ch. 214, subch. F-1 (§ 11-77 names it), which applies where subch. F (cities
under 100,000 wholly in a county under 500,000) does not: its definitions
(§ 214.201) and its limits on false alarm penalties (§ 214.207). -/
def cites : List (Code × String) :=
  [(.OC, "1702.286"), (.PE, "42.06"), (.LG, "214.201"), (.LG, "214.207")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["11-7", "11-9", "11-10", "11-11", "11-12", "11-13", "11-14", "11-16", "11-18", "11-19",
   "11-21", "11-22", "11-23",
   "11-51", "11-52", "11-57", "11-58", "11-59", "11-60", "11-61", "11-62", "11-63", "11-63.1",
   "11-64", "11-65", "11-66", "11-67", "11-68", "11-69", "11-70", "11-70.1", "11-71", "11-72",
   "11-74"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-- A year after a day, on the same day of the month. **A choice:** this is
how a "12-month period" ends. Not Common's `plusYears`: from February 29 this
gives `date (y + 1) 2 29` (March 1), where `plusYears` gives February 28. -/
def addYear (d : Day) : Day := anniversary d 1

/-! ## 1. Article II, Division 1: fire alarm process -/

/-- § 11-7: "No person shall use or permit the use of any telephone device ...
which automatically selects any city telephone trunkline ... and then transmits
any prerecorded fire alarm message". -/
def autoDialerOffense (autoDialsCity prerecordedFireMessage : Bool) : Bool :=
  autoDialsCity && prerecordedFireMessage

/-- § 11-9: services must be able to respond "24 hours of each day, Saturdays
and Sundays included", and failing to dispatch personnel after notice is
unlawful. -/
def dispatchOffense (notified dispatched : Bool) : Bool := notified && !dispatched

/-- § 11-10: a local alarm must not sound like a siren or civil defense
warning; a legible notice names whom to call; that person must come when
notified. -/
def localAlarmOk (sirenLike noticePosted : Bool) : Bool := !sirenLike && noticePosted

/-! ## 2. Article II, Division 2: fire alarm permits and fees -/

/-- § 11-11: "Group A means an alarm system with not more than ten alarm
actuating devices; Group B ... not less than 11 nor more than 100 ...; Group C
... 101 or more". -/
inductive Group where
  | A | B | C
  deriving DecidableEq, Repr

def group (devices : Nat) : Group :=
  if devices ≤ 10 then .A else if devices ≤ 100 then .B else .C

/-- § 11-19(a): the false fire alarms a permit holder may have in a permit
period before fees: "Five ... Fifteen ... Thirty". -/
def allowance : Group → Nat
  | .A => 5 | .B => 15 | .C => 30

/-- § 11-11 "False fire alarm": a response when no fire existed, not counting
those the fire chief finds were caused by a manual alarm made "under a
reasonable belief that smoke or fire existed", or by a cause "clearly
unrelated to the proper maintenance, use or operation of the alarm system that
is beyond the control of the permit holder". -/
def isFalseFireAlarm (noFire reasonableManual unrelatedCause beyondHolderControl : Bool) : Bool :=
  noFire && !reasonableManual && !(unrelatedCause && beyondHolderControl)

/-- § 11-19(c), "Notwithstanding the general definition ... in section 11-11",
for a system without a valid permit: the only exclusion is the manual alarm
made "under a reasonable belief that smoke or fire existed". -/
def isFalseUnpermittedFireAlarm (noFire reasonableManual : Bool) : Bool :=
  noFire && !reasonableManual

/-- § 11-12(a), (d): operating a system without a permit is unlawful; "It is an
affirmative defense ... that the alarm system is operated solely for the
protection of one single-family residential dwelling." -/
def firePermitOffense (permitted singleFamily : Bool) : Bool := !permitted && !singleFamily

/-- § 11-12(d): the same defense is to "civil or criminal liability under this
division", so it reaches the fees of § 11-19(a), (c) and (f) too. What is owed
of a `fee` of the division. -/
def fireFeeOwed (singleFamily : Bool) (fee : Cents) : Cents := if singleFamily then 0 else fee

/-- § 11-12, note: § 11-12(a) took effect "on the 180th day next following the
date that this ordinance is passed"; applications were accepted from "the
120th day prior to the effective date". Days after passage. -/
def fireEffectiveDay : Nat := 180
def fireApplicationsFrom : Nat := fireEffectiveDay - 120

/-- §§ 11-13(a)(6), 11-18(1): the listed responders must "Come to the alarm site
within one hour after receiving a request". Minutes. -/
def responderTimely (minutes : Nat) : Bool := minutes ≤ 60

/-- § 11-13(c): the chief "shall issue a permit" unless a statement was
incomplete, misleading or false, fees are unpaid, the system is of a prohibited
or unreliable type, or the site owes fees from a time it was unpermitted. -/
def fireIssue (statementsTrue feesPaid typeOk noOldUnpermittedFees : Bool) : Bool :=
  statementsTrue && feesPaid && typeOk && noOldUnpermittedFees

/-- § 11-14(a): a permit is "valid for a 12-month period from the date of
issuance". -/
def fireExpiry (issued : Day) : Day := addYear issued

/-- § 11-14(b): "A renewal application must be presented ... not less than ten
business days before expiration"; "The renewal permit shall be issued for the
12 month period from the date of renewal." -/
def fireRenewalExpiry (renewed : Day) : Day := addYear renewed

/-- § 11-14(b): "The city shall give at least 30 days notice of the expiration
date". -/
def expiryNoticeOk (daysBefore : Nat) : Bool := 30 ≤ daysBefore

/-- § 11-16: a permit "shall not be transferable"; on transfer of the site or
revocation "the permit shall terminate". -/
def firePermitSurvives (siteTransferred revoked : Bool) : Bool := !siteTransferred && !revoked

/-- § 11-19(a), (b): the fee, in cents, for the `n`th counted false fire alarm
of a permit period, at $360 each beyond the allowance. Alarms in the first
three months after a new system is first operated are not counted. -/
def firePermittedFee (g : Group) (n : Nat) : Cents :=
  if allowance g < n then 360_00 else 0

/-- Total § 11-19(a) fees for `n` counted false fire alarms in a period. -/
def firePermittedTotal (g : Group) (n : Nat) : Cents := 360_00 * (n - allowance g)

/-- § 11-19(c): without a valid permit, "a fee of $300.00 for each false fire
alarm response" (false as `isFalseUnpermittedFireAlarm` has it; see
`fireFeeOwed` for a single-family system). -/
def fireUnpermittedFee : Cents := dollars 300

/-- § 11-19(d): the false alarm notice is mailed "within 30 days from the date
of the false fire alarm response"; fees are paid "within 30 days following the
date that the city places the false alarm confirmation notice in the mail";
(e) a hearing must be requested "not later than the 30th day following" that
date; after a hearing, paid "within 15 days following the date that notice of
the decision is mailed". -/
def fireNoticeTimely (daysAfterResponse : Nat) : Bool := daysAfterResponse ≤ 30
def firePayDue (noticeMailedDay : Nat) : Nat := noticeMailedDay + 30
def fireHearingRequestBy (noticeMailedDay : Nat) : Nat := noticeMailedDay + 30
def firePayAfterHearing (decisionMailedDay : Nat) : Nat := decisionMailedDay + 15

/-- The notices § 11-19 creates by name. -/
def notices11_19 : List String := ["false alarm notice"]

/-- The notice from whose mailing the § 11-19(d), (e) clocks run. -/
def clockNotice11_19 : String := "false alarm confirmation notice"

/-- § 11-19(f): "A collection fee shall be added ... if the false fire alarm
response fee remains unpaid on the 61st day after it is due"; it is "30 percent
of the false fire alarm response fee". -/
def fireCollectionFee (fee : Cents) (daysPastDue : Nat) : Cents :=
  if 61 ≤ daysPastDue then fee * 30 / 100 else 0

/-- § 11-21(a): "a fine of not less than $250.00 nor more than $2,000.00" for
each violation, in cents. -/
def fireFineRange : Cents × Cents := (dollars 250, dollars 2_000)

/-- § 11-22: revoked or refused renewal if (1) fees are unpaid "within 30 days"
of the notice (or "within 15 days" of a decision after appeal), (2) the holder
"accrues more than twice the number of false fire alarms for the applicable
group", or (3) "Any fact or circumstance exists that would be a basis for denial
of an application ..., or the permit was otherwise obtained or issued in
error." -/
def fireRevoke (g : Group) (falseAlarms daysUnpaid : Nat)
    (appealed basisForDenial issuedInError : Bool) : Bool :=
  decide (2 * allowance g < falseAlarms) ||
  decide ((if appealed then 15 else 30) < daysUnpaid) ||
  basisForDenial || issuedInError

/-- § 11-23(a): an appeal is delivered "not more than 15 days after the first
date of mailing written notice of denial or revocation". -/
def fireAppealTimely (days : Nat) : Bool := days ≤ 15

/-! ## 3. Article III: burglar, holdup and panic alarms -/

/-- The kinds of system the penalty tables distinguish. -/
inductive Kind where
  | burglar | panic
  deriving DecidableEq, Repr

/-- A telephone call made to verify a signal. -/
structure Call where
  number : Nat
  rings : Nat
  deriving Repr

/-- § 11-51 "Verify an alarm signal means to attempt to contact the alarm site
and alarm subscriber or other person-in-control of the alarm site by telephone
calls of at least six rings each to two separate telephone numbers". Which
number reaches whom is not modelled. -/
def verified (calls : List Call) : Bool :=
  let numbers := (calls.filter fun c => 6 ≤ c.rings).map (·.number)
  numbers.any fun a => numbers.any fun b => a != b

/-- § 11-72(a): before an alarm notification, an alarm company "shall verify the
alarm signal and determine the permit status of the alarm system". -/
def notificationAllowed (calls : List Call) (permitStatusDetermined : Bool) : Bool :=
  verified calls && permitStatusDetermined

/-- § 11-52(a), (c): operating without a valid permit is unlawful; "Each alarm
system must have a separate alarm permit" and may not protect more than one site.
§ 11-70.1(a): for an owner or person-in-control who has elected to exclude the
city from receiving the signal, "the city shall not require ... a permit". -/
def burglarPermitOffense (permitted excluded : Bool) (sitesProtected : Nat) : Bool :=
  (!permitted && !excluded) || decide (1 < sitesProtected)

/-- § 11-58(b)(1): in a multi-unit housing facility each "individual facility
shall be a separate non-residential alarm site, requiring a separate alarm
permit". Permits needed for the occupied units with alarms and the other
facilities. -/
def multiUnitPermits (occupiedUnitsWithAlarms individualFacilities : Nat) : Nat :=
  occupiedUnitsWithAlarms + individualFacilities

/-- § 11-57(a): records kept "for at least two years from the date of their
creation"; (c) "a separate offense for each day or portion of a day". -/
def recordsRetainedLongEnough (monthsKept : Nat) : Bool := 24 ≤ monthsKept

/-- § 11-59(a)(11): the applicant must state that "within the 12 months
preceding the date the alarm permit will be issued" there was no denial,
revocation or unpermitted-operation penalty. Months since the last one, if any. -/
def complianceStatementTrue (monthsSinceLast : Option Nat) : Bool :=
  match monthsSinceLast with
  | some m => 12 ≤ m
  | none => true

/-- §§ 11-60, 11-64(12): updates "not later than 15 days after the information
changed". -/
def updateTimely (days : Nat) : Bool := days ≤ 15

/-- § 11-61(a): "valid for a 12-month period from the date of issuance". -/
def burglarExpiry (issued : Day) : Day := addYear issued

/-- § 11-61(b): "The director shall issue the renewal alarm permit for the
12-month period following the expiration date of the current permit." -/
def burglarRenewalExpiry (currentExpiry : Day) : Day := addYear currentExpiry

/-- § 11-62(c): a refund of the permit fee if, "within the first 30 days of the
current permit term", the holder vacates a site made uninhabitable by nature or
other extraordinary circumstances. -/
def refundAllowed (dayOfTerm : Nat) (uninhabitable : Bool) : Bool :=
  uninhabitable && decide (dayOfTerm ≤ 30)

/-- § 11-63: a residential permit moves with a holder "who relocates his
residence"; non-residential permits "are not transferable". -/
def transferable (residential relocatingResidence : Bool) : Bool := residential && relocatingResidence

/-- §§ 11-63.1(b), 11-64(9): a holder who does not give notice "at least 30 days
prior to such cessation of rights" stays liable as a person-in-control. -/
def remainsLiable (noticeDaysBefore : Option Nat) : Bool :=
  match noticeDaysBefore with
  | some d => decide (d < 30)
  | none => true

/-- § 11-65: a person notified who can give access "shall come to the alarm site
within one hour". -/
def accessTimely (minutes : Nat) : Bool := minutes ≤ 60

/-- § 11-66: (1) a system "that can be activated as a result of more than one
type of emergency situation shall generate a unique alarm signal" for each;
(2) a local alarm needs "an automatic 30-minute shutoff" and "must not sound
similar to a siren, an emergency vehicle, or a civil defense warning system"
("any variable tone" is deemed to); (3) no holdup alarm with "a money clip,
pressure pad, or similar device" that can trigger it inadvertently, and it
"shall be designed to ensure that it may be triggered only by deliberate human
action" (`accidentalHoldup`: either fails); (4) no automatic dialer. -/
def operationOk (localAlarm : Bool) (shutoffMinutes : Option Nat)
    (variableTone accidentalHoldup autoDialer soundsLikeSirenOrWarning severalEmergencyTypes
      uniqueSignals : Bool) : Bool :=
  (!severalEmergencyTypes || uniqueSignals) &&
  (!localAlarm || ((match shutoffMinutes with | some m => decide (m ≤ 30) | none => false) &&
    !variableTone && !soundsLikeSirenOrWarning)) && !accidentalHoldup && !autoDialer

/-- § 11-67(a): intentionally or knowingly triggering an alarm other than for
an emergency, with the defense of testing by the department, the police or a
licensed company "and took reasonable precautions". (b): the section does not
"apply to conduct prohibited by Chapter 42.06 of the Texas Penal Code". -/
def falseTriggerOffense (intentional emergency testing authorizedTester precautions
    prohibitedByPenal4206 : Bool) : Bool :=
  !prohibitedByPenal4206 && intentional && !emergency &&
    !(testing && authorizedTester && precautions)

/-- § 11-68(a): for a burglar alarm, the penalty for the `n`th false alarm in the
preceding 12 months: none for the first three, then "$50.00", "$50.00",
"$75.00", "$75.00", "$100.00" and "Each additional ... $100.00". -/
def burglarPenalty (n : Nat) : Cents :=
  if n ≤ 3 then 0 else if n ≤ 5 then 50_00 else if n ≤ 7 then 75_00 else 100_00

/-- Local Government Code § 214.207(a): a penalty only "if at least three other
false alarms have occurred at that location during the preceding 12-month
period", of not more than "$50, if the location has had more than three but
fewer than six other false alarms", "$75, if ... more than five but fewer than
eight", "$100, if ... eight or more". `others` counts the other false alarms; the
result is the most that may be charged. With exactly three no tier applies:
`none`. -/
def stateBurglarCap (others : Nat) : Option Cents :=
  if others < 3 then some 0 else if others = 3 then none
  else if others ≤ 5 then some 50_00 else if others ≤ 7 then some 75_00 else some 100_00

/-- What § 214.207(a), (b) leaves of the § 11-68(a) penalty for the `n`th false
alarm at a location: no more than the cap on `n - 1` others, and nothing "if
reasonable visual proof of possible criminal activity recorded by an alarm
systems monitor is provided to the municipality before the inspection".
**A choice:** with exactly three others, where (a) allows a penalty and names no
maximum, the § 11-68(a) amount stands. -/
def burglarPenaltyUnderStateLaw (n : Nat) (visualProofBeforeInspection : Bool) : Cents :=
  if visualProofBeforeInspection then 0
  else match stateBurglarCap (n - 1) with
    | some cap => Nat.min (burglarPenalty n) cap
    | none => burglarPenalty n

/-- § 11-68(b): residential panic or holdup alarm: none for the first, then
"$140.09", "$280.20", "$420.29", "$560.39", and each additional $560.39. -/
def residentialPanicPenalty (n : Nat) : Cents :=
  if n ≤ 1 then 0 else if n = 2 then 140_09 else if n = 3 then 280_20
  else if n = 4 then 420_29 else 560_39

/-- § 11-68(c): non-residential panic or holdup alarm: none for the first, then
"$280.20", "$560.39", "$700.50", and each additional $700.50. -/
def businessPanicPenalty (n : Nat) : Cents :=
  if n ≤ 1 then 0 else if n = 2 then 280_20 else if n = 3 then 560_39 else 700_50

/-- § 11-68(d): for an alarm notification from a system without a valid permit,
"regardless of whether the alarm is false": (1) $116.75, (2) $233.50, (3)
$308.21, (4) $490.34. -/
def unpermittedPenalty (k : Kind) (residential : Bool) : Cents :=
  match k, residential with
  | .burglar, true => 116_75 | .burglar, false => 233_50
  | .panic, true => 308_21 | .panic, false => 490_34

/-- Penalties under § 11-68, by origin. -/
inductive PenaltyKind where
  /-- (a)–(c) -/
  | falseAlarm
  /-- (d) -/
  | unpermitted
  deriving DecidableEq, Repr

/-- § 11-68(l): "A collection fee of 30 percent of the false alarm penalty
amount shall be added to each false alarm penalty ... if the false alarm
penalty remains unpaid on the 61st day after it is due." -/
def collectionFee (k : PenaltyKind) (amount : Cents) (daysPastDue : Nat) : Cents :=
  if k = .falseAlarm ∧ 61 ≤ daysPastDue then amount * 30 / 100 else 0

/-- § 11-68(e), (f), (k): notice mailed "within 30 days from the date of the
alarm"; paid "within 30 days following the date that the city places the false
or non-permitted alarm notice in the mail" unless a hearing is requested by
"the 30th day"; after the hearing, "within 15 days". -/
def burglarNoticeTimely (daysAfterAlarm : Nat) : Bool := daysAfterAlarm ≤ 30
def burglarPayDue (noticeMailedDay : Nat) : Nat := noticeMailedDay + 30
def burglarHearingBy (noticeMailedDay : Nat) : Nat := noticeMailedDay + 30
def burglarPayAfterHearing (decisionDay : Nat) : Nat := decisionDay + 15

/-- § 11-69(b), (c): a series of false alarms counts as one if it falls "within
a 72-hour period", the system has a valid permit, the cause is repaired before
more alarms, a licensed company documents it "Within 15 days after the end of
the 72-hour common cause period", there are no more alarms from that cause in
"the 30-day period following the repair", no fees are unpaid, and the section
has not been used for the site in "any 24-month period". -/
structure Series where
  spanHours : Nat
  permitted : Bool
  repairedBeforeMore : Bool
  documentedDays : Nat
  recurredWithin30Days : Bool
  feesUnpaid : Bool
  monthsSinceLastUse : Option Nat
  deriving Repr

def Series.commonCause (s : Series) : Bool :=
  decide (s.spanHours ≤ 72) && s.permitted && s.repairedBeforeMore && decide (s.documentedDays ≤ 15) &&
  !s.recurredWithin30Days && !s.feesUnpaid &&
  (match s.monthsSinceLastUse with | some m => decide (24 ≤ m) | none => true)

/-- False alarms counted for a series of `k`. -/
def Series.counted (s : Series) (k : Nat) : Nat := if s.commonCause && 0 < k then 1 else k

/-- § 11-70(a)(2): a burglar alarm permit is revoked when the holder "accrues
more than seven false alarms during the preceding 12-month period". -/
def burglarRevoke (falseIn12 : Nat) : Bool := 7 < falseIn12

/-- § 11-70(a)(3): a panic or holdup alarm permit is revoked at more than 3
false alarms in the preceding 1 month, 4 in 3 months, 5 in 6 months, or 6 in 12
months. Counts in each window. -/
structure PanicWindows where
  m1 : Nat
  m3 : Nat
  m6 : Nat
  m12 : Nat
  deriving Repr

def panicRevoke (w : PanicWindows) : Bool :=
  decide (3 < w.m1) || decide (4 < w.m3) || decide (5 < w.m6) || decide (6 < w.m12)

/-- § 11-70(a)(1): revoked if fees are unpaid "within 90 days after the date the
director mailed a notice", or "within 15 days" after an adverse decision. -/
def burglarUnpaidRevoke (daysUnpaid : Nat) (appealed : Bool) : Bool :=
  (if appealed then 15 else 90) < daysUnpaid

/-- § 11-70.1(b): an owner who excludes the city "shall pay ... a penalty of
$250.00 for each Houston police department response". -/
def exclusionPenalty (responses : Nat) : Cents := dollars 250 * responses

/-- § 11-71(a): appeal "not later than 30 days after the first date of mailing
written notice of denial or revocation". -/
def burglarAppealTimely (days : Nat) : Bool := days ≤ 30

/-- § 11-74(a): "Except where a fine is specifically stated", each violation is
"a misdemeanor punishable ... by a fine of not less than $250.00 nor more than
$500.00". -/
def burglarFineRange : Cents × Cents := (dollars 250, dollars 500)

/-! ## 4. Statements and proofs -/

/-! ### Article II -/

/-- Every fire alarm system is in exactly one group, and the boundaries are
where § 11-11 puts them. -/
theorem groups_partition :
    group 10 = .A ∧ group 11 = .B ∧ group 100 = .B ∧ group 101 = .C ∧ group 0 = .A := by decide

theorem group_A_iff (d : Nat) : group d = .A ↔ d ≤ 10 := by
  unfold group; split <;> (try split) <;> simp_all <;> omega

/-- Applications opened on day 60 after passage. -/
example : fireApplicationsFrom = 60 := by decide

/-- A Group A permit holder with seven counted false alarms in a period pays
$720; a Group B holder with seven pays nothing. -/
example : firePermittedTotal .A 7 = 720_00 ∧ firePermittedTotal .B 7 = 0 := by decide

/-- The per-alarm fee and the total agree: the total is the sum of per-alarm
fees for alarms 1 through `n`. -/
theorem fire_total_is_sum (g : Group) (n : Nat) :
    firePermittedTotal g n = ((List.range n).map fun i => firePermittedFee g (i + 1)).sum := by
  induction n with
  | zero => simp [firePermittedTotal]
  | succ k ih =>
    rw [List.range_succ, List.map_append, List.sum_append, ← ih]
    simp only [firePermittedTotal, firePermittedFee, List.map_cons, List.map_nil, List.sum_cons,
      List.sum_nil]
    unfold Cents at *
    split <;> omega

/-- Without a permit a false fire alarm costs $300; with one, $360 past the
allowance. -/
theorem fire_unpermitted_fee_lower :
    fireUnpermittedFee < firePermittedFee .A 6 ∧ fireUnpermittedFee + fireFineRange.1 > firePermittedFee .A 6 := by
  decide

/-- More than twice the allowance revokes: 11 for Group A, 31 for B, 61 for C. -/
example : fireRevoke .A 10 0 false false false = false ∧ fireRevoke .A 11 0 false false false = true ∧
    fireRevoke .B 31 0 false false false = true ∧ fireRevoke .C 60 0 false false false = false := by
  decide

/-- With no false alarms and nothing unpaid, a permit is still revoked when a
ground for denying the application exists (here a false statement, § 11-13(c)),
or when it was issued in error. -/
example : fireRevoke .A 0 0 false (!fireIssue false true true true) false = true ∧
    fireRevoke .A 0 0 false false true = true := by decide

/-- A cause unrelated to the system but within the holder's control does not take
an alarm out of the count. -/
example : isFalseFireAlarm true false true false = true ∧
    isFalseFireAlarm true false true true = false := by decide

/-- For a system without a permit, an unrelated cause beyond the holder's control
is still a false alarm: the fee is $300, though § 11-11 would not count it. -/
example : isFalseFireAlarm true false true true = false ∧
    isFalseUnpermittedFireAlarm true false = true := by decide

/-- A single-family system owes neither fee. -/
example : fireFeeOwed true fireUnpermittedFee = 0 ∧
    fireFeeOwed true (firePermittedFee .A 6) = 0 ∧
    fireFeeOwed false fireUnpermittedFee = 300_00 := by decide

/-- § 11-19(d) and (e) run from a notice § 11-19 never creates by that name. -/
theorem confirmation_notice_undefined : notices11_19.contains clockNotice11_19 = false := by decide

/-- The collection fee is 30 percent, from the 61st day. -/
example : fireCollectionFee 360_00 60 = 0 ∧ fireCollectionFee 360_00 61 = 108_00 := by decide

/-- A fire alarm permit issued 1 March 2024 renewed on 14 February 2025 (ten
business days before expiry) runs to 14 February 2026; a burglar alarm permit on
the same dates runs to 1 March 2026. -/
theorem fire_renewal_loses_overlap :
    fireExpiry (date 2024 3 1) = date 2025 3 1 ∧
    fireRenewalExpiry (date 2025 2 14) = date 2026 2 14 ∧
    burglarRenewalExpiry (burglarExpiry (date 2024 3 1)) = date 2026 3 1 ∧
    (date 2026 3 1).n - (date 2026 2 14).n = 15 := by decide

/-- The § 11-21 fines reach $2,000 with no mental state stated, so § 1-6(b)
requires knowledge (Common's `knowledgeRequired`, no mental state stated); the
§ 11-74 fines stop at $500 and do not. -/
example : knowledgeRequired fireFineRange.2 false = true ∧
    knowledgeRequired burglarFineRange.2 false = false := by
  decide

example : fireAppealTimely 15 = true ∧ fireAppealTimely 16 = false ∧
    burglarAppealTimely 30 = true ∧ burglarAppealTimely 31 = false := by decide

example : firePermitOffense false true = false ∧ firePermitOffense false false = true := by decide

/-! ### Article III -/

/-- Six-ring calls to two numbers verify; one call, a five-ring call, or the same
number twice does not. -/
example : verified [⟨1, 6⟩, ⟨2, 6⟩] = true ∧ verified [⟨1, 6⟩] = false ∧
    verified [⟨1, 6⟩, ⟨2, 5⟩] = false ∧ verified [⟨1, 6⟩, ⟨1, 6⟩] = false ∧
    verified [⟨1, 3⟩, ⟨1, 8⟩, ⟨2, 6⟩] = true := by decide

/-- A verified signal may not be passed on before the permit status is known. -/
example : notificationAllowed [⟨1, 6⟩, ⟨2, 6⟩] false = false ∧
    notificationAllowed [⟨1, 6⟩, ⟨2, 6⟩] true = true := by decide

/-- An owner who excluded the city needs no permit, but one system still may not
protect two sites. -/
example : burglarPermitOffense false false 1 = true ∧ burglarPermitOffense false true 1 = false ∧
    burglarPermitOffense false true 2 = true := by decide

/-- The sixth and eighth rows of the § 11-68(a) table are more than § 214.207(a)
allows; the other priced rows with a stated cap are within it. -/
theorem burglar_table_over_state_cap :
    stateBurglarCap 5 = some 50_00 ∧ burglarPenalty 6 = 75_00 ∧
    stateBurglarCap 7 = some 75_00 ∧ burglarPenalty 8 = 100_00 ∧
    burglarPenalty 5 = 50_00 ∧ stateBurglarCap 4 = some 50_00 ∧
    burglarPenalty 7 = 75_00 ∧ stateBurglarCap 6 = some 75_00 ∧
    burglarPenalty 9 = 100_00 ∧ stateBurglarCap 8 = some 100_00 ∧
    stateBurglarCap 3 = none := by decide

example : burglarPenaltyUnderStateLaw 6 false = 50_00 ∧ burglarPenaltyUnderStateLaw 8 false = 75_00 ∧
    burglarPenaltyUnderStateLaw 4 false = 50_00 ∧ burglarPenaltyUnderStateLaw 8 true = 0 := by decide

/-- Every alarm priced at the § 11-68(a) $100 rows is also a § 11-70(a)(2)
ground for revocation, and no alarm below them is. -/
theorem eighth_alarm_is_revocation_ground (n : Nat) :
    (burglarPenalty n = 100_00 ↔ 8 ≤ n) ∧ (burglarRevoke n = true ↔ 8 ≤ n) := by
  constructor
  · unfold burglarPenalty
    split <;> (try split) <;> (try split) <;> simp_all <;> omega
  · simp [burglarRevoke]; omega

/-- After revocation a home's burglar alarm costs $116.75 per notification,
more than the $100 it cost as the eighth false alarm. -/
example : unpermittedPenalty .burglar true = 116_75 ∧ burglarPenalty 8 = 100_00 := by decide

/-- The burglar table never decreases. -/
theorem burglar_penalty_monotone (m n : Nat) (h : m ≤ n) : burglarPenalty m ≤ burglarPenalty n := by
  unfold burglarPenalty
  unfold Cents at *
  repeat' split
  all_goals omega

/-- Panic alarms: a revoked permit (the seventh false alarm in 12 months, for
instance) leaves a lower per-alarm penalty than the permit holder paid. -/
theorem panic_penalty_falls_after_revocation :
    panicRevoke ⟨1, 2, 4, 7⟩ = true ∧
    unpermittedPenalty .panic true < residentialPanicPenalty 7 ∧
    unpermittedPenalty .panic false < businessPanicPenalty 7 := by decide

/-- With the lowest § 11-74 fine, a home still pays $2.18 less than a permit
holder's fifth false panic alarm; at a business the fine closes the gap. -/
theorem residential_gap_survives_minimum_fine :
    unpermittedPenalty .panic true + burglarFineRange.1 + 2_18 = residentialPanicPenalty 5 ∧
    unpermittedPenalty .panic false + burglarFineRange.1 > businessPanicPenalty 5 := by decide

/-- The § 11-68(b) amounts are not exact multiples of the first; the residential
third and fifth equal the business second and third. -/
example : 2 * residentialPanicPenalty 2 = 280_18 ∧ residentialPanicPenalty 3 = 280_20 ∧
    residentialPanicPenalty 3 = businessPanicPenalty 2 ∧
    residentialPanicPenalty 5 = businessPanicPenalty 3 := by decide

/-- On the reading modelled, non-permitted penalties carry no collection fee;
a false-alarm penalty of the same amount does. § 11-68(e) points the other way
(`CaseLaw.unpermittedCollectionFee`). -/
theorem no_collection_fee_on_unpermitted (amount : Cents) (d : Nat) :
    collectionFee .unpermitted amount d = 0 := by
  simp [collectionFee]

example : collectionFee .falseAlarm 100_00 61 = 30_00 ∧ collectionFee .falseAlarm 100_00 60 = 0 := by
  decide

/-- The panic windows: four false alarms in one month revoke, though four in a
year would not. -/
example : panicRevoke ⟨4, 4, 4, 4⟩ = true ∧ panicRevoke ⟨1, 2, 3, 4⟩ = false := by decide

/-- The windows are consistent: with nested windows (each count at most the
next), three or fewer false panic alarms in a year never revoke, and any seven
in a year always do. -/
theorem panic_windows_consistent (w : PanicWindows)
    (h1 : w.m1 ≤ w.m3) (h3 : w.m3 ≤ w.m6) (h6 : w.m6 ≤ w.m12) :
    (w.m12 ≤ 3 → panicRevoke w = false) ∧ (7 ≤ w.m12 → panicRevoke w = true) := by
  constructor
  · intro h; simp [panicRevoke]; omega
  · intro h; simp [panicRevoke]; omega

/-- A series of five false alarms in 48 hours, documented on day 10, with no
recurrence, counts once. -/
example : Series.counted ⟨48, true, true, 10, false, false, none⟩ 5 = 1 := by decide
/-- Not for a system without a permit, nor for a second use within 24 months. -/
example : Series.counted ⟨48, false, true, 10, false, false, none⟩ 5 = 5 ∧
    Series.counted ⟨48, true, true, 10, false, false, some 23⟩ 5 = 5 := by decide

/-- A series spread over 73 hours is not a common cause. -/
example : Series.counted ⟨73, true, true, 10, false, false, none⟩ 3 = 3 := by decide

example : burglarUnpaidRevoke 90 false = false ∧ burglarUnpaidRevoke 91 false = true ∧
    burglarUnpaidRevoke 16 true = true := by decide

example : exclusionPenalty 3 = 750_00 := by decide

example : refundAllowed 30 true = true ∧ refundAllowed 31 true = false := by decide

example : remainsLiable (some 29) = true ∧ remainsLiable (some 30) = false ∧ remainsLiable none = true := by
  decide

/-- A local alarm with a 30-minute shutoff and a bell is lawful; a 31-minute
shutoff, a warbling tone, or a steady tone like a civil defense warning is not. -/
example : operationOk true (some 30) false false false false false false = true ∧
    operationOk true (some 31) false false false false false false = false ∧
    operationOk true (some 30) true false false false false false = false ∧
    operationOk true (some 20) false false false true false false = false := by decide

/-- A holdup-and-burglary system needs a distinct signal for each. -/
example : operationOk false none false false false false true false = false ∧
    operationOk false none false false false false true true = true := by decide

/-- A licensed technician's careful test is defended; a prank is not. -/
example : falseTriggerOffense true false true true true false = false ∧
    falseTriggerOffense true false false false false false = true := by decide

/-- A knowingly false robbery report sent by holdup alarm is for Penal Code
§ 42.06, not § 11-67. -/
example : falseTriggerOffense true false false false false true = false := by decide

example : multiUnitPermits 40 6 = 46 := by decide

example : complianceStatementTrue (some 11) = false ∧ complianceStatementTrue (some 12) = true := by decide

/-- The payment and hearing deadlines start together, and the collection fee
comes a further 61 days after payment is due. -/
theorem deadlines_line_up (mailed : Nat) :
    burglarPayDue mailed = burglarHearingBy mailed ∧ firePayDue mailed = fireHearingRequestBy mailed := by
  simp [burglarPayDue, burglarHearingBy, firePayDue, fireHearingRequestBy]

/-! ### Questions for case law -/

namespace CaseLaw

def fireRenewalStart : OpenQuestion where
  sections := [(.OC, "1702.286")]
  question := "Houston Code § 11-14(b): does a fire alarm renewal permit run 12 months from the \
    day the renewal is granted, or from the expiry of the permit it renews?"
  assumed := "From the day of renewal, as written (`fireRenewalExpiry`); see \
    `fire_renewal_loses_overlap`."

def confirmationNotice : OpenQuestion where
  sections := [(.OC, "1702.286")]
  question := "Houston Code § 11-19(d), (e): is the 'false alarm confirmation notice' the \
    'false alarm notice' of subsection (d)?"
  assumed := "Yes; the clocks run from the mailing of the false alarm notice."

def threeMonthCount : OpenQuestion where
  sections := [(.OC, "1702.286")]
  question := "Houston Code §§ 11-19(b), 11-22(2): do false fire alarms in the first three \
    months of a new system, which 'shall not count against the number of false alarms allowable' \
    for fees, count toward revocation for 'more than twice the number'?"
  assumed := "`fireRevoke` takes the count as given; the question is not decided."

def unpermittedCollectionFee : OpenQuestion where
  sections := [(.OC, "1702.286")]
  question := "Houston Code § 11-68(d), (e), (l): is the 30 percent collection fee added to an \
    unpaid penalty for an alarm notification from a non-permitted alarm system, or only to \
    penalties for false alarms of permitted systems?"
  assumed := "Only to false-alarm penalties (`collectionFee`, `no_collection_fee_on_unpermitted`)."

def threeOtherAlarmsCap : OpenQuestion where
  sections := [(.LG, "214.207")]
  question := "Local Government Code § 214.207(a): with exactly three other false alarms at a \
    location in the preceding 12 months, a penalty is allowed but no tier states a maximum; \
    what may the municipality charge?"
  assumed := "The ordinance amount (`burglarPenaltyUnderStateLaw`)."

theorem unpermittedCollectionFee_settled : Settled unpermittedCollectionFee := sorry
theorem threeOtherAlarmsCap_settled : Settled threeOtherAlarmsCap := sorry
theorem fireRenewalStart_settled : Settled fireRenewalStart := sorry
theorem confirmationNotice_settled : Settled confirmationNotice := sorry
theorem threeMonthCount_settled : Settled threeMonthCount := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch11Alarms
