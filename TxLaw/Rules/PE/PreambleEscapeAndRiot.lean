import TxLaw.Rules.PE.Escape
import TxLaw.Rules.PE.RepeatFelonyOffenders

/-!
# Penal Code §§ 1.01, 12.44, 38.07, 42.02: short title, misdemeanor punishment for a state jail felony, permitting escape, riot

From the official text as downloaded (current through 2025). § 12.44 was last
amended effective 1 September 2005, § 38.07 effective 1 September 2007, §§ 1.01
and 42.02 effective 1 September 1994.

**Modelled.**
* § 1.01: the short title.
* § 12.44(a): when a court may punish a state jail felony with Class A
  confinement, the confinement and fine that then apply, and the grade the
  conviction keeps. § 12.44(b): prosecution as a Class A misdemeanor. Whether
  punishment is already raised above state jail level under §§ 12.35(c), 12.42
  or 12.425 is computed by `PE.RepeatFelonyOffenders.punishment`.
* § 38.07(a)–(f), with "escape" and "custody" of § 38.01(1)–(2) (the departures
  are `PE.Escape.Departure`), the facilities of § 1.07(a)(14) and (45) and
  Family Code § 51.02(13)–(14), and § 38.08 (unlawful custody is no defense).
* § 42.02(a)–(f).

**Not modelled.** The text in force before the dates above: an offense committed
before an amendment took effect may fall under the former text, and the
amending Acts' transition sections were not read. Findings the text leaves to
the factfinder: the factors and "ends of justice" of § 12.44(a); whether a
restraint is of one of the kinds in § 38.01(1); whether a commitment is one
"under Subtitle C, Title 7, Health and Safety Code" or "under Chapter 462";
whether the dangers and obstructions of § 42.02(a) occurred and whether an
offense "should have been anticipated". The burden of proof on the § 42.02(c)
defense (§ 2.03). Attempt and party liability. Community supervision and
deferred adjudication after § 12.44. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.PreambleEscapeAndRiot

/-! ## § 1.01: short title -/

/-- § 1.01: "This code shall be known and may be cited as the Penal Code." -/
def shortTitle : String := "Penal Code"

#guard shortTitle == "Penal Code"

/-! ## § 12.44: state jail felony punished or prosecuted as a misdemeanor -/

/-- What § 12.44(a) asks. `felony` is what is shown on the trial, as §§ 12.35,
12.42 and 12.425 read it; its `grade` is the category of the offense of
conviction. -/
structure Sentencing where
  felony : RepeatFelonyOffenders.Facts := { grade := .stateJail }
  /-- Punishment is shown to be raised under some other provision (§ 12.47,
  § 12.50 …), which `RepeatFelonyOffenders.punishment` does not read. -/
  raisedElsewhere : Bool := false
  /-- The court considered "the gravity and circumstances of the felony
  committed". -/
  consideredGravityAndCircumstances : Bool := true
  /-- The court considered "the history, character, and rehabilitative needs of
  the defendant". -/
  consideredDefendant : Bool := true
  /-- "the court finds that such punishment would best serve the ends of
  justice". -/
  findsBestServesJustice : Bool := true
  deriving DecidableEq, Repr

/-- The punishment is still that of a state jail felony: nothing raises it.
**A choice:** § 12.44(a) is not open where another provision says the defendant
"shall be punished" at a higher level (§ 12.35(c), § 12.425). The words of (a)
reach any defendant "convicted of a state jail felony"; see
`CaseLaw.reductionWhenRaised`. -/
def notRaised (s : Sentencing) : Bool :=
  decide (RepeatFelonyOffenders.punishment s.felony = .forGrade .stateJail) && !s.raisedElsewhere

/-- § 12.44(a): "A court may punish a defendant who is convicted of a state jail
felony by imposing the confinement permissible as punishment for a Class A
misdemeanor if, after considering the gravity and circumstances of the felony
committed and the history, character, and rehabilitative needs of the defendant,
the court finds that such punishment would best serve the ends of justice."
`true`: the court may; the word is "may", so it need not. -/
def a1244 (s : Sentencing) : Bool :=
  s.felony.grade == .stateJail && notRaised s && s.consideredGravityAndCircumstances &&
    s.consideredDefendant && s.findsBestServesJustice

/-- The range of a sentence and the category the judgment records. Fines are in
dollars, as `maxFine` states them. -/
structure Range where
  conviction : Grade
  shortest : Term
  longest : Term
  maxFineDollars : Nat
  deriving DecidableEq, Repr

/-- The range for a state jail felony with nothing raising it: § 12.35(a)–(b). -/
def stateJailRange : Range :=
  ⟨.stateJail, minConfinement .stateJail, maxConfinement .stateJail, maxFine .stateJail⟩

