import TxLaw.Rules.Core
import TxLaw.Rules.CP.AppellateJurisdiction

/-!
# Civil Practice and Remedies Code: arbitration appeals, vacatur, referral to ADR

§§ 51.016, 154.021, 154.022, 171.088 and 171.098, from the official text,
current through 2025.

**Modelled.**
* § 51.016: the appeal in a matter subject to the Federal Arbitration Act (§ 1);
* § 171.088: the grounds for vacating an award, the two 90-day periods and when
  a court that refuses to vacate must confirm (§ 2);
* § 171.098(a): which judgments and orders under Chapter 171 may be appealed
  (§ 3);
* §§ 154.021 and 154.022: referral of a pending dispute to alternative dispute
  resolution, the Federal Arbitration Act limit on mediation, and the 10-day
  objection (§ 4).

The 90th and 10th days are extended past a Saturday, Sunday or legal holiday
under Gov't Code § 311.014(b), which CP § 1.002 applies to this code. The
holidays are an argument.

## Which day a rule reads

| change | applies by |
| --- | --- |
| § 51.016 (added 2009, S.B. 1650) | actions filed on or after, or pending on, Sept. 1, 2009; not the appeal of an interlocutory order in an action pending that day, if begun before it |
| § 51.016, the business court (2025, H.B. 40) | civil actions commenced on or after Sept. 1, 2024; in force Sept. 1, 2025 |
| § 154.021(c) (2009, H.B. 1083) | actions commenced on or after June 19, 2009 |

H.B. 40 also added "to the applicable court of appeals" to § 171.098(b), which
changes nothing computed here.

## Not modelled

* 9 U.S.C. § 16, which § 51.016 adopts. It is federal law and not in this
  corpus; whether a federal court of appeals could hear the appeal is a finding.
* § 171.098(b): the appeal goes "in the manner and to the same extent" as a
  civil appeal. That brings in the appellate rules and their deadlines.
* Modification of an award (§ 171.091), rehearing after vacatur (§ 171.089,
  read only for when one may be ordered) and judgment on the award
  (§ 171.092). § 171.090 (relief a court could not give) is no ground, and none
  is listed for it here.
* Whether a departure from §§ 171.043–171.047 happened, and whether the
  agreement allowed it: one finding. So too evident partiality, corruption,
  misconduct, sufficient cause, materiality, prejudice and "reasonable basis".
* Mandamus, and preemption by the Federal Arbitration Act.
* Other referral provisions with their own objections: Family Code § 153.0071
  (see `TxLaw.Rules.FA.AppealsAgreementsAndDivision`) and § 154.028 (expedited
  foreclosure). Appointment, qualification and conduct of the third party, and
  the effect of a settlement (§§ 154.051–154.073).

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.ArbitrationAppealsAndMediation

open TxLaw.Rules.CP.AppellateJurisdiction (TrialCourt)

def cites : List (Code × String) :=
  [(.CP, "51.016"), (.CP, "171.088"), (.CP, "171.098"), (.CP, "154.021"),
    (.CP, "154.022"), (.CP, "171.021"), (.CP, "171.023"), (.CP, "171.043"),
    (.CP, "171.044"), (.CP, "171.045"), (.CP, "171.046"), (.CP, "171.047"),
    (.CP, "171.087"), (.CP, "171.089"), (.CP, "154.023"), (.CP, "154.024"),
    (.CP, "154.025"), (.CP, "154.026"), (.CP, "154.027"), (.CP, "1.002"),
    (.GV, "311.014")]

#guard citesExist cites

/-- Gov't Code § 311.014(b): the last day of a period, moved past a Saturday,
Sunday or legal holiday. -/
def extended (holiday : Holidays) (last : Day) : Day :=
  last.rollPast fun d => isWeekend d || holiday d

/-! ## 1. § 51.016: appeal under the Federal Arbitration Act -/

structure FaaAppeal where
  /-- "In a matter subject to the Federal Arbitration Act". -/
  subjectToFAA : Bool
  /-- The court that signed the judgment or interlocutory order. -/
  court : TrialCourt
  /-- 9 U.S.C. § 16 would permit the appeal from a federal district court's
  order or decision of this kind. -/
  section16Permits : Bool
  /-- The day the action was filed. -/
  actionFiled : Day
  /-- The action was still pending on September 1, 2009. -/
  pendingWhenAdded : Bool := false
  /-- The day the appeal was initiated. -/
  appealed : Day
  deriving DecidableEq, Repr

/-- S.B. 1650 § 2(a): the change applies to "an action filed on or after the
effective date of this Act or pending on the effective date". § 2(b) leaves out
"the appeal of an interlocutory order" in a pending action "if the appeal of the
order is initiated before the effective date". No appeal begun before that day is
counted here, interlocutory or not, since the section was not yet in force. -/
def reachedBy51016 (a : FaaAppeal) : Bool :=
  decide (date 2009 9 1 ≤ a.appealed) &&
    (decide (date 2009 9 1 ≤ a.actionFiled) || a.pendingWhenAdded)

