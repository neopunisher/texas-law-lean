import TxLaw.Rules.Core

/-!
# Parks and Wildlife Code §§ 31.106, 31.107, 31.109, 31.110: who may operate a boat

Written from the official text (current through 2025): the types (the
operator, the outing, those supervising, the papers carried or produced);
§ 31.004 (privately owned water is outside the chapter),
§ 31.106(a)–(d) (personal watercraft), § 31.107 (age 13 for motorboats over
15 horsepower), § 31.109(a)–(f) (boater education for persons born on or
after September 1, 1993), § 31.110(a)–(b) (exemptions), clause by clause; and
theorems on where §§ 31.106 and 31.107 agree and part, whom the date-of-birth
test reaches, and what the dismissal provisions do. The 10 days and 90 days of
§ 31.109(f) are carried past a weekend or legal holiday (Gov't Code § 311.014(b),
applied by PW § 1.002); a case supplies the holidays, and weekends alone are used
if it does not.

Left open by the text, and stated rather than settled: § 31.106(b) exempts
sanctioned races from "this section" only (`race_exemption_does_not_reach_107`);
"otherwise exempt" in § 31.110(a)(2) (`a2_exempt_readings_differ`); when the
"90 days" of § 31.109(f) start (`f_start_matters`). Recorded choices, marked
**A choice:** below: the parse of § 31.110(a)(2) (`a2_parse_readings_differ`);
§ 31.109(e) read, under PW § 1.002 and Gov't Code § 311.021, as requiring the
missing document (`e_literal_wider_than_construed`); the equivalency
examination not counted as a § 31.109(f) course (`f_exam_readings`); exactly
50 feet counted as "within 50 feet" (`within50ft`).

Dates are `Day`s (`date 2025 7 4`). Ages are read on a day's year, month and
day (`Date.ofDay`): a birthday is a month and day.

Not modelled: § 31.106(e) ("accompanying" appears nowhere else in § 31.106);
the motorboat-ban area of § 31.106(a)(6), what "can lawfully operate"
requires, "between sunset and sunrise", and when a photo identification or
Coast Guard proof lapses (all yes/no facts); commission rules under §§ 31.108 and 31.110(a)(4)–(5), (c)–(d);
§ 31.109(c); revocation of cards; § 31.1071; the 2028 text of § 31.003.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PW.BoatOperatorAgeAndEducation

/-! ## 1. Types -/

/-- The exemptions of § 31.110(a) a supervisor can hold in his or her own
right: (a)(1), (3), (4), (5). -/
inductive OwnExemption where
  /-- (a)(1): "holds a master's, mate's, or operator's license issued by the
  United States Coast Guard". -/
  | uscgLicense
  /-- (a)(3): "is not a resident of this state and has proof" of an approved
  course or equivalency examination in another state. -/
  | nonresidentWithCourse
  /-- (a)(4): "exempt by rule of the commission as a customer of a business
  engaged in renting, showing, demonstrating, or testing boats". -/
  | customerByRule
  /-- (a)(5): "exempt by rule of the commission". -/
  | byRule
  deriving DecidableEq, Repr

/-- A person on board who may be supervising: § 31.106(a)(5), § 31.107 and § 31.110(a)(2). -/
structure Supervisor where
  /-- Age in whole years. § 31.106(a)(5)(A), § 31.107(1), § 31.110(a)(2). -/
  age : Nat
  /-- "Can lawfully operate" the watercraft or motorboat. § 31.106(a)(5)(B), § 31.107(2). -/
  canLawfullyOperate : Bool := true
  /-- "On board ... when under way." § 31.106(a)(5)(C), § 31.107(3), § 31.110(b). -/
  onBoardUnderWay : Bool := true
  /-- The exemption the supervisor holds in his or her own right, if any. § 31.110(a)(2). -/
  ownExemption : Option OwnExemption := none
  /-- § 31.109(a) does not reach the supervisor at all (for example, born before
  September 1, 1993). Used only by the broad reading of § 31.110(a)(2). -/
  outsideSection109 : Bool := false
  /-- "Possesses a boater identification card." § 31.110(a)(2). -/
  boaterCard : Bool := false
  deriving DecidableEq, Repr

