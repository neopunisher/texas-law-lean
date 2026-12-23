import TxLaw.Rules.Core

/-!
# Penal Code § 30.05: criminal trespass

From the official text, current through 2025 (last amended by Acts 2023, 88th
Leg., 3rd C.S., ch. 2 (S.B. 4), effective February 6, 2024, and by ch. 765
(H.B. 4504), effective January 1, 2025). Read with "effective consent" in
§ 1.07(a)(19).

**What turns on the words.** (d-3) comes first: where the only thing forbidden
was bringing a weapon, the offense is a Class C misdemeanor with a $200 cap, and
carrying a deadly weapon does not make it Class A (`weapon_ban_only`). Alone
among (f-1)–(f-4), the hotel defense does not ask that the actor be free to
possess a firearm (`hotel_defense_asks_no_eligibility`).

**Modelled.** (a), with the mental state § 6.02(c) supplies; the kinds of
"notice" in (b)(2), with the paint marks; (d), (d-2) and (d-3); the defenses in
(e)–(g); (h) and (i); the increases of § 12.50 (disaster or evacuation area) and
§ 12.501 (retaliation against a public servant). Offenses on or after January 1,
2025.

**Not modelled.** Who has apparent authority; whether a sign is reasonably
likely to be noticed, a fence obviously designed, or a facility one of (b)(7)'s
(each a finding); how a prior conviction is counted (d-1); the firearm notices
of (c) and §§ 30.06–30.07. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.CriminalTrespass

/-- A paint mark. (b)(2)(D) -/
structure PaintMark where
  /-- "identifying purple paint marks". -/
  purple : Bool := true
  /-- "on trees or posts". -/
  onTreeOrPost : Bool := true
  vertical : Bool := true
  lengthInches : Nat
  widthInches : Nat
  /-- From the ground to the bottom of the mark. -/
  bottomInches : Nat
  feetApart : Nat
  forestLand : Bool := false
  readilyVisible : Bool := true
  deriving DecidableEq, Repr

/-- (b)(2)(D): purple, on trees or posts, "not less than eight inches in length and
not less than one inch in width"; the bottom "not less than three feet ... or
more than five feet" up; "no more than" 100 feet apart on forest land, 1,000
elsewhere. -/
def markIsNotice (m : PaintMark) : Bool :=
  m.purple && m.onTreeOrPost && m.vertical && decide (8 ≤ m.lengthInches) &&
    decide (1 ≤ m.widthInches) && decide (36 ≤ m.bottomInches) && decide (m.bottomInches ≤ 60) &&
    m.readilyVisible && decide (m.feetApart ≤ if m.forestLand then 100 else 1000)

/-- What might be "notice". (b)(2) -/
inductive Notice where
  /-- "oral or written communication by the owner or someone with apparent
  authority". (A) -/
  | communication
  /-- A fence or enclosure "obviously designed to exclude intruders or to contain
  livestock". (B) -/
  | enclosure
  /-- A sign "reasonably likely to come to the attention of intruders". (C) -/
  | sign
  | paint (m : PaintMark)
  /-- "a crop grown for human consumption that is under cultivation", being
  harvested, or marketable. (E) -/
  | visibleCrop
  deriving DecidableEq, Repr

def Notice.counts : Notice → Bool
  | .paint m => markIsNotice m
  | _ => true

/-- What a weapons ban names. -/
inductive Ban where
  | handguns | firearms
  /-- Weapons generally. -/
  | weapons
  | ammunition
  deriving DecidableEq, Repr

/-- What the actor carried. -/
inductive Item where
  | handgun | longGun | otherWeapon | ammunition
  deriving DecidableEq, Repr

/-- Does the ban reach the thing? -/
def Ban.covers : Ban → Item → Bool
  | .handguns, .handgun => true
  | .firearms, .handgun | .firearms, .longGun => true
  | .weapons, .handgun | .weapons, .longGun | .weapons, .otherWeapon => true
  | .ammunition, .ammunition => true
  | _, _ => false

