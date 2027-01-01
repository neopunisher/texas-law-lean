import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 47, Article I: water and sewers, in general

Written from the printed code (Supplement No. 92), Article I (§§ 47-1 to 47-60),
in three passes:

1. **Types** – a meter, a fire line, a property near a sewer main or a city well.
2. **The text, clause by clause** – meters and connections (§§ 47-3 to 47-23),
   fire hydrants and fire lines (§§ 47-27, 47-30, 47-31, 47-37(c), 47-38),
   misuse of water (§§ 47-37(a)–(b), 47-38(a)),
   pollution and drains (§§ 47-32, 47-35, 47-36, 47-50), notices and deadlines
   (§§ 47-11, 47-16, 47-21, 47-39, 47-46 to 47-48), liens (§ 47-45), refunds
   (§ 47-49) and penalties (§§ 47-7, 47-9, 47-11, 47-32, 47-50).
3. **Statements and proofs.**

Money is in cents (`Cents`), distances in feet, durations in days.

What the text leaves open, each stated as a theorem:

* **A cross-reference to a repealed section.** § 47-14(d)(1) makes approval of
  service outside the city depend on payment of "the ordinances listed in
  section 47-42", but §§ 47-40 to 47-42 were repealed in 1996
  (`outside_service_cites_repealed`). The Code's own editor's note flags it
  ("Regarding references to section 47-42, see section 47-325"), so this is a
  known stale reference rather than a silent one; read that way the condition
  is the impact-fee charges that replaced the listed charges, and since (d)(1)
  already requires "all applicable charges prescribed by the ordinances of the
  city", the lost list takes nothing away.
* **The refund rule can go negative.** § 47-49(3): for a fee "in excess of
  $25.00, the city will retain the first $25.00 and ten percent thereof and
  refund the balance". Whether "thereof" is ten percent of the fee or of the
  $25, a fee just over $25 leaves the city keeping more than the fee
  (`refund_negative_fee_reading`, `refund_negative_base_reading`); the two
  readings agree on fees from $25.01 to $25.09 (`refund_readings_agree_low`)
  and differ on every fee above $25.09 (`refund_readings_differ`). Read with a
  floor of zero, nothing is refunded on fees up to $27.77 (ten percent of the
  fee) or $27.50 (ten percent of the $25).
* **A fine above the state ceiling.** § 47-32 sets a fine "of not more than
  $4,000.00" for putting filth in, or bathing in, a city reservoir. Local
  Government Code § 54.001(b) allows $4,000 only for rules governing "the
  dumping of refuse"; a public-health rule is capped at $2,000. Bathing is not
  dumping refuse, so for it the stated maximum is above the ceiling
  (`bathing_fine_above_state_cap`). The state cap controls; read so, the
  bathing fine is at most $2,000.
* **Two fine floors.** § 47-9 sets "not less than $50.00 and no more than
  $500.00 unless otherwise specified"; §§ 47-7, 47-11 and 47-32 each state a
  ceiling and name no floor. Whether the $50 floor still applies to them is
  open (`CaseLaw.tamperFloor`); both readings are modelled.
* **Installment plans whose length depends on the month.** § 47-18.1(d): the
  17 later installments fall "on the last day of each even-numbered month
  thereafter", so a plan's length depends on when it begins
  (`installments_span`): 33 months if begun in an odd month; begun in an even
  month, 34 if "thereafter" skips that month's own last day, 32 if it does not
  (`installments_span_same_month`). A note on the arithmetic, not a defect.

Choices, each marked "**A choice:**" where made: "within N feet" includes N;
"at least N days" is N or more whole days.

The §§ 47-11, 47-32 and 47-50 offenses carry fines over $500 and name no mental
state, so § 1-6(b) asks for knowledge (`knowing`).

