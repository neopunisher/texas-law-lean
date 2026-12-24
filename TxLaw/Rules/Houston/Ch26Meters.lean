import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 26, Articles III and IV: parking meters and loading zones

Written from the printed code (Supplement No. 92): Article III, division 1
(parking meters, §§ 26-151 to 26-163), division 2 (temporary restriction of
metered parking, §§ 26-181 to 26-188), and Article IV (commercial vehicle
loading zones, §§ 26-221 to 26-231).

1. **Types** – a weekday and minute, money in cents.
2. **The text** – when meters run (§ 26-155), the § 26-157 offenses and the
   peace-officer defense, the § 26-160 fee bands, the § 26-182 permit fee and
   notice, the § 26-186 offenses, the Article IV permit classes and offenses.
3. **Statements and proofs.**

What the text leaves open or gets wrong, each stated as a theorem:

* **"Demand" parking can cost less than "economy" parking.** § 26-160 sets
  demand (short-term) parking at $0.31 to $1.89 per ten minutes and economy
  (long-term) parking at $0.31 to $1.89 per hour. At the bottom of the demand
  band an hour costs $1.86, below the top of the economy band, $1.89
  (`demand_can_undercut_economy`). The bands meet only in that range.
* **Suspension and refunds.** § 26-182(b): "No portion of the fee shall be
  refundable unless the parking official revokes the permit"; § 26-183(f): "If
  a permit is suspended or revoked, the parking official shall refund a
  percentage of the fees for any unutilized days". On a suspension one says no
  refund, the other says some (`suspension_refund_conflict`); and the
  "percentage" is never stated, so a refund of 0 percent satisfies the words
  (`zero_percent_is_a_percentage`).
* **What a Class A permit excuses.** § 26-229: "Except as allowed by a Class A
  permit, a permit issued under this article shall not excuse compliance with
  applicable laws". The better reading is "except to the extent a Class A
  permit allows", which with § 26-225(1) is only the meter fee in one or two
  metered spaces; a looser reading would let a Class A permit escape the
  "no parking" and "tow-away zone" clause as well. A minor ambiguity; both
  readings are modelled (`classA_literal_reading`).
* **Several tickets, one day.** § 26-157(e) allows "more than one ticket ...
  for a continued violation" and makes it "also ... unlawful to continue such
  violation"; § 26-10(c) makes each day of a continuing violation a separate
  offense. Whether a second ticket on the same day is a second offense is not
  said. **A choice:** offenses are counted by the § 26-10(c) day count, so two
  tickets on one day are one offense (`two_tickets_one_offense`); a reading
  that counts every ticket is also open.
* **The peace-officer defense** (§ 26-157(g)) is written out with its
  four-hour limit and its "continuously engaged" escape.