/-- The range when the court acts under § 12.44(a): "the confinement permissible
as punishment for a Class A misdemeanor" (§ 12.21(2): "not to exceed one
year", no minimum). The conviction stays a state jail felony
(`CaseLaw.reducedConvictionStaysStateJail_ruling`).
**A choice:** (a) speaks only of confinement, so the fine is still § 12.35(b)'s,
not § 12.21(1)'s; see `CaseLaw.fineUnderA`. -/
def reducedRange : Range :=
  ⟨.stateJail, minConfinement .classA, maxConfinement .classA, maxFine .stateJail⟩

#guard reducedRange == ⟨.stateJail, .none, .years 1, 10_000⟩
#guard stateJailRange == ⟨.stateJail, .days 180, .years 2, 10_000⟩
#guard a1244 {}
#guard !a1244 { felony := { grade := .third } }
#guard !a1244 { findsBestServesJustice := false }
#guard !a1244 { consideredDefendant := false }
#guard !a1244 { consideredGravityAndCircumstances := false }
-- A deadly weapon: third degree punishment under § 12.35(c)(1).
#guard !a1244 { felony := { grade := .stateJail, deadlyWeapon := true } }
-- Two prior state jail felonies: third degree punishment under § 12.425(a).
#guard !a1244 { felony :=
  { grade := .stateJail, priors := [{ kind := .stateJail }, { kind := .stateJail }] } }
-- One prior state jail felony raises nothing.
#guard a1244 { felony := { grade := .stateJail, priors := [{ kind := .stateJail }] } }
#guard !a1244 { raisedElsewhere := true }

/-- § 12.44(b): "At the request of the prosecuting attorney, the court may
authorize the prosecuting attorney to prosecute a state jail felony as a Class A
misdemeanor." The result is the category prosecuted. No finding of the kind (a)
asks for is required. -/
def prosecutedAs (offense : Grade) (prosecutorRequested courtAuthorizes : Bool) : Grade :=
  if offense == .stateJail && prosecutorRequested && courtAuthorizes then .classA else offense

#guard prosecutedAs .stateJail true true == .classA
#guard prosecutedAs .stateJail false true == .stateJail   -- the court cannot do it unasked
#guard prosecutedAs .stateJail true false == .stateJail   -- "may": the court can refuse
#guard prosecutedAs .third true true == .third
#guard maxConfinement (prosecutedAs .stateJail true true) == .years 1
  && maxFine (prosecutedAs .stateJail true true) == 4_000

/-- The two routes of § 12.44. -/
inductive Route where
  /-- (a): convicted of the felony, confined as for a misdemeanor. -/
  | punishedUnderA
  /-- (b): prosecuted as a misdemeanor. -/
  | prosecutedUnderB
  deriving DecidableEq, Repr

/-- How a conviction by each route counts later under §§ 12.42 and 12.425: after
(a), as "a state jail felony punishable under Section 12.35(a)"
(`CaseLaw.reducedConvictionStaysStateJail_ruling`); after (b), not as a felony
conviction at all. -/
def countsLaterAs : Route → Option RepeatFelonyOffenders.PriorKind
  | .punishedUnderA => some .stateJail
  | .prosecutedUnderB => none

/-- § 12.44(a) is open only for a state jail felony: no third degree or higher
felony, and no misdemeanor. -/
theorem a_only_state_jail (s : Sentencing) (h : a1244 s = true) : s.felony.grade = .stateJail := by
  simp only [a1244, Bool.and_eq_true, beq_iff_eq] at h
  exact h.1.1.1.1

/-- (b) never raises a category and changes only a state jail felony. -/
theorem b_changes_only_state_jail (g : Grade) (r c : Bool) (h : g ≠ .stateJail) :
    prosecutedAs g r c = g := by
  simp [prosecutedAs, h]

/-- The two routes differ in what is left behind: (a) leaves a felony
conviction, (b) does not. -/
theorem routes_differ :
    reducedRange.conviction.isFelony = true ∧
      (prosecutedAs .stateJail true true).isFelony = false := by decide

/-! ## § 38.07: permitting or facilitating escape -/

/-- Whether a place is "designated by law for the confinement of a person
arrested for, charged with, or convicted of a criminal offense", § 1.07(a)(14),
and which kind it is. -/
inductive Designation where
  /-- (14)(A), (45)(A): "a municipal or county jail". -/
  | jail
  /-- (14)(B): "a confinement facility operated by the Texas Department of
  Criminal Justice". -/
  | tdcj
  /-- (14)(C): "a confinement facility operated under contract with any division
  of the Texas Department of Criminal Justice". -/
  | tdcjContract
  /-- (14)(D): "a community corrections facility operated by a community
  supervision and corrections department". -/
  | communityCorrections
  /-- Another place so designated: "The term includes". -/
  | otherByLaw
  | notDesignated
  deriving DecidableEq, Repr

