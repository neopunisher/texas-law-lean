import TxLaw.Rules.Core

/-!
# Parks and Wildlife Code § 62.014: the hunter education requirement

Written from the official text (current through 2025). Modelled, clause by
clause: the weapons the requirement reaches (§ 62.014(a), (d)); who must carry
a certificate when the commission has made the course mandatory (§ 62.014(d));
the age exemption for persons 17 or older on September 1, 1988, or on the
implementation date if later (§ 62.014(d)); the companion rules for young
hunters and for persons who cannot participate (§ 62.014(d)); the $15 fee cap
(§ 62.014(e)); the offense (§ 62.014(j), graded by § 62.013(a) and punished
under § 12.406); the 10-day
request and 90-day deferral (§ 62.014(k)–(l)); the certificate defense
(§ 62.014(m)); and the service exemptions (§ 62.014(n), reaching Code of
Criminal Procedure art. 2A.001(1)–(4)). The 10 days of (k) and the 90 days of
(l) are carried past a weekend or legal holiday (Gov't Code § 311.014(b),
applied by PW § 1.002); a case supplies the holidays, and weekends alone are
used if it does not.

Theorems: the 1988 cutoff as a birth date (born on or before September 1,
1971); "whichever is later" as "17 on either date"; a later implementation date
only widens the exemption; the (n) exemptions reach persons too young for the
1988 exemption; (n)(3) stops at art. 2A.001(4) (a DPS trooper is exempt, a game
warden under art. 2A.001(10) is not); if a request can only be made once
charged, a charge filed after the last day of the 10-day period leaves no
timely request; the start of the 90 days matters; the (m) defense needs no (k)
request.

Recorded choices, marked **A choice:** below and listed in `CaseLaw`: how age
is reckoned; a (k) request is one presented once charged; (l)'s reference to
"Subsection (d)" read as (k); the 90 days run from the deferral; "hunting with"
and "accompanied by" in (d) read as one fact; a person who cannot participate and
is accompanied as (d) requires need not carry a certificate. That (n) also lifts
(d)'s duty to carry a certificate is not a choice: (d) imposes that duty only "If the
certificate is so required".

Dates are `Day`s (`date 2025 11 8`). Ages, and "whichever is later", are read
on a day's year, month and day (`Date.ofDay`): a birthday is a month and day.

Not modelled: the order of events within one day (a course completed on the
day of the charge is not "after being charged"); the program's content, instructors, county offerings, gifts and
incentives (§ 62.014(b), (c), (f)–(i)); the disposition of fees under (e);
whether a device is a "firearm" under (a)(1) (a fact supplied here); violations
of commission rules other than the certificate and companion rules; § 61.902
(deferral for antler-spread offenses), which only borrows this section's course.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PW.HunterEducation

/-! ## 1. Types -/

/-- What a person hunts with. Whether a device is a firearm under (a)(1) is
supplied as a fact, not decided here. -/
inductive Weapon where
  /-- (a)(1) -/
  | firearm
  /-- (a)(2) -/
  | longBow
  /-- (a)(2) -/
  | recurvedBow
  /-- (a)(2) -/
  | compoundBow
  /-- Named in (d) beside archery equipment. -/
  | crossbow
  /-- Anything else (for example an air gun, which (a)(1) does not reach). -/
  | other
  deriving DecidableEq, Repr

/-- A grown companion: § 62.014(d), "a person who is 17 years of age or older
and licensed to hunt in Texas". -/
structure Companion where
  /-- Age in whole years. -/
  age : Nat
  /-- Licensed to hunt in Texas. -/
  licensed : Bool
  deriving DecidableEq, Repr

/-- What the commission has done under § 62.014(d). -/
structure Program where
  /-- The commission has established a mandatory program and requires the certificate. (d) -/
  mandatory : Bool := true
  /-- "the date on which a mandatory hunter education course is implemented". (d)
  If the program was implemented by age group, the reader supplies the date
  that applies to the person; this file does not choose. The default is a
  placeholder, not a date found in the text. -/
  implemented : Day := date 1988 9 1
  /-- The minimum age for participation, if one is set. (d) -/
  minAge : Option Nat := none
  /-- The commission has provided that a same or comparable course satisfies (d). -/
  comparableAccepted : Bool := false
  deriving DecidableEq, Repr

