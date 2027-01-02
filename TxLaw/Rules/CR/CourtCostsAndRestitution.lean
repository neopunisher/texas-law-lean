import TxLaw.Rules.Core
import TxLaw.Rules.LG.ConsolidatedCourtCosts

/-!
# Code of Criminal Procedure arts. 103.001, 102.011, 102.073, 42.037, 42.15:
# costs, peace officer fees, restitution, fines

Written from the official text as downloaded (current through the 89th
Legislature, 2nd Called Session, 2025).

**Modelled:**
* art. 103.001 (`Bill`): when a cost is payable, in a justice or municipal
  court (a) and in any other court (b); the single rule for costs incurred
  before June 19, 2015.
* art. 102.011 (`PeaceOfficer`): each fee of (a)(1)-(8), which agency the
  warrant fee is for, mileage, meals and lodging (b), attaching a witness (c),
  examining trials (d), one fee for each arrest (e), overtime (i); the $50
  warrant fee for offenses committed before September 1, 2025.
* art. 102.073 (`SingleAction`): one assessment of each cost in a single
  criminal action (a), the highest category (b), the fine-only exception (c),
  and the date the article began to apply.
* art. 42.037 (`Restitution`): every subsection, (a)-(x).
* art. 42.15 (`FinesAndCosts`): (a), (a-1), (a-2), (b)-(f).

Money is in cents: `$75` is `75_00`.

**Transitions the codified text does not carry** (read from the session laws):
H.B. 2282 (2025) raised the warrant fee from $50 to $75 only for "an offense
committed on or after" September 1, 2025, an offense being committed before
then "if any element of the offense occurred before that date" (modelled).
S.B. 740 (2015), adding art. 102.073, "applies to a court cost or fee imposed
on or after" September 1, 2015, whenever the offense was committed (modelled).
S.B. 287 (2015) amended art. 103.001 for "a cost incurred on or after" June 19,
2015 (modelled). The 2017 addition of the inquiry in art. 42.15(a-1) and the
2021 amendment requiring it on the record apply, by their own sections, to
sentencings and to fines and costs from before as well as after (*Gates v.
State* and *Hernandez-Faced v. State* quote them); neither date is modelled.

**Not modelled:** older texts of art. 42.037 and art. 42.15; older texts of
art. 102.011 other than the $50 warrant fee; amounts of the
costs that other statutes set (see `TxLaw.Rules.LG.ConsolidatedCourtCosts` for
the consolidated fees and `TxLaw.Rules.CR.FineDischargeCredits` for art. 43.09);
art. 43.091 and art. 45A.257 waiver standards, and community service under
arts. 45A.254, 45A.459 and 45A.460 beyond what art. 42.15 says; correction of
costs (art. 103.008), barred costs (art. 103.002) and collection; revocation
procedure (art. 42A.751); the crime victims' compensation definitions of
Chapter 56B; the elements of the Penal Code and Business and Commerce Code
offenses that art. 42.037 names (each is given as the offense of conviction
and findings); the due process limits courts put on restitution (a factual
basis; only victims of the offense charged). This is a reading aid, not legal
advice.

**Stated as theorems or questions, not settled quietly:** arts. 102.011(e) and 102.073(a)
in one action with two arrests (`arrest_fee_readings_differ`); the $5 cap of
102.011(d) (`d_readings_differ`); whether returned property offsets the value
on the date of loss (`b1B_readings_differ`); whether several counts of one
fine-only offense are within the exception of art. 102.073(c)
(`count_readings_differ`); 42.037(s)(4) refers to a
"Subsection (g)(4)" that the current article does not have
(`CaseLaw.graffitiRoute`).
-/

namespace TxLaw.Rules.CR.CourtCostsAndRestitution

/-! ## Art. 103.001: costs payable -/

namespace Bill

/-- The court, as art. 103.001 divides them. -/
inductive CourtKind where
  | justice | municipal | other
  deriving DecidableEq, Repr

/-- The written bill of costs, as the article asks about it. -/
structure CostBill where
  /-- "produced" -/
  produced : Bool := false
  /-- "ready to be produced" (justice and municipal courts only). -/
  readyToBeProduced : Bool := false
  /-- "containing the items of cost" -/
  containsItems : Bool := false
  /-- "signed by the officer who charged the cost" -/
  signedByChargingOfficer : Bool := false
  /-- "or the officer who is entitled to receive payment for the cost" -/
  signedByPayeeOfficer : Bool := false
  /-- (b)(3): "provided to the person charged with the cost". -/
  providedToPerson : Bool := false
  deriving DecidableEq, Repr

/-- "signed by the officer who charged the cost or the officer who is entitled
to receive payment for the cost" -/
def CostBill.signed (x : CostBill) : Bool := x.signedByChargingOfficer || x.signedByPayeeOfficer

/-- (a): "In a justice or municipal court, a cost is not payable by the person
charged with the cost until a written bill is: (1) produced or ready to be
produced, containing the items of cost; and (2) signed by the officer ..." -/
def a (x : CostBill) : Bool := (x.produced || x.readyToBeProduced) && x.containsItems && x.signed

/-- (b): "In a court other than a justice or municipal court, a cost is not
payable by the person charged with the cost until a written bill containing the
items of cost is: (1) produced; (2) signed ...; and (3) provided to the person
charged with the cost." -/
def b (x : CostBill) : Bool := x.containsItems && x.produced && x.signed && x.providedToPerson

/-- The current article: the bar of (a) or of (b), by court. `true` means the
article no longer stands in the way of payment. -/
def payableNow (court : CourtKind) (x : CostBill) : Bool :=
  match court with
  | .justice | .municipal => a x
  | .other => b x

/-- June 19, 2015, when S.B. 287 took effect. -/
def sb287 : Day := date 2015 6 19

/-- The article for a cost incurred on a given day. Before S.B. 287 there was
one rule for every court: "produced or is ready to be produced, containing the
items of cost, signed by the officer ..." (quoted in *Johnson v. State*, 423
S.W.3d 385). -/
def payable (incurred : Day) (court : CourtKind) (x : CostBill) : Bool :=
  if sb287 ≤ incurred then payableNow court x else a x

/-- A bill that satisfies (b) satisfies (a). -/
theorem b_implies_a (x : CostBill) (h : b x = true) : a x = true := by
  simp only [b, Bool.and_eq_true] at h
  simp [a, h.1.1.1, h.1.1.2, h.1.2]

/-- Without a signature no cost is payable, in any court, on any date. -/
theorem unsigned_never_payable (d : Day) (court : CourtKind) (x : CostBill)
    (h : x.signed = false) : payable d court x = false := by
  cases court <;> simp [payable, payableNow, a, b, h]

-- A signed, itemized bill that is ready but not yet printed: enough in a
-- justice court, not in a district court.
def readyBill : CostBill :=
  { readyToBeProduced := true, containsItems := true, signedByPayeeOfficer := true }
#guard a readyBill && !b readyBill
#guard payableNow .municipal readyBill && !payableNow .other readyBill
-- Produced and signed but never given to the person: not payable in district court.
#guard !b { produced := true, containsItems := true, signedByChargingOfficer := true }
#guard b { produced := true, containsItems := true, signedByChargingOfficer := true,
           providedToPerson := true }
#guard payable (date 2015 6 18) .other readyBill && !payable (date 2015 6 19) .other readyBill

end Bill

/-! ## Art. 102.011: reimbursement fees for services of peace officers -/

namespace PeaceOfficer

/-- (a)(1): what the notice to appear follows. "violation of a traffic law,
municipal ordinance, or penal law of this state". -/
inductive LawViolated where
  | trafficLaw | municipalOrdinance | penalLawOfThisState | otherLaw
  deriving DecidableEq, Repr

/-- (a)(2): "an issued arrest warrant, capias, or capias pro fine". -/
inductive WarrantKind where
  | arrestWarrant | capias | capiasProFine
  deriving DecidableEq, Repr

structure Warrant where
  kind : WarrantKind := .arrestWarrant
  /-- The day it was executed, if it was. -/
  executed : Option Day := none
  /-- The day the executing agency asked the court to impose the fee, if it did. -/
  requested : Option Day := none

/-- The services (a) prices. -/
inductive Service where
  /-- (1): "issuing a written notice to appear in court following the
  defendant's violation of ..." -/
  | noticeToAppear (law : LawViolated)
  /-- (1): "for making an arrest without a warrant". -/
  | arrestWithoutWarrant
  /-- (2) -/
  | warrant (kind : WarrantKind)
  /-- (3): "summoning a witness". -/
  | summonWitness
  /-- (4): "serving a writ not otherwise listed in this article". -/
  | serveOtherWrit
  /-- (5): "taking and approving a bond and, if necessary, returning the bond
  to the courthouse". -/
  | bond
  /-- (6): "commitment or release". -/
  | commitmentOrRelease
  /-- (7): "summoning a jury, if a jury is summoned". -/
  | summonJury (jurySummoned : Bool)
  /-- (8): "each day's attendance of a prisoner in a habeas corpus case if the
  prisoner has been remanded to custody or held to bail". -/
  | habeasAttendance (days : Nat) (remandedToCustody heldToBail : Bool)
  deriving DecidableEq, Repr

/-- September 1, 2025, when H.B. 2282 took effect. -/
def hb2282 : Day := date 2025 9 1

/-- (a)(2) with H.B. 2282 § 2: "$75", and "$50" for an offense "committed before
the effective date", which it is "if any element of the offense occurred before
that date". `firstElement` is the day of the earliest element. -/
def warrantFee (firstElement : Day) : Cents := if hb2282 ≤ firstElement then 75_00 else 50_00