structure Place where
  designation : Designation := .notDesignated
  /-- Family Code § 51.02(13), (14): "any public or private residential
  facility". -/
  residential : Bool := true
  /-- (13)(A), (14)(A): "includes construction fixtures designed to physically
  restrict the movements and activities of juveniles or other individuals held in
  lawful custody in the facility". -/
  restrictiveFixtures : Bool := false
  /-- (13)(B): "used for the placement of any juvenile who has been adjudicated
  as having committed an offense, any nonoffender, or any other individual
  convicted of a criminal offense". -/
  placesAdjudicatedOrConvicted : Bool := false
  /-- (14)(B): "used for the temporary placement of any juvenile who is accused of
  having committed an offense, any nonoffender, or any other individual accused
  of having committed a criminal offense". -/
  placesAccused : Bool := false
  deriving DecidableEq, Repr

/-- § 1.07(a)(14). -/
def byLaw (p : Place) : Bool := p.designation != .notDesignated

/-- Family Code § 51.02(13): "Secure correctional facility". -/
def familySecureCorrectional (p : Place) : Bool :=
  p.residential && p.restrictiveFixtures && p.placesAdjudicatedOrConvicted

/-- Family Code § 51.02(14): "Secure detention facility". -/
def familySecureDetention (p : Place) : Bool :=
  p.residential && p.restrictiveFixtures && p.placesAccused

/-- § 38.07(f): "correctional facility" means "(1) any place described by Section
1.07(a)(14); or (2) a 'secure correctional facility' or 'secure detention
facility' as those terms are defined by Section 51.02, Family Code." -/
def correctionalFacility (p : Place) : Bool :=
  byLaw p || familySecureCorrectional p || familySecureDetention p

/-- "secure correctional facility" in (d)(2) and (e)(2), by § 1.07(a)(45): "(A) a
municipal or county jail; or (B) a confinement facility operated by or under a
contract with any division of the Texas Department of Criminal Justice."
**A choice:** this Penal Code definition, not Family Code § 51.02(13), which
(f)(2) names only to define "correctional facility"; see
`CaseLaw.whichSecureCorrectionalFacility`. -/
def secureCorrectionalFacility (p : Place) : Bool :=
  p.designation == .jail || p.designation == .tdcj || p.designation == .tdcjContract

#guard correctionalFacility { designation := .jail }
#guard correctionalFacility { restrictiveFixtures := true, placesAccused := true }
#guard !correctionalFacility { restrictiveFixtures := true }
#guard !correctionalFacility { placesAccused := true }
#guard !familySecureDetention { residential := false, restrictiveFixtures := true, placesAccused := true }
#guard !secureCorrectionalFacility { designation := .communityCorrections }

/-- The restraint the person was under. § 38.01(1). -/
inductive Restraint where
  /-- "under arrest by a peace officer". -/
  | arrestByPeaceOfficer
  /-- "under restraint by a public servant pursuant to an order of a court of
  this state or another state of the United States". -/
  | publicServantUnderCourtOrder
  /-- "under restraint by an agent or employee of a facility that is operated by
  or under contract with the United States and that confines persons arrested
  for, charged with, or convicted of criminal offenses". -/
  | federalFacility
  | other
  deriving DecidableEq, Repr

/-- § 38.01(1): "Custody". -/
def inCustody : Restraint → Bool
  | .arrestByPeaceOfficer | .publicServantUnderCourtOrder | .federalFacility => true
  | .other => false

/-- What (b) asks the custody to be "pursuant to". -/
inductive Basis where
  /-- (b)(1): "an allegation or adjudication of delinquency". -/
  | delinquency
  /-- (b)(2): "involuntary commitment for mental illness under Subtitle C, Title
  7, Health and Safety Code". -/
  | mentalIllnessCommitment
  /-- (b)(2): "or for chemical dependency under Chapter 462, Health and Safety
  Code". -/
  | chemicalDependencyCommitment
  /-- Anything else, such as an arrest, charge or conviction. -/
  | other
  deriving DecidableEq, Repr

def Basis.withinB : Basis → Bool
  | .delinquency | .mentalIllnessCommitment | .chemicalDependencyCommitment => true
  | .other => false

structure EscapeFacts where
  /-- The facility the actor is "an official or employee of", if any. (a) -/
  actorWorksAt : Option Place := none
  /-- The actor's mental state as to what the actor did: "knowingly". -/
  mental : Culpability := .knowing
  /-- "permits" (in (a) only). -/
  permitted : Bool := false
  /-- "facilitates" (in (a) and (b)). -/
  facilitated : Bool := false
  /-- "causes" (in (b) only). -/
  caused : Bool := false
  restraint : Restraint := .arrestByPeaceOfficer
  basis : Basis := .other
  /-- How the person left, § 38.01(2). -/
  departure : Escape.Departure := .unauthorized
  /-- No definition reads it: § 38.08, "It is no defense to prosecution under
  Section 38.06 or 38.07 that the custody was unlawful." -/
  custodyLawful : Bool := true
  /-- The most serious offense, among those the custody rests on, that the person
  "was under arrest for" or "charged with". (d)(1) -/
  arrestedOrChargedFor : Option Escape.Level := none
  /-- The most serious offense, among those the custody rests on, that the person
  was "convicted of". A juvenile adjudication is not entered here: Family Code
  § 51.13(a) says it "is not a conviction of crime", with exceptions that do not
  reach § 38.07. (d)(1)–(2), (e)(2) -/
  convictedOf : Option Escape.Level := none
  /-- Where the person "was confined ... after" that conviction, if anywhere.
  (d)(2), (e)(2) -/
  confinedAfterConviction : Option Place := none
  /-- The person has a felony conviction that the custody does not rest on. No
  definition reads it: a choice for (d)(1), (d)(2) and (e)(2) alike
  (`CaseLaw.whichFelony`). -/
  unrelatedPriorFelony : Bool := false
  /-- Where the person was confined after that other felony conviction, if
  anywhere. No definition reads it either (`CaseLaw.whichFelony`). -/
  confinedAfterUnrelatedFelony : Option Place := none
  /-- "the actor ... used or threatened to use a deadly weapon to effect the
  escape". (e)(1) -/
  actorUsedWeapon : Bool := false
  /-- "... or the person in custody used or threatened to use a deadly weapon to
  effect the escape". (e)(1) -/
  personUsedWeapon : Bool := false
  deriving DecidableEq, Repr