/-- "of a district court, a county court at law, a county court, or the
business court". A statutory probate court is not named
(`CaseLaw.statutoryProbateUnder51016`). The business court words were added by
H.B. 40: for civil actions commenced on or after September 1, 2024 (§ 72), and
not before the act took effect on September 1, 2025. -/
def courtNamed (a : FaaAppeal) : Bool :=
  match a.court with
  | .district | .countyAtLaw | .county => true
  | .business => decide (date 2024 9 1 ≤ a.actionFiled) && decide (date 2025 9 1 ≤ a.appealed)
  | .statutoryProbate | .justice => false

/-- § 51.016: "a person may take an appeal or writ of error to the court of
appeals ... under the same circumstances that an appeal from a federal district
court's order or decision would be permitted by 9 U.S.C. Section 16." -/
def appealable51016 (a : FaaAppeal) : Bool :=
  a.subjectToFAA && reachedBy51016 a && courtNamed a && a.section16Permits

def faaExample : FaaAppeal :=
  { subjectToFAA := true, court := .district, section16Permits := true,
    actionFiled := date 2026 1 5, appealed := date 2026 2 2 }

#guard appealable51016 faaExample
#guard !appealable51016 { faaExample with subjectToFAA := false }
#guard !appealable51016 { faaExample with section16Permits := false }
#guard !appealable51016 { faaExample with court := .statutoryProbate }
#guard !appealable51016 { faaExample with court := .justice }
#guard appealable51016 { faaExample with court := .business }
#guard !appealable51016 { faaExample with court := .business, actionFiled := date 2024 8 31 }
-- filed in 2008 and still pending: reached, unless the appeal was begun first
#guard appealable51016
  { faaExample with actionFiled := date 2008 5 1, pendingWhenAdded := true, appealed := date 2009 9 1 }
#guard !appealable51016
  { faaExample with actionFiled := date 2008 5 1, pendingWhenAdded := true, appealed := date 2009 8 31 }
#guard !appealable51016 { faaExample with actionFiled := date 2008 5 1 }

/-! ## 2. § 171.088: vacating an award -/

/-- The grounds of § 171.088(a), one per paragraph or subparagraph. -/
inductive Ground where
  /-- (a)(1) -/
  | corruptionFraudOrUndueMeans
  /-- (a)(2)(A) -/
  | evidentPartiality
  /-- (a)(2)(B) -/
  | arbitratorCorruption
  /-- (a)(2)(C) -/
  | misconduct
  /-- (a)(3)(A) -/
  | exceededPowers
  /-- (a)(3)(B) -/
  | refusedPostponement
  /-- (a)(3)(C) -/
  | refusedEvidence
  /-- (a)(3)(D) -/
  | hearingContrary
  /-- (a)(4) -/
  | noAgreement
  deriving DecidableEq, Repr

/-- How an arbitrator was appointed, which (a)(2)(A) turns on. -/
inductive Appointment where
  | neutral | notNeutral
  deriving DecidableEq, Repr

/-- The sections named in (a)(3)(D). -/
inductive HearingSection where
  | s171043 | s171044 | s171045 | s171046 | s171047
  deriving DecidableEq, Repr

/-- What happened, as § 171.088(a) asks about it. -/
structure Facts where
  /-- (a)(1): "the award was obtained by corruption, fraud, or other undue
  means". -/
  awardObtainedByCorruptionFraudOrUndueMeans : Bool := false
  /-- (a)(2): "the rights of a party were prejudiced by". -/
  partyRightsPrejudiced : Bool := false
  /-- (a)(2)(A): the appointment of an arbitrator who showed evident
  partiality, if one did. -/
  evidentlyPartialArbitrator : Option Appointment := none
  /-- (a)(2)(B). -/
  corruptionInArbitrator : Bool := false
  /-- (a)(2)(C): "misconduct or wilful misbehavior of an arbitrator". -/
  misconductOrWilfulMisbehavior : Bool := false
  /-- (a)(3)(A): the arbitrators decided a matter the parties did not submit. -/
  decidedMatterNotSubmitted : Bool := false
  /-- The award contains reversible error. -/
  reversibleError : Bool := false
  /-- The parties' agreement denies the arbitrator authority to commit such an
  error. -/
  agreementDeniesPowerToErr : Bool := false
  /-- (a)(3)(A): the arbitrators "exceeded their powers" in some other way, as by
  awarding a remedy the agreement withholds. The text does not define the term,
  so this is a finding. -/
  exceededPowersOtherwise : Bool := false
  /-- There is a sufficient record of the arbitral proceedings. -/
  sufficientRecord : Bool := false
  /-- The complaint about the error was preserved. -/
  errorPreserved : Bool := false
  /-- (a)(3)(B): a postponement was refused "after a showing of sufficient
  cause". -/
  postponementRefused : Bool := false
  sufficientCauseShown : Bool := false
  /-- (a)(3)(C): the arbitrators refused to hear evidence, and it was material. -/
  evidenceRefused : Bool := false
  refusedEvidenceMaterial : Bool := false
  /-- (a)(3)(D): the section the hearing was conducted contrary to, if any. -/
  hearingContraryTo : Option HearingSection := none
  /-- (a)(3)(D): "in a manner that substantially prejudiced the rights of a
  party". -/
  substantiallyPrejudiced : Bool := false
  /-- (a)(4): "there was no agreement to arbitrate". -/
  noAgreementToArbitrate : Bool := false
  /-- "the issue was ... adversely determined in a proceeding under Subchapter
  B". -/
  issueAdverselyDetermined : Bool := false
  participatedInHearing : Bool := false
  raisedObjection : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1). -/
