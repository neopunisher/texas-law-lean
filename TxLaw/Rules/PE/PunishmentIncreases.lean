import TxLaw.Rules.Core

/-!
# Penal Code §§ 12.47–12.501: increases to the next higher category

Five provisions outside the offense sections raise the punishment for an
offense on a further fact: bias or prejudice (§ 12.47), a loss that put a
nursing home on emergency funds (§ 12.48), a controlled substance given to the
victim (§ 12.49), a disaster or evacuation area (§ 12.50) and retaliation
against a public servant (§ 12.501). Current text, for offenses on or after
February 6, 2024. § 12.50 reaches § 38.15 only for offenses on or after
September 1, 2025 (Acts 2025, 89th Leg., R.S., ch. 478).

**Use.** A rules block that grades an offense gives the grade before these
increases. Put that grade in an `Offense` and call `punishment`.

**Modelled.** Which offenses each provision reaches, what has to be shown,
the next higher category, the 180-day minimum for a Class A misdemeanor, and
the prison minimums of § 12.50(d).

**Not modelled.** The findings themselves (a declaration, an evacuation order,
the actor's knowledge and reason); repeat-offender increases (§§ 12.42, 12.43);
§ 12.35(c); increases stated in an offense's own section; earlier versions of
these provisions. A reading aid, not legal advice.

`CriminalTrespass`, `Harassment` and `InterferenceWithDuties` apply the
increases that reach them themselves; do not apply them twice.

**Theft.** § 31.03(f-3) takes the § 12.50 increase away where the penalty of
§ 31.03(e)(4)(H) applies (a disaster volunteer's theft). `disaster` and
`punishment` do not apply that exception: for theft call
`TxLaw.Rules.Theft.increasedElsewhere`, which does. (`Theft` imports this file.)
-/

namespace TxLaw.Rules.PE.PunishmentIncreases
open TxLaw

/-! ## Facts -/

/-- A Penal Code offense and the category it is punishable in before any
increase. Section 22.01 is `chapter := "22", number := "01"`. -/
structure Offense where
  chapter : String
  number : String
  grade : Grade
  deriving DecidableEq, Repr

/-- Who declared the state of disaster. § 12.50(a)(1)(A)–(C) -/
inductive Declarer where
  /-- The president, under the Stafford Act. -/
  | president
  /-- The governor, under Gov't Code § 418.014. -/
  | governor
  /-- The presiding officer of a political subdivision, under § 418.108. -/
  | localPresidingOfficer
  deriving DecidableEq, Repr

/-- Whom the actor knows the victim to be. § 12.501(b)(1)(A), (e) -/
inductive Tie where
  | publicServant
  /-- A relative of a public servant, by degree of consanguinity. -/
  | relative (degree : Nat)
  /-- A member of a public servant's household. -/
  | household
  deriving DecidableEq, Repr

structure Findings where
  /-- The day of the offense. -/
  on : Day := date 2026 1 1
  /-- The factfinder determined the actor "intentionally selected" the person or
  property "because of the defendant's bias or prejudice" against a group Code
  of Criminal Procedure art. 42.014(a) names. -/
  biasSelection : Bool := false
  /-- That finding shows the victim was selected for being disabled. § 12.47(a) -/
  selectedForDisability : Bool := false
  /-- The § 22.04 offense is injury to a disabled individual, not to a child or
  an elderly individual. § 12.47(a) -/
  injuryToDisabled : Bool := false
  /-- "as a result of a loss incurred because of the conduct charged, a trustee
  was appointed". § 12.48 -/
  trusteeAppointedForLoss : Bool := false
  /-- Emergency assistance funds, "other than funds used to pay the expenses of
  the trustee", were used for a nursing or convalescent home under Health and
  Safety Code chapter 242, subchapter D. § 12.48 -/
  emergencyFundsUsedForHome : Bool := false
  /-- The defendant "administered or provided a controlled substance to the
  victim of the offense". Art. 42.012 -/
  gaveVictimDrug : Bool := false
  /-- Did so "with the intent of facilitating the commission of the offense". -/
  intentToFacilitate : Bool := false
  /-- A state of disaster declared for the area, as it was at the time of the
  offense; `none` if none. § 12.50(a)(1) -/
  disasterDeclaredBy : Option Declarer := none
  /-- The area was then subject to an official statement of the state's or a
  political subdivision's governing body recommending or requiring evacuation of
  an area stricken or threatened with a disaster. § 12.50(a)(2), (e) -/
  evacuationOrder : Bool := false
  /-- `none` if the actor did not know of any such tie. -/
  knownTie : Option Tie := none
  /-- The offense involves property the actor knows belongs to, is controlled by
  or is lawfully possessed by a public servant. § 12.501(b)(1)(B) -/
  publicServantProperty : Bool := false
  /-- "in retaliation for or on account of the service or status of the person
  as a public servant". § 12.501(b)(2) -/
  retaliation : Bool := false
  /-- A § 32.51 offense punishable under its Subsection (c-1). § 12.501(c)(2) -/
  underIdentityC1 : Bool := false
  /-- A longer prison minimum, in years, that another law sets. § 12.50(d) -/
  otherMinimumYears : Nat := 0
  deriving DecidableEq, Repr

structure Punishment where
  /-- The category whose punishment applies. -/
  grade : Grade
  /-- The raised minimum for a Class A misdemeanor, in days. -/
  minJailDays : Nat := 0
  /-- The minimum of § 12.50(d), in years. -/
  minPrisonYears : Nat := 0
  deriving DecidableEq, Repr

/-! ## Which offenses each provision reaches -/

/-- Title 5, offenses against the person: chapters 19 through 22. -/
def title5 (o : Offense) : Bool := ["19", "20", "20A", "21", "22"].contains o.chapter

def among (o : Offense) (l : List (String × String)) : Bool := l.contains (o.chapter, o.number)

/-- § 12.47(a): an affirmative finding under art. 42.014, which is made only for
Title 5 and §§ 28.02, 28.03, 28.08 and 42.0601, except injury to a disabled
individual selected for being disabled. -/
def bias (o : Offense) (f : Findings) : Bool :=
  f.biasSelection &&
    (title5 o || among o [("28", "02"), ("28", "03"), ("28", "08"), ("42", "0601")]) &&
    !(among o [("22", "04")] && f.injuryToDisabled && f.selectedForDisability)

/-- § 12.48: "an offense under Chapter 31 or 32". -/
def nursingHome (o : Offense) (f : Findings) : Bool :=
  f.trusteeAppointedForLoss && f.emergencyFundsUsedForHome &&
    (o.chapter == "31" || o.chapter == "32")

/-- § 12.49: Chapter 29, Chapter 31 or Title 5. -/
def drug (o : Offense) (f : Findings) : Bool :=
  f.gaveVictimDrug && f.intentToFacilitate &&
    (o.chapter == "29" || o.chapter == "31" || title5 o)

/-- § 12.50(b)(1)–(12). -/
def disasterList : List (String × String) :=
  [("20", "05"), ("20", "06"), ("20", "07"), ("22", "01"), ("28", "02"), ("29", "02"),
   ("30", "02"), ("30", "03"), ("30", "04"), ("30", "05"), ("31", "03"), ("38", "15")]

/-- § 12.50(a)–(b). This does not read § 31.03(f-3), which bars the increase for
some thefts: see `TxLaw.Rules.Theft.increasedElsewhere`. -/
def disaster (o : Offense) (f : Findings) : Bool :=
  (f.disasterDeclaredBy.isSome || f.evacuationOrder) && among o disasterList &&
    !(among o [("38", "15")] && decide (f.on < date 2025 9 1))

/-- § 12.501(c)(1). -/
def retaliationList : List (String × String) :=
  [("21", "16"), ("21", "18"), ("21", "19"), ("22", "011"), ("28", "02"), ("28", "03"),
   ("30", "05"), ("33", "02"), ("42", "07"), ("42", "072")]

/-- § 12.501(b), (c), (e). -/
def retaliatory (o : Offense) (f : Findings) : Bool :=
  let victim := match f.knownTie with
    | some .publicServant | some .household => true
    | some (.relative degree) => degree ≤ 2
    | none => false
  f.retaliation && (victim || f.publicServantProperty) &&
    (among o retaliationList || (among o [("32", "51")] && !f.underIdentityC1))

/-! ## The increase -/

/-- One increase. A first degree felony is not raised. `raisesClassA` is for
§ 12.48, which says nothing of a Class A minimum. §§ 12.47 and 12.49 except a
Class A misdemeanor from the next category in words. **A choice:** §§ 12.50 and
12.501 are read the same way; see `CaseLaw.classAIncrease`. -/
def increase (applies raisesClassA : Bool) (p : Punishment) : Punishment :=
  if !applies then p
  else if p.grade == .first then p
  else if p.grade == .classA && !raisesClassA then { p with minJailDays := 180 }
  else { p with grade := p.grade.next }

/-- §§ 12.47–12.49, which come before § 12.50 in section order. -/
def before1250 (o : Offense) (f : Findings) : Punishment :=
  let p : Punishment := { grade := o.grade }
  let p := increase (bias o f) false p
  let p := increase (nursingHome o f) true p
  increase (drug o f) false p

/-- § 12.50(d): 10 years for §§ 20.05–20.07 when increased, and 15 for a first
degree felony under § 20.05 or § 20.06 unless another law sets a longer one.
**A choice:** "punishable as" looks to the category as it stands when § 12.50 is
reached, and a first degree § 20.07, which is not increased, gets no minimum; see
`CaseLaw.smugglingFirstDegree`. -/
def smugglingMinimum (o : Offense) (f : Findings) : Nat :=
  let first := (before1250 o f).grade == .first
  if !disaster o f then 0
  else if among o [("20", "05"), ("20", "06")] then
    if first then max 15 f.otherMinimumYears else 10
  else if among o [("20", "07")] then
    if first then 0 else 10
  else 0

/-- Every provision that applies, in turn. **A choice:** they are cumulative and
taken in section order; see `CaseLaw.severalIncreases`. -/
def punishment (o : Offense) (f : Findings) : Punishment :=
  let p := increase (disaster o f) false (before1250 o f)
  let p := increase (retaliatory o f) false p
  { p with minPrisonYears := smugglingMinimum o f }

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "12.47"), (.PE, "12.48"), (.PE, "12.49"), (.PE, "12.50"), (.PE, "12.501"),
   (.CR, "42.012"), (.CR, "42.014"), (.PE, "36.06"), (.PE, "20.05"), (.PE, "20.06"),
   (.PE, "20.07"), (.PE, "22.01"), (.PE, "22.011"), (.PE, "22.04"), (.PE, "28.02"),
   (.PE, "28.03"), (.PE, "28.08"), (.PE, "29.02"), (.PE, "30.02"), (.PE, "30.03"),
   (.PE, "30.04"), (.PE, "30.05"), (.PE, "31.03"), (.PE, "32.51"), (.PE, "33.02"),
   (.PE, "38.15"), (.PE, "42.0601"), (.PE, "42.07"), (.PE, "42.072"), (.PE, "21.16"),
   (.PE, "21.18"), (.PE, "21.19")]

