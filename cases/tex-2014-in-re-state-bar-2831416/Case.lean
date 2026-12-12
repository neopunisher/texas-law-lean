import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2014-in-re-state-bar-2831416/case.md`, formalized. -/

namespace Cases.C2831416

open TxLaw.Rules.CR.PleasAndWaivers

#date "the decision" (date 2014 8 22)
def decided : Day := date 2014 8 22

/-- Art. 55.01: the acquitted person's right to expunction. -/
def expunctionRight : Right := .otherStatutory

#rules expunctionRight (Charge.felony) decided

#claim "Art. 1.14(a): the acquitted defendant may waive his expunction rights" :
  mayWaive expunctionRight .felony decided = true

end Cases.C2831416
