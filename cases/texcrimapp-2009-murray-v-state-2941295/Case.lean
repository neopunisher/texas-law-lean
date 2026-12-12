import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2009-murray-v-state-2941295/case.md`, formalized. -/

namespace Cases.C2941295

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the appeal was decided" (date 2009 11 25)

/-- Penal Code § 32.32(b), as indicted. -/
def falseStatement : Offense :=
  { mental := .knowing,
    elements := ["makes a materially false or misleading written statement",
      "to obtain property or credit"] }

/-- Penal Code § 32.21(b). -/
def forgery : Offense :=
  { mental := .knowing,
    elements := ["forges a writing", "intent to defraud or harm another"] }

#rules forgery falseStatement

#claim "Forgery of a writing is not a lesser included offense of the false statement charged" :
  lesserIncluded forgery falseStatement = false

end Cases.C2941295
