import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article XII: massage establishments

Written from the printed code (Supplement No. 92), §§ 28-361 to 28-372: what a
massage establishment is, the license display, closing hours, staffing and
health rules, and the $500 to $2,000 fine.

What the text leaves open, each stated as a theorem:

* **The licensing agency has moved.** § 28-361 defines "Department" as the
  Texas Department of State Health Services and § 28-362 requires a license
  from it under 25 TAC chapter 140; Occupations Code § 455.001 now defines the
  licensing department as the Texas Department of Licensing and Regulation.
  § 28-366 names a third, the "department of health and human services"
  (`three_agencies`); that is most likely the city's own former Department of
  Health and Human Services (now the Houston Health Department), not a state
  agency, so only the § 28-361 definition is stale. Read as the current state
  licensing agency.
* **Closed from 10 p.m. to 8 a.m.** (§ 28-365); open hours are 14 a day
  (`open_fourteen_hours`).
* **Solo practitioners fall outside** the definition of "massage
  establishment", so outside the rules that name one
  (`solo_practitioner_outside`). § 28-362's license sentence also reaches a
  "place of business" that advertises or offers massage, unless state law
  exempts it from the license (a choice, `mustBeLicensed`), so being excluded
  from the definition does not by itself take a business out of the article.

§§ 28-362 to 28-366, 28-368 and § 28-367's disease clause state no mental
state, and the fine passes $500, so § 1-6(b) requires knowledge (`unaware`).