def Item.isWeapon : Item → Bool
  | .ammunition => false
  | _ => true

/-- "a firearm or firearm ammunition". (f-1)–(f-4) -/
def Item.isFirearmOrAmmunition : Item → Bool
  | .otherWeapon => false
  | _ => true

/-- Where the defenses of (f-1)–(f-4) apply, with the actor being one they name:
an owner, tenant or guest. -/
inductive Residence where
  /-- A condominium apartment or unit. (f-1) -/
  | condominium
  /-- A rental unit under Property Code chapter 92. (f-2) -/
  | apartment
  /-- A manufactured home lot under chapter 94. (f-3) -/
  | manufacturedHomeLot
  /-- A hotel, the actor its guest. (f-4) -/
  | hotel
  deriving DecidableEq, Repr

/-- How the firearm or ammunition was carried or stored. (f-1)(3)(A)–(D) and its
counterparts. A "vehicle" case asks that it be in the parking area the text
names, or for (f-4) on the hotel property. -/
inductive Carrying where
  | inUnit | toOrFromUnit
  /-- "to or from the hotel". (f-4)(3)(B) only. -/
  | toOrFromHotel
  | toOrFromVehicle | inParkedVehicle
  | elsewhere
  deriving DecidableEq, Repr

structure Facts where
  /-- "property of another". (a) -/
  propertyOfAnother : Bool := true
  /-- "the intrusion of the entire body". (b)(1) -/
  wholeBodyEntered : Bool := true
  remains : Bool := false
  effectiveConsent : Bool := false
  /-- The section names no mental state, so "intent, knowledge, or recklessness
  suffices". § 6.02(b)–(c) -/
  mental : Culpability := .intentional
  /-- What had told the actor, before or at entry, that entry was forbidden. -/
  notice : List Notice := []
  /-- "received notice to depart but failed to do so". (a)(2) -/
  toldToDepart : Bool := false
  departed : Bool := false
  -- where and how, (d)
  agriculturalWithin100FeetOfBoundary : Bool := false
  residentialWithin100FeetOfProtectedWater : Bool := false
  habitationOrShelter : Bool := false
  superfundSite : Bool := false
  criticalInfrastructure : Bool := false
  institutionOfHigherEducation : Bool := false
  /-- A prior conviction of one of the two trespass offenses (d)(3)(B) lists. -/
  priorCampusTrespass : Bool := false
  deadlyWeapon : Bool := false
  residentialTreatmentCenter : Bool := false
  /-- "in the course of committing an offense under Section 20.05(a)(2)". (d)(4) -/
  inCourseOfSmuggling : Bool := false
  /-- Proved by the defendant: a peaceful or lawful assembly. (h) -/
  peacefulAssemblyProved : Bool := false
  /-- Proved by the defendant: protected speech or expressive conduct. (d-2) -/
  protectedSpeechProved : Bool := false
  -- weapons
  /-- Where entry was forbidden only to people bringing certain things, what was
  banned; empty where it was forbidden on any other ground. -/
  bans : List Ban := []
  /-- What the actor entered with. -/
  carried : List Item := []
  /-- After entering, "personally received" notice that entry with the weapon was
  forbidden, "and subsequently failed to depart". (d-3)(1)–(2) -/
  toldInPersonThenStayed : Bool := false
  -- defenses and (i)
  /-- A firefighter or EMS personnel on duty "under exigent circumstances". (e)(1) -/
  emergencyResponder : Bool := false
  /-- A utility, telecommunications, cable or pipeline worker on duty. (e)(2) -/
  utilityWorkerOnDuty : Bool := false
  /-- On duty for an entity that had, or was reasonably believed to have,
  consent or authority to enter. (e)(3) -/
  agentOfAuthorizedEntity : Bool := false
  /-- Carrying a handgun license. (f)(2)(A) -/
  handgunLicense : Bool := false
  /-- The handgun is carried concealed or in a holster. (f)(2)(B) -/
  concealedOrHolstered : Bool := false
  residence : Option Residence := none
  carrying : Carrying := .elsewhere
  /-- "not otherwise prohibited by law from possessing a firearm". -/
  mayPossess : Bool := true
  /-- A railroad employee or representative exercising a Railway Labor Act right
  in a switching yard. (g) -/
  railwayLaborAct : Bool := false
  /-- "a peace officer ... or a special investigator". (i)(2) -/
  peaceOfficer : Bool := false
  -- increases
  /-- In a declared disaster area or one under an emergency evacuation order.
  § 12.50(a) -/
  inDisasterOrEvacuationArea : Bool := false
  /-- Against a known public servant or family member, or on property the actor
  knows is a public servant's, "in retaliation for or on account of the service
  or status". § 12.501(b) -/
  retaliationForPublicService : Bool := false
  deriving DecidableEq, Repr

