import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 43: pool and spa safety

Written from the printed code (Supplement No. 92; Chapter 43 as enacted by
Ord. No. 2010-908 and amended through Ord. No. 2021-1037), in three passes:

1. **Types** – what kind of aquatic structure a body of water is (§ 43-2), an
   enclosure's measurements, a permit's dates, a closure, a suspension and a
   revocation.
2. **The text, clause by clause** – the § 43-2 classification, the § 43-4
   fines and record retention, the § 43-5 residential standards, the "more
   restrictive" rule of §§ 43-6(c) and 43-8, the § 43-7 variance conditions,
   the § 43-9 plan, backflow and drain-cover rules, the § 43-31 permit term,
   renewal and amendment deadlines, the § 43-32 inspection interval, the
   § 43-33 enclosure, the § 43-34 ten-day abatement window, the § 43-35
   closure signs, offenses, appeal and hearing deadlines, the § 43-36
   suspension hearing and reinspection deadlines, the § 43-37 revocation
   grounds and length, and the § 43-38 fund transfer.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **A residential spa is a "spa".** § 43-2 excludes residential pools from
  "pool" but does not exclude residential spas from "spa", so a backyard spa is
  a "facility" that § 43-31(a) forbids operating without a permit, while § 43-5
  says "No permit is required to operate a residential pool or spa"
  (`residential_spa_needs_and_needs_no_permit`). This is a drafting slip, not a
  live contradiction: § 43-2's definitions apply "unless the context clearly
  indicates otherwise", "aquatic structure" lists "residential pool or spa"
  apart from "spa", and § 43-5 answers the permit question in terms, so no
  permit is needed (`specific_reading_no_permit`). The same literal reading
  puts residential spas, but not residential pools, under the § 43-9(f)
  drain-cover rule (`drain_cover_asymmetry`); the incorporated Swimming Pool
  and Spa Code (§ 43-6(a)(4)) may in practice reach residential pools anyway.
* **The renewal day and the late fee day differ.** § 43-31(a) requires renewal
  "on or before the date of its expiration"; § 43-31(b) charges the late fee only
  when the renewal arrives after "the next business day after the date of
  expiration". A permit expiring on a Friday may be renewed on Saturday, Sunday or
  Monday without the fee, although late, and in those days the facility has no
  valid permit (`late_but_no_fee`).
* **§ 43-35(d) points to the wrong subsection.** It lets the health officer act
  if the person in charge "fails or refuses to comply with the requirements of
  subsection (b)"; subsection (b) is the notice the health officer gives, and
  the person in charge's duties (signs, locks) are in subsection (c)
  (`subsection_b_has_no_duty_for_person_in_charge`).
* **No minimum notice before a closure hearing.** § 43-35(h) requires notice
  within five days of the appeal and the hearing within ten; nothing keeps the
  two from falling on the same day (`no_minimum_notice`).
* **§ 43-38(b) "less debt".** The fund may transfer the year-end balance "in
  excess of four months of the average of the previous three fiscal years'
  audited expenditures less debt from the current fiscal year's ending fund
  balance". Whether debt is subtracted from the balance or from the four-month
  expenditure reserve changes the amount (`debt_reading_differs`). (A third
  parse, netting debt against the expenditures before taking four months of
  them, is not modelled.) Committed funds are not transferable on any reading.
  Four months of a three-year average is one ninth of the three years' total
  (`four_months_is_one_ninth`).

Choices, each marked "**A choice:**" where made: lengths in eighths of an inch;
a business or regular working day is Monday to Friday, holidays ignored; "within
N days after" counts from the day after the event (§ 1-2, computation of time).