/-- The hunter. -/
structure Person where
  /-- Date of birth. (d), the 1988 exemption and the under-17 rules. -/
  born : Day
  /-- Meets the commission's "other requirements" for participation. (d) -/
  meetsOtherRequirements : Bool := true
  /-- An honorably discharged veteran of the United States armed forces. (n)(1) -/
  veteran : Bool := false
  /-- On active duty as a member of the United States armed forces. (n)(1) -/
  activeDuty : Bool := false
  /-- On active duty or previously served in the Texas Army National Guard, Texas
  Air National Guard, or Texas State Guard. (n)(2) -/
  texasGuard : Bool := false
  /-- The subdivisions of Code of Criminal Procedure art. 2A.001 under which the
  person serves or has served as a peace officer. (n)(3) -/
  peaceOfficerUnder : List Nat := []
  /-- Possesses this section's certificate or other evidence of completion while hunting. (d) -/
  carriesCertificate : Bool := false
  /-- Completed the same or a comparable course and possesses evidence of it. (d) -/
  carriesComparable : Bool := false
  deriving DecidableEq, Repr

/-- One hunt. -/
structure Hunt where
  /-- The day of the hunt. -/
  on : Day
  /-- What the person hunts with. (a), (d) -/
  weapon : Weapon
  /-- The person the hunter is with, if any. (d) -/
  companion : Option Companion := none
  deriving DecidableEq, Repr

/-- A certificate produced in court. (m) -/
structure Produced where
  /-- "issued to that person" -/
  issuedToPerson : Bool := true
  /-- "valid on the date of the alleged offense" (the section does not say
  when a certificate stops being valid; a finding). -/
  validOnOffenseDate : Bool := true
  deriving DecidableEq, Repr

/-- A prosecution for failing to possess the certificate. -/
structure Case where
  /-- Day of the alleged offense. (k), (m) -/
  offense : Day
  /-- Day the person was charged. (l) -/
  charged : Day
  /-- Charged with a Class C Parks and Wildlife Code misdemeanor for failing to
  possess the required certificate. (k) -/
  classCFailureToPossess : Bool := true
  /-- Day the oral request or written motion was presented to the court, if any. (k) -/
  request : Option Day := none
  /-- Day the court deferred proceedings, if it did. (l) -/
  deferred : Option Day := none
  /-- Day the written evidence of completion was presented, if any. (l) -/
  evidence : Option Day := none
  /-- Day the person "successfully completed a hunter safety training course",
  if the person did. (l) -/
  completed : Option Day := none
  /-- The course was approved by the department. (l) -/
  courseApproved : Bool := true
  /-- The court accepted the evidence. (l) -/
  evidenceAccepted : Bool := false
  /-- The certificate the person "produces in court", if any. (m) -/
  producedCertificate : Option Produced := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- **A choice:** a person is `n` years of age on the `n`th anniversary of
birth (one born February 29 reaches it on March 1 in a common year), not on
the day before it as under the old common-law rule. The text does not say.
The birthday is compared as a month and day, so it is not Core's `plusYears`,
which would put a February 29 birthday on February 28. -/
def reached (n : Nat) (born on : Day) : Bool :=
  (Date.mk ((Date.ofDay born).year + n) (Date.ofDay born).month (Date.ofDay born).day).le (Date.ofDay on)

/-- September 1, 1988, named in (d). -/
def sept1988 : Day := date 1988 9 1

theorem sept1988_date : Date.ofDay sept1988 = ⟨1988, 9, 1⟩ := by decide +kernel

/-- (a)(2): "'Archery equipment' means a long bow, recurved bow, or compound bow." -/
def a2 : Weapon → Bool
  | .longBow | .recurvedBow | .compoundBow => true
  | _ => false

/-- (d): the requirement reaches hunting "with firearms, archery equipment as
defined in Subsection (a) of this section, or crossbows". -/
def dWeapon (w : Weapon) : Bool := w == .firearm || a2 w || w == .crossbow

/-- (d), age exemption: "Persons who are 17 years of age or older on September 1,
1988, or on the date on which a mandatory hunter education course is
implemented, whichever is later, are exempt". -/
def dExempt1988 (prog : Program) (p : Person) : Bool :=
  reached 17 p.born (sept1988.later prog.implemented)

/-- (d): "a person under 17 years of age hunting with a person licensed to hunt
in Texas who is 17 years of age or older is not required to have certification".

