import TxLaw.Rules.Core
import TxLaw.Rules.PE.CulpabilityAndParties

/-!
# Health and Safety Code §§ 574.106, 841.001 and 841.082

An order to give psychoactive medication over a patient's refusal, the
legislature's findings on sexually violent predators, and the requirements a
judge imposes on a person civilly committed as one. From the official text,
current through 2025.

**Modelled.**
* § 574.106(a)–(m): who may be ordered medicated, the findings, the
  best-interest factors, who hears it and whether a record is made, the de novo
  and transfer rights, the written determinations, what the order permits,
  modification, and its effects. With it: "capacity" (§ 574.101(1)), the
  danger considerations (§ 574.1065), and when the order expires (§ 574.110),
  because § 574.106(j) keeps an order in effect and the two can disagree.
* § 841.001: the findings, listed. They state no rule of their own.
* § 841.082(a)–(e), with which violations are a felony (§ 841.085(a)–(b)),
  and the culpable mental state Penal Code §§ 1.03(b) and 6.02 read into that
  offense.

**Not modelled.** The application, its 30-day hearing date and continuances
(§ 574.104); the patient's rights at the hearing (§ 574.105), costs
(§ 574.107), appeal (§ 574.108), consent and competency (§ 574.109); when
medication may be given without an order (§ 574.103); who is a sexually violent
predator (§ 841.003, in `TxLaw.Rules.HS.InpatientAndPredatorCommitment`); the
commitment order itself (§ 841.081), tiers, review and release; which element
of § 841.085 the culpable mental state goes to; a medication order issued after
the patient's return to a correctional facility. Undefined terms
("appropriate supervision", "periodically", "as soon as practicable",
"reasonable and medically necessary") are findings.

**Versions.** § 574.106(a-1)(2)(B) and (l) date from June 19, 2009 (H.B. 1233)
and (m) from September 1, 2023 (S.B. 2479); neither act has a transition clause,
and older texts are not modelled. § 574.110(b) is the text of H.B. 748 (Acts
2011), which by its § 6(b) applies only to a medication order issued on or after
September 1, 2011; the former (b), which set no 180-day limit, is not modelled.
§ 841.082 is the text of September 1, 2017 (S.B. 1576); § 44 of that act has
older requirements conformed to it (`conformingModificationRequired`).
§ 841.085(a)'s list dates from June 17, 2015 (S.B. 746), and § 41 of that act
applies it to offenses committed before that day too, leaving alone a final
conviction that then existed.

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.MedicationAndPredatorCommitment

/-- Saturdays, Sundays and legal holidays, past which Gov't Code § 311.014(b)
extends a period. -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-! ## § 574.106(a) and (k): who may be ordered medicated -/

structure Patient where
  /-- (a)(1): "is under a court order to receive inpatient mental health services". -/
  underInpatientOrder : Bool := false
  /-- (a)(2): "is in custody awaiting trial in a criminal proceeding". -/
  inCustodyAwaitingTrial : Bool := false
  /-- The latest day on which the patient "was ordered to receive inpatient
  mental health services". -/
  lastOrderedInpatient : Option Day := none
  /-- (a-1)(2): "was ordered to receive inpatient mental health services by a
  criminal court with jurisdiction over the patient". -/
  orderedByCriminalCourt : Bool := false
  /-- (k): "receives services under an order of protective custody under Section
  574.021". -/
  protectiveCustody : Bool := false
  deriving Repr

/-- (a)(2): "in the six months preceding a hearing under this section". Months
are counted back as Gov't Code § 311.014(c) counts them. A choice: an order
made on the same numerical day six months before the hearing is within
(`CaseLaw.sixMonthsBoundary`). -/
def withinSixMonths (ordered hearing : Day) : Bool :=
  decide (minusMonths hearing 6 ≤ ordered) && decide (ordered ≤ hearing)

#guard withinSixMonths (date 2026 9 15) (date 2027 3 15)
#guard !withinSixMonths (date 2026 9 14) (date 2027 3 15)

/-- (a)(1) or (a)(2). -/
def describedInA (p : Patient) (hearing : Day) : Bool :=
  p.underInpatientOrder ||
    (p.inCustodyAwaitingTrial && p.lastOrderedInpatient.any (withinSixMonths · hearing))

/-- (a) and (k): "This section does not apply to a patient who receives services
under an order of protective custody under Section 574.021." -/
def eligible (p : Patient) (hearing : Day) : Bool :=
  !p.protectiveCustody && describedInA p hearing

#guard eligible { underInpatientOrder := true } (date 2027 3 15)
#guard eligible { inCustodyAwaitingTrial := true, lastOrderedInpatient := some (date 2026 12 1) }
  (date 2027 3 15)
#guard !eligible { lastOrderedInpatient := some (date 2026 12 1) } (date 2027 3 15)
#guard !eligible { underInpatientOrder := true, protectiveCustody := true } (date 2027 3 15)

/-! ## § 574.106(a-1): the findings -/

/-- What the court finds "by clear and convincing evidence after the hearing".
Each `Bool` is true only if found to that standard. -/
structure Findings where
  /-- § 574.101(1)(A): able to "understand the nature and consequences of a
  proposed treatment, including the benefits, risks, and alternatives". -/
  canUnderstand : Bool := true
  /-- § 574.101(1)(B): able to "make a decision whether to undergo the proposed
  treatment". -/
  canDecide : Bool := true
  /-- "treatment with the proposed medication is in the best interest of the
  patient". -/
  bestInterest : Bool := false
  /-- (2)(A): "presents a danger to the patient or others in the inpatient mental
  health facility in which the patient is being treated as a result of a mental
  disorder or mental defect". -/
  dangerInInpatientFacility : Bool := false
  /-- (2)(B)(i): how long the patient "has remained confined in a correctional
  facility ... while awaiting transfer for competency restoration treatment",
  in minutes, so that 72 hours and a minute exceeds 72 hours. -/
  minutesAwaitingTransfer : Nat := 0
  /-- (2)(B)(ii): "presents a danger to the patient or others in the correctional
  facility as a result of a mental disorder or mental defect". -/
  dangerInCorrectionalFacility : Bool := false
  deriving Repr