Not modelled: what "clean and sanitary" means (§ 28-363, a Bool input); entry
under Occupations Code §§ 455.104 and 455.353 (§ 28-370); the cumulative
clause (§ 28-372), noted as "the more restrictive shall apply".
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28MassageEstablishments

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The Occupations Code sections the article cites. -/
def cites : List (Code × String) :=
  [(.OC, "455.001"), (.OC, "455.155"), (.OC, "455.104"), (.OC, "455.353")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-361", "28-362", "28-363", "28-364", "28-365", "28-366", "28-367", "28-368", "28-369",
   "28-371", "28-372"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions: § 28-361 -/

/-- "Communicable disease means Methicillin-resistant Staphylococcus aureus
(MRSA), scabies, and tuberculosis." -/
inductive Disease where
  | mrsa | scabies | tuberculosis | other
  deriving DecidableEq, Repr

def communicable : Disease → Bool
  | .other => false
  | _ => true

/-- "Massage establishment": a business "advertising or offering a massage",
"and shall include Turkish bathhouses"; with the exclusions for licensed beauty
parlors and barbershops, hospitals and clinics, physician-referred physical
therapy, and a licensed solo practitioner under Occupations Code § 455.155. -/
def isMassageEstablishment (offersMassage barberOrBeauty medical soloPractitioner : Bool)
    (turkishBathhouse : Bool := false) : Bool :=
  (offersMassage || turkishBathhouse) && !barberOrBeauty && !medical && !soloPractitioner

/-- A Turkish bathhouse is one though it advertises no massage. -/
example : isMassageEstablishment false false false false true = true := by decide

/-- § 28-362: "A massage establishment or a place of business that advertises
massage therapy or offers massage therapy or other massage services must be
licensed by the department as provided by" 25 TAC chapter 140. § 28-361's
exclusions narrow "massage establishment", not "place of business".
**A choice:** "as provided by" chapter 140 leaves out a place state law exempts
from the license. -/
def mustBeLicensed (massageEstablishment advertisesOrOffersMassage exemptUnderState : Bool) : Bool :=
  (massageEstablishment || advertisesOrOffersMassage) && !exemptUnderState

/-- A barbershop advertising body massage is no massage establishment, yet the
sentence reaches it. -/
example : isMassageEstablishment true true false false = false ∧ mustBeLicensed false true false = true := by
  decide

/-! ## 2. The rules: §§ 28-362 to 28-369 -/

/-- § 28-365: not open "between the hours of 10:00 p.m. and 8:00 a.m." Minutes
of the day; **A choice:** 10 p.m. closed, 8 a.m. open. -/
def mayBeOpen (minute : Nat) : Bool := hm 8 0 ≤ minute && minute < hm 22 0

/-- The duties whose breach is a violation; §§ 28-363 and 28-367 hold more
than one each. -/
inductive Duty where
  | license362 | premises363 | instruments363 | linens363 | separation364 | hours365
  | employeeList366 | sexOffender367 | diseasedWorker367 | handWashing368 | diseasedPatron369
  deriving DecidableEq, Repr

def Duty.sec : Duty → String
  | .license362 => "28-362"
  | .premises363 | .instruments363 | .linens363 => "28-363"
  | .separation364 => "28-364"
  | .hours365 => "28-365"
  | .employeeList366 => "28-366"
  | .sexOffender367 | .diseasedWorker367 => "28-367"
  | .handWashing368 => "28-368"
  | .diseasedPatron369 => "28-369"

/-- The facts of one establishment. -/
structure Establishment where
  licensedAndDisplayed : Bool
  /-- the premises are "in a clean and sanitary condition" -/
  cleanAndSanitized : Bool
  linensReused : Bool
  /-- living quarters separated by a solid wall or a locked solid door -/
  separatedFromLiving : Bool
  minuteOpen : Option Nat
  employeeListKept : Bool
  knowinglyEmploysSexOffender : Bool
  workerDisease : Disease
  handsWashed : Bool
  knowinglyServesPatronWith : Disease
  /-- instruments and devices that touch the body are sterilized -/
  instrumentsSterilized : Bool := true
  /-- the duties broken without knowledge of the conduct or circumstances -/
  unaware : List Duty := []

/-- §§ 28-362 to 28-369: the duties not met. -/
def breaches (e : Establishment) : List Duty :=
  (if e.licensedAndDisplayed then [] else [.license362]) ++
  (if e.cleanAndSanitized then [] else [.premises363]) ++
  (if e.instrumentsSterilized then [] else [.instruments363]) ++
  (if e.linensReused then [.linens363] else []) ++
  (if e.separatedFromLiving then [] else [.separation364]) ++
  (match e.minuteOpen with
   | some m => if mayBeOpen m then [] else [.hours365]
   | none => []) ++
  (if e.employeeListKept then [] else [.employeeList366]) ++
  (if e.knowinglyEmploysSexOffender then [.sexOffender367] else []) ++
  (if communicable e.workerDisease then [.diseasedWorker367] else []) ++
  (if e.handsWashed then [] else [.handWashing368]) ++
  (if communicable e.knowinglyServesPatronWith then [.diseasedPatron369] else [])

/-- § 28-371: "Each violation shall constitute and be punishable as a separate
offense", so one entry (its section) for each duty broken; § 1-6(b): only those
done "with knowledge". -/
def violations (e : Establishment) : List String :=
  ((breaches e).filter fun d => !e.unaware.contains d).map Duty.sec

/-- § 28-371: "not less than $500.00, nor more than $2,000.00", each violation
and each day separate. -/
def fineHi : Cents := dollars 2_000
def fineRange : FineRange := ⟨dollars 500, fineHi⟩
def maxFine (e : Establishment) (days : Nat) : Cents := perDay (fineHi * (violations e).length) days

/-- The agencies the article names. -/
def agency361 : String := "Texas Department of State Health Services"
def agency366 : String := "department of health and human services"
/-- Occupations Code § 455.001(1-a). -/
def agencyState : String := "Texas Department of Licensing and Regulation"

/-! ## 3. Statements and proofs -/

theorem three_agencies :
    agency361 ≠ agencyState ∧ agency366 ≠ agencyState ∧ agency361 ≠ agency366 := by decide

theorem open_fourteen_hours (m : Nat) :
    (mayBeOpen m = true ↔ hm 8 0 ≤ m ∧ m < hm 8 0 + 14 * 60) := by
  unfold mayBeOpen hm
  simp only [Bool.and_eq_true, decide_eq_true_eq]

theorem solo_practitioner_outside (b m t : Bool) : isMassageEstablishment true b m true t = false := by
  simp [isMassageEstablishment]

/-- A $100 fine is below the floor. -/
example : fineRange.contains (dollars 100) = false ∧ fineRange.contains (dollars 500) = true := by
  decide

/-- Dirty premises and reused linens are two offenses under § 28-363; a sex
offender knowingly employed and a worker with scabies two under § 28-367. An
undiagnosed, unknown case of scabies is none. -/
example :
    let e : Establishment := ⟨true, false, true, true, none, true, true, .scabies, true, .other, true, []⟩
    violations e = ["28-363", "28-363", "28-367", "28-367"] ∧ maxFine e 1 = dollars 8_000 ∧
      violations { e with unaware := [.diseasedWorker367] } = ["28-363", "28-363", "28-367"] := by
  decide

/-- § 1-6(b) applies: the fine can pass $500. -/
example : knowledgeRequired fineHi false = true := by decide

/-- A clean, licensed place open at 10:30 p.m. with a scabies-infected worker
breaks two rules, and a day of it can reach $4,000. -/
example :
    let e : Establishment := ⟨true, true, false, true, some (hm 22 30), true, false, .scabies, true, .other, true, []⟩
    violations e = ["28-365", "28-367"] ∧ maxFine e 1 = dollars 4_000 := by decide

/-- 7:59 a.m. is closed; 8:00 a.m. open; 9:59 p.m. open; 10:00 p.m. closed. -/
example : mayBeOpen (hm 7 59) = false ∧ mayBeOpen (hm 8 0) = true ∧ mayBeOpen (hm 21 59) = true ∧
    mayBeOpen (hm 22 0) = false := by decide

namespace CaseLaw

def licenseAsProvided : OpenQuestion where
  sections := [(.OC, "455.155")]
  question := "Houston Code § 28-362: must a 'place of business' that offers massage but is \
    exempt from the state license under 25 TAC chapter 140 be licensed?"
  assumed := "No (`mustBeLicensed`)."

theorem licenseAsProvided_settled : Settled licenseAsProvided := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28MassageEstablishments