**A choice:** "hunting with" here and "accompanied by" in the minimum-age
sentence are read as the same fact (`Hunt.companion`). -/
def dUnder17WithAdult (p : Person) (h : Hunt) : Bool :=
  !reached 17 p.born h.on &&
    match h.companion with
    | some c => 17 ≤ c.age && c.licensed
    | none => false

/-- (d): persons who "cannot participate ... because they do not meet the
minimum age or other requirements established by the commission". -/
def dCannotParticipate (prog : Program) (p : Person) (h : Hunt) : Bool :=
  (match prog.minAge with
   | some m => !reached m p.born h.on
   | none => false) || !p.meetsOtherRequirements

/-- (d): a person who cannot participate and is "accompanied by a person who is
17 years of age or older and licensed to hunt in Texas". -/
def dCannotButAccompanied (prog : Program) (p : Person) (h : Hunt) : Bool :=
  dCannotParticipate prog p h && h.companion.any fun c => 17 ≤ c.age && c.licensed

/-- (d): such persons "can only hunt ... if they are accompanied by a person who
is 17 years of age or older and licensed to hunt in Texas". True when the rule is broken.
The minimum age is "for participation in the program", which in (d) is the
mandatory program that subsection establishes, so the rule applies only once
there is one (`prog.mandatory`). -/
def dCompanionRuleBroken (prog : Program) (p : Person) (h : Hunt) : Bool :=
  prog.mandatory && dWeapon h.weapon && !dExempt1988 prog p && dCannotParticipate prog p h &&
    match h.companion with
    | some c => !(17 ≤ c.age && c.licensed)
    | none => true

/-- (n)(1): "an honorably discharged veteran ... or a person who is on active duty". -/
def n1 (p : Person) : Bool := p.veteran || p.activeDuty

/-- (n)(2): active duty or prior service in the Texas Army or Air National Guard or Texas State Guard. -/
def n2 (p : Person) : Bool := p.texasGuard

/-- (n)(3): serving or served as "a peace officer described by Article 2A.001(1),
(2), (3), or (4), Code of Criminal Procedure" (sheriffs and deputies,
constables, municipal police, DPS officers). -/
def n3 (p : Person) : Bool := p.peaceOfficerUnder.any fun k => 1 ≤ k && k ≤ 4

/-- (n): exempt "from any requirement to complete a hunter education course". -/
def nExempt (p : Person) : Bool := n1 p || n2 p || n3 p

/-- (d): "If the certificate is so required, the person must possess the
certificate or other evidence of completion ... while hunting".

The duty to carry arises only where completion is "so required", so whatever
lifts the requirement to complete lifts the duty to carry too: the 1988 age
exemption, the companion exemption for youths, and (n), which exempts "from any
requirement to complete a hunter education course". The text settles this; it
is not a choice.

**A choice:** a person who cannot participate in the program and is accompanied
as (d) requires (`dCannotButAccompanied`) need not carry a certificate either.
(d) says such persons "can only hunt ... if they are accompanied"; they cannot
take the course, so for one 17 or older (whom the last sentence of (d) does not
excuse) requiring its certificate as well would leave that sentence permitting
nothing, short of a comparable course the commission accepts
(`CaseLaw.accompaniedNeedsNoCertificate`). -/
def dMustCarry (prog : Program) (p : Person) (h : Hunt) : Bool :=
  prog.mandatory && dWeapon h.weapon && !dExempt1988 prog p && !nExempt p &&
    !dUnder17WithAdult p h && !dCannotButAccompanied prog p h

/-- (d): the duty is met by the certificate, or by a comparable course where the
commission has so provided. -/
def dSatisfied (prog : Program) (p : Person) : Bool :=
  p.carriesCertificate || (prog.comparableAccepted && p.carriesComparable)

/-- (j): "A person who violates any provision of this section ... commits an
offense", here for the certificate and companion rules. -/
def j (prog : Program) (p : Person) (h : Hunt) : Bool :=
  (dMustCarry prog p h && !dSatisfied prog p) || dCompanionRuleBroken prog p h

/-- (e): "a fee not to exceed $15". -/
def e (fee : Cents) : Bool := fee ≤ 15_00

/-- § 62.013(a) makes a violation of the subchapter a Class C Parks and Wildlife
Code misdemeanor; § 12.406: "a fine of not less than $25 nor more than $500". -/
def fineInRange (fine : Cents) : Bool := 25_00 ≤ fine && fine ≤ 500_00