/-- § 574.101(1): capacity is both abilities, so either one lacking is lack of
capacity. -/
def lacksCapacity (f : Findings) : Bool := !(f.canUnderstand && f.canDecide)

#guard lacksCapacity { canUnderstand := false } && lacksCapacity { canDecide := false }
#guard !lacksCapacity {}

/-- (a-1)(1): "the patient lacks the capacity to make a decision ... and
treatment with the proposed medication is in the best interest of the
patient". -/
def incapacityPath (f : Findings) : Bool := lacksCapacity f && f.bestInterest

#guard incapacityPath { canDecide := false, bestInterest := true }
#guard !incapacityPath { canDecide := false }

/-- (a-1)(2)(B): "for a period exceeding 72 hours" and a danger in the
correctional facility. -/
def correctionalFacilityPatient (f : Findings) : Bool :=
  decide (72 * 60 < f.minutesAwaitingTransfer) && f.dangerInCorrectionalFacility

#guard correctionalFacilityPatient
  { minutesAwaitingTransfer := 72 * 60 + 1, dangerInCorrectionalFacility := true }
#guard !correctionalFacilityPatient
  { minutesAwaitingTransfer := 72 * 60, dangerInCorrectionalFacility := true }

/-- (a-1)(2): for a patient ordered inpatient by a criminal court, best interest
"and either" (A) or (B). Capacity is not asked. -/
def dangerPath (p : Patient) (f : Findings) : Bool :=
  p.orderedByCriminalCourt && f.bestInterest &&
    (f.dangerInInpatientFacility || correctionalFacilityPatient f)

#guard dangerPath { orderedByCriminalCourt := true }
  { bestInterest := true, dangerInInpatientFacility := true }
#guard !dangerPath {} { bestInterest := true, dangerInInpatientFacility := true }

/-- (a), (a-1) and (k): may the court issue the order? "only if the court finds
... after the hearing", under (1) "or" (2). -/
def mayIssue (p : Patient) (f : Findings) (hearing : Day) (afterHearing : Bool) : Bool :=
  eligible p hearing && afterHearing && (incapacityPath f || dangerPath p f)

#guard mayIssue { underInpatientOrder := true } { canDecide := false, bestInterest := true }
  (date 2027 3 15) true
#guard !mayIssue { underInpatientOrder := true } { canDecide := false, bestInterest := true }
  (date 2027 3 15) false
#guard !mayIssue { underInpatientOrder := true } { bestInterest := true } (date 2027 3 15) true

/-! ## § 574.106(b) and § 574.1065: what the court considers -/

/-- (b)(1)–(7): "In making the finding that treatment with the proposed
medication is in the best interest of the patient, the court shall consider". -/
inductive BestInterestFactor where
  /-- (1) "the patient's expressed preferences regarding treatment". -/
  | expressedPreferences
  /-- (2) "the patient's religious beliefs". -/
  | religiousBeliefs
  /-- (3) "the risks and benefits, from the perspective of the patient". -/
  | risksAndBenefits
  /-- (4) "the consequences to the patient if the psychoactive medication is not
  administered". -/
  | consequencesIfNotGiven
  /-- (5) "the prognosis for the patient if the patient is treated". -/
  | prognosisIfTreated
  /-- (6) "alternative, less intrusive treatments that are likely to produce the
  same results". -/
  | alternativeTreatments
  /-- (7) "less intrusive treatments likely to secure the patient's agreement to
  take the psychoactive medication". -/
  | treatmentsToSecureAgreement
  deriving DecidableEq, Repr

def bestInterestFactors : List BestInterestFactor :=
  [.expressedPreferences, .religiousBeliefs, .risksAndBenefits, .consequencesIfNotGiven,
   .prognosisIfTreated, .alternativeTreatments, .treatmentsToSecureAgreement]

#guard bestInterestFactors.length = 7

/-- (b): did the court consider all seven? A choice: this is a duty in making
the finding, and `mayIssue` does not take the factors as further elements
(`CaseLaw.factorsAreNotElements`). -/
def consideredBestInterest (considered : List BestInterestFactor) : Bool :=
  bestInterestFactors.all considered.contains

#guard consideredBestInterest bestInterestFactors
#guard !consideredBestInterest [.religiousBeliefs]

/-- § 574.1065(1)–(3): what "the court shall consider" in finding danger. Each
is a consideration, not an element. -/
inductive DangerConsideration where
  /-- (1) "an assessment of the patient's present mental condition". -/
  | presentCondition
  /-- (2) harm inflicted, attempted or seriously threatened "while in the
  facility". -/
  | harmInFacility
  /-- (3) such harm to another "in the six months preceding the date the patient
  was placed in the facility" that "resulted in the patient being placed in the
  facility". -/
  | harmThatLedToPlacement
  deriving DecidableEq, Repr

def consideredDanger (considered : List DangerConsideration) : Bool :=
  [DangerConsideration.presentCondition, .harmInFacility, .harmThatLedToPlacement].all
    considered.contains

#guard consideredDanger [.harmThatLedToPlacement, .presentCondition, .harmInFacility]
#guard !consideredDanger [.presentCondition]

/-! ## § 574.106(c)–(d): who hears it, and the record -/

inductive HearingOfficer where
  | probateJudge | judgeWithProbateJurisdiction | magistrate | associateJudge
  deriving DecidableEq, Repr

/-- (c) and (d): the probate judge or judge with probate jurisdiction, "except
as provided by Subsection (d)": a judge "may refer a hearing to a magistrate or
court-appointed associate judge who has training regarding psychoactive
medications". A choice: "who has training" qualifies the magistrate too
(`CaseLaw.trainingQualifiesBoth`). -/
def mayHear (o : HearingOfficer) (referred trained : Bool) : Bool :=
  match o with
  | .probateJudge | .judgeWithProbateJurisdiction => true
  | .magistrate | .associateJudge => referred && trained

