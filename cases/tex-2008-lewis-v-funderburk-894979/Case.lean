import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2008-lewis-v-funderburk-894979/case.md`, formalized. -/

namespace Cases.C894979

/-- Stand-in: the filing date is not stated (after 1 September 2003). -/
def filed : Day := date 2004 6 1
#date "the suit was filed (stand-in; not stated)" (date 2004 6 1)

/-- The osteopath's report, served during the extension. -/
def osteopath : Report := { served := addDays filed 140, author := .other }

/-- The reports on file when the second motion was decided: the thank-you
letter (no opinion on anything) and the osteopath's report. -/
def reportsOnFile (d : Day) : List Report :=
  [{ served := addDays d 100, opinesClaimHasMerit := false, statesStandard := false,
     statesBreach := false, explainsCausation := false }, osteopath]

#rules ({ claim := { defendant := .physician, duringPatientCare := true },
          filed := filed, reports := reportsOnFile filed,
          decided := addDays filed 200 } : ReportCase)

#claim "The denial of the second motion to dismiss may be appealed" :
  denialAppealable true false (!(reportsOnFile filed).isEmpty) = true

#rejected "Court of appeals: no jurisdiction over the order denying the second motion" :
  denialAppealable true false (!(reportsOnFile filed).isEmpty) = false

end Cases.C894979