/-- One outing: the operator, the vessel, and what happened. -/
structure Operation where
  /-- The day of operation. -/
  on : Day
  /-- The operator's date of birth. § 31.109(a)(1); also gives the age for
  § 31.106(a)(5) and § 31.107. -/
  born : Day
  /-- A personal watercraft, "a type of motorboat" (§ 31.003(14)). § 31.106. -/
  pwc : Bool := false
  /-- Manufacturer's horsepower rating of the motor; 0 if none. § 31.107, § 31.109(a)(2)(A). -/
  hp : Nat := 0
  /-- A windblown vessel. § 31.109(a)(2)(B). -/
  windblown : Bool := false
  /-- Length in inches. § 31.109(a)(2)(B) ("over 14 feet"). -/
  lengthIn : Nat := 0
  /-- On the public water of this state. § 31.004, § 31.107, § 31.109(a)(2). -/
  publicWater : Bool := true
  /-- Everyone on board or towed wears an approved Type I, II, III or V PFD. § 31.106(a)(1). -/
  allWearPfd : Bool := true
  /-- Equipped by the manufacturer with a lanyard engine cutoff switch. § 31.106(a)(2). -/
  lanyardSwitch : Bool := false
  /-- The lanyard is attached to the operator, clothing or PFD. § 31.106(a)(2). -/
  lanyardAttached : Bool := true
  /-- Between sunset and sunrise. § 31.106(a)(3). -/
  night : Bool := false
  /-- Feet to the nearest "other vessel, person, stationary platform or other
  object, or shore"; `none` if nothing is near. § 31.106(a)(4). -/
  nearestFt : Option Nat := none
  /-- At headway speed. § 31.106(a)(4). -/
  headwaySpeed : Bool := false
  /-- Width of the body of water in feet, where it matters. § 31.106(c). -/
  waterWidthFt : Option Nat := none
  /-- In an area where motorboats are prohibited. § 31.106(a)(6). -/
  motorboatBanArea : Bool := false
  /-- Towing skis, an aquaplane, a surfboard, a tube or the like. § 31.106(a)(7). -/
  towing : Bool := false
  /-- How many persons the towing vessel "is designed to carry on board". § 31.106(a)(7). -/
  designedToCarry : Nat := 1
  /-- Jumping another vessel's wake recklessly or unnecessarily close. § 31.106(a)(8). -/
  wakeJump : Bool := false
  /-- Operating so as to need a last-moment swerve. § 31.106(a)(9). -/
  lastMomentSwerve : Bool := false
  /-- A professional exhibition or officially sanctioned race, tournament or exhibition. § 31.106(b). -/
  sanctionedEvent : Bool := false
  /-- The people who may be supervising; any one of them may satisfy a test.
  § 31.106(a)(5), § 31.107, § 31.110(a)(2). -/
  supervisors : List Supervisor := []
  /-- A photographic identification card in possession. § 31.109(b). -/
  photoId : Bool := false
  /-- A department boater identification card in possession. § 31.109(b)(1). -/
  boaterCard : Bool := false
  /-- Proof of completing the requirements for a Coast Guard vessel operator's license. § 31.109(b)(2). -/
  uscgProof : Bool := false
  /-- Holds a Coast Guard master's, mate's or operator's license. § 31.110(a)(1). -/
  uscgLicense : Bool := false
  /-- Not a resident of this state. § 31.110(a)(3). -/
  nonresident : Bool := false
  /-- Proof of an approved boater course or equivalency examination in another state. § 31.110(a)(3). -/
  outOfStateCourse : Bool := false
  /-- Exempt by commission rule as a rental, showing, demonstration or testing customer. § 31.110(a)(4). -/
  customerExemptByRule : Bool := false
  /-- Exempt by commission rule. § 31.110(a)(5). -/
  exemptByRule : Bool := false
  deriving DecidableEq, Repr

/-- The documents § 31.109(b) names. -/
inductive Doc where
  | photoId | boaterCard | uscgProof
  deriving DecidableEq, Repr

/-- What was missing at the time of the charge under § 31.109(b): the photo
identification, or both of the alternatives in (b)(1)–(2). -/
inductive Missing where
  | photoId | cardOrProof
  deriving DecidableEq, Repr

/-- A document produced under § 31.109(e). -/
structure Production where
  doc : Doc
  /-- "Issued to the person". § 31.109(e). -/
  issuedToPerson : Bool := true
  /-- The day the document was issued. § 31.109(d), (e). -/
  issuedDay : Day
  /-- A photo identification or Coast Guard proof had not lapsed by the offense
  day; these sections do not say when those lapse. Ignored for a boater card,
  which by § 31.109(d) "does not expire". § 31.109(e). -/
  otherwiseValid : Bool := true
  /-- The day the person "produces [it] for the court or the prosecuting
  attorney". § 31.109(e). -/
  producedDay : Day
  deriving DecidableEq, Repr

/-- What a person charged under § 31.109(b) goes on to complete, for (f). -/
inductive Course where
  | departmentCourse | uscgLicensingCourse | equivalencyExam
  deriving DecidableEq, Repr

/-- The (f) motion and what follows it. -/
structure Motion where
  offenseDay : Day
  motionDay : Day
  /-- The day the court defers the proceedings. -/
  deferralDay : Day
  course : Course
  /-- The day written evidence of completion is presented. -/
  evidenceDay : Day
  courtAccepts : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- The birthday has not yet come round in the year of `on`. -/
def beforeBirthday (birth on : Date) : Bool :=
  on.month < birth.month || (on.month == birth.month && on.day < birth.day)

/-- Age in whole years on a date. **A choice:** the sections say "years of
age" without saying how age is counted; this counts a year on each
anniversary of birth, so someone born on February 29 turns a year older on
March 1 in a common year (`feb29_birthday`), not on February 28 as Core's
`plusYears` would have it. -/
def ageOn (birth on : Day) : Nat :=
  (Date.ofDay on).year - (Date.ofDay birth).year -
    (if beforeBirthday (Date.ofDay birth) (Date.ofDay on) then 1 else 0)

def age (o : Operation) : Nat := ageOn o.born o.on

/-- Whether some person supervising the operator passes the test `t`. -/
def supervised (t : Supervisor → Bool) (o : Operation) : Bool := o.supervisors.any t

/-- § 31.106(a)(1): not "unless each person riding on or towed ... is wearing" a PFD. -/
def s106_a1 (o : Operation) : Bool := o.pwc && !o.allWearPfd

/-- § 31.106(a)(2): a lanyard cutoff switch, "unless such lanyard is attached". -/
def s106_a2 (o : Operation) : Bool := o.pwc && o.lanyardSwitch && !o.lanyardAttached

/-- § 31.106(a)(3): "between sunset and sunrise". -/
def s106_a3 (o : Operation) : Bool := o.pwc && o.night

/-- § 31.106(c): (a)(4) "does not prohibit" operation "on bodies of water less
than 100 feet in width". -/
def s106_c (o : Operation) : Bool := o.waterWidthFt.any (· < 100)

