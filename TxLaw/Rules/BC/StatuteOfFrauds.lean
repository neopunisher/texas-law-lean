import TxLaw.Rules.Core

/-!
# Business and Commerce Code § 26.01: promises that must be in writing

From the official text, current through 2025.

**Modelled.** (a) and (b)(1)–(8).

**Not modelled.** Judge-made exceptions (part performance, estoppel), § 2.201
for goods, § 26.02 for loan agreements, and what counts as a sufficient
memorandum or signature (findings). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.StatuteOfFrauds

inductive Promise where
  /-- (1): an executor or administrator answering out of their own estate. -/
  | executorOwnEstate
  /-- (2): answering for another's debt, default or miscarriage. -/
  | suretyship
  /-- (3). -/
  | marriageOrCohabitation
  /-- (4). -/
  | saleOfRealEstate
  /-- (5): a lease of real estate, by its term in months. -/
  | lease (months : Nat)
  /-- (6): when it was made and the earliest day its terms let performance end. -/
  | performance (made earliestEnd : Day)
  /-- (7): a commission for the sale or purchase of an oil or gas lease or royalty, minerals or a mineral interest. -/
  | mineralCommission
  /-- (8): a warranty of cure by a physician or health care provider. -/
  | medicalCure
  | other
  deriving DecidableEq, Repr

/-- (b). A choice for (6): measured against the earliest day performance could
end on the agreement's own terms. -/
def covered : Promise → Bool
  | .executorOwnEstate | .suretyship | .marriageOrCohabitation | .saleOfRealEstate
  | .mineralCommission | .medicalCure => true
  | .lease m => 12 < m
  | .performance made e => plusYears made 1 < e
  | .other => false

structure Paper where
  /-- (a)(1): the promise "or a memorandum of it" is in writing. -/
  written : Bool
  /-- (a)(2): signed by the person to be charged or an authorized signer. -/
  signedByThoseCharged : Bool
  deriving DecidableEq, Repr

/-- (a): is the promise enforceable against the person charged, so far as this
section goes? `pharmacist` reads the last sentence of (b)(8) as part of (8). -/
def enforceable (p : Promise) (w : Paper) (pharmacist : Bool := false) : Bool :=
  !covered p || (pharmacist && p == .medicalCure) || (w.written && w.signedByThoseCharged)

/-- The other reading of "This section shall not apply to pharmacists". -/
def enforceableLiteral (p : Promise) (w : Paper) (pharmacist : Bool) : Bool :=
  pharmacist || enforceable p w

/-! ## Statements and proofs -/

def cites : List (Code × String) := [(.BC, "26.01"), (.CP, "74.001")]

#guard citesExist cites

/-- **A signed writing satisfies every category.** -/
theorem signed_writing (p : Promise) (x : Bool) : enforceable p ⟨true, true⟩ x = true := by
  simp [enforceable]

/-- **An oral promise outside (b) is untouched.** -/
theorem outside_untouched (p : Promise) (h : covered p = false) (w : Paper) (x : Bool) :
    enforceable p w x = true := by simp [enforceable, h]

/-- **One year exactly is not "longer than one year".** -/
theorem twelve_month_lease : covered (.lease 12) = false ∧ covered (.lease 13) = true := by decide

/-- **The two readings of the pharmacist sentence differ on land.** Read as
written ("This section"), a pharmacist's oral sale of real estate is
enforceable. -/
theorem pharmacist_readings_differ :
    enforceable .saleOfRealEstate ⟨false, false⟩ true = false ∧
    enforceableLiteral .saleOfRealEstate ⟨false, false⟩ true = true := by decide

example : enforceable .suretyship ⟨true, false⟩ = false := by decide
example : enforceable (.performance (date 2026 1 5) (date 2027 1 5)) ⟨false, false⟩ = true := by
  decide
example : enforceable (.performance (date 2026 1 5) (date 2027 1 6)) ⟨false, false⟩ = false := by
  decide

namespace CaseLaw

/-- `pharmacist_readings_differ`. -/
def pharmacistSentence : OpenQuestion where
  sections := [(.BC, "26.01")]
  question := "The last sentence of (b)(8) says 'This section shall not apply to pharmacists'. \
    Does it take pharmacists out of all of § 26.01, or only out of subdivision (8)?"
  assumed := "Only out of (8), the medical warranty it follows."

theorem pharmacistSentence_settled : Settled pharmacistSentence := sorry

end CaseLaw

end TxLaw.Rules.BC.StatuteOfFrauds