/-- (a): the fee for one service in a case whose offense began on
`firstElement`. Only (2) has changed with that date. -/
def serviceFee (firstElement : Day) : Service → Cents
  | .noticeToAppear law => if law = .otherLaw then 0 else 5_00
  | .arrestWithoutWarrant => 5_00
  | .warrant _ => warrantFee firstElement
  | .summonWitness => 5_00
  | .serveOtherWrit => 35_00
  | .bond => 10_00
  | .commitmentOrRelease => 5_00
  | .summonJury summoned => if summoned then 5_00 else 0
  | .habeasAttendance days remanded heldToBail => if remanded || heldToBail then days * 8_00 else 0

/-- (a): "A defendant convicted of a felony or a misdemeanor shall pay the
following reimbursement fees". Every offense is one or the other, so the test is
conviction. -/
def a (convicted : Bool) (firstElement : Day) (services : List Service) : Cents :=
  if convicted then (services.map (serviceFee firstElement)).sum else 0

/-- (a)(2)(A): the last day for the executing agency's request, "not later than
the 15th day after the date of the execution". A weekend or holiday extends it
(Gov't Code 311.014(b)). -/
def requestDeadline (holiday : Holidays) (executed : Day) : Day :=
  (executed.plus 15).rollPast fun d => isWeekend d || holiday d

/-- (a)(2)(A): the fee is for the executing agency, "if the agency requests of
the court, not later than the 15th day after the date of the execution". -/
def a2A (holiday : Holidays) (w : Warrant) : Bool :=
  match w.executed, w.requested with
  | some e, some r => r ≤ requestDeadline holiday e
  | _, _ => false

/-- (a)(2)(B): the fee is for the processing agency if "(i) the arrest warrant or
capias was not executed; or (ii) the executing law enforcement agency failed to
request the fee within the period required by Paragraph (A)".
**A choice:** (A) and (B) name only "the arrest warrant or capias", though (2)
also prices a capias pro fine; a capias pro fine is shared out the same way
(`CaseLaw.capiasProFineAgency`). -/
def a2B (holiday : Holidays) (w : Warrant) : Bool :=
  w.executed.isNone || (w.executed.isSome && !a2A holiday w)

/-- The agency for whose services the warrant fee is imposed. -/
inductive Agency where
  | executing | processing
  deriving DecidableEq, Repr

def a2Agency (holiday : Holidays) (w : Warrant) : Agency :=
  if a2A holiday w then .executing else .processing

/-- **Exactly one of (A) and (B) applies.** -/
theorem a2_one_agency (holiday : Holidays) (w : Warrant) : a2B holiday w = !a2A holiday w := by
  unfold a2B a2A
  cases w.executed <;> simp

/-- The period is never shorter than the 15 days the text gives. -/
theorem fifteen_days_at_least (holiday : Holidays) (e : Day) : e.plus 15 ≤ requestDeadline holiday e :=
  Day.le_rollPast _ _ _

/-- "29 cents per mile" (b). -/
def mileRate : Cents := 29

/-- The services (b) lists. -/
inductive MileageService where
  /-- (1): "conveying a prisoner after conviction to the county jail". -/
  | toJailAfterConviction
  /-- (2): "conveying a prisoner arrested on a warrant or capias issued in
  another county to the court or jail of the county". -/
  | fromOtherCountyArrest
  /-- (3): "traveling to execute criminal process, to summon or attach a
  witness, and to execute process not otherwise described". -/
  | processOrWitnessTravel
  deriving DecidableEq, Repr

/-- The travel (b) asks about. Miles are "to perform [the] service ... and to
return", reckoned by "the railroad or the most practical route by private
conveyance". -/
structure Travel where
  /-- `none`: a service (b) does not list. -/
  service : Option MileageService := none
  /-- "the service provided is the execution of a writ" -/
  executingWrit : Bool := false
  /-- The persons the writ is directed to. -/
  persons : Nat := 1
  /-- The writs the officer executes in the case. -/
  writs : Nat := 1
  /-- Round-trip miles reckoned writ by writ and person by person. -/
  reckonedMiles : Nat := 0
  /-- Miles "actually and necessarily traveled". -/
  actualMiles : Nat := 0
  deriving DecidableEq, Repr

/-- (b), second sentence: "the writ is directed to two or more persons or the
officer executes more than one writ in a case". -/
def Travel.onlyActual (t : Travel) : Bool := t.executingWrit && (2 ≤ t.persons || 2 ≤ t.writs)

/-- (b): the miles charged. -/
def bMiles (t : Travel) : Nat :=
  match t.service with
  | none => 0
  | some _ => if t.onlyActual then t.actualMiles else t.reckonedMiles

/-- (b): mileage, owed by "a defendant required to pay reimbursement fees under
this article". -/
def b (requiredToPayFees : Bool) (t : Travel) : Cents :=
  if requiredToPayFees then bMiles t * mileRate else 0

/-- One meal or lodging expense the officer incurred. -/
structure Expense where
  amount : Cents
  /-- "necessary and reasonable" -/
  necessaryAndReasonable : Bool := true
  /-- What Gov't Code 611.001 allows for it ("reasonable and necessary under
  guidelines issued by the Texas Ethics Commission"). -/
  allowedBy611 : Cents
  deriving DecidableEq, Repr

/-- (b), meals and lodging: "to the extent such expenses meet the requirements
of Section 611.001". -/
def bExpense (requiredToPayFees : Bool) (listedService : Bool) (x : Expense) : Cents :=
  if requiredToPayFees && listedService && x.necessaryAndReasonable then min x.amount x.allowedBy611
  else 0

/-- (c): attaching a witness "on the order of a court outside the county": "$10
per day or part of a day spent ... conveying the witness and actual necessary
expenses for travel". -/
structure Attachment where
  orderOfCourtOutsideCounty : Bool := true
  /-- Days on which any part was spent conveying the witness. -/
  daysOrParts : Nat
  /-- "actual necessary expenses for travel by the most practical public
  conveyance" -/
  travelExpense : Cents := 0
  /-- "the officer must make a sworn statement of the expenses" -/
  swornStatement : Bool := false
  /-- "and the judge issuing the attachment must approve the statement" -/
  judgeApproved : Bool := false
  deriving DecidableEq, Repr

/-- (c): the sworn statement and approval condition the expenses ("In order to
receive expenses under this subsection"), not the $10 a day. -/
def c (x : Attachment) : Cents :=
  if x.orderOfCourtOutsideCounty then
    x.daysOrParts * 10_00 + (if x.swornStatement && x.judgeApproved then x.travelExpense else 0)
  else 0

/-- (d): the sheriff or constable "who serves process and attends an examining
trial in a felony or a misdemeanor case". `trialFees` are the fees "allowed for
those services in the trial". -/
structure ExaminingTrial where
  servesProcess : Bool := true
  attends : Bool := true
  trialFees : List Cents
  deriving Repr

/-- (d): "the same reimbursement fees ..., not to exceed $5".
**A choice:** the $5 caps everything paid for the services at the examining
trial together (`CaseLaw.examiningTrialCap`). -/
def d (x : ExaminingTrial) : Cents :=
  if x.servesProcess && x.attends then min x.trialFees.sum 5_00 else 0

/-- The other reading of (d): $5 caps each fee separately. -/
def dPerFee (x : ExaminingTrial) : Cents :=
  if x.servesProcess && x.attends then (x.trialFees.map (min · 5_00)).sum else 0

/-- How an arrest was made: both ways are priced, by (a)(1) and (a)(2). -/
inductive ArrestBy where
  | withoutWarrant
  | onWarrant (kind : WarrantKind)
  deriving DecidableEq, Repr

/-- One arrest of the defendant. -/
structure Arrest where
  how : ArrestBy
  /-- "arising out of the offense for which the defendant has been convicted" -/
  arisesFromOffense : Bool := true
  /-- "the defendant was also arrested at the same time for another offense" -/
  alsoForAnotherOffense : Bool := false
  deriving DecidableEq, Repr

/-- (e): the fees of (a)(1) and (2) "shall be assessed on conviction, regardless
of whether the defendant was also arrested at the same time for another offense,
and shall be assessed for each arrest made ... arising out of the offense".
`alsoForAnotherOffense` is therefore not read. -/
def e (convicted : Bool) (firstElement : Day) (arrests : List Arrest) : Cents :=
  a convicted firstElement <| (arrests.filter (·.arisesFromOffense)).map fun x =>
    match x.how with
    | .withoutWarrant => .arrestWithoutWarrant
    | .onWarrant k => .warrant k

/-- (e): whether another offense was behind the same arrest changes nothing. -/
theorem e_ignores_other_offense (convicted : Bool) (f : Day) (arrests : List Arrest) (v : Bool) :
    e convicted f (arrests.map fun x => { x with alsoForAnotherOffense := v })
      = e convicted f arrests := by
  have h : ((arrests.map fun x => { x with alsoForAnotherOffense := v }).filter
        (·.arisesFromOffense))
      = (arrests.filter (·.arisesFromOffense)).map fun x => { x with alsoForAnotherOffense := v } := by
    induction arrests with
    | nil => rfl
    | cons x xs ih =>
      simp only [List.map_cons, List.filter_cons]
      split <;> simp [ih]
  unfold e
  rw [h, List.map_map]
  rfl

/-- What the overtime was spent on, for (i). -/
inductive Overtime where
  | testifyingInTrial | travelToTestify | travelFromTestifying | somethingElse
  deriving DecidableEq, Repr

/-- (i): "the costs of overtime paid to a peace officer for time spent
testifying in the trial of the case or for traveling to or from testifying". -/
def i (requiredToPayFees : Bool) (use : Overtime) (paid : Cents) : Cents :=
  if requiredToPayFees && use != .somethingElse then paid else 0

-- A traffic notice, a summoned witness and a jury that was never summoned: $10.
#guard a true (date 2026 1 1) [.noticeToAppear .trafficLaw, .summonWitness, .summonJury false] == 10_00
#guard a false (date 2026 1 1) [.serveOtherWrit, .bond] == 0
#guard a true (date 2026 1 1) [.serveOtherWrit, .bond, .commitmentOrRelease] == 50_00
#guard a true (date 2026 1 1) [.habeasAttendance 3 false true] == 24_00
#guard a true (date 2026 1 1) [.habeasAttendance 3 false false] == 0
#guard warrantFee (date 2025 8 31) == 50_00 && warrantFee (date 2025 9 1) == 75_00
-- Executed Tuesday 6 January 2026: the 15th day is Wednesday the 21st.
#guard a2A noHolidays { executed := some (date 2026 1 6), requested := some (date 2026 1 21) }
#guard a2B noHolidays { executed := some (date 2026 1 6), requested := some (date 2026 1 22) }
-- Executed Friday 2 January 2026: the 15th day is Saturday the 17th, so Monday the 19th.
#guard requestDeadline noHolidays (date 2026 1 2) == date 2026 1 19
#guard a2Agency noHolidays { executed := none } == .processing
#guard a2Agency noHolidays { executed := some (date 2026 1 6), requested := none } == .processing
-- 100 miles to fetch a prisoner: $29. Three writs on one 100-mile trip: still $29.
#guard b true { service := some .fromOtherCountyArrest, reckonedMiles := 100, actualMiles := 100 } == 29_00
#guard b true { service := some .processOrWitnessTravel, executingWrit := true, writs := 3,
                reckonedMiles := 300, actualMiles := 100 } == 29_00
#guard b true { service := none, reckonedMiles := 100 } == 0
#guard bExpense true true { amount := 200_00, allowedBy611 := 150_00 } == 150_00
#guard c { daysOrParts := 2, travelExpense := 40_00 } == 20_00
#guard c { daysOrParts := 2, travelExpense := 40_00, swornStatement := true, judgeApproved := true }
  == 60_00
#guard d { trialFees := [5_00, 5_00] } == 5_00
#guard d { attends := false, trialFees := [5_00] } == 0
-- Arrested without a warrant, then again on a capias: $5 and $75.
#guard e true (date 2026 1 1) [{ how := .withoutWarrant, alsoForAnotherOffense := true },
                               { how := .onWarrant .capias }] == 80_00