/-- What the actor carried that a ban reaches. -/
def banned (f : Facts) : List Item := f.carried.filter fun i => f.bans.any (·.covers i)

/-- Was entry forbidden to this actor? A weapons ban forbids only those who bring
what it names. -/
def forbiddenToActor (f : Facts) : Bool := f.bans.isEmpty || !(banned f).isEmpty

/-- "the basis on which entry ... was forbidden is that entry with a firearm or
other weapon was forbidden". (d-3), (i) -/
def weaponBasis (f : Facts) : Bool := (banned f).any Item.isWeapon

/-- (a)(1): "had notice that the entry was forbidden". -/
def a1 (f : Facts) : Bool := f.notice.any Notice.counts && forbiddenToActor f

/-- (a)(2), including a person told in person that the weapon may not come in. -/
def a2 (f : Facts) : Bool :=
  (f.toldToDepart && !f.departed) || (weaponBasis f && f.toldInPersonThenStayed)

/-- (i): "This section does not apply" to a peace officer where only weapons
were forbidden. -/
def outsideSection (f : Facts) : Bool := f.peaceOfficer && weaponBasis f

/-- (a): "enters or remains on or in property of another ... without effective
consent and" (1) or (2). -/
def offense (f : Facts) : Bool :=
  f.propertyOfAnother && (f.wholeBodyEntered || f.remains) && !f.effectiveConsent &&
    f.mental.proves .reckless && (a1 f || a2 f) && !outsideSection f

/-- (d-3): the entry was with a weapon, and "the sole basis" for forbidding it is
that weapons were forbidden. -/
def weaponBanOnly (f : Facts) : Bool := weaponBasis f

/-- (d)(3)(A)–(D), less the increases (h) and (d-2) remove. -/
def classAGround (f : Facts) : Bool :=
  f.habitationOrShelter || f.superfundSite ||
    (f.criticalInfrastructure && !f.peacefulAssemblyProved) ||
    (f.institutionOfHigherEducation && f.priorCampusTrespass && !f.protectedSpeechProved) ||
    f.deadlyWeapon || f.residentialTreatmentCenter

structure Penalty where
  grade : Grade
  /-- The most the fine may be, in dollars. -/
  maxFineDollars : Nat
  /-- The least days of confinement, where an increase sets one. -/
  minJailDays : Nat := 0
  deriving DecidableEq, Repr

private def ofGrade (g : Grade) : Penalty := { grade := g, maxFineDollars := maxFine g }

/-- (d), "Subject to Subsection (d-3)". -/
def basePenalty (f : Facts) : Penalty :=
  if weaponBanOnly f then
    if f.toldInPersonThenStayed then ofGrade .classA
    else { grade := .classC, maxFineDollars := 200 }
  else if f.inCourseOfSmuggling then ofGrade .third
  else if classAGround f then ofGrade .classA
  else if f.agriculturalWithin100FeetOfBoundary || f.residentialWithin100FeetOfProtectedWater then
    ofGrade .classC
  else ofGrade .classB