/-- (c)–(d): "conducted on the record"; "A record is not required if the hearing
is held by a magistrate or court-appointed associate judge." -/
def recordRequired : HearingOfficer → Bool
  | .probateJudge | .judgeWithProbateJurisdiction => true
  | .magistrate | .associateJudge => false

#guard mayHear .magistrate true true && !mayHear .magistrate true false
#guard !mayHear .associateJudge false true && mayHear .probateJudge false false
#guard recordRequired .probateJudge && !recordRequired .associateJudge

/-! ## § 574.106(e): hearing de novo -/

/-- (e): the last day to file the appeal, "within three days after the report is
issued", extended past a weekend or holiday (Gov't Code § 311.014(a)–(b)). -/
def appealDeadline (holiday : Holidays) (issued : Day) : Day :=
  (issued.plus 3).rollPast (closed holiday)

/-- (e): "A party is entitled to a hearing de novo by the judge if an appeal of
the magistrate's or associate judge's report is filed with the court within
three days after the report is issued." -/
def entitledToDeNovo (holiday : Holidays) (issued filed : Day) : Bool :=
  decide (issued ≤ filed) && decide (filed ≤ appealDeadline holiday issued)

/-- (e): the de novo hearing "shall be held within 30 days of the filing of the
application", not of the appeal. -/
def deNovoDeadline (holiday : Holidays) (applicationFiled : Day) : Day :=
  (applicationFiled.plus 30).rollPast (closed holiday)

-- A report issued Monday 1 March 2027: the appeal may be filed through Thursday.
#guard entitledToDeNovo noHolidays (date 2027 3 1) (date 2027 3 4)
#guard !entitledToDeNovo noHolidays (date 2027 3 1) (date 2027 3 5)
-- Issued Wednesday 3 March: the third day is a Saturday, so Monday the 8th.
#guard entitledToDeNovo noHolidays (date 2027 3 3) (date 2027 3 8)
#guard deNovoDeadline noHolidays (date 2027 3 1) = date 2027 3 31

/-! ## § 574.106(f): transfer to a lawyer judge -/

inductive Requester where
  | proposedPatient | patientsAttorney | other
  deriving DecidableEq, Repr

/-- (f): where a hearing or appeal "is to be held in a county court in which the
judge is not a licensed attorney, the proposed patient or the proposed
patient's attorney may request" a transfer, and "The county judge shall
transfer the case after receiving the request". -/
def mustTransfer (countyCourt judgeLicensed : Bool) (request : Option Requester) : Bool :=
  countyCourt && !judgeLicensed &&
    request.any fun r => r == .proposedPatient || r == .patientsAttorney

#guard mustTransfer true false (some .patientsAttorney)
#guard !mustTransfer true true (some .proposedPatient)
#guard !mustTransfer true false (some .other)
#guard !mustTransfer true false none

/-! ## § 574.106(g): written determinations -/

structure Notification where
  toPatient : Bool
  toAttorney : Bool
  written : Bool
  /-- "a statement of the evidence on which the court relied". -/
  statesEvidence : Bool
  /-- "and the reasons for the court's determinations". -/
  statesReasons : Bool
  /-- "As soon as practicable after the conclusion of the hearing". -/
  asSoonAsPracticable : Bool
  deriving Repr

def notificationSufficient (n : Notification) : Bool :=
  n.toPatient && n.toAttorney && n.written && n.statesEvidence && n.statesReasons &&
    n.asSoonAsPracticable

#guard notificationSufficient ⟨true, true, true, true, true, true⟩
#guard !notificationSufficient ⟨true, true, true, true, false, true⟩

/-! ## § 574.106(h)–(i): what the order authorizes

A class of medication is numbered; (i) leaves the classes to the department. -/

structure OrderTerms where
  /-- The classes the order names. -/
  classes : List Nat
  deriving Repr

/-- (h) and (i): "one or more classes of psychoactive medications specified in
the application and consistent with the patient's diagnosis", which "must
conform to classes determined by the department". -/
def classesProper (o : OrderTerms) (inApplication departmentClasses : List Nat)
    (consistentWithDiagnosis : Nat → Bool) : Bool :=
  !o.classes.isEmpty &&
    o.classes.all fun c =>
      inApplication.contains c && consistentWithDiagnosis c && departmentClasses.contains c

#guard classesProper ⟨[1]⟩ [1, 2] [1, 2, 3] fun _ => true
#guard !classesProper ⟨[]⟩ [1] [1] fun _ => true
#guard !classesProper ⟨[3]⟩ [1, 2] [1, 2, 3] fun _ => true

/-- A change in what is given. -/
inductive Change where
  /-- "an increase or decrease in a medication's dosage". -/
  | dosage (cls : Nat)
  /-- "restitution of medication authorized but discontinued during the period
  the order is valid". -/
  | restore (cls : Nat) (discontinuedWhileValid : Bool)
  /-- "the substitution of a medication", from one class to another or the same. -/
  | substitute (fromClass toClass : Nat)
  /-- A class the order does not name. -/
  | addClass (cls : Nat)
  deriving Repr

/-- (h): the order authorizes administration "regardless of the patient's
refusal" of the classes it names, and "shall permit" a change of dosage,
restitution, and substitution "within the same class". A class it does not name
is outside it. A choice: a drug of one named class may be replaced by a drug of
another named class, which the order already authorizes and which changes no
class in the order, so (j) does not call it a modification; only the class of
the drug now to be given is asked (`CaseLaw.crossClassSubstitution`). -/
def permittedByOrder (o : OrderTerms) : Change → Bool
  | .dosage c => o.classes.contains c
  | .restore c d => o.classes.contains c && d
  | .substitute _ b => o.classes.contains b
  | .addClass _ => false

#guard permittedByOrder ⟨[1]⟩ (.dosage 1) && permittedByOrder ⟨[1]⟩ (.substitute 1 1)
#guard !permittedByOrder ⟨[1]⟩ (.substitute 1 2) && !permittedByOrder ⟨[1]⟩ (.addClass 2)
#guard permittedByOrder ⟨[1]⟩ (.restore 1 true) && !permittedByOrder ⟨[1]⟩ (.restore 1 false)