#guard e true (date 2026 1 1) [{ how := .onWarrant .capias, arisesFromOffense := false }] == 0
#guard i true .travelToTestify 120_00 == 120_00 && i true .somethingElse 120_00 == 0

/-- **The two readings of the $5 cap differ** when two fees are allowed. -/
theorem d_readings_differ :
    d { trialFees := [5_00, 5_00] } = 5_00 ∧ dPerFee { trialFees := [5_00, 5_00] } = 10_00 := by
  decide

end PeaceOfficer

/-! ## Art. 102.073: one assessment in a single criminal action -/

namespace SingleAction

/-- One conviction: an offense, or one count of it. -/
structure Conviction where
  category : Grade
  deriving DecidableEq, Repr

/-- One count the action alleges. -/
structure Allegation where
  /-- Which offense it charges: "multiple counts of the same offense" share the
  number. -/
  offense : Nat
  /-- "punishable by fine only" -/
  fineOnly : Bool
  deriving DecidableEq, Repr

structure Action where
  /-- "a single criminal action". The article does not define it; a finding. -/
  single : Bool := true
  /-- The counts the action alleges. -/
  alleged : List Allegation
  convictions : List Conviction
  deriving DecidableEq, Repr

/-- (c): "a single criminal action alleging only the commission of two or more
offenses punishable by fine only". It looks at what is alleged, not at what the
defendant is convicted of.
**A choice:** several counts of one offense are not "two or more offenses",
because (a) names "multiple counts of the same offense" beside them and (c) does
not (`CaseLaw.countsOfOneFineOnlyOffense`). -/
def c (x : Action) : Bool :=
  x.single && 2 ≤ (x.alleged.map (·.offense)).eraseDups.length && x.alleged.all (·.fineOnly)

/-- The other reading of (c): each count alleges an offense of its own (art.
21.24(a) has "each offense stated in a separate count"), so any two fine-only
counts are enough. -/
def cEachCount (x : Action) : Bool :=
  x.single && 2 ≤ x.alleged.length && x.alleged.all (·.fineOnly)

/-- (a), its reach: "a single criminal action in which a defendant is convicted
of two or more offenses or of multiple counts of the same offense", less (c). -/
def a (x : Action) : Bool := x.single && 2 ≤ x.convictions.length && !c x

/-- (a): "may assess each court cost or fee only once". The most times one cost
may be assessed: once where the article applies, and otherwise once for each
conviction, the article setting no limit. -/
def aMost (x : Action) : Nat := if a x then 1 else x.convictions.length

/-- The higher of two grades. -/
def higher (g h : Grade) : Grade := if g.rank ≤ h.rank then h else g

/-- (b): "the highest category of offense that is possible based on the
defendant's convictions". -/
def bCategory : List Conviction → Option Grade
  | [] => none
  | x :: xs => some ((xs.map (·.category)).foldl higher x.category)

/-- (b): a cost "the amount of which is determined according to the category of
offense", assessed in a case the article reaches. `none` where it does not. -/
def b (amount : Grade → Cents) (x : Action) : Option Cents :=
  if a x then (bCategory x.convictions).map amount else none

/-- September 1, 2015: S.B. 740 reaches "a court cost or fee imposed on or
after" that day, whenever the offense was committed. -/
def applies (imposed : Day) (x : Action) : Bool := date 2015 9 1 ≤ imposed && a x

theorem higher_rank_left (g h : Grade) : g.rank ≤ (higher g h).rank := by
  unfold higher; split
  · assumption
  · exact Nat.le_refl _

theorem higher_rank_right (g h : Grade) : h.rank ≤ (higher g h).rank := by
  unfold higher; split
  · exact Nat.le_refl _
  · omega

theorem foldl_higher_ge (l : List Grade) (g : Grade) :
    g.rank ≤ (l.foldl higher g).rank ∧ ∀ h ∈ l, h.rank ≤ (l.foldl higher g).rank := by
  induction l generalizing g with
  | nil => exact ⟨Nat.le_refl _, fun _ h => absurd h List.not_mem_nil⟩
  | cons y ys ih =>
    obtain ⟨h1, h2⟩ := ih (higher g y)
    refine ⟨Nat.le_trans (higher_rank_left g y) h1, fun h hm => ?_⟩
    rcases List.mem_cons.mp hm with rfl | hm
    · exact Nat.le_trans (higher_rank_right g _) h1
    · exact h2 h hm

/-- The category (b) picks is at least that of every conviction. -/
theorem b_is_highest (l : List Conviction) (g : Grade) (h : bCategory l = some g) :
    ∀ x ∈ l, x.category ≤ g := by
  cases l with
  | nil => simp [bCategory] at h
  | cons y ys =>
    simp only [bCategory, Option.some.injEq] at h
    subst h
    intro x hx
    obtain ⟨h1, h2⟩ := foldl_higher_ge (ys.map (·.category)) y.category
    show x.category.rank ≤ _
    rcases List.mem_cons.mp hx with rfl | hx
    · exact h1
    · exact h2 _ (List.mem_map.mpr ⟨x, hx, rfl⟩)

/-- (c) takes a fine-only action wholly outside (a). -/
theorem c_excludes (x : Action) (h : c x = true) : a x = false := by
  simp [a, h]

/-- A felony and a Class A misdemeanor tried together. -/
def mixed : Action :=
  { alleged := [⟨1, false⟩, ⟨2, false⟩], convictions := [⟨.classA⟩, ⟨.third⟩] }
#guard a mixed && aMost mixed == 1 && bCategory mixed.convictions == some .third
#guard !c mixed
-- Two traffic tickets in one action: (c), so no once-only limit.
#guard c { alleged := [⟨1, true⟩, ⟨2, true⟩], convictions := [⟨.classC⟩, ⟨.classC⟩] }
#guard aMost { alleged := [⟨1, true⟩, ⟨2, true⟩], convictions := [⟨.classC⟩, ⟨.classC⟩] } == 2
-- Two counts of one fine-only offense and a count of another: two offenses, so (c).
#guard c { alleged := [⟨1, true⟩, ⟨1, true⟩, ⟨2, true⟩], convictions := [⟨.classC⟩, ⟨.classC⟩] }
-- A jailable offense alleged with two fine-only ones, convicted only of the latter: (c)
-- does not apply, because the action did not allege only fine-only offenses.
#guard a { alleged := [⟨1, false⟩, ⟨2, true⟩, ⟨3, true⟩], convictions := [⟨.classC⟩, ⟨.classC⟩] }

/-- Two counts of the same Class C offense, convicted on both. -/
def twoCounts : Action :=
  { alleged := [⟨1, true⟩, ⟨1, true⟩], convictions := [⟨.classC⟩, ⟨.classC⟩] }

/-- **The two readings of (c) differ** on several counts of one fine-only
offense: on the one computed (a) reaches the action and each cost may be
assessed once; on the other the article does not apply. -/
theorem count_readings_differ :
    c twoCounts = false ∧ a twoCounts = true ∧ aMost twoCounts = 1 ∧
    cEachCount twoCounts = true := by
  decide
#guard !applies (date 2015 8 31) mixed && applies (date 2015 9 1) mixed

open TxLaw.Rules.LG.ConsolidatedCourtCosts (localFee stateFee)