/-- "within 50 feet". **A choice:** exactly 50 feet is within
(`CaseLaw.within50Feet`). -/
def within50ft (o : Operation) : Bool := o.nearestFt.any (· ≤ 50)

/-- § 31.106(a)(4): "within 50 feet of any other vessel, person, stationary
platform or other object, or shore, except at headway speed", less (c). -/
def s106_a4 (o : Operation) : Bool :=
  o.pwc && within50ft o && !o.headwaySpeed && !s106_c o

/-- § 31.106(a)(5)(A)–(C): the supervisor "is at least 18 years of age", "can
lawfully operate the watercraft", and "is on board the watercraft when under way". -/
def s106_a5ABC (s : Supervisor) : Bool :=
  18 ≤ s.age && s.canLawfullyOperate && s.onBoardUnderWay

/-- § 31.106(a)(5): "if the operator is under 13 years of age unless the
operator is supervised" as (A)–(C) say. -/
def s106_a5 (o : Operation) : Bool :=
  o.pwc && age o < 13 && !supervised s106_a5ABC o

/-- § 31.106(a)(6): in an area where motorboats are prohibited. By
§ 31.003(14) a personal watercraft is always "a type of motorboat", so the
words "if the personal watercraft is a motorboat" add no condition. -/
def s106_a6 (o : Operation) : Bool := o.pwc && o.motorboatBanArea

/-- § 31.106(a)(7): towing, "unless the towing vessel is designed to carry on
board a minimum of two persons". -/
def s106_a7 (o : Operation) : Bool := o.pwc && o.towing && o.designedToCarry < 2

/-- § 31.106(a)(8): "jumping the wake of another vessel recklessly or unnecessarily close". -/
def s106_a8 (o : Operation) : Bool := o.pwc && o.wakeJump

/-- § 31.106(a)(9): "requires the operator to swerve at the last possible moment". -/
def s106_a9 (o : Operation) : Bool := o.pwc && o.lastMomentSwerve

/-- § 31.106(b): "do not apply to ... an officially sanctioned race, tournament, or exhibition". -/
def s106_b (o : Operation) : Bool := o.sanctionedEvent

/-- § 31.004: "Privately owned water is not subject to the provisions of this
chapter." § 31.107 ("public waters") and § 31.109(a)(2) ("public water") say
so themselves. -/
def s31_004 (o : Operation) : Bool := o.publicWater

/-- § 31.106 is violated: on water the chapter reaches (§ 31.004), some
(a)(1)–(9) holds and (b) does not apply. -/
def s106 (o : Operation) : Bool :=
  s31_004 o && !s106_b o && (s106_a1 o || s106_a2 o || s106_a3 o || s106_a4 o || s106_a5 o
    || s106_a6 o || s106_a7 o || s106_a8 o || s106_a9 o)

/-- § 31.106(d): the owner who permitted "a person under 18 years of age to
operate ... in a manner prohibited by this section may be notified". -/
def s106_d (o : Operation) (ownerPermitted : Bool) : Bool :=
  ownerPermitted && age o < 18 && s106 o

/-- § 31.107(1)–(3): the supervisor "is at least 18 years of age", "can
lawfully operate the motorboat", and "is on board the motorboat when under
way". The words are those of § 31.106(a)(5)(A)–(C) with "motorboat" for
"watercraft", so the same test is used. -/
def s107_123 : Supervisor → Bool := s106_a5ABC

/-- § 31.107 is violated: a motorboat rated "more than 15 horsepower on the
public waters of this state", "unless the person is at least 13 years of age
or is supervised". -/
def s107 (o : Operation) : Bool :=
  15 < o.hp && o.publicWater && !(13 ≤ age o || supervised s107_123 o)

/-- § 31.109(a)(1): "born on or after September 1, 1993", read on the year,
month and day of birth; for a real day this is `date 1993 9 1 ≤ born`
(`birth_line`). -/
def s109_a1 (born : Day) : Bool := date 1993 9 1 ≤ born

/-- § 31.109(a)(2)(A): on the public water, "a manufacturer's rating of more than 15 horsepower". -/
def s109_a2A (o : Operation) : Bool := o.publicWater && 15 < o.hp

/-- § 31.109(a)(2)(B): on the public water, "a windblown vessel over 14 feet in length" (168 in). -/
def s109_a2B (o : Operation) : Bool := o.publicWater && o.windblown && 14 * 12 < o.lengthIn

/-- § 31.109(a): "This section applies only to" such a person. -/
def s109_a (o : Operation) : Bool := s109_a1 o.born && (s109_a2A o || s109_a2B o)

/-- § 31.109(b): "a photographic identification card and either" (1) a boater
identification card or (2) proof of completing the Coast Guard license requirements. -/
def s109_b (o : Operation) : Bool := o.photoId && (o.boaterCard || o.uscgProof)

/-- § 31.109(d): a card "does not expire", so it is valid on every day from the
day it issued. **A choice:** a card issued on the offense day counts as valid
on that day (times of day are not modelled). -/
def s109_d (issuedDay day : Day) : Bool := issuedDay ≤ day

/-- § 31.110(a)(1): "holds a master's, mate's, or operator's license" from the Coast Guard. -/
def s110_a1 (o : Operation) : Bool := o.uscgLicense

/-- § 31.110(a)(2) with (b): supervised by a person "at least 18 years of age
and who is otherwise exempt from the requirements of Section 31.109 or
possesses a boater identification card", on board when under way.
**A choice:** "otherwise exempt" is read as an exemption under § 31.110 of the
supervisor's own; see `s110_a2SupBroad` and `a2_exempt_readings_differ`.
**A choice:** "or possesses" is read as part of the second relative clause on
the supervisor ("who is otherwise exempt ... or possesses"), so the supervisor
must be 18 and (exempt or a card holder). The words could also be attached to
the operator; see `s110_a2OperatorParse`. -/
def s110_a2Sup (s : Supervisor) : Bool :=
  18 ≤ s.age && (s.ownExemption.isSome || s.boaterCard) && s.onBoardUnderWay