/-- One increase under § 12.50 or § 12.501: "the punishment prescribed for the
next higher category of offense". **A choice:** a Class A offense instead gets
the 180-day minimum of §§ 12.50(c), 12.501(d) and stays Class A; see
`CaseLaw.classAIncrease`. -/
def increase (applies : Bool) (p : Penalty) : Penalty :=
  if !applies then p
  else if p.grade == .classA then { p with minJailDays := 180 }
  else { ofGrade p.grade.next with minJailDays := p.minJailDays }

/-- The penalty with the increases. **A choice:** where both apply, each is made;
see `CaseLaw.bothIncreases`. -/
def penalty (f : Facts) : Penalty :=
  increase f.retaliationForPublicService (increase f.inDisasterOrEvacuationArea (basePenalty f))

/-- (e)(1)–(3). -/
def defenseE (f : Facts) : Bool :=
  f.emergencyResponder || f.utilityWorkerOnDuty || f.agentOfAuthorizedEntity

/-- (f): the handgun license holder, where what the ban reached was a handgun.
**A choice:** a ban on firearms or weapons is a ban on "entry with a handgun"
too; see `CaseLaw.firearmBanAndLicense`. -/
def defenseF (f : Facts) : Bool :=
  !(banned f).isEmpty && (banned f).all (· == .handgun) && f.handgunLicense &&
    f.concealedOrHolstered

/-- (f-1)–(f-4): residents and hotel guests. (f-4) has no condition that the
actor may lawfully possess a firearm. -/
def defenseResidence (f : Facts) : Bool :=
  !(banned f).isEmpty && (banned f).all Item.isFirearmOrAmmunition &&
    match f.residence with
    | some .hotel => f.carrying != .elsewhere
    | some _ => f.carrying != .elsewhere && f.carrying != .toOrFromHotel && f.mayPossess
    | none => false

/-- Any defense in (e), (f)–(f-4) or (g). -/
def defense (f : Facts) : Bool :=
  defenseE f || defenseF f || defenseResidence f || f.railwayLaborAct

inductive Result where
  | noOffense
  /-- The offense is made out, and a "defense to prosecution" is raised. -/
  | defense
  | offense (p : Penalty)
  deriving DecidableEq, Repr

/-- § 30.05 on one set of facts. -/
def result (f : Facts) : Result :=
  if !offense f then .noOffense
  else if defense f then .defense
  else .offense (penalty f)

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "30.05"), (.PE, "1.07"), (.PE, "20.05"), (.PE, "30.06"), (.PE, "30.07"), (.PE, "6.02"),
   (.PE, "12.21"), (.PE, "12.22"), (.PE, "12.23"), (.PE, "12.33"), (.PE, "12.34"),
   (.PE, "12.50"), (.PE, "12.501")]

#guard citesExist cites

/-- **Where only weapons were forbidden**, and neither increase applies, the
offense is Class A only for staying after being told in person, and otherwise
Class C with a $200 cap, whatever else is true. -/
theorem weapon_ban_only (f : Facts) (h : weaponBanOnly f = true)
    (hd : f.inDisasterOrEvacuationArea = false) (hr : f.retaliationForPublicService = false) :
    penalty f = if f.toldInPersonThenStayed then { grade := .classA, maxFineDollars := 4000 }
      else { grade := .classC, maxFineDollars := 200 } := by
  simp [penalty, increase, basePenalty, h, hd, hr, ofGrade, maxFine]

/-- **A hotel guest's defense does not ask whether the guest may have a gun**;
a tenant's does. -/
theorem hotel_defense_asks_no_eligibility :
    let f : Facts := {
      bans := [.firearms], carried := [.handgun], carrying := .inUnit, mayPossess := false }
    defenseResidence { f with residence := some .hotel } = true ∧
    defenseResidence { f with residence := some .apartment } = false := by decide

/-- Effective consent is a complete answer. -/
theorem consent_is_no_offense (f : Facts) (h : f.effectiveConsent = true) :
    result f = .noOffense := by
  simp [result, offense, h]