Not modelled: the drinking-water program (§ 47-6), the application forms
(§§ 47-8, 47-12, 47-14(c)), the department's general duty of an accurate bill
(§ 47-15), access and fire-department rights (§§ 47-26, 47-28), the esplanade
donation rules beyond their conditions (§ 47-43(b)–(d)), the lien form
(§ 47-45(b)–(f)). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch47General

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Article I rests on or runs against: the municipal fine
ceiling (Local Government Code § 54.001). -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["1-2", "1-6", "47-3", "47-4", "47-5", "47-7", "47-9", "47-10", "47-11", "47-12",
   "47-13", "47-14",
   "47-16", "47-18", "47-18.1", "47-20", "47-21", "47-22", "47-23", "47-24", "47-27",
   "47-30", "47-31", "47-32", "47-35", "47-36", "47-37", "47-38", "47-39", "47-43",
   "47-45", "47-46", "47-47", "47-48", "47-49", "47-50"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Penalties: §§ 47-7, 47-9, 47-11, 47-32, 47-50 -/

/-- § 47-9: "Each offense shall be punishable by a fine of not less than $50.00
and no more than $500.00 unless otherwise specified. Each day the violation
continues shall constitute a separate offense." The chapter's default range, in cents. -/
def defaultFine : FineRange := ⟨50_00, 500_00⟩

/-- § 47-7 "Violation of this section shall be punishable by a fine not to
exceed $500.00", read as replacing all of § 47-9's range (no floor). -/
def tamperFineNoFloor : FineRange := ⟨0, 500_00⟩

/-- § 47-7 read as replacing only the ceiling: § 47-9's $50 floor stays. -/
def tamperFineWithFloor : FineRange := ⟨50_00, 500_00⟩

/-- § 47-11 "a fine not to exceed $2,000.00. Each day the violation continues
shall constitute a separate offense." **A choice:** no floor, as in
`tamperFineNoFloor`. -/
def sewerConnectFine : FineRange := ⟨0, 2_000_00⟩

/-- § 47-11 read as keeping § 47-9's $50 floor. -/
def sewerConnectFineWithFloor : FineRange := ⟨50_00, 2_000_00⟩

/-- § 47-32 "a fine of not more than $4,000.00". **A choice:** no floor, as in
`tamperFineNoFloor`. -/
def reservoirFine : FineRange := ⟨0, 4_000_00⟩

/-- § 47-32 read as keeping § 47-9's $50 floor. -/
def reservoirFineWithFloor : FineRange := ⟨50_00, 4_000_00⟩

/-- § 47-50(c) "a fine of not less than $500.00 nor more than $2,000.00 for
each violation. Each day in which a violation occurs shall constitute a
separate offense." -/
def wellheadFine : FineRange := ⟨500_00, 2_000_00⟩

/-- Highest total fine for a violation lasting `days` days, one offense a day
(§§ 47-9, 47-11, 47-50(c)). -/
def maxTotal (r : FineRange) (days : Nat) : Cents := perDay r.hi days

/-- Lowest total fine for the same. -/
def minTotal (r : FineRange) (days : Nat) : Cents := perDay r.lo days

/-- What § 47-32 forbids: "put any filth, animal matter, chips, shavings or
any other substance into" a reservoir (refuse), or "bathe" in one. -/
inductive ReservoirAct where
  | deposit
  | bathe
  deriving DecidableEq, Repr

/-- What each § 47-32 act governs, for LG § 54.001(b) (Common's `stateCap`:
$2,000 for "public health and sanitation, other than the dumping of refuse",
$4,000 for "the dumping of refuse"). **A choice:** putting a substance into a
reservoir is dumping refuse; bathing is public health and sanitation. -/
def ReservoirAct.subject : ReservoirAct → PenaltySubject
  | .deposit => .dumpingRefuse
  | .bathe => .publicHealthSanitation

/-- § 47-32's second sentence: recreation on Lake Houston, where authorized,
is not barred. The offense needs knowledge (§ 1-6(b)). -/
def reservoirOffense (act : ReservoirAct) (onLakeHouston authorizedThere knowing : Bool) : Bool :=
  knowing &&
    match act with
    | .deposit => true
    | .bathe => !(onLakeHouston && authorizedThere)

/-! ## 2. Meters and connections: §§ 47-3 to 47-23 -/

/-- § 47-3: in an annexed district's area, "no building permits within such
area shall be issued by the city, and no connections for services from any
such facilities will be allowed" until the facilities are placed "in such
proper operational condition" (a judgment, a Bool input). -/
def annexedAreaPermitAllowed (facilitiesRestored : Bool) : Bool := facilitiesRestored

/-- § 47-4: a fire sprinkler line. -/
structure FireLine where
  /-- installed before October 2, 2002 -/
  installedBefore2002 : Bool
  /-- (b)(1) testing found "an unauthorized flow of water through the fire line" -/
  unauthorizedFlow : Bool
  /-- (b)(2) "an illegal connection ... through which water for domestic purposes can flow" -/
  illegalConnection : Bool
  /-- (b)(3) owner or manager "fails to provide access upon request" -/
  refusedAccess : Bool
  deriving DecidableEq, Repr

/-- § 47-4(b): an unmetered fire line may continue unmetered when it was
installed before October 2, 2002 and none of (b)(1)–(3) has happened. -/
def mayStayUnmetered (f : FireLine) : Bool :=
  f.installedBefore2002 && !(f.unauthorizedFlow || f.illegalConnection || f.refusedAccess)

/-- § 47-4(b)'s date. -/
def sprinklerCutoff : Day := date 2002 10 2

/-- "installed prior to October 2, 2002". -/
def installedBefore (d : Day) : Bool := decide (d < sprinklerCutoff)

/-- § 47-5: who may "make any tap, or connection with, or repair or attachment
to the water mains". -/
inductive Tapper where
  | departmentEmployee
  | writtenlyAuthorized
  | underCityContract
  | other
  deriving DecidableEq, Repr

/-- § 47-5: unlawful for anyone else. -/
def unlawfulTap : Tapper → Bool
  | .other => true
  | _ => false

/-- § 47-7: removing, repairing or tampering with the service connection,
"except with the consent of the utility official"; not "shutting off the water
at the meter if necessary to prevent water loss due to frozen water pipes and
other emergencies" by "the resident or custodian". -/
def tamperOffense (consent residentOrCustodian emergencyShutoff : Bool) : Bool :=
  !consent && !(residentOrCustodian && emergencyShutoff)

/-- § 47-10: "The owner of the premises will be held responsible for all
damages to meters resulting from hot water backing up into them." -/
def ownerOwesMeterDamage (hotWaterBackup : Bool) (damageCents : Cents) : Cents :=
  if hotWaterBackup then damageCents else 0

/-- § 47-11: the facts it asks about. `none`: not done. -/
structure SewerProperty where
  /-- "real property having a building or structure thereon" -/
  hasBuilding : Bool
  /-- feet to the nearest city sewer main -/
  feetToMain : Nat
  /-- the day of the department's notice -/
  noticeDay : Option Day
  /-- the day of the application for the sewer tap permit -/
  appliedDay : Option Day
  /-- the day "any fee due the city for the permit" was paid (the application
  day if none is due) -/
  feePaidDay : Option Day
  /-- the day the connection was completed -/
  connectedDay : Option Day
  hasSepticTanks : Bool
  /-- the day every septic tank had been removed, or emptied and filled with
  sand or dirt -/
  septicDoneDay : Option Day
  /-- extra days granted "because of extraordinary circumstances" -/
  extraDays : Nat
  /-- § 1-6(b) -/
  knowing : Bool
  deriving DecidableEq, Repr

/-- § 47-11 "having a building or structure thereon" and "within 300 feet of a
city sewer main". **A choice:** 300 included. -/
def mustConnect (p : SewerProperty) : Bool := p.hasBuilding && p.feetToMain ≤ 300

/-- § 47-11 "six months after the date of the application", plus any extension.
§ 1-2 "Year, month": a calendar month. -/
def connectDeadline (applied : Day) (extraDays : Nat) : Day := (plusMonths applied 6).plus extraDays

/-- A step is late when it was done after `deadline`, or is still not done and
`deadline` has passed. -/
def stepMissed (done : Option Day) (deadline today : Day) : Bool := decide (deadline < done.getD today)

/-- § 47-11: "within 60 days of notice" apply and pay the fee; complete the
connection, and remove or fill any septic tanks, within six months of applying.
An owner "who after notice from the department fails" to do so offends; `today`
is the day the facts are judged. Knowledge is needed (§ 1-6(b)). **A choice:**
additional time granted for the connection also extends the septic tank work,
which is due "During the same six-month time period". -/
def sewerConnectOffense (p : SewerProperty) (today : Day) : Bool :=
  mustConnect p && p.knowing &&
    match p.noticeDay with
    | none => false
    | some notice =>
      stepMissed p.appliedDay (notice.plus 60) today || stepMissed p.feePaidDay (notice.plus 60) today ||
        match p.appliedDay with
        | none => false
        | some applied =>
          let deadline := connectDeadline applied p.extraDays
          stepMissed p.connectedDay deadline today ||
            (p.hasSepticTanks && stepMissed p.septicDoneDay deadline today)

/-- § 47-12: "Upon obtaining a permit ..., and upon making the deposit required
by section 47-126 ..., and executing a form of agreement", a person "shall ...
be entitled to receive ... sanitary sewer service." -/
def sewerEntitled (permit deposit agreement : Bool) : Bool := permit && deposit && agreement

/-- § 47-13: "No permit will be issued ... until the city has approved the
plans ... and the applicable connection charge has been paid to the city in
cash in full." -/
def privateSewerPermit (plansApproved : Bool) (chargeCents paidCashCents : Cents) : Bool :=
  plansApproved && decide (chargeCents ≤ paidCashCents)

/-- § 47-14(d)–(e): an application for retail service outside the city. -/
structure OutsideApp where
  signed : Bool
  /-- (d)(1) "all applicable charges ... including ... the ordinances listed in section 47-42" -/
  chargesPaid : Bool
  /-- (d)(2) tapping and meter charges and any deposit -/
  tapMeterDepositPaid : Bool
  sewer : Bool
  /-- (d)(3) plumbing fees paid and inspection passed -/
  plumbingInspected : Bool
  /-- (d)(4) proof: outside the city, common ownership, sole ultimate consumer -/
  proofSubmitted : Bool
  /-- (e) "engineeringly feasible and ... sufficient capacity" -/
  feasible : Bool
  deriving DecidableEq, Repr

/-- § 47-14(d)–(e): the director may approve. (A conditional approval for a
plumbing system not yet built is not modelled.) -/
def outsideApprovable (a : OutsideApp) : Bool :=
  a.signed && a.chargesPaid && a.tapMeterDepositPaid &&
    (!a.sewer || a.plumbingInspected) && a.proofSubmitted && a.feasible

/-- § 47-14(d)(1) names this section's list. -/
def outsideServiceListSection : String := "47-42"

/-- § 47-16(b): the utility official may disconnect a nonconforming private
sewer "after five days' notice to the owner". **A choice:** the fifth day after
the notice is enough, counting as § 1-2 "Computation of time" does (the day of
notice not counted, the day of the act counted). -/
def mayDisconnectPrivateSewer (daysSinceNotice : Nat) : Bool := 5 ≤ daysSinceNotice

/-- § 47-18(a): an application "for the purchase of a water meter" is accepted
only with "payment in full for the meter and appurtenances as well as the
inspection fee". -/
def meterAppAccepted (meterCost inspection paid : Cents) : Bool :=
  decide (meterCost + inspection ≤ paid)

/-- § 47-18(a): exchanging for a larger meter costs "the difference between the
cost of the original meter and the new larger meter plus the inspection fee". -/
def exchangeCharge (oldCost newCost inspection : Cents) : Cents :=
  newCost - oldCost + inspection

/-- § 47-18(b): "Any person turning on the water without written approval of the
department shall be guilty of an offense." -/
def turnOnOffense (writtenApproval : Bool) : Bool := !writtenApproval

/-- § 47-18(d): a missed inspection appointment costs the extra fee unless "at
least one hour's notice" was given. Minutes of notice. -/
def missedAppointmentFee (kept : Bool) (minutesNotice : Nat) : Bool :=
  !kept && minutesNotice < 60

/-- § 47-18.1(c): "a $50.00 reduction in the amount of any meter charge" for an
acquired customer whose premises were served by the private utility's meter
"in the six months preceding acquisition or decertification"; and, for a customer of a utility
"which has been acquired by the city" (not one whose certificate was only
revoked or amended), an exchange "for a meter of like size with no meter charge"
where that meter is still in use. -/
def acquiredMeterCharge (charge : Cents) (servedInSixMonths likeSizeExchange utilityAcquired : Bool) :
    Cents :=
  if likeSizeExchange && utilityAcquired then 0
  else if servedInSixMonths then charge - 50_00 else charge

/-- § 47-18.1(d): "Each such installment shall be 1/18 of the total payment." -/
def installments : Nat := 18

/-- § 47-18.1(d): the 17 later installments fall "on the last day of each
even-numbered month thereafter". Month numbers (1–12) of the n-th later
installment (n from 1), starting after month `m`. -/
def nextEven (m : Nat) : Nat := if m % 2 = 0 then m + 2 else m + 1

/-- Months from application (month `m`) to the last installment: the first
later one falls in `nextEven m - m` months, each other two months on.
**A choice:** "thereafter" excludes the month of application. -/
def monthsToLast (m : Nat) : Nat := (nextEven m - m) + 2 * 16

/-- The other reading: the last day of an even month of application is itself
"thereafter" (it comes after the application date). -/
def nextEvenSame (m : Nat) : Nat := if m % 2 = 0 then m else m + 1

def monthsToLastSame (m : Nat) : Nat := (nextEvenSame m - m) + 2 * 16

/-- § 47-18.1(e): a later acquired customer pays the full charges "less any
payments or installments made by the first customer and any intervening
customers". -/
def subsequentOwes (full : Cents) (paidBefore : List Cents) : Cents :=
  full - paidBefore.foldl (· + ·) 0

/-- § 47-20: "an offense for any person to install, repair, or perform any work
or adjustment to a city water meter ... without authorization". -/
def meterWorkOffense (authorized : Bool) : Bool := !authorized

/-- § 47-21: the customer must uncover an obstructed meter "within 30 days of
the notice"; after that the city may remove it and charge its cost. Where it "is
obstructed by persons not controlled by the customer or owner, or by conditions
beyond control of the customer" (`beyondControl`), the city may clear it without
that wait. -/
def cityMayClearMeter (daysSinceNotice : Nat) (cleared : Bool) (beyondControl : Bool := false) : Bool :=
  !cleared && (beyondControl || 30 < daysSinceNotice)

/-- § 47-22(a): "Transient Water Meter Size (Inches) Deposit 1 $500.00
2 $1,000.00 3 $1,500.00". `none` for any other size. -/
def transientDeposit : Nat → Option Cents
  | 1 => some 500_00
  | 2 => some 1_000_00
  | 3 => some 1_500_00
  | _ => none

/-- § 47-22(c): "Any transient meter moved from its original location by
unauthorized personnel shall authorize the city to forfeit the entire amount
of the customer's deposit." -/
def depositForfeited (size : Nat) (movedByUnauthorized : Bool) : Cents :=
  if movedByUnauthorized then (transientDeposit size).getD 0 else 0

/-- § 47-23: water is not furnished where "the only fixture available is a
hydrant or spigot placed in the parking section of the street", "With the
exception of temporary service for building construction purposes and
similar circumstances". -/
def streetSpigotServiceBarred (onlyStreetSpigot temporaryConstruction : Bool)
    (similarCircumstance : Bool := false) : Bool :=
  onlyStreetSpigot && !(temporaryConstruction || similarCircumstance)

/-- § 47-24(b): "the city shall never be liable for any direct, indirect,
special, incidental or consequential damages arising out of or relating to
water or water services". -/
def cityWaterDamages (_claimed : Cents) : Cents := 0

/-! ## 3. Fire protection: §§ 47-27, 47-30, 47-31, 47-37(c), 47-38 -/

/-- § 47-27: "No water service connection for fire protection or hydraulic
motors shall be made larger than eight inches unless approved". -/
def fireConnectionAllowed (inches : Nat) (approved : Bool) : Bool := inches ≤ 8 || approved

/-- § 47-30(a): who may open a public hydrant. -/
inductive HydrantUser where
  | fireDepartment
  | healthDepartment
  | authorizedByUtilityOfficial
  | other
  deriving DecidableEq, Repr

/-- § 47-30(a): opening or drawing from a hydrant by anyone else. -/
def hydrantOffense : HydrantUser → Bool
  | .other => true
  | _ => false

/-- § 47-30(b): taking water from a cistern or fire plug, "unless authorized by
the department, ... except in time of fire". -/
def cisternOffense (authorized timeOfFire : Bool) : Bool := !authorized && !timeOfFire

/-- § 47-31: "No person shall in any manner obstruct the access to any hydrant". -/
def hydrantObstructionOffense (obstructs : Bool) : Bool := obstructs

/-- § 47-37(c): a pre-2002 unmetered sprinkler line, or one with a backflow
device and bypass meter, used for other than fire protection "in excess of
1,000 gallons per month for each fire system, except for permitted
construction, remodeling or expansion", must be metered. Asked of one fire
system and one month: all its use other than fire protection, and the part of
that used for the permitted work. -/
def fireLineMustBeMetered (otherUseGallons permittedWorkGallons : Nat) : Bool :=
  1_000 < otherUseGallons - permittedWorkGallons

/-- § 47-38(b): after notice the line "must be metered with a fire rated meter
within 120 days"; if not, "service to all other service accounts except fire
service accounts ... shall be terminated". -/
def otherAccountsTerminated (daysSinceNotice : Nat) (meterInstalled : Bool) : Bool :=
  !meterInstalled && 120 < daysSinceNotice

/-- § 47-38(b)(1)–(4): the hearing official may suspend the notice when the
customer shows: no other § 47-4 violation "within the preceding period of five
years", the violation was "not intentionally committed", "effective steps"
taken, and agreement to reimburse. -/
def noticeSuspendable (yearsSincePriorViolation : Option Nat)
    (intentional effectiveSteps agreesToReimburse : Bool) : Bool :=
  (match yearsSincePriorViolation with
   | none => true
   | some y => 5 ≤ y) && !intentional && effectiveSteps && agreesToReimburse

/-! ## 4. Misuse, drains and wellheads: §§ 47-35 to 47-37, 47-38(a), 47-50 -/

/-- § 47-35: pumping percolating water into streets, storm sewers, ditches or
waterways, "except as a temporary measure where required as an incident to
the bona fide excavation for the construction of a building or structure, or
any public work". -/
def percolatingWaste (pumpsIntoPublicWay temporaryForExcavation : Bool) : Bool :=
  pumpsIntoPublicWay && !temporaryForExcavation

/-- § 47-36(a): a drain crossing a concrete sidewalk needs "not less than two
inches of concrete on top"; a leader whose top is more than 25 feet above
curb must go "into a catch basin or curb inlet". -/
structure Drain where
  concreteCoverInches : Nat
  crossesConcreteWalk : Bool
  leaderHeightFeet : Nat
  intoCatchBasin : Bool
  deriving DecidableEq, Repr

/-- § 47-36(a): the drain conforms (as to the measures). -/
def drainConforms (d : Drain) : Bool :=
  (!d.crossesConcreteWalk || 2 ≤ d.concreteCoverInches) &&
    (d.leaderHeightFeet ≤ 25 || d.intoCatchBasin)

/-- § 47-36(b): "failure for five days ... after receiving such notice, shall
constitute an offense, and each day ... shall constitute a separate offense".
Offenses after `days` full days of nonconformity from notice. **A choice:** the
completed five-day failure is one offense and each later day another; the days
within the five are not counted apart. -/
def drainOffenses (days : Nat) (conforms : Bool) : Nat :=
  if conforms then 0 else days - 4

/-- § 47-37(a): the uses of city water it forbids. "Any waste or misuse of water
shall be an offense." -/
inductive WaterMisuse where
  /-- applied "to any use different from that named in the application or contract" -/
  | differentUse
  /-- a customer supplying "other persons or ... other families", or permitting them to take it -/
  | suppliesOthers
  /-- a tap or connection made to furnish water "to other families on such property" -/
  | connectionForOtherFamilies
  | theft
  | unauthorizedConnection
  | meterBypass
  /-- "any other device or arrangement" keeping the meter from measuring correctly -/
  | meterDefeatingDevice
  | waste
  deriving DecidableEq, Repr

/-- § 47-37(a). Supplying others is forbidden to "any customer"; the rest to any
person. -/
def misuseOffense (act : WaterMisuse) (isCustomer : Bool) : Bool :=
  match act with
  | .suppliesOthers => isCustomer
  | _ => true

/-- § 47-37(b): an offense to use city water "(i) from a connection to a city
water main except through meter properly measuring the flow, (ii) for any
property that does not have a separate meter to measure water for the family or
business receiving the water, or (iii) for any purpose not specified in the
application, contract or permit". § 47-37(c) lets an unmetered sprinkler line
installed before October 2, 2002, or one with an approved backflow device and
bypass meter (`sprinklerLine`), be "used only for fire protection", and § 47-4(b)
continues the unmetered service; (i) and (ii) are read not to reach that use. -/
def waterUseOffense (throughProperMeter separateMeter purposeSpecified : Bool)
    (sprinklerLine : Bool := false) (forFireProtection : Bool := false) : Bool :=
  (!(sprinklerLine && forFireProtection) && (!throughProperMeter || !separateMeter)) ||
    !purposeSpecified

/-- § 47-38(a): a customer who "causes or permits any waste or misuse of city
water" may be cut off after notice, and "Violation of this subsection shall be
an offense." -/
def customerMisuseOffense (isCustomer causesOrPermitsMisuse : Bool) : Bool :=
  isCustomer && causesOrPermitsMisuse

/-- § 47-37(a)(1)–(5): prima facie evidence of misuse "if the person is the
customer or owner of the property and" one of them holds. -/
structure MeterFacts where
  customerOrOwner : Bool
  bypassesMeter : Bool
  /-- (2) meter prevented from registering correctly -/
  misregisters : Bool
  /-- (2) "unless the faulty measurement is due to age, normal wear and tear or natural causes" -/
  dueToWear : Bool
  diverted : Bool
  meterRemoved : Bool
  wastewaterDiverted : Bool
  deriving DecidableEq, Repr

def primaFacieMisuse (m : MeterFacts) : Bool :=
  m.customerOrOwner &&
    (m.bypassesMeter || (m.misregisters && !m.dueToWear) || m.diverted || m.meterRemoved ||
      m.wastewaterDiverted)

/-- § 47-50(a): what is near a city water well. -/
inductive NearWell where
  /-- (1) tile or concrete sewer, appurtenance, septic tank, storm sewer, cemetery -/
  | sewerOrCemetery
  /-- (2) livestock in pastures -/
  | livestock
  /-- (3) septic drain field, absorption or evapotranspiration bed; petroleum or
  chemical tank or pipeline -/
  | drainFieldOrTank
  /-- (4) spray irrigation from an on-site sewage facility -/
  | sprayIrrigation
  /-- (5) a water well not meeting state rules -/
  | waterWell
  /-- (6) sewage wet well or pumping station -/
  | sewagePump
  /-- (7) a ditch for industrial or sewage treatment waste -/
  | wasteDitch
  /-- (8) sewage plant, feed lot, solid waste site -/
  | treatmentPlant
  /-- (9) sludge or effluent applied to land -/
  | sludge
  /-- (10) oil or gas well -/
  | oilGasWell
  deriving DecidableEq, Repr

/-- § 47-50(a): the protected distance in feet. -/
def wellDistance : NearWell → Nat
  | .sewerOrCemetery | .livestock => 50
  | .drainFieldOrTank | .sprayIrrigation | .waterWell => 150
  | .sewagePump | .wasteDitch => 300
  | .treatmentPlant | .sludge | .oilGasWell => 500

/-- § 47-50(a)(1) affirmative defense for a sanitary or storm sewer "located ten
feet or more from the city water well", of ductile iron or PVC to AWWA
standards, "minimum working pressure of 150 psi or greater", pressure joints. -/
def sewerDefense (feet psi : Nat) (pipeOk pressureJoints : Bool) : Bool :=
  10 ≤ feet && 150 ≤ psi && pipeOk && pressureJoints

/-- § 47-50(a): the offense, "within" the distance. **A choice:** the distance
itself is within. `isSewer` marks a sanitary or storm sewer under (1). The
offense needs knowledge (§ 1-6(b)). -/
def wellheadOffense (k : NearWell) (feet : Nat) (isSewer : Bool) (psi : Nat)
    (pipeOk pressureJoints knowing : Bool) : Bool :=
  knowing && decide (feet ≤ wellDistance k) &&
    !(k == .sewerOrCemetery && isSewer && sewerDefense feet psi pipeOk pressureJoints)

/-! ## 5. Notices, liens, refunds: §§ 47-39, 47-43, 47-45 to 47-49 -/

/-- § 47-39: a consumer "shall notify the department at least two days prior to
the time he desires his premises to be disconnected". -/
def disconnectNoticeOk (daysBefore : Nat) : Bool := 2 ≤ daysBefore

/-- § 47-43(a)(2)–(3): an esplanade irrigation system is accepted when the
application is complete, the system acceptable, and "all outstanding water
bills for the system" are paid; the director may not excuse them. -/
def esplanadeAccepted (complete acceptable : Bool) (unpaidBills : Cents) : Bool :=
  complete && acceptable && unpaidBills == 0

/-- § 47-45(g): "No water or sewer services shall be provided to property
encumbered by a lien", unless "the customer agrees in writing to pay the
accrued ... charges ... in accordance with a payment schedule". -/
def serviceAllowedUnderLien (lien paymentAgreement : Bool) : Bool := !lien || paymentAgreement

/-- § 47-46(a): notice "At least seven days prior to recording of a lien". -/
def lienNoticeTimely (daysBeforeRecording : Nat) : Bool := 7 ≤ daysBeforeRecording

/-- § 47-46(b): the grounds of a written protest. -/
inductive LienProtest where
  | notOwed
  | otherSite
  | homestead
  deriving DecidableEq, Repr

/-- § 47-47: after posting, "an additional six calendar days for payment before
terminating service" (commercial customer with tenants). -/
def commercialMayTerminate (daysSincePosting : Nat) : Bool := 6 < daysSincePosting

/-- § 47-48: the posting rule applies to "a multifamily residence with five or
more units", and service may end after "an additional six calendar days". -/
def multifamilyNoticeRequired (units : Nat) : Bool := 5 ≤ units

/-- § 47-48: why service is being ended. The posting rule covers termination "for
failure to make an application for service, make a payment or pay a required
deposit when required"; `other` is any other ground (misuse, say). -/
inductive TerminationGround where
  | noApplication
  | noPayment
  | noDeposit
  | other
  deriving DecidableEq, Repr

/-- § 47-48: whether the department may terminate so far as that section's
posting and six days go. -/
def multifamilyMayTerminate (units daysSincePosting : Nat) (ground : TerminationGround := .noPayment) :
    Bool :=
  !multifamilyNoticeRequired units || ground == .other || 6 < daysSincePosting

/-- § 47-48: removing the notice is unlawful until the earliest of payment, the
stated termination date, or the termination "is cancelled by the utility official
or prohibited by a court of competent jurisdiction"; "a tenant ... may remove
the termination notice from his or her door". -/
def noticeRemovalOffense (paid datePassed cancelled tenantOwnDoor : Bool)
    (courtProhibited : Bool := false) : Bool :=
  !(paid || datePassed || cancelled || courtProhibited || tenantOwnDoor)

/-- § 47-49(1)–(3), reading "ten percent thereof" as ten percent of the fee.
Refund in cents, with no floor; `none` when no refund is made. -/
def refundFeeReading (fee : Cents) (expired : Bool) : Option Int :=
  if expired || fee ≤ 25_00 then none
  else some ((fee : Int) - 25_00 - (fee : Int) / 10)

/-- § 47-49(3), reading "ten percent thereof" as ten percent of the $25.00. -/
def refundBaseReading (fee : Cents) (expired : Bool) : Option Int :=
  if expired || fee ≤ 25_00 then none
  else some ((fee : Int) - 25_00 - 2_50)

/-! ## 6. Statements and proofs -/

/-- § 47-9 and its per-day counting: a 10-day violation runs $500 to $5,000. -/
example : minTotal defaultFine 10 = 500_00 ∧ maxTotal defaultFine 10 = 5_000_00 := by decide

/-- § 47-50(c): ten days within 150 feet of a well with a fuel tank: $5,000 to $20,000. -/
example : minTotal wellheadFine 10 = 5_000_00 ∧ maxTotal wellheadFine 10 = 20_000_00 := by decide

/-- Every stated range in Article I has its floor at or below its ceiling. -/
theorem ranges_consistent :
    [defaultFine, tamperFineNoFloor, tamperFineWithFloor, sewerConnectFine, sewerConnectFineWithFloor,
      reservoirFine, reservoirFineWithFloor, wellheadFine].all (fun r => decide (r.lo ≤ r.hi)) = true := by
  decide

/-- § 47-32's $4,000 ceiling is above LG § 54.001(b)'s $2,000 cap for bathing,
and within the $4,000 cap for dumping. -/
theorem bathing_fine_above_state_cap :
    stateCap ReservoirAct.bathe.subject < reservoirFine.hi ∧
      reservoirFine.hi ≤ stateCap ReservoirAct.deposit.subject := by decide

/-- The Lake Houston exception reaches only bathing and recreation, never
depositing filth. -/
theorem lake_houston_exception_narrow (l a k : Bool) :
    reservoirOffense .deposit l a k = k := by cases k <;> rfl

/-- § 47-32, § 1-6(b): something falling in unknown to the person is no offense. -/
example : reservoirOffense .deposit false false false = false ∧
    reservoirOffense .deposit false false true = true := by decide

/-- A $25 fine under § 47-11 or § 47-32 is lawful on one reading and not the other. -/
example : sewerConnectFine.contains 25_00 = true ∧ sewerConnectFineWithFloor.contains 25_00 = false ∧
    reservoirFine.contains 25_00 = true ∧ reservoirFineWithFloor.contains 25_00 = false := by decide

/-- The two readings of § 47-7 differ only at the floor: a $25 fine is lawful
under one and not the other. -/
theorem tamper_floor_readings :
    tamperFineNoFloor.lo ≤ 25_00 ∧ 25_00 < tamperFineWithFloor.lo ∧
    tamperFineNoFloor.hi = tamperFineWithFloor.hi := by decide

/-- The § 47-7 emergency exception is for the resident or custodian only: a
neighbour who shuts the meter off in a freeze, without consent, offends. -/
example : tamperOffense false false true = true := by decide
example : tamperOffense false true true = false := by decide

/-- A pre-2002 fire line keeps unmetered service only while none of
§ 47-4(b)(1)–(3) has happened; any one ends it. -/
theorem unmetered_exception_ends (f : FireLine)
    (h : f.unauthorizedFlow ∨ f.illegalConnection ∨ f.refusedAccess) :
    mayStayUnmetered f = false := by
  rcases f with ⟨a, b, c, d⟩
  simp only [mayStayUnmetered] at *
  rcases h with h | h | h <;> simp [h]

/-- The cut-off date is exclusive: a line installed on October 2, 2002 is not
"prior to" it. -/
example : installedBefore (date 2002 10 1) = true ∧ installedBefore (date 2002 10 2) = false := by
  decide

/-- An owner at 100 feet with a septic tank, noticed 1 January 2027 and applying
and paying on `applied`, with the connection and the tank done on the days given. -/
private def sewerCase (applied connected septic : Option Day) (feet : Nat := 100) : SewerProperty :=
  ⟨true, feet, some (date 2027 1 1), applied, applied, connected, true, septic, 0, true⟩

/-- § 47-11 at its edges: 300 feet must connect, 301 need not; applying 60 days
after notice (2 March) is on time, 61 is not. -/
example :
    let c := date 2027 4 1
    sewerConnectOffense (sewerCase (date 2027 3 2) c c 300) c = false ∧
    sewerConnectOffense (sewerCase (date 2027 3 3) c c 300) c = true ∧
    sewerConnectOffense (sewerCase none none none 301) (date 2028 1 1) = false := by decide

/-- Six calendar months from 1 March run to 1 September, 184 days; leaving the
septic tank in use past then is an offense though the connection was on time. -/
example :
    let a := date 2027 3 1
    let t := date 2027 10 1
    sewerConnectOffense (sewerCase a (date 2027 9 1) (date 2027 9 1)) t = false ∧
    sewerConnectOffense (sewerCase a (date 2027 9 2) (date 2027 9 1)) t = true ∧
    sewerConnectOffense (sewerCase a (date 2027 6 9) none) t = true := by decide

/-- No offense while the 60 days, or the six months, are still running. -/
example : sewerConnectOffense (sewerCase none none none) (date 2027 1 31) = false ∧
    sewerConnectOffense (sewerCase (date 2027 1 11) none none) (date 2027 2 10) = false := by decide

/-- An owner who does everything on time never offends, whatever the distance. -/
theorem on_time_no_offense (p : SewerProperty) (today n a f c s : Day)
    (hn : p.noticeDay = some n) (ha : p.appliedDay = some a) (hf : p.feePaidDay = some f)
    (hc : p.connectedDay = some c) (hs : p.septicDoneDay = some s)
    (h1 : a ≤ n.plus 60) (h2 : f ≤ n.plus 60)
    (h3 : c ≤ connectDeadline a p.extraDays) (h4 : s ≤ connectDeadline a p.extraDays) :
    sewerConnectOffense p today = false := by
  have on : ∀ d deadline : Day, d ≤ deadline → stepMissed (some d) deadline today = false :=
    fun d deadline h => decide_eq_false (Nat.not_lt.mpr h)
  simp [sewerConnectOffense, hn, ha, hf, hc, hs, on _ _ h1, on _ _ h2, on _ _ h3, on _ _ h4]

/-- § 47-14(d)(1) points to § 47-42, and § 47-42 is in Chapter 47 only inside
the reserved range "47-40—47-42" (labelled 47-40); no section labelled 47-42
exists, and 47-40 is headed "Reserved". -/
theorem outside_service_cites_repealed :
    (TxLaw.Houston.Gen.c46.sections.any fun s => s.label == outsideServiceListSection) = false ∧
    (TxLaw.Houston.Gen.c46.sections.any fun s => s.label == "47-40" && s.heading == "Reserved") =
      true := by
  constructor <;> decide +kernel

#guard !(TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s =>
  s.label == outsideServiceListSection)