def a1 (f : Facts) : Bool := f.awardObtainedByCorruptionFraudOrUndueMeans

/-- (a)(2)(A): "evident partiality by an arbitrator appointed as a neutral
arbitrator", by which "the rights of a party were prejudiced". A choice:
prejudice is its own finding, as the words make it
(`CaseLaw.prejudiceApartFromPartiality`). -/
def a2A (f : Facts) : Bool :=
  f.partyRightsPrejudiced && (f.evidentlyPartialArbitrator == some .neutral)

/-- (a)(2)(B): "corruption in an arbitrator". -/
def a2B (f : Facts) : Bool := f.partyRightsPrejudiced && f.corruptionInArbitrator

/-- (a)(2)(C): "misconduct or wilful misbehavior of an arbitrator". -/
def a2C (f : Facts) : Bool := f.partyRightsPrejudiced && f.misconductOrWilfulMisbehavior

/-- (a)(3)(A): the arbitrators "exceeded their powers". The words are open: a
matter not submitted is one way, and any other excess is a finding. Reversible
error counts where the agreement withholds the authority to commit it, on a
sufficient record and a preserved complaint (*Nafta Traders v. Quinn*,
`CaseLaw.agreedLimitOnArbitrator`). -/
def a3A (f : Facts) : Bool :=
  f.decidedMatterNotSubmitted || f.exceededPowersOtherwise ||
    (f.reversibleError && f.agreementDeniesPowerToErr && f.sufficientRecord && f.errorPreserved)

/-- (a)(3)(B): "refused to postpone the hearing after a showing of sufficient
cause for the postponement". -/
def a3B (f : Facts) : Bool := f.postponementRefused && f.sufficientCauseShown

/-- (a)(3)(C): "refused to hear evidence material to the controversy". -/
def a3C (f : Facts) : Bool := f.evidenceRefused && f.refusedEvidenceMaterial

/-- (a)(3)(D): "conducted the hearing, contrary to Section 171.043, 171.044,
171.045, 171.046, or 171.047, in a manner that substantially prejudiced the
rights of a party". -/
def a3D (f : Facts) : Bool := f.hearingContraryTo.isSome && f.substantiallyPrejudiced

/-- (a)(4): "there was no agreement to arbitrate, the issue was not adversely
determined in a proceeding under Subchapter B, and the party did not
participate in the arbitration hearing without raising the objection." -/
def a4 (f : Facts) : Bool :=
  f.noAgreementToArbitrate && !f.issueAdverselyDetermined &&
    !(f.participatedInHearing && !f.raisedObjection)

/-- Whether the facts make out a ground. -/
def established (f : Facts) : Ground → Bool
  | .corruptionFraudOrUndueMeans => a1 f
  | .evidentPartiality => a2A f
  | .arbitratorCorruption => a2B f
  | .misconduct => a2C f
  | .exceededPowers => a3A f
  | .refusedPostponement => a3B f
  | .refusedEvidence => a3C f
  | .hearingContrary => a3D f
  | .noAgreement => a4 f

structure Application where
  /-- The grounds the application asserts. -/
  grounds : List Ground
  filed : Day
  /-- "the date of delivery of a copy of the award to the applicant". -/
  delivered : Day
  /-- "the date the grounds for the application are known or should have been
  known". Read only for (a)(1). -/
  groundsKnown : Day
  deriving Repr

/-- (b): the last day to apply on a ground. First sentence: "not later than the
90th day after the date of delivery of a copy of the award to the applicant".
Second, for (a)(1): "not later than the 90th day after the date the grounds for
the application are known or should have been known." A choice: the second
sentence, being the specific one, replaces the first for (a)(1), even when the
grounds were known before delivery (`CaseLaw.fraudKnownBeforeDelivery`). -/
def lastDayToApply (holiday : Holidays) (app : Application) : Ground → Day
  | .corruptionFraudOrUndueMeans => extended holiday (app.groundsKnown.plus 90)
  | _ => extended holiday (app.delivered.plus 90)

/-- (b): "not later than". -/
def timely (holiday : Holidays) (app : Application) (g : Ground) : Bool :=
  decide (app.filed ≤ lastDayToApply holiday app g)

/-- The asserted grounds that are both made out and in time. -/
def vacatesOn (holiday : Holidays) (f : Facts) (app : Application) : List Ground :=
  app.grounds.filter fun g => established f g && timely holiday app g

/-- (a): "On application of a party, the court shall vacate an award if" a
listed ground exists. A choice: no unlisted ground will do
(`CaseLaw.commonLawGrounds`). -/
def shallVacate (holiday : Holidays) (f : Facts) (app : Application) : Bool :=
  !(vacatesOn holiday f app).isEmpty

