import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-1998-stary-v-debord-2433412/case.md`, formalized. -/

namespace Cases.C2433412

#date "the trial court struck the derivative claims (stand-in day)" (date 1996 5 1)

def signed : Day := date 1996 5 1

/-- The order granting the motion to strike the derivative claims. -/
def order (d : Day) : Order :=
  { signed := d, actionFiled := date 1995 1 1, motion := .strikeDerivativeClaim,
    outcome := .granted }

#rules (order signed)

#claim "The order striking the derivative claims is not appealable by right" :
  appealableByRight (order signed) = false

#rejected "The court of appeals: jurisdiction under former § 51.014(3), class certification" :
  3 ∈ subdivisions (order signed)

end Cases.C2433412