/-! ## § 574.106(j) and § 574.110: modification and how long the order lasts -/

/-- (j): "'modification' means a change of a class of medication authorized in
the order". It takes "the petition of a party". -/
def isModification (o : OrderTerms) (newClasses : List Nat) : Bool :=
  !(o.classes.all newClasses.contains && newClasses.all o.classes.contains)

#guard isModification ⟨[1]⟩ [2] && isModification ⟨[1]⟩ [1, 2] && !isModification ⟨[1, 2]⟩ [2, 1]
#guard permittedByOrder ⟨[1, 2]⟩ (.substitute 1 2) && !isModification ⟨[1, 2]⟩ [1, 2]

/-- What § 574.110 reads to fix the end of an order. -/
structure Duration where
  /-- (a): "the expiration or termination date of the order for temporary or
  extended mental health services in effect when the order for psychoactive
  medication is issued". -/
  servicesOrderEnds : Day
  /-- (b): the day the patient "is returned to a correctional facility ... to
  await trial in a criminal proceeding", if so. -/
  returnedToFacility : Option Day := none
  /-- (b)(2): "the date the defendant is acquitted, is convicted, or enters a
  plea of guilty". -/
  verdictOrPlea : Option Day := none
  /-- (b)(3): "the date on which charges in the case are dismissed". -/
  dismissed : Option Day := none
  deriving Repr

/-- (b): the day of a return (b) acts on. The order "continues to be in effect",
so there must be an order still running when the patient is returned: after the
(a) date there is none to continue. A choice: a return on the (a) date is in
time, and the return is measured against that date, not against an order held
open by a pending petition (`CaseLaw.returnAfterExpiry`). -/
def returnWhileRunning (t : Duration) : Option Day :=
  t.returnedToFacility.filter fun r => decide (r ≤ t.servicesOrderEnds)

/-- § 574.110(a)–(b): the last day of the order, leaving § 574.106(j) aside.
"Except as provided by Subsection (b)", the (a) date; for a patient returned
while the order runs, "the earlier of" the 180th day after the return and the
dates in (2) and (3). A choice: the 180th day is a date the text fixes and is not
extended past a weekend or holiday (`CaseLaw.day180NotExtended`). -/
def expiry (t : Duration) : Day :=
  match returnWhileRunning t with
  | none => t.servicesOrderEnds
  | some r =>
    let a := r.plus 180
    let b := t.verdictOrPlea.elim a a.earlier
    t.dismissed.elim b b.earlier

/-- Services order ending 1 February 2027. -/
def servicesOnly : Duration := { servicesOrderEnds := date 2027 2 1 }

/-- The same, the patient returned to jail on 1 January 2027 to await trial. -/
def returned : Duration := { servicesOnly with returnedToFacility := some (date 2027 1 1) }

#guard expiry servicesOnly = date 2027 2 1
#guard expiry returned = date 2027 6 30
#guard expiry { returned with
  verdictOrPlea := some (date 2027 3 1), dismissed := some (date 2027 4 1) } = date 2027 3 1
-- Returned on the (a) date: (b) applies. A day later: the order has ended.
#guard expiry { servicesOnly with returnedToFacility := some (date 2027 2 1) } = date 2027 7 31
#guard expiry { servicesOnly with returnedToFacility := some (date 2027 2 2) } = date 2027 2 1
-- The 180th day after 4 January 2027 is Saturday 3 July, and stays there.
#guard expiry { servicesOnly with returnedToFacility := some (date 2027 1 4) } = date 2027 7 3

/-- (j): is a petition to reauthorize or modify, filed while the order ran,
still awaiting action on day `d`? -/
def petitionPending (t : Duration) (filed actedOn : Option Day) (d : Day) : Bool :=
  filed.any (fun f => decide (f ≤ expiry t) && decide (f ≤ d)) && actedOn.all (decide <| d < ·)

/-- (j) with § 574.110: "The order remains in effect pending action on a
petition for reauthorization or modification." A choice: that carries the order
past its expiration date, though § 574.110(a) excepts only Subsection (b)
(`CaseLaw.pendingPetitionOutlivesExpiry`). A choice: the order runs through the
day `expiry` gives, the (a) date as well as a (b) date such as the day of a
verdict or dismissal (`CaseLaw.inEffectOnLastDay`). -/
def inEffect (t : Duration) (filed actedOn : Option Day) (d : Day) : Bool :=
  decide (d ≤ expiry t) || petitionPending t filed actedOn d

#guard inEffect servicesOnly none none (date 2027 2 1)
#guard !inEffect servicesOnly none none (date 2027 2 2)
#guard inEffect servicesOnly (some (date 2027 1 20)) none (date 2027 2 2)
#guard !inEffect servicesOnly (some (date 2027 2 2)) none (date 2027 2 3)
-- A return after the order ended does not revive it.
#guard !inEffect { servicesOnly with returnedToFacility := some (date 2027 6 1) } none none
  (date 2027 3 1)
#guard !inEffect { servicesOnly with returnedToFacility := some (date 2027 6 1) } none none
  (date 2027 7 1)

/-! ## § 574.106(l)–(m): effects on the patient -/

structure TreatmentAuthority where
  /-- (l)(1): "the initiation of any appropriate mental health treatment for the
  patient awaiting transfer". -/
  initiateAnyAppropriateTreatment : Bool
  /-- (l)(2): "authorization to retain the patient in a correctional facility for
  competency restoration treatment". -/
  retainForRestoration : Bool
  deriving DecidableEq, Repr