/-- § 38.07(a): "An official or employee of a correctional facility commits an
offense if he knowingly permits or facilitates the escape of a person in
custody." The words do not require that the person was held at the actor's own
facility. -/
def a3807 (f : EscapeFacts) : Bool :=
  f.actorWorksAt.any correctionalFacility && f.mental.proves .knowing &&
    (f.permitted || f.facilitated) && inCustody f.restraint && f.departure.isEscape

/-- § 38.07(b): "A person commits an offense if he knowingly causes or
facilitates the escape of one who is in custody pursuant to" (1) or (2). -/
def b3807 (f : EscapeFacts) : Bool :=
  f.mental.proves .knowing && (f.caused || f.facilitated) && inCustody f.restraint &&
    f.basis.withinB && f.departure.isEscape

/-- (d)(1): "was under arrest for, charged with, or convicted of a felony".
**A choice:** a felony the custody rests on, not any felony in the person's
past; see `CaseLaw.whichFelony`. -/
def d1 (f : EscapeFacts) : Bool :=
  f.arrestedOrChargedFor == some .felony || f.convictedOf == some .felony

/-- (d)(2): "was confined in a correctional facility other than a secure
correctional facility after conviction of a felony".
**A choice:** the confinement that the present custody rests on. The words do not
say so; see `CaseLaw.whichFelony`. -/
def d2 (f : EscapeFacts) : Bool :=
  f.convictedOf == some .felony &&
    f.confinedAfterConviction.any (fun p => correctionalFacility p && !secureCorrectionalFacility p)

def d3807 (f : EscapeFacts) : Bool := d1 f || d2 f

/-- (e)(1): "the actor or the person in custody used or threatened to use a
deadly weapon to effect the escape". -/
def e1 (f : EscapeFacts) : Bool := f.actorUsedWeapon || f.personUsedWeapon

/-- (e)(2): "the person in custody was confined in a secure correctional facility
after conviction of a felony".
**A choice:** as in (d)(2), only the confinement the present custody rests on; a
confinement served for an earlier, unrelated felony is not counted, though the
words could take it in (`CaseLaw.whichFelony`). -/
def e2 (f : EscapeFacts) : Bool :=
  f.convictedOf == some .felony && f.confinedAfterConviction.any secureCorrectionalFacility

def e3807 (f : EscapeFacts) : Bool := e1 f || e2 f

/-- (c)–(e). `none` when neither (a) nor (b) is met. (c): "Except as provided in
Subsections (d) and (e), an offense under this section is a Class A
misdemeanor."
**A choice:** where (d) and (e) are both met, (e) governs; see
`CaseLaw.highestGradeGoverns`. -/
def grade3807 (f : EscapeFacts) : Option Grade :=
  if a3807 f || b3807 f then
    some (if e3807 f then .second else if d3807 f then .third else .classA)
  else none

private def jail : Place := { designation := .jail }
private def corrections : Place := { designation := .communityCorrections }

-- A jailer who lets a misdemeanor arrestee walk out.
#guard grade3807
  { actorWorksAt := some jail, permitted := true,
    arrestedOrChargedFor := some .misdemeanor } == some .classA
-- Held now for a misdemeanor, earlier confined by the Department of Criminal
-- Justice for another felony: Class A on the reading taken, though the words of
-- (e)(2) would allow second degree (`CaseLaw.whichFelony`).
#guard grade3807
  { actorWorksAt := some jail, facilitated := true,
    arrestedOrChargedFor := some .misdemeanor, unrelatedPriorFelony := true,
    confinedAfterUnrelatedFelony := some { designation := .tdcj } } == some .classA
-- A stranger who only "permits" commits nothing here.
#guard grade3807 { permitted := true, basis := .delinquency } == none
-- A jailer who only "causes" is not within (a), and this is not (b) custody.
#guard grade3807 { actorWorksAt := some jail, caused := true } == none
#guard grade3807
  { caused := true, basis := .mentalIllnessCommitment,
    restraint := .publicServantUnderCourtOrder } == some .classA