/-- A sewer application outside the city without an inspected plumbing system
cannot be approved; a water-only one can. -/
example : outsideApprovable ⟨true, true, true, true, false, true, true⟩ = false := by decide
example : outsideApprovable ⟨true, true, true, false, false, true, true⟩ = true := by decide

/-- § 47-18(d): 59 minutes' notice still costs the fee; 60 does not. -/
example : missedAppointmentFee false 59 = true ∧ missedAppointmentFee false 60 = false := by decide

/-- The 18 installments add up: 18 parts of 1/18 are the whole, for any total
divisible by 18. -/
theorem installments_add_up (t : Nat) (h : t % 18 = 0) : installments * (t / 18) = t := by
  simp only [installments]; omega

/-- An installment plan begun in an even month lasts 34 months, one begun in
an odd month 33. -/
theorem installments_span (m : Nat) :
    monthsToLast m = if m % 2 = 0 then 34 else 33 := by
  simp only [monthsToLast, nextEven]
  split <;> omega

/-- On the other reading, an even-month start runs 32 months. -/
theorem installments_span_same_month (m : Nat) :
    monthsToLastSame m = if m % 2 = 0 then 32 else 33 := by
  simp only [monthsToLastSame, nextEvenSame]
  split <;> omega

/-- § 47-18.1(e): what a later customer owes plus what earlier ones paid is
the full charge, as long as they paid no more than it. -/
example : subsequentOwes 900_00 [50_00, 50_00, 50_00] = 750_00 := by decide

