import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 47, Articles V–VI: industrial wastewater; sewer and drain contractors

Written from the printed code (Supplement No. 92), Article V (§§ 47-186 to
47-220, as replaced by Ord. No. 2020-1024) and Article VI (§§ 47-221 to
47-248), in three passes:

1. **Types** – a discharge sample, a user, a reporting deadline, a violation.
2. **The text, clause by clause** – who is a significant industrial user
   (§ 47-187), the prohibited discharges and local limits (§ 47-188), the
   pretreatment, permit and reporting deadlines (§§ 47-189 to 47-192), access
   (§ 47-193), significant noncompliance (§ 47-195), fines and penalties
   (§§ 47-196, 47-197), refusals and severance (§ 47-198), the Act of God and
   bypass defenses (§ 47-199), quantity (§ 47-201), drain-layer licences
   (§§ 47-221 to 47-225).
3. **Statements and proofs.**

Temperatures in °F, pH in tenths, concentrations in thousandths of a mg/L,
money in cents, durations in days unless named.

What the text leaves open, each stated as a theorem:

* **Two criminal fines for one offense.** "A user who knowingly introduces any
  substance into the POTW which causes personal injury or property damage
  shall, upon conviction, be guilty of a misdemeanor and be subject to a
  penalty of not more than $4,000.00" (§ 47-197(b)(2), printed under *civil*
  penalties); and "A user who knowingly or criminally introduces any substance
  into the POTW which causes personal injury or property damage shall, upon
  conviction, be guilty of a misdemeanor and be subject to a penalty of not
  more than $2,000.00" (§ 47-197(c)(3)). Same conduct, two ceilings
  (`injury_two_ceilings`). § 47-196(f)(2) repeats the $4,000 form inside the
  *administrative* fines. Read with lenity, the lower ceiling governs; the
  $4,000 figure also exceeds LG § 54.001(b)'s $2,000 cap unless introducing a
  substance into a sewer is "the dumping of refuse". The *civil* penalties of
  (b)(1) and (c)(2) ($2,000 and $4,000 a day) raise no such question: LG
  § 54.017(b) allows up to $5,000 a day for an ordinance on "the discharge of a
  pollutant ... into a sewer system" (`civil_within_state_cap`).
* **A second conviction costs no more.** § 47-197(c)(6): "In the event of a
  second conviction, a user shall be punished by a fine of not more than
  $2,000 per violation" – the same ceiling as a first conviction under (c)(1),
  (4) and (5), and it drops their $300 and $500 floors (`second_conviction_no_harsher`).
* **A deadline that is a floor.** § 47-192: "At least 90 days after
  commencement of their discharge, new sources ... that become dental
  dischargers ... shall submit ... a report" – "at least 90 days after" sets
  no last day (`dental_report_no_deadline`); the federal rule it follows (40
  C.F.R. § 441.50(a)(2)) reads "no later than 90 days after". Read so, the
  report is due by day 90.
* **A slug-load definition that points at the definitions.** § 47-187 defines
  a slug load by "the prohibited discharge standards in section 47-187"; the
  prohibited discharge standards are in § 47-188(a) (`slug_definition_points_home`).
* **"Chapter 10 of this article".** § 47-198(e) subjects a nuisance to "the
  provisions of the chapter 10 of this article"; there is no chapter in an
  article; read as Chapter 10 of the Code.
* **The oil-and-grease schedule has run.** § 47-188(d)(2)e. gave existing
  permittees 300 mg/L by two years and 200 mg/L by three years from December
  2, 2020; both dates have passed, so today every user is at 200 mg/L
  (`grease_schedule_over`).
* **The permit windows meet exactly.** A new user applies "at least 90 days
  prior" to discharge and the director decides "Within 90 days of receipt";
  an existing user reapplies "a minimum of 45 days prior to the expiration"
  and the director decides "within 45 days". At the edge the decision can
  fall on the day the discharge starts or the permit ends, never later
  (`permit_windows_meet`).

Choices, each marked "**A choice:**" where made: "greater than", "more than",
"exceed" are strict; "within" includes its last day.