/-- The broader reading: a supervisor whom § 31.109 never reached is also
"exempt from the requirements" of it. -/
def s110_a2SupBroad (s : Supervisor) : Bool :=
  18 ≤ s.age && (s.ownExemption.isSome || s.outsideSection109 || s.boaterCard) && s.onBoardUnderWay

def s110_a2 (o : Operation) : Bool := supervised s110_a2Sup o
def s110_a2Broad (o : Operation) : Bool := supervised s110_a2SupBroad o

/-- The competing parse of § 31.110(a)(2): the person "is supervised by a
person who is at least 18 ... and who is otherwise exempt", or the person
"possesses a boater identification card as required by Section 31.109". Not
adopted: it would exempt every card holder from § 31.109 altogether, so the
photographic identification that § 31.109(b) demands alongside the card could
never be required of one (Gov't Code § 311.021(2), made applicable by PW
§ 1.002, presumes "the entire statute is intended to be effective"). -/
def s110_a2OperatorParse (o : Operation) : Bool :=
  supervised (fun s => 18 ≤ s.age && s.ownExemption.isSome && s.onBoardUnderWay) o || o.boaterCard

/-- § 31.110(a)(3): a nonresident with proof of an approved out-of-state course or examination. -/
def s110_a3 (o : Operation) : Bool := o.nonresident && o.outOfStateCourse

/-- § 31.110(a)(4): exempt by commission rule as a customer of a boat business. -/
def s110_a4 (o : Operation) : Bool := o.customerExemptByRule

/-- § 31.110(a)(5): "is exempt by rule of the commission". -/
def s110_a5 (o : Operation) : Bool := o.exemptByRule

/-- § 31.110(a): "not required to comply with Section 31.109", with a given
reading `a2` of (a)(2). -/
def s110_aWith (a2 : Operation → Bool) (o : Operation) : Bool :=
  s110_a1 o || a2 o || s110_a3 o || s110_a4 o || s110_a5 o

/-- Failing § 31.109: it applies, no exemption, and (b) is not met. -/
def s109With (a2 : Operation → Bool) (o : Operation) : Bool :=
  s109_a o && !s110_aWith a2 o && !s109_b o

def s110_a (o : Operation) : Bool := s110_aWith s110_a2 o
def s109 (o : Operation) : Bool := s109With s110_a2 o

/-- "Valid at the time of the offense" (§ 31.109(e)): issued by the offense
day, as (d) has it for a card, and, for the other documents, not lapsed. -/
def validAtOffense (offenseDay : Day) (p : Production) : Bool :=
  s109_d p.issuedDay offenseDay && (p.doc == .boaterCard || p.otherwiseValid)

/-- § 31.109(e), literally: "on or before the trial" producing "a document
required by Subsection (b) that was issued to the person and was valid at the
time of the offense". Any of the three documents fits these words. `trialDay`
is the day of trial. -/
def s109_eLiteral (offenseDay trialDay : Day) (p : Production) : Bool :=
  p.producedDay ≤ trialDay && p.issuedToPerson && validAtOffense offenseDay p

/-- The document fills what was missing. -/
def fills : Missing → Doc → Bool
  | .photoId, d => d == .photoId
  | .cardOrProof, d => d == .boaterCard || d == .uscgProof

/-- § 31.109(e) as construed. **A choice:** the produced document must be one
whose absence was charged. The literal words would let a person charged with
having no boater card produce the photo identification already carried, which
would leave § 31.109(b)(1)–(2) without effect; PW § 1.002 applies the Code
Construction Act, whose § 311.021(2)–(3) presume "the entire statute is
intended to be effective" and "a just and reasonable result", and § 311.023(5)
lets a court weigh the "consequences of a particular construction". -/
def s109_eMissing (m : Missing) (offenseDay trialDay : Day) (p : Production) : Bool :=
  s109_eLiteral offenseDay trialDay p && fills m p.doc

/-- Gov't Code § 311.014(b), applied by PW § 1.002: "If the last day of any
period is a Saturday, Sunday, or legal holiday, the period is extended to
include the next day that is not" one. -/
def extended (holiday : Holidays) (d : Day) : Day := d.rollPast fun x => isWeekend x || holiday x

/-- § 31.109(f), the motion: made "not later than the 10th day after the date
of the alleged offense". (f) reaches a "Class C Parks and Wildlife Code
misdemeanor", which § 31.127(a) makes a failure to comply with the chapter;
§ 31.127(b)–(e) and (g) punish certain other violations differently, none of
them of § 31.109. A 10th day on a weekend or holiday is carried forward
(`extended`). -/
def s109_fTimely (x : Motion) (holiday : Holidays := noHolidays) : Bool :=
  x.motionDay ≤ extended holiday (x.offenseDay.plus 10)

/-- Whether what was completed is "a boater education course approved by the
department or a vessel operator's licensing course provided by the United
States Coast Guard" (§ 31.109(f)). `examCounts` says whether the § 31.108(a)(3)
equivalency examination, which "may be taken ... instead of the boater
education course", fills that place. -/
def courseCounts (examCounts : Bool) : Course → Bool
  | .equivalencyExam => examCounts
  | _ => true

