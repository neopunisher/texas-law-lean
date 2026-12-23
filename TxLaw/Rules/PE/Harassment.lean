import TxLaw.Rules.Core

/-!
# Penal Code § 42.07: harassment

From the official text, current through 2025 (last amended by Acts 2025, 89th
Leg., 2nd C.S., ch. 7 (H.B. 16), effective December 4, 2025). Offenses on or
after that day only.

**What turns on the words.** Every paragraph of (a), tracking included, needs the
"intent to harass, annoy, alarm, abuse, torment, or embarrass another"
(`no_intent_no_offense`). (a)(8), unlike (a)(7), excepts matters of public
concern.

**Modelled.** (a)(1)–(10), (b)(3) as a finding, (c), the presumption in (e), and
the increase of § 12.501 for retaliation against a public servant.

**Not modelled.** Whether a comment is obscene, a manner reasonably likely to
have the effect, or a matter one of public concern (findings); free-speech limits.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.Harassment

/-- What the actor did, with what each paragraph of (a) asks. -/
inductive Act where
  /-- "initiates communication and ... makes a comment, request, suggestion, or
  proposal that is obscene". (1) -/
  | obsceneCommunication (initiated obscene : Bool)
  /-- A threat "to inflict bodily injury on the person", the one receiving it,
  "reasonably likely to alarm". (2) -/
  | threatOfInjury (toRecipient likelyToAlarm : Bool)
  /-- A threat "to commit a felony against the person, a member of the person's
  family or household, or the person's property". (2) -/
  | threatOfFelony (againstRecipientFamilyHouseholdOrProperty likelyToAlarm : Bool)
  /-- A report of another's death or serious injury, known to be false, reasonably
  likely to alarm. (3) -/
  | falseReport (knownFalse likelyToAlarm : Bool)
  /-- Causing a telephone to ring repeatedly. (4) -/
  | repeatedRinging
  /-- "repeated telephone communications anonymously or in a manner reasonably
  likely to harass". (4) -/
  | repeatedCalls (anonymous likelyToHarass : Bool)
  /-- A call the actor "intentionally fails to hang up or disengage". (5) -/
  | failsToHangUp
  /-- "knowingly permits a telephone under the person's control to be used by
  another to commit an offense". (6) -/
  | permitsTelephoneUse (knowingly : Bool)
  /-- "sends repeated electronic communications in a manner reasonably likely" to
  harass or offend. (7) -/
  | repeatedElectronic (likelyToHarass : Bool)
  /-- Publishes repeated electronic communications on a website or social media,
  "reasonably likely to cause emotional distress, abuse, or torment". (8) -/
  | publishesOnline (likelyToDistressAbuseOrTorment publicConcern : Bool)
  /-- "tracks or monitors the personal property or motor vehicle of another",
  by application, device or following. (9) -/
  | tracks (effectiveConsent : Bool)
  /-- Obscene, intimidating or threatening calls or messages "from a temporary or
  disposable telephone number". (10) -/
  | disposableNumber (obsceneIntimidatingOrThreatening : Bool)
  deriving DecidableEq, Repr

/-- The paragraph of (a) an act meets, or `none`. **A choice:** causing repeated
ringing needs no anonymity or likely effect; see `CaseLaw.repeatedRinging`. -/
def paragraph : Act → Option Nat
  | .obsceneCommunication initiated obscene => if initiated && obscene then some 1 else none
  | .threatOfInjury recipient alarm => if recipient && alarm then some 2 else none
  | .threatOfFelony target alarm => if target && alarm then some 2 else none
  | .falseReport knownFalse alarm => if knownFalse && alarm then some 3 else none
  | .repeatedRinging => some 4
  | .repeatedCalls anonymous likely => if anonymous || likely then some 4 else none
  | .failsToHangUp => some 5
  | .permitsTelephoneUse knowingly => if knowingly then some 6 else none
  | .repeatedElectronic likely => if likely then some 7 else none
  | .publishesOnline distress publicConcern =>
    if distress && !publicConcern then some 8 else none
  | .tracks consent => if consent then none else some 9
  | .disposableNumber offensive => if offensive then some 10 else none

/-- Whom the offense was committed against. -/
structure Victim where
  /-- Age in whole years; `none` if it does not matter. (c)(1)(B)(i) -/
  age : Option Nat := none
  /-- The actor knows or reasonably should know the person is a utility employee
  or agent on duty. (c)(1)(C) -/
  utilityWorkerOnDuty : Bool := false
  knownCourtEmployee : Bool := false
  knownJudge : Bool := false
  deriving DecidableEq, Repr

structure Facts where
  acts : List Act
  /-- "with intent to harass, annoy, alarm, abuse, torment, or embarrass
  another". (a) -/
  intentToHarass : Bool := true
  /-- "previously been convicted under this section". (c)(1)(A) -/
  priorConviction : Bool := false
  /-- "with the intent that the child" commit suicide or engage in conduct causing
  serious bodily injury to the child. (c)(1)(B)(i) -/
  intentChildSelfHarm : Bool := false
  /-- "previously violated a temporary restraining order or injunction issued
  under Chapter 129A". (c)(1)(B)(ii) -/
  violatedChapter129AOrder : Bool := false
  /-- Against a known public servant or family member, or involving property the
  actor knows is a public servant's, "in retaliation for or on account of the
  service or status". § 12.501(b) -/
  retaliationForPublicService : Bool := false
  victim : Victim := {}
  deriving DecidableEq, Repr

/-- (c)(1)(B)(i): a child under 18, with that intent. -/
def childRule (f : Facts) : Bool := f.victim.age.any (· < 18) && f.intentChildSelfHarm