/-- § 47-18.1(c): a $40 meter charge less the $50 reduction is zero, not a
credit (subtraction floors at zero). -/
example : acquiredMeterCharge 40_00 true false true = 0 := by decide

/-- No free exchange where the utility's certificate was revoked but the city did
not acquire it. -/
example : acquiredMeterCharge 200_00 false true false = 200_00 ∧
    acquiredMeterCharge 200_00 false true true = 0 := by decide

/-- The § 47-22 table is $500 an inch. -/
theorem transient_deposit_per_inch (n : Nat) (h1 : 1 ≤ n) (h3 : n ≤ 3) :
    transientDeposit n = some (500_00 * n) := by
  have : n = 1 ∨ n = 2 ∨ n = 3 := by omega
  rcases this with rfl | rfl | rfl <;> rfl

/-- A 4-inch transient meter has no deposit in the table. -/
example : transientDeposit 4 = none := rfl

/-- § 47-27: a 10-inch fire connection needs approval; an 8-inch one does not. -/
example : fireConnectionAllowed 8 false = true ∧ fireConnectionAllowed 10 false = false := by decide

/-- § 47-37(c) counts each system on its own: 1,500 gallons a month of other use
on one needs a meter whatever another uses, and permitted work excuses only the
water it took. -/
example : fireLineMustBeMetered 1_500 0 = true ∧ fireLineMustBeMetered 1_000 0 = false ∧
    fireLineMustBeMetered 50_000 0 = true ∧ fireLineMustBeMetered 50_000 49_000 = false := by decide

