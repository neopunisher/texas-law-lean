import TxLaw.Rules.Core

/-!
# Transportation Code § 521.457: driving while license invalid

Written from the official text as downloaded (current through the 89th
Legislature, 2025). Modelled:
* the offense, (a)(1)–(4) and (b);
* the notice rules, (c) and the first sentence of (d);
* occupational licenses, as far as they answer this offense: the affirmative
  defense of § 521.249(a-1), driving on a copy of the court's order (§ 521.249(a))
  and driving on the occupational license itself (§§ 521.248, 521.249(b)), for as
  long as the order remains valid (§ 521.248(c)), with Gov't Code § 311.014(b) for
  the two day counts;
* the grade, (e), (f), (f-1) and (f-2), with the punishments of Penal Code
  §§ 12.21–12.23 from `TxLaw.Rules.Core`;
* (g), which deems some probated convictions final;
* the 2023 carve-out, (h) and (i): no suspension under § 521.292(a)(1) and no
  90-day extension under § 521.343(c) for an old offense convicted late. Whether
  each sanction's own trigger is met is taken as an input; (h) only withholds.

Read for their meaning: § 521.292(a) and § 521.343(c) (the two sanctions (h)
withholds, each "Except as provided by Section 521.457(h)"), § 521.313(a)
(the $100 reinstatement fee of (h)(3)), § 521.341 (named in (c) and (d)),
§§ 601.191 and 601.051 (driving without financial responsibility, used by (f)(2)
and (f-2)), § 601.371 (the old offense of (f)(1)), § 522.003 (commercial
driver's license, commercial motor vehicle, hazardous materials), and Penal Code
§§ 1.03, 2.04, 2.05.

What the text leaves open is stated, not settled quietly:
* facts that meet (f-2) always meet (f)(2), so the text calls one offense both
  Class B and Class A (`text_gives_two_grades`); the file takes (f-2), the
  specific provision;
* the exclusion "other than an offense under Section 521.341" in (d) can be read
  two ways, which differ for a notice of revocation (`d_readings_differ`);
* (g) can date "after August 31, 1987" by the driving or by the conviction
  (`g_readings_differ`);
* (d) lists no notice of a *denial of renewal*; reading a denial as not a
  "prohibition order" (`orderFor`, a choice), a charge under (a)(4) alone has no
  notice defense (`only_a4_lacks_notice_defense`);
* (i)(1) is read as taking a commercial driver's license out of (h), not every
  license of a person who holds one (`i`, a choice);
* § 521.249(a-1) states no condition that the driving keep to the order's
  restrictions or follow the application (`a249a1`, a choice);
* § 521.457 makes no express exception for an occupational license; driving
  within its order is read as no offense (`restricted`, a choice).

Not modelled: what "operates", "highway" and "motor vehicle" mean; the second
sentence of (d) (actual notice "is presumed" if sent in accordance with law) —
the file takes actual notice as the fact found after any presumption, and how
Penal Code § 2.05 bears on a presumption against an affirmative defense is not
decided here; who proves the defense (Penal Code § 2.04); (j) (where the fee
goes); the length of the suspensions themselves (§ 521.343(a)–(b)); court costs;
which prior convictions count for (f)(1) — whether a probated or otherwise
non-final prior counts, and how (g) bears on that: `priorDWLI` is the number of
priors the court counts, and (g) is modelled on its own; whether a conviction
under this section meets § 521.292(a)(1) or § 521.343(c) (e.g. under (b) or
(a)(3)) — those are inputs to `Late`; who may get an occupational license and on
what petition (§§ 521.242–521.246); what a given order's restrictions are (a
yes/no fact); the offense of violating them or not carrying the order
(§§ 521.250, 521.253).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.DrivingWhileLicenseInvalid

/-! ## 1. Types -/

/-- What (a) and (b) ask about the driver and the license. -/
structure Conduct where
  /-- "operates a motor vehicle on a highway" — (a), (b) -/
  operatedOnHighway : Bool := false
  /-- The license "has been canceled under this chapter". (a)(1) -/
  canceled : Bool := false
  /-- A license "subsequently issued under this chapter" after the cancellation. (a)(1) -/
  newLicenseAfterCancellation : Bool := false
  /-- "during a period that the person's driver's license or privilege is
  suspended or revoked under any law of this state". (a)(2) -/
  suspendedOrRevoked : Bool := false
  /-- The license is expired. (a)(3) -/
  expired : Bool := false
  /-- It "expired during a period of suspension". (a)(3) -/
  expiredDuringSuspension : Bool := false
  /-- "renewal of the person's driver's license has been denied under any law of this state". (a)(4) -/
  renewalDenied : Bool := false
  /-- A driver's license "subsequently issued under this chapter" after the denial. (a)(4) -/
  newLicenseAfterDenial : Bool := false
  /-- "the subject of an order ... that prohibits the person from obtaining a driver's license". (b) -/
  prohibitionOrder : Bool := false
  deriving DecidableEq, Repr

/-- The kinds of order a notice can be about. The first four are those (d) lists. -/
inductive Order where
  | cancellation | suspension | revocation | prohibition | renewalDenial
  deriving DecidableEq, Repr

