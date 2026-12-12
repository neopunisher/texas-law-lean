import TxLaw.Authority
import TxLaw.Rules.GV.CodeConstructionWords

/-!
# Does a statute that lets a court act shut out other ways?

*S.C. v. M.B.*, 650 S.W.3d 428 (Tex. 2022): absent a compelling showing,
remedies remain intact and a district court's jurisdiction undisturbed.
*Estate of Long* (4 December 2026) applied it to Property Code § 112.054's
"a court may order": permission to the court, not an exclusive means.
-/

namespace TxLaw.Precedent.RemedialExclusivity

open TxLaw.Authority
open TxLaw.Rules.GV.CodeConstructionWords

def scVmb : Node :=
  { key := "650_SW3d_428__6478920", kind := .precedent
    cite := "S.C. v. M.B., 650 S.W.3d 428, 443 (Tex. 2022)"
    supplies := "Absent a compelling showing, a statute does not make its remedy exclusive or disturb other remedies."
    source := "data/raw/scotx/precedents/650_SW3d_428__6478920.txt"
    words := "Absent a compelling showing to the contrary, we presume that remedies remain intact"
    alsoRelies := ["Crosstex Energy Servs., L.P. v. Pro Plus, Inc., 430 S.W.3d 384 (Tex. 2014)",
      "Dubai Petroleum Co. v. Kazi, 12 S.W.3d 71 (Tex. 2000)"] }

structure Authorization where
  /-- How the statute grants the court its power. -/
  use : Use
  /-- The statute says the remedy is exclusive. -/
  expressExclusivity : Bool := false
  /-- Exclusivity follows by necessary implication. -/
  necessaryImplication : Bool := false
  deriving DecidableEq, Repr

/-- The statute displaces other recognized mechanisms for the same result. -/
def displacesOtherMechanisms (a : Authorization) : Bool :=
  a.expressExclusivity || a.necessaryImplication

/-- A bare grant of permission displaces nothing. -/
theorem bare_may_displaces_nothing :
    effect ({ word := .may } : Use) = .permission ∧
    displacesOtherMechanisms { use := { word := .may } } = false := by decide

end TxLaw.Precedent.RemedialExclusivity
