import TxLaw.Rules.Core

/-!
# Property Code §§ 24.002 and 24.007: forcible detainer and appeal

From the official text, current through 2025. Notice to vacate (§ 24.005) is
the block `EvictionNotice`.

**Not modelled.** § 24.001 (forcible entry), the amount of the bond and how days
are counted. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.ForcibleDetainer

inductive Occupant where
  /-- (a)(1): a tenant or subtenant holding over, "wilfully and without force". -/
  | holdover (wilful withoutForce : Bool)
  /-- (a)(2): at will or by sufferance, including at foreclosure of a superior lien. -/
  | atWillOrSufferance
  /-- (a)(3): a tenant of one who entered by force. -/
  | tenantOfForcibleEntrant
  | other
  deriving DecidableEq, Repr

def withinSection : Occupant → Bool
  | .holdover w f => w && f
  | .atWillOrSufferance | .tenantOfForcibleEntrant => true
  | .other => false

/-- (a) and (b): refusing to surrender possession on a written demand by a
person entitled to it, complying with § 24.005. -/
def forcibleDetainer (o : Occupant) (writtenDemand entitledPerson complies24005 refuses : Bool) :
    Bool :=
  withinSection o && writtenDemand && entitledPerson && complies24005 && refuses

/-- § 24.007: may the county court's judgment be appealed on possession? -/
def possessionAppealable (residentialOnly : Bool) : Bool := residentialOnly

/-- § 24.007: stayed only by a supersedeas bond filed within 10 days of signing. -/
def stayed (signed : Day) (bondFiled : Option Day) : Bool :=
  bondFiled.any (fun f => f ≤ signed.plus 10)

/-! ## Statements and proofs -/

def cites : List (Code × String) := [(.PR, "24.002"), (.PR, "24.005"), (.PR, "24.007")]

#guard citesExist cites

/-- **No bond, no stay.** -/
theorem no_bond_no_stay (s : Day) : stayed s none = false := rfl

/-- **No written demand, no forcible detainer.** -/
theorem demand_needed (o : Occupant) (e c r : Bool) : forcibleDetainer o false e c r = false := by
  simp [forcibleDetainer]

example : forcibleDetainer (.holdover true false) true true true true = false := by decide
example : forcibleDetainer .atWillOrSufferance true true true true = true := by decide
example : possessionAppealable false = false := by decide
example : stayed (date 2026 3 1) (some (date 2026 3 11)) = true := by decide
example : stayed (date 2026 3 1) (some (date 2026 3 12)) = false := by decide

end TxLaw.Rules.PR.ForcibleDetainer