/-- Gov't Code § 311.014(b), applied by PW § 1.002: "If the last day of any
period is a Saturday, Sunday, or legal holiday, the period is extended to
include the next day that is not" one. -/
def extended (holiday : Holidays) (d : Day) : Day := d.rollPast fun x => isWeekend x || holiday x

/-- (k): "If the commission requires a person to possess a certificate ... and if
the person is charged with a Class C ... misdemeanor for failing to possess the
required certificate, the person may present to the court not later than the
10th day after the date of the alleged offense an oral request or written motion".

The 10th day is carried past a weekend or holiday (`extended`).

**A choice:** the permission arises "if the person is charged", so a request
counts only if presented on or after the day of the charge (`c.charged ≤ r`). -/
def k (prog : Program) (c : Case) (holiday : Holidays := noHolidays) : Bool :=
  prog.mandatory && c.classCFailureToPossess &&
    match c.request with
    | some r => c.charged ≤ r && r ≤ extended holiday (c.offense.plus 10)
    | none => false

/-- (l): "If a person requests a hunter safety training course as provided by
Subsection (d) ..., the court shall defer proceedings".

**A choice:** (d) provides for no request by a charged person to a court (its
only "request" is residents requesting a class in a county); the court request
is in (k), so (l) is read as referring to (k). -/
def lDefer (prog : Program) (c : Case) (holiday : Holidays := noHolidays) : Bool :=
  k prog c holiday

/-- (l): "after being charged with failure to possess the certificate, the
person has successfully completed" the course: completed on a day after the
day of the charge. -/
def completedAfterCharge (c : Case) : Bool := c.completed.any (c.charged < ·)

/-- (l): the court shall "allow the person 90 days to present written evidence"
of an approved course completed after the charge, and "shall dismiss the
charge" if it accepts the evidence. A 90th day on a weekend or holiday is
carried forward (`extended`).

**A choice:** the 90 days run from the day the court defers, not from the request. -/
def lDismiss (prog : Program) (c : Case) (holiday : Holidays := noHolidays) : Bool :=
  lDefer prog c holiday && completedAfterCharge c && c.courseApproved && c.evidenceAccepted &&
    match c.evidence, c.deferred with
    | some d, some f => d ≤ extended holiday (f.plus 90)
    | _, _ => false

/-- The other reading of (l): the 90 days run from the request. -/
def lDismissFromRequest (prog : Program) (c : Case) (holiday : Holidays := noHolidays) : Bool :=
  lDefer prog c holiday && completedAfterCharge c && c.courseApproved && c.evidenceAccepted &&
    match c.evidence, c.request with
    | some d, some r => d ≤ extended holiday (r.plus 90)
    | _, _ => false

/-- (m): "a defense to prosecution under this section for failure to possess a
certificate that the person charged produces in court a certificate issued to
that person that was valid on the date of the alleged offense". It is no defense
to a prosecution for anything else under the section. -/
def m (c : Case) : Bool :=
  c.classCFailureToPossess &&
    c.producedCertificate.any fun x => x.issuedToPerson && x.validOnOffenseDate

/-! ## 3. Statements and proofs -/

/-- Being 17 on a date is being born on or before the same calendar day 17 years
earlier. -/
theorem reached_iff_born_by (born on : Day) (h : 17 ≤ (Date.ofDay on).year) :
    reached 17 born on = (Date.ofDay born).le
      ⟨(Date.ofDay on).year - 17, (Date.ofDay on).month, (Date.ofDay on).day⟩ := by
  rw [Bool.eq_iff_iff, reached, Date.le_iff, Date.le_iff]
  dsimp only
  omega

/-- `Day`s are ordered as their years, months and days are, in the form `omega` reads. -/
theorem day_le_iff (a b : Day) : a ≤ b ↔ (Date.ofDay a).le (Date.ofDay b) = true := by
  rw [Date.ofDay_le_ofDay, decide_eq_true_eq]

/-- "Whichever is later" is the same as being 17 on either date. -/
theorem later_is_either (prog : Program) (p : Person) :
    dExempt1988 prog p = (reached 17 p.born sept1988 || reached 17 p.born prog.implemented) := by
  unfold dExempt1988 Day.later
  rw [Bool.eq_iff_iff]
  split <;> rename_i hle <;> rw [day_le_iff, Date.le_iff, sept1988_date] at hle <;>
    simp only [Bool.or_eq_true, reached, Date.le_iff, sept1988_date] at hle ⊢ <;> omega