/-- § 31.109(f): dismissal after the course, with evidence within "90 days"
counted from `start`. The subsection does not say from when; see `f_start_matters`. -/
def s109_f (examCounts : Bool) (start : Day) (x : Motion)
    (holiday : Holidays := noHolidays) : Bool :=
  s109_fTimely x holiday && courseCounts examCounts x.course &&
    x.evidenceDay ≤ extended holiday (start.plus 90) && x.courtAccepts

/-- **A choice:** the 90 days run from the day the court defers, which is
when the court "shall ... allow" them. **A choice:** the equivalency
examination does not count: (f) names two courses and nothing else, and
§ 31.108(a)(3) lets the examination stand in for the course only "as the
commission determines", which is not modelled. See `f_exam_readings`. -/
def s109_fDeferral (x : Motion) (holiday : Holidays := noHolidays) : Bool :=
  s109_f false x.deferralDay x holiday

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PW, "31.004"), (.PW, "31.106"), (.PW, "31.107"), (.PW, "31.109"), (.PW, "31.110"),
   (.PW, "31.003"), (.PW, "31.108"), (.PW, "31.127"), (.PW, "31.1071"), (.PW, "12.401"),
   (.PW, "12.406"), (.PW, "1.002"), (.GV, "311.014"), (.GV, "311.021"), (.GV, "311.023")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- **The age rules of §§ 31.106(a)(5) and 31.107 agree where both reach.** On
a personal watercraft rated over 15 horsepower on public water, "under 13 ...
unless supervised" and "unless at least 13 ... or supervised" give the same
answer for every operator and every set of supervisors. The supervisor lists
(A)–(C) and (1)–(3) are word for word the same ("watercraft" and "motorboat"
aside), so that part of the agreement is by the text; what is proved is the
step from "under 13 ... unless" to "unless at least 13 ... or". -/
theorem age_rules_agree (o : Operation) (hp : o.pwc = true) (h15 : 15 < o.hp)
    (hw : o.publicWater = true) : s106_a5 o = s107 o := by
  simp only [s106_a5, s107, supervised, s107_123, hp, h15, hw]
  generalize age o = a
  cases o.supervisors.any s106_a5ABC <;> by_cases h : a < 13 <;> simp [h] <;> omega

/-- But § 31.106(b) takes sanctioned races out of § 31.106 only. A 12-year-old
alone on a 90-horsepower personal watercraft in a sanctioned race on public
water breaks no rule of § 31.106 and does break § 31.107, which has no such
exception. -/
theorem race_exemption_does_not_reach_107 :
    ∃ o : Operation, s106 o = false ∧ s107 o = true :=
  ⟨{ on := date 2025 7 4, born := date 2013 1 1, pwc := true, hp := 90,
     sanctionedEvent := true }, by decide⟩

-- On privately owned water § 31.004 takes the 12-year-old alone outside § 31.106,
-- and the owner who permitted it outside § 31.106(d).
example :
    let o : Operation := { on := date 2025 7 4, born := date 2013 1 1, pwc := true, hp := 90,
                           publicWater := false }
    s106 o = false ∧ s106_d o true = false ∧ s106 { o with publicWater := true } = true := by
  decide

/-- § 31.106(a)(5) is the wider age rule: it has no horsepower floor. A
12-year-old alone on a 10-horsepower personal watercraft breaks § 31.106 and
not § 31.107. -/
theorem s106_age_rule_has_no_hp_floor :
    ∃ o : Operation, s106 o = true ∧ s107 o = false :=
  ⟨{ on := date 2025 7 4, born := date 2013 1 1, pwc := true, hp := 10 }, by decide⟩

/-- **Everyone under 18 on or after September 1, 2011 was born on or after
September 1, 1993**, so on any date since then every minor who operates a
vessel of the kind § 31.109(a)(2) describes is within § 31.109. -/
theorem minor_is_covered (b on : Day) (hon : date 2011 9 1 ≤ on)
    (h : ageOn b on < 18) : s109_a1 b = true := by
  have h11 : Date.ofDay (date 2011 9 1) = ⟨2011, 9, 1⟩ := by decide +kernel
  have h93 : Date.ofDay (date 1993 9 1) = ⟨1993, 9, 1⟩ := by decide +kernel
  unfold ageOn at h
  unfold s109_a1
  have hon := decide_eq_true hon
  rw [← Date.ofDay_le_ofDay, h11, Date.le_iff] at hon
  rw [← Date.ofDay_le_ofDay, h93, Date.le_iff]
  generalize Date.ofDay b = bb at *
  generalize Date.ofDay on = oo at *
  cases hc : beforeBirthday bb oo <;> simp only [hc] at h <;>
    simp [beforeBirthday] at * <;> omega

/-- The date-of-birth line is exact: August 31, 1993 is outside, September 1
inside, and the two are consecutive days. -/
theorem birth_line :
    s109_a1 (date 1993 8 31) = false ∧ s109_a1 (date 1993 9 1) = true ∧
    (date 1993 9 1).minus 1 = date 1993 8 31 := by decide

/-- The choice in `ageOn`: a child born February 29, 2012 is 12 on February
28, 2025 and 13 on March 1, 2025. -/
theorem feb29_birthday :
    ageOn (date 2012 2 29) (date 2025 2 28) = 12 ∧ ageOn (date 2012 2 29) (date 2025 3 1) = 13 := by decide

/-- The age rule and the education rule are separate. A 13-year-old born in
2012 may operate a 16-horsepower boat alone under § 31.107, but without a
boater card fails § 31.109. -/
theorem thirteen_alone_needs_card :
    ∃ o : Operation, s107 o = false ∧ s109 o = true :=
  ⟨{ on := date 2025 7 4, born := date 2012 1 1, hp := 16, photoId := true }, by decide⟩

