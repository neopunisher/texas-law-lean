import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-2006-anderson-v-state-2938370/case.md`. -/

namespace Cases.C2938370

#date "the plea was taken (date assumed; not in the opinion)" (date 2000 6 1)
def pleaDay : Day := date 2000 6 1
def decided : Day := date 2006 1 18

def plea : PleaContext := { charge := .felony, bargain := false, registrable := true }

/-- No registration admonishment at all; evidence of awareness "some, but not
conclusive". -/
def omitted : Complaint := { item := .registration, delivery := .omitted }

#rules plea omitted pleaDay decided

#claim "The sex-offender registration admonishment was required" :
  required plea pleaDay .registration = true

#claim "Total failure to admonish goes to a harm analysis on the whole record" :
  review plea omitted pleaDay decided = .weighed

#rejected "The omission is substantial compliance" :
  review plea omitted pleaDay decided = .substantialCompliance

#rejected "The violation of a mandatory statute reverses without regard to harm" :
  review plea omitted pleaDay decided = .reversible

end Cases.C2938370