#guard grade3807
  { facilitated := true, basis := .chemicalDependencyCommitment,
    restraint := .publicServantUnderCourtOrder } == some .classA
-- (b) does not reach an ordinary arrestee: a stranger's help is not this offense.
#guard grade3807 { facilitated := true, arrestedOrChargedFor := some .felony } == none
#guard grade3807
  { actorWorksAt := some jail, facilitated := true,
    arrestedOrChargedFor := some .felony } == some .third
#guard grade3807
  { actorWorksAt := some jail, facilitated := true, convictedOf := some .felony,
    confinedAfterConviction := some corrections } == some .third
#guard grade3807
  { actorWorksAt := some jail, facilitated := true, convictedOf := some .felony,
    confinedAfterConviction := some jail } == some .second
#guard grade3807
  { actorWorksAt := some jail, facilitated := true,
    personUsedWeapon := true } == some .second
#guard grade3807 { actorWorksAt := some jail, facilitated := true, mental := .reckless } == none
#guard grade3807 { actorWorksAt := some jail, facilitated := true, restraint := .other } == none
#guard grade3807
  { actorWorksAt := some jail, facilitated := true,
    departure := .supervisionViolation } == none
#guard grade3807
  { actorWorksAt := some jail, facilitated := true,
    departure := .failureToReturn } == some .classA

/-- § 38.08: unlawful custody is no defense. -/
theorem lawfulness_of_custody_irrelevant (f : EscapeFacts) (x : Bool) :
    grade3807 { f with custodyLawful := x } = grade3807 f := rfl

/-- **(d)(2) adds nothing to (d)(1)**, when "felony" is read alike in both:
whoever was confined "after conviction of a felony" was "convicted of a
felony". -/
theorem d2_adds_nothing (f : EscapeFacts) (h : d2 f = true) : d1 f = true := by
  simp only [d2, Bool.and_eq_true] at h
  simp [d1, h.1]

/-- Permitting an escape, with nothing more, is an offense only for an official
or employee of a correctional facility. -/
theorem permitting_alone_needs_an_official (f : EscapeFacts) (hw : f.actorWorksAt = none)
    (hf : f.facilitated = false) (hc : f.caused = false) : grade3807 f = none := by
  simp [grade3807, a3807, b3807, hw, hf, hc]

/-- A deadly weapon, the actor's or the prisoner's, makes it second degree,
whatever the person was held for. -/
theorem weapon_is_second_degree (f : EscapeFacts) (h : (a3807 f || b3807 f) = true)
    (hw : e1 f = true) : grade3807 f = some .second := by
  simp [grade3807, h, e3807, hw]

/-- The grade runs from Class A to second degree. -/
theorem grade3807_range (f : EscapeFacts) (g : Grade) (h : grade3807 f = some g) :
    g = .classA ∨ g = .third ∨ g = .second := by
  unfold grade3807 at h
  split at h
  · injection h with h
    subst h
    split
    · exact .inr (.inr rfl)
    · split
      · exact .inr (.inl rfl)
      · exact .inl rfl
  · exact absurd h (by simp)

/-- The two readings of "secure correctional facility" part ways: a community
corrections facility with locks that holds convicted people is one under Family
Code § 51.02(13) and not under § 1.07(a)(45). -/
theorem secure_definitions_diverge :
    ∃ p : Place, familySecureCorrectional p = true ∧ secureCorrectionalFacility p = false :=
  ⟨{ designation := .communityCorrections, restrictiveFixtures := true,
     placesAdjudicatedOrConvicted := true }, by decide⟩

/-- The readings of `CaseLaw.whichFelony` part ways: an offense graded Class A
here although the person in custody was once confined in a secure correctional
facility after conviction of a felony. -/
theorem prior_confinement_readings_diverge :
    ∃ f : EscapeFacts, grade3807 f = some .classA ∧
      f.unrelatedPriorFelony = true ∧
      f.confinedAfterUnrelatedFelony.any secureCorrectionalFacility = true :=
  ⟨{ actorWorksAt := some { designation := .jail }, facilitated := true,
     arrestedOrChargedFor := some .misdemeanor, unrelatedPriorFelony := true,
     confinedAfterUnrelatedFelony := some { designation := .tdcj } }, by decide⟩

/-! ## § 42.02: riot -/

/-- (a)(3): how the right was affected. -/
inductive Means where
  | force | threatOfForce | physicalAction
  /-- Words or conduct that is none of the three. -/
  | other
  deriving DecidableEq, Repr

/-- An offense committed during the riot, for (f). -/
structure Committed where
  grade : Grade
  /-- "committed by anyone engaged in the riot". -/
  byOneEngaged : Bool := true
  /-- (f)(1): "in the furtherance of the purpose of the assembly". -/
  inFurtherance : Bool := false
  /-- (f)(2): "an offense which should have been anticipated as a result of the
  assembly". -/
  shouldHaveBeenAnticipated : Bool := false
  deriving DecidableEq, Repr