/-- § 47-21: an obstruction beyond the customer's control may be cleared at once. -/
example : cityMayClearMeter 1 false true = true ∧ cityMayClearMeter 1 false = false ∧
    cityMayClearMeter 31 false = true := by decide

/-- § 47-23: similar temporary service is excepted too. -/
example : streetSpigotServiceBarred true false true = false ∧
    streetSpigotServiceBarred true false = true := by decide

/-- § 47-16(b): the fifth day after notice is enough, the fourth is not. -/
example : mayDisconnectPrivateSewer 4 = false ∧ mayDisconnectPrivateSewer 5 = true := by decide

/-- §§ 47-18(b), 47-37(a)–(b), 47-38(a): each forbids something. -/
example : turnOnOffense false = true ∧ misuseOffense .differentUse false = true ∧
    misuseOffense .suppliesOthers false = false ∧ waterUseOffense true true false = true ∧
    waterUseOffense true true true = false ∧ customerMisuseOffense true true = true := by decide

/-- §§ 47-37(b)–(c): fighting a fire through an unmetered sprinkler line is no
offense; drawing other water from it is. -/
example : waterUseOffense false false true true true = false ∧
    waterUseOffense false false true true false = true := by decide

/-- § 47-38(b)(1): a prior violation four years ago bars suspension; five years
ago does not. -/
example : noticeSuspendable (some 4) false true true = false := by decide
example : noticeSuspendable (some 5) false true true = true := by decide