/-- (l): "For a patient described by Subsection (a-1)(2)(B), an order issued
under this section" authorizes (1) and "does not constitute authorization" under
(2). `orderIssued`: such an order was issued and is in effect. `none`: (l) does
not speak, there being no order, a patient in protective custody (k), or a
patient not described. A choice: one described is a patient who meets (2)(B),
whichever path the order rested on (`CaseLaw.whoIsDescribedByB`). -/
def authorityUnderL (orderIssued : Bool) (p : Patient) (f : Findings) :
    Option TreatmentAuthority :=
  if orderIssued && !p.protectiveCustody && p.orderedByCriminalCourt &&
      correctionalFacilityPatient f then
    some { initiateAnyAppropriateTreatment := true, retainForRestoration := false }
  else none

/-- A patient awaiting transfer for 100 hours, dangerous in jail. -/
def awaitingTransfer : Findings :=
  { minutesAwaitingTransfer := 100 * 60, dangerInCorrectionalFacility := true }

#guard authorityUnderL true { orderedByCriminalCourt := true } awaitingTransfer
  = some ⟨true, false⟩
#guard authorityUnderL false { orderedByCriminalCourt := true } awaitingTransfer = none
#guard authorityUnderL true { orderedByCriminalCourt := true, protectiveCustody := true }
  awaitingTransfer = none
#guard authorityUnderL true {} awaitingTransfer = none

/-- (m): the order "authorizes the taking of a patient's blood sample to conduct
reasonable and medically necessary evaluations and laboratory tests to safely
administer a psychoactive medication authorized by the order". -/
def bloodSampleAuthorized (reasonableAndNecessary toSafelyAdminister medicationAuthorized : Bool) :
    Bool :=
  reasonableAndNecessary && toSafelyAdminister && medicationAuthorized

#guard bloodSampleAuthorized true true true && !bloodSampleAuthorized true true false

/-! ## § 841.001: legislative findings

Findings, not a rule: the elements of "sexually violent predator" are in
§ 841.003 (`CaseLaw.findingsAddNoElement`). -/

inductive LegislativeFinding where
  /-- "a small but extremely dangerous group of sexually violent predators
  exists". -/
  | dangerousGroupExists
  /-- "those predators have a behavioral abnormality that is not amenable to
  traditional mental illness treatment modalities and that makes the predators
  likely to engage in repeated predatory acts of sexual violence". -/
  | abnormality
  /-- "the existing involuntary commitment provisions of Subtitle C, Title 7, are
  inadequate". -/
  | existingCommitmentInadequate
  /-- "treatment modalities for sexually violent predators are different from the
  traditional treatment modalities". -/
  | treatmentDiffers
  /-- "a civil commitment procedure for the long-term supervision and treatment
  of sexually violent predators is necessary and in the interest of the
  state". -/
  | civilCommitmentNecessary
  deriving DecidableEq, Repr

def findings841 : List LegislativeFinding :=
  [.dangerousGroupExists, .abnormality, .existingCommitmentInadequate, .treatmentDiffers,
   .civilCommitmentNecessary]

#guard findings841.length = 5

/-! ## § 841.082(a): commitment requirements -/