/-- (c): "If the application to vacate is denied and a motion to modify or
correct the award is not pending, the court shall confirm the award." -/
def mustConfirm171088c (vacateDenied modifyPending : Bool) : Bool :=
  vacateDenied && !modifyPending

/-- § 171.087: "Unless grounds are offered for vacating, modifying, or
correcting an award ..., the court, on application of a party, shall confirm
the award." -/
def mustConfirm171087 (confirmationSought groundsOffered : Bool) : Bool :=
  confirmationSought && !groundsOffered

/-- § 171.089(a): a rehearing may be ordered on vacating "on grounds other than
the grounds stated in Section 171.088(a)(4)". A choice: when (a)(4) is one of
several grounds, none may be ordered (`CaseLaw.rehearingOnMixedGrounds`). -/
def mayOrderRehearing (vacatedOn : List Ground) : Bool :=
  !vacatedOn.isEmpty && !vacatedOn.contains .noAgreement

/-- Fraud found late: delivered Monday, March 2, 2026; learned July 1, 2026. -/
def lateFraud : Application :=
  { grounds := [.corruptionFraudOrUndueMeans], filed := date 2026 9 1,
    delivered := date 2026 3 2, groundsKnown := date 2026 7 1 }

-- the 90th day after delivery is Sunday, May 31, so Monday, June 1
#guard lastDayToApply noHolidays lateFraud .exceededPowers = date 2026 6 1
#guard timely noHolidays { lateFraud with filed := date 2026 6 1 } .exceededPowers
#guard !timely noHolidays { lateFraud with filed := date 2026 6 2 } .exceededPowers
#guard lastDayToApply noHolidays lateFraud .corruptionFraudOrUndueMeans = date 2026 9 29
#guard shallVacate noHolidays { awardObtainedByCorruptionFraudOrUndueMeans := true } lateFraud
#guard !shallVacate noHolidays { awardObtainedByCorruptionFraudOrUndueMeans := true }
  { lateFraud with filed := date 2026 9 30 }
#guard !shallVacate noHolidays {} lateFraud

#guard a2A { partyRightsPrejudiced := true, evidentlyPartialArbitrator := some .neutral }
#guard !a2A { partyRightsPrejudiced := true, evidentlyPartialArbitrator := some .notNeutral }
#guard !a2A { evidentlyPartialArbitrator := some .neutral }
#guard a2B { partyRightsPrejudiced := true, corruptionInArbitrator := true }
#guard a2C { partyRightsPrejudiced := true, misconductOrWilfulMisbehavior := true }
#guard !a2C { misconductOrWilfulMisbehavior := true }
#guard a3A { decidedMatterNotSubmitted := true }
-- another excess of power needs no error, record or preservation under Nafta
#guard a3A { exceededPowersOtherwise := true }
#guard !a3A { reversibleError := true, sufficientRecord := true, errorPreserved := true }
#guard a3A { reversibleError := true, agreementDeniesPowerToErr := true, sufficientRecord := true,
             errorPreserved := true }
#guard !a3A { reversibleError := true, agreementDeniesPowerToErr := true, errorPreserved := true }
#guard a3B { postponementRefused := true, sufficientCauseShown := true }
#guard !a3B { postponementRefused := true }
#guard a3C { evidenceRefused := true, refusedEvidenceMaterial := true }
#guard !a3C { evidenceRefused := true }
#guard a3D { hearingContraryTo := some .s171047, substantiallyPrejudiced := true }
#guard !a3D { hearingContraryTo := some .s171047 }
#guard a4 { noAgreementToArbitrate := true }
#guard a4 { noAgreementToArbitrate := true, participatedInHearing := true, raisedObjection := true }
#guard !a4 { noAgreementToArbitrate := true, participatedInHearing := true }
#guard !a4 { noAgreementToArbitrate := true, issueAdverselyDetermined := true }
#guard mustConfirm171088c true false && !mustConfirm171088c true true
#guard !mustConfirm171088c false false
#guard mustConfirm171087 true false && !mustConfirm171087 true true
#guard mayOrderRehearing [.exceededPowers] && !mayOrderRehearing [.noAgreement]

/-! ## 3. § 171.098: appeal under the Texas Arbitration Act -/

/-- What an order does. One order may do several of these. -/
inductive Disposition where
  /-- An application to compel arbitration under § 171.021. -/
  | denyCompel | grantCompel
  /-- An application to stay arbitration under § 171.023. -/
  | grantStay | denyStay
  | confirm | denyConfirmation
  | modifyOrCorrect | denyModification
  | vacate (directsRehearing : Bool)
  | denyVacatur
  deriving DecidableEq, Repr

/-- § 171.098(a)(1)–(5). -/
def listedIn171098a : Disposition → Bool
  /- (1) "denying an application to compel arbitration made under Section
  171.021" -/
  | .denyCompel => true
  /- (2) "granting an application to stay arbitration made under Section
  171.023" -/
  | .grantStay => true
  /- (3) "confirming or denying confirmation of an award" -/
  | .confirm | .denyConfirmation => true
  /- (4) "modifying or correcting an award" -/
  | .modifyOrCorrect => true
  /- (5) "vacating an award without directing a rehearing" -/
  | .vacate directsRehearing => !directsRehearing
  | .grantCompel | .denyStay | .denyModification | .denyVacatur => false