#guard citesExist cites

/-- **One increase never lowers the category.** -/
theorem increase_never_lowers (applies raisesClassA : Bool) (p : Punishment) :
    p.grade ≤ (increase applies raisesClassA p).grade := by
  obtain ⟨g, days, years⟩ := p
  cases applies <;> cases raisesClassA <;> cases g <;>
    simp [increase, Grade.next] <;> decide

/-- **No finding, no change.** -/
theorem no_findings (o : Offense) : punishment o {} = { grade := o.grade } := by
  simp [punishment, before1250, increase, bias, nursingHome, drug, disaster, retaliatory,
    smugglingMinimum]

/-- **A first degree felony is never raised**, whatever is found. -/
theorem first_degree_stays (o : Offense) (f : Findings) (h : o.grade = .first) :
    (punishment o f).grade = .first := by
  have step : ∀ (a r : Bool) (p : Punishment), p.grade = .first →
      (increase a r p).grade = .first := by
    intro a r p hp
    cases a <;> simp [increase, hp]
  exact step _ _ _ (step _ _ _ (step _ _ _ (step _ _ _ (step _ _ _ h))))

/-- Assault in a disaster area: Class A punishment, at least 180 days. -/
example : punishment ⟨"22", "01", .classA⟩ { disasterDeclaredBy := some .governor }
    = { grade := .classA, minJailDays := 180 } := by decide