Not modelled: the traffic engineering studies and findings behind meter zones
(§§ 26-151, 26-153), the meter's display duties (§ 26-154), prima facie proof
(§ 26-158), the hearing (§ 26-184), revenue disposition (§§ 26-163, 26-231)
beyond its order of payment. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch26Meters

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state authority for enforcing municipal ordinances, and the
Transportation Code meter exemptions that Article III's fees yield to
(§§ 26-83, 26-88(b)). -/
def cites : List (Code × String) := [(.LG, "54.001"), (.TN, "681.006"), (.TN, "681.008")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["26-155", "26-156", "26-157", "26-159", "26-160", "26-162", "26-163", "26-182",
   "26-183", "26-186", "26-222", "26-223", "26-224", "26-225", "26-227", "26-228",
   "26-229", "26-230", "26-231"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-! ## 2. The text -/

/-! ### § 26-155: when meters run -/

/-- § 26-155: "Parking meters ... shall regulate the parking of vehicles
between the hours of 7:00 a.m. and 6:00 p.m. on Mondays through Saturdays
except legal holidays unless otherwise specified on the meter or applicable
signage." `postedHours` is the window of hours the meter or sign states, if it
states one; `postedDay`, whether the days it states take in this day, if it
states days. **A choice:** a sign "otherwise specifie[s]" only what it states, so
posted hours leave the Monday-to-Saturday and holiday rule in place, and posted
days leave the 7-to-6 hours (`postedSchedule`). **A choice:** "between" includes
both ends. -/
def meterRuns (d : Weekday) (holiday : Bool) (postedHours : Option (Nat × Nat)) (m : Nat)
    (postedDay : Option Bool := none) : Bool :=
  postedDay.getD (d != .sunday && !holiday) &&
    match postedHours with
    -- unlike `Common.inWindow`, posted hours never wrap past midnight
    | some (a, b) => decide (a ≤ m ∧ m ≤ b)
    | none => inWindow (hm 7 0) (hm 18 0) m

/-! ### § 26-157: payment and overtime -/

/-- What happened at a metered space. Minutes parked, minutes paid, the zone's
maximum, and whether more was paid to stay past the maximum. -/
structure MeterFacts where
  parked : Nat
  paid : Nat
  maxTime : Nat
  fed : Bool
  deriving DecidableEq, Repr

/-- Why a vehicle may owe no meter fee. -/
inductive MeterExemption where
  | notExempt
  /-- § 26-88(b) (Transportation Code § 681.006(b)): a vehicle transporting a
  person with a disability, with the plates or placard -/
  | disability
  /-- Transportation Code § 681.008(b), § 26-83(a): a veteran or military award
  recipient's plates -/
  | veteran
  /-- § 26-225(1): a Class A loading-zone permit, in one or two metered spaces
  when zones are unavailable or occupied -/
  | classA
  deriving DecidableEq, Repr

/-- Is the fee excused for a stay of `parked` minutes? The Class A waiver goes
with a stay "not to exceed two consecutive hours". -/
def feeExempt (e : MeterExemption) (parked : Nat) : Bool :=
  match e with
  | .notExempt => false
  | .disability | .veteran => true
  | .classA => decide (parked ≤ 2 * 60)

/-- § 26-157(a)–(d), during the hours the meter runs ((f): "this section shall
not be applicable during those days or times"):
(a) "unlawful to park beyond the maximum legal parking limit";
(b) "to park ... without paying the applicable parking fee";
(c) "to allow the vehicle to remain parked ... beyond the time paid";
(d) to "feed the meter" "for the purpose of parking beyond the maximum".
An exempt vehicle is excused the two payment offenses (b) and (c) only: "the
vehicle may not remain in the metered zone beyond the maximum legal parking
limit" (§ 26-88(b)). -/
def violation26_157 (running : Bool) (f : MeterFacts) (e : MeterExemption := .notExempt) : Bool :=
  running &&
    (decide (f.maxTime < f.parked) ||
     (!feeExempt e f.parked && (decide (f.paid = 0 ∧ 0 < f.parked) || decide (f.paid < f.parked))) ||
     f.fed)

/-- § 26-157(g)(3): the peace-officer defense. The officer "presents to the
municipal court two affidavits": the department
head's ([1] employed as a peace officer, [2] government vehicle, [3] on
official duty and not at the customary office), and the officer's, that the
vehicle "was not parked at an expired parking meter for more than a total of
four hours" or that he "was continuously engaged in ... duties ... the entire
time". Minutes at the expired meter. -/
def officerDefense (deptHeadAffidavit officerAffidavit onDutyAway continuous : Bool)
    (expiredMinutes : Nat) : Bool :=
  deptHeadAffidavit && officerAffidavit && onDutyAway &&
    (decide (expiredMinutes ≤ 4 * 60) || continuous)

/-- § 26-10(c) with § 26-157(e): each day of a continuing violation is one
offense; tickets are issued on days `ds` (days since it began). **A choice:**
§ 26-157(e) does not say whether a second ticket on the same day is a second
offense; this counts days, not tickets. -/
def offensesByDay (ds : List Nat) : Nat := (ds.eraseDups).length

/-- § 26-156: how the meter is mounted, and what that asks of the vehicle. -/
inductive MeterPole where
  /-- "one parking meter ... on the meter pole": is the front of the vehicle
  "located opposite the parking meter"? -/
  | one (frontOpposite : Bool)
  /-- "two meters": is "either the front or rear" opposite, "as applicable"? -/
  | two (applicableEndOpposite : Bool)
  /-- "a meter ... that controls two or more parking spaces": parked "in
  accordance with the signage or other control system"? -/
  | multiSpace (asSigned : Bool)
  deriving DecidableEq, Repr

/-- § 26-156: "all vehicles shall be parked parallel to the curb, unless
otherwise indicated ... For parallel parking, no part of the curb side of the
vehicle shall be parked at a distance greater than 18 inches from the curb", and
the vehicle's end is to be opposite a meter on a pole. -/
def parkedProperly26_156 (parallel otherwiseIndicated : Bool) (inchesFromCurb : Nat)
    (pole : MeterPole) : Bool :=
  let atCurb := parallel && decide (inchesFromCurb ≤ 18)
  match pole with
  | .one ok | .two ok => otherwiseIndicated || (atCurb && ok)
  | .multiSpace asSigned => asSigned && (otherwiseIndicated || atCurb)

/-- § 26-159: the meter division "shall not relieve any person from the duty to
observe other and more restrictive provisions". Lawful only if both are met. -/
def lawfulAtMeter (meterOk otherRulesOk : Bool) : Bool := meterOk && otherRulesOk

/-! ### § 26-160: meter fees -/

/-- § 26-160(1) demand parking: "between a minimum of $0.31 for each ten
minutes and a maximum of $1.89 for each ten minutes". Cents per ten minutes. -/
def demandOk (centsPer10 : Cents) : Bool := decide (31 ≤ centsPer10 ∧ centsPer10 ≤ 189)

/-- § 26-160(2) economy parking: "between a minimum of $0.31 for each hour and
a maximum of $1.89 for each hour". Cents per hour. -/
def economyOk (centsPerHour : Cents) : Bool := decide (31 ≤ centsPerHour ∧ centsPerHour ≤ 189)

/-- An hour of demand parking at a rate per ten minutes. -/
def demandHour (centsPer10 : Cents) : Cents := 6 * centsPer10

/-! ### Division 2: temporary restriction of metered parking -/

/-- § 26-182(a): application "no later than five business days before the first
day of the proposed access restriction". Business days before. -/
def applicationTimely (businessDaysBefore : Nat) : Bool := 5 ≤ businessDaysBefore

/-- § 26-182(b)–(c): the fee is the schedule fee "for each metered space per day"
plus "the city's lost revenues ... equal to the total cost of parking at the
affected metered space or spaces for the duration of the permit"; the permit
fee is waived for the city, its public works contractors, the Memorial Park
Conservancy and the Buffalo Bayou Partnership. **A choice:** the waiver reaches
the permit fee only, as (c) says ("waive the permit fee"), not the lost revenue. -/
def restrictionCost (feePerSpaceDay spaces days lostPerSpaceDay : Cents) (waived : Bool) : Cents :=
  (if waived then 0 else feePerSpaceDay * spaces * days) + lostPerSpaceDay * spaces * days

/-- § 26-183(a): the official issues the permit unless "(1) The application is
incomplete or materially untruthful; (2) There exist any unresolved parking
citations ...; or (3) The proposed access restriction ... would substantially
inconvenience the public in its use of the streets and that the inconvenience
would outweigh any public benefits" (both judgments, Bool inputs). -/
def restrictionIssued (complete unresolved inconvenience outweighsBenefits paid : Bool) : Bool :=
  paid && complete && !unresolved && !(inconvenience && outweighsBenefits)

/-- What happens to the fee when a permit ends early. -/
inductive Ending where
  | suspended | revoked
  deriving DecidableEq, Repr

/-- § 26-182(b): "No portion of the fee shall be refundable unless the parking
official revokes the permit". -/
def refundAllowed26_182 : Ending → Bool
  | .revoked => true
  | .suspended => false

/-- § 26-183(f): "If a permit is suspended or revoked, the parking official
shall refund a percentage of the fees for any unutilized days". -/
def refundRequired26_183 : Ending → Bool
  | _ => true

/-- § 26-183(f)'s refund at a percentage `pct` the text does not fix. -/
def refund (pct : Nat) (unusedFees : Cents) : Cents := pct * unusedFees / 100

/-- § 26-186: "(a) ... cause, suffer, or permit an access restriction without a
permit ...; (b) ... in violation of any term of a permit; (c) ... a person who
is not a ParkHouston employee to remove or tamper with any official marking".
§ 26-162: parking in a restricted metered space unless a permittee displays
the permit. -/
def offense26_186 (restricts hasPermit violatesTerms tampersAsOutsider : Bool) : Bool :=
  (restricts && !hasPermit) || (restricts && hasPermit && violatesTerms) || tampersAsOutsider

def offense26_162 (parksInRestricted permitteeDisplaying : Bool) : Bool :=
  parksInRestricted && !permitteeDisplaying

/-! ### Article IV: commercial vehicle loading zones -/

inductive PermitClass where
  | A | B | C | D
  deriving DecidableEq, Repr

/-- § 26-224(b): "The parking official shall issue a permit, unless ... (1) The
application is incomplete or materially untruthful; or (2) There exist any
unresolved parking citations ... for any vehicle owned by the applicant or any
agent of the applicant." -/
def loadingPermitIssued (complete unresolved : Bool) : Bool := complete && !unresolved

/-- § 26-227: "Any failure to display a permit shall create the presumption that
no permit for the commercial vehicle exists", unless the official accepts a
license plate number on file. -/
def presumedNoPermit (displayed plateOnFile : Bool) : Bool := !displayed && !plateOnFile

/-- § 26-225: the longest stay "at one time", in minutes: Class A "two
consecutive hours"; Class B "one hour"; Class C "30 minutes"; Class D "one hour". -/
def maxStay : PermitClass → Nat
  | .A => 120 | .B => 60 | .C => 30 | .D => 60

/-- § 26-225: the first day a permit issued on `issued` is no longer good. A–C
"one year from the date of issuance", a calendar year (§ 1-2); D "a period not
to exceed 21 consecutive days", taken at its longest. **A choice:** the year ends
the day before the anniversary (28 February for a 29 February permit, as
`plusYears` counts). -/
def expiry (c : PermitClass) (issued : Day) : Day :=
  match c with
  | .A | .B | .C => plusYears issued 1
  | .D => issued.plus 21

/-- § 26-230(a): a replacement permit "shall be valid only for the remainder of
the original term". Is a replacement good on `day`, the term running from the
original permit's issue (not from the replacement's)? -/
def replacementValid (c : PermitClass) (issued day : Day) : Bool :=
  decide (issued ≤ day ∧ day < expiry c issued)

/-- § 26-225(4): "Only one Class D permit per commercial vehicle may be issued
within a 12-month period." § 1-2: "month" means a calendar month. Issuance days
of earlier Class D permits for this vehicle; may another issue on `today`? -/
def classDIssuable (earlier : List Day) (today : Day) : Bool :=
  earlier.all fun e => plusMonths e 12 ≤ today

/-- § 26-225(1): a Class A vehicle "may be parked ... where such zones are
unavailable or occupied, parked utilizing one or two metered automobile parking
spaces without payment of the usual meter fee". -/
def classAMeterSpaces : Nat := 2

/-- How a commercial vehicle is in the zone. -/
inductive Basis where
  | permit (c : PermitClass)
  /-- the meter route: the posted maximum and the minutes paid for -/
  | meter (maxMinutes paidMinutes : Nat)
  | none
  deriving DecidableEq, Repr

/-- § 26-222, during posted hours: unlawful to "(1) Park any vehicle other than a
commercial vehicle ...; (2) Utilize a ... zone for any purpose other than the
expeditious loading or unloading ... from a commercial vehicle; (3) Park any
commercial vehicle ... without either ... a current and valid ... permit ... or
... Paying the meter fee ...; or (4) Park ... in excess of that allowed for the
class of permit held or ... the maximum time allowed by the meter." The two ways
in are § 26-223's ("pursuant to a permit ... or by payment of the meter fee as
provided in section 26-228") and § 26-228's conditions on the meter route
("expeditiously loaded or unloaded", meters "not allowed to expire", not "in
excess of the maximum time allowed as posted on the meter"). -/
def offense26_222 (postedHours commercial loading : Bool) (b : Basis) (minutes : Nat) : Bool :=
  postedHours &&
    (!commercial || !loading ||
      match b with
      | .none => true
      | .permit c => decide (maxStay c < minutes)
      | .meter mx paid => decide (mx < minutes) || decide (paid < minutes))

/-- § 26-229, read with § 26-225(1): a Class A permit excuses only the meter fee
in one or two metered spaces; "no parking" and "tow-away zone" restrictions
still apply to every class. -/
def excusesNoParkingNarrow (_ : PermitClass) : Bool := false

/-- § 26-229 read literally: "Except as allowed by a Class A permit, a permit
... shall not excuse compliance with applicable laws" — a Class A permit is
outside the rule that permits excuse nothing. -/
def excusesNoParkingLiteral : PermitClass → Bool
  | .A => true
  | _ => false

/-- What is left for the ParkHouston special revenue fund after the costs that come
first. For loading zones (§ 26-231) those are "all signage and administration
costs under this article". For meters and division 2 permits (§ 26-163) they are
"all costs associated with debt service and operation and maintenance of parking
meters placed in service on or after April 1, 2006", "Except as provided by
sections 32-302(6) and 32-312(7)" (not modelled). -/
def toFund (revenue costs : Cents) : Cents := revenue - costs

/-! ## 3. Statements and proofs -/

/-- Meters run 7 a.m. to 6 p.m. Monday to Saturday; not on Sunday or a
holiday; posted hours replace the hours, posted days the days. -/
example : meterRuns .monday false none (hm 7 0) = true ∧ meterRuns .monday false none (hm 18 1) = false ∧
    meterRuns .sunday false none (hm 12 0) = false ∧ meterRuns .saturday true none (hm 12 0) = false ∧
    meterRuns .monday false (some (hm 10 0, hm 22 0)) (hm 20 0) = true ∧
    meterRuns .sunday false (some (hm 10 0, hm 22 0)) (hm 20 0) = false ∧
    meterRuns .sunday false (some (hm 10 0, hm 22 0)) (hm 20 0) (some true) = true := by decide

/-- Outside the meter's hours no § 26-157 violation is possible. -/
theorem no_violation_after_hours (f : MeterFacts) (e : MeterExemption) :
    violation26_157 false f e = false := by
  simp [violation26_157]

/-- A disability-plate vehicle parked an hour without paying in a two-hour zone
commits no violation; past the two hours it does. -/
example : violation26_157 true ⟨60, 0, 120, false⟩ .disability = false ∧
    violation26_157 true ⟨130, 0, 120, false⟩ .disability = true ∧
    violation26_157 true ⟨60, 0, 120, false⟩ = true := by decide

/-- Paid for an hour, staying 70 minutes in a two-hour zone: a violation of
§ 26-157(c); paid for two hours and staying 90 minutes: none. -/
example : violation26_157 true ⟨70, 60, 120, false⟩ = true := by decide
example : violation26_157 true ⟨90, 120, 120, false⟩ = false := by decide
/-- Paying again to stay past the maximum is itself a violation (§ 26-157(d)). -/
example : violation26_157 true ⟨100, 240, 120, true⟩ = true := by decide

/-- The peace-officer defense: four hours expired is covered, four hours and a
minute is not unless the officer was continuously on duty. -/
example : officerDefense true true true false 240 = true ∧ officerDefense true true true false 241 = false ∧
    officerDefense true true true true 600 = true ∧ officerDefense false true true true 10 = false ∧
    officerDefense true false true false 100 = false := by decide

/-- Two tickets on the same day of a continuing violation and one on the next
day are three tickets but two offenses by the § 26-10(c) day count. -/
theorem two_tickets_one_offense : offensesByDay [0, 0, 1] = 2 := by decide

/-- The demand band's lowest rate, by the hour, is under the economy band's
highest. -/
theorem demand_can_undercut_economy :
    demandOk 31 = true ∧ economyOk 189 = true ∧ demandHour 31 < 189 := by decide

/-- Demand parking is never cheaper per hour than $1.86 and economy never
dearer than $1.89, so a demand hour undercuts an economy hour only when demand
is at its floor (31 cents per ten minutes) and economy is set at $1.87 to
$1.89. -/
theorem undercut_only_in_overlap (d e : Cents) (hd : demandOk d = true) (he : economyOk e = true)
    (h : demandHour d < e) : d = 31 ∧ 186 < e := by
  unfold demandOk economyOk at *
  unfold demandHour at *
  simp only [decide_eq_true_eq] at hd he
  simp only [Cents] at *
  constructor <;> omega

/-- The top of the demand band is $11.34 an hour, six times the economy top. -/
example : demandHour 189 = 1134 := by decide

/-- Four spaces for three days at a $10 per-space-day fee and $12 lost revenue:
$264; waived for the city, $144. -/
example : restrictionCost 1000 4 3 1200 false = 26400 ∧ restrictionCost 1000 4 3 1200 true = 14400 := by
  decide

/-- An application four business days ahead is late. -/
example : applicationTimely 4 = false ∧ applicationTimely 5 = true := by decide

/-- One unresolved citation blocks the permit. -/
example : restrictionIssued true true false false true = false := by decide
/-- Substantial inconvenience blocks it only if it outweighs the public benefits. -/
example : restrictionIssued true false true false true = true ∧
    restrictionIssued true false true true true = false := by decide

/-- On suspension § 26-182(b) allows no refund and § 26-183(f) requires one. -/
theorem suspension_refund_conflict :
    refundAllowed26_182 .suspended = false ∧ refundRequired26_183 .suspended = true := by decide

/-- On revocation the two agree. -/
example : refundAllowed26_182 .revoked = refundRequired26_183 .revoked := by decide

/-- The "percentage" is unstated: 0 percent refunds nothing. -/
theorem zero_percent_is_a_percentage (fees : Cents) : refund 0 fees = 0 := by simp [refund]

/-- Each class's longest stay; Class A is the longest, Class C the shortest. -/
theorem class_order (c : PermitClass) : maxStay .C ≤ maxStay c ∧ maxStay c ≤ maxStay .A := by
  cases c <;> decide

/-- A Class D permit 365 days after another is refused when the twelve months
take in 29 February 2028; a day later it is not. -/
example : classDIssuable [date 2027 3 1] (date 2028 2 29) = false ∧
    classDIssuable [date 2027 3 1] (date 2028 3 1) = true := by decide

/-- Two Class D permits for one vehicle are at least 365 days apart and the
first has run out, so a vehicle never holds two. -/
theorem classD_once_a_year (e t : Day) (h : classDIssuable [e] t = true) :
    e.plus 365 ≤ t ∧ expiry .D e < e.plus 365 := by
  have h12 : plusMonths e 12 ≤ t := by simpa [classDIssuable] using h
  have hb := (plusMonths_bounds e).2.2.2.1.1
  refine ⟨?_, ?_⟩
  · simp only [LawCore.Day.le_def] at *; omega
  · simp only [expiry, LawCore.Day.lt_def, LawCore.Day.plus]; omega

/-- A Class C vehicle loading for 31 minutes commits § 26-222(4); a Class A
vehicle for 2 hours does not; a car (not commercial) is always in breach. -/
example : offense26_222 true true true (.permit .C) 31 = true := by decide
example : offense26_222 true true true (.permit .A) 120 = false := by decide
example : offense26_222 true false true (.permit .A) 1 = true := by decide
/-- On the meter route the meter may not be allowed to expire (§ 26-228(2)). -/
example : offense26_222 true true true (.meter 60 10) 20 = true ∧
    offense26_222 true true true (.meter 60 30) 20 = false := by decide
/-- Outside posted hours Article IV does not apply. -/
example : offense26_222 false false false .none 600 = false := by decide

/-- The two readings of § 26-229 differ only for Class A. -/
theorem classA_literal_reading (c : PermitClass) :
    excusesNoParkingNarrow c ≠ excusesNoParkingLiteral c ↔ c = .A := by
  cases c <;> decide

/-- A replacement for a Class B permit issued 1 March 2027 is good 365 days on,
over 29 February 2028, and not on the anniversary. -/
example : replacementValid .B (date 2027 3 1) (date 2028 2 29) = true ∧
    replacementValid .B (date 2027 3 1) (date 2028 3 1) = false ∧
    replacementValid .D (date 2027 3 1) (date 2027 3 21) = true ∧
    replacementValid .D (date 2027 3 1) (date 2027 3 22) = false := by decide

/-- A plate on file defeats the § 26-227 presumption. -/
example : presumedNoPermit false true = false ∧ presumedNoPermit false false = true := by decide

/-- 18 inches from the curb, parallel: proper; 20 inches: not. -/
example : parkedProperly26_156 true false 18 (.one true) = true ∧
    parkedProperly26_156 true false 20 (.one true) = false := by decide
/-- At a single-meter pole the front of the car must be opposite the meter. -/
example : parkedProperly26_156 true false 10 (.one false) = false := by decide

/-- Tampering with a meter bag is an offense whatever the permit. -/
example : offense26_186 false false false true = true := by decide
example : offense26_162 true true = false ∧ offense26_162 true false = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def classAExcuses : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-229: does 'Except as allowed by a Class A permit' let a \
    Class A permit excuse compliance with 'no parking' and 'tow-away zone' restrictions, or \
    only the meter fee that § 26-225(1) waives?"
  assumed := "Both readings modelled (`excusesNoParkingNarrow`, `excusesNoParkingLiteral`); \
    the narrow one fits § 26-225(1)."

def suspensionRefund : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 26-182(b), 26-183(f): is any part of an access-restriction \
    permit fee refunded when the permit is suspended, and what percentage?"
  assumed := "Not settled; the conflict is stated (`suspension_refund_conflict`)."

def postedSchedule : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-155: does a meter or sign that states only hours (or only \
    days) replace the whole default schedule, or only the part it states?"
  assumed := "Only the part it states: posted hours leave Mondays through Saturdays except \
    legal holidays, and posted days leave 7:00 a.m. to 6:00 p.m. (`meterRuns`)."

def permitYear : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-225: is a permit 'valid for a period of one year from the date \
    of issuance' still good on the anniversary, and when does one issued on 29 February end?"
  assumed := "Not on the anniversary; 28 February is the first day a 29 February permit is \
    no longer good (`expiry`)."

theorem permitYear_settled : Settled permitYear := sorry
theorem postedSchedule_settled : Settled postedSchedule := sorry
theorem classAExcuses_settled : Settled classAExcuses := sorry
theorem suspensionRefund_settled : Settled suspensionRefund := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch26Meters