/-- **The 1988 cutoff.** If the course was implemented on or before September 1,
1988, the age exemption reaches exactly those born on or before September 1, 1971. -/
theorem cutoff_1971 (prog : Program) (p : Person) (hi : prog.implemented ≤ sept1988) :
    dExempt1988 prog p = decide (p.born ≤ date 1971 9 1) := by
  have h71 : Date.ofDay (date 1971 9 1) = ⟨1971, 9, 1⟩ := by decide +kernel
  rw [later_is_either, Bool.eq_iff_iff, decide_eq_true_eq, day_le_iff, h71]
  rw [day_le_iff, Date.le_iff, sept1988_date] at hi
  simp only [Bool.or_eq_true, reached, Date.le_iff, sept1988_date] at hi ⊢
  omega

/-- A later implementation date never takes the age exemption away from anyone. -/
theorem later_implementation_widens (prog : Program) (d : Day) (p : Person)
    (hd : prog.implemented ≤ d) (hx : dExempt1988 prog p = true) :
    dExempt1988 { prog with implemented := d } p = true := by
  rw [later_is_either] at hx ⊢
  rw [day_le_iff] at hd
  simp only [Bool.or_eq_true] at hx ⊢
  rcases hx with hx | hx
  · exact Or.inl hx
  · right
    simp only [reached, Date.le_iff] at hx hd ⊢
    omega

/-- **The (n) exemptions reach persons too young for the 1988 exemption.** A
person born in 2000 is not exempt by age under a 1988 program, yet each of
(n)(1), (n)(2) and (n)(3) alone exempts such a person; and the age exemption
alone reaches someone with no service. (That the three (n) clauses are separate
facts is by construction; the legal content is that (n) is not limited by age.) -/
theorem exemptions_independent :
    let prog : Program := {}
    (∃ p : Person, dExempt1988 prog p ∧ ¬ n1 p ∧ ¬ n2 p ∧ ¬ n3 p) ∧
    (∃ p : Person, ¬ dExempt1988 prog p ∧ n1 p ∧ ¬ n2 p ∧ ¬ n3 p) ∧
    (∃ p : Person, ¬ dExempt1988 prog p ∧ ¬ n1 p ∧ n2 p ∧ ¬ n3 p) ∧
    (∃ p : Person, ¬ dExempt1988 prog p ∧ ¬ n1 p ∧ ¬ n2 p ∧ n3 p) :=
  ⟨⟨{ born := date 1960 1 1 }, by decide⟩,
   ⟨{ born := date 2000 1 1, activeDuty := true }, by decide⟩,
   ⟨{ born := date 2000 1 1, texasGuard := true }, by decide⟩,
   ⟨{ born := date 2000 1 1, peaceOfficerUnder := [3] }, by decide⟩⟩

/-- **Where (n)(3) stops.** A DPS trooper (art. 2A.001(4)) is exempt; a game
warden (a Parks and Wildlife officer, art. 2A.001(10)) is not, and neither is
a district attorney's investigator (art. 2A.001(5)), the first one past the line. -/
theorem n3_boundary :
    n3 { born := date 1990 1 1, peaceOfficerUnder := [4] } = true ∧
    n3 { born := date 1990 1 1, peaceOfficerUnder := [5] } = false ∧
    n3 { born := date 1990 1 1, peaceOfficerUnder := [10] } = false := by
  decide

/-- The companion exemption ends on the 17th birthday: the same youth, with the
same licensed adult, needs no certificate the day before and needs one that day. -/
example :
    let prog : Program := {}
    let p : Person := { born := date 2008 10 15 }
    let c : Option Companion := some ⟨40, true⟩
    dMustCarry prog p ⟨date 2025 10 14, .firearm, c⟩ = false ∧
    dMustCarry prog p ⟨date 2025 10 15, .firearm, c⟩ = true := by decide