/-- § 47-37(a)(2): a meter that under-registers from wear alone is not prima
facie misuse. -/
example : primaFacieMisuse ⟨true, false, true, true, false, false, false⟩ = false := by decide

/-- § 47-37(a): a bypassed meter is no prima facie evidence against someone who is
neither customer nor owner. -/
example : primaFacieMisuse ⟨false, true, false, false, false, false, false⟩ = false ∧
    primaFacieMisuse ⟨true, true, false, false, false, false, false⟩ = true := by decide

/-- § 47-50(a): the distances rise with the hazard, from 50 to 500 feet. -/
theorem well_distances_bounded (k : NearWell) : 50 ≤ wellDistance k ∧ wellDistance k ≤ 500 := by
  cases k <;> decide

/-- The § 47-50(a)(1) defense does not swallow the rule: a cemetery 20 feet
from a well is still an offense, and a sewer 9 feet away has no defense. -/
example : wellheadOffense .sewerOrCemetery 20 false 200 true true true = true := by decide
example : wellheadOffense .sewerOrCemetery 9 true 200 true true true = true := by decide
example : wellheadOffense .sewerOrCemetery 10 true 150 true true true = false := by decide
/-- § 1-6(b): no offense without knowledge. -/
example : wellheadOffense .sewerOrCemetery 20 false 200 true true false = false := by decide