/-- State jail theft during an evacuation. -/
example : punishment ⟨"31", "03", .stateJail⟩ { evacuationOrder := true }
    = { grade := .third } := by decide
/-- Aggravated assault is not on the § 12.50 list. -/
example : punishment ⟨"22", "02", .second⟩ { disasterDeclaredBy := some .governor }
    = { grade := .second } := by decide
/-- Aggravated assault chosen out of bias. -/
example : punishment ⟨"22", "02", .second⟩ { biasSelection := true }
    = { grade := .first } := by decide
/-- Theft is not an offense art. 42.014 reaches. -/
example : punishment ⟨"31", "03", .classB⟩ { biasSelection := true }
    = { grade := .classB } := by decide
/-- A public servant's cousin (fourth degree) is not "family". -/
example : punishment ⟨"28", "03", .classB⟩
    { knownTie := some (.relative 4), retaliation := true } = { grade := .classB } := by decide
/-- Damaging an inspector's car over a citation. -/
example : punishment ⟨"28", "03", .classB⟩
    { publicServantProperty := true, retaliation := true } = { grade := .classA } := by decide
/-- The nursing home rule alone moves Class A to a state jail felony. -/
example : punishment ⟨"32", "45", .classA⟩ { trusteeAppointedForLoss := true, emergencyFundsUsedForHome := true }
    = { grade := .stateJail } := by decide