/-- **The highest category is not the highest amount.** For a felony and a Class
A misdemeanor in one action, (b) assesses the local consolidated fee of the
felony, $105 (Local Gov't Code 134.101), though the misdemeanor's is $123
(134.102). With the state fee the felony's is also the larger, $185 (133.102). -/
theorem b_highest_category_not_highest_amount :
    b (fun g => localFee { offense := .graded g }) mixed = some 105_00 ∧
    localFee { offense := .graded .classA } = 123_00 ∧
    b (fun g => stateFee { offense := .graded g }) mixed = some 185_00 := by
  decide

/-- One arrest's fee in one of the convictions of a single action. `arrest`
tells arrests apart. -/
structure ArrestFee where
  arrest : Nat
  fee : Cents
  deriving DecidableEq, Repr

/-- Arts. 102.011(e) and 102.073(a) together. (e) says the fee "shall be
assessed for each arrest"; 102.073(a) lets "each court cost or fee" be assessed
"only once".
**A choice:** the fee for one arrest is one fee: it is assessed once however
many convictions it is listed under, and each further arrest has its own
(`CaseLaw.arrestFeesInOneAction`). -/
def arrestFees (l : List ArrestFee) : Cents :=
  let rec go : List Nat → List ArrestFee → Cents
    | _, [] => 0
    | seen, x :: xs => if x.arrest ∈ seen then go seen xs else x.fee + go (x.arrest :: seen) xs
  go [] l

/-- The other reading: the warrant fee is one "fee", assessed once in the action
however many arrests there were. -/
def arrestFeesOnce (l : List ArrestFee) : Cents := (l.head?.map (·.fee)).getD 0

#guard arrestFees [⟨1, 75_00⟩, ⟨1, 75_00⟩] == 75_00

/-- **The two readings differ** when two convictions in one action rest on two
warrant arrests. -/
theorem arrest_fee_readings_differ :
    arrestFees [⟨1, 75_00⟩, ⟨2, 75_00⟩] = 150_00 ∧
    arrestFeesOnce [⟨1, 75_00⟩, ⟨2, 75_00⟩] = 75_00 := by
  decide

end SingleAction

/-! ## Art. 42.037: restitution -/

namespace Restitution

/-! ### (a): the power, and the duty to give reasons -/

/-- (a): "the court that sentences a defendant convicted of an offense may order
the defendant to make restitution". -/
def a (sentencingConvicted : Bool) : Bool := sentencingConvicted

/-- (a): restitution to the compensation to victims of crime fund only "to the
extent that fund has paid compensation to or on behalf of the victim". -/
def aFundMost (fundPaid : Cents) : Cents := fundPaid

inductive Extent where
  | none | partialOrder | full
  deriving DecidableEq, Repr

/-- (a): "If the court does not order restitution or orders partial restitution
..., the court shall state on the record the reasons". -/
def aMustStateReasons (x : Extent) : Bool := x != .full

#guard a true && !a false
#guard aMustStateReasons .none && aMustStateReasons .partialOrder && !aMustStateReasons .full
#guard aFundMost 300_00 == 300_00

/-! ### (b): what may be ordered -/

/-- (b)(1)(B): "return of the property is impossible or impractical or is an
inadequate remedy". -/
inductive ReturnObstacle where
  | impossible | impractical | inadequate
  deriving DecidableEq, Repr

/-- Property damaged, lost or destroyed. -/
structure PropertyLoss where
  /-- "damage to or loss or destruction of property of a victim" results from
  the offense. -/
  fromOffense : Bool := true
  obstacle : Option ReturnObstacle := none
  /-- "the value of the property on the date of the damage, loss, or destruction" -/
  valueAtLoss : Cents
  /-- "the value of the property on the date of sentencing" -/
  valueAtSentencing : Cents
  /-- "the value of any part of the property that is returned on the date the
  property is returned" -/
  returnedValue : Cents := 0
  deriving DecidableEq, Repr

/-- (b)(1)(A): the court may order the property returned "to the owner ... or
someone designated by the owner". -/
def b1A (p : PropertyLoss) : Bool := p.fromOffense

/-- (b)(1)(B): may order money only "if return of the property is impossible or
impractical or is an inadequate remedy". -/
def b1B (p : PropertyLoss) : Bool := p.fromOffense && p.obstacle.isSome

/-- (b)(1)(B): "the greater of: (i) the value ... on the date of the damage ...;
or (ii) the value ... on the date of sentencing, less the value of any part of
the property that is returned". The deduction stands inside (ii).
**A choice:** it is taken there only (`CaseLaw.returnedPartOffset`). The amount
does not depend on the grade of the offense (`CaseLaw.cappedByGrade_ruling`). -/
def b1Bamount (p : PropertyLoss) : Cents :=
  max p.valueAtLoss (p.valueAtSentencing - p.returnedValue)

/-- The other reading: what is returned comes off whichever value is greater. -/
def b1BamountLessReturn (p : PropertyLoss) : Cents :=
  max p.valueAtLoss p.valueAtSentencing - p.returnedValue

/-- Returned property never brings (b)(1)(B) below the value at the loss. -/
theorem b1B_at_least_value_at_loss (p : PropertyLoss) : p.valueAtLoss ≤ b1Bamount p :=
  Nat.le_max_left _ _

/-- **The readings differ when part comes back.** A $1,000 item, returned in part
worth $400: $1,000 as the deduction is placed, $600 if it comes off either
value. -/
theorem b1B_readings_differ :
    b1Bamount { valueAtLoss := 1_000_00, valueAtSentencing := 1_000_00, returnedValue := 400_00 }
      = 1_000_00 ∧
    b1BamountLessReturn
      { valueAtLoss := 1_000_00, valueAtSentencing := 1_000_00, returnedValue := 400_00 }
      = 600_00 := by
  decide

/-- (b)(2): "If the offense results in personal injury to a victim", restitution
"(A) [to] the victim for any expenses incurred by the victim as a result of the
offense". -/
def b2A (personalInjury : Bool) (expenses : List Cents) : Cents :=
  if personalInjury then expenses.sum else 0

/-- (b)(2)(B): or to the fund "to the extent that fund has paid compensation". -/
def b2B (personalInjury : Bool) (fundPaid : Cents) : Cents :=
  if personalInjury then fundPaid else 0

inductive Alternative where
  /-- "restitution by performing services instead of by paying money" -/
  | services
  /-- "restitution to a person or organization, other than the compensation to
  victims of crime fund, designated by the victim or the estate" -/
  | designee (isTheFund : Bool)
  deriving DecidableEq, Repr

/-- (b)(3): with the victim's or estate's consent, and "in addition to an order
under Subdivision (2)". -/
def b3 (consent orderUnderB2 : Bool) (x : Alternative) : Bool :=
  consent && orderUnderB2 && x != .designee true

#guard b1A { valueAtLoss := 1, valueAtSentencing := 1 }
#guard !b1B { valueAtLoss := 1, valueAtSentencing := 1 }
#guard b1B { obstacle := some .inadequate, valueAtLoss := 1, valueAtSentencing := 1 }
#guard b1Bamount { valueAtLoss := 500_00, valueAtSentencing := 900_00, returnedValue := 100_00 } == 800_00
#guard b2A true [100_00, 50_00] == 150_00 && b2A false [100_00] == 0
#guard b2B true 75_00 == 75_00
#guard b3 true true .services && b3 true true (.designee false)
#guard !b3 true true (.designee true) && !b3 false true .services && !b3 true false .services

/-! ### (c)-(e): what the court considers, a deceased victim, fairness -/

structure Considered where
  /-- (c)(1): "the amount of the loss sustained by any victim" -/
  lossAmount : Bool
  /-- (c)(1): "and the amount paid to or on behalf of the victim by the ...
  fund" -/
  fundPayments : Bool
  /-- (c)(2): "other factors the court deems appropriate". -/
  otherFactors : Bool := false
  deriving DecidableEq, Repr

/-- (c): the court "shall consider" (1); (2) is what it "deems appropriate". -/
def c (x : Considered) : Bool := x.lossAmount && x.fundPayments

inductive Payee where
  | victim | victimsEstate
  deriving DecidableEq, Repr

/-- (d): where restitution is ordered and "the victim is deceased the court
shall order the defendant to make restitution to the victim's estate". -/
def d (victimDeceased : Bool) : Payee := if victimDeceased then .victimsEstate else .victim

/-- (e): "as fair as possible to the victim or to the ... fund", and "may not
unduly complicate or prolong the sentencing process". Both are findings. -/
def e (asFairAsPossible undulyComplicatesOrProlongs : Bool) : Bool :=
  asFairAsPossible && !undulyComplicatesOrProlongs

#guard c { lossAmount := true, fundPayments := true }
#guard !c { lossAmount := true, fundPayments := false, otherFactors := true }
#guard d true == .victimsEstate && d false == .victim
#guard e true false && !e true true

/-! ### (f): compensation from others -/

/-- One victim's loss and who has covered, or will cover, parts of it. -/
structure Loss where
  total : Cents
  /-- Paid by the compensation to victims of crime fund. -/
  byFund : Cents := 0
  /-- "received or will receive compensation only from a source other than the
  ... fund": the part covered that way. -/
  byOthers : Cents := 0
  deriving DecidableEq, Repr

/-- (f)(1), first sentence: "The court may not order restitution for a loss for
which the victim has received or will receive compensation only from" another
source, so the victim's restitution leaves that part out.
**A choice:** it also leaves out what the fund paid, which (a) sends to the
fund, so that one dollar is not ordered twice (`CaseLaw.fundPaidPart`). -/
def f1VictimMost (x : Loss) : Cents := x.total - x.byOthers - x.byFund

/-- (f)(1), second sentence: "in the interest of justice, ... to any person who
has compensated the victim ... to the extent the person paid". -/
def f1CompensatorMost (interestOfJustice : Bool) (x : Loss) : Cents :=
  if interestOfJustice then x.byOthers else 0

/-- (f)(1), third sentence: "all restitution to a victim or to the ... fund be
made before any restitution to any other person". The first component goes to
the victim and fund (the text ranks neither), the second to others. -/
def f1Distribute (collected dueVictimAndFund dueOthers : Cents) : Cents × Cents :=
  let first := min collected dueVictimAndFund
  (first, min (collected - first) dueOthers)

/-- Nothing reaches anyone else until the victim and fund are paid in full. -/
theorem f1_priority (collected v o : Nat) (h : 0 < (f1Distribute collected v o).2) :
    (f1Distribute collected v o).1 = v := by
  simp only [f1Distribute] at *
  try unfold Cents at *
  omega

/-- No money is created. -/
theorem f1_within_collected (collected v o : Nat) :
    (f1Distribute collected v o).1 + (f1Distribute collected v o).2 ≤ collected := by
  simp only [f1Distribute]
  try unfold Cents at *
  omega

/-- (f)(2): a civil recovery from the person ordered to pay "is reduced by any
amount previously paid to the victim by the person under an order of
restitution". -/
def f2 (civilRecovery restitutionPaid : Cents) : Cents := civilRecovery - restitutionPaid

#guard f1VictimMost { total := 1_000_00, byFund := 200_00, byOthers := 300_00 } == 500_00
#guard f1CompensatorMost true { total := 1_000_00, byOthers := 300_00 } == 300_00
#guard f1CompensatorMost false { total := 1_000_00, byOthers := 300_00 } == 0
#guard f1Distribute 600_00 500_00 300_00 == (500_00, 100_00)
#guard f1Distribute 400_00 500_00 300_00 == (400_00, 0)
#guard f2 5_000_00 1_200_00 == 3_800_00

/-! ### (g)-(g-2): when and how it is paid -/

/-- The sentence, as (g)(1)-(3) sorts it. -/
inductive Sentence where
  /-- (g)(1): "probation is ordered"; the day the period of probation ends. -/
  | probation (periodEnds : Day)
  /-- (g)(2): no probation; the day "the term of imprisonment imposed" ends. -/
  | imprisonmentNoProbation (termEnds : Day)
  /-- (g)(3): "any other case"; "the date of sentencing". -/
  | other (sentenced : Day)

/-- (g): the latest the period may end or the last installment fall due.
**A choice:** the five years of (2) and (3) are a period under Gov't Code
311.014(b), so one ending on a weekend or holiday runs to the next working day;
the period of probation of (1) ends when it ends (`CaseLaw.fiveYearWeekend`). -/
def gLatest (holiday : Holidays) : Sentence → Day
  | .probation ends => ends
  | .imprisonmentNoProbation ends =>
      (plusYears ends 5).rollPast fun d => isWeekend d || holiday d
  | .other sentenced => (plusYears sentenced 5).rollPast fun d => isWeekend d || holiday d

/-- (g): "may not be later than" that day. -/
def g (holiday : Holidays) (s : Sentence) (lastDue : Day) : Bool := lastDue ≤ gLatest holiday s

/-- (g-1): "If the court does not provide otherwise, the defendant shall make
restitution immediately". `ordered` is the day of the order. -/
def g1 (provided : Option Day) (ordered : Day) : Day := provided.getD ordered

inductive Route where
  /-- (g-2)(1): to "the person or agency that will accept and forward" payments. -/
  | forwarder
  /-- (g-2)(2): "directly to the victim or other person eligible". -/
  | direct
  /-- (g-2)(3): to "a community supervision and corrections department for
  transfer". -/
  | supervisionDepartment
  /-- (n)(2): directly to the child support registry or agency. -/
  | childSupportRegistry
  /-- (s)(4): to "the defendant's supervising officer". -/
  | supervisingOfficer
  deriving DecidableEq, Repr

/-- (g-2): the three routes an order may require, "Except as provided by
Subsection (n)". -/
def g2 : Route → Bool
  | .forwarder | .direct | .supervisionDepartment => true
  | .childSupportRegistry | .supervisingOfficer => false

-- 1 June 2030 is a Saturday: a probation period ending then is not extended.
#guard g noHolidays (.probation (date 2030 6 1)) (date 2030 6 1)
#guard !g noHolidays (.probation (date 2030 6 1)) (date 2030 6 3)
#guard g noHolidays (.imprisonmentNoProbation (date 2028 3 1)) (date 2033 3 1)
#guard !g noHolidays (.imprisonmentNoProbation (date 2028 3 1)) (date 2033 3 2)
#guard gLatest noHolidays (.other (date 2024 2 29)) == date 2029 2 28
-- Five years after 1 June 2025 is a Saturday, so Monday the 3rd.
#guard gLatest noHolidays (.other (date 2025 6 1)) == date 2030 6 3
#guard g1 none (date 2026 5 4) == date 2026 5 4 && g1 (some (date 2026 9 1)) (date 2026 5 4) == date 2026 9 1
#guard g2 .direct && !g2 .childSupportRegistry

/-- Payment on the day of sentencing is always within (g)(3). -/
theorem g_immediate_ok (holiday : Holidays) (sentenced : Day) :
    g holiday (.other sentenced) sentenced = true :=
  decide_eq_true (Nat.le_trans (le_plusYears sentenced 5) (Day.le_rollPast _ _ _))

/-! ### (h)-(m): supervision, disputes, civil effect -/

inductive Release where
  | none | communitySupervision | parole | mandatorySupervision
  deriving DecidableEq, Repr

/-- (h): the court or parole panel "shall order the payment of restitution
ordered under this article as a condition". -/
def hMustCondition (r : Release) (restitutionOrdered : Bool) : Bool :=
  r != .none && restitutionOrdered

/-- (h): "may revoke ... if the defendant fails to comply with the order". -/
def hMayRevoke (r : Release) (restitutionOrdered failedToComply : Bool) : Bool :=
  hMustCondition r restitutionOrdered && failedToComply

/-- (h)(1)-(6). -/
inductive RevocationFactor where
  | employmentStatus | earningAbility | financialResources | willfulness
  | otherCircumstances | victimResources
  deriving DecidableEq, Repr

def RevocationFactor.all : List RevocationFactor :=
  [.employmentStatus, .earningAbility, .financialResources, .willfulness,
   .otherCircumstances, .victimResources]

/-- (h): in deciding whether to revoke, the court or panel "shall consider" all
six. -/
def hConsidered (l : List RevocationFactor) : Bool := RevocationFactor.all.all (l.contains ·)

/-- (i): the court "may require" a defendant on community supervision to
reimburse the fund "for any amounts paid from that fund to or on behalf of a
victim"; there "victim" "has the meaning assigned by Article 56B.003". -/
def i (onCommunitySupervision victimUnder56B : Bool) (fundPaid : Cents) : Cents :=
  if onCommunitySupervision && victimUnder56B then fundPaid else 0

/-- (j): where the court orders the supervision department to gather
information, the officer reports it, and the court "shall permit the defendant
and the prosecuting attorney to read the report". -/
def jMayBeRead (ordered defendantPermitted prosecutorPermitted : Bool) : Bool :=
  !ordered || (defendantPermitted && prosecutorPermitted)

inductive DisputeIssue where
  | amountOfLoss | defendantsFinancialResources | needsOfDefendantAndDependents | otherMatter
  deriving DecidableEq, Repr

inductive Party where
  | prosecutingAttorney | defendant
  /-- "the party designated by the court as justice requires" -/
  | designatedByCourt
  deriving DecidableEq, Repr

/-- (k): who bears the burden. -/
def kBurden : DisputeIssue → Party
  | .amountOfLoss => .prosecutingAttorney
  | .defendantsFinancialResources | .needsOfDefendantAndDependents => .defendant
  | .otherMatter => .designatedByCourt

/-- (k): "The standard of proof is a preponderance of the evidence": the party
with the burden carries it if the fact is more likely than not. -/
def k (moreLikelyThanNot : Bool) : Bool := moreLikelyThanNot

structure LaterSuit where
  /-- "Conviction of a defendant for an offense involving the act giving rise to
  restitution" -/
  convictedOfOffenseWithTheAct : Bool := true
  /-- "any subsequent federal civil proceeding or state civil proceeding" -/
  subsequentCivil : Bool := true
  /-- "brought by the victim" -/
  broughtByVictim : Bool := true
  /-- "to the extent consistent with state law" -/
  consistentWithStateLaw : Bool := true
  deriving DecidableEq, Repr

/-- (l): the defendant is estopped "from denying the essential allegations of
that offense". -/
def l (x : LaterSuit) : Bool :=
  x.convictedOfOffenseWithTheAct && x.subsequentCivil && x.broughtByVictim && x.consistentWithStateLaw

inductive Enforcer where
  | state
  /-- "a victim named in the order to receive the restitution" -/
  | victim (namedToReceive : Bool)
  | someoneElse
  deriving DecidableEq, Repr

/-- (m): who may enforce the order "in the same manner as a judgment in a civil
action". -/
def m : Enforcer → Bool
  | .state => true
  | .victim named => named
  | .someoneElse => false

#guard hMustCondition .parole true && !hMustCondition .none true
#guard hMayRevoke .communitySupervision true true && !hMayRevoke .communitySupervision true false
#guard hConsidered RevocationFactor.all && !hConsidered [.employmentStatus, .willfulness]
#guard i true true 900_00 == 900_00 && i false true 900_00 == 0
#guard jMayBeRead true true true && !jMayBeRead true true false
#guard kBurden .amountOfLoss == .prosecutingAttorney
#guard kBurden .needsOfDefendantAndDependents == .defendant
#guard k true && !k false
#guard l {} && !l { broughtByVictim := false }
#guard m .state && m (.victim true) && !m (.victim false) && !m .someoneElse

/-! ### (n), (o): child support and supervision fees -/

/-- (n), its reach: "convicted of or receives deferred adjudication for an
offense under Section 25.05, Penal Code", where the support order "required the
defendant to pay the support to a local registry or the Title IV-D agency" and
"the court orders restitution". -/
def n (convictedOrDeferredUnder2505 orderSaidRegistryOrIVD restitutionOrdered : Bool) : Bool :=
  convictedOrDeferredUnder2505 && orderSaidRegistryOrIVD && restitutionOrdered

/-- (n)(1)-(2): through the department while the defendant "is under the
supervision of" one, otherwise directly. -/
def nRoute (underSupervision : Bool) : Route :=
  if underSupervision then .supervisionDepartment else .childSupportRegistry

/-- (o): the department "may waive a supervision fee or an administrative fee
imposed on an inmate under Section 508.182, Government Code, during any period
in which the inmate is required to pay restitution". -/
def o (feeUnder508182 requiredToPayRestitutionNow : Bool) : Bool :=
  feeUnder508182 && requiredToPayRestitutionNow

#guard n true true true && !n true false true
#guard nRoute true == .supervisionDepartment && nRoute false == .childSupportRegistry
#guard o true true && !o true false

/-! ### (p): cemeteries and minors -/

inductive CemeteryOffense where
  /-- "Section 28.03(f), Penal Code, involving damage or destruction inflicted
  on a place of human burial" (§ 28.03(f) also covers places of worship,
  monuments and community centers). -/
  | mischief28_03f (onPlaceOfHumanBurial : Bool)
  /-- "Section 42.08, Penal Code" (abuse of corpse) -/
  | abuseOfCorpse42_08
  | otherOffense
  deriving DecidableEq, Repr