Not modelled: the incorporated state and federal standards (VGBA, Health and
Safety Code ch. 757, 25 TAC ch. 265, the Swimming Pool and Spa Code) beyond the
"more restrictive" rule; whether water is free of odor, algae and insects, or a
hazard (inputs); hearing procedure (§ 43-35(i)–(l)); the city's civil remedies
(§ 43-39); the lien procedures of Local Government Code § 214.101 and Health and
Safety Code ch. 342. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch43PoolSpaSafety

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections chapter 43 cites. -/
def cites : List (Code × String) :=
  [(.PR, "204.004"), (.LG, "214.101"), (.HS, "757.001"), (.HS, "342.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["43-2", "43-3", "43-4", "43-5", "43-6", "43-7", "43-8", "43-9", "43-31", "43-32",
   "43-33", "43-34", "43-35", "43-36", "43-37", "43-38"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- What a body of water is, before § 43-2 classifies it. -/
inductive Kind where
  /-- a man-made permanent basin for swimming, diving or aquatic activity -/
  | basin
  /-- "a body of water intended for the immersion of persons ... circulated in a
  closed system" -/
  | spaBody
  /-- a public interactive water feature or fountain -/
  | waterFeature
  deriving DecidableEq, Repr

/-- The facts § 43-2 turns on. -/
structure Water where
  kind : Kind
  /-- "located on private property under the control of the property owner or the
  owner's tenant" -/
  privateProperty : Bool
  /-- resident families it is intended for -/
  families : Nat
  /-- filled to the surface or removed ("abate") -/
  abated : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-! ### § 43-2: definitions -/

/-- § 43-2 "Residential pool or spa means a pool or spa that is located on private
property under the control of the property owner or the owner's tenant and that
is intended for use by not more than two resident families and their guests". -/
def residential (w : Water) : Bool :=
  (w.kind == .basin || w.kind == .spaBody) && w.privateProperty && w.families ≤ 2

/-- § 43-2 "Pool means any man-made ... structure ... containing ... a body of water to
be used for human swimming ...; provided, however, that this term does not include a
residential pool or spa or a pool that has been abated." -/
def isPool (w : Water) : Bool := w.kind == .basin && !residential w && !w.abated

/-- § 43-2 "Spa means a body of water intended for the immersion of persons ...". No
exclusion of residential spas is written. -/
def isSpa (w : Water) : Bool := w.kind == .spaBody

/-- § 43-2 "PIWF ... means any indoor or outdoor water installation maintained for public
recreational use". -/
def isPIWF (w : Water) : Bool := w.kind == .waterFeature

/-- § 43-2 "Facility means a pool, spa or PIWF and the [appurtenances]". -/
def isFacility (w : Water) : Bool := isPool w || isSpa w || isPIWF w

/-- § 43-31(a) "No person shall operate a facility without a permit". -/
def permitRequired31 (w : Water) : Bool := isFacility w

/-- § 43-5 "No permit is required to operate a residential pool or spa." -/
def permitExcused5 (w : Water) : Bool := residential w

/-- Reading with § 43-5 controlling: a permit is needed for a facility that is not
a residential pool or spa. -/
def permitRequired (w : Water) : Bool := isFacility w && !residential w

/-- § 43-9(f) "A pool or spa shall be equipped with approved drain covers." -/
def drainCoverRequired (w : Water) : Bool := isPool w || isSpa w

/-! ### § 43-4: penalties and records -/

/-- § 43-4(d)–(e): fine range in cents for one offense. "a fine of not less than
$250.00 nor more than $2,000.00 for the first conviction. For any succeeding
conviction ... not less than $500.00 nor more than $2,000.00"; (e) "the penalty for a
violation of section 43-33(b) ... shall not exceed $1,000.00". -/
def fineRange (priorConvictions : Nat) (is33b : Bool) : Cents × Cents :=
  let lo := if priorConvictions = 0 then dollars 250 else dollars 500
  let hi := if is33b then dollars 1_000 else dollars 2_000
  (lo, hi)

/-- § 43-4(d) "Each day that a violation continues shall constitute a separate
offense": the most for a violation lasting `days` days. -/
def maxTotal (days priorConvictions : Nat) (is33b : Bool) : Cents :=
  perDay (fineRange priorConvictions is33b).2 days

/-- § 43-4(b) "records ... shall be retained on site at a facility for not less than
two years. However, to the extent that state or federal law requires a more lengthy
record retention period, the records shall be retained for the entirety of" it.
In months. -/
def retentionMonths (stateMonths : Nat) : Nat := max 24 stateMonths

/-! ### § 43-5: residential minimum standards -/

/-- The facts of a residential pool's water. -/
structure ResidentialWater where
  /-- "an eight-inch black disk on the ... floor at its deepest point can be clearly
  seen by an observer standing on the deck" -/
  diskVisible : Bool
  breedsInsects : Bool
  /-- "odor that is foul or offensive to a person of reasonable sensibilities" (a judgment) -/
  foulOdor : Bool
  algae : Bool
  /-- "danger to human health or welfare or hazard to the public health" (a judgment) -/
  hazard : Bool
  deriving DecidableEq, Repr

/-- § 43-5(1)–(5), each standard a fact. -/
def residentialOk (r : ResidentialWater) : Bool :=
  r.diskVisible && !r.breedsInsects && !r.foulOdor && !r.algae && !r.hazard

/-! ### §§ 43-6(c), 43-8: the more restrictive requirement -/

/-! § 43-6(c) "Any inconsistency ... shall be resolved in favor of the more restrictive
requirement"; § 43-8 "the most restrictive provision shall control". For a minimum
(a height, a retention period) the larger, `controllingFloor`; for a maximum (an opening)
the smaller, `controllingCeiling` (both from `Common`). -/

/-! ### § 43-7: variances -/

/-- § 43-7(b): the health officer may grant a variance "when the health officer
determines that the following conditions exist: (1) ... would deprive the applicant of
the reasonable use ...; (2) ... not the result of a hardship imposed or created by the
applicant; (3) ... general purposes ... observed and maintained; and (4) ... not be
injurious". All four are judgments, taken as inputs; (c) the variance must be in
writing, with findings, signed. -/
def varianceMayBeGranted (deprives notSelfCreated purposesKept notInjurious : Bool) : Bool :=
  deprives && notSelfCreated && purposesKept && notInjurious

/-- § 43-3(b) "Each operator of a facility shall ensure that a person in charge is
available during all hours of operation." Hours open and hours a person in charge is
available. -/
def personInChargeOk (hoursOpen hoursCovered : List Nat) : Bool :=
  hoursOpen.all (hoursCovered.contains ·)

/-! ### § 43-9: plans, backflow, drain covers -/

/-- One inch, in eighths. **A choice:** lengths in eighths of an inch. -/
def inch : Nat := 8

/-- § 43-9(e) "The fill line ... shall have a backflow device on the discharge side of the
last gate valve or a six-inch air gap at the end of the fill line. The fill line shall not be
connected directly to any of the piping or equipment of the circulation system. A fill
line from the water supply to prime the pump shall not be allowed." -/
def fillLineOk (backflowDevice : Bool) (airGap : Nat) (directToCirculation : Bool)
    (fillLineToPrimePump : Bool := false) : Bool :=
  (backflowDevice || 6 * inch ≤ airGap) && !directToCirculation && !fillLineToPrimePump

/-- § 43-9(a), (g): may an aquatic structure be operated after construction?
Approved plans, a passed preoperational inspection ("fails to pass this
inspection may not be operated or used"), and, where a permit is needed
(`permitRequired`; not for a residential pool or spa), a permit (§ 43-31(a)). -/
def mayOperateNew (plansApproved passedInspection permitNeeded validPermit : Bool) : Bool :=
  plansApproved && passedInspection && (!permitNeeded || validPermit)

/-- § 43-9(h) "No permit shall be issued to or renewed for any aquatic structure for
which outstanding fees are owed to the city" (§ 43-32(g) says the same of renewal).
Unpaid fees bar the permit, not operation as such. -/
def permitMayIssue (feesOwed : Bool) : Bool := !feesOwed

/-! ### § 43-31: permits -/

/-- § 43-31(a) "valid for one year from the date of issuance". The anniversary of the
issuance date. Unlike `Common.plusYears`, 29 February rolls to 1 March, not 28 February. -/
def expiry (issued : Day) : Day := anniversary issued 1

/-- **A choice:** a business day is Monday to Friday; holidays are not modelled
(`isBusinessDay noHolidays`). The first business day after `d`. -/
def nextBusinessDay (d : Day) : Day := plusBusinessDays noHolidays d 1

/-- § 43-31(a) the permit "shall be renewed on or before the date of its expiration". -/
def renewedOnTime (exp received : Day) : Bool := received.n ≤ exp.n

/-- § 43-31(b) "If a permit renewal application is not received ... on or before the next
business day after the date of expiration ..., no renewal permit shall be issued prior to
payment of a fee". -/
def lateFee (exp received : Day) : Bool := (nextBusinessDay exp).n < received.n

/-- § 43-31(a): the permit is valid on day `t`. -/
def valid (issued t : Day) : Bool := issued.n ≤ t.n && t.n ≤ (expiry issued).n

/-- § 43-31(c) "within thirty days after the occurrence of an event that causes a change
... Failure to timely submit an application for an amendment shall cause the permit to
become void." The last day to apply. -/
def amendDeadline (event : Day) : Day := event.plus 30

/-- § 43-31(c), on day `today`: void once the thirty days have run with no
application made within them. `applied` is the day of the application, if any. -/
def voidForNoAmendment (event : Day) (applied : Option Day) (today : Day) : Bool :=
  (amendDeadline event).n < today.n &&
    !(applied.any fun a => a.n ≤ (amendDeadline event).n)

/-! ### § 43-32: inspections -/

/-- § 43-32(a) "The health officer shall inspect each facility ... at least once every 12
months." The start, the inspection days in order, and the day of asking: every gap,
the one still running included, is within 12 months. § 1-2: a "month" is a calendar
month. **A choice:** "at least once every 12 months" means each inspection by the same
date 12 calendar months after the last (`CaseLaw.twelveMonths`). -/
def inspectedOften : Day → List Day → Day → Bool
  | last, [], today => decide (today.n ≤ (plusMonths last 12).n)
  | last, d :: ds, today => decide (d.n ≤ (plusMonths last 12).n) && inspectedOften d ds today

/-! ### § 43-33: enclosure -/

/-- An enclosure around a residential pool or spa, lengths in eighths of an inch. -/
structure Enclosure where
  surroundsCompletely : Bool
  height : Nat
  /-- picket-type: "composed primarily of vertical members" -/
  picket : Bool
  /-- the largest opening measured in any direction -/
  openingAnyDirection : Nat
  /-- the largest opening measured horizontally between members -/
  openingHorizontal : Nat
  /-- each gate or door opening directly into the enclosure: (height of the gate, height
  of its self-closing self-latching device or none, is the door of the residence) -/
  gates : List (Nat × Option Nat × Bool)
  /-- "man-made, permanently installed", not a removable or temporary barrier -/
  permanentlyInstalled : Bool := true
  deriving DecidableEq, Repr

/-- § 43-33(a)(1) openings measured "in any direction, except that such openings for a
picket fence ... shall be measured in a horizontal direction between members". -/
def measuredOpening (e : Enclosure) : Nat :=
  if e.picket then e.openingHorizontal else e.openingAnyDirection

/-- § 43-33(a)(2) "self-closing and self-latching devices on the upper quarter of all gates
and doors opening directly into the enclosure ... except that the door of any residential
dwelling that forms any part of the enclosure need not be so equipped." -/
def gateOk : Nat × Option Nat × Bool → Bool
  | (_, _, true) => true
  | (_, none, false) => false
  | (h, some l, false) => decide (3 * h ≤ 4 * l)

/-- § 43-33(a) "a man-made, permanently installed fence, wall or barrier completely
surrounding and enclosing the residential pool or spa ... (1) Measure not less than four feet
in height, with no openings, holes, or gaps larger than four inches". -/
def enclosureOk (e : Enclosure) : Bool :=
  e.permanentlyInstalled && e.surroundsCompletely && 48 * inch ≤ e.height && measuredOpening e ≤ 4 * inch &&
  e.gates.all gateOk

/-! ### § 43-34: abatement -/

/-- § 43-34(b) "If the operator does not abate ... within ten days of service or posting of
a notice ..., the health officer may enter the property ... and perform any work"; (c) at once
when "immediate abatement ... is necessary" (a judgment). -/
def mayEnterToAbate (served today : Day) (remedied immediateNeed : Bool) : Bool :=
  immediateNeed || (!remedied && !withinDaysStrict served today 10)

/-! ### § 43-35: closures -/

/-- § 43-35(a) grounds for a closure order: "(1) ... operated without a valid permit; or (2)
... continued operation ... will constitute a hazard" (a judgment). Ground (1) needs
the structure to be "being operated" and to need a permit: by § 43-5 none is "required
to operate a residential pool or spa" (`permitRequired`). -/
def mayClose (validPermit hazard : Bool) (operated : Bool := true)
    (permitNeeded : Bool := true) : Bool :=
  (operated && permitNeeded && !validPermit) || hazard

/-- A closure sign, lengths in eighths of an inch. -/
structure Sign where
  width : Nat
  height : Nat
  letterHeight : Nat
  contrasting : Bool
  readsClosed : Bool
  deriving DecidableEq, Repr

/-- § 43-35(c) "Signs ... shall be a minimum size of 8 inches by 11 inches. The lettering
shall be of a contrasting color ... and not less than one inch in height", stating "CLOSED
UNTIL FURTHER NOTICE". **A choice:** either orientation. -/
def signOk (s : Sign) : Bool :=
  ((8 * inch ≤ s.width && 11 * inch ≤ s.height) || (11 * inch ≤ s.width && 8 * inch ≤ s.height)) &&
  inch ≤ s.letterHeight && s.contrasting && s.readsClosed

/-- What a person did, for § 43-35(e). -/
structure ClosureConduct where
  tamperedSign : Bool
  swamWhileClosed : Bool
  isPersonInCharge : Bool
  knowinglyAllowedUse : Bool
  postedSignsAndLocked : Bool
  /-- the sign tampered with was "posted by the health officer" -/
  signPostedByHealthOfficer : Bool := true
  deriving DecidableEq, Repr

/-- § 43-35(e): "(1) Removes, defaces, alters, covers or renders unreadable a closure sign
posted by the health officer; or (2) Uses an aquatic structure subject to a closure order
...; or (3) Is a person in charge ... and knowingly allows persons to use the aquatic
structure ...; or (4) Is a person in charge ... and fails to comply with the requirements of
this section." -/
def closureOffense (c : ClosureConduct) : Bool :=
  (c.tamperedSign && c.signPostedByHealthOfficer) || c.swamWhileClosed ||
  (c.isPersonInCharge && (c.knowinglyAllowedUse || !c.postedSignsAndLocked))

/-- What each subsection of § 43-35 asks of the person in charge. `(b)`: nothing — it says
what the health officer's notice shall contain. `(c)`: signs and locks. -/
def dutiesOfPersonInCharge : Char → List String
  | 'b' => []
  | 'c' => ["post CLOSED UNTIL FURTHER NOTICE signs", "lock doorways and gates"]
  | _ => []

/-- § 43-35(g) "An operator may appeal a closure order within ten days after receipt of
notice". The last day. -/
def appealDeadline (received : Day) : Day := received.plus 10

/-- § 43-35(h): notice of the hearing "within five days after receipt of the appeal"; "The
hearing shall be held not later than ten days after receipt of the appeal." -/
def hearingNoticeDeadline (appeal : Day) : Day := appeal.plus 5
def hearingDeadline (appeal : Day) : Day := appeal.plus 10

/-- § 43-35(h): a schedule meets the deadlines. -/
def scheduleOk (appeal notice hearing : Day) : Bool :=
  appeal.n ≤ notice.n && notice.n ≤ (hearingNoticeDeadline appeal).n &&
  notice.n ≤ hearing.n && hearing.n ≤ (hearingDeadline appeal).n

/-! ### § 43-36: suspension -/

/-- § 43-36(b) "The hearing shall be held not later than ten days after the date the permit
is suspended." -/
def suspensionHearingDeadline (suspended : Day) : Day := suspended.plus 10

/-- § 43-36(f) "no later than three regular working days after the receipt of the request". -/
def reinspectionDeadline (request : Day) : Day := plusBusinessDays noHolidays request 3

/-! ### § 43-37: revocation -/

/-- § 43-37(a) "A permit may be revoked for up to 180 days if: (1) [inspection refused]; or
(2) The department has found three or more violations ... within the preceding 12-month
period." Violation days, and the day of decision. § 1-2: a "month" is a calendar
month. **A choice:** the period is counted back from the decision, and includes the
day 12 calendar months before it (`CaseLaw.twelveMonths`). -/
def revocationGround (refusedInspection : Bool) (violations : List Day) (today : Day) : Bool :=
  refusedInspection ||
    3 ≤ (violations.filter fun v => v.n ≤ today.n && (minusMonths today 12).n ≤ v.n).length

/-- § 43-37(d) "revocation ... for a period of not more than 180 days". -/
def revocationLengthOk (days : Nat) : Bool := days ≤ 180

/-- § 43-37(b) "The hearing shall be held not later than ten days after the date the permit
revocation notice is received." -/
def revocationHearingDeadline (received : Day) : Day := received.plus 10

/-- § 43-37(f) "No new permit application shall be considered ... until the expiration of
the revocation period." -/
def mayReapply (revokedOn : Day) (period : Nat) (today : Day) : Bool :=
  !withinDaysStrict revokedOn today period

/-! ### § 43-38: the swimming pool safety fund -/

/-- § 43-38(b), reading 1: debt comes off the balance. "any amount of money from the
fund's current fiscal year-end fund balance that is in excess of four months of the average
of the previous three fiscal years' audited expenditures less debt". Four months of a
yearly average is `sum / 9`. Only "to the extent the transferred funds are not committed funds under any federal and state
law, regulation, or grant": at most `balance - committed`. -/
def transferableDebtFromBalance (balance debt e1 e2 e3 : Nat) (committed : Nat := 0) : Nat :=
  min (balance - debt - (e1 + e2 + e3) / 9) (balance - committed)

/-- Reading 2: debt comes off the four-month expenditure reserve, raising the excess.
The same committed-funds limit. -/
def transferableDebtFromExpenditures (balance debt e1 e2 e3 : Nat) (committed : Nat := 0) :
    Nat :=
  min (balance - ((e1 + e2 + e3) / 9 - debt)) (balance - committed)

/-- § 43-38(b) "By 60 days following the end of each fiscal year". -/
def transferDeadline (yearEnd : Day) : Day := yearEnd.plus 60

/-! ## 3. Statements and proofs -/

/-- Read literally, a backyard spa at a single-family home is residential, a "spa", a
"facility"; § 43-31 needs a permit and § 43-5 says none is needed. § 43-2's "unless the
context clearly indicates otherwise" and § 43-5's express words close this. -/
theorem residential_spa_needs_and_needs_no_permit :
    let w : Water := ⟨.spaBody, true, 1, false⟩
    residential w = true ∧ permitRequired31 w = true ∧ permitExcused5 w = true := by decide

/-- A backyard pool raises no such conflict: § 43-2 takes it out of "pool". -/
example : permitRequired31 ⟨.basin, true, 1, false⟩ = false := by decide

/-- With § 43-5 controlling, no residential pool or spa needs a permit. -/
theorem specific_reading_no_permit (w : Water) (h : residential w = true) :
    permitRequired w = false := by simp [permitRequired, h]

/-- The conflict arises exactly for residential spas. -/
theorem conflict_only_for_residential_spas (w : Water) :
    (permitRequired31 w && permitExcused5 w) = true ↔
      (w.kind = .spaBody ∧ residential w = true) := by
  rcases w with ⟨k, p, f, a⟩
  cases k <;> cases p <;> cases a <;> simp [permitRequired31, permitExcused5, isFacility, isPool,
    isSpa, isPIWF, residential]

/-- Read literally, § 43-9(f) requires drain covers on a backyard spa but not a backyard pool. -/
theorem drain_cover_asymmetry :
    drainCoverRequired ⟨.spaBody, true, 1, false⟩ = true ∧
    drainCoverRequired ⟨.basin, true, 1, false⟩ = false := by decide

/-- An apartment pool for three families is a "pool" and needs a permit. -/
example : permitRequired ⟨.basin, true, 3, false⟩ = true := by decide

/-- Every fine range is non-empty, the § 43-33(b) cap included. -/
theorem fine_range_consistent (k : Nat) (b : Bool) :
    (fineRange k b).1 ≤ (fineRange k b).2 := by
  unfold fineRange; split <;> split <;> decide

/-- The cap of § 43-4(e) is half the general maximum. -/
example : (fineRange 0 true).2 * 2 = (fineRange 0 false).2 := rfl

/-- Ten days of an unfenced pool after a prior conviction: up to $20,000. -/
example : maxTotal 10 1 false = dollars 20_000 := rfl

/-- Every chapter 43 offense can be fined over $500, so § 1-6(b) asks for knowledge.
Chapter 43 prescribes no culpable mental state, except "knowingly" in § 43-35(e)(3),
which asks the same. -/
theorem knowledge_always (k : Nat) (b : Bool) :
    knowledgeRequired (fineRange k b).2 false = true := by
  cases b <;> rfl

/-- Records: two years, or the longer state period. -/
example : retentionMonths 12 = 24 ∧ retentionMonths 36 = 36 := by decide

/-- A clear but algae-laden pool fails § 43-5(4). -/
example : residentialOk ⟨true, false, false, true, false⟩ = false := by decide

/-- The more restrictive minimum is at least each one. -/
theorem restrictive_min_ge (a b : Nat) : a ≤ controllingFloor a b ∧ b ≤ controllingFloor a b :=
  (controlling_is_stricter a b).2.2

/-- One unmet condition defeats a variance. -/
theorem variance_needs_all (a b c : Bool) : varianceMayBeGranted a b c false = false := by
  cases a <;> cases b <;> cases c <;> rfl

/-- A five-inch air gap fails; six inches passes. -/
example : fillLineOk false (5 * inch) false = false ∧ fillLineOk false (6 * inch) false = true := by
  decide

/-- A second line from the water supply to prime the pump is not allowed. -/
example : fillLineOk true 0 false (fillLineToPrimePump := true) = false := by decide

/-- A new residential pool needs no permit to operate; a new public pool does, and
none issues while fees are owed. -/
example : mayOperateNew true true false false = true ∧ mayOperateNew true true true false = false ∧
    mayOperateNew true false false false = false ∧ permitMayIssue true = false := by decide

/-- A permit issued 10 March 2026 expires 10 March 2027. -/
example : expiry (date 2026 3 10) = date 2027 3 10 := by decide

/-- One issued on 29 February 2024 runs to 1 March 2025 on the anniversary reading. -/
example : expiry (date 2024 2 29) = date 2025 3 1 := by decide

/-- A permit expiring Friday 13 March 2026, renewed Monday 16 March: late under § 43-31(a)
and the permit has lapsed, yet no late fee under § 43-31(b). -/
theorem late_but_no_fee :
    (date 2026 3 13).weekday = 4 ∧
    renewedOnTime (date 2026 3 13) (date 2026 3 16) = false ∧
    lateFee (date 2026 3 13) (date 2026 3 16) = false ∧
    valid (date 2025 3 13) (date 2026 3 16) = false := by decide

/-- On Tuesday the fee applies. -/
example : lateFee (date 2026 3 13) (date 2026 3 17) = true := by decide

/-- On time is never charged the fee. -/
theorem business_go_ge (h : Holidays) :
    ∀ (fuel : Nat) (d : Day) (k : Nat), d.n ≤ (plusBusinessDays.go h d k fuel).n
  | 0, d, k => by cases k <;> simp [plusBusinessDays.go]
  | _ + 1, d, 0 => by simp [plusBusinessDays.go]
  | fuel + 1, d, k + 1 => by
    simp only [plusBusinessDays.go]
    split <;> exact Nat.le_trans (Nat.le_succ d.n) (business_go_ge h fuel _ _)

theorem business_go_gt (h : Holidays) (fuel : Nat) (d : Day) (k : Nat) :
    d.n < (plusBusinessDays.go h d (k + 1) (fuel + 1)).n := by
  simp only [plusBusinessDays.go]
  split <;> exact Nat.lt_of_lt_of_le (Nat.lt_succ_self d.n) (business_go_ge h fuel _ _)

theorem next_business_day_later (d : Day) : d.n < (nextBusinessDay d).n :=
  business_go_gt noHolidays 37 d 0

theorem on_time_no_fee (e r : Day) (h : renewedOnTime e r = true) : lateFee e r = false := by
  have := next_business_day_later e
  simp only [renewedOnTime, lateFee, decide_eq_true_eq] at *
  simp only [decide_eq_false_iff_not]
  omega

/-- An address change on 1 June must be reported by 1 July; on 2 July the permit is void. -/
example : voidForNoAmendment (date 2026 6 1) (some (date 2026 7 1)) (date 2026 8 1) = false ∧
    voidForNoAmendment (date 2026 6 1) (some (date 2026 7 2)) (date 2026 7 2) = true := by decide

/-- With no application, the permit is not void while the thirty days run. -/
example : voidForNoAmendment (date 2026 6 1) none (date 2026 6 2) = false ∧
    voidForNoAmendment (date 2026 6 1) none (date 2026 7 1) = false ∧
    voidForNoAmendment (date 2026 6 1) none (date 2026 7 2) = true := by decide

/-- Inspections more than 12 months apart miss § 43-32(a), and so does a facility not
inspected since. -/
example : inspectedOften (date 2026 1 1) [date 2026 11 1, date 2027 11 1] (date 2027 12 1) = true ∧
    inspectedOften (date 2026 1 1) [date 2026 11 1, date 2027 11 2] (date 2027 12 1) = false ∧
    inspectedOften (date 2026 1 1) [] (date 2031 1 1) = false := by decide

/-- A 48-inch chain-link fence with 2-inch mesh and a gate latch at 40 of 48 inches passes;
a 47-inch fence fails. -/
example :
    enclosureOk ⟨true, 48 * inch, false, 2 * inch, 2 * inch, [(48 * inch, some (40 * inch), false)], true⟩
      = true ∧
    enclosureOk ⟨true, 47 * inch, false, 2 * inch, 2 * inch, [(47 * inch, some (40 * inch), false)], true⟩
      = false := by decide

/-- A removable mesh fence of the same size is not "permanently installed". -/
example : enclosureOk ⟨true, 48 * inch, false, 2 * inch, 2 * inch, [], false⟩ = false := by decide

/-- A picket fence with 4-inch gaps between pickets but 30-inch-tall slots passes, because
picket openings are measured horizontally; the same slots in a non-picket barrier fail. -/
theorem picket_measured_horizontally :
    enclosureOk ⟨true, 48 * inch, true, 30 * inch, 4 * inch, [], true⟩ = true ∧
    enclosureOk ⟨true, 48 * inch, false, 30 * inch, 4 * inch, [], true⟩ = false := by decide

/-- A latch at mid-height fails; the house door needs none. -/
example : gateOk (48, some 24, false) = false ∧ gateOk (48, none, true) = true := by decide

/-- Notice served 1 May: the health officer may enter on 12 May, not 11 May. -/
example : mayEnterToAbate (date 2026 5 1) (date 2026 5 11) false false = false ∧
    mayEnterToAbate (date 2026 5 1) (date 2026 5 12) false false = true := by decide

/-- A facility needing a permit and operated without a valid one may always be closed. -/
theorem no_permit_closable (h : Bool) : mayClose false h true true = true := rfl

/-- A residential pool (no permit needed), or an idle facility, only for a hazard. -/
example : mayClose false false (permitNeeded := false) = false ∧
    mayClose false false (operated := false) = false ∧
    mayClose false true (permitNeeded := false) = true := by decide

/-- A letter-size sheet (8½ × 11) with one-inch letters is a lawful sign; a 5 × 7 card is not. -/
example : signOk ⟨68, 88, 8, true, true⟩ = true ∧ signOk ⟨40, 56, 8, true, true⟩ = false := by
  decide

/-- A swimmer in a closed pool commits an offense whoever they are. -/
example : closureOffense ⟨false, true, false, false, true, true⟩ = true := by decide

/-- (e)(1) reaches only the health officer's sign. -/
example : closureOffense ⟨true, false, false, false, true, false⟩ = false ∧
    closureOffense ⟨true, false, false, false, true, true⟩ = true := by decide

/-- § 43-35(d) refers to "the requirements of subsection (b)", which imposes none on the
person in charge; the duties are in (c). -/
theorem subsection_b_has_no_duty_for_person_in_charge :
    dutiesOfPersonInCharge 'b' = [] ∧ dutiesOfPersonInCharge 'c' ≠ [] := by decide

/-- The § 43-35(h) notice deadline falls before the hearing deadline. -/
theorem notice_before_hearing (a : Day) :
    (hearingNoticeDeadline a).n < (hearingDeadline a).n := by
  simp [hearingNoticeDeadline, hearingDeadline, Day.plus]

/-- Nothing keeps notice and hearing from the same day. -/
theorem no_minimum_notice :
    scheduleOk (date 2026 5 1) (date 2026 5 6) (date 2026 5 6) = true := by decide

/-- A suspension on 1 June 2026 needs a hearing by 11 June. -/
example : suspensionHearingDeadline (date 2026 6 1) = date 2026 6 11 := by decide

/-- A reinspection request on Thursday 4 June 2026 must be met by Tuesday 9 June. -/
example : reinspectionDeadline (date 2026 6 4) = date 2026 6 9 := by decide

/-- Three violations in 12 months are a ground, across a 29 February too; a first one
a day more than 12 months before the decision does not count. -/
example :
    revocationGround false [date 2027 3 1, date 2027 6 1, date 2028 1 1] (date 2028 3 1) = true ∧
    revocationGround false [date 2027 3 1, date 2027 6 1, date 2028 1 1] (date 2028 3 2) = false := by
  decide

/-- 180 days, not 181. -/
example : revocationLengthOk 180 = true ∧ revocationLengthOk 181 = false := by decide

/-- Four months of a three-year average is a ninth of the total: (sum / 3) * 4 / 12 = sum / 9
when the sum divides evenly. -/
theorem four_months_is_one_ninth (k : Nat) : (9 * k / 3) * 4 / 12 = 9 * k / 9 := by omega

/-- With balance 1,000, debt 50 and expenditures 900 a year (reserve 300): 650 by one
reading, 750 by the other. -/
theorem debt_reading_differs :
    transferableDebtFromBalance 1000 50 900 900 900 = 650 ∧
    transferableDebtFromExpenditures 1000 50 900 900 900 = 750 := by decide

/-- Funds wholly committed under a grant are not transferable on either reading. -/
example : transferableDebtFromBalance 1000 50 900 900 900 (committed := 1000) = 0 ∧
    transferableDebtFromExpenditures 1000 50 900 900 900 (committed := 1000) = 0 := by decide

/-- A fiscal year ending 30 June 2026: transfers by 29 August 2026. -/
example : transferDeadline (date 2026 6 30) = date 2026 8 29 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def residentialSpa : OpenQuestion where
  sections := [(.HS, "757.001")]
  question := "Houston Code §§ 43-2, 43-5, 43-31: does a residential spa, which § 43-2 does \
    not exclude from 'spa', need a § 43-31 operating permit despite § 43-5?"
  assumed := "No: § 43-5, the specific rule, controls (`permitRequired`)."

def renewalGrace : OpenQuestion where
  sections := [(.HS, "757.001")]
  question := "Houston Code § 43-31(a)–(b): is a facility that renews on the business day after \
    expiration operating without a valid permit in the interval?"
  assumed := "Yes, by the text (`late_but_no_fee`); (b) only waives the fee."

def fundDebt : OpenQuestion where
  sections := [(.HS, "757.001")]
  question := "Houston Code § 43-38(b): is 'debt' subtracted from the fund balance or from the \
    four-month expenditure reserve?"
  assumed := "Both readings are modelled; neither is taken as the law."

def twelveMonths : OpenQuestion where
  sections := [(.HS, "757.001")]
  question := "Houston Code §§ 43-32(a), 43-37(a)(2): how are 'at least once every 12 \
    months' and 'within the preceding 12-month period' counted?"
  assumed := "In calendar months (§ 1-2): each inspection by the same date 12 months after \
    the last (`inspectedOften`); violations from the date 12 months before the decision, \
    that day included (`revocationGround`)."

theorem twelveMonths_settled : Settled twelveMonths := sorry
theorem residentialSpa_settled : Settled residentialSpa := sorry
theorem renewalGrace_settled : Settled renewalGrace := sorry
theorem fundDebt_settled : Settled fundDebt := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch43PoolSpaSafety