inductive Requirement where
  /-- (1) "reside where instructed by the office". -/
  | residence
  /-- (2) no "contact with a victim of the person". -/
  | noVictimContact
  /-- (3) the sex offender treatment program "and compliance with all written
  requirements imposed by the office". -/
  | treatmentProgram
  /-- (4) "submit to appropriate supervision". -/
  | supervision
  /-- (4)(A) "submit to tracking under a particular type of tracking service". -/
  | tracking
  /-- (4)(B) "refrain from tampering with, altering, modifying, obstructing,
  removing, or manipulating the tracking equipment". -/
  | noTampering
  /-- (5) no "leaving the state without prior authorization from the office". -/
  | noLeavingState
  /-- Another requirement the judge finds necessary: "shall include" does not
  limit (Gov't Code § 311.005(13)). -/
  | additional
  deriving DecidableEq, Repr

/-- (a)(1)–(5): what "The requirements shall include". -/
def mandatory : List Requirement :=
  [.residence, .noVictimContact, .treatmentProgram, .supervision, .tracking, .noTampering,
   .noLeavingState]

def includesMandatory (terms : List Requirement) : Bool := mandatory.all terms.contains

/-- (a): "Before entering an order directing a person's civil commitment, the
judge shall impose" them. Days cannot order two acts of one day, so the same
day passes. -/
def imposedProperly (terms : List Requirement) (imposed orderEntered : Day) : Bool :=
  includesMandatory terms && decide (imposed ≤ orderEntered)

#guard imposedProperly (.additional :: mandatory) (date 2027 1 4) (date 2027 1 4)
#guard !imposedProperly mandatory (date 2027 1 5) (date 2027 1 4)
#guard !imposedProperly [.residence, .noVictimContact] (date 2027 1 4) (date 2027 1 4)

/-- What (a)(4)(A) asks about the person at a given time. -/
structure Status where
  residesAtCommitmentCenter : Bool := false
  leavesCenter : Bool := false
  /-- The person's tier, as the office determines it: how many tiers of treatment
  are more restrictive. `some 0` and `some 1` are the two most restrictive. -/
  stricterTiers : Option Nat := none
  /-- "on disciplinary status, as determined by the office". -/
  disciplinary : Bool := false
  residesInCommunity : Bool := false
  deriving Repr

/-- (a)(4)(A)(i)–(iv): any one is enough. (i) needs both: "while residing at a
civil commitment center, leaves the center for any reason". -/
def trackingRequired (s : Status) : Bool :=
  (s.residesAtCommitmentCenter && s.leavesCenter) || s.stricterTiers.any (· < 2) ||
    s.disciplinary || s.residesInCommunity

#guard trackingRequired { residesAtCommitmentCenter := true, leavesCenter := true }
#guard !trackingRequired { residesAtCommitmentCenter := true, stricterTiers := some 2 }
#guard trackingRequired { stricterTiers := some 1 }
#guard trackingRequired { disciplinary := true } && trackingRequired { residesInCommunity := true }

/-- Does a requirement bind the person now? Tracking, and with it the bar on
tampering ("if required to submit to tracking under Paragraph (A)"), turns on
status; the rest do not. An additional one binds as the judge wrote it. -/
def binds (s : Status) : Requirement → Bool
  | .tracking | .noTampering => trackingRequired s
  | _ => true

#guard !binds {} .noTampering && binds {} .supervision && binds { disciplinary := true } .tracking

/-! ## § 841.082(b)–(e) -/

/-- (b)(1)–(3). -/
structure TrackingService where
  /-- "track the person's location in real time". -/
  realTimeLocation : Bool
  /-- "be able to provide a real-time report ... to the office on request". -/
  realTimeReportOnRequest : Bool
  /-- "periodically provide a cumulative report ... to the office". -/
  periodicCumulativeReport : Bool
  deriving Repr

def serviceQualifies (t : TrackingService) : Bool :=
  t.realTimeLocation && t.realTimeReportOnRequest && t.periodicCumulativeReport

#guard serviceQualifies ⟨true, true, true⟩ && !serviceQualifies ⟨true, true, false⟩

inductive Recipient where
  | person | office | caseManager | serviceProviders
  deriving DecidableEq, Repr

/-- (c): the judge gives copies "to the person and to the office", and the office
gives them "to the case manager and to the service providers". -/
def copiesProvided (byJudge byOffice : List Recipient) : Bool :=
  byJudge.contains .person && byJudge.contains .office &&
    byOffice.contains .caseManager && byOffice.contains .serviceProviders

#guard copiesProvided [.person, .office] [.caseManager, .serviceProviders]
#guard !copiesProvided [.person, .office, .caseManager, .serviceProviders] []

inductive Proceeding where
  /-- A proceeding "under this subchapter" (E). -/
  | underSubchapterE
  /-- "a criminal proceeding involving an offense under Section 841.085". -/
  | criminal841085
  /-- A civil commitment proceeding "conducted under Subchapters F and G". -/
  | underSubchapterF
  | underSubchapterG
  deriving DecidableEq, Repr

/-- (d): the committing court "retains jurisdiction of the case". "or to a civil
commitment proceeding conducted under Subchapters F and G" adds those; S.B.
1576 put the words about Subchapter E in front of them. -/
def committingCourtRetains : Proceeding → Bool
  | .underSubchapterE | .underSubchapterF | .underSubchapterG => true
  | .criminal841085 => false

#guard committingCourtRetains .underSubchapterG && !committingCourtRetains .criminal841085

/-- (e): the requirements "may be modified by the committing court at any time
after notice to each affected party to the proceedings and a hearing". A choice:
the modified requirements must still include (a)(1)–(5)
(`CaseLaw.modificationKeepsMandatory`). -/
def modificationValid (byCommittingCourt : Bool) (affectedPartiesNotified : List Bool)
    (hearingHeld : Bool) (newTerms : List Requirement) : Bool :=
  byCommittingCourt && affectedPartiesNotified.all id && hearingHeld && includesMandatory newTerms

#guard modificationValid true [true, true] true mandatory
#guard !modificationValid true [true, false] true mandatory
#guard !modificationValid true [true, true] false mandatory
#guard !modificationValid true [true, true] true [.residence]

/-- S.B. 1576 § 44: a requirement imposed before September 1, 2017 that "differs
from any of the civil commitment requirements listed in Section 841.082" shall
be modified "after notice and hearing by submission" to conform. -/
def conformingModificationRequired (imposed : Day) (differs : Bool) : Bool :=
  decide (imposed < date 2017 9 1) && differs

#guard conformingModificationRequired (date 2017 8 31) true
#guard !conformingModificationRequired (date 2017 9 1) true
#guard !conformingModificationRequired (date 2016 1 1) false

/-! ## § 841.085(a)–(b): which violations are a crime -/

/-- "a civil commitment requirement imposed under Section 841.082(a)(1), (2),
(4), or (5)": not (3), and not one the judge added. -/
def enforcedByOffense : Requirement → Bool
  | .residence | .noVictimContact | .supervision | .tracking | .noTampering
  | .noLeavingState => true
  | .treatmentProgram | .additional => false

/-- (a)–(b): the grade, if violating `r` "after having been adjudicated and
civilly committed as a sexually violent predator" is an offense. Only a
requirement that binds at the time can be violated. `proved` is the highest
culpable mental state proved, if any. A choice: § 841.085 names none and does not
plainly dispense with one, so Penal Code § 6.02(b), applied by § 1.03(b),
requires one, and under § 6.02(c) recklessness is enough
(`CaseLaw.culpableMentalState`). -/
def violationGrade (adjudicatedAndCommitted : Bool) (s : Status) (r : Requirement)
    (violated : Bool) (proved : Option Culpability) : Option Grade :=
  if adjudicatedAndCommitted && violated && binds s r && enforcedByOffense r &&
      PE.CulpabilityAndParties.s6_02a (PE.CulpabilityAndParties.requiredMens {}) proved then
    some .third
  else none

#guard violationGrade true {} .residence true (some .reckless) = some .third
#guard violationGrade true {} .residence true (some .intentional) = some .third
#guard violationGrade true {} .residence true (some .criminalNegligence) = none
#guard violationGrade true {} .residence true none = none
#guard violationGrade true {} .treatmentProgram true (some .intentional) = none
#guard violationGrade true {} .tracking true (some .knowing) = none
#guard violationGrade false {} .residence true (some .knowing) = none

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.HS, "574.021"), (.HS, "574.101"), (.HS, "574.102"), (.HS, "574.103"), (.HS, "574.104"),
   (.HS, "574.105"), (.HS, "574.106"), (.HS, "574.1065"), (.HS, "574.107"), (.HS, "574.108"),
   (.HS, "574.109"), (.HS, "574.110"), (.HS, "841.001"), (.HS, "841.002"), (.HS, "841.003"),
   (.HS, "841.081"), (.HS, "841.082"), (.HS, "841.085"), (.PE, "1.03"), (.PE, "1.07"),
   (.PE, "6.02"),
   (.GV, "311.005"), (.GV, "311.014")]

#guard citesExist cites