/-- Interfering with a firefighter in a disaster area: raised only from
September 2025. -/
example : punishment ⟨"38", "15", .classB⟩
    { disasterDeclaredBy := some .governor, on := date 2025 8 31 } = { grade := .classB } := by
  decide
example : punishment ⟨"38", "15", .classB⟩
    { disasterDeclaredBy := some .governor, on := date 2025 9 1 } = { grade := .classA } := by
  decide
/-- Smuggling of persons during a disaster. -/
example : punishment ⟨"20", "05", .third⟩ { disasterDeclaredBy := some .governor }
    = { grade := .second, minPrisonYears := 10 } := by decide
example : punishment ⟨"20", "06", .first⟩ { disasterDeclaredBy := some .governor }
    = { grade := .first, minPrisonYears := 15 } := by decide

namespace CaseLaw

/-- `increase` for a Class A offense under §§ 12.50 and 12.501. -/
def classAIncrease : OpenQuestion where
  sections := [(.PE, "12.50"), (.PE, "12.501")]
  question := "§§ 12.50(a) and 12.501(b) raise punishment to the next higher category, and \\
    §§ 12.50(c) and 12.501(d) give a Class A misdemeanor a 180-day minimum, without excepting \\
    Class A in words as §§ 12.47 and 12.49 do. Is a Class A offense also raised to a state jail \\
    felony?"
  assumed := "No: it stays Class A with the minimum (`increase`), a state jail felony already \\
    having that minimum. A web search on 2026-12-23 found no decision."

theorem classAIncrease_settled : Settled classAIncrease := sorry

/-- `punishment` with more than one provision. -/
def severalIncreases : OpenQuestion where
  sections := [(.PE, "12.47"), (.PE, "12.48"), (.PE, "12.49"), (.PE, "12.50"), (.PE, "12.501")]
  question := "When more than one of §§ 12.47–12.501 applies, is the punishment raised once or \\
    once for each, and in what order?"
  assumed := "Once for each, in section order (`punishment`). The case law has not been \\
    searched for this."

theorem severalIncreases_settled : Settled severalIncreases := sorry

/-- `smugglingMinimum` for a first degree felony. -/
def smugglingFirstDegree : OpenQuestion where
  sections := [(.PE, "12.50")]
  question := "In § 12.50(d), does 'punishable as a felony of the first degree' look to the \\
    category before or after other increases, and does a first degree § 20.07 offense get the \\
    10-year minimum?"
  assumed := "As it stands when § 12.50 is reached, and no (`smugglingMinimum`). The case \\
    law has not been searched for this."

theorem smugglingFirstDegree_settled : Settled smugglingFirstDegree := sorry

end CaseLaw

end TxLaw.Rules.PE.PunishmentIncreases
