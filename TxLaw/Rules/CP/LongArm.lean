import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code §§ 17.041–17.045: serving a nonresident

From the official text, current through 2025.

**Modelled.** Doing business (§ 17.042), service on the person in charge
(§ 17.043), the secretary of state as agent (§ 17.044(a), (b)) and the mailing
it must do (§ 17.045(a), (d)).

**Due process.** The statute reaches as far as federal due process allows:
its requirements are satisfied if the exercise of personal jurisdiction
comports with due process (*CSR Ltd. v. Link*, 925 S.W.2d 591, 594 (Tex.
1996)). Whether it comports is an input here, a court's finding.

**Not modelled.** The due-process test itself (minimum contacts, fair play),
which is a separate limit on all of it: a listed act does not show that
jurisdiction comports with due process. Also § 17.044(c)–(d) for estates and
guardians. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.LongArm

/-- § 17.042's three acts. "In addition to other acts that may constitute doing
business": the list is not exclusive, and the other acts reach as far as due
process allows (*CSR v. Link*). -/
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
  /-- The exercise of personal jurisdiction over the nonresident would comport
  with federal due process (a finding). `false` means no such finding. -/
  dueProcessAllows : Bool := false
  deriving DecidableEq, Repr

/-- § 17.042, as far as *CSR v. Link* reads it: a listed act, another act found
to be doing business, or jurisdiction that would comport with due process. -/
def doesBusiness (c : Contacts) : Bool :=
  (c.contractWithTexan && c.performanceInTexas) || c.tortInTexas || c.recruitsTexans ||
    c.otherBusiness || c.dueProcessAllows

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

/-- **A contract with a Texan performed wholly elsewhere is not enough** under (1),
with no other act and no finding on due process. -/
theorem performance_needed : doesBusiness { contractWithTexan := true } = false := by decide

/-- **Jurisdiction that comports with due process meets the statute**, whether or
not a listed act is shown. -/
theorem due_process_suffices (c : Contacts) (h : c.dueProcessAllows = true) :
    doesBusiness c = true := by
  simp [doesBusiness, h]

-- The same contract, where jurisdiction would comport with due process.
example : doesBusiness { contractWithTexan := true, dueProcessAllows := true } = true := by
  decide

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

-- No listed act, but a finding that jurisdiction comports with due process.
def reachedByDueProcess : Nonresident := { contacts := { dueProcessAllows := true } }
example : secretaryIsAgent reachedByDueProcess false = true := by decide

namespace CaseLaw

/-- `doesBusiness`. -/
def longArmReach : OpenQuestion where
  sections := [(.CP, "17.042")]
  question := "§ 17.042 lists acts 'in addition to other acts that may constitute doing \
    business'. Does the statute reach as far as due process allows?"
  assumed := "As far as federal due process allows (`Contacts.dueProcessAllows`), beyond the listed \
    acts; first written as leaving other acts to a finding (`otherBusiness`)."

def longArmReach_ruling : Ruling longArmReach where
  citation := "CSR Ltd. v. Link, 925 S.W.2d 591 (Tex. 1996)"
  opinion := 1768224
  court := .highest
  words := "Consequently, the requirements of the Texas long-arm statute are satisfied if the exercise \
    of personal jurisdiction comports with federal due process limitations."
  holding := "The long-arm statute reaches as far as federal due process allows, so its doing-business \
    requirement is met whenever the exercise of personal jurisdiction comports with due \
    process."
  changed := true
  currency := "Sec. 17.042 has not been amended since its 1985 codification."

end CaseLaw

end TxLaw.Rules.CP.LongArm