structure Order where
  does : List Disposition
  /-- "a judgment or decree entered under this chapter". -/
  judgmentOrDecree : Bool := false
  deriving DecidableEq, Repr

/-- (a): "A party may appeal a judgment or decree entered under this chapter or
an order" listed. A choice: an order that does one listed thing is appealable,
though it also does something the list leaves out
(`CaseLaw.rehearingWithDeniedConfirmation`). -/
def appealable171098 (o : Order) : Bool :=
  o.judgmentOrDecree || o.does.any listedIn171098a

#guard appealable171098 { does := [.denyCompel] }
#guard !appealable171098 { does := [.grantCompel] }
#guard appealable171098 { does := [.grantStay] }
#guard !appealable171098 { does := [.denyStay] }
#guard appealable171098 { does := [.confirm] } && appealable171098 { does := [.denyConfirmation] }
#guard appealable171098 { does := [.modifyOrCorrect] }
#guard !appealable171098 { does := [.denyModification] }
#guard appealable171098 { does := [.vacate false] }
#guard !appealable171098 { does := [.vacate true] }
#guard !appealable171098 { does := [.denyVacatur] }
#guard appealable171098 { does := [.grantCompel], judgmentOrDecree := true }

/-! ## 4. §§ 154.021 and 154.022: referral and objection -/

/-- The procedures of §§ 154.023–154.027, and any other. (a) says "including",
so the list is not closed. -/
inductive Procedure where
  | mediation | miniTrial | moderatedSettlementConference | summaryJuryTrial
  | nonbindingArbitration | other
  deriving DecidableEq, Repr

/-- (a): "on its own motion or the motion of a party". -/
inductive Movant where
  | court | party | nonparty
  deriving DecidableEq, Repr

structure Objection where
  /-- (b): "Any party may": the objector is a party. -/
  byParty : Bool := true
  /-- (b): "a written objection". -/
  written : Bool
  /-- The day this party received the notice. -/
  noticeReceived : Day
  filed : Day
  /-- (c): the court finds "a reasonable basis" for it. -/
  reasonableBasisFound : Bool
  deriving DecidableEq, Repr

structure Referral where
  movant : Movant := .court
  /-- "a pending dispute". -/
  pending : Bool := true
  procedure : Procedure
  /-- "an action that is subject to the Federal Arbitration Act". -/
  subjectToFAA : Bool := false
  /-- "agreement of the parties" to mediation. -/
  partiesAgreeToMediation : Bool := false
  actionCommenced : Day
  /-- The objections on file. -/
  objections : List Objection := []
  deriving Repr

/-- § 154.022(b): "within 10 days after receiving the notice". -/
def lastDayToObject (holiday : Holidays) (noticeReceived : Day) : Day :=
  extended holiday (noticeReceived.plus 10)

/-- An "objection filed under Subsection (b)": by a party, written, and not after
the last day. A choice: one filed before the notice arrives counts
(`CaseLaw.objectionBeforeNotice`). -/
def filedUnder154022b (holiday : Holidays) (o : Objection) : Bool :=
  o.byParty && o.written && decide (o.filed ≤ lastDayToObject holiday o.noticeReceived)

/-- § 154.022(c): "If the court finds that there is a reasonable basis for an
objection filed under Subsection (b), the court may not refer the dispute". -/
def objectionBars (holiday : Holidays) (o : Objection) : Bool :=
  filedUnder154022b holiday o && o.reasonableBasisFound

/-- § 154.021(c): "Except as provided by agreement of the parties, a court may
not order mediation in an action that is subject to the Federal Arbitration
Act". Added by H.B. 1083 for actions commenced on or after June 19, 2009. -/
def faaBarsMediation (r : Referral) : Bool :=
  (r.procedure == .mediation) && r.subjectToFAA && !r.partiesAgreeToMediation &&
    decide (date 2009 6 19 ≤ r.actionCommenced)

/-- § 154.021(a): "A court may, on its own motion or the motion of a party,
refer a pending dispute", subject to (c) and § 154.022(c). A choice: it is
judged on the objections on file, and the text makes the court wait for none
(`CaseLaw.referralBeforeObjectionPeriodEnds`). -/
def mayRefer (holiday : Holidays) (r : Referral) : Bool :=
  (r.movant != .nonparty) && r.pending && !faaBarsMediation r &&
    !r.objections.any (objectionBars holiday)

/-- What the court owes the parties on the way to a referral. -/
inductive Duty where
  /-- § 154.021(b): "The court shall confer with the parties in the
  determination of the most appropriate" procedure. -/
  | confer
  /-- § 154.022(a): once the court "determines that a pending dispute is
  appropriate for referral", it "shall notify the parties of its determination".
  This comes before any referral, and receipt starts the 10 days to object. -/
  | notify
  deriving DecidableEq, Repr

