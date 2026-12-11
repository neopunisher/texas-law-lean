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
* **Solo practitioners fall outside** the definition, so outside every rule of
  the article (`solo_practitioner_outside`).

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

/-- "Massage establishment", with its exclusions: licensed beauty parlors and
barbershops, hospitals and clinics, physician-referred physical therapy, and a
licensed solo practitioner under Occupations Code § 455.155. -/
def isMassageEstablishment (offersMassage barberOrBeauty medical soloPractitioner : Bool) : Bool :=
  offersMassage && !barberOrBeauty && !medical && !soloPractitioner

/-! ## 2. The rules: §§ 28-362 to 28-369 -/

/-- § 28-365: not open "between the hours of 10:00 p.m. and 8:00 a.m." Minutes
of the day; **A choice:** 10 p.m. closed, 8 a.m. open. -/
def mayBeOpen (minute : Nat) : Bool := hm 8 0 ≤ minute && minute < hm 22 0

/-- The facts of one establishment. -/
structure Establishment where
  licensedAndDisplayed : Bool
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

/-- §§ 28-362 to 28-369: any failure is a violation (§ 28-371). -/
def violations (e : Establishment) : List String :=
  (if e.licensedAndDisplayed then [] else ["28-362"]) ++
  (if e.cleanAndSanitized && !e.linensReused then [] else ["28-363"]) ++
  (if e.separatedFromLiving then [] else ["28-364"]) ++
  (match e.minuteOpen with
   | some m => if mayBeOpen m then [] else ["28-365"]
   | none => []) ++
  (if e.employeeListKept then [] else ["28-366"]) ++
  (if e.knowinglyEmploysSexOffender || communicable e.workerDisease then ["28-367"] else []) ++
  (if e.handsWashed then [] else ["28-368"]) ++
  (if communicable e.knowinglyServesPatronWith then ["28-369"] else [])

/-- § 28-371: "not less than $500.00, nor more than $2,000.00", each violation
and each day separate. -/
def fineHi : Cents := dollars 2_000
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

theorem solo_practitioner_outside (b m : Bool) : isMassageEstablishment true b m true = false := by
  simp [isMassageEstablishment]

/-- A clean, licensed place open at 10:30 p.m. with a scabies-infected worker
breaks two rules, and a day of it can reach $4,000. -/
example :
    let e : Establishment := ⟨true, true, false, true, some (hm 22 30), true, false, .scabies, true, .other⟩
    violations e = ["28-365", "28-367"] ∧ maxFine e 1 = dollars 4_000 := by decide

/-- 7:59 a.m. is closed; 8:00 a.m. open; 9:59 p.m. open; 10:00 p.m. closed. -/
example : mayBeOpen (hm 7 59) = false ∧ mayBeOpen (hm 8 0) = true ∧ mayBeOpen (hm 21 59) = true ∧
    mayBeOpen (hm 22 0) = false := by decide

end TxLaw.Rules.Houston.Ch28MassageEstablishments