/-- Under the choice in `dMustCarry`, a person of any age who cannot participate
and keeps the companion rule needs no certificate. -/
theorem companion_rule_kept_no_certificate (prog : Program) (p : Person) (h : Hunt)
    (hc : dCannotParticipate prog p h = true)
    (hw : dWeapon h.weapon = true) (hk : dCompanionRuleBroken prog p h = false) :
    dMustCarry prog p h = false := by
  cases hm : prog.mandatory
  · simp [dMustCarry, hm]
  cases hx : dExempt1988 prog p
  · simp only [dCompanionRuleBroken, hm, hw, hc, hx, Bool.not_false, Bool.true_and,
      Bool.and_true] at hk
    cases hco : h.companion with
    | none => simp [hco] at hk
    | some c =>
      simp only [hco, Bool.not_eq_false'] at hk
      simp only [dMustCarry, dCannotButAccompanied, hc, hco, Option.any_some, hk,
        Bool.and_true, Bool.not_true, Bool.and_false]
  · simp [dMustCarry, hx]

-- A person born in 2000 who does not meet the commission's "other requirements": no
-- certificate and no offense with a licensed adult; an offense alone.
example : j {} { born := date 2000 1 1, meetsOtherRequirements := false }
      ⟨date 2025 11 8, .firearm, some ⟨40, true⟩⟩ = false ∧
    j {} { born := date 2000 1 1, meetsOtherRequirements := false }
      ⟨date 2025 11 8, .firearm, none⟩ = true := by decide

/-- Without a mandatory program there is no minimum-age companion rule to break:
a child hunting alone with a rifle commits no offense under (j). -/
example : j { mandatory := false, minAge := some 9 } { born := date 2020 1 1 }
    ⟨date 2025 11 8, .firearm, none⟩ = false := by decide

/-- (a)(2) is closed: a crossbow is not "archery equipment", but (d) names it
separately; an air gun or other device is reached by neither. -/
theorem weapons_reached : a2 .crossbow = false ∧ dWeapon .crossbow = true ∧ dWeapon .other = false := by
  decide

/-- **The 10 days run from the offense, not the charge.** Under the choice in
`k` that a request is presented only once the person is charged, a person
charged after the last day of the 10-day period (the 10th day after the alleged
offense, or the next day that is not a weekend or holiday) cannot make a timely
(k) request. -/
theorem late_charge_forecloses_request (prog : Program) (c : Case) (holiday : Holidays)
    (hlate : extended holiday (c.offense.plus 10) < c.charged) : k prog c holiday = false := by
  unfold k
  cases hr : c.request with
  | none => simp
  | some r =>
    simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not, Day.le_def, Day.lt_def,
      Nat.not_le] at *
    omega

-- The 10th day after November 5, 2025 is Saturday the 15th: a request on Monday the
-- 17th is timely, one on the 18th is not, unless the 17th is a holiday.
example :
    let c : Case := { offense := date 2025 11 5, charged := date 2025 11 17,
                      request := some (date 2025 11 17) }
    k {} c = true ∧
    k {} { c with request := some (date 2025 11 18) } = false ∧
    k {} { c with request := some (date 2025 11 18) } (· == date 2025 11 17) = true := by decide

/-- **When the 90 days of (l) start matters.** Charged on the day of the offense,
November 8, 2025 (day 0); request on day 5, deferral on day 30, course
completed on day 60, evidence on day 100: dismissal if they run from the
deferral, not if from the request. -/
theorem ninety_day_start_matters :
    ∃ c : Case, lDismiss {} c = true ∧ lDismissFromRequest {} c = false :=
  ⟨{ offense := date 2025 11 8, charged := date 2025 11 8,
     request := some ((date 2025 11 8).plus 5), deferred := some ((date 2025 11 8).plus 30),
     completed := some ((date 2025 11 8).plus 60), evidence := some ((date 2025 11 8).plus 100),
     evidenceAccepted := true }, by decide⟩

/-- (l) asks for a course completed "after being charged": one finished the day
before the charge does not count, however timely the evidence; and the 90th day
after the deferral here is Sunday March 8, 2026, so evidence on Monday the 9th
(day 91) is in time and on Tuesday the 10th it is not. -/
example :
    let d := date 2025 11 8
    let c : Case := { offense := d, charged := d.plus 2, request := some (d.plus 5),
                      deferred := some (d.plus 30), completed := some (d.plus 60),
                      evidence := some (d.plus 120), evidenceAccepted := true }
    lDismiss {} c = true ∧
    lDismiss {} { c with completed := some (d.plus 1) } = false ∧
    lDismiss {} { c with evidence := some (d.plus 121) } = true ∧
    lDismiss {} { c with evidence := some (d.plus 122) } = false := by decide