/-- The duties left undone. The text states no consequence for leaving one. -/
def omittedDuties (conferred notified : Bool) : List Duty :=
  (if conferred then [] else [.confer]) ++ (if notified then [] else [.notify])

/-- Notice received Wednesday, March 4, 2026: the 10th day is Saturday the
14th, so Monday the 16th. -/
def objection : Objection :=
  { written := true, noticeReceived := date 2026 3 4, filed := date 2026 3 16,
    reasonableBasisFound := true }

def mediationReferral : Referral := { procedure := .mediation, actionCommenced := date 2026 1 5 }

#guard lastDayToObject noHolidays (date 2026 3 2) = date 2026 3 12
#guard lastDayToObject noHolidays (date 2026 3 4) = date 2026 3 16
#guard filedUnder154022b noHolidays objection
#guard !filedUnder154022b noHolidays { objection with filed := date 2026 3 17 }
#guard !filedUnder154022b noHolidays { objection with written := false }
#guard !filedUnder154022b noHolidays { objection with byParty := false }
#guard objectionBars noHolidays objection
#guard !objectionBars noHolidays { objection with reasonableBasisFound := false }
#guard mayRefer noHolidays mediationReferral
#guard !mayRefer noHolidays { mediationReferral with objections := [objection] }
#guard mayRefer noHolidays
  { mediationReferral with objections := [{ objection with byParty := false }] }
#guard !mayRefer noHolidays { mediationReferral with pending := false }
#guard !mayRefer noHolidays { mediationReferral with movant := .nonparty }
#guard !mayRefer noHolidays { mediationReferral with subjectToFAA := true }
#guard mayRefer noHolidays
  { mediationReferral with subjectToFAA := true, partiesAgreeToMediation := true }
#guard mayRefer noHolidays
  { mediationReferral with subjectToFAA := true, actionCommenced := date 2009 6 18 }
#guard omittedDuties true true = [] && omittedDuties false true = [.confer]

/-! ## Statements and proofs -/

/-- **A matter outside the Federal Arbitration Act gets nothing from § 51.016.** -/
theorem not_faa_no_appeal (a : FaaAppeal) (h : a.subjectToFAA = false) :
    appealable51016 a = false := by simp [appealable51016, h]

/-- **A statutory probate court's order is outside § 51.016 as written.** -/
theorem probate_not_named (a : FaaAppeal) (h : a.court = .statutoryProbate) :
    appealable51016 a = false := by simp [appealable51016, courtNamed, h]

/-- **Partiality of an arbitrator not appointed as neutral is no ground under
(a)(2)(A).** -/
theorem non_neutral_partiality (f : Facts)
    (h : f.evidentlyPartialArbitrator = some .notNeutral) : a2A f = false := by
  simp [a2A, h]

/-- **Without prejudice to a party, none of (a)(2) is made out.** -/
theorem a2_needs_prejudice (f : Facts) (h : f.partyRightsPrejudiced = false) :
    a2A f = false ∧ a2B f = false ∧ a2C f = false := by simp [a2A, a2B, a2C, h]

/-- **Taking part in the hearing without objecting loses (a)(4).** -/
theorem silent_participation (f : Facts) (h₁ : f.participatedInHearing = true)
    (h₂ : f.raisedObjection = false) : a4 f = false := by simp [a4, h₁, h₂]

/-- **Reversible error alone is not an excess of power**: where the agreement
does not withhold the authority to commit it, some other excess must be found. -/
theorem error_alone (f : Facts) (h₁ : f.decidedMatterNotSubmitted = false)
    (h₂ : f.exceededPowersOtherwise = false) (h₃ : f.agreementDeniesPowerToErr = false) :
    a3A f = false := by simp [a3A, h₁, h₂, h₃]

/-- **An application vacates nothing when no asserted ground is made out.** -/
theorem no_ground_no_vacatur (holiday : Holidays) (f : Facts) (app : Application)
    (h : ∀ g, established f g = false) : shallVacate holiday f app = false := by
  have : vacatesOn holiday f app = [] := by simp [vacatesOn, h]
  simp [shallVacate, this]

/-- **The two sentences of (b) give two answers for (a)(1), in both
directions**: a late discovery is in time by the second and late by the first,
an early one late by the second and in time by the first. -/
theorem two_clocks :
    (∃ app : Application,
      timely noHolidays app .corruptionFraudOrUndueMeans = true ∧
      decide (app.filed ≤ extended noHolidays (app.delivered.plus 90)) = false) ∧
    (∃ app : Application,
      timely noHolidays app .corruptionFraudOrUndueMeans = false ∧
      decide (app.filed ≤ extended noHolidays (app.delivered.plus 90)) = true) :=
  ⟨⟨lateFraud, by decide, by decide⟩,
    ⟨{ lateFraud with filed := date 2026 5 1, groundsKnown := date 2026 1 5 },
      by decide, by decide⟩⟩

/-- **(c) calls for confirmation though no one has asked for it**, where
§ 171.087 speaks only of "on application of a party". -/
theorem confirm_without_application (groundsOffered : Bool) :
    mustConfirm171088c true false = true ∧ mustConfirm171087 false groundsOffered = false := by
  cases groundsOffered <;> decide