/-- **No order without a best-interest finding**, on either path. -/
theorem best_interest_always (p : Patient) (f : Findings) (h : Day) (a : Bool)
    (hb : f.bestInterest = false) : mayIssue p f h a = false := by
  simp [mayIssue, incapacityPath, dangerPath, hb]

/-- **A patient with capacity whom no criminal court ordered inpatient cannot be
ordered medicated.** -/
theorem capacity_protects_civil_patient (p : Patient) (f : Findings) (h : Day) (a : Bool)
    (hc : lacksCapacity f = false) (hp : p.orderedByCriminalCourt = false) :
    mayIssue p f h a = false := by
  simp [mayIssue, incapacityPath, dangerPath, hc, hp]

/-- **A dangerous criminal-court patient with capacity can be**: (a-1)(2) does
not ask about capacity. -/
theorem capacity_not_asked_for_danger :
    lacksCapacity { bestInterest := true, dangerInInpatientFacility := true } = false ∧
    mayIssue { underInpatientOrder := true, orderedByCriminalCourt := true }
      { bestInterest := true, dangerInInpatientFacility := true } (date 2027 3 15) true = true := by
  decide

/-- **Protective custody takes the patient out of the section**, whatever is found. -/
theorem protective_custody_excluded (p : Patient) (f : Findings) (h : Day) (a : Bool)
    (hp : p.protectiveCustody = true) : mayIssue p f h a = false := by
  simp [mayIssue, eligible, hp]

/-- **Where § 574.106(l) speaks, there is an order and a patient awaiting
transfer, and the order does not authorize retention.** It says nothing about
retaining other patients. -/
theorem l_speaks_only_of_B (o : Bool) (p : Patient) (f : Findings) (a : TreatmentAuthority)
    (h : authorityUnderL o p f = some a) :
    o = true ∧ p.orderedByCriminalCourt = true ∧ correctionalFacilityPatient f = true ∧
      a.retainForRestoration = false := by
  unfold authorityUnderL at h
  split at h
  · rename_i hc
    simp only [Bool.and_eq_true] at hc
    cases h
    exact ⟨hc.1.1.1, hc.1.2, hc.2, rfl⟩
  · cases h