/-- A later day never ends its extended period earlier. -/
theorem extended_mono (holiday : Holidays) {a b : Day} (h : a ≤ b) :
    extended holiday a ≤ extended holiday b := by
  have open_bound : ∀ (closed : Day → Bool) (n : Nat) (a b : Day), a ≤ b → closed b = false →
      a.rollPast closed n ≤ b := by
    intro closed n
    induction n with
    | zero => intro a b h _; exact h
    | succ n ih =>
      intro a b h hb
      simp only [LawCore.Day.rollPast]
      split
      · rename_i ha
        rcases Nat.eq_or_lt_of_le h with he | hl
        · rw [show a = b from congrArg LawCore.Day.mk he, hb] at ha
          exact absurd ha Bool.false_ne_true
        · exact ih (a.plus 1) b hl hb
      · exact h
  have mono : ∀ (closed : Day → Bool) (n : Nat) (a b : Day), a ≤ b →
      a.rollPast closed n ≤ b.rollPast closed n := by
    intro closed n
    induction n with
    | zero => intro a b h; exact h
    | succ n ih =>
      intro a b h
      cases hb : closed b with
      | false =>
        have : b.rollPast closed (n + 1) = b := by simp [LawCore.Day.rollPast, hb]
        rw [this]
        exact open_bound closed (n + 1) a b h hb
      | true =>
        cases ha : closed a with
        | false =>
          have : a.rollPast closed (n + 1) = a := by simp [LawCore.Day.rollPast, ha]
          rw [this]
          exact Nat.le_trans h (LawCore.Day.le_rollPast _ _ _)
        | true =>
          simp only [LawCore.Day.rollPast, ha, hb, ite_true]
          exact ih (a.plus 1) (b.plus 1) (Nat.succ_le_succ h)
  exact mono _ _ _ _ h