/-- **An award vacated for want of an agreement allows no rehearing.** -/
theorem no_rehearing_without_agreement (gs : List Ground) (h : Ground.noAgreement ∈ gs) :
    mayOrderRehearing gs = false := by simp [mayOrderRehearing, h]

/-- **An order that only compels arbitration, refuses a stay, refuses to modify,
refuses to vacate or vacates for rehearing is not appealable under (a).** -/
theorem unlisted_not_appealable (o : Order) (h₁ : o.judgmentOrDecree = false)
    (h₂ : ∀ d ∈ o.does, d = .grantCompel ∨ d = .denyStay ∨ d = .denyModification ∨
      d = .denyVacatur ∨ d = .vacate true) :
    appealable171098 o = false := by
  have : o.does.any listedIn171098a = false := by
    rw [List.any_eq_false]
    intro d hd
    rcases h₂ d hd with rfl | rfl | rfl | rfl | rfl <;> simp [listedIn171098a]
  simp [appealable171098, h₁, this]

/-- **(a)(3) and (a)(5) pull apart on one order**: denying confirmation is
listed, vacating with a rehearing is not, and an order may do both. -/
theorem denied_and_reheard :
    listedIn171098a .denyConfirmation = true ∧ listedIn171098a (.vacate true) = false ∧
      appealable171098 { does := [.denyConfirmation, .vacate true] } = true := by decide

/-- **One party's reasonable, timely objection bars every procedure**, whoever
moved. -/
theorem objection_bars_referral (holiday : Holidays) (r : Referral) (o : Objection)
    (hm : o ∈ r.objections) (h : objectionBars holiday o = true) :
    mayRefer holiday r = false := by
  have : r.objections.any (objectionBars holiday) = true := List.any_eq_true.mpr ⟨o, hm, h⟩
  simp [mayRefer, this]

/-- **A late objection bars nothing, however good its basis.** -/
theorem late_objection (holiday : Holidays) (o : Objection)
    (h : lastDayToObject holiday o.noticeReceived < o.filed) : objectionBars holiday o = false := by
  have : ¬ o.filed ≤ lastDayToObject holiday o.noticeReceived := by
    rw [LawCore.Day.lt_def] at h
    rw [LawCore.Day.le_def]
    omega
  simp [objectionBars, filedUnder154022b, this]

/-- **§ 154.021(c) limits only mediation**: a Federal Arbitration Act case may
still go to another procedure without anyone's agreement. -/
theorem faa_only_mediation (r : Referral) (h : r.procedure ≠ .mediation) :
    faaBarsMediation r = false := by
  have : (r.procedure == Procedure.mediation) = false := by simpa using h
  simp [faaBarsMediation, this]

namespace CaseLaw

/-- `a3A`, and `error_alone`. -/
def agreedLimitOnArbitrator : OpenQuestion where
  sections := [(.CP, "171.088")]
  question := "May the parties, by limiting the arbitrator's authority in their agreement, make \
    reversible error an excess of power under § 171.088(a)(3)(A)?"
  assumed := "Yes. Reversible error is an excess of power where the agreement denies the \
    arbitrator authority to commit it, and review needs a sufficient record and a preserved \
    complaint (`a3A`)."

def agreedLimitOnArbitrator_ruling : Ruling agreedLimitOnArbitrator where
  citation := "Nafta Traders, Inc. v. Quinn, 339 S.W.3d 84, 97, 101 (Tex. 2011)"
  opinion := 895318
  court := .highest
  words := "Accordingly, we hold that the TAA presents no impediment to an agreement that \
    limits the authority of an arbitrator in deciding a matter and thus allows for judicial \
    review of an arbitration award for reversible error."
  holding := "An agreement that the arbitrator has no authority to commit reversible error is \
    enforceable under the Texas Arbitration Act, so such an error may be a ground to vacate \
    under § 171.088(a)(3)(A); the Federal Arbitration Act does not preempt this. The party \
    must bring a sufficient record and have preserved the complaint (at 101)."
  changed := false
  currency := "§ 171.088 has not been amended since its enactment by Acts 1997, 75th Leg., \
    ch. 165; the 2011 opinion read the current text."

/-- `lastDayToApply` for (a)(1), and `two_clocks`. -/
def fraudKnownBeforeDelivery : OpenQuestion where
  sections := [(.CP, "171.088")]
  question := "For an application under § 171.088(a)(1), does the 90 days from knowledge of the \
    grounds replace the 90 days from delivery of the award, even when the grounds were known \
    before delivery?"
  assumed := "Yes. Only the second sentence of (b) is applied to (a)(1), so a party who knew of \
    the fraud before delivery may have less than 90 days from delivery."

theorem fraudKnownBeforeDelivery_settled : Settled fraudKnownBeforeDelivery := sorry