/-- What became of another party to the riot, (d). -/
inductive OtherParty where
  | acquitted
  /-- "has not been arrested, prosecuted, or convicted". -/
  | notArrestedProsecutedOrConvicted
  /-- "convicted of a different offense or of a different type or class of
  offense". -/
  | convictedOfDifferent
  | immune
  | convictedSame
  deriving DecidableEq, Repr

structure RiotFacts where
  /-- The number of persons assembled, the actor included. -/
  persons : Nat
  /-- (a)(1): the conduct "creates an immediate danger of damage to property or
  injury to persons". -/
  immediateDanger : Bool := false
  /-- (a)(2): it "substantially obstructs law enforcement or other governmental
  functions or services". -/
  substantiallyObstructs : Bool := false
  /-- (a)(3): it "deprives any person of a legal right". -/
  deprivesRight : Bool := false
  /-- (a)(3): or "disturbs any person in the enjoyment of a legal right". -/
  disturbsEnjoyment : Bool := false
  /-- (a)(3): by what means. -/
  means : Means := .other
  /-- (b): the actor "participates in a riot". -/
  participated : Bool := true
  /-- (b): "knowingly". -/
  mental : Culpability := .knowing
  /-- (c): "the assembly was at first lawful". -/
  atFirstLawful : Bool := false
  /-- (c): "one of those assembled manifested an intent to engage in conduct
  enumerated in Subsection (a)". -/
  intentManifested : Bool := false
  /-- (c): "when" that happened, "the actor retired from the assembly". How soon
  "when" is, the text does not say; a finding. -/
  retiredWhenManifested : Bool := false
  /-- (d): what became of the other parties. No definition reads it. -/
  others : List OtherParty := []
  /-- (f): other offenses committed. -/
  committed : List Committed := []
  deriving DecidableEq, Repr

/-- (a)(3): "by force, threat of force, or physical action deprives any person of
a legal right or disturbs any person in the enjoyment of a legal right". -/
def a3 (f : RiotFacts) : Bool := (f.deprivesRight || f.disturbsEnjoyment) && f.means != .other

/-- (a): "'riot' means the assemblage of seven or more persons resulting in
conduct which" (1), (2) "or" (3). -/
def isRiot (f : RiotFacts) : Bool :=
  decide (7 ≤ f.persons) && (f.immediateDanger || f.substantiallyObstructs || a3 f)

/-- (b): "A person commits an offense if he knowingly participates in a riot." -/
def b4202 (f : RiotFacts) : Bool := isRiot f && f.participated && f.mental.proves .knowing

/-- (c): the defense of retiring from an assembly that "was at first lawful". -/
def c4202 (f : RiotFacts) : Bool :=
  f.atFirstLawful && f.intentManifested && f.retiredWhenManifested

/-- (f): an offense "of a higher grade" than the riot's Class B, "committed by
anyone engaged in the riot", that was (1) "in the furtherance of the purpose of
the assembly" or (2) one "which should have been anticipated". "The offense" in
"if the offense was" is read as that other offense. -/
def raises (o : Committed) : Bool :=
  o.byOneEngaged && decide (Grade.classB.rank < o.grade.rank) &&
    (o.inFurtherance || o.shouldHaveBeenAnticipated)

def higher (g h : Grade) : Grade := if g.rank ≤ h.rank then h else g

/-- (e)–(f): "Except as provided in Subsection (f), an offense under this section
is a Class B misdemeanor." (f): "the same classification as any offense of a
higher grade" that qualifies.
**A choice:** where several qualify, the highest; see
`CaseLaw.severalHigherOffenses`. -/
def classification (os : List Committed) : Grade :=
  (os.filter raises).foldl (fun g o => higher g o.grade) .classB

/-- The offense and its classification; `none` when (b) is not met or (c)
applies. (d): what became of others plays no part. -/
def grade4202 (f : RiotFacts) : Option Grade :=
  if b4202 f && !c4202 f then some (classification f.committed) else none

#guard grade4202 { persons := 7, immediateDanger := true } == some .classB
#guard grade4202 { persons := 6, immediateDanger := true } == none
#guard grade4202 { persons := 20 } == none
#guard grade4202 { persons := 7, substantiallyObstructs := true } == some .classB
#guard grade4202 { persons := 7, disturbsEnjoyment := true, means := .threatOfForce } == some .classB
#guard grade4202 { persons := 7, deprivesRight := true, means := .physicalAction } == some .classB
#guard grade4202 { persons := 7, deprivesRight := true, means := .other } == none
#guard grade4202 { persons := 7, immediateDanger := true, participated := false } == none
#guard grade4202 { persons := 7, immediateDanger := true, mental := .reckless } == none
#guard grade4202
  { persons := 7, immediateDanger := true, atFirstLawful := true,
    intentManifested := true, retiredWhenManifested := true } == none
#guard grade4202
  { persons := 7, immediateDanger := true, intentManifested := true,
    retiredWhenManifested := true } == some .classB   -- never lawful: no defense