/-- The subdivision a charge is brought under. -/
inductive Ground where
  | a1 | a2 | a3 | a4 | b
  deriving DecidableEq, Repr

/-- What (c) and (d) ask about the notice. -/
structure Notice where
  /-- The order the defendant says he had no notice of. -/
  order : Order
  /-- The order was imposed "as a result of a conviction for an offense under
  Section 521.341", read as an offense listed there (§ 521.341 itself defines
  no offense; it lists offenses whose final conviction suspends a license). (c) -/
  from521341 : Bool := false
  /-- The person received actual notice of the order. (c), (d) -/
  actualNotice : Bool := false
  deriving DecidableEq, Repr

/-- What (f), (f-1) and (f-2) ask about, "shown on the trial of the offense". -/
structure Shown where
  /-- Prior convictions "of an offense under this section". (f)(1) -/
  priorDWLI : Nat := 0
  /-- A prior conviction under § 601.371(a) "as that law existed before September 1, 2003". (f)(1) -/
  prior601371 : Bool := false
  /-- Operating "in violation of Section 601.191": without financial
  responsibility established under § 601.051. (f)(2), (f-2) -/
  uninsured : Bool := false
  /-- The license "has previously been suspended as the result of an offense
  involving the operation of a motor vehicle while intoxicated". (f-1) -/
  priorDWISuspension : Bool := false
  /-- The person "caused or was at fault in a motor vehicle collision that
  resulted in serious bodily injury to or the death of another person". (f-2) -/
  seriousCollision : Bool := false
  deriving DecidableEq, Repr

/-- `s ≤ t`: everything shown in `s` is also shown in `t`. -/
def Shown.le (s t : Shown) : Prop :=
  s.priorDWLI ≤ t.priorDWLI ∧ (s.prior601371 → t.prior601371) ∧ (s.uninsured → t.uninsured)
    ∧ (s.priorDWISuspension → t.priorDWISuspension) ∧ (s.seriousCollision → t.seriousCollision)

/-- What (h) and (i) ask about a conviction under this section. -/
structure Late where
  /-- When the offense was committed. (h)(1) -/
  offenseDate : Day
  /-- When the person was convicted. (h)(2) -/
  convictionDate : Day
  /-- § 521.292(a)(1)'s own trigger: the department determines the person "has
  operated a motor vehicle on a highway while the person's license was suspended,
  canceled, disqualified, or revoked, or without a license after an application
  for a license was denied". -/
  meets521292a1 : Bool := false
  /-- § 521.343(c)'s own trigger: the person "is convicted of operating a motor
  vehicle while the license ... is cancelled, disqualified, suspended, revoked,
  or denied", and there is a suspension period under the subchapter to extend
  ("the period is extended"). -/
  meets521343c : Bool := false
  /-- The person paid the § 521.313(a) fee ($100) "or any other fee required
  for the reinstatement" in the manner the department prescribes. (h)(3) -/
  paidFee : Bool := false
  /-- The license the department would suspend, or whose suspension it would
  extend, is "a commercial driver's license issued under Chapter 522". (i)(1) -/
  cdl : Bool := false
  /-- The person "was transporting hazardous materials ... at the time of the
  offense" (§ 522.003(19)). (i)(2) -/
  transportingHazmat : Bool := false
  /-- The person was "operating a commercial motor vehicle at the time of the
  offense" (§ 522.003(5)). (i)(2) -/
  operatingCMV : Bool := false
  deriving DecidableEq, Repr

/-- A prior conviction, for (g). -/
structure Conviction where
  /-- The offense "involves operation of a motor vehicle". -/
  motorVehicle : Bool
  /-- When the vehicle was operated. -/
  operatedOn : Day
  /-- When the person was convicted. -/
  convictedOn : Day
  deriving DecidableEq, Repr

/-- What §§ 521.248–521.249 ask about a court order granting an occupational
driver's license, and the driving charged. -/
structure Occupational where
  /-- "The issuance of the court order". § 521.249(a-1) -/
  issued : Day
  /-- "The date on which the order takes effect". § 521.249(a) -/
  effective : Day := issued
  /-- When the person had both "applied for and complied with the department's
  requirements for the issuance of an occupational driver's license", if ever. (a-1) -/
  complied : Option Day := none
  /-- The department had issued the occupational license when the person drove.
  (a-1), (b) -/
  licenseIssued : Bool := false
  /-- When the person drove. -/
  drove : Day
  /-- The driving kept to the restrictions of the order: hours, reasons, routes, no
  commercial motor vehicle, ignition interlock. § 521.248(a), (b), (d) -/
  withinRestrictions : Bool := true
  /-- The court had revoked the license or order. §§ 521.252, 521.253(c) -/
  revokedByCourt : Bool := false
  /-- The last day of "the period of suspension, revocation, or cancellation of the
  person's regular driver's license", if it has one. § 521.248(c) -/
  periodEnds : Option Day := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (a)(1): after cancellation "if the person does not have a license that was
subsequently issued under this chapter" -/
def a1 (c : Conduct) : Bool := c.operatedOnHighway && c.canceled && !c.newLicenseAfterCancellation