/-- (p)(1): the court "shall order" restitution, "in the amount described by
Subsection (b)(1)(B) to a cemetery organization operating a cemetery affected
by the commission of the offense." `cemeteryAffected` is whether there is such
an organization: a cemetery it operates is affected by the offense. Without one
there is nobody (p)(1) names to be paid. -/
def p1 (offense : CemeteryOffense) (cemeteryAffected : Bool) : Bool :=
  cemeteryAffected &&
    match offense with
    | .mischief28_03f burial => burial
    | .abuseOfCorpse42_08 => true
    | .otherOffense => false

inductive MinorOption where
  /-- (p)(2)(A): the minor performs community service. -/
  | communityService
  /-- (p)(2)(B): "the parents or other person responsible for the minor's
  support" pay the (b)(1)(B) amount. -/
  | parentsPay
  deriving DecidableEq, Repr

/-- (p)(2): what the court "may order" instead. The words are "under Subsection
(a)".
**A choice:** so it reaches any minor ordered to pay restitution, not only one
whose offense is a cemetery offense of (p)(1) (`CaseLaw.minorOutsideCemetery`). -/
def p2 (unemancipatedMinor orderedUnderA financiallyUnable : Bool) : List MinorOption :=
  if unemancipatedMinor && orderedUnderA && financiallyUnable then [.communityService, .parentsPay]
  else []

