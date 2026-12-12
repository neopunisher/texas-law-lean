import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1496323

#date "the appeal was taken (stand-in day)" (date 1989 1 1)

/-- The sufficiency-of-evidence point on a bargained nolo plea. -/
def sufficiency : BargainAppeal :=
  { pleaded := true, agreedRecommendation := true, withinRecommendation := true,
    pretrialWrittenMotion := false, permissionGiven := false }

#rules sufficiency

#claim "Sufficiency could be appealed only with permission or a pretrial written motion" :
  needsPermission sufficiency = true

#claim "The Court of Appeals could not review sufficiency" :
  mayProsecuteAppeal sufficiency = false

#rejected "Court of Appeals: the general notice let it review sufficiency" :
  mayProsecuteAppeal sufficiency = true

end Cases.C1496323