/-- A posted sign: Class B. -/
example : result { notice := [.sign] } = .offense { grade := .classB, maxFineDollars := 2000 } := by decide
/-- No notice and no request to leave: no offense. -/
example : result {} = .noOffense := by decide
/-- An unarmed person walking past a sign banning firearms was not forbidden to
enter. -/
example : result { notice := [.sign], bans := [.firearms] } = .noOffense := by decide
/-- Told to leave a house and staying: Class A. -/
example : result { remains := true, toldToDepart := true, habitationOrShelter := true }
    = .offense { grade := .classA, maxFineDollars := 4000 } := by decide
/-- Purple paint: 9 by 1 inches, 4 feet up, 500 feet apart on pasture. -/
example : markIsNotice
    { lengthInches := 9, widthInches := 1, bottomInches := 48, feetApart := 500 } = true := by
  decide
/-- The same marks on forest land are too far apart. -/
example : markIsNotice
    { lengthInches := 9, widthInches := 1, bottomInches := 48, feetApart := 500,
      forestLand := true } = false := by decide
/-- A license holder with a holstered handgun past a sign banning handguns. -/
example : result {
    notice := [.sign], bans := [.handguns], carried := [.handgun],
    handgunLicense := true, concealedOrHolstered := true } = .defense := by decide
/-- Without the license: Class C, $200. -/
example : result {
    notice := [.sign], bans := [.handguns], carried := [.handgun],
    deadlyWeapon := true } = .offense { grade := .classC, maxFineDollars := 200 } := by decide
/-- Told in person at the counter, and staying: Class A. -/
example : result {
    bans := [.weapons], carried := [.otherWeapon],
    toldInPersonThenStayed := true } = .offense { grade := .classA, maxFineDollars := 4000 } := by decide
/-- A tenant's handgun in the unit, under a lease banning weapons and ammunition. -/
example : result {
    notice := [.communication], bans := [.weapons, .ammunition],
    carried := [.handgun, .ammunition], residence := some .apartment, carrying := .inUnit }
    = .defense := by decide

/-- A posted sign, during a declared disaster: Class A in place of Class B. -/
example : result { notice := [.sign], inDisasterOrEvacuationArea := true }
    = .offense { grade := .classA, maxFineDollars := 4000 } := by decide

namespace CaseLaw

/-- `increase` for a Class A offense. -/
def classAIncrease : OpenQuestion where
  sections := [(.PE, "12.50"), (.PE, "12.501")]
  question := "§§ 12.50(a) and 12.501(b) raise punishment to the next higher category, and \
    §§ 12.50(c) and 12.501(d) give a Class A misdemeanor a 180-day minimum. Is a Class A \
    offense also raised to a state jail felony?"
  assumed := "No: it stays Class A with the minimum (`increase`), a state jail felony \
    already having that minimum. The case law has not been searched for this block."

theorem classAIncrease_settled : Settled classAIncrease := sorry

/-- `penalty` with both increases. -/
def bothIncreases : OpenQuestion where
  sections := [(.PE, "12.50"), (.PE, "12.501")]
  question := "When an offense falls under both § 12.50 and § 12.501, is the punishment raised \
    once or twice?"
  assumed := "Twice (`penalty`). The case law has not been searched for this block."

theorem bothIncreases_settled : Settled bothIncreases := sorry

/-- `defenseF`. -/
def firearmBanAndLicense : OpenQuestion where
  sections := [(.PE, "30.05")]
  question := "§ 30.05(f) applies where the basis on which entry was forbidden 'is that entry \
    with a handgun was forbidden'. Does it apply where all firearms were forbidden?"
  assumed := "Yes: a ban on firearms forbids entry with a handgun (`defenseF`). The case law \
    has not been searched for this block."

theorem firearmBanAndLicense_settled : Settled firearmBanAndLicense := sorry

end CaseLaw

end TxLaw.Rules.PE.CriminalTrespass