/-- A Coast Guard license holder needs none of the papers § 31.109(b)
requires, by § 31.110(a)(1), while one with only proof of completing the
license requirements must also carry photo identification under § 31.109(b). -/
theorem license_holder_vs_requirements_proof :
    s109 { on := date 2025 7 4, born := date 1995 1 1, hp := 50, uscgLicense := true } = false ∧
    s109 { on := date 2025 7 4, born := date 1995 1 1, hp := 50, uscgProof := true } = true := by
  decide

/-- **The supervision tests of § 31.107 and § 31.110(a)(2) are different
tests**: neither implies the other. A 40-year-old with no card, outside
§ 31.109 by birth date, can supervise under § 31.107 but (on the narrow
reading) not under § 31.110(a)(2); a card holder who cannot lawfully operate
the boat (a yes/no fact here) can supervise under § 31.110(a)(2) but not under
§ 31.107, which alone asks that question. -/
theorem supervision_tests_differ :
    (∃ s : Supervisor, s107_123 s = true ∧ s110_a2Sup s = false) ∧
    (∃ s : Supervisor, s107_123 s = false ∧ s110_a2Sup s = true) :=
  ⟨⟨{ age := 40, outsideSection109 := true }, by decide⟩,
   ⟨{ age := 30, canLawfullyOperate := false, boaterCard := true }, by decide⟩⟩

/-- So a 12-year-old on a 50-horsepower boat may need two adults on board:
one who meets § 31.107 and another who meets § 31.110(a)(2). With both she
breaks neither section; without the first she breaks § 31.107, without the
second § 31.109. -/
theorem two_supervisors :
    let dad : Supervisor := { age := 40, outsideSection109 := true }
    let aunt : Supervisor := { age := 30, canLawfullyOperate := false, boaterCard := true }
    let o : Operation := { on := date 2025 7 4, born := date 2013 1 1, hp := 50, photoId := true }
    (s107 { o with supervisors := [dad, aunt] } = false ∧
      s109 { o with supervisors := [dad, aunt] } = false) ∧
    s107 { o with supervisors := [aunt] } = true ∧
    s109 { o with supervisors := [dad] } = true := by
  decide

/-- **§ 31.110(a)(2): "otherwise exempt" has two readings.** A 40-year-old
born before September 1, 1993, with no card and no exemption of his own, on
board: if "exempt from the requirements of Section 31.109" includes not being
reached by it, the 20-year-old he supervises on a 50-horsepower boat is
exempt; if it means an exemption under § 31.110, she is not, and fails
§ 31.109 without a card. -/
theorem a2_exempt_readings_differ :
    ∃ o : Operation, s110_a2 o = false ∧ s110_a2Broad o = true ∧ s109 o = true :=
  ⟨{ on := date 2025 7 4, born := date 2005 1 1, hp := 50, photoId := true,
     supervisors := [{ age := 40, outsideSection109 := true }] }, by decide⟩

/-- **The recorded choice on the parse of § 31.110(a)(2) matters.** A
20-year-old alone on a 50-horsepower boat with a boater card and no photo
identification fails § 31.109 as this file reads (a)(2), but is exempt if
"possesses a boater identification card" is attached to the operator. -/
theorem a2_parse_readings_differ :
    ∃ o : Operation, s109 o = true ∧ s109With s110_a2OperatorParse o = false :=
  ⟨{ on := date 2025 7 4, born := date 2005 1 1, hp := 50, boaterCard := true }, by decide⟩

/-- **The literal words of § 31.109(e) reach further than the construed
rule.** Charged with having no boater card, the person produces the photo
identification card already carried: it is "a document required by
Subsection (b) that was issued to the person and was valid at the time of the
offense", but not the document whose absence was charged. `s109_eMissing`
records the construction adopted. -/
theorem e_literal_wider_than_construed :
    ∃ p : Production, s109_eLiteral (date 2025 7 4) (date 2025 9 1) p = true ∧
      s109_eMissing .cardOrProof (date 2025 7 4) (date 2025 9 1) p = false :=
  ⟨{ doc := .photoId, issuedDay := date 2024 1 15, producedDay := date 2025 8 20 }, by decide⟩

/-- **§ 31.109(e) cannot be satisfied by a document issued after the
offense**, on either reading and however a card was earned: it was not "valid
at the time of the offense". -/
theorem e_late_document_never_dismisses (offenseDay trialDay : Day) (p : Production)
    (h : offenseDay < p.issuedDay) : s109_eLiteral offenseDay trialDay p = false := by
  simp only [s109_eLiteral, validAtOffense, s109_d]
  have : decide (p.issuedDay ≤ offenseDay) = false := by
    simp only [Day.le_def, Day.lt_def, decide_eq_false_iff_not] at *; omega
  simp [this]

/-- "On or before the trial": a card held since 2024 and produced on the day of
trial, September 1, 2025, dismisses the charge; produced the day after, it does not. -/
example :
    s109_eMissing .cardOrProof (date 2025 7 4) (date 2025 9 1)
      { doc := .boaterCard, issuedDay := date 2024 1 15, producedDay := date 2025 9 1 } = true ∧
    s109_eMissing .cardOrProof (date 2025 7 4) (date 2025 9 1)
      { doc := .boaterCard, issuedDay := date 2024 1 15, producedDay := date 2025 9 2 } = false := by
  decide

/-- That is what (f) is for. Charged on July 4, 2025 (day 0) with no card, the
person moves on day 5, the court defers on day 10, the department course yields
a card on day 50, and the evidence comes in on day 60, before a trial set for
day 100: (e) does not dismiss, (f) does. -/
example :
    let d := date 2025 7 4
    s109_eMissing .cardOrProof d (d.plus 100)
      { doc := .boaterCard, issuedDay := d.plus 50, producedDay := d.plus 60 } = false ∧
    s109_fDeferral { offenseDay := d, motionDay := d.plus 5, deferralDay := d.plus 10,
                     course := .departmentCourse, evidenceDay := d.plus 60 } = true := by decide

