import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code §§ 17.041–17.045: serving a nonresident

From the official text, current through 2025.

**Modelled.** Doing business (§ 17.042), service on the person in charge
(§ 17.043), the secretary of state as agent (§ 17.044(a), (b)) and the mailing
it must do (§ 17.045(a), (d)).

**Not modelled.** Due process (minimum contacts), which limits all of it;
§ 17.044(c)–(d) for estates and guardians. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.LongArm

/-- § 17.042's three acts. "In addition to other acts that may constitute doing
business": the list is not exclusive. -/
structure Contacts where
  /-- (1): a contract with a Texas resident. -/
  contractWithTexan : Bool := false
  /-- (1): either party is to perform it in whole or part in Texas. -/
  performanceInTexas : Bool := false
  /-- (2): a tort committed in whole or part in Texas. -/
  tortInTexas : Bool := false
  /-- (3): recruiting Texas residents for employment anywhere. -/
  recruitsTexans : Bool := false
  /-- Another act that amounts to doing business (a finding). -/
  otherBusiness : Bool := false
  deriving DecidableEq, Repr

def doesBusiness (c : Contacts) : Bool :=
  (c.contractWithTexan && c.performanceInTexas) || c.tortInTexas || c.recruitsTexans ||
    c.otherBusiness

structure Nonresident where
  contacts : Contacts
  /-- A statute requires it to designate or keep a resident agent. -/
  agentRequired : Bool := false
  /-- It has one or more resident agents for service. -/
  hasAgent : Bool := false
  /-- Two failed attempts on different business days, on each agent. -/
  twoFailedAttemptsOnEach : Bool := false
  regularPlaceOfBusiness : Bool := false
  /-- (a)(3): became a nonresident after the cause arose and before suit. -/
  leftAfterCause : Bool := false
  deriving Repr

/-- § 17.043: service on the person in charge of the business. -/
def mayServePersonInCharge (n : Nonresident) (arisesFromBusiness : Bool) : Bool :=
  arisesFromBusiness && !n.agentRequired

/-- § 17.044(a)(1)–(3). -/
def secretaryUnderA (n : Nonresident) : Bool :=
  ((n.agentRequired || doesBusiness n.contacts) && !n.hasAgent) ||
    (n.hasAgent && n.twoFailedAttemptsOnEach) ||
    (!n.agentRequired && n.leftAfterCause)

/-- § 17.044(b). -/
def secretaryUnderB (n : Nonresident) (arisesFromBusiness : Bool) : Bool :=
  doesBusiness n.contacts && !n.regularPlaceOfBusiness && !n.hasAgent && arisesFromBusiness

def secretaryIsAgent (n : Nonresident) (arisesFromBusiness : Bool) : Bool :=
  secretaryUnderA n || secretaryUnderB n arisesFromBusiness

/-- § 17.045(a) and (d): what the papers and the mailing need. -/
def noticeGood (statesHomeAddress mailed registeredOrCertifiedReceipt : Bool) : Bool :=
  statesHomeAddress && mailed && registeredOrCertifiedReceipt

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.CP, "17.041"), (.CP, "17.042"), (.CP, "17.043"), (.CP, "17.044"), (.CP, "17.045")]

#guard citesExist cites

/-- **A contract with a Texan performed wholly elsewhere is not enough** under (1). -/
theorem performance_needed : doesBusiness { contractWithTexan := true } = false := by decide

/-- **(b) adds nothing to (a)(1) as agent**: whoever (b) reaches, (a) already does. -/
theorem b_within_a (n : Nonresident) (x : Bool) (h : secretaryUnderB n x = true) :
    secretaryUnderA n = true := by
  simp only [secretaryUnderB, Bool.and_eq_true, Bool.not_eq_true'] at h
  obtain ⟨⟨⟨hb, _⟩, ha⟩, _⟩ := h
  simp [secretaryUnderA, hb, ha]

def recruiter : Nonresident := { contacts := { recruitsTexans := true } }
example : secretaryIsAgent recruiter false = true := by decide
example : mayServePersonInCharge recruiter true = true := by decide
example : noticeGood true true false = false := by decide

namespace CaseLaw

/-- `doesBusiness`. -/
def longArmReach : OpenQuestion where
  sections := [(.CP, "17.042")]
  question := "§ 17.042 lists acts 'in addition to other acts that may constitute doing \
    business'. Does the statute reach as far as due process allows?"
  assumed := "The other acts are left to a finding (`otherBusiness`)."

theorem longArmReach_settled : Settled longArmReach := sorry

end CaseLaw

end TxLaw.Rules.CP.LongArm