/-- (a)(2): "during a period that the person's driver's license or privilege is
suspended or revoked" -/
def a2 (c : Conduct) : Bool := c.operatedOnHighway && c.suspendedOrRevoked

/-- (a)(3): "while the person's driver's license is expired if the license
expired during a period of suspension" -/
def a3 (c : Conduct) : Bool := c.operatedOnHighway && c.expired && c.expiredDuringSuspension

/-- (a)(4): "after renewal ... has been denied", with no license since -/
def a4 (c : Conduct) : Bool := c.operatedOnHighway && c.renewalDenied && !c.newLicenseAfterDenial

/-- (b): subject to an order prohibiting a license, "and the person operates a
motor vehicle on a highway" -/
def b (c : Conduct) : Bool := c.operatedOnHighway && c.prohibitionOrder

/-- An offense under this section: (a) or (b). -/
def offense (c : Conduct) : Bool := a1 c || a2 c || a3 c || a4 c || b c

/-! ### Occupational licenses: §§ 521.248–521.249 -/

/-- The last day of a period of days, carried past a weekend or holiday: Gov't Code
§ 311.014(b), which applies to this code (§ 1.002). -/
def extended (holiday : Holidays) (t : Day) : Day := t.rollPast fun x => isWeekend x || holiday x

/-- § 521.249(a-1): "It is an affirmative defense to prosecution under Sections
521.025 and 521.457 that the person has applied for and complied with the
department's requirements for the issuance of an occupational driver's license on
or before the 10th day after the issuance of the court order but has not been
issued the license." **A choice:** as written, it asks neither that the driving
keep to the order's restrictions nor that it come after the application; it does
not reach driving before the order was issued, when there was no order. Nor does
it name a revocation or the end of the order's validity (`a248c`), so neither is
tested. See `CaseLaw.occupationalDefenseScope`. -/
def a249a1 (holiday : Holidays) (o : Occupational) : Bool :=
  (match o.complied with
   | some t => t ≤ extended holiday (o.issued.plus 10)
   | none => false)
  && !o.licenseIssued && o.issued ≤ o.drove