#guard p1 (.mischief28_03f true) true && !p1 (.mischief28_03f false) true
#guard p1 .abuseOfCorpse42_08 true && !p1 .otherOffense true
-- A corpse abused where no cemetery is affected: no order under (p)(1).
#guard !p1 .abuseOfCorpse42_08 false
#guard p2 true true true == [.communityService, .parentsPay] && p2 true true false == []
#guard p2 false true true == []

/-! ### (q), (r): mandatory medical restitution; child pornography -/

inductive Disease where
  | hiv | hepatitisA | hepatitisB | tuberculosis
  /-- "any other disease designated as a reportable disease under Section
  81.048, Health and Safety Code" -/
  | other (designatedUnder81_048 : Bool)
  deriving DecidableEq, Repr

def Disease.listed : Disease → Bool
  | .other designated => designated
  | _ => true

inductive Care where
  /-- (q)(1): to "test the victim". -/
  | test
  /-- (q)(2): to "treat the victim for" a disease "the victim contracts as a
  result of the offense". -/
  | treatment (contractedFromOffense : Bool)
  deriving DecidableEq, Repr

structure MedicalExpense where
  care : Care
  disease : Disease
  amount : Cents
  /-- "incurred by the victim or employer" -/
  byVictimOrEmployer : Bool := true
  deriving DecidableEq, Repr

def qCovers (x : MedicalExpense) : Bool :=
  x.byVictimOrEmployer && x.disease.listed &&
    (match x.care with | .test => true | .treatment contracted => contracted)

/-- (q): on a conviction under Penal Code § 22.11 the court "shall order"
restitution "equal to the sum of any expenses incurred" to test or to treat:
both kinds count in the one sum. -/
def q (convictedUnder2211 : Bool) (l : List MedicalExpense) : Cents :=
  if convictedUnder2211 then ((l.filter qCovers).map (·.amount)).sum else 0

/-- (r)(1)-(5), and what else "including" leaves room for. -/
inductive VictimExpense where
  | medicalServices | therapy | transportHousingChildcare | lostIncome | attorneysFees
  | otherAsResultOfOffense
  deriving DecidableEq, Repr

/-- (r): on a conviction under Penal Code § 43.26 the court "may order"
restitution to "an individual who as a child younger than 18 years of age was
depicted", equal to the expenses incurred "as a result of the offense,
including" the five listed: the list does not close the class. -/
def r (convictedUnder4326 : Bool) (ageWhenDepicted : Nat) (l : List (VictimExpense × Cents)) :
    Cents :=
  if convictedUnder4326 && ageWhenDepicted < 18 then (l.map (·.2)).sum else 0

#guard q true [{ care := .test, disease := .hiv, amount := 100_00 },
               { care := .treatment true, disease := .hepatitisB, amount := 900_00 },
               { care := .treatment false, disease := .hiv, amount := 50_00 },
               { care := .test, disease := .other false, amount := 70_00 }] == 1_000_00
#guard q false [{ care := .test, disease := .hiv, amount := 100_00 }] == 0
#guard r true 17 [(.therapy, 500_00), (.otherAsResultOfOffense, 100_00)] == 600_00
#guard r true 18 [(.therapy, 500_00)] == 0

/-! ### (s): graffiti -/

inductive GraffitiRemedy where
  /-- (s)(1)(A): "reimbursing the owner of the property for the cost of
  restoring the property". -/
  | reimburseOwner (restoreCost : Cents)
  /-- (s)(2)(A): paying a political subdivision "the lesser of the cost ... of
  replacing or restoring". -/
  | paySubdivision (replaceCost restoreCost : Cents)
  /-- (s)(1)(B), (2)(B): restoring it personally, "with the consent of" the
  owner or subdivision. -/
  | restorePersonally (consent : Bool)
  deriving DecidableEq, Repr

inductive GraffitiOwner where
  /-- (s)(1): "the owner of the property" -/
  | privateOwner
  /-- (s)(2): "a political subdivision that owns public property or erects a
  street sign or official traffic-control device" -/
  | politicalSubdivision
  deriving DecidableEq, Repr

/-- (s)(1)-(2): the remedies a court may choose between on a conviction under
Penal Code § 28.08, where it "shall order" one. -/
def s12 (owner : GraffitiOwner) : GraffitiRemedy → Bool
  | .reimburseOwner _ => owner == .privateOwner
  | .paySubdivision _ _ => owner == .politicalSubdivision
  | .restorePersonally consent => consent

/-- The money a money remedy calls for. -/
def sAmount : GraffitiRemedy → Cents
  | .reimburseOwner cost => cost
  | .paySubdivision replace restore => min replace restore
  | .restorePersonally _ => 0

/-- (s)(3): ordered under this subsection and "financially unable": the court
"may order" community service. -/
def s3 (orderedUnderS financiallyUnable : Bool) : Bool := orderedUnderS && financiallyUnable

/-- (s)(4): "Notwithstanding Subsection (g)(4)", restitution ordered as a
condition of community supervision, parole or mandatory supervision is
delivered to the supervising officer; `none` where (s)(4) does not speak.
**A choice:** "(g)(4)", which the current article lacks, is read as the list of
routes now in (g-2), so (s)(4) displaces it (`CaseLaw.graffitiRoute`). -/
def s4 (orderedUnderS : Bool) (r : Release) : Option Route :=
  if orderedUnderS && r != .none then some .supervisingOfficer else none

/-- (s)(4), last sentence: the officer "shall notify the court when the
defendant has delivered the full amount". -/
def s4Notify (delivered ordered : Cents) : Bool := ordered ≤ delivered

#guard s12 .privateOwner (.reimburseOwner 100_00) && !s12 .politicalSubdivision (.reimburseOwner 100_00)
#guard s12 .politicalSubdivision (.restorePersonally true) && !s12 .privateOwner (.restorePersonally false)
#guard sAmount (.paySubdivision 400_00 250_00) == 250_00
#guard s3 true true && !s3 true false
#guard s4 true .parole == some .supervisingOfficer && s4 true .none == none
#guard s4Notify 300_00 300_00 && !s4Notify 299_99 300_00

/-! ### (t)-(x): recordings, false reports, payments from the department -/

structure Recordings where
  /-- Nonconforming recordings involved in the offense. -/
  nonconforming : Nat
  /-- (u)(1): "the average wholesale value of the lawfully manufactured and
  authorized recordings". -/
  averageWholesale : Cents
  /-- The wholesale value of each nonconforming recording, which (u)(2) says is
  "not relevant". -/
  specificValues : List Cents := []
  /-- Actual loss other than from recordings possessed for sale. -/
  otherActualLoss : Cents := 0
  /-- A nonconforming recording is possessed and "intended for sale". -/
  possessedForSale : Bool := false
  /-- "the actual value of the legitimate wholesale purchases displaced" by
  those recordings. -/
  displacedPurchases : Cents := 0
  /-- (t)(2): "the costs associated with investigating the offense". -/
  investigation : Cents := 0

