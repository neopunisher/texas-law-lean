import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 9, Subchapter 9A: alarm systems

The *Rules Governing the Operation and Regulation of Alarm Systems in Harris
County, Texas* (Order of 1-8-2013), which the Sheriff's Alarm Detail administers
in unincorporated Harris County under Local Government Code ch. 233,
subch. D. Chapter 9 of the county code holds only this one regulation: burglar
and fire alarms share one permit system (Security, Fire, or Security & Fire
Alarm Permit, Sec 1). Written from the text in `data/derived/harris/text.jsonl`,
in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – the site, the holder, a permit, an alarm activation.
2. **The text, clause by clause** – who needs a permit (Secs 1, 2a, 2e, 2f, 4),
   the term (Sec 5a), fees (Secs 6a, 6b, 16e), the false alarm schedule
   (Secs 13a, 13b, 18), revocation grounds and waiting periods (Sec 14a), the
   hearing and appeal clocks (Secs 14b, 15b, 16c), reinstatement (Sec 16),
   the duties with numbers (Secs 3a, 5c, 7a, 8, 9, 10, 11, 17a, 19d, 20) and
   vehicle registration (Sec 21b).
3. **Statements and proofs**, including where the text is open or disagrees
   with itself or with the state statute it implements.

Money is in cents; periods in days, hours or months as each clause states them
(the text mixes all three and the units are kept rather than converted).

Findings stated as theorems rather than settled silently:
* Sec 5a's "12 month term from the date of issuance" that "shall expire on the
  last day of the twelfth month" is exactly twelve months only for a permit
  issued on the 1st; either reading of "twelfth month" is short or long for
  any other day (`twelfth_month_readings`).
* Sec 14a(4) sets a 6-month wait after a revoked *reinstatement* permit and a
  12-month wait for "circumstances other than excessive false alarms"; a first
  revocation for more than nine false alarms (Sec 14a(3)) falls in neither
  (`first_false_alarm_revocation_has_no_wait`), and a holder revoked for, say,
  late payment waits twice as long as a repeat false-alarm abuser
  (`non_alarm_wait_is_longer`).
* Sec 16a offers a reinstatement renewal permit only if the holder "failed to
  request a hearing"; Sec 16e makes it the only means of restoration. A holder
  who requested a hearing and lost has no route back to the same site unless
  ownership or possession changes (`hearing_forecloses_restoration`).
* Sec 14a(5)/(6) make an unrepaired system and (closing paragraph) a dishonored
  payment grounds on which a permit "may be revoked" (14a opening words) while
  Sec 11b says the permit "shall be revoked" (`repair_ground_may_and_shall`).
* Sec 8 requires payment within 45 days of *assessment*; Sec 14a(2) counts 45
  days from the Sheriff's *notice*. Missing the first is a violation of "any
  provision of these Rules", itself a ground under 14a(1), so the notice-based
  grace of 14a(2) can be bypassed (`s8_breach_before_s14a2_clock`).
* Sec 14b gives 10 days to request a hearing; Sec 16c gives 10 *working* days
  (`denial_windows_use_different_days`). Sec 14b also defines "receipt" of a
  certified mailing as ten days after mailing, but of an e-mail as the day it
  was sent, so the e-mailed holder has half the time (`email_halves_the_window`).
* Sec 2f treats only *false* alarms from an undisclosed feature as unpermitted;
  Sec 18(2) charges $75 for any undisclosed feature "activated for any reason".
  The readings differ on a genuine alarm (`undisclosed_true_alarm_readings_differ`).
* Sec 16d says a reinstatement permit has no charge-free responses "in addition
  to those already used"; Sec 14a(3) says fees "shall be assessed for each false
  alarm" after reinstatement. They differ when a permit revoked on another
  ground had free alarms left (`unused_free_alarms_after_reinstatement`).
* Sec 6b exempts residential holders 65 or over from "permit fees"; whether the
  Sec 6a reinstatement renewal fee and the Sec 16e prorated fee are "permit
  fees" is not said (`seniorExemptCoversReinstatement` is a named choice).
* Against the state statute: LG § 233.092(a)(8) counts free false alarms
  "within the preceding 12-month period"; Sec 13a counts per permit term, so six
  false alarms in two months straddling a renewal are all free
  (`term_reset_vs_rolling_window`). LG § 233.093(b)(1) exempts only "emergency
  response systems managed by" licensed health care facilities; Sec 1 exempts
  every alarm system on their premises (`health_care_exemption_wider`).
  Sec 21b allows refusing vehicle registration while any amount is owed;
  Transportation Code § 502.010(a)(1), which it cites, speaks of a fine or fee
  "that is past due" (`registration_refusal_wider_than_502_010`).
* Cross-references: Sec 21b's "(Formerly Section 502.185)" is not in the corpus
  (checked by `#guard` below). Sec 19e cites "Texas Revised Civil Statute
  Article 4413, (29bb)", outside the corpus. Sec 16b's "Section 14(a)(4)" names
  two different waiting periods without saying which applies.
* Sec 11a(1) reads "within 72 hours; or, except for fire alarms." – the
  fire-alarm exception is attached to nothing; it is read here as barring
  deactivation (11a(2)) of fire alarms, a choice.
* Data note: the text of Sec 4 is printed in full and then again, verbatim, as
  Secs 4a, 4b and 4c.

Not modelled: the application contents beyond their numbers (Sec 3a), block
permitting (Secs 3f, 19a), the Sheriff's discretionary waivers and policies
(Secs 13f, 17c, 22c), hearing procedure (Sec 15), the "full costs" charge for
intentional activation (Secs 13a(2), 18(3)), whose amount the text leaves to
the facts, and confidentiality (Sec 19e). This is a reading aid, not legal
advice.
-/

