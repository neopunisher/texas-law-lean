import TxLaw.Rules.Core

/-!
# Penal Code § 38.15: interference with public duties

From the official text, current through 2025 (last amended by Acts 2025, 89th
Leg., R.S., ch. 478 (S.B. 482), effective September 1, 2025). Offenses on or
after that day only.

**What turns on the words.** (d) makes interference by "speech only" a defense,
while (d-1) presumes interference from intentionally publishing an officer's home
address or number, which may itself be speech (`CaseLaw.disclosureAsSpeech`).

**Modelled.** (a)(1)–(8), (b), (c), (d), (d-1), (d-2) with § 2.05, and the
increase of § 12.50 in a disaster or evacuation area.

**Not modelled.** Whether conduct interferes, or a duty is one "imposed or granted
by law" (findings); the utilities (e)(2) lists; what Government Code § 552.117(a)
protects. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.InterferenceWithDuties

/-- Who or what was interfered with, each with the conditions its subdivision
asks. -/
inductive Target where
  /-- A peace officer "performing a duty or exercising authority". (a)(1) -/
  | peaceOfficer
  /-- A person "employed to provide emergency medical services", while doing so.
  (a)(2) -/
  | emergencyMedical (employed : Bool)
  /-- A fire fighter "fighting a fire or investigating the cause of a fire". (a)(3) -/
  | fireFighter
  /-- An animal under the supervision of a peace officer, corrections officer or
  jailer that the actor knows is being used for those purposes. (a)(4) -/
  | workingAnimal (actorKnowsUse : Bool)
  /-- A citizen's band transmission about an emergency. (a)(5) -/
  | cbEmergencyCall
  /-- An animal control officer acting under Health and Safety Code chapter 821 or
  822. (a)(6) -/
  | animalControlOfficer
  /-- A safety or environmental investigator: responsible, investigating that
  site, following site safety policy, and performing a duty under the named
  codes. (a)(7)(A)–(D) -/
  | inspector (responsible atSite followingPolicy performingDuty : Bool)
  /-- A utility employee or agent "performing a duty within the scope". (a)(8) -/
  | utilityWorker
  deriving DecidableEq, Repr

/-- Is the target one the subdivision protects on these facts? -/
def Target.protected_ : Target → Bool
  | .emergencyMedical employed => employed
  | .workingAnimal knows => knows
  | .inspector r s p d => r && s && p && d
  | _ => true

/-- What the actor did toward one target. -/
structure Encounter where
  target : Target
  /-- "interrupts, disrupts, impedes, or otherwise interferes". (a) -/
  interferes : Bool := false
  /-- What was done toward this target "consisted of speech only". (d) -/
  speechOnly : Bool := false
  deriving DecidableEq, Repr

structure Facts where
  /-- One act can reach several. -/
  encounters : List Encounter
  /-- "with criminal negligence", or more; `none` if not even that. (a) -/
  mental : Option Culpability := some .intentional
  /-- Meant to warn a driver of the presence of a peace officer. (c) -/
  meantToWarnDriver : Bool := false
  /-- The officer "was enforcing Subtitle C, Title 7, Transportation Code". (c) -/
  officerEnforcingTrafficLaw : Bool := false
  /-- "intentionally disseminated" the officer's or a family member's home
  address, home telephone number, emergency contact, social security number, or
  other § 552.117(a) information. (d-1) -/
  disseminatedOfficerInfo : Bool := false
  /-- The disseminator is a licensed radio or television station. (d-2)(1) -/
  licensedBroadcaster : Bool := false
  /-- A newspaper that is free and of general circulation or qualified to publish
  legal notices, at least weekly, available and of interest to the public.
  (d-2)(2) -/
  qualifyingNewspaper : Bool := false
  /-- The factfinder draws the presumption's inference, which it "may" do but "is
  not bound to". § 2.05(a)(2)(B) -/
  factfinderDrawsInference : Bool := false
  /-- In a declared disaster area or one under an emergency evacuation order.
  § 12.50(a) -/
  inDisasterOrEvacuationArea : Bool := false
  deriving DecidableEq, Repr

/-- (d-1), (d-2): is "a rebuttable presumption that the actor interferes with a
peace officer" available? -/
def presumptionAvailable (f : Facts) : Bool :=
  f.disseminatedOfficerInfo && !f.licensedBroadcaster && !f.qualifyingNewspaper