/-- (u): the (t)(1)(A) figure, from the average. -/
def u (x : Recordings) : Cents := x.nonconforming * x.averageWholesale

/-- (v): possession intended for sale "constitutes an actual financial loss ...
equal to the actual value of the legitimate wholesale purchases displaced". -/
def v (x : Recordings) : Cents := if x.possessedForSale then x.displacedPurchases else 0

/-- (t): on a conviction under Bus. & Com. Code § 641.054 the court "shall
order" restitution of "(1) the greater of" (A) and (B), "and (2)" the costs of
investigating. -/
def t (x : Recordings) : Cents := max (u x) (x.otherActualLoss + v x) + x.investigation

/-- (t): restitution goes "to an owner or lawful producer ... that has suffered
financial loss as a result of the offense or to a trade association that
represents" one. -/
def tPayee (ownerOrProducerWithLoss associationRepresentingThem : Bool) : Bool :=
  ownerOrProducerWithLoss || associationRepresentingThem

/-- (u)(2): the individual recordings' values do not matter. -/
theorem u_ignores_specific (x : Recordings) (l : List Cents) :
    t { x with specificValues := l } = t x := rfl

/-- (w): on a conviction under Penal Code § 42.0601 the court "may order"
restitution to an entity "for the reasonable costs of the emergency response by
that entity resulting from the false report". -/
def w (convictedUnder42_0601 : Bool) (reasonableCostsFromReport : Cents) : Cents :=
  if convictedUnder42_0601 then reasonableCostsFromReport else 0

/-- (x): the county accepts the department's payment and forwards it, returning
"any amount in excess of the balance owed to the victim": (forwarded, returned). -/
def x (payment balanceOwed : Cents) : Cents × Cents :=
  (min payment balanceOwed, payment - balanceOwed)

/-- (x): every cent is forwarded or returned. -/
theorem x_accounts_for_all (payment balance : Nat) :
    (x payment balance).1 + (x payment balance).2 = payment := by
  simp only [x]
  try unfold Cents at *
  omega

#guard u { nonconforming := 100, averageWholesale := 7_00 } == 700_00
#guard t { nonconforming := 100, averageWholesale := 7_00, possessedForSale := true,
           displacedPurchases := 900_00, investigation := 250_00 } == 1_150_00
#guard t { nonconforming := 100, averageWholesale := 7_00, displacedPurchases := 900_00 } == 700_00
#guard v { nonconforming := 1, averageWholesale := 1, displacedPurchases := 5_00 } == 0
#guard tPayee false true && !tPayee false false
#guard w true 2_000_00 == 2_000_00 && w false 2_000_00 == 0
#guard x 500_00 300_00 == (300_00, 200_00) && x 100_00 300_00 == (100_00, 0)

end Restitution

/-! ## Art. 42.15: fines and costs -/

namespace FinesAndCosts

/-- (a): "When the defendant is fined, the judgment shall be that the defendant
pay the amount of the fine and all costs to the state." `none` where no fine is
assessed (art. 42.16 then speaks to costs). -/
def a (fine : Option Cents) (costs : Cents) : Option Cents := fine.map (· + costs)

/-- How the plea was entered. -/
inductive Plea where
  /-- Art. 27.13: guilty or nolo contendere in a felony, in open court. -/
  | open27_13
  /-- Art. 27.14(a): guilty or nolo contendere in a misdemeanor, in open court. -/
  | open27_14a
  /-- Art. 27.16(a): not guilty, in open court. -/
  | open27_16a
  /-- Art. 27.14(b): mailed or delivered plea and jury waiver. -/
  | mailed27_14b
  /-- Art. 27.14(c): payment of the fine, which "constitutes a finding of guilty
  in open court as though a plea of nolo contendere had been entered". -/
  | payment27_14c
  /-- Art. 27.16(b): mailed plea of not guilty. -/
  | mailed27_16b
  deriving DecidableEq, Repr

/-- (a-1), its reach: "a plea in open court as provided by Article 27.13,
27.14(a), or 27.16(a)". -/
def a1Reaches : Plea → Bool
  | .open27_13 | .open27_14a | .open27_16a => true
  | .mailed27_14b | .payment27_14c | .mailed27_16b => false

/-- (a-1), (a-2): the inquiry is "on the record" unless the defendant waives
that requirement; the inquiry itself is not waived by (a-2). -/
def a2OnRecord (p : Plea) (waivedRecord : Bool) : Bool := a1Reaches p && !waivedRecord

/-- What the defendant can pay at once. -/
inductive Means where
  | all | partOnly | nothing
  deriving DecidableEq, Repr

/-- (a-1): the court goes on to choose if "the defendant does not have
sufficient resources or income to immediately pay all or part of the fine and
costs".
**A choice:** one who can pay only part is within it, not only one who can pay
nothing (`CaseLaw.canPayPart`). The inquiry comes "during or immediately after
imposing a sentence"; that timing is not modelled. -/
def a1MustChoose (p : Plea) (m : Means) : Bool := a1Reaches p && m != .all

/-- (a-1)(1)-(3). -/
inductive Method where
  /-- (1): "paid at some later date or in a specified portion at designated
  intervals". -/
  | payLater
  | payInstallments
  /-- (2): "discharged by performing community service" under art. 43.09(f),
  45A.254, 45A.459 or 45A.460. -/
  | communityService
  /-- (3): "waived in full or in part under Article 43.091 or 45A.257". -/
  | waiver
  deriving DecidableEq, Repr

/-- (b): the directions to pay: "(1) ... when sentence is pronounced; (2) ... at
some later date; or (3) ... a specified portion ... at designated intervals". -/
inductive Direction where
  | atSentencing | laterDate | installments
  deriving DecidableEq, Repr

/-- (c): in "a misdemeanor case", one "unable to immediately pay the fine and
costs" shall be allowed to pay "in specified portions at designated
intervals". -/
def c (misdemeanor unableToPayNow : Bool) : Bool := misdemeanor && unableToPayNow

/-- (b), "Subject to Subsections (c) and (d) and Article 43.091": the directions
to pay open to the court. A child who has elected under (d)(1) discharges "the
fine and costs" by service or tutoring, and where all of both is waived under
art. 43.091 nothing is left to pay: then there is no direction. What is left
after a waiver in part is directed as usual. -/
def b (misdemeanor unableToPayNow electedUnderD1 allWaived : Bool) (x : Direction) : Bool :=
  !electedUnderD1 && !allWaived && (!c misdemeanor unableToPayNow || x == .installments)

/-- (a-1)(1)-(4): a combination is any non-empty list of the methods; (1) is
"subject to Subsection (c)". -/
def a1Allows (misdemeanor unableToPayNow : Bool) (l : List Method) : Bool :=
  !l.isEmpty && !(c misdemeanor unableToPayNow && l.contains .payLater)

/-- The facts on the "child" of art. 45A.453(a). -/
structure Child where
  age : Nat
  /-- "charged with or convicted of an offense that a justice or municipal court
  has jurisdiction of under Article 4.11 or 4.14". -/
  justiceOrMunicipalOffense : Bool := true
  deriving DecidableEq, Repr

/-- Art. 45A.453(a): "at least 10 years of age and younger than 17 years of age". -/
def Child.isChild (x : Child) : Bool := 10 ≤ x.age && x.age < 17 && x.justiceOrMunicipalOffense

/-- (d): what the child elects. -/
inductive Election where
  /-- (1): "community service or receiving tutoring under Article 45A.460". -/
  | serviceOrTutoring
  /-- (2): "paying the fine and costs in a manner described by Subsection (b)". -/
  | pay
  deriving DecidableEq, Repr