/-- (f), at its edges: a motion on the 10th day after the offense is in time, on
the 11th it is not; evidence on the 90th day after the deferral is in time, on
the 91st it is not (none of these last days is a weekend). -/
example :
    let d := date 2025 7 4
    s109_fDeferral { offenseDay := d, motionDay := d.plus 10, deferralDay := d.plus 20,
                     course := .departmentCourse, evidenceDay := d.plus 110 } = true ∧
    s109_fDeferral { offenseDay := d, motionDay := d.plus 11, deferralDay := d.plus 20,
                     course := .departmentCourse, evidenceDay := d.plus 110 } = false ∧
    s109_fDeferral { offenseDay := d, motionDay := d.plus 10, deferralDay := d.plus 20,
                     course := .departmentCourse, evidenceDay := d.plus 111 } = false := by decide

-- Offense July 2, 2025: the 10th day is Saturday the 12th, so a motion on Monday the
-- 14th is in time and one on the 15th is not. Deferred July 14: the 90th day is Sunday
-- October 12, so evidence on Monday the 13th is in time, on the 14th not, unless the
-- 13th is a holiday.
example :
    let x : Motion := { offenseDay := date 2025 7 2, motionDay := date 2025 7 14,
                        deferralDay := date 2025 7 14, course := .departmentCourse,
                        evidenceDay := date 2025 10 13 }
    s109_fTimely x = true ∧ s109_fTimely { x with motionDay := date 2025 7 15 } = false ∧
    s109_fDeferral x = true ∧
    s109_fDeferral { x with evidenceDay := date 2025 10 14 } = false ∧
    s109_fDeferral { x with evidenceDay := date 2025 10 14 } (· == date 2025 10 13) = true := by
  decide

/-- **§ 31.109(f) does not say when the 90 days start.** Offense on July 4, 2025 (day 0),
motion on day 10, deferral on day 40, evidence on day 120: counted from the
deferral the charge is dismissed, counted from the motion it is not. And with
deferral on day 30 and evidence on day 95, the motion and deferral readings
dismiss while counting from the offense does not. -/
theorem f_start_matters :
    (∃ x : Motion, s109_f false x.deferralDay x = true ∧ s109_f false x.motionDay x = false) ∧
    (∃ x : Motion, s109_f false x.motionDay x = true ∧ s109_f false x.offenseDay x = false) :=
  ⟨⟨{ offenseDay := date 2025 7 4, motionDay := (date 2025 7 4).plus 10,
      deferralDay := (date 2025 7 4).plus 40,
      course := .departmentCourse, evidenceDay := (date 2025 7 4).plus 120 }, by decide⟩,
   ⟨{ offenseDay := date 2025 7 4, motionDay := (date 2025 7 4).plus 10,
      deferralDay := (date 2025 7 4).plus 30,
      course := .departmentCourse, evidenceDay := (date 2025 7 4).plus 95 }, by decide⟩⟩

/-- **The two readings of (f) on the equivalency examination part exactly
where expected**: they give different answers just when the person took the
examination and, counting it, would otherwise have had the charge dismissed. -/
theorem f_exam_readings (start : Day) (x : Motion) (holiday : Holidays) :
    s109_f true start x holiday ≠ s109_f false start x holiday ↔
      (x.course = .equivalencyExam ∧ s109_f true start x holiday = true) := by
  cases x with
  | mk od md dd c ed acc =>
    cases c <;> simp [s109_f, courseCounts, and_assoc]

/-! ### Worked cases -/

/-- A 12-year-old on a personal watercraft on July 4, 2025. -/
def kid : Operation := { on := date 2025 7 4, born := date 2013 1 1, pwc := true, hp := 90 }

-- With her 18-year-old brother on board she is lawful; with him on the dock, (a)(5)(C) fails.
example : s106_a5 { kid with supervisors := [{ age := 18 }] } = false ∧
    s106_a5 { kid with supervisors := [{ age := 18, onBoardUnderWay := false }] } = true := by
  decide

-- (a)(4) and (c): alone at speed 50 feet from a dock she breaks (a)(4), at 51 feet she does not;
-- on water 99 feet wide (c) lifts (a)(4), on water 100 feet wide it does not.
example : s106_a4 { kid with nearestFt := some 50 } = true ∧
    s106_a4 { kid with nearestFt := some 51 } = false ∧
    s106_a4 { kid with nearestFt := some 50, waterWidthFt := some 99 } = false ∧
    s106_a4 { kid with nearestFt := some 50, waterWidthFt := some 100 } = true := by decide
-- (a)(7): towing a tube with a craft designed for one breaks it; designed for two does not.
example : s106_a7 { kid with towing := true } = true ∧
    s106_a7 { kid with towing := true, designedToCarry := 2 } = false := by decide
-- Ages at their edges: 12 the day before her 13th birthday, 13 on it; a supervisor of 17 does
-- not do, one of 18 does.
example : age { kid with on := date 2025 12 31 } = 12 ∧ age { kid with on := date 2026 1 1 } = 13 ∧
    s106_a5 { kid with supervisors := [{ age := 17 }] } = true ∧
    s106_a5 { kid with supervisors := [{ age := 18 }] } = false := by decide

/-- A sailor born March 3, 1996, in a 16-foot sailboat, with photo ID and a card. -/
def sailor : Operation :=
  { on := date 2026 6 1, born := date 1996 3 3, windblown := true, lengthIn := 192,
    photoId := true, boaterCard := true }

