import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

namespace Cases.C1463709

#date "the appeal was decided by the court of appeals" (date 1998 1 1)

/-- Plea of guilty for deferred adjudication, later twelve years; general notice
of appeal; no pretrial written motion and no permission. The complaint on appeal
is the missing punishment hearing, which `BargainAppeal` cannot say. -/
def appeal : BargainAppeal :=
  { agreedRecommendation := true, withinRecommendation := true }

#rules appeal

#disputed "The punishment-hearing complaint could be appealed without the trial court's permission"
  "Art. 26.13(a)(3) reaches 'any matter in the case' and Rule 25.2(a)(2) says 'may appeal only'; neither excepts a complaint unrelated to the conviction (Feagin, Vidaurri)" :
  mayProsecuteAppeal appeal = true

end Cases.C1463709
