import TxLaw.Harris.Code
import TxLaw.Rules.Core

/-!
# Shared vocabulary for Harris County rules blocks

A rules block for the county code cites provisions by chapter number and the
site's anchor name, e.g. `(19, "Sec_4.07_Conditions_Of_A_Class_\"II\"_Permit")`,
and checks with `#guard countyCitesExist countyCites` that each one is in
`TxLaw.Harris.code`. A block that also leans on state law lists those sections
in `cites : List (Code × String)` and checks them with `TxLaw.Rules.citesExist`.

Money is in cents (`TxLaw.Rules.Cents`), as in the state blocks.
-/

namespace TxLaw.Harris.Rules

open TxLaw.Rules

/-- Is every cited county provision in the code? Use with `#guard`. -/
def countyCitesExist (cites : List (Nat × String)) : Bool :=
  cites.all fun (n, name) =>
    code.any fun ch => ch.num == n && ch.provisions.any fun p => p.key == keyOf name

end TxLaw.Harris.Rules