/-- The defense's 10-foot floor sits inside the 50-foot zone: a compliant sewer
may be built anywhere from 10 to 50 feet, never closer. -/
theorem sewer_defense_window (feet : Nat) (h : feet ≤ 50) :
    wellheadOffense .sewerOrCemetery feet true 150 true true true = !decide (10 ≤ feet) := by
  simp only [wellheadOffense, wellDistance, sewerDefense]
  by_cases h10 : 10 ≤ feet <;> simp [h, h10]

/-- § 47-36(b): after four days there is no offense yet; the fifth completes one,
and by the eighth day there are four. -/
example : drainOffenses 4 false = 0 ∧ drainOffenses 5 false = 1 ∧ drainOffenses 8 false = 4 := by
  decide

/-- A drain crossing a concrete walk under one inch of concrete does not conform. -/
example : drainConforms ⟨1, true, 10, false⟩ = false := by decide

/-- § 47-48 applies from five units: a four-unit building may be cut off
without the posted notice. -/
example : multifamilyMayTerminate 4 0 = true ∧ multifamilyMayTerminate 5 6 = false ∧
    multifamilyMayTerminate 5 7 = true := by decide

/-- § 47-48 does not delay a termination on another ground. -/
example : multifamilyMayTerminate 5 0 .other = true ∧ multifamilyMayTerminate 5 0 .noDeposit = false := by
  decide