/-- **A return after the order has ended changes nothing.** -/
theorem late_return_no_revival (t : Duration) (r : Day) (hr : t.returnedToFacility = some r)
    (h : t.servicesOrderEnds < r) : expiry t = t.servicesOrderEnds := by
  have h' : ¬ r ≤ t.servicesOrderEnds := by
    simp only [Day.le_def, Day.lt_def] at h ⊢; omega
  simp [expiry, returnWhileRunning, hr, Option.filter, h']

/-- **A timely appeal can come after the de novo hearing was due.** Application
Monday 1 March 2027, report Tuesday the 30th, appeal Friday 2 April: timely,
but the 30 days ran out on Wednesday 31 March. -/
theorem de_novo_deadline_may_pass :
    entitledToDeNovo noHolidays (date 2027 3 30) (date 2027 4 2) = true ∧
    deNovoDeadline noHolidays (date 2027 3 1) < date 2027 4 2 := by
  decide

/-- **Two answers**: with a petition pending, § 574.106(j) keeps in effect an
order whose § 574.110 expiration date has passed. -/
theorem pending_petition_conflicts_with_expiry :
    expiry servicesOnly < date 2027 2 2 ∧
    inEffect servicesOnly (some (date 2027 1 20)) none (date 2027 2 2) = true := by
  decide

/-- **An added class is never within the order**: it takes a modification. -/
theorem new_class_needs_petition (o : OrderTerms) (c : Nat) :
    permittedByOrder o (.addClass c) = false := rfl

/-- **Supervision binds in every status**; only tracking and tampering turn on it. -/
theorem only_tracking_conditional (s : Status) (r : Requirement) (h : binds s r = false) :
    r = .tracking ∨ r = .noTampering := by
  cases r <;> simp [binds] at h ⊢

/-- **A person living in the community is always tracked.** -/
theorem community_is_tracked (s : Status) (h : s.residesInCommunity = true) :
    trackingRequired s = true := by
  simp [trackingRequired, h]

/-- **The treatment program must be required, but skipping it is not an offense
under § 841.085.** -/
theorem treatment_mandatory_not_criminal (a v : Bool) (s : Status) (m : Option Culpability) :
    .treatmentProgram ∈ mandatory ∧ violationGrade a s .treatmentProgram v m = none := by
  refine ⟨by decide, ?_⟩
  simp [violationGrade, enforcedByOffense]

/-- **Every other mandatory requirement, violated recklessly or worse while it
binds, is a third degree felony.** -/
theorem other_requirements_criminal (s : Status) (r : Requirement) (hm : r ∈ mandatory)
    (hr : r ≠ .treatmentProgram) (hb : binds s r = true) (m : Culpability)
    (hc : m.proves .reckless = true) :
    violationGrade true s r true (some m) = some .third := by
  have : enforcedByOffense r = true := by
    cases r <;> simp [mandatory, enforcedByOffense] at hm hr ⊢
  have hm' : PE.CulpabilityAndParties.s6_02a (PE.CulpabilityAndParties.requiredMens {})
      (some m) = true := by
    revert hc; cases m <;> decide
  simp [violationGrade, hb, this, hm']

/-- **No culpable mental state, no offense.** -/
theorem no_culpability_no_offense (a v : Bool) (s : Status) (r : Requirement) :
    violationGrade a s r v none = none := by
  have h : PE.CulpabilityAndParties.s6_02a (PE.CulpabilityAndParties.requiredMens {})
      none = false := by decide
  simp [violationGrade, h]

namespace CaseLaw

/-- `withinSixMonths`. -/
def sixMonthsBoundary : OpenQuestion where
  sections := [(.HS, "574.106")]
  question := "§ 574.106(a)(2) reaches a patient ordered inpatient 'in the six months \
    preceding a hearing'. Is an order made on the same numerical day six months before \
    within them?"
  assumed := "Yes."

theorem sixMonthsBoundary_settled : Settled sixMonthsBoundary := sorry

/-- `consideredBestInterest` and `mayIssue`. -/
def factorsAreNotElements : OpenQuestion where
  sections := [(.HS, "574.106")]
  question := "§ 574.106(b) says the court 'shall consider' seven things in finding best \
    interest. Does an order fail for want of evidence on one of them, as for a missing \
    element?"
  assumed := "No: they are considerations; the order turns on the findings of (a-1)."

theorem factorsAreNotElements_settled : Settled factorsAreNotElements := sorry

/-- `mayHear`. -/
def trainingQualifiesBoth : OpenQuestion where
  sections := [(.HS, "574.106")]
  question := "§ 574.106(d) allows referral to 'a magistrate or court-appointed associate \
    judge who has training regarding psychoactive medications'. Must a magistrate have the \
    training too?"
  assumed := "Yes."

theorem trainingQualifiesBoth_settled : Settled trainingQualifiesBoth := sorry

/-- `deNovoDeadline`; see `de_novo_deadline_may_pass`. -/
def deNovoAfterThirtyDays : OpenQuestion where
  sections := [(.HS, "574.106")]
  question := "§ 574.106(e) wants the hearing de novo within 30 days of the application, but \
    a timely appeal can be filed after that day. Does the period still run from the \
    application?"
  assumed := "Yes: as written, and the party is still entitled to the hearing."

theorem deNovoAfterThirtyDays_settled : Settled deNovoAfterThirtyDays := sorry

/-- `inEffect`; see `pending_petition_conflicts_with_expiry`. -/
def pendingPetitionOutlivesExpiry : OpenQuestion where
  sections := [(.HS, "574.106"), (.HS, "574.110")]
  question := "§ 574.106(j) keeps an order in effect pending a petition to reauthorize or \
    modify it; § 574.110(a) says it expires with the services order, 'Except as provided \
    by Subsection (b)'. Which governs a petition still pending on that date?"
  assumed := "§ 574.106(j): the order remains in effect until the petition is acted on."

theorem pendingPetitionOutlivesExpiry_settled : Settled pendingPetitionOutlivesExpiry := sorry

/-- `authorityUnderL`. -/
def whoIsDescribedByB : OpenQuestion where
  sections := [(.HS, "574.106")]
  question := "§ 574.106(l) speaks of 'a patient described by Subsection (a-1)(2)(B)'. Is \
    that any patient who meets (2)(B), or only one whose order rested on it?"
  assumed := "Any patient who meets (2)(B)."

theorem whoIsDescribedByB_settled : Settled whoIsDescribedByB := sorry

/-- `permittedByOrder`. -/
def crossClassSubstitution : OpenQuestion where
  sections := [(.HS, "574.106")]
  question := "§ 574.106(h) says the order 'shall permit ... the substitution of a medication \
    within the same class'. Where the order names two classes, may a drug of one be replaced \
    by a drug of the other without a modification?"
  assumed := "Yes: both classes are authorized, and no class in the order changes."

theorem crossClassSubstitution_settled : Settled crossClassSubstitution := sorry

/-- `returnWhileRunning`. -/
def returnAfterExpiry : OpenQuestion where
  sections := [(.HS, "574.106"), (.HS, "574.110")]
  question := "§ 574.110(b) says an order 'continues to be in effect' for a patient returned to \
    a correctional facility. Which returns does it reach: one on the (a) date, or one while \
    only a pending petition under § 574.106(j) keeps the order open?"
  assumed := "A return on or before the (a) date; not a later one."

theorem returnAfterExpiry_settled : Settled returnAfterExpiry := sorry

/-- `inEffect`. -/
def inEffectOnLastDay : OpenQuestion where
  sections := [(.HS, "574.110")]
  question := "§ 574.110(a) says the order 'expires on' a date and (b) that it continues 'until \
    the earlier of' the listed dates. Is it in effect on that day itself?"
  assumed := "Yes, through the end of the day."

theorem inEffectOnLastDay_settled : Settled inEffectOnLastDay := sorry

/-- `expiry`. -/
def day180NotExtended : OpenQuestion where
  sections := [(.HS, "574.110"), (.GV, "311.014")]
  question := "If the 180th day after the return under § 574.110(b)(1) is a Saturday, Sunday \
    or legal holiday, does Gov't Code § 311.014(b) extend the order to the next day that is \
    not one?"
  assumed := "No: the order ends on the 180th day."

theorem day180NotExtended_settled : Settled day180NotExtended := sorry

/-- `violationGrade`. -/
def culpableMentalState : OpenQuestion where
  sections := [(.HS, "841.085"), (.PE, "1.03"), (.PE, "6.02")]
  question := "§ 841.085(a) names no culpable mental state. Does it plainly dispense with one, \
    or is one required under Penal Code § 6.02(b)?"
  assumed := "One is required, and recklessness suffices (§ 6.02(c))."

theorem culpableMentalState_settled : Settled culpableMentalState := sorry

/-- `findings841`. -/
def findingsAddNoElement : OpenQuestion where
  sections := [(.HS, "841.001"), (.HS, "841.003")]
  question := "§ 841.001 finds that predators' abnormality is not amenable to traditional \
    treatment and makes them likely to engage in 'repeated predatory acts'; § 841.003(a) \
    asks for likelihood of 'a predatory act'. Do the findings add anything the state must \
    prove?"
  assumed := "No: they state purpose, and § 841.003 gives the elements."

theorem findingsAddNoElement_settled : Settled findingsAddNoElement := sorry

/-- `modificationValid`. -/
def modificationKeepsMandatory : OpenQuestion where
  sections := [(.HS, "841.082")]
  question := "§ 841.082(e) lets the committing court modify the requirements 'at any time'. \
    May a modification drop one that (a) says the requirements 'shall include'?"
  assumed := "No."

theorem modificationKeepsMandatory_settled : Settled modificationKeepsMandatory := sorry

end CaseLaw

end TxLaw.Rules.HS.MedicationAndPredatorCommitment