/-- Did the actor interfere? The presumption helps only for a peace officer. -/
def interferesWith (f : Facts) (e : Encounter) : Bool :=
  e.interferes ||
    (e.target == .peaceOfficer && presumptionAvailable f && f.factfinderDrawsInference)

/-- (a): is the offense made out toward this target? -/
def offense (f : Facts) (e : Encounter) : Bool :=
  f.mental.any (·.proves .criminalNegligence) && e.target.protected_ && interferesWith f e

/-- (c), for (a)(1) only, and (d), for all. **A choice:** (d) reaches a
dissemination that is speech too; see `CaseLaw.disclosureAsSpeech`. -/
def defense (f : Facts) (e : Encounter) : Bool :=
  (e.target == .peaceOfficer && f.meantToWarnDriver && f.officerEnforcingTrafficLaw) ||
    e.speechOnly

/-- (b): a Class B misdemeanor, punished one category higher in a disaster or
evacuation area (§ 12.50(b)(12)). -/
def grade (f : Facts) : Grade :=
  if f.inDisasterOrEvacuationArea then .classA else .classB

/-- The targets as to which the actor is guilty. -/
def offenses (f : Facts) : List Target :=
  (f.encounters.filter fun e => offense f e && !defense f e).map (·.target)

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "38.15"), (.PE, "2.05"), (.PE, "12.50"), (.GV, "552.117"), (.PE, "12.21"),
   (.PE, "12.22")]

#guard citesExist cites

/-- **Speech alone is never punished**, whoever the target. -/
theorem speech_only_is_no_offense (f : Facts) (e : Encounter) (h : e.speechOnly = true) :
    defense f e = true := by
  simp [defense, h]

/-- **Warning drivers answers only the peace officer charge.** -/
theorem warning_only_for_officers (f : Facts) (e : Encounter) (h : e.target ≠ .peaceOfficer)
    (x y : Bool) :
    defense { f with meantToWarnDriver := x, officerEnforcingTrafficLaw := y } e
      = defense f e := by
  have hp : (e.target == .peaceOfficer) = false := by simp [h]
  simp [defense, hp]

example : offenses { encounters := [{ target := .peaceOfficer, interferes := true }] }
    = [.peaceOfficer] := by decide
example : offenses {
    encounters := [{ target := .peaceOfficer, interferes := true }],
    meantToWarnDriver := true, officerEnforcingTrafficLaw := true } = [] := by decide
/-- Publishing an officer's home address: guilty only if the factfinder draws the
inference. -/
example : offenses {
    encounters := [{ target := .peaceOfficer }], disseminatedOfficerInfo := true,
    factfinderDrawsInference := true } = [.peaceOfficer] := by decide
example : offenses {
    encounters := [{ target := .peaceOfficer }], disseminatedOfficerInfo := true } = [] := by
  decide
/-- Not knowing the dog is a police dog. -/
example : offenses { encounters := [{ target := .workingAnimal false, interferes := true }] }
    = [] := by decide
/-- Yelling at an officer while physically blocking a medic. -/
example : offenses {
    encounters := [
      { target := .peaceOfficer, interferes := true, speechOnly := true },
      { target := .emergencyMedical true, interferes := true }] }
    = [.emergencyMedical true] := by decide
/-- A pure accident, not even negligent. -/
example : offenses {
    encounters := [{ target := .fireFighter, interferes := true }], mental := none }
    = [] := by decide
example : grade { encounters := [], inDisasterOrEvacuationArea := true } = .classA := by decide

namespace CaseLaw

/-- `defense` for a disclosure under (d-1). -/
def disclosureAsSpeech : OpenQuestion where
  sections := [(.PE, "38.15")]
  question := "§ 38.15(d) makes it a defense that the interference 'consisted of speech only'. \
    (d-1) presumes interference from intentionally disseminating an officer's home address or \
    other information. Is such a dissemination 'speech only', so that (d) defeats (d-1)?"
  assumed := "(d) applies to whatever is found to be speech only, a dissemination included; \
    whether it is one is the finding `speechOnly`. The case law has not been searched for \
    this block."

theorem disclosureAsSpeech_settled : Settled disclosureAsSpeech := sorry

end CaseLaw

end TxLaw.Rules.PE.InterferenceWithDuties
