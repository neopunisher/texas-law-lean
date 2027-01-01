import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code § 31.002: turnover to collect a judgment

From the official text, current through 2025 (last amended 2019).

**Not modelled.** Which property is exempt (Property Code chs. 41–42; a
finding), receivers' powers, and notice. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.TurnoverRelief

structure Property where
  /-- The judgment debtor owns it, including a present or future right to it. -/
  debtorOwns : Bool
  /-- Exempt from attachment, execution or seizure. -/
  exempt : Bool
  /-- It is the proceeds or disbursement of property exempt under a statute. -/
  proceedsOfExempt : Bool := false
  deriving DecidableEq, Repr

/-- (a): aid is available. -/
def entitled (p : Property) : Bool := p.debtorOwns && !p.exempt

/-- (b) and (f): may an order reach it? `childSupport`: the judgment is for
child support. -/
def mayOrder (p : Property) (childSupport : Bool) : Bool :=
  entitled p && (!p.proceedsOfExempt || childSupport)

/-- (g): a receiver's rights attach to an account at a financial institution
only once it is served. -/
def receiverAttaches (atFinancialInstitution certifiedCopyServed : Bool) : Bool :=
  !atFinancialInstitution || certifiedCopyServed

/-- (h): an order need not name the property. -/
def orderValid (_namesSpecificProperty : Bool) : Bool := true

/-! ## Statements and proofs -/

def cites : List (Code × String) := [(.CP, "31.002"), (.FI, "59.008"), (.PR, "42.0021")]

#guard citesExist cites

/-- **Exempt property is out of reach even for child support**: (f) lifts only
the bar on its proceeds. -/
theorem exempt_out_of_reach (p : Property) (b : Bool) (h : p.exempt = true) :
    mayOrder p b = false := by simp [mayOrder, entitled, h]

def proceeds : Property := { debtorOwns := true, exempt := false, proceedsOfExempt := true }
example : mayOrder proceeds false = false := by decide
example : mayOrder proceeds true = true := by decide
example : receiverAttaches true false = false := by decide

end TxLaw.Rules.CP.TurnoverRelief