/-- § 47-48(3): once a court prohibits the termination the notice may come down. -/
example : noticeRemovalOffense false false false false true = false ∧
    noticeRemovalOffense false false false false = true := by decide

/-- § 47-49, ten percent of the fee: a $26 fee leaves a refund of -$1.60, the
city keeping more than it took. -/
theorem refund_negative_fee_reading : refundFeeReading 26_00 false = some (-160) := by decide

/-- § 47-49, ten percent of $25: a $26 fee leaves -$1.50. -/
theorem refund_negative_base_reading : refundBaseReading 26_00 false = some (-150) := by decide

/-- Under the fee reading, the refund is negative for every fee from $25.01 to
$27.76, and non-negative from $27.77. -/
theorem refund_fee_reading_sign (fee : Nat) (h : 25_00 < fee) :
    (refundFeeReading fee false = some ((fee : Int) - 25_00 - (fee : Int) / 10)) ∧
    ((fee : Int) - 25_00 - (fee : Int) / 10 < 0 ↔ fee < 27_77) := by
  have hn : ¬ fee ≤ 25_00 := by omega
  refine ⟨by simp [refundFeeReading, hn], ?_⟩
  omega

/-- The readings agree only at a fee of $25.00–$25.09 (where 10% of the fee
rounds to $2.50) – i.e. never above $25.09. -/
theorem refund_readings_differ (fee : Nat) (h : 25_09 < fee) :
    refundFeeReading fee false ≠ refundBaseReading fee false := by
  have hn : ¬ fee ≤ 25_00 := by omega
  simp only [refundFeeReading, refundBaseReading, hn, Bool.false_or, decide_false]
  intro h
  injection h with h
  omega

/-- From $25.01 to $25.09 the two readings give the same refund. -/
theorem refund_readings_agree_low (fee : Nat) (h1 : 25_00 < fee) (h2 : fee ≤ 25_09) :
    refundFeeReading fee false = refundBaseReading fee false := by
  have hn : ¬ fee ≤ 25_00 := by omega
  have hd : (fee : Int) / 10 = 250 := by omega
  simp [refundFeeReading, refundBaseReading, hn, hd]

/-- $27.77 still gets nothing back on the fee reading; $27.78 gets a cent. -/
example : refundFeeReading 27_77 false = some 0 ∧ refundFeeReading 27_78 false = some 1 := by decide

/-- A $100 permit fee: $65 back on one reading, $72.50 on the other. -/
example : refundFeeReading 100_00 false = some 65_00 ∧ refundBaseReading 100_00 false = some 72_50 := by
  decide

/-- § 47-45(g): a payment agreement lets service resume despite a lien. -/
example : serviceAllowedUnderLien true true = true ∧ serviceAllowedUnderLien true false = false := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def tamperFloor : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 47-7, 47-9, 47-11, 47-32: does a section stating only a \
    ceiling (§ 47-7's 'fine not to exceed $500.00') displace § 47-9's $50.00 minimum?"
  assumed := "Both readings are modelled for each (`tamperFineNoFloor`, `tamperFineWithFloor`, \
    and the like for §§ 47-11 and 47-32)."

def septicExtension : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-11: when the utility official grants additional time to \
    complete the connection, does it also extend the septic tank removal due 'During the \
    same six-month time period'?"
  assumed := "Yes."

def drainCount : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-36(b): after five days' failure, how many offenses are there: \
    one for the five-day failure and one for each later day, or one for each day since notice?"
  assumed := "One for the completed five-day failure and one for each later day."

def refundThereof : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-49(3): is 'the first $25.00 and ten percent thereof' ten \
    percent of the fee or of the $25.00, and is a negative balance refunded as zero?"
  assumed := "Both readings are modelled (`refundFeeReading`, `refundBaseReading`), \
    without a floor; a negative balance means no refund."

def reservoirCap : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-32: is bathing in a city reservoir governed by a rule on \
    'the dumping of refuse' (LG § 54.001(b)(2), $4,000) or on public health and sanitation \
    ($2,000)?"
  assumed := "Public health and sanitation: the fine for bathing is capped at $2,000."

theorem tamperFloor_settled : Settled tamperFloor := sorry
theorem septicExtension_settled : Settled septicExtension := sorry
theorem drainCount_settled : Settled drainCount := sorry
theorem refundThereof_settled : Settled refundThereof := sorry
theorem reservoirCap_settled : Settled reservoirCap := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch47General