/-- Counting from the request is never more generous when the court defers on or
after the request. -/
theorem from_request_is_stricter (prog : Program) (c : Case) (r f : Day) (holiday : Holidays)
    (hr : c.request = some r) (hf : c.deferred = some f)
    (hord : r ≤ f) (h : lDismissFromRequest prog c holiday = true) :
    lDismiss prog c holiday = true := by
  unfold lDismissFromRequest at h
  unfold lDismiss
  rw [hr] at h
  rw [hf]
  cases he : c.evidence with
  | none => simp [he] at h
  | some d =>
    simp only [he, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
    have h90 : r.plus 90 ≤ f.plus 90 := Nat.add_le_add_right hord 90
    exact ⟨h.1, Nat.le_trans h.2 (extended_mono holiday h90)⟩

/-- The fee cap is exact to the cent. -/
example : e 15_00 = true ∧ e 15_01 = false := by decide

/-- The § 12.406 fine never exceeds the Penal Code's Class C maximum fine
(`maxFine .classC`, in dollars). -/
theorem fine_range (fine : Nat) (h : fineInRange fine = true) :
    fine ≤ maxFine .classC * 100 := by
  simp only [fineInRange, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2

/-- **The (m) defense needs no (k) request.** A person who never asked for the
course, so has no deferral and no dismissal under (l), still has the defense of
producing in court a certificate valid on the day of the offense. -/
theorem m_without_request :
    ∃ c : Case, m c = true ∧ k {} c = false ∧ lDismiss {} c = false :=
  ⟨{ offense := date 2025 11 8, charged := date 2025 11 8, producedCertificate := some {} },
    by decide⟩

/-- (m) asks for "a certificate issued to that person that was valid on the
date of the alleged offense": another person's certificate, or one not valid
that day, is no defense. -/
example :
    m { offense := date 2025 11 8, charged := date 2025 11 8,
        producedCertificate := some { issuedToPerson := false } } = false ∧
    m { offense := date 2025 11 8, charged := date 2025 11 8,
        producedCertificate := some { validOnOffenseDate := false } } = false := by decide

-- A good certificate is no (m) defense to a prosecution that is not for failure to possess one.
example : m { offense := date 2025 11 8, charged := date 2025 11 8,
              classCFailureToPossess := false, producedCertificate := some {} } = false := by decide

-- A deer hunter born 1980 with a rifle and no certificate, under a program implemented in 1988: an offense.
example : j {} { born := date 1980 5 1 } ⟨date 2025 11 8, .firearm, none⟩ = true := by decide
-- The same hunter, if an honorably discharged veteran: no offense.
example : j {} { born := date 1980 5 1, veteran := true } ⟨date 2025 11 8, .firearm, none⟩ = false := by
  decide
-- Born September 1, 1971: 17 on September 1, 1988, so exempt; one day later, not.
example : dExempt1988 {} { born := date 1971 9 1 } = true ∧
    dExempt1988 {} { born := date 1971 9 2 } = false := by decide
-- Offense and charge on November 8, 2025: a request on November 18 (day 10) is timely;
-- on November 19 it is not.
example :
    k {} { offense := date 2025 11 8, charged := date 2025 11 8,
           request := some (date 2025 11 18) } = true ∧
    k {} { offense := date 2025 11 8, charged := date 2025 11 8,
           request := some (date 2025 11 19) } = false := by decide
-- No (k) request where the commission has not required the certificate.
example : k { mandatory := false } { offense := date 2025 11 8, charged := date 2025 11 8,
                                     request := some (date 2025 11 11) } = false := by
  decide

def cites : List (Code × String) :=
  [(.PW, "62.014"), (.PW, "62.013"), (.PW, "12.406"), (.PW, "61.902"), (.CR, "2A.001"),
   (.PW, "1.002"), (.GV, "311.014"), (.GV, "311.021")]

#guard citesExist cites

/-! ### Questions for case law -/

namespace CaseLaw

/-- `reached`, and so `dExempt1988`, `cutoff_1971` and the under-17 rules. -/
def howAgeIsReckoned : OpenQuestion where
  sections := [(.PW, "62.014")]
  question := "Under § 62.014(d), is a person '17 years of age' on the 17th anniversary of birth, \
    or on the day before it as under the common-law rule (which would move the 1988 cutoff \
    birth date to September 2, 1971)?"
  assumed := "On the anniversary itself (`reached`); a February 29 birthday is reached on March 1."

/-- `k`, `late_charge_forecloses_request`. -/
def requestAfterCharge : OpenQuestion where
  sections := [(.PW, "62.014")]
  question := "§ 62.014(k) lets a person present a request 'if the person is charged'. Does a \
    request presented before the charge (for example at the stop, before a citation is filed) count?"
  assumed := "No: `k` counts only a request presented on or after the day of the charge."

/-- `lDefer`, `lDismiss`. -/
def lRefersToK : OpenQuestion where
  sections := [(.PW, "62.014")]
  question := "§ 62.014(l) applies to a person who 'requests a hunter safety training course as \
    provided by Subsection (d)', but (d) provides for no request by a charged person to a court \
    (its only 'request' is residents requesting a class in a county); the court request is in (k). \
    Does (l) mean the request under (k)?"
  assumed := "Yes: (l) is triggered by a timely (k) request (`lDefer`)."

/-- `lDismiss`, `ninety_day_start_matters`. -/
def ninetyDaysStart : OpenQuestion where
  sections := [(.PW, "62.014")]
  question := "Under § 62.014(l), do the 90 days to present evidence of completion run from the \
    request or from the court's deferral of proceedings?"
  assumed := "From the deferral (`lDismiss`), not the request (`lDismissFromRequest`)."

/-- `dUnder17WithAdult`, `dCompanionRuleBroken`, `dCannotButAccompanied`. -/
def withMeansAccompanied : OpenQuestion where
  sections := [(.PW, "62.014")]
  question := "In § 62.014(d), is 'hunting with' a licensed person 17 or older (the certification \
    exemption) the same as being 'accompanied by' one (the minimum-age rule)?"
  assumed := "Yes: both read the single fact `Hunt.companion`."

/-- `dMustCarry`, `j`, `companion_rule_kept_no_certificate`. -/
def accompaniedNeedsNoCertificate : OpenQuestion where
  sections := [(.PW, "62.014"), (.PW, "1.002"), (.GV, "311.021")]
  question := "§ 62.014(d) says persons who cannot participate in the program (minimum age or \
    other requirements) 'can only hunt ... if they are accompanied' by a licensed person 17 or \
    older. Must such a person who is so accompanied still possess a certificate under (d)?"
  assumed := "No: for a person 17 or older who cannot take the course, requiring its \
    certificate as well would leave that sentence permitting nothing, short of a comparable \
    course the commission accepts (`dMustCarry`)."

theorem accompaniedNeedsNoCertificate_settled : Settled accompaniedNeedsNoCertificate := sorry
theorem howAgeIsReckoned_settled : Settled howAgeIsReckoned := sorry
theorem requestAfterCharge_settled : Settled requestAfterCharge := sorry
theorem lRefersToK_settled : Settled lRefersToK := sorry
theorem ninetyDaysStart_settled : Settled ninetyDaysStart := sorry
theorem withMeansAccompanied_settled : Settled withMeansAccompanied := sorry

end CaseLaw

end TxLaw.Rules.PW.HunterEducation