Not modelled: the purposes and the incorporation of federal and state
standards (§ 47-186), equivalent mass limits beyond their 20-percent trigger
(§ 47-188(b)(4)–(7)), the contents of permit applications and reports, the
show-cause and order procedures (§ 47-196(a)–(e)), indemnity and fees
(§ 47-202), electronic reporting (§ 47-203). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch47IndustrialWastewater

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Article V names: the Act of God defense (Water Code
§ 7.251), the Public Information Act procedure for trade secrets (Government
Code § 552.305); and the ordinance fine and civil-penalty ceilings (Local
Government Code §§ 54.001, 54.017). -/
def cites : List (Code × String) :=
  [(.WA, "7.251"), (.GV, "552.305"), (.LG, "54.001"), (.LG, "54.017")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["47-187", "47-188", "47-189", "47-190", "47-191", "47-192", "47-193", "47-194",
   "47-195", "47-196", "47-197", "47-198", "47-199", "47-200", "47-201",
   "47-221", "47-222", "47-223", "47-224", "47-225"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Who is significant: § 47-187 -/

/-- § 47-187 "Significant industrial user". -/
structure User where
  categorical : Bool
  /-- average process wastewater, gallons per day -/
  processGpd : Nat
  /-- share of the plant's dry-weather capacity, tenths of a percent -/
  capacityShareTenths : Nat
  designated : Bool
  /-- (3) found to have "no reasonable potential" (judgment, a Bool) -/
  exempted : Bool
  deriving DecidableEq, Repr

/-- (1) categorical; (2)a. "25,000 gallons per day or more"; b. "five percent or
more"; c. designated; (3) a (2) user may be found not significant. -/
def significant (u : User) : Bool :=
  u.categorical ||
    ((25_000 ≤ u.processGpd || 50 ≤ u.capacityShareTenths || u.designated) && !u.exempted)

/-- The section the slug-load definition names: "the prohibited discharge
standards in section 47-187". -/
def slugDefinitionRef : String := "47-187"

/-! ## 2. Prohibited discharges and local limits: § 47-188 -/

/-- Measured facts of a discharge. -/
structure Sample where
  /-- closed-cup flashpoint, °F -/
  flashpointF : Nat
  /-- pH in tenths -/
  pHTenths : Nat
  /-- largest solid, in sixteenths of an inch -/
  solidSixteenths : Nat
  /-- temperature at the discharge, °F -/
  tempF : Nat
  /-- temperature on entering the treatment plant, °F -/
  plantTempF : Nat
  /-- oil and grease, mg/L -/
  greaseMgL : Nat
  /-- explosion-meter readings above ten percent of the lower explosive limit -/
  lelReadingsOver10 : Nat
  deriving DecidableEq, Repr

/-- § 47-188(a)(2): the measurable specific prohibitions.
a. "closed-cup flashpoint of less than 140° F"; b. "pH less than 5.0 or more
than 11.0"; d. "solids greater than 3/16 inch"; g. "temperature greater than
113° F", or "temperature at the introduction into the treatment plant to
exceed 104° F"; s.1. oil and grease "Exceed a concentration of 200 milligrams
per liter" (the `greaseLimit` in force); v. "two readings ... of more than ten
percent (10%) of the lower explosive limit". -/
def prohibited (greaseLimit : Nat) (s : Sample) : Bool :=
  s.flashpointF < 140 || s.pHTenths < 50 || 110 < s.pHTenths || 3 < s.solidSixteenths ||
    113 < s.tempF || 104 < s.plantTempF || greaseLimit < s.greaseMgL || 2 ≤ s.lelReadingsOver10

/-- § 47-188(d)(2)a.: daily maximum local limits, in thousandths of a mg/L;
the four starred metals are lower at a flow of 1 MGD or more. -/
inductive Pollutant where
  | arsenic | cadmium | chromium | copper | cyanide | lead | mercury
  | molybdenum | nickel | silver | zinc
  deriving DecidableEq, Repr

def localLimit (p : Pollutant) (oneMgdOrMore : Bool) : Nat :=
  match p with
  | .arsenic => if oneMgdOrMore then 80 else 1_500
  | .cadmium => 200
  | .chromium => 1_000
  | .copper => 2_000
  | .cyanide => if oneMgdOrMore then 500 else 1_400
  | .lead => 1_000
  | .mercury => 10
  | .molybdenum => if oneMgdOrMore then 900 else 3_700
  | .nickel => if oneMgdOrMore then 80 else 2_000
  | .silver => 1_000
  | .zinc => 3_300

/-- "No person shall discharge wastewater containing more than" the limit. -/
def overLocalLimit (p : Pollutant) (oneMgdOrMore : Bool) (micrograms : Nat) : Bool :=
  localLimit p oneMgdOrMore < micrograms

/-- § 47-188(d)(2)b., e.: the oil-and-grease limit an existing permittee (one
holding a permit on December 2, 2020) must meet, by days since that date:
none stated before two years, 300 mg/L from two years, 200 from three years. -/
-- unlike Common.plusYears (§ 1-2 calendar years), a year here is 365 days.
def greaseLimitExisting (daysSince : Nat) : Option Nat :=
  if 3 * 365 ≤ daysSince then some 200
  else if 2 * 365 ≤ daysSince then some 300
  else none

/-- December 2, 2020, and the days since it. -/
def scheduleStart : Day := date 2020 12 2
def daysSinceStart (d : Day) : Nat := daysBetween scheduleStart d

/-- § 47-188(b)(8): a user with equivalent limits must give notice "within two
business days" when production "will change by 20 percent or more from its
baseline". -/
def productionNoticeRequired (baseline expected : Nat) : Bool :=
  100 * expected ≥ 120 * baseline || 100 * expected ≤ 80 * baseline

def productionNoticeBusinessDays : Nat := 2

/-! ## 3. Deadlines: §§ 47-189 to 47-192 -/

/-- Deadlines of Article V, in days (hours where named). -/
structure Deadline where
  what : String
  days : Nat
  deriving DecidableEq, Repr

/-- § 47-189(a) "Within 90 days after the completion of the wastewater
pretreatment facility, the permittee shall submit as-built drawings";
(c) the slug-plan evaluation "within one year after a user is designated". -/
def asBuiltDays : Nat := 90
def slugEvaluationDays : Nat := 365

/-- § 47-189(d): flow and quality devices "calibrated at least annually". -/
def calibrationOverdue (daysSince : Nat) : Bool := 365 < daysSince

/-- § 47-190: a new user applies "at least 90 days prior to the date upon which
any discharge will begin"; the director decides "Within 90 days of receipt of a
complete permit application from a new user, and within 45 days ... from an
existing user"; § 47-191: a reissuance application "a minimum of 45 days prior
to the expiration". -/
def newApplyLead : Nat := 90
def newDecision : Nat := 90
def renewApplyLead : Nat := 45
def renewDecision : Nat := 45

/-- § 47-190: information "within 30 days of the request"; § 47-191: public notice
"at least 30 days prior to issuance"; reconsideration "within 15 days of
notice", "deemed to be denied" if the director "fails to act within 30 days";
transfer on "at least 30 days advance notice". -/
def reconsiderationDeemedDenied (daysSincePetition : Nat) (acted : Bool) : Bool :=
  !acted && 30 < daysSincePetition

/-- § 47-191(a): permits "not to exceed five years from the effective date". -/
def permitTermOk (years : Nat) : Bool := years ≤ 5

/-- § 47-192(b): compliance-schedule increments: "No progress increment ...
shall exceed nine months"; reports "no later than 14 days following each
date"; "In no event shall more than nine months elapse between such progress
reports". Months. -/
def scheduleOk (increments : List Nat) : Bool := increments.all (· ≤ 9)

/-- § 47-192: periodic reports "no less than twice per year". -/
def periodicReportsOk (perYear : Nat) : Bool := 2 ≤ perYear

/-- § 47-192: notice of a significant change "at least 14 days before the
change"; significant: "equal to or greater than 20 percent in the mass or
concentration of a pollutant or volume of flow". -/
def significantChange (before after : Nat) : Bool :=
  100 * after ≥ 120 * before || 100 * after ≤ 80 * before

/-- § 47-192: a violation found by the user's own sampling: notice "within 24
hours", repeat results "within 30 days"; a slug discharge: notice
"immediately", a written report "Within five days". -/
def selfSampleNoticeHours : Nat := 24
def repeatSampleDays : Nat := 30
def slugReportDays : Nat := 5

/-- § 47-192: hazardous waste: the extra details are due when "more than 100
kilograms of such waste per calendar month"; notification "no later than 180
days after the discharge commences". -/
def hazardDetailsRequired (kgPerMonth : Nat) : Bool := 100 < kgPerMonth

/-- § 47-192, dental dischargers: existing ones report "Within three years and
90 days after the effective date"; new ones "At least 90 days after
commencement of their discharge". As printed, a deadline is a last day
(`some d`) or none. -/
-- unlike Common.plusYears, three years counted as 3 × 365 days.
def dentalExistingDeadline : Option Nat := some (3 * 365 + 90)
def dentalNewDeadlineAsPrinted : Option Nat := none
/-- Read as the federal rule: "no later than 90 days after". -/
def dentalNewDeadlineFederal : Option Nat := some 90

/-- § 47-192: a dental report filed `day` days after commencement is on time. -/
def dentalTimely (deadline : Option Nat) (earliest : Nat) (day : Nat) : Bool :=
  earliest ≤ day && match deadline with
    | some d => day ≤ d
    | none => true

/-! ## 4. Access and significant noncompliance: §§ 47-193 to 47-195 -/

/-- § 47-193(1)f.: "Any delay exceeding 10 minutes shall be considered
unreasonable." -/
def accessViolation (minutesDelayed : Nat) : Bool := 10 < minutesDelayed

/-- § 47-194(a): a submission not marked "confidential business information"
on each page is public "upon request without further notice"; (b) effluent
data is public "without restriction". -/
def publicOnRequest (markedConfidential effluentData : Bool) : Bool :=
  !markedConfidential || effluentData

/-- § 47-195(1): chronic: "66 percent or more of all the measurements taken for
the same pollutant parameter taken during a six month period exceed (by any
magnitude)" the standard. -/
def chronic (over total : Nat) : Bool := 0 < total && 66 * total ≤ 100 * over

/-- § 47-195(2): TRC: "33 percent or more ... equals or exceeds the product of
the numeric pretreatment standard ... multiplied by ... (1.4 for BOD, TSS,
fats, oils and grease, and 1.2 for all other pollutants except pH". -/
inductive Param where
  | bodTssFog
  | other
  | pH
  deriving DecidableEq, Repr

/-- The TRC threshold in tenths (`none` for pH). -/
def trcFactorTenths : Param → Option Nat
  | .bodTssFog => some 14
  | .other => some 12
  | .pH => none

/-- One measurement is at or over the TRC threshold. -/
def overTrc (p : Param) (standard value : Nat) : Bool :=
  match trcFactorTenths p with
  | some f => f * standard ≤ 10 * value
  | none => false

def trc (overTrcCount total : Nat) : Bool := 0 < total && 33 * total ≤ 100 * overTrcCount

/-- § 47-195(5), (6): a milestone missed by more than 90 days; a report more
than 45 days late. -/
def milestoneSnc (daysLate : Nat) : Bool := 90 < daysLate
def reportSnc (daysLate : Nat) : Bool := 45 < daysLate

/-! ## 5. Fines and penalties: §§ 47-196, 47-197 -/

/-- A fine range in cents (`lo` none: no floor). -/
structure Fine where
  lo : Cents
  hi : Cents
  perDay : Bool
  deriving DecidableEq, Repr

/-- § 47-196(f)(1): administrative fine "not to exceed $2,000". -/
def adminFine : Fine := ⟨0, 2_000_00, false⟩
/-- § 47-197(b)(1): civil penalty "$2,000.00 per violation". -/
def civilPenalty : Fine := ⟨0, 2_000_00, false⟩
/-- § 47-197(b)(2) (and § 47-196(f)(2)): knowing injurious introduction,
"upon conviction ... not more than $4,000.00", each day. -/
def injuryCriminalB : Fine := ⟨0, 4_000_00, true⟩
/-- § 47-197(c)(1): knowing or criminal violation, "not less than $300.00, nor
more than $2,000". -/
def criminalGeneral : Fine := ⟨300_00, 2_000_00, false⟩
/-- § 47-197(c)(2): injurious introduction, "civil penalty of $4,000.00", each day. -/
def injuryCivil : Fine := ⟨0, 4_000_00, true⟩
/-- § 47-197(c)(3): knowing injurious introduction, "upon conviction ... not
more than $2,000.00", each day. -/
def injuryCriminalC : Fine := ⟨0, 2_000_00, true⟩
/-- § 47-197(c)(4), (5): false statements; tampering with monitoring:
"not less than $500.00, nor more than $2,000". -/
def falseStatement : Fine := ⟨500_00, 2_000_00, false⟩
/-- § 47-197(c)(6): "In the event of a second conviction ... not more than
$2,000 per violation". -/
def secondConviction : Fine := ⟨0, 2_000_00, false⟩

/-- LG § 54.017(b): a civil penalty "may not exceed $5,000 a day for a violation
of an ordinance relating to ... the discharge of a pollutant ... into a sewer
system". -/
def stateSewerCivilCap : Cents := 5_000_00

/-- § 47-196(f)(3): unpaid amounts "after 30 calendar days" draw "an additional
penalty of ten percent of the unpaid balance, and interest ... thereafter at
a rate of five percent per month"; disconnection after "90 calendar days".
Owed after `days` days, simple interest by whole 30-day months. -/
def owedAfter (unpaid : Cents) (days : Nat) : Cents :=
  if days ≤ 30 then unpaid
  else
    let withPenalty := unpaid + unpaid / 10
    withPenalty + withPenalty * 5 * ((days - 30) / 30) / 100

def mayDisconnectForFines (daysPastDue : Nat) : Bool := 90 < daysPastDue

/-- § 47-196(h): an appeal of a termination notice "within ten calendar days". -/
def terminationAppealTimely (days : Nat) : Bool := days ≤ 10

/-! ## 6. Defenses and the rest: §§ 47-198 to 47-201, 47-221 to 47-225 -/

/-- § 47-198(a)–(c): the director may decline a permit to a past violator unless
it files a bond or proof of insurance; and to one with unpaid fees or fines. -/
def mayDeclinePermit (pastViolation bondOrInsurance unpaidFines : Bool) : Bool :=
  (pastViolation && !bondOrInsurance) || unpaidFines

/-- § 47-198(e): every violation "is hereby declared a public nuisance". -/
def publicNuisance (violation : Bool) : Bool := violation

/-- § 47-199(a)(2): the Act of God defense: sole cause and notice "within 24
hours", with a written submission "within five days" if the first was oral. -/
def actOfGod (soleCause : Bool) (noticeHours : Nat) (oral : Bool) (writtenDays : Nat) : Bool :=
  soleCause && noticeHours ≤ 24 && (!oral || writtenDays ≤ 5)

/-- § 47-199(b)(4)a.: a bypass is excused only if unavoidable to prevent loss of
life, injury or severe property damage, without feasible alternatives, and
noticed under (3): "at least ten days before" if anticipated, or verbally
"within 24 hours" and in writing "within five days" if not. -/
inductive BypassNotice where
  | anticipated (daysBefore : Nat)
  | unanticipated (verbalHours writtenDays : Nat) (writtenWaived : Bool)
  deriving DecidableEq, Repr

def noticeOk : BypassNotice → Bool
  | .anticipated d => 10 ≤ d
  | .unanticipated v w waived => v ≤ 24 && (waived || w ≤ 5)

def bypassExcused (unavoidable noAlternative : Bool) (n : BypassNotice) : Bool :=
  unavoidable && noAlternative && noticeOk n

/-- § 47-199(b)(2): a bypass that violates nothing and is "for essential
maintenance" is allowed without (4). -/
def bypassAllowed (violatesStandards essentialMaintenance : Bool) (excused : Bool) : Bool :=
  (!violatesStandards && essentialMaintenance) || excused

/-- § 47-200(1): unrepresentative self-monitoring "shall be the basis for
termination of utility service". -/
def selfMonitoringTerminable (representative : Bool) : Bool := !representative

/-- § 47-201: the waste delivered "will be presumed to be substantially the same
as the quantity of water delivered". -/
def presumedWaste (waterDelivered : Nat) : Nat := waterDelivered

/-- § 47-221: a drain-laying licence, except for "anyone holding a master
plumbers license"; a licence issued after January costs the "proportionate
part of the year, computed from the first day of the month". Month 1–12. -/
def licenseRequired (masterPlumber : Bool) : Bool := !masterPlumber
def proratedLicenseFee (annual : Cents) (month : Nat) : Cents :=
  if month ≤ 1 then annual else annual * (13 - month) / 12

/-- § 47-222: transferring or lending the licence is unlawful. -/
def transferUnlawful (lentOrTransferred : Bool) : Bool := lentOrTransferred

/-- § 47-223(1)–(5): issue on familiarity, the four undertakings, and "at least
three references". -/
def licenseIssued (familiar agreesSpecs agreesPermits agreesSupervise : Bool)
    (references : Nat) : Bool :=
  familiar && agreesSpecs && agreesPermits && agreesSupervise && 3 ≤ references

/-- § 47-224: "Bad faith or unreasonable delay" suffices to suspend (judgment
inputs). -/
def suspendable (badFaith unreasonableDelay : Bool) : Bool := badFaith || unreasonableDelay

/-- § 47-225: on private property a drain layer may lay storm sewers only. -/
inductive Place where
  | rightOfWay
  | privateProperty
  deriving DecidableEq, Repr

def drainLayerMay (p : Place) (sanitary : Bool) : Bool :=
  match p with
  | .rightOfWay => true
  | .privateProperty => !sanitary

/-! ## 7. Statements and proofs -/

/-- § 47-197 sets two criminal ceilings, $4,000 and $2,000, for knowingly
introducing a substance that causes injury or damage; the higher one is above
the state public-health cap. -/
theorem injury_two_ceilings :
    injuryCriminalB.hi = 4_000_00 ∧ injuryCriminalC.hi = 2_000_00 ∧
    injuryCriminalB.hi ≠ injuryCriminalC.hi ∧ stateCap .publicHealthSanitation < injuryCriminalB.hi := by decide

/-- The civil penalties of § 47-197(b)(1) and (c)(2) are within LG § 54.017(b)'s
daily cap for sewer discharges. -/
theorem civil_within_state_cap :
    civilPenalty.hi ≤ stateSewerCivilCap ∧ injuryCivil.hi ≤ stateSewerCivilCap := by decide

/-- § 47-197(c)(6) is no harsher than a first conviction: same ceiling, and no
floor where (c)(1), (4), (5) had one. -/
theorem second_conviction_no_harsher :
    secondConviction.hi = criminalGeneral.hi ∧ secondConviction.hi = falseStatement.hi ∧
    secondConviction.lo < criminalGeneral.lo ∧ secondConviction.lo < falseStatement.lo := by decide

/-- § 47-192 as printed: a dental report filed a year late is still timely;
read as the federal rule it is not. -/
theorem dental_report_no_deadline :
    dentalTimely dentalNewDeadlineAsPrinted 90 455 = true ∧
    dentalTimely dentalNewDeadlineFederal 0 455 = false := by decide

/-- As printed, the report may not be filed before day 90 at all. -/
example : dentalTimely dentalNewDeadlineAsPrinted 90 30 = false := by decide

/-- The slug-load definition names § 47-187, the definitions section itself;
the prohibitions are headed under § 47-188. -/
theorem slug_definition_points_home :
    (TxLaw.Houston.Gen.c46.sections.any fun s =>
      s.label == slugDefinitionRef && s.heading == "General provisions") = true ∧
    (TxLaw.Houston.Gen.c46.sections.any fun s =>
      s.label == "47-188" && s.heading == "General sewer use requirements") = true := by
  constructor <;> decide +kernel

/-- Today (December 11, 2026) the grease schedule is over: every existing
permittee is at 200 mg/L. -/
theorem grease_schedule_over : greaseLimitExisting (daysSinceStart (date 2026 12 11)) = some 200 := by
  decide

/-- The schedule's steps: none for two years, then 300, then 200. -/
example : greaseLimitExisting 729 = none ∧ greaseLimitExisting 730 = some 300 ∧
    greaseLimitExisting 1_095 = some 200 := by decide

/-- The permit windows meet: a decision by the director's last day comes no
later than the day the discharge starts (or the permit ends). -/
theorem permit_windows_meet : newDecision ≤ newApplyLead ∧ renewDecision ≤ renewApplyLead := by decide

/-- § 47-188(a)(2): pH 5.0 and 11.0 are lawful; 4.9 and 11.1 are not. -/
example : prohibited 200 ⟨150, 50, 0, 70, 70, 0, 0⟩ = false ∧
    prohibited 200 ⟨150, 49, 0, 70, 70, 0, 0⟩ = true ∧
    prohibited 200 ⟨150, 111, 0, 70, 70, 0, 0⟩ = true := by decide

/-- One reading over ten percent of the LEL is not enough; two are. -/
example : prohibited 200 ⟨150, 70, 0, 70, 70, 0, 1⟩ = false ∧
    prohibited 200 ⟨150, 70, 0, 70, 70, 0, 2⟩ = true := by decide

/-- 110 °F at the discharge is allowed if it enters the plant at or below 104 °F. -/
example : prohibited 200 ⟨150, 70, 0, 110, 104, 0, 0⟩ = false ∧
    prohibited 200 ⟨150, 70, 0, 110, 105, 0, 0⟩ = true := by decide

/-- The tiered local limits are never higher for large dischargers. -/
theorem tiers_lower_for_large (p : Pollutant) : localLimit p true ≤ localLimit p false := by
  cases p <;> decide

/-- Arsenic at 0.5 mg/L: lawful under 1 MGD, over the limit at 1 MGD or more. -/
example : overLocalLimit .arsenic false 500 = false ∧ overLocalLimit .arsenic true 500 = true := by
  decide

/-- § 47-187: 25,000 gallons a day makes a user significant; 24,999 does not
(absent the other grounds). -/
example : significant ⟨false, 25_000, 0, false, false⟩ = true ∧
    significant ⟨false, 24_999, 0, false, false⟩ = false := by decide

/-- A categorical user cannot be found not significant under item (3). -/
theorem categorical_always_significant (u : User) (h : u.categorical = true) : significant u = true := by
  simp [significant, h]

/-- § 47-195(1): 2 of 3 measurements over (66.7%) is chronic; 65 of 100 is not. -/
example : chronic 2 3 = true ∧ chronic 65 100 = false ∧ chronic 66 100 = true := by decide

/-- § 47-195(2): BOD at 1.4 times the standard counts toward TRC; at 1.39 it
does not; pH never does. -/
example : overTrc .bodTssFog 100 140 = true ∧ overTrc .bodTssFog 100 139 = false ∧
    overTrc .pH 7 100 = false := by decide

/-- § 47-196(f)(3): $1,000 unpaid for 90 days: $1,100 after the penalty, plus
two months at 5% – $1,210. -/
example : owedAfter 1_000_00 90 = 1_210_00 ∧ owedAfter 1_000_00 30 = 1_000_00 := by decide

/-- § 47-193: an 11-minute wait at the gate is a violation; 10 minutes is not. -/
example : accessViolation 10 = false ∧ accessViolation 11 = true := by decide

/-- § 47-199(b): an unanticipated bypass reported verbally at 25 hours is not
excused, however unavoidable. -/
example : bypassExcused true true (.unanticipated 25 1 false) = false := by decide
example : bypassExcused true true (.unanticipated 24 9 true) = true := by decide

/-- The essential-maintenance allowance does not swallow the bypass
prohibition: a bypass that violates a standard needs the (4) excuse. -/
theorem maintenance_needs_compliance (e : Bool) : bypassAllowed true e false = false := by
  cases e <;> rfl

/-- § 47-199(a): the Act of God defense fails on notice at 25 hours. -/
example : actOfGod true 25 false 0 = false ∧ actOfGod true 24 true 5 = true := by decide

/-- § 47-221: a licence issued in July costs half the annual fee. -/
example : proratedLicenseFee 120_00 7 = 60_00 ∧ proratedLicenseFee 120_00 1 = 120_00 := by decide

/-- § 47-225: no sanitary sewer work on private property. -/
example : drainLayerMay .privateProperty true = false ∧ drainLayerMay .rightOfWay true = true := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def injuryCeiling : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-197(b)(2), (c)(3): is the fine for knowingly introducing a \
    substance into the POTW that causes injury or damage capped at $4,000 or at $2,000, and \
    may the city exceed LG § 54.001(b)'s $2,000 health-and-sanitation cap for it?"
  assumed := "Both ceilings are written down (`injuryCriminalB`, `injuryCriminalC`); \
    neither is taken as the law."

def dentalAtLeast : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-192: is 'At least 90 days after commencement of their \
    discharge' a deadline of 90 days (as in 40 C.F.R. § 441.50(a)(2)) or a waiting period?"
  assumed := "Both readings are modelled (`dentalNewDeadlineAsPrinted`, \
    `dentalNewDeadlineFederal`)."

theorem injuryCeiling_settled : Settled injuryCeiling := sorry
theorem dentalAtLeast_settled : Settled dentalAtLeast := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch47IndustrialWastewater