/-- (c): the grade of an offense under paragraph `n`. **A choice:** where more
than one rule is met, the highest governs; see `CaseLaw.highestGradeGoverns`. -/
def baseGrade (f : Facts) (n : Nat) : Grade :=
  if f.victim.knownJudge && f.priorConviction then .third
  else if f.victim.knownJudge || (f.victim.knownCourtEmployee && f.priorConviction) then
    .stateJail
  else if f.priorConviction || f.victim.knownCourtEmployee || f.victim.utilityWorkerOnDuty ||
      ((n == 7 || n == 8) && (childRule f || f.violatedChapter129AOrder)) then .classA
  else .classB

/-- The category whose punishment applies, with § 12.501. **A choice:** a Class A
offense stays Class A, with the 180-day minimum of § 12.501(d); see
`CaseLaw.classAIncrease`. -/
def grade (f : Facts) (n : Nat) : Grade :=
  if f.retaliationForPublicService && baseGrade f n != .classA then (baseGrade f n).next
  else baseGrade f n

/-- § 12.501(d): the least days of confinement. -/
def minJailDays (f : Facts) (n : Nat) : Nat :=
  if f.retaliationForPublicService && baseGrade f n == .classA then 180 else 0

/-- (a): each paragraph the acts meet, with its grade. -/
def offenses (f : Facts) : List (Nat × Grade) :=
  if f.intentToHarass then (f.acts.filterMap paragraph).map fun n => (n, grade f n) else []

/-- (e): for (a)(9), it "is presumed" there was no effective consent when an
application or order under Code of Criminal Procedure chapter 7B subchapter A or
art. 17.292, Family Code § 6.504 or title 4 subtitle B concerns the actor, or the
two are divorcing or divorced. The presumption is for the factfinder (§ 2.05). -/
def consentPresumedAbsent (listedOrderFiledOrIssued marriedWithPetitionFiled
    marriageDissolved : Bool) : Bool :=
  listedOrderFiledOrIssued || marriedWithPetitionFiled || marriageDissolved

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "42.07"), (.PE, "22.01"), (.CP, "27.001"), (.PE, "2.05"), (.PE, "12.501"),
   (.PE, "12.21"), (.PE, "12.22"), (.PE, "12.33"), (.PE, "12.34"), (.PE, "12.35")]

#guard citesExist cites

/-- **No paragraph applies without the intent to harass.** -/
theorem no_intent_no_offense (f : Facts) (h : f.intentToHarass = false) : offenses f = [] := by
  simp [offenses, h]

/-- **A prior conviction makes it at least Class A.** -/
theorem prior_is_at_least_class_A (f : Facts) (n : Nat) (h : f.priorConviction = true) :
    Grade.classA ≤ baseGrade f n := by
  unfold baseGrade
  simp only [h, Bool.and_true, Bool.true_or, ↓reduceIte]
  split
  · decide
  · split <;> decide

example : offenses { acts := [.repeatedElectronic true] } = [(7, .classB)] := by decide
/-- Posts about a public official's record are excepted from (8), not from (7). -/
example : offenses { acts := [.publishesOnline true true] } = [] := by decide
example : offenses { acts := [.tracks false] } = [(9, .classB)] := by decide
/-- A threat to punch the listener's brother threatens no injury to the listener. -/
example : offenses { acts := [.threatOfInjury false true] } = [] := by decide
example : offenses { acts := [.threatOfInjury true true], victim := { knownJudge := true } }
    = [(2, .stateJail)] := by decide
/-- The same threat to a judge over a ruling. -/
example : offenses {
    acts := [.threatOfInjury true true], victim := { knownJudge := true },
    retaliationForPublicService := true } = [(2, .third)] := by decide
/-- A threat to a city inspector over a citation: Class A punishment. -/
example : offenses { acts := [.threatOfInjury true true], retaliationForPublicService := true }
    = [(2, .classA)] := by decide
example : offenses {
    acts := [.threatOfInjury true true], priorConviction := true,
    victim := { knownJudge := true } } = [(2, .third)] := by decide
/-- The child rule raises (7) and (8) only. -/
example : offenses {
    acts := [.repeatedElectronic true, .failsToHangUp], intentChildSelfHarm := true,
    victim := { age := some 15 } } = [(7, .classA), (5, .classB)] := by decide

namespace CaseLaw

/-- `grade` for a Class A offense under § 12.501. -/
def classAIncrease : OpenQuestion where
  sections := [(.PE, "12.501"), (.PE, "42.07")]
  question := "§ 12.501(b) raises punishment to the next higher category and (d) gives a \
    Class A misdemeanor a 180-day minimum. Is a Class A offense also raised to a state jail \
    felony?"
  assumed := "No: it stays Class A with the minimum (`grade`, `minJailDays`). The case law \
    has not been searched for this block."

theorem classAIncrease_settled : Settled classAIncrease := sorry

/-- `paragraph` for `repeatedRinging`. -/
def repeatedRinging : OpenQuestion where
  sections := [(.PE, "42.07")]
  question := "§ 42.07(a)(4) reads 'causes the telephone of another to ring repeatedly or makes \
    repeated telephone communications anonymously or in a manner reasonably likely to harass'. \
    Do the last words qualify causing a telephone to ring repeatedly too?"
  assumed := "No: they qualify the repeated communications only (`paragraph`). The case law \
    has not been searched for this block."

theorem repeatedRinging_settled : Settled repeatedRinging := sorry

/-- `grade`. -/
def highestGradeGoverns : OpenQuestion where
  sections := [(.PE, "42.07")]
  question := "When facts meet more than one of § 42.07(c)(1)-(3), which grade is the offense?"
  assumed := "The highest one met (`grade`)."

theorem highestGradeGoverns_settled : Settled highestGradeGoverns := sorry

end CaseLaw

end TxLaw.Rules.PE.Harassment