namespace TxLaw.Harris.Rules.Alarms

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The alarm system features Sec 2e and Sec 3a(5) list ("Burglary Alarm, Fire
Alarm, EMS Alarm, Panic Alarm, and Robbery/Hold-up Alarm"). -/
inductive Feature where
  | burglary | fire | ems | panic | holdUp
  deriving DecidableEq, Repr

/-- The three kinds of Alarm Permit, Sec 1. -/
inductive PermitKind where
  /-- Every feature "other than features that relate to the detection of fire or smoke". -/
  | security
  /-- "the fire and smoke features ... but not ... features ... that relate to other emergencies". -/
  | fire
  /-- Both. -/
  | securityAndFire
  deriving DecidableEq, Repr

/-- Where an alarm system is, for the scope clause of the Sec 1 definition of
Alarm System ("These Rules shall not apply to: ..."). -/
structure Site where
  /-- On the premises of a health care facility licensed by the Texas Department of Health. -/
  healthCareFacility : Bool := false
  /-- The system is an emergency response system managed by that facility
  (the narrower wording of LG § 233.093(b)(1)). -/
  managedByFacility : Bool := false
  /-- Installed on a motor vehicle. -/
  motorVehicle : Bool := false
  /-- Premises occupied by the United States, the State of Texas or Harris County. -/
  governmentPremises : Bool := false
  /-- Premises in an incorporated area within Harris County. -/
  incorporated : Bool := false
  /-- Residential (Secs 6a, 6b, 8(2) distinguish residential and nonresidential sites). -/
  residential : Bool := true
  deriving DecidableEq, Repr

/-- A permit on file with the Alarm Detail. -/
structure Permit where
  kind : PermitKind
  /-- Features indicated on the application on file (Secs 1, 2e, 2f). -/
  disclosed : List Feature
  /-- Valid and unrevoked (Secs 2a, 10(1), 13a). -/
  valid : Bool := true
  /-- The permit is a reinstatement renewal permit (Secs 14a(3), 16). -/
  reinstated : Bool := false
  deriving DecidableEq, Repr

/-- One activation of an alarm system to which a County law enforcement
official responds. -/
structure Activation where
  feature : Feature
  /-- Determined false by the Alarm Detail (Sec 13c) and not rebutted by
  substantial evidence (Secs 13b, 13e). -/
  isFalse : Bool
  /-- Activated "solely for the purpose of testing" with "reasonable
  precautions" (Secs 12a, 13b). -/
  testedWithPrecautions : Bool := false
  deriving DecidableEq, Repr

/-- A calendar date as a month index (months since some origin) and a day of
the month, `1 ≤ day ≤ 31`. The last day of a month is written as day 31
whatever the month's length; only order matters here. -/
structure Date where
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- Dates in order: `month * 32 + day`. -/
def Date.key (d : Date) : Nat := d.month * 32 + d.day

/-! ## 2. The text, clause by clause -/

/-! ### Who needs a permit -/

/-- Sec 1, Alarm System: "These Rules shall not apply to" health care
facilities' premises, motor vehicles, government premises, or incorporated
areas. -/
def rulesApply (s : Site) : Bool :=
  !(s.healthCareFacility || s.motorVehicle || s.governmentPremises || s.incorporated)

/-- LG § 233.093(b): the same scope in the state statute, whose health care
exemption reaches only "emergency response systems managed by" the facility. -/
def stateSubchapterApplies (s : Site) : Bool :=
  !((s.healthCareFacility && s.managedByFacility) || s.motorVehicle || s.governmentPremises
    || s.incorporated)

/-- Sec 1, the three permit kinds: which features each authorizes. -/
def PermitKind.covers : PermitKind → Feature → Bool
  | .security, f => f != .fire
  | .fire, f => f == .fire
  | .securityAndFire, _ => true

/-- Secs 2a, 2f, 10(1): a feature is validly permitted only if the permit is
valid and unrevoked, of a kind that covers it, and the feature is on the
application on file. -/
def Permit.permits (p : Permit) (f : Feature) : Bool :=
  p.valid && p.kind.covers f && p.disclosed.contains f

/-- Sec 2a: no one may operate an alarm system in unincorporated Harris County
unless each feature it is equipped with is permitted. -/
def mayOperate (s : Site) (p : Option Permit) (equipped : List Feature) : Bool :=
  !rulesApply s || match p with
    | none => equipped.isEmpty
    | some p => equipped.all p.permits

/-- Secs 2e, 4a, 4c: one permit per alarm site; each apartment unit with an
alarm is a separate site, and so is each office or common area of the complex
with an alarm. -/
def apartmentPermitsNeeded (alarmedUnits alarmedOfficesOrCommonAreas : Nat) : Nat :=
  alarmedUnits + alarmedOfficesOrCommonAreas

/-! ### Term (Sec 5a) -/

/-- Sec 5a, reading A: the month of issuance is the first month, so the permit
expires on the last day of the eleventh month after it. -/
def expiryA (issued : Date) : Date := ⟨issued.month + 11, 31⟩

/-- Sec 5a, reading B: "the twelfth month" is the twelfth month after the month
of issuance. -/
def expiryB (issued : Date) : Date := ⟨issued.month + 12, 31⟩

/-- The last day of a period of exactly 12 months from issuance (Sec 1, Permit:
"valid for 12 months from the date of issuance"): the day before the first
anniversary. -/
def lastDayOfTwelveMonths (issued : Date) : Date :=
  if issued.day ≤ 1 then ⟨issued.month + 11, 31⟩ else ⟨issued.month + 12, issued.day - 1⟩

/-- Sec 5a: "The beginning for each renewal permit term shall be on the first
day of the month following expiration." -/
def renewalStart (expiry : Date) : Date := ⟨expiry.month + 1, 1⟩

/-! ### Permit fees (Secs 6a, 6b, 16e) -/

/-- Sec 6a: new permit, residential or nonresidential, $35.00 for one term. -/
def newPermitFee : Nat := 35_00
/-- Sec 6a: renewal, $10.00 "for each renewal term". -/
def renewalFeePerTerm : Nat := 10_00
/-- Sec 6a: reinstatement renewal, $50.00. -/
def reinstatementFee : Nat := 50_00

/-- Sec 6b: "Permit fees for residential alarm sites shall not be required of
permit holders who are at least 65 years of age." -/
def seniorExempt (s : Site) (age : Nat) : Bool := s.residential && 65 ≤ age

/-- Choice: whether the Sec 6b exemption reaches the reinstatement renewal fee.
Sec 6a lists it among the permit fees, so it is taken to; the text does not say. -/
def seniorExemptCoversReinstatement : Bool := true

/-- What a holder pays for a new permit. -/
def newFee (s : Site) (age : Nat) : Nat := if seniorExempt s age then 0 else newPermitFee

/-- What a holder pays to renew for `terms` renewal terms at once (Sec 6a: "The
Alarm Detail may issue renewal permits for one or more renewal terms"). -/
def renewalFee (s : Site) (age terms : Nat) : Nat :=
  if seniorExempt s age then 0 else renewalFeePerTerm * terms

/-- What a holder pays for a reinstatement renewal permit. -/
def reinstateFee (s : Site) (age : Nat) : Nat :=
  if seniorExempt s age && seniorExemptCoversReinstatement then 0 else reinstatementFee

/-- Sec 16e: "a prorated payment of the $10.00 permit renewal fee, based on the
remaining months before the next full permit renewal date". Rounding is not
stated; cents are rounded down here (a choice). -/
def proratedRenewal (monthsRemaining : Nat) : Nat := renewalFeePerTerm * monthsRemaining / 12

/-! ### Response fees (Secs 13a, 13b, 18, 2f) -/

/-- Sec 13a(1): $75.00 for each false alarm. -/
def falseAlarmFee : Nat := 75_00
/-- Sec 13a(1): "a maximum of three false alarms during a permit period without
being assessed a charge". -/
def freeFalseAlarms : Nat := 3
/-- Sec 18(2): $75.00 "for each true or false alarm" without a valid permit. -/
def unpermittedAlarmFee : Nat := 75_00

/-- Secs 13a, 13b: the fee for one false alarm at a validly permitted feature,
given how many false alarms came before it in the term. After a reinstatement
renewal permit, Sec 14a(3): "false alarm fees ... shall be assessed for each
false alarm during the remainder of such permit term". -/
def permittedFee (p : Permit) (a : Activation) (priorFalse : Nat) : Nat :=
  if !a.isFalse || a.testedWithPrecautions then 0
  else if p.reinstated then falseAlarmFee
  else if priorFalse < freeFalseAlarms then 0
  else falseAlarmFee

/-- Sec 18(2): no valid permit for the feature (including, per Sec 18(2) and
Sec 2f, a feature "not duly noted upon the alarm application of record"):
$75.00 for each alarm "activated for any reason". -/
def responseFee (p : Option Permit) (a : Activation) (priorFalse : Nat) : Nat :=
  match p with
  | some p => if p.permits a.feature then permittedFee p a priorFalse else unpermittedAlarmFee
  | none => unpermittedAlarmFee

/-- Sec 2f alone: only *false* alarms from an undisclosed feature count as
unpermitted. -/
def responseFee2f (p : Permit) (a : Activation) (priorFalse : Nat) : Nat :=
  if p.permits a.feature then permittedFee p a priorFalse
  else if a.isFalse then unpermittedAlarmFee else 0

/-- Total Sec 13a fees for `n` false alarms in one ordinary (not reinstated)
permit term. -/
def termFees (n : Nat) : Nat := falseAlarmFee * (n - freeFalseAlarms)

/-- LG § 233.092(a)(8): free responses counted "within the preceding 12-month
period" – the fee for one false alarm given the number in the 12 months before. -/
def rollingFee (priorIn12Months : Nat) : Nat :=
  if priorIn12Months < freeFalseAlarms then 0 else falseAlarmFee

/-- LG § 233.092(c): the state cap, "shall not exceed $75 per false alarm above
the number of free responses". -/
def stateFeeCap : Nat := 75_00

/-! ### Revocation (Sec 14a) -/

/-- The grounds of Sec 14a, by kind (the printed list is unnumbered in the
source; the numbering used in comments counts its paragraphs). -/
structure Grounds where
  /-- 14a(1): violated LG ch. 233 subch. D, any provision of these Rules, or an order. -/
  violation : Bool := false
  /-- 14a(2): days since the Sheriff mailed or e-mailed notice that amounts are due,
  if still unpaid. -/
  daysSinceUnpaidNotice : Option Nat := none
  /-- 14a(3): false alarms this term. -/
  falseAlarmsThisTerm : Nat := 0
  /-- 14a(4): false alarms since a reinstatement renewal permit was issued, if one was. -/
  falseSinceReinstatement : Option Nat := none
  /-- 14a(6) and Sec 11b: no evidence of repair or deactivation within 72 hours. -/
  notRepaired : Bool := false
  /-- 14a(7): required alarm abuser class not attended before the term expired. -/
  missedAbuserClass : Bool := false
  /-- 14a(8): not renewed before expiration. -/
  notRenewed : Bool := false
  /-- 14a(9): incomplete or inaccurate application, or failure to update under Sec 7. -/
  badInformation : Bool := false
  /-- Closing paragraph: a check or card payment dishonored or charged back. -/
  dishonored : Bool := false
  deriving DecidableEq, Repr

/-- Sec 14a(2): 45 days from the notice. -/
def paymentNoticeDays : Nat := 45
/-- Sec 14a(3): "more than nine false alarms, including the first three
charge-free false alarms". -/
def revocableFalseAlarms : Nat := 9
/-- Sec 14a(4): "three or more false alarms subsequent to a reinstatement renewal permit". -/
def reinstatedRevocableFalseAlarms : Nat := 3

/-- Sec 14a: "An alarm system permit may be revoked upon the occurrence of one
or more of the following". -/
def mayRevoke (g : Grounds) : Bool :=
  g.violation
  || (match g.daysSinceUnpaidNotice with | some d => paymentNoticeDays < d | none => false)
  || revocableFalseAlarms < g.falseAlarmsThisTerm
  || (match g.falseSinceReinstatement with
      | some n => reinstatedRevocableFalseAlarms ≤ n | none => false)
  || g.notRepaired || g.missedAbuserClass || g.notRenewed || g.badInformation || g.dishonored

/-- Grounds on which other clauses say the permit "shall be revoked": Sec 11b
(no repair or deactivation in 72 hours), Sec 14a's closing paragraph
(dishonored payment, "Notwithstanding other provisions"), and Sec 5c's
statement that a permit not renewed "shall be revoked". -/
def mustRevoke (g : Grounds) : Bool := g.notRepaired || g.dishonored || g.notRenewed

/-- Why a permit was revoked, for the Sec 14a(4) waiting periods. -/
inductive Cause where
  /-- Three or more false alarms after a reinstatement renewal permit (14a(4) first sentence). -/
  | falseAlarmsAfterReinstatement
  /-- More than nine false alarms in an ordinary term (14a(3)). -/
  | falseAlarmsFirstTime
  /-- "circumstances other than excessive false alarms" (14a(4) last sentence). -/
  | other
  deriving DecidableEq, Repr

/-- Sec 14a(4): the months during which the holder "may not apply for issuance
of a reinstatement renewal permit". The text gives none for a first revocation
for excessive false alarms; that is `0` here. Sec 14a(5) lets the Administrator
reduce the 12-month period for good cause; not modelled. -/
def waitMonths : Cause → Nat
  | .falseAlarmsAfterReinstatement => 6
  | .falseAlarmsFirstTime => 0
  | .other => 12

/-! ### Payment clocks (Secs 8(3), 14a(2)) -/

/-- Sec 8(3): pay "within 45 days of assessment". -/
def paymentDaysFromAssessment : Nat := 45

/-- Sec 8(3) is breached on `day` if the amount assessed on `assessed` is unpaid. -/
def s8Breached (assessed day : Nat) : Bool := assessed + paymentDaysFromAssessment < day

/-- Sec 14a(2) is met on `day` if notice of the amount was mailed on `noticed`. -/
def s14a2Met (noticed day : Nat) : Bool := noticed + paymentNoticeDays < day

/-! ### Hearing and appeal clocks (Secs 14b, 15b, 16c) -/

/-- How notice of revocation or denial was sent (Sec 14b). -/
inductive Delivery where
  | certifiedMail | email
  deriving DecidableEq, Repr

/-- Sec 14b(4): "Receipt of notice is defined as ten (10) days from the date of
the certified mailing ..., or date of electronic record indicating an e-mail
notice was successfully sent." Days from sending to deemed receipt. -/
def deemedReceiptDays : Delivery → Nat
  | .certifiedMail => 10
  | .email => 0

/-- Sec 14b(4): the request "must be received ... within ten (10) days of
receipt of the notice". -/
def requestDaysAfterReceipt : Nat := 10

/-- Days from sending the notice to the last day the hearing request may arrive. -/
def requestDeadline (d : Delivery) : Nat := deemedReceiptDays d + requestDaysAfterReceipt

/-- Sec 14b(5): the hearing is scheduled "within thirty (30) days" of the request. -/
def hearingDays : Nat := 30
/-- Secs 14b(7), 15b(6): appeal to court within 10 days of the decision. -/
def appealDays : Nat := 10

/-- Whether a window counts calendar or working days. -/
inductive DayKind where
  | calendar | working
  deriving DecidableEq, Repr

/-- Sec 14b(4): the window to request a hearing after revocation or denial. -/
def revocationRequestWindow : Nat × DayKind := (10, .calendar)
/-- Sec 16c: after a reinstatement renewal permit is denied, "within 10 working
days of the date of notice of denial". -/
def reinstatementDenialWindow : Nat × DayKind := (10, .working)

/-! ### Reinstatement (Sec 16) -/

/-- What Secs 16a and 16e ask about a revoked holder. -/
structure Revoked where
  /-- A hearing was requested under Sec 14b. -/
  requestedHearing : Bool
  /-- "the cause of the excessive false alarms ... has been corrected". -/
  causeCorrected : Bool := true
  /-- All amounts owed to Harris County paid. -/
  allPaid : Bool := true
  /-- Months since revocation (or since the hearing officer's denial, Sec 16b). -/
  monthsSince : Nat := 0
  cause : Cause := .other
  /-- Ownership or possessory rights changed since the last application (Sec 16e). -/
  possessionChanged : Bool := false
  deriving DecidableEq, Repr

/-- Sec 16a with the Sec 14a(4) wait: a reinstatement renewal permit "may be
issued if the permit holder has failed to request a hearing". -/
def mayReinstate (r : Revoked) : Bool :=
  !r.requestedHearing && r.causeCorrected && r.allPaid && waitMonths r.cause ≤ r.monthsSince

/-- Sec 16e: the reinstatement renewal permit is "the only means of
restoration", except that a new permit is needed (and so available) when
ownership or possession has changed. -/
def restorationPossible (r : Revoked) : Bool := mayReinstate r || r.possessionChanged

/-- Sec 16d, read literally: free false alarms left on a reinstatement permit
are those not "already used during that period". -/
def freeLeft16d (usedBeforeRevocation : Nat) : Nat := freeFalseAlarms - usedBeforeRevocation

/-- Sec 14a(3) second sentence: after reinstatement, fees "for each false alarm". -/
def freeLeft14a3 (_usedBeforeRevocation : Nat) : Nat := 0

/-! ### Duties with numbers -/

/-- Secs 3a(7), 8(1), 9: come to the alarm site "within one hour" of a request
(or immediately advise the estimated arrival time). In minutes. -/
def responseMinutes3a : Nat := 60
def responseMinutes8 : Nat := 60
def responseMinutes9 : Nat := 60

/-- Sec 5c: the Sheriff "shall attempt" at least 30 days' notice of expiration. -/
def expirationNoticeDays : Nat := 30
/-- Sec 7a: amend changed information within 30 days. -/
def amendDays : Nat := 30
/-- Secs 11a, 11b: repair, or deactivate and notify, within 72 hours. -/
def repairHours : Nat := 72
/-- Sec 10(3): an exterior audible alarm within 500 feet of a public roadway
needs a shutoff after at most 30 minutes. -/
def shutoffRoadwayFeet : Nat := 500
def shutoffMinutes : Nat := 30
/-- Sec 17a: the alarm abuser class is "not less than a two hour class". In minutes. -/
def abuserClassMinutes : Nat := 120
/-- Sec 20(2): notify the holder within 24 hours, "not to include weekends and holidays". -/
def holderNoticeHours : Nat := 24
/-- Sec 20(3): records "retained for at least two years". In years. -/
def recordYears : Nat := 2
/-- Sec 20(4): test equipment "at least one time in every 12 month period". -/
def testIntervalMonths : Nat := 12
/-- Sec 20(4): correct an unsatisfactory result "not to exceed seven days". -/
def correctionDays : Nat := 7

/-- Sec 10(3): does the system need a 30-minute shutoff? "within 500 feet" is
read as inclusive. -/
def needsShutoff (audibleOutside : Bool) (feetToRoadway : Nat) : Bool :=
  audibleOutside && feetToRoadway ≤ shutoffRoadwayFeet

/-- Sec 10(3) and Sec 1 (Thirty-minute Shutoff): complies if no shutoff is
needed or it stops the signal within 30 minutes. -/
def shutoffComplies (audibleOutside : Bool) (feetToRoadway minutesToShutoff : Nat) : Bool :=
  !needsShutoff audibleOutside feetToRoadway || minutesToShutoff ≤ shutoffMinutes

/-- Sec 19d: the installer's information is due "not earlier than 20 days prior
to the date of installation ... nor later than 48 hours after". Times in hours
from a common origin. -/
def installInfoTimely (installedAt filedAt : Nat) : Bool :=
  installedAt ≤ filedAt + 20 * 24 && filedAt ≤ installedAt + 48

/-- Sec 11a, with the dangling "except for fire alarms" read as barring
deactivation instead of repair for a fire alarm (a choice). -/
def mayDeactivateInsteadOfRepair (f : Feature) : Bool := f != .fire

/-! ### Vehicle registration (Sec 21b) -/

/-- Sec 21b: registration "may be refused until all fines, fees, charges, costs
and/or court judgments ... are paid in full". -/
def countyMayRefuseRegistration (owed : Nat) (_pastDue : Bool) : Bool := 0 < owed

/-- Transportation Code § 502.010(a)(1): the owner "owes the county money for a
fine, fee, or tax that is past due". -/
def stateMayRefuseRegistration (owed : Nat) (pastDue : Bool) : Bool := 0 < owed && pastDue

/-- Sec 21a: a violation is a Class C misdemeanor (as LG § 233.096(b)). -/
def offenseGrade : Grade := .classC

/-! ## 3. Statements and proofs -/

/-- The three permit kinds partition the features: Security and Fire Alarm
Permits cover complementary sets, and the combined permit covers their union. -/
theorem kinds_partition (f : Feature) :
    PermitKind.security.covers f = !PermitKind.fire.covers f
    ∧ PermitKind.securityAndFire.covers f = (PermitKind.security.covers f || PermitKind.fire.covers f) := by
  cases f <;> decide

/-- Outside the Rules' scope no permit is ever needed. -/
theorem out_of_scope_needs_nothing (s : Site) (h : rulesApply s = false) (fs : List Feature) :
    mayOperate s none fs = true := by
  simp [mayOperate, h]

/-- In scope, a system equipped with any feature cannot run without a permit. -/
theorem no_permit_no_operation (s : Site) (h : rulesApply s = true) (f : Feature)
    (fs : List Feature) : mayOperate s none (f :: fs) = false := by
  simp [mayOperate, h]

/-- Sec 2f: a valid Security & Fire permit still does not permit a feature
missing from the application. -/
theorem undisclosed_never_permitted (p : Permit) (f : Feature) (h : p.disclosed.contains f = false) :
    p.permits f = false := by
  unfold Permit.permits; rw [h]; simp

/-- **Health care exemption.** The county exempts every alarm system on a
licensed health care facility's premises; LG § 233.093(b)(1) only systems the
facility manages. A shop's burglar alarm on hospital premises is outside the
county Rules but inside the state subchapter. -/
theorem health_care_exemption_wider :
    let s : Site := { healthCareFacility := true, managedByFacility := false }
    rulesApply s = false ∧ stateSubchapterApplies s = true := by decide

/-- The county's scope is never wider than the state's. -/
theorem county_scope_within_state (s : Site) (h : rulesApply s = true) :
    stateSubchapterApplies s = true := by
  simp [rulesApply, stateSubchapterApplies] at *
  simp [h]

/-- Apartment permits add up unit by unit (Secs 4a, 4c). -/
theorem apartment_permits_additive (u c : Nat) :
    apartmentPermitsNeeded (u + 1) c = apartmentPermitsNeeded u c + 1 := by
  simp [apartmentPermitsNeeded]; omega

/-- **Sec 5a's "twelfth month".** Reading A never runs past the 12-month mark
and reaches it only for a permit issued on the 1st; reading B always runs
past it. -/
theorem twelfth_month_readings (d : Date) (h1 : 1 ≤ d.day) (h31 : d.day ≤ 31) :
    (expiryA d).key ≤ (lastDayOfTwelveMonths d).key
    ∧ ((expiryA d).key = (lastDayOfTwelveMonths d).key ↔ d.day = 1)
    ∧ (lastDayOfTwelveMonths d).key < (expiryB d).key := by
  unfold expiryA expiryB lastDayOfTwelveMonths Date.key
  by_cases hd : d.day ≤ 1
  · simp [hd]; omega
  · simp [hd]; omega

/-- A renewal term under reading A starts on the 1st of the month after the
twelfth month, so from the second term on every term is exactly 12 whole
months: the first renewal term ends twelve months after the first. -/
theorem renewal_terms_are_whole_months (d : Date) :
    (expiryA (renewalStart (expiryA d))).month = (expiryA d).month + 12 := by
  simp [expiryA, renewalStart]

/-- Sec 6b: a residential holder 65 or older pays nothing for a new permit or
any number of renewal terms; a nonresidential one pays in full. -/
theorem senior_residential_pays_nothing (age terms : Nat) (h : 65 ≤ age) :
    newFee {} age = 0 ∧ renewalFee {} age terms = 0
    ∧ newFee { residential := false } age = 35_00 := by
  simp [newFee, renewalFee, seniorExempt, h, newPermitFee]

/-- Fees: reinstatement costs five times a renewal and more than a new permit. -/
theorem fee_order : renewalFeePerTerm < newPermitFee ∧ newPermitFee < reinstatementFee
    ∧ reinstatementFee = 5 * renewalFeePerTerm := by decide

/-- Sec 16e: a prorated renewal never exceeds the full $10.00 for up to twelve months. -/
theorem prorated_le_full (m : Nat) (h : m ≤ 12) : proratedRenewal m ≤ renewalFeePerTerm := by
  unfold proratedRenewal renewalFeePerTerm
  exact Nat.div_le_of_le_mul (by omega)

/-- Sec 13a: the first three false alarms of an ordinary term are free; every
later one is $75. -/
theorem free_then_seventy_five (p : Permit) (hp : p.reinstated = false) (a : Activation)
    (hf : a.isFalse = true) (ht : a.testedWithPrecautions = false) (k : Nat) :
    permittedFee p a k = if k < 3 then 0 else 75_00 := by
  by_cases hk : k < 3 <;> simp [permittedFee, hp, hf, ht, freeFalseAlarms, falseAlarmFee, hk]

/-- Genuine alarms are free for a permitted feature, whatever the count (Sec 13a opening). -/
theorem genuine_alarm_free (p : Permit) (a : Activation) (h : a.isFalse = false) (k : Nat) :
    permittedFee p a k = 0 := by
  simp [permittedFee, h]

/-- Total false alarm fees never go down as false alarms mount. -/
theorem termFees_monotone (m n : Nat) (h : m ≤ n) : termFees m ≤ termFees n := by
  unfold termFees; exact Nat.mul_le_mul_left _ (by omega)

/-- No fee the county charges for a single alarm exceeds the LG § 233.092(c) cap. -/
theorem fee_within_state_cap (p : Option Permit) (a : Activation) (k : Nat) :
    responseFee p a k ≤ stateFeeCap := by
  unfold responseFee permittedFee stateFeeCap falseAlarmFee unpermittedAlarmFee
  split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- The most a holder can owe in Sec 13a fees before the term's false alarms
become a ground for revocation: nine false alarms, $450. -/
theorem fees_at_revocation_threshold :
    termFees revocableFalseAlarms = 450_00 ∧ termFees (revocableFalseAlarms + 1) = 525_00 := by decide

/-- **Undisclosed features.** On a genuine alarm from a feature missing from the
application, Sec 18(2) charges $75; Sec 2f alone charges nothing. -/
theorem undisclosed_true_alarm_readings_differ :
    let p : Permit := { kind := .securityAndFire, disclosed := [.burglary] }
    let a : Activation := { feature := .panic, isFalse := false }
    responseFee (some p) a 0 = 75_00 ∧ responseFee2f p a 0 = 0 := by decide

/-- On a false alarm the two readings agree. -/
theorem undisclosed_false_alarm_readings_agree (p : Permit) (a : Activation) (k : Nat)
    (h : a.isFalse = true) : responseFee (some p) a k = responseFee2f p a k := by
  simp [responseFee, responseFee2f, h]

/-- **Term reset against a rolling window.** Three false alarms at the end of
one term and three at the start of the next are all free under Sec 13a; under
LG § 233.092(a)(8)'s "preceding 12-month period" the last three would cost $75 each. -/
theorem term_reset_vs_rolling_window :
    termFees 3 + termFees 3 = 0 ∧ rollingFee 3 + rollingFee 4 + rollingFee 5 = 225_00 := by decide

/-- Sec 14a(3) counts strictly: nine false alarms alone are not a ground, ten are. -/
theorem ten_false_alarms_revocable :
    mayRevoke { falseAlarmsThisTerm := 9 } = false ∧ mayRevoke { falseAlarmsThisTerm := 10 } = true := by
  decide

/-- Every ground on which a clause says "shall be revoked" is a ground on which
Sec 14a says "may be revoked": the text uses both words for the same events. -/
theorem repair_ground_may_and_shall (g : Grounds) (h : mustRevoke g = true) : mayRevoke g = true := by
  simp only [mustRevoke, Bool.or_eq_true] at h
  simp only [mayRevoke, Bool.or_eq_true]
  rcases h with (h | h) | h <;> simp [h]

/-- **Payment clocks.** If notice goes out on day 30 after an assessment on day
0, the holder is in breach of Sec 8(3) on day 46 – a Sec 14a(1) ground – though
the Sec 14a(2) clock has 29 days to run. -/
theorem s8_breach_before_s14a2_clock :
    s8Breached 0 46 = true ∧ s14a2Met 30 46 = false
    ∧ mayRevoke { violation := s8Breached 0 46, daysSinceUnpaidNotice := some 16 } = true := by
  decide

/-- When the notice goes out the day of assessment the two clocks coincide. -/
theorem payment_clocks_agree_same_day (a d : Nat) : s8Breached a d = s14a2Met a d := by
  unfold s8Breached s14a2Met paymentDaysFromAssessment paymentNoticeDays; rfl

/-- **Waiting periods.** A first revocation for excessive false alarms carries
no waiting period at all. -/
theorem first_false_alarm_revocation_has_no_wait (r : Revoked) (h : r.cause = .falseAlarmsFirstTime)
    (hh : r.requestedHearing = false) (hc : r.causeCorrected = true) (hp : r.allPaid = true) :
    mayReinstate r = true := by
  simp [mayReinstate, h, hh, hc, hp, waitMonths]

/-- Revocation on any non-false-alarm ground waits twice as long as a repeat
false-alarm revocation after reinstatement. -/
theorem non_alarm_wait_is_longer :
    waitMonths .other = 2 * waitMonths .falseAlarmsAfterReinstatement := by decide

/-- **No way back after a hearing.** Sec 16a requires that no hearing was
requested and Sec 16e makes reinstatement the only route; so a holder who asked
for a hearing and lost cannot restore the permit for the same site while
possession is unchanged. -/
theorem hearing_forecloses_restoration (r : Revoked) (h : r.requestedHearing = true)
    (hp : r.possessionChanged = false) : restorationPossible r = false := by
  simp [restorationPossible, mayReinstate, h, hp]

/-- **Unused free alarms.** A permit revoked for non-renewal after one false
alarm: Sec 16d leaves two free alarms on the reinstatement permit, Sec 14a(3)
none. -/
theorem unused_free_alarms_after_reinstatement : freeLeft16d 1 = 2 ∧ freeLeft14a3 1 = 0 := by decide

/-- After a revocation for more than nine false alarms the readings agree:
both leave nothing free. -/
theorem readings_agree_after_alarm_revocation (used : Nat) (h : 3 ≤ used) :
    freeLeft16d used = freeLeft14a3 used := by
  simp [freeLeft16d, freeLeft14a3, freeFalseAlarms]; omega

/-- Sec 14b: an e-mailed holder has 10 days to get a hearing request in, a
holder notified by certified mail 20. -/
theorem email_halves_the_window :
    2 * requestDeadline .email = requestDeadline .certifiedMail := by decide

/-- From the mailing of a revocation notice to the hearing, at most 50 days:
20 to request and 30 to schedule; the appeal window then adds 10 from the decision. -/
theorem notice_to_hearing_at_most_50 :
    requestDeadline .certifiedMail + hearingDays = 50 ∧ appealDays = 10 := by decide

/-- Sec 16c counts working days where Sec 14b counts calendar days. -/
theorem denial_windows_use_different_days :
    revocationRequestWindow.1 = reinstatementDenialWindow.1
    ∧ revocationRequestWindow ≠ reinstatementDenialWindow := by decide

/-- The one-hour response duty is stated three times (Secs 3a, 8, 9), consistently. -/
theorem response_hour_consistent :
    responseMinutes3a = responseMinutes8 ∧ responseMinutes8 = responseMinutes9 := ⟨rfl, rfl⟩

/-- Sec 19d: the window for the installer's information is 22 days long. -/
theorem install_window_is_22_days (i : Nat) :
    installInfoTimely (i + 20 * 24) i = true ∧ installInfoTimely i (i + 48) = true
    ∧ installInfoTimely i (i + 49) = false := by
  simp [installInfoTimely]; omega

/-- Sec 10(3): a siren set back more than 500 feet from any public roadway needs
no shutoff at all. -/
theorem far_from_road_no_shutoff (feet minutes : Nat) (h : 500 < feet) :
    shutoffComplies true feet minutes = true := by
  have : ¬ feet ≤ 500 := by omega
  simp [shutoffComplies, needsShutoff, shutoffRoadwayFeet, this]

/-- **Vehicle registration.** Sec 21b would allow refusal for an amount still
within its 45-day payment window; Transportation Code § 502.010(a)(1), which it
cites, reaches only amounts past due. -/
theorem registration_refusal_wider_than_502_010 :
    countyMayRefuseRegistration 75_00 false = true
    ∧ stateMayRefuseRegistration 75_00 false = false := by decide

/-- Wherever the state allows refusal, the county text does too. -/
theorem state_refusal_within_county (owed : Nat) (pd : Bool)
    (h : stateMayRefuseRegistration owed pd = true) : countyMayRefuseRegistration owed pd = true := by
  simp [stateMayRefuseRegistration, countyMayRefuseRegistration] at *
  exact h.1

/-- Sec 21a: the criminal fine for a violation is at most $500, under seven
false alarm fees. -/
theorem class_c_fine_vs_fees : maxFine offenseGrade * 100 = 500_00
    ∧ termFees 9 < maxFine offenseGrade * 100 ∧ maxFine offenseGrade * 100 < termFees 10 := by
  decide

/-! ### Worked cases -/

-- A homeowner with a burglar and fire system on a Security & Fire permit listing both: may operate.
example : mayOperate {} (some { kind := .securityAndFire, disclosed := [.burglary, .fire] })
    [.burglary, .fire] = true := by decide
-- The same system on a Security Alarm Permit: the fire feature is not permitted.
example : mayOperate {} (some { kind := .security, disclosed := [.burglary, .fire] })
    [.burglary, .fire] = false := by decide
-- A store inside the city limits needs no county permit.
example : mayOperate { incorporated := true, residential := false } none [.burglary] = true := by decide
-- A 40-unit complex with 12 alarmed units and an alarmed leasing office: 13 permits.
example : apartmentPermitsNeeded 12 1 = 13 := by decide
-- Issued March 15 (month index 2, January = 0): reading A expires at the end of month 13,
-- February of the next year, and the renewal term starts March 1.
example : expiryA ⟨2, 15⟩ = ⟨13, 31⟩ ∧ renewalStart (expiryA ⟨2, 15⟩) = ⟨14, 1⟩ := by decide
-- Fourth false alarm of the term: $75; second: free; a genuine burglary: free.
example : responseFee (some { kind := .security, disclosed := [.burglary] })
    { feature := .burglary, isFalse := true } 3 = 75_00 := by decide
example : responseFee (some { kind := .security, disclosed := [.burglary] })
    { feature := .burglary, isFalse := true } 1 = 0 := by decide
-- A test with reasonable precautions: free even as the tenth.
example : responseFee (some { kind := .security, disclosed := [.burglary] })
    { feature := .burglary, isFalse := true, testedWithPrecautions := true } 9 = 0 := by decide
-- After reinstatement, the first false alarm already costs $75.
example : responseFee (some { kind := .security, disclosed := [.burglary], reinstated := true })
    { feature := .burglary, isFalse := true } 0 = 75_00 := by decide
-- No permit at all: even a real robbery alarm is $75.
example : responseFee none { feature := .holdUp, isFalse := false } 0 = 75_00 := by decide
-- Twelve false alarms in a term: $675 in fees and a ground for revocation.
example : termFees 12 = 675_00 ∧ mayRevoke { falseAlarmsThisTerm := 12 } = true := by decide
-- Revoked for late payment, no hearing, paid up: may reapply after 12 months, not after 11.
example : mayReinstate { requestedHearing := false, monthsSince := 12 } = true
    ∧ mayReinstate { requestedHearing := false, monthsSince := 11 } = false := by decide
-- A 70-year-old homeowner renewing for three terms pays nothing; a business pays $30.
example : renewalFee {} 70 3 = 0 ∧ renewalFee { residential := false } 70 3 = 30_00 := by decide
-- Expired reinstatement with six months left before renewal: $5.00 prorated.
example : proratedRenewal 6 = 5_00 := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(9, "Sec_1_Definitions"),
   (9, "Sec_2a_Permit_Required"),
   (9, "Sec_2e_One_Permit_For_Each_Site"),
   (9, "Sec_2f_Undisclosed_Alarm_Features"),
   (9, "Sec_3a_Information_Required_For_Application"),
   (9, "Sec_4_Alarm_Systems_In_Apartment_Complexes"),
   (9, "Sec_4a_Apartment_Units"),
   (9, "Sec_4c_Owners_And_Property_Managers"),
   (9, "Sec_5a_Twelve_Month_Terms"),
   (9, "Sec_5c_Notice_Of_Expiration_Date"),
   (9, "6a_New_Permits"),
   (9, "6b_Exemption"),
   (9, "7a_New_Information"),
   (9, "Sec_8_Duties_Of_Permit_Holder"),
   (9, "Sec_9_Duty_Of_Permit_Holder_To_Provide_Access_And_Assistance"),
   (9, "Sec_10_Requirements_For_Operation_Of_Alarm_Systems;_Prohibitions"),
   (9, "11a_Malfunctioning_Systems"),
   (9, "11b_Failure_To_Repair"),
   (9, "Sec_12a_Activating_An_Alarm"),
   (9, "Sec_13a_False_Alarms"),
   (9, "Sec_13b_Substantial_Evidence"),
   (9, "Sec_13e_Burden_Of_Proof"),
   (9, "Sec_14a_Reasons_For_Revocation"),
   (9, "Sec_14b_Notice_Of_Revocation"),
   (9, "Sec_15b_Hearing_Rules"),
   (9, "Sec_16a_Reinstatement_Renewal_Permit"),
   (9, "Sec_16b_Two_Revocations_In_Permit_Term"),
   (9, "Sec_16c_Hearing"),
   (9, "Sec_16d_Original_Permit_Date"),
   (9, "Sec_16e_Exclusive_Means_Of_Restoration"),
   (9, "Sec_17a_Two_Hour_Minimum"),
   (9, "Sec_18_Operating_An_Alarm_System_Without_A_Valid_Permit"),
   (9, "Sec_19d_Time_For_Providing_Information"),
   (9, "Sec_19e_Confidential_Information"),
   (9, "Sec_20_Operation_Of_Central_Station_Or_Answering_Service"),
   (9, "Sec_21a_Class_C_Misdemeanor"),
   (9, "Sec_21b_Vehicle_Registration")]

#guard countyCitesExist countyCites

/-- State sections the Rules rest on or cite. -/
def cites : List (Code × String) :=
  [(.LG, "233.092"), (.LG, "233.093"), (.LG, "233.096"), (.TN, "502.010"), (.PE, "42.06"),
   (.PE, "12.23")]

#guard citesExist cites

-- Sec 21b's "(Formerly Section 502.185)" is not in the corpus's Transportation Code.
#guard !citesExist [(.TN, "502.185")]

end TxLaw.Harris.Rules.Alarms