/-- § 521.249(a): "The person may use a copy of the order as a restricted license
until the 45th day after the date on which the order takes effect." **A choice:**
the 45th day is included (Gov't Code § 311.014(a)) and, on a weekend or holiday,
the period runs on (§ 311.014(b)). -/
def a249a (holiday : Holidays) (o : Occupational) : Bool :=
  o.effective ≤ o.drove && o.drove ≤ extended holiday (o.effective.plus 45)

/-- § 521.248(c): "An order granting an occupational driver's license remains
valid until the end of the period of suspension, revocation, or cancellation of
the person's regular driver's license." True if the driving was within that
period. -/
def a248c (o : Occupational) : Bool :=
  match o.periodEnds with
  | some t => o.drove ≤ t
  | none => true

/-- Driving under an occupational license: on the license the department issued
(§ 521.249(b)) from the order's effective date, or on the copy of the order
(`a249a`), while the order is valid (`a248c`), within the restrictions and not
revoked. **A choice:** such driving is
no offense under § 521.457, though the section states no exception: the regular
license is still suspended, but the order is "a restricted license". See
`CaseLaw.occupationalDrivingIsNoOffense`. -/
def restricted (holiday : Holidays) (o : Occupational) : Bool :=
  (o.licenseIssued && o.effective ≤ o.drove || a249a holiday o)
    && a248c o && o.withinRestrictions && !o.revokedByCourt

/-- The offense for a driver who has an occupational-license order: `offense`,
unless the driving was under the restricted license. The affirmative defenses
(`d`, `a249a1`) are separate. -/
def offenseUnderOrder (holiday : Holidays) (c : Conduct) (o : Occupational) : Bool :=
  offense c && !restricted holiday o

/-- The orders whose notice a charge under each ground turns on.
**A choice:** two mappings are not dictated by the words.
* (a)(3) maps to the suspension during which the license expired: the
  expiration itself is not an order, and the suspension is the only order the
  ground names.
* (a)(4) maps only to the denial of renewal, and a denial is not treated as an
  order that "prohibits the person from obtaining a driver's license": § 521.457
  states (a)(4) and (b) as separate grounds, and § 521.292(a)(1) likewise treats
  driving "without a license after an application for a license was denied"
  apart from the listed sanctions. A court could read a denial as such an order;
  then (a)(4) would carry the defense too. -/
def orderFor : Ground → List Order
  | .a1 => [.cancellation]
  | .a2 => [.suspension, .revocation]
  | .a3 => [.suspension]
  | .a4 => [.renewalDenial]
  | .b => [.prohibition]

/-- (d), the list: notice "of a cancellation, suspension, revocation, or
prohibition order relating to the person's license". -/
def dListed : Order → Bool
  | .cancellation | .suspension | .revocation | .prohibition => true
  | .renewalDenial => false

/-- (c): "not a defense ... that the person did not receive actual notice of a
suspension imposed as a result of a conviction for an offense under Section 521.341" -/
def c (n : Notice) : Bool := n.order == .suspension && n.from521341

/-- (d): "Except as provided by Subsection (c), it is an affirmative defense ...
that the person did not receive actual notice". **A choice:** the words "other
than an offense under Section 521.341" are read as naming the offense
*prosecuted*; a prosecution under this section is never one, so the only
§ 521.341 carve-out is (c)'s, which reaches suspensions alone. See
`dExcludingAll521341` and `d_readings_differ`. -/
def d (n : Notice) : Bool := dListed n.order && !c n && !n.actualNotice

/-- The other reading of (d): "other than an offense under Section 521.341"
names the offense behind the order, so no order resulting from such a
conviction, of whatever kind, supports the defense. -/
def dExcludingAll521341 (n : Notice) : Bool := dListed n.order && !n.from521341 && !n.actualNotice

/-- (f)(1): "previously been convicted of an offense under this section or an
offense under Section 601.371(a), as that law existed before September 1, 2003" -/
def f1 (s : Shown) : Bool := 1 ≤ s.priorDWLI || s.prior601371

/-- (f)(2): "at the time of the offense, was operating the motor vehicle in
violation of Section 601.191" -/
def f2 (s : Shown) : Bool := s.uninsured

/-- (f-1): the license "has previously been suspended as the result of an
offense involving the operation of a motor vehicle while intoxicated" -/
def fm1 (s : Shown) : Bool := s.priorDWISuspension

/-- (f-2): in violation of § 601.191 "and caused or was at fault in a motor
vehicle collision that resulted in serious bodily injury to or the death of
another person" -/
def fm2 (s : Shown) : Bool := s.uninsured && s.seriousCollision

/-- The text read literally: "an offense under this section is" grade `g` if a
subdivision for `g` is met. (e) gives Class C "Except as provided by"
(f), (f-1) and (f-2). -/
def applies (s : Shown) : Grade → Bool
  | .classC => !(f1 s || f2 s || fm1 s || fm2 s)
  | .classB => f1 s || f2 s || fm1 s
  | .classA => fm2 s
  | _ => false

/-- The grade. **A choice:** when (f)(2) and (f-2) both apply, (f-2) governs,
as the more specific provision (every (f-2) case is an (f)(2) case:
`fm2_meets_f2`). (f) and (f-1) both give Class B, so their overlap needs no choice. -/
def grade (s : Shown) : Grade :=
  if fm2 s then .classA
  else if f1 s || f2 s || fm1 s then .classB
  else .classC

/-- (g): "a conviction for an offense that involves operation of a motor vehicle
after August 31, 1987, is a final conviction, regardless of whether the sentence
... is probated". **A choice:** "after August 31, 1987" is read with the nearest
words, "operation of a motor vehicle", so the date tested is the driving. -/
def g (k : Conviction) : Bool := k.motorVehicle && date 1987 8 31 < k.operatedOn

/-- (g), the other reading: the date tested is the conviction's. -/
def gByConvictionDate (k : Conviction) : Bool :=
  k.motorVehicle && date 1987 8 31 < k.convictedOn

/-- (h)(1): "the offense was committed before September 1, 2019" -/
def h1 (l : Late) : Bool := l.offenseDate < date 2019 9 1

/-- (h)(2): "the person was convicted of the offense after August 31, 2023" -/
def h2 (l : Late) : Bool := date 2023 8 31 < l.convictionDate

/-- (h)(3): "the person pays the department the fee required under Section
521.313(a) or any other fee required for the reinstatement" -/
def h3 (l : Late) : Bool := l.paidFee

/-- (i): "Subsection (h) does not apply to (1) a commercial driver's license
issued under Chapter 522; or (2) a person who was transporting hazardous
materials or operating a commercial motor vehicle at the time of the offense".
**A choice:** (i)(1) names a license, (i)(2) a person; `cdl` is true when the
license the department would suspend or extend is a Chapter 522 CDL. The other
reading, that holding a CDL takes the person out of (h) for every license, is
not taken. -/
def i (l : Late) : Bool := l.cdl || l.transportingHazmat || l.operatingCMV

/-- (h): "Except as provided by Subsection (i), the department may not suspend"
or extend "if" (h)(1)–(3) all hold. -/
def h (l : Late) : Bool := h1 l && h2 l && h3 l && !i l

/-- § 521.292(a)(1): "Except as provided by Section 521.457(h), the department
shall suspend the person's license if the department determines that the person
... has operated a motor vehicle on a highway while the person's license was
suspended, canceled, disqualified, or revoked, or without a license after an
application for a license was denied". -/
def suspends521292 (l : Late) : Bool := l.meets521292a1 && !h l

/-- § 521.343(c): "Except as provided by Section 521.457(h), if the license
holder is convicted of operating a motor vehicle while the license ... is
cancelled, disqualified, suspended, revoked, or denied, the period is extended
for 90 days". The added days. -/
def extension521343 (l : Late) : Nat := if l.meets521343c && !h l then 90 else 0

/-- § 521.313(a): the reinstatement fee named in (h)(3), $100, in cents. -/
def reinstatementFee : Cents := 100_00

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TN, "521.457"), (.TN, "521.292"), (.TN, "521.313"), (.TN, "521.341"),
   (.TN, "521.343"), (.TN, "601.191"), (.TN, "601.051"), (.TN, "601.371"),
   (.TN, "522.003"), (.PE, "1.03"), (.PE, "2.04"), (.PE, "2.05"),
   (.TN, "521.025"), (.TN, "521.242"), (.TN, "521.248"), (.TN, "521.249"),
   (.TN, "521.250"), (.TN, "521.252"), (.TN, "521.253"), (.TN, "1.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The offense -/

/-- An expired license is not enough: (a)(3) reaches it only if it expired
during a suspension. Driving on a license that simply lapsed is no offense
under this section. -/
theorem lapsed_license_is_no_offense :
    offense { operatedOnHighway := true, expired := true } = false := by decide

/-- A new license cures a cancellation or a denial: (a)(1) and (a)(4) stop
applying once a license is "subsequently issued". -/
theorem new_license_cures (c : Conduct) (h₁ : c.newLicenseAfterCancellation = true)
    (h₂ : c.newLicenseAfterDenial = true) : a1 c = false ∧ a4 c = false := by
  simp [a1, a4, h₁, h₂]

/-! ### Notice: (c) and (d) -/

/-- (c) defeats (d): a driver whose license was suspended because of a conviction
for an offense listed in § 521.341 has no notice defense, even with no actual
notice; any other listed order without actual notice gives the defense. -/
theorem notice_defense_iff (n : Notice) (hn : n.actualNotice = false) :
    d n = true ↔ dListed n.order = true ∧ ¬ (n.order = .suspension ∧ n.from521341 = true) := by
  cases n with
  | mk o fr an => cases o <;> cases fr <;> simp_all [d, c, dListed]

/-- **(d) is silent on a denial of renewal.** Every ground of the offense has
an order whose missing notice (d) excuses, except (a)(4): (d) lists
cancellation, suspension, revocation and prohibition orders, not denials.
This rests on the choice in `orderFor` that a denial of renewal is not a
"prohibition order" (CaseLaw `renewalDenialIsProhibition`). -/
theorem only_a4_lacks_notice_defense (gr : Ground) :
    (∃ o ∈ orderFor gr, dListed o = true) ↔ gr ≠ .a4 := by
  cases gr <;> simp [orderFor, dListed]

/-- **The two readings of (d) differ.** A revocation that followed a
conviction for an offense listed in § 521.341, never actually noticed: under
`d` (the clause names the offense prosecuted) the defense holds; under
`dExcludingAll521341` (the clause names the offense behind the order) it does
not. For suspensions the readings agree (`readings_agree_on_suspensions`). -/
theorem d_readings_differ :
    ∃ n : Notice, d n = true ∧ dExcludingAll521341 n = false :=
  ⟨{ order := .revocation, from521341 := true }, by decide⟩

/-- On a suspension, the two readings of (d) give the same answer: (c) already
removes the § 521.341 cases. -/
theorem readings_agree_on_suspensions (n : Notice) (h : n.order = .suspension) :
    d n = dExcludingAll521341 n := by
  cases n with
  | mk o fr an => subst h; cases fr <;> cases an <;> rfl

/-! ### Occupational licenses -/

-- Order of Monday 2 March 2026, requirements met on the 6th, no license issued,
-- driving on 30 April: the offense is made out and (a-1) is a defense, even for
-- driving outside the order's restrictions.
example : offense { operatedOnHighway := true, suspendedOrRevoked := true } = true ∧
    a249a1 noHolidays
      { issued := date 2026 3 2, complied := some (date 2026 3 6), drove := date 2026 4 30,
        withinRestrictions := false } = true := by decide

-- The 10th day after Wednesday 2 December 2026 is a Saturday: complying on Monday
-- the 14th is in time, on Tuesday the 15th is not.
example : a249a1 noHolidays
      { issued := date 2026 12 2, complied := some (date 2026 12 14), drove := date 2026 12 20 }
      = true ∧
    a249a1 noHolidays
      { issued := date 2026 12 2, complied := some (date 2026 12 15), drove := date 2026 12 20 }
      = false := by decide

-- On the copy of an order effective 2 March 2026: the 45th day is 16 April. Driving
-- that day within the restrictions is no offense; the next day, or outside them, it is.
example : offenseUnderOrder noHolidays { operatedOnHighway := true, suspendedOrRevoked := true }
      { issued := date 2026 3 2, drove := date 2026 4 16 } = false ∧
    offenseUnderOrder noHolidays { operatedOnHighway := true, suspendedOrRevoked := true }
      { issued := date 2026 3 2, drove := date 2026 4 17 } = true ∧
    offenseUnderOrder noHolidays { operatedOnHighway := true, suspendedOrRevoked := true }
      { issued := date 2026 3 2, drove := date 2026 4 16, withinRestrictions := false } = true := by
  decide

/-- An issued occupational license keeps working after the 45 days. -/
example : restricted noHolidays
    { issued := date 2026 3 2, licenseIssued := true, drove := date 2026 9 1 } = true := by decide

-- The order's validity ends with the suspension (30 June 2026 here). A license
-- that expired during the suspension is still (a)(3) the next day, occupational
-- license or not.
example : offenseUnderOrder noHolidays
      { operatedOnHighway := true, expired := true, expiredDuringSuspension := true }
      { issued := date 2026 3 2, licenseIssued := true, periodEnds := some (date 2026 6 30),
        drove := date 2026 6 30 } = false ∧
    offenseUnderOrder noHolidays
      { operatedOnHighway := true, expired := true, expiredDuringSuspension := true }
      { issued := date 2026 3 2, licenseIssued := true, periodEnds := some (date 2026 6 30),
        drove := date 2026 7 1 } = true := by decide

/-- (a-1) is for a person who "has not been issued the license": once it is
issued, this defense is gone. -/
theorem issued_license_no_a1_defense (holiday : Holidays) (o : Occupational)
    (h : o.licenseIssued = true) : a249a1 holiday o = false := by
  simp [a249a1, h]

/-! ### The grade -/

/-- Every (f-2) case is an (f)(2) case: (f-2) is (f)(2) plus a serious collision. -/
theorem fm2_meets_f2 (s : Shown) (h : fm2 s = true) : f2 s = true := by
  simp_all [fm2, f2]

/-- **The text gives two grades for one set of facts.** An uninsured driver
who causes a collision killing another is, by the words, Class B under (f)(2)
and Class A under (f-2). `grade` takes (f-2), the specific provision. -/
theorem text_gives_two_grades :
    ∃ s : Shown, applies s .classB = true ∧ applies s .classA = true :=
  ⟨{ uninsured := true, seriousCollision := true }, by decide⟩

/-- Some grade always applies, and `grade` is one of them. -/
theorem grade_applies (s : Shown) : applies s (grade s) = true := by
  unfold grade
  repeat' split
  all_goals simp_all [applies]

/-- `grade` is the highest grade the text gives. -/
theorem grade_is_highest (s : Shown) (gr : Grade) (h : applies s gr = true) : gr ≤ grade s := by
  show gr.rank ≤ (grade s).rank
  unfold grade
  cases gr <;> simp [applies] at h <;> (repeat' split) <;> simp_all [Grade.rank]

/-- **(f) and (f-1) overlap, harmlessly.** A driver with a prior conviction
under this section whose license was once suspended for a DWI meets both;
both say Class B, and nothing raises it further. -/
theorem f_and_fm1_overlap :
    ∃ s : Shown, f1 s = true ∧ fm1 s = true ∧ grade s = .classB :=
  ⟨{ priorDWLI := 1, priorDWISuspension := true }, by decide⟩

/-- The grade never exceeds Class A: § 521.457 has no felony. -/
theorem never_a_felony (s : Shown) : (grade s).isFelony = false := by
  unfold grade; repeat' split
  all_goals rfl

/-- More shown at trial never means a lower grade. -/
theorem grade_monotone (s t : Shown) (h : s.le t) : grade s ≤ grade t := by
  show (grade s).rank ≤ (grade t).rank
  obtain ⟨hp, h601, hu, hd, hc⟩ := h
  have hA : fm2 s = true → fm2 t = true := by
    simp only [fm2, Bool.and_eq_true]
    exact fun ⟨a, b⟩ => ⟨hu a, hc b⟩
  have hB : (f1 s || f2 s || fm1 s) = true → (f1 t || f2 t || fm1 t) = true := by
    simp only [f1, f2, fm1, Bool.or_eq_true, decide_eq_true_eq]
    intro h
    rcases h with (((h | h) | h) | h)
    · exact Or.inl (Or.inl (Or.inl (by omega)))
    · exact Or.inl (Or.inl (Or.inr (h601 h)))
    · exact Or.inl (Or.inr (hu h))
    · exact Or.inr (hd h)
  unfold grade
  repeat' split
  all_goals simp_all [Grade.rank]

/-- A serious collision without the insurance violation does not reach (f-2):
an insured driver with nothing else shown stays Class C under this section. -/
theorem collision_alone_is_class_C : grade { seriousCollision := true } = .classC := by decide

/-! ### (g) -/

/-- **The two readings of (g) differ.** Driving in July 1987, convicted with a
probated sentence in January 1988: under `g` (date of the driving) (g) does not
deem the conviction final; under `gByConvictionDate` it does. Note that
§ 521.457 never uses "final conviction" outside (g); (f)(1) asks only whether
the person "has previously been convicted". The file does not connect (g) to
`f1` (see "Not modelled"), so this difference is shown for (g) alone. -/
theorem g_readings_differ :
    ∃ k : Conviction, g k = false ∧ gByConvictionDate k = true :=
  ⟨{ motorVehicle := true, operatedOn := date 1987 7 1, convictedOn := date 1988 1 15 },
   by decide⟩

/-- The line (g) draws: driving on 31 August 1987 is not reached, driving the
next day is. -/
example : g { motorVehicle := true, operatedOn := date 1987 8 31, convictedOn := date 1988 1 15 }
      = false ∧
    g { motorVehicle := true, operatedOn := date 1987 9 1, convictedOn := date 1988 1 15 }
      = true := by decide

/-! ### The carve-out: (h) and (i) -/

/-- "After August 31, 2023" and "on or after September 1, 2023" pick the same
days: no day falls between them on the calendar `date` builds. -/
theorem h2_two_ways (t : Day) : date 2023 8 31 < t ↔ date 2023 9 1 ≤ t := by
  have e : (date 2023 8 31).n + 1 = (date 2023 9 1).n := by decide
  show (date 2023 8 31).n < t.n ↔ (date 2023 9 1).n ≤ t.n
  omega

/-- "Before September 1, 2019" and "on or before August 31, 2019" agree too. -/
theorem h1_two_ways (t : Day) : t < date 2019 9 1 ↔ t ≤ date 2019 8 31 := by
  have e : (date 2019 8 31).n + 1 = (date 2019 9 1).n := by decide
  show t.n < (date 2019 9 1).n ↔ t.n ≤ (date 2019 8 31).n
  omega

/-- **Offenses from 1 September 2019 on are outside (h).** Whenever such an
offense is tried, (h) withholds nothing: each sanction follows its own trigger.
This follows from the dates (h)(1) states; it is not a defect. -/
theorem offenses_from_sept_2019_not_carved_out (l : Late)
    (hd : date 2019 9 1 ≤ l.offenseDate) :
    suspends521292 l = l.meets521292a1 ∧
      extension521343 l = (if l.meets521343c then 90 else 0) := by
  have : h1 l = false := by
    have hd' : (date 2019 9 1).n ≤ l.offenseDate.n := hd
    simp only [h1, decide_eq_false_iff_not]
    exact Nat.not_lt.mpr hd'
  simp [suspends521292, extension521343, h, this]

/-- The carve-out reaches only old cases: the conviction comes at least 1,462
days (four years and a day) after the offense. -/
theorem carve_out_needs_four_years (l : Late) (hh : h l = true) :
    l.offenseDate.n + 1462 ≤ l.convictionDate.n := by
  simp only [h, Bool.and_eq_true] at hh
  have e1 := of_decide_eq_true hh.1.1.1
  have e2 := of_decide_eq_true hh.1.1.2
  have d1 : (date 2019 9 1).n = 737608 := by decide
  have d2 : (date 2023 8 31).n = 739068 := by decide
  have e1' : l.offenseDate.n < (date 2019 9 1).n := e1
  have e2' : (date 2023 8 31).n < l.convictionDate.n := e2
  omega

/-- (i) only narrows (h): whatever (h) bars with (i) taken into account, it
would bar without it. -/
theorem i_narrows (l : Late) (hh : h l = true) : (h1 l && h2 l && h3 l) = true := by
  simp only [h, Bool.and_eq_true] at hh
  simp [hh.1.1.1, hh.1.1.2, hh.1.2]

/-- …and strictly: where both sanctions' triggers are met, a CDL being
suspended, with an old offense, a late conviction and the fee paid, is not
withheld by (h): the suspension and the 90 days stand. -/
theorem cdl_keeps_sanctions :
    ∃ l : Late, (h1 l && h2 l && h3 l) = true ∧ suspends521292 l = true ∧ extension521343 l = 90 :=
  ⟨{ offenseDate := date 2019 6 15, convictionDate := date 2024 2 1, paidFee := true, cdl := true,
     meets521292a1 := true, meets521343c := true }, by decide⟩

/-- Without the fee of (h)(3), (h) withholds nothing: each sanction follows its
own trigger. -/
theorem no_fee_no_carve_out (l : Late) (hf : l.paidFee = false) :
    suspends521292 l = l.meets521292a1 ∧
      extension521343 l = (if l.meets521343c then 90 else 0) := by
  simp [suspends521292, extension521343, h, h3, hf]

/-! ### Worked cases -/

-- First offense, nothing shown: Class C, fine only, up to $500.
example : grade {} = .classC ∧ maxFine (grade {}) = 500 ∧ maxConfinement (grade {}) = .none := by
  decide
-- Driving uninsured: Class B, up to 180 days.
example : grade { uninsured := true } = .classB ∧ maxConfinement .classB = .days 180 := by decide
-- Uninsured and at fault in a fatal collision: Class A, up to a year and $4,000.
example : grade { uninsured := true, seriousCollision := true } = .classA ∧
    maxFine .classA = 4_000 ∧ maxConfinement .classA = .years 1 := by decide
-- Offense June 2019 while suspended, convicted February 2024, $100 paid,
-- ordinary license: no suspension under § 521.292(a)(1), no extension under
-- § 521.343(c), though both triggers are met.
example : suspends521292
      { offenseDate := date 2019 6 15, convictionDate := date 2024 2 1, paidFee := true,
        meets521292a1 := true, meets521343c := true } = false := by decide
-- The same, but convicted August 31, 2023: (h)(2) fails by one day.
example : extension521343
      { offenseDate := date 2019 6 15, convictionDate := date 2023 8 31, paidFee := true,
        meets521292a1 := true, meets521343c := true } = 90 := by decide
-- Driving while suspended after a DWI conviction (§ 521.341(3)), no notice received: no defense.
example : d { order := .suspension, from521341 := true } = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `grade` and `text_gives_two_grades`. -/
def fOrF2Governs : OpenQuestion where
  sections := [(.TN, "521.457")]
  question := "An uninsured driver who causes a collision resulting in serious bodily injury \
    or death meets both § 521.457(f)(2) (Class B) and (f-2) (Class A). Which grade applies?"
  assumed := "(f-2), the specific provision: Class A (`grade`)."

/-- `d`, `dExcludingAll521341` and `d_readings_differ`. -/
def dExclusionReading : OpenQuestion where
  sections := [(.TN, "521.457"), (.TN, "521.341")]
  question := "In § 521.457(d), does 'other than an offense under Section 521.341' name the \
    offense prosecuted (so it never applies, § 521.341 defining no offense) or the offense \
    behind the order, so that no order resulting from a conviction for a § 521.341 offense, \
    including a revocation, supports the notice defense?"
  assumed := "The offense prosecuted; only (c)'s carve-out for suspensions applies (`d`)."

/-- `g` and `g_readings_differ`. -/
def gDate : OpenQuestion where
  sections := [(.TN, "521.457")]
  question := "In § 521.457(g), does 'after August 31, 1987' date the operation of the motor \
    vehicle or the conviction?"
  assumed := "The operation of the motor vehicle (`g`)."

/-- `orderFor` and `only_a4_lacks_notice_defense`. -/
def renewalDenialIsProhibition : OpenQuestion where
  sections := [(.TN, "521.457")]
  question := "Is a denial of renewal of a driver's license, the ground of § 521.457(a)(4), a \
    'prohibition order relating to the person's license' within (d), so that lack of actual \
    notice of the denial is an affirmative defense to a charge under (a)(4)?"
  assumed := "No: a denial of renewal is not a prohibition order, so (a)(4) carries no notice \
    defense (`orderFor`, `dListed`)."

/-- `orderFor` at `.a3`. -/
def a3NoticeOfSuspension : OpenQuestion where
  sections := [(.TN, "521.457")]
  question := "For a charge under § 521.457(a)(3) (license expired during a suspension), is \
    the (d) defense available for lack of actual notice of that suspension?"
  assumed := "Yes: the order whose notice matters under (a)(3) is the suspension (`orderFor`)."

/-- `i`, `Late.cdl` and `cdl_keeps_sanctions`. -/
def cdlScope : OpenQuestion where
  sections := [(.TN, "521.457")]
  question := "Does § 521.457(i)(1), '(h) does not apply to a commercial driver's license issued \
    under Chapter 522', take only the CDL out of (h), or every license of a person who holds a CDL?"
  assumed := "Only the CDL: (h) is lost when the license to be suspended or extended is a \
    Chapter 522 CDL (`i`)."

/-- `a249a1`. -/
def occupationalDefenseScope : OpenQuestion where
  sections := [(.TN, "521.249"), (.GV, "311.014")]
  question := "Is the affirmative defense of § 521.249(a-1) available for driving that does not \
    keep to the court order's restrictions, that comes before the person applied, or that \
    follows a revocation or the end of the suspension, and does its 10th day run past a \
    weekend or holiday?"
  assumed := "Yes to all (`a249a1`): the text states no such condition, and Gov't Code \
    § 311.014(b) extends the period; driving before the order was issued is not reached."

/-- `restricted`, `a249a` and `offenseUnderOrder`. -/
def occupationalDrivingIsNoOffense : OpenQuestion where
  sections := [(.TN, "521.457"), (.TN, "521.249")]
  question := "Is driving within an occupational-license order (on the license, or on a copy of \
    the order as a restricted license until the 45th day) outside § 521.457, which states no \
    exception, and does a 45th day on a weekend or holiday carry to the next business day?"
  assumed := "Yes to both (`restricted`, `a249a`); driving outside the restrictions remains an \
    offense under § 521.457, and for one who holds the license also under § 521.253."

def fOrF2Governs_statute : StatuteAnswer fOrF2Governs where
  citation := "Tex. Transp. Code § 521.457(f-2)"
  code := .TN
  sect := "521.457"
  words := "An offense under this section is a Class A misdemeanor if it is shown on the trial of the \
    offense that at the time of the offense the person was operating the motor vehicle in \
    violation of Section 601.191 and caused or was at fault in a motor vehicle collision that \
    resulted in serious bodily injury to or the death of another person."
  holding := "Class A. Every (f-2) case also meets (f)(2), so letting (f)(2) control would leave (f-2) \
    with no effect at all, against Gov't Code § 311.021(2) and the specific-provision rule of \
    § 311.026 (applied by Transp. Code § 1.002). The rule of lenity in § 311.035 needs a real \
    ambiguity, and this overlap does not create one."
  changed := false

theorem dExclusionReading_settled : Settled dExclusionReading := sorry
theorem gDate_settled : Settled gDate := sorry
theorem renewalDenialIsProhibition_settled : Settled renewalDenialIsProhibition := sorry
theorem a3NoticeOfSuspension_settled : Settled a3NoticeOfSuspension := sorry
theorem cdlScope_settled : Settled cdlScope := sorry
theorem occupationalDefenseScope_settled : Settled occupationalDefenseScope := sorry
theorem occupationalDrivingIsNoOffense_settled : Settled occupationalDrivingIsNoOffense := sorry

end CaseLaw

end TxLaw.Rules.TN.DrivingWhileLicenseInvalid