-- Complies with § 31.109 at age 30: the date test, not age, decides.
example : s109_a sailor = true ∧ s109 sailor = false := by decide
-- In a 14-foot sailboat § 31.109 does not apply ("over 14 feet").
example : s109_a { sailor with lengthIn := 168 } = false := by decide
-- A 19-year-old without a card, supervised on board by her card-holding mother: § 31.110(a)(2).
example : s109 { sailor with born := date 2007 1 1, boaterCard := false,
                              supervisors := [{ age := 45, boaterCard := true }] } = false := by
  decide

namespace CaseLaw

/-- `ageOn`, `age` and every age test built on them; see `feb29_birthday`. -/
def leapDayBirthday : OpenQuestion where
  sections := [(.PW, "31.106"), (.PW, "31.107")]
  question := "Under §§ 31.106(a)(5) and 31.107, when does a person born on February 29 \
    reach a given age in a common year: on February 28 or on March 1?"
  assumed := "On March 1: a year is counted on each anniversary of birth (`ageOn`)."

/-- `within50ft`, `s106_a4`. -/
def within50Feet : OpenQuestion where
  sections := [(.PW, "31.106")]
  question := "Under § 31.106(a)(4), is a personal watercraft exactly 50 feet from another \
    vessel, person, object or shore 'within 50 feet' of it?"
  assumed := "Yes: exactly 50 feet is within (`within50ft`)."

/-- `s110_a2Sup`, `s110_a2`, `s110_a`, `s109`; see `a2_exempt_readings_differ`. -/
def otherwiseExempt : OpenQuestion where
  sections := [(.PW, "31.110"), (.PW, "31.109")]
  question := "In § 31.110(a)(2), is a supervisor 'otherwise exempt from the requirements \
    of Section 31.109' only when an exemption of § 31.110(a) applies to the supervisor, or \
    also when § 31.109 never reached the supervisor (for example, born before \
    September 1, 1993)?"
  assumed := "Only an exemption of the supervisor's own under § 31.110 (`s110_a2Sup`), \
    not the broader reading (`s110_a2SupBroad`)."

/-- `s110_a2Sup`, `s109`; see `a2_parse_readings_differ`. -/
def possessesCardParse : OpenQuestion where
  sections := [(.PW, "31.110"), (.PW, "31.109")]
  question := "In § 31.110(a)(2), does 'or possesses a boater identification card' describe \
    the supervisor (who is 18 and exempt or a card holder) or the operator (so that any card \
    holder is exempt from § 31.109, including its photo identification requirement)?"
  assumed := "It describes the supervisor (`s110_a2Sup`); the operator parse \
    (`s110_a2OperatorParse`) is not adopted."

/-- `s109_eMissing`; see `e_literal_wider_than_construed`. -/
def eWhichDocument : OpenQuestion where
  sections := [(.PW, "31.109"), (.PW, "1.002"), (.GV, "311.021"), (.GV, "311.023")]
  question := "Under § 31.109(e), must the document produced be the one whose absence was \
    charged, or does any document required by § 31.109(b) that was issued to the person and \
    valid at the offense (such as the photo identification already carried) require dismissal?"
  assumed := "It must be the document whose absence was charged (`s109_eMissing`), not any \
    (b) document (`s109_eLiteral`)."

/-- `s109_d`, `validAtOffense`, `s109_eLiteral`, `s109_eMissing`. -/
def sameDayCard : OpenQuestion where
  sections := [(.PW, "31.109")]
  question := "Under § 31.109(d)–(e), is a boater identification card issued on the day of \
    the offense 'valid at the time of the offense', whatever the hour of issue?"
  assumed := "Yes: a card is valid on every day from its issue day, the issue day included \
    (`s109_d`)."

/-- `s109_fDeferral`; see `f_start_matters`. -/
def fNinetyDaysStart : OpenQuestion where
  sections := [(.PW, "31.109")]
  question := "Under § 31.109(f), from when do the '90 days to present written evidence' \
    run: the offense, the motion, or the court's deferral?"
  assumed := "From the day the court defers the proceedings (`s109_fDeferral`)."

/-- `s109_fDeferral`, `courseCounts`; see `f_exam_readings`. -/
def fEquivalencyExam : OpenQuestion where
  sections := [(.PW, "31.109"), (.PW, "31.108")]
  question := "Under § 31.109(f), does passing the course equivalency examination of \
    § 31.108(a)(3) count as completing 'a boater education course approved by the department'?"
  assumed := "No: only the two courses (f) names count (`s109_fDeferral` uses \
    `courseCounts false`)."

theorem leapDayBirthday_settled : Settled leapDayBirthday := sorry

def within50Feet_statute : StatuteAnswer within50Feet where
  citation := "Tex. Parks & Wild. Code § 31.106(a)(4)"
  code := .PW
  sect := "31.106"
  words := "within 50 feet of any other vessel, person, stationary platform or other object, or shore, \
    except at headway speed"
  holding := "Yes. 'Within 50 feet' means at a distance of no more than 50 feet, so exactly 50 feet is \
    included."
  changed := false

theorem otherwiseExempt_settled : Settled otherwiseExempt := sorry
theorem possessesCardParse_settled : Settled possessesCardParse := sorry
theorem eWhichDocument_settled : Settled eWhichDocument := sorry
theorem sameDayCard_settled : Settled sameDayCard := sorry
theorem fNinetyDaysStart_settled : Settled fNinetyDaysStart := sorry
theorem fEquivalencyExam_settled : Settled fEquivalencyExam := sorry

end CaseLaw

end TxLaw.Rules.PW.BoatOperatorAgeAndEducation