/-- (d): "A judge may allow" the election, "at the time of conviction" (as Local
Gov't Code § 133.101 defines it). -/
def d (x : Child) (judgeAllows atTimeOfConviction : Bool) : Bool :=
  x.isChild && judgeAllows && atTimeOfConviction

structure Writing where
  inWriting : Bool
  signedByDefendant : Bool
  /-- A parent, guardian or managing conservator is present. -/
  parentPresent : Bool
  signedByParent : Bool := false
  deriving DecidableEq, Repr

/-- (e): "in writing, signed by the defendant, and, if present, signed by the
defendant's parent, guardian, or managing conservator". -/
def e (w : Writing) : Bool :=
  w.inWriting && w.signedByDefendant && (!w.parentPresent || w.signedByParent)

/-- (e), second sentence: the court keeps the election as a record and gives
the defendant a copy. -/
def eKept (maintainedAsRecord copyToDefendant : Bool) : Bool := maintainedAsRecord && copyToDefendant

/-- (f): art. 45A.460(a)'s requirement that the offense be at the school does not
apply to service or tutoring "under Subsection (d)(1)". -/
def fSchoolLocationRequired (electedUnderD1 : Bool) : Bool := !electedUnderD1

#guard a (some 500_00) 150_00 == some 650_00 && a none 150_00 == none
#guard a1Reaches .open27_16a && !a1Reaches .mailed27_14b && !a1Reaches .payment27_14c
#guard a2OnRecord .open27_13 false && !a2OnRecord .open27_13 true
#guard a1MustChoose .open27_14a .partOnly && !a1MustChoose .open27_14a .all
#guard !b true true false false .laterDate && b true true false false .installments
#guard b false true false false .laterDate
#guard !b true true true false .installments && !b true true false true .installments
#guard a1Allows true true [.payInstallments, .communityService] && !a1Allows true true [.payLater]
#guard a1Allows false true [.payLater] && !a1Allows false true []
#guard d { age := 16 } true true && !d { age := 17 } true true && !d { age := 9 } true true
#guard e { inWriting := true, signedByDefendant := true, parentPresent := false }
#guard !e { inWriting := true, signedByDefendant := true, parentPresent := true }
#guard eKept true true && !eKept true false
#guard !fSchoolLocationRequired true && fSchoolLocationRequired false

/-- (c): with no election under (d)(1) and not everything waived, the court has
the installment direction, and where (c) applies it is the only one (b)
leaves. -/
theorem c_leaves_installments (m u : Bool) : b m u false false .installments = true ∧
    (c m u = true → ∀ x, b m u false false x = true → x = .installments) := by
  refine ⟨by simp [b], fun h x hx => ?_⟩
  simpa [b, h] using hx

/-- (b) is subject to (d) and art. 43.091: after an election under (d)(1), or a
waiver of everything, there is no direction to pay, whatever (c) would say. -/
theorem no_direction_after_election_or_waiver (m u e w : Bool) (x : Direction)
    (h : e = true ∨ w = true) : b m u e w x = false := by
  rcases h with rfl | rfl <;> simp [b]

end FinesAndCosts

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "103.001"), (.CR, "102.011"), (.CR, "102.073"), (.CR, "21.24"), (.CR, "42.037"),
   (.CR, "42.15"),
   (.CR, "27.13"), (.CR, "27.14"), (.CR, "27.16"), (.CR, "42.16"), (.CR, "42A.252"),
   (.CR, "42A.751"), (.CR, "103.002"), (.CR, "103.008"),
   (.CR, "43.09"), (.CR, "43.091"), (.CR, "45A.254"), (.CR, "45A.257"), (.CR, "45A.453"),
   (.CR, "45A.459"), (.CR, "45A.460"), (.CR, "56B.003"), (.BC, "641.054"), (.GV, "311.002"),
   (.GV, "311.014"), (.GV, "493.035"), (.GV, "508.182"), (.GV, "611.001"), (.HS, "81.048"),
   (.HS, "711.001"), (.LG, "133.101"), (.LG, "133.102"), (.LG, "134.101"), (.LG, "134.102"),
   (.PE, "22.11"), (.PE, "25.05"), (.PE, "28.03"), (.PE, "28.08"), (.PE, "42.08"),
   (.PE, "42.0601"), (.PE, "43.26"), (.TN, "541.304")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## Questions for case law -/

namespace CaseLaw

/-- `Bill` concerns only when a cost is payable. -/
def billInRecord : OpenQuestion where
  sections := [(.CR, "103.001")]
  question := "Does art. 103.001 require a bill of costs in the appellate record before a \
    specific amount of court costs can be upheld in the judgment?"
  assumed := "No: art. 103.001 says when a cost is payable, and `Bill.payable` says nothing \
    about whether costs were validly assessed."

/-- `PeaceOfficer.a2B` depends on this. -/
def capiasProFineAgency : OpenQuestion where
  sections := [(.CR, "102.011")]
  question := "Art. 102.011(a)(2) prices executing or processing a capias pro fine, but \
    (A) and (B) name only an arrest warrant or capias. For whose services is the fee on a \
    capias pro fine imposed?"
  assumed := "The same rule as for a capias: the executing agency on a timely request, \
    otherwise the processing agency (`a2Agency`)."

/-- `PeaceOfficer.d` depends on this (`d_readings_differ`). -/
def examiningTrialCap : OpenQuestion where
  sections := [(.CR, "102.011")]
  question := "Does the limit 'not to exceed $5' in art. 102.011(d) cap each fee for the \
    services at an examining trial, or all of them together?"
  assumed := "All of them together (`d`, not `dPerFee`)."

/-- `SingleAction.arrestFees` depends on this (`arrest_fee_readings_differ`). -/
def arrestFeesInOneAction : OpenQuestion where
  sections := [(.CR, "102.011"), (.CR, "102.073")]
  question := "In a single criminal action with two or more convictions and more than one \
    arrest, does art. 102.073(a) allow the arrest fee only once, or once for each arrest as \
    art. 102.011(e) directs?"
  assumed := "Once for each arrest, and never twice for the same arrest (`arrestFees`)."

/-- `SingleAction.c` depends on this (`count_readings_differ`). -/
def countsOfOneFineOnlyOffense : OpenQuestion where
  sections := [(.CR, "102.073"), (.CR, "21.24")]
  question := "Does art. 102.073(c), on an action 'alleging only the commission of two or more \
    offenses punishable by fine only', also except an action alleging only several counts of one \
    fine-only offense?"
  assumed := "No: art. 102.073(a) names 'multiple counts of the same offense' beside 'two or more \
    offenses' and (c) names only the latter (`c`, not `cEachCount`)."

/-- `Restitution.b1Bamount` takes no grade. -/
def cappedByGrade : OpenQuestion where
  sections := [(.CR, "42.037")]
  question := "Is restitution for stolen property capped by the top of the value range of the \
    grade of theft of which the defendant was convicted?"
  assumed := "No: art. 42.037(b)(1)(B) measures the value of the property (`b1Bamount`)."

/-- `Restitution.b1Bamount` depends on this (`b1B_readings_differ`). -/
def returnedPartOffset : OpenQuestion where
  sections := [(.CR, "42.037")]
  question := "Under art. 42.037(b)(1)(B), does the value of returned property come off the \
    value on the date of loss (clause (i)) as well as the value on the date of sentencing \
    (clause (ii))?"
  assumed := "Only off clause (ii), where the words stand (`b1Bamount`)."

/-- `Restitution.f1VictimMost` depends on this. -/
def fundPaidPart : OpenQuestion where
  sections := [(.CR, "42.037")]
  question := "May a court order restitution to the victim for the part of a loss that the \
    compensation to victims of crime fund has already paid? Art. 42.037(f)(1) bars only a loss \
    compensated from another source."
  assumed := "No: that part is ordered to the fund (`f1VictimMost`)."

/-- `Restitution.gLatest` depends on this. -/
def fiveYearWeekend : OpenQuestion where
  sections := [(.CR, "42.037"), (.GV, "311.014")]
  question := "When the fifth year of art. 42.037(g)(2) or (3) ends on a Saturday, Sunday or \
    legal holiday, may restitution be made due on the next working day?"
  assumed := "Yes, by Gov't Code 311.014(b) (`gLatest`)."

/-- `Restitution.p2` depends on this. -/
def minorOutsideCemetery : OpenQuestion where
  sections := [(.CR, "42.037")]
  question := "Does art. 42.037(p)(2), on a minor unable to pay restitution ordered under \
    Subsection (a), reach minors whose offense is not one of the cemetery offenses of (p)(1)?"
  assumed := "Yes: its words are 'under Subsection (a)' (`p2`)."

/-- `Restitution.s4` depends on this. -/
def graffitiRoute : OpenQuestion where
  sections := [(.CR, "42.037")]
  question := "Art. 42.037(s)(4) begins 'Notwithstanding Subsection (g)(4)', a provision the \
    current article does not have. Which payment routes does it displace?"
  assumed := "Those now listed in Subsection (g-2): the supervising officer is used instead \
    (`s4`)."

/-- `FinesAndCosts.a1MustChoose` depends on this. -/
def canPayPart : OpenQuestion where
  sections := [(.CR, "42.15")]
  question := "Under art. 42.15(a-1), must the court choose a method where the defendant can \
    immediately pay part of the fine and costs but not all?"
  assumed := "Yes (`a1MustChoose`)."

def billInRecord_ruling : Ruling billInRecord where
  citation := "Johnson v. State, 423 S.W.3d 385, 395 (Tex. Crim. App. 2014)"
  opinion := 9812446
  court := .highest
  words := "we hold that a specific amount of court costs need not be supported by a bill of \
    costs in the appellate record for a reviewing court to conclude that the assessed court \
    costs are supported by facts in the record."
  holding := "A bill of costs need not be in the appellate record to support an amount of costs."
  changed := false
  currency := "Decided under the one-rule text of art. 103.001. S.B. 287 (2015) split it into \
    (a) and (b) and added delivery to the person in other courts, for costs incurred from June \
    19, 2015; both still speak to when a cost is payable, which the Court held is a matter of \
    collection."

def cappedByGrade_ruling : Ruling cappedByGrade where
  citation := "Campbell v. State, 5 S.W.3d 693, 698 (Tex. Crim. App. 1999)"
  opinion := 2192696
  court := .highest
  words := "Conviction by the jury for a certain property-value does not restrict the \
    restitution amount that the trial judge might find to be the justified amount."
  holding := "The value range of the theft convicted does not cap restitution; the amount needs \
    a factual basis in the record."
  changed := false
  currency := "Campbell construed the predecessor of art. 42.037 and said its reading comports \
    with the current statute. The current (b)(1)(B) states the amount as a value of the \
    property, with no reference to the grade."

theorem capiasProFineAgency_settled : Settled capiasProFineAgency := sorry
theorem examiningTrialCap_settled : Settled examiningTrialCap := sorry
theorem arrestFeesInOneAction_settled : Settled arrestFeesInOneAction := sorry
theorem countsOfOneFineOnlyOffense_settled : Settled countsOfOneFineOnlyOffense := sorry
theorem returnedPartOffset_settled : Settled returnedPartOffset := sorry
theorem fundPaidPart_settled : Settled fundPaidPart := sorry
theorem fiveYearWeekend_settled : Settled fiveYearWeekend := sorry
theorem minorOutsideCemetery_settled : Settled minorOutsideCemetery := sorry
theorem graffitiRoute_settled : Settled graffitiRoute := sorry
theorem canPayPart_settled : Settled canPayPart := sorry

end CaseLaw

end TxLaw.Rules.CR.CourtCostsAndRestitution