#guard grade4202
  { persons := 7, immediateDanger := true,
    committed := [⟨.second, true, true, false⟩] } == some .second
#guard grade4202
  { persons := 7, immediateDanger := true,
    committed := [⟨.classA, true, false, true⟩, ⟨.third, true, true, false⟩] } == some .third
#guard grade4202
  { persons := 7, immediateDanger := true,
    committed := [⟨.first, false, true, true⟩] } == some .classB   -- not one engaged in the riot
#guard grade4202
  { persons := 7, immediateDanger := true,
    committed := [⟨.first, true, false, false⟩] } == some .classB  -- neither (f)(1) nor (f)(2)
#guard grade4202
  { persons := 7, immediateDanger := true,
    committed := [⟨.classC, true, true, true⟩] } == some .classB   -- not a higher grade
#guard grade4202
  { persons := 7, immediateDanger := true,
    committed := [⟨.capital, true, true, false⟩] } == some .capital

/-- (a): fewer than seven is never a riot, whatever they do. -/
theorem fewer_than_seven_no_riot (f : RiotFacts) (h : f.persons < 7) : grade4202 f = none := by
  have : ¬ 7 ≤ f.persons := Nat.not_le.mpr h
  simp [grade4202, b4202, isRiot, this]

/-- (d): what became of the other parties changes nothing. -/
theorem others_irrelevant (f : RiotFacts) (l : List OtherParty) :
    grade4202 { f with others := l } = grade4202 f := rfl

theorem le_higher_left (g h : Grade) : g.rank ≤ (higher g h).rank := by
  unfold higher; split <;> omega

theorem le_higher_right (g h : Grade) : h.rank ≤ (higher g h).rank := by
  unfold higher; split <;> omega

theorem le_foldl_higher (l : List Committed) (g : Grade) :
    g.rank ≤ (l.foldl (fun g o => higher g o.grade) g).rank := by
  induction l generalizing g with
  | nil => exact Nat.le_refl _
  | cons o t ih => exact Nat.le_trans (le_higher_left _ _) (ih _)

theorem mem_le_foldl_higher (l : List Committed) (g : Grade) (o : Committed) (h : o ∈ l) :
    o.grade.rank ≤ (l.foldl (fun g o => higher g o.grade) g).rank := by
  induction l generalizing g with
  | nil => exact absurd h List.not_mem_nil
  | cons x t ih =>
    rcases List.mem_cons.mp h with rfl | h
    · exact Nat.le_trans (le_higher_right _ _) (le_foldl_higher _ _)
    · exact ih _ h

/-- (e)–(f): a riot offense is never below Class B. -/
theorem riot_at_least_class_B (os : List Committed) :
    Grade.classB.rank ≤ (classification os).rank :=
  le_foldl_higher _ _

/-- (f): it is never below any offense that qualifies. -/
theorem riot_at_least_each_qualifying (os : List Committed) (o : Committed) (h : o ∈ os)
    (hr : raises o = true) : o.grade.rank ≤ (classification os).rank :=
  mem_le_foldl_higher _ _ o (List.mem_filter.mpr ⟨h, hr⟩)

/-- (e): with nothing that qualifies, it is Class B. -/
theorem riot_class_B_otherwise (os : List Committed) (h : ∀ o ∈ os, raises o = false) :
    classification os = .classB := by
  have : os.filter raises = [] := List.filter_eq_nil_iff.mpr (fun o ho => by simp [h o ho])
  simp [classification, this]

/-! ## Sections read -/

def cites : List (Code × String) :=
  [(.PE, "1.01"), (.PE, "1.07"), (.PE, "12.04"), (.PE, "12.21"), (.PE, "12.35"), (.PE, "12.42"),
   (.PE, "12.425"), (.PE, "12.44"), (.PE, "38.01"), (.PE, "38.07"), (.PE, "38.08"), (.PE, "42.02"),
   (.FA, "51.02"), (.FA, "51.13")]

#guard citesExist cites

/-! ## Questions only case law can settle -/

namespace CaseLaw

/-- `countsLaterAs` and `reducedRange` keep the felony. -/
def reducedConvictionStaysStateJail : OpenQuestion where
  sections := [(.PE, "12.44"), (.PE, "12.42")]
  question := "After a court punishes a state jail felony with misdemeanor confinement under \
    § 12.44(a), is the conviction still a state jail felony punishable under § 12.35(a) when it is \
    later offered for enhancement, or a misdemeanor?"
  assumed := "Still a state jail felony: the conviction, not the punishment, controls \
    (`countsLaterAs`)."

