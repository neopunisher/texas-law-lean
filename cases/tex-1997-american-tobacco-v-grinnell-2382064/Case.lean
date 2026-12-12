import TxLaw.Cases.Harness
import TxLaw.Rules.BC.SalesDepositAndLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1997-american-tobacco-v-grinnell-2382064/case.md`, formalized. -/

namespace Cases.C2382064

open TxLaw.Rules.BC.SalesDepositAndLimitations

#date "Grinnell filed suit (August assumed)" (date 1985 8 1)

/-- Months from the origin. -/
def mo (y m : Nat) : Nat := y * 12 + (m - 1)

def noTerm : Agreement := {}

/-- An implied warranty claim on a pack delivered in month `t`; cancer found July 1985. -/
def sale (t : Nat) : Claim := { kind := .warranty, tenderAt := t, discoveredAt := mo 1985 7 }

def first : Claim := sale (mo 1952 6)
def recent : Claim := sale (mo 1984 6)
def filed : Nat := mo 1985 8

#rules recent noTerm

#claim "Implied warranty claims on sales within four years before suit are not barred" :
  timely noTerm recent none filed = true ∧ timely noTerm (sale (mo 1981 8)) none filed = true

#claim "Implied warranty claims on older sales, such as those of 1952, are barred" :
  timely noTerm first none filed = false ∧ timely noTerm (sale (mo 1981 7)) none filed = false

#rejected "The 1952 sales' claim accrued on the July 1985 diagnosis" :
  timely noTerm first none filed = true

end Cases.C2382064