/-- `shallVacate`. *Hofer Builders* (Tex. App.—Corpus Christi 2025, mem. op.)
cites *Hoskins v. Hoskins*, 497 S.W.3d 490, 494 (Tex. 2016), for confirming an
award absent statutory grounds, and *Hoskins* is understood to hold the grounds
exclusive. *Hoskins* is not on disk, so no `Ruling` quotes it. -/
def commonLawGrounds : OpenQuestion where
  sections := [(.CP, "171.088"), (.CP, "171.087")]
  question := "May a court vacate an award under Chapter 171 on a common-law ground that \
    § 171.088(a) does not list, such as manifest disregard of the law or gross mistake?"
  assumed := "No. Only the listed grounds vacate; § 171.087 requires confirmation unless \
    grounds under § 171.088 or § 171.091 are offered."

def commonLawGrounds_ruling : Ruling commonLawGrounds where
  citation := "Hoskins v. Hoskins, 497 S.W.3d 490 (Tex. 2016)"
  opinion := 5285798
  court := .highest
  words := "The TAA’s plain language confirms that, in proceedings governed by that statute, section \
    171.088 provides the. exclusive grounds for vacatur of an arbitration award."
  holding := "In proceedings governed by the Texas Arbitration Act, § 171.088 states the only grounds \
    for vacating an award. Manifest disregard and other unlisted common-law grounds are not \
    available."
  changed := false
  currency := "Secs. 171.087 and 171.088 (1997) are unamended."

/-- `a2A`. -/
def prejudiceApartFromPartiality : OpenQuestion where
  sections := [(.CP, "171.088")]
  question := "Under § 171.088(a)(2)(A), must prejudice to a party's rights be shown apart from \
    a neutral arbitrator's evident partiality, as shown for example by a failure to disclose?"
  assumed := "Yes. The prejudice and the partiality are separate findings, and both are needed."

theorem prejudiceApartFromPartiality_settled : Settled prejudiceApartFromPartiality := sorry

/-- `mayOrderRehearing`, and `no_rehearing_without_agreement`. -/
def rehearingOnMixedGrounds : OpenQuestion where
  sections := [(.CP, "171.089"), (.CP, "171.088")]
  question := "When an award is vacated both under § 171.088(a)(4) and on another ground, may \
    the court order a rehearing under § 171.089(a)?"
  assumed := "No. One finding that there was no agreement to arbitrate leaves nothing to rehear."

theorem rehearingOnMixedGrounds_settled : Settled rehearingOnMixedGrounds := sorry

/-- `denied_and_reheard`. A later opinion (Tex. App.—Houston [1st Dist.] 2016)
describes *East Texas Salt Water Disposal Co. v. Werline*, 307 S.W.3d 267, 271
(Tex. 2010), as allowing review of an order denying confirmation though the
trial court also directed a rehearing. *Werline* itself is not on disk, so no
`Ruling` quotes it. -/
def rehearingWithDeniedConfirmation : OpenQuestion where
  sections := [(.CP, "171.098")]
  question := "May a party appeal under § 171.098(a)(3) an order that denies confirmation and \
    also vacates the award and directs a rehearing, which (a)(5) does not reach?"
  assumed := "Yes. An order that denies confirmation is listed, whatever else it does."

def rehearingWithDeniedConfirmation_ruling : Ruling rehearingWithDeniedConfirmation where
  citation := "East Texas Salt Water Disposal Co. v. Werline, 307 S.W.3d 267 (Tex. 2010)"
  opinion := 2829000
  court := .highest
  words := "An order denying confirmation can be appealed, just as subsection (3) provides, including \
    a denial of confirmation in the form of a vacatur with rehearing"
  holding := "An order denying confirmation is appealable under § 171.098(a)(3) even though it also \
    vacates the award and directs a new arbitration. The Court also explained, beyond what the \
    judgment needed, that a vacatur with rehearing limited to correcting, clarifying or \
    completing the award so that confirmation can be decided is not a denial and is not \
    appealable."
  changed := false
  currency := "Sec. 171.098 was amended in 2025 (H.B. 40), but (a)(3) and (a)(5) still read as Werline \
    construed them."

/-- `probate_not_named`. -/
def statutoryProbateUnder51016 : OpenQuestion where
  sections := [(.CP, "51.016")]
  question := "Does § 51.016 reach an order of a statutory probate court, which it does not name?"
  assumed := "No. Only the courts named are reached."

theorem statutoryProbateUnder51016_settled : Settled statutoryProbateUnder51016 := sorry

/-- `mayRefer`. -/
def referralBeforeObjectionPeriodEnds : OpenQuestion where
  sections := [(.CP, "154.021"), (.CP, "154.022")]
  question := "May a court refer a dispute before the parties' 10 days to object have run?"
  assumed := "Yes. Only a timely objection with a reasonable basis, once on file, bars the \
    referral."

theorem referralBeforeObjectionPeriodEnds_settled : Settled referralBeforeObjectionPeriodEnds :=
  sorry

/-- `filedUnder154022b`. -/
def objectionBeforeNotice : OpenQuestion where
  sections := [(.CP, "154.022")]
  question := "Is a written objection filed before the party receives the notice of referral one \
    'filed under Subsection (b)'?"
  assumed := "Yes. Only the last day is tested."

theorem objectionBeforeNotice_settled : Settled objectionBeforeNotice := sorry

end CaseLaw

end TxLaw.Rules.CP.ArbitrationAppealsAndMediation