def reducedConvictionStaysStateJail_ruling : Ruling reducedConvictionStaysStateJail where
  citation := "Fite v. State, 60 S.W.3d 314, 319-20 (Tex. App.—Houston [14th Dist.] 2001)"
  opinion := 1881974
  court := .appeals
  words := "We conclude the conviction, not the punishment, likewise controls the determination \
    whether enhancement is barred. Since appellant’s prior conviction was a 12.35(a) state jail \
    felony, enhancement is barred by section 12.42(e)."
  holding := "A state jail felony punished under § 12.44(a) is still a § 12.35(a) state jail \
    felony, so the bar on enhancing with such a felony applies to it."
  changed := false
  currency := "§ 12.44(a) reads as the opinion quotes it. Former § 12.42(e) barred a previous \
    conviction for a state jail felony 'punished under Section 12.35(a)' (the opinion's footnote \
    3). The bar is now written into § 12.42(a)-(d) as 'punishable under Section 12.35(a)', which \
    for this question reaches at least as far as the former words."

/-- `notRaised`: § 12.44(a) gives way to a provision that raises the punishment. -/
def reductionWhenRaised : OpenQuestion where
  sections := [(.PE, "12.44"), (.PE, "12.35"), (.PE, "12.425")]
  question := "May a court punish with Class A confinement under § 12.44(a) when the state jail \
    felony 'shall be punished' as a higher degree under § 12.35(c) or § 12.425? (State v. Allen, \
    865 S.W.2d 472 (Tex. Crim. App. 1993), said no under the former § 12.44(a), for third degree \
    felonies, and the former § 12.42(d); both have been rewritten.)"
  assumed := "No: the mandatory provision controls (`notRaised`)."

theorem reductionWhenRaised_settled : Settled reductionWhenRaised := sorry

/-- `reducedRange` keeps the state jail fine. -/
def fineUnderA : OpenQuestion where
  sections := [(.PE, "12.44"), (.PE, "12.35"), (.PE, "12.21")]
  question := "§ 12.44(a) speaks of 'the confinement permissible as punishment for a Class A \
    misdemeanor'. Is the fine then still up to $10,000 under § 12.35(b), or limited to the \
    $4,000 of a Class A misdemeanor?"
  assumed := "Still § 12.35(b)'s: (a) changes only the confinement (`reducedRange`)."

def fineUnderA_statute : StatuteAnswer fineUnderA where
  citation := "Tex. Penal Code § 12.44(a); see § 12.35(b)"
  code := .PE
  sect := "12.44"
  words := "by imposing the confinement permissible as punishment for a Class A misdemeanor"
  holding := "§ 12.44(a) borrows only the Class A 'confinement', not its fine. The defendant is still \
    convicted of a state jail felony, and § 12.35(b) allows any individual adjudged guilty of \
    one to be fined up to $10,000 in addition to confinement. The heading's 'misdemeanor \
    punishment' cannot enlarge the text (Gov't Code § 311.024, applied by Penal Code § \
    1.05(b))."
  changed := false

/-- `secureCorrectionalFacility` takes the Penal Code's definition. -/
def whichSecureCorrectionalFacility : OpenQuestion where
  sections := [(.PE, "38.07"), (.PE, "1.07"), (.FA, "51.02")]
  question := "In § 38.07(d)(2) and (e)(2), does 'secure correctional facility' have the meaning \
    of Penal Code § 1.07(a)(45) or of Family Code § 51.02(13), which § 38.07(f)(2) names in \
    defining 'correctional facility'?"
  assumed := "§ 1.07(a)(45): a jail, or a facility of or under contract with the Department of \
    Criminal Justice (`secureCorrectionalFacility`)."

theorem whichSecureCorrectionalFacility_settled : Settled whichSecureCorrectionalFacility := sorry

/-- `d1`, `d2` and `e2` count only a felony the custody rests on. -/
def whichFelony : OpenQuestion where
  sections := [(.PE, "38.07")]
  question := "§ 38.07(d)(1) asks whether the person in custody 'was under arrest for, charged \
    with, or convicted of a felony', and (d)(2) and (e)(2) whether the person 'was confined' in a \
    correctional facility 'after conviction of a felony'. Does a past felony conviction, or a \
    confinement after it, count when the present custody is for something else? On (e)(2) the \
    answer moves the offense between a Class A misdemeanor and a second degree felony."
  assumed := "No: only a felony, and a confinement, that the custody rests on \
    (`unrelatedPriorFelony` and `confinedAfterUnrelatedFelony` are not read)."

theorem whichFelony_settled : Settled whichFelony := sorry

/-- `grade3807` takes (e) over (d). -/
def highestGradeGoverns : OpenQuestion where
  sections := [(.PE, "38.07")]
  question := "§ 38.07(d) and (e) can both be met, such as a felony arrestee helped out with a \
    deadly weapon. Which grade is the offense?"
  assumed := "The second degree of (e) (`grade3807`)."

theorem highestGradeGoverns_settled : Settled highestGradeGoverns := sorry

/-- `classification` takes the highest. -/
def severalHigherOffenses : OpenQuestion where
  sections := [(.PE, "42.02")]
  question := "§ 42.02(f) gives the riot the classification of 'any offense of a higher grade' \
    that qualifies. When offenses of several grades qualify, which?"
  assumed := "The highest (`classification`)."

theorem severalHigherOffenses_settled : Settled severalHigherOffenses := sorry

end CaseLaw

end TxLaw.Rules.PE.PreambleEscapeAndRiot
