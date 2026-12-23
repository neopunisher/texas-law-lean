import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CivilLimitations

/-! The facts of `cases/scotus-2023-reed-v-goertz/case.md`, formalized.
The dates are stand-ins; the opinion gives none. -/

namespace Cases.Scotus2023ReedVGoertz

#date "the federal suit was filed (day not given; stand-in)" (date 2019 6 1)

/-- Stand-in: the trial court's denial of the art. 64 motion. -/
def trialDenied : Day := date 2014 11 1
/-- Stand-in: the Court of Criminal Appeals' denial of rehearing. -/
def rehearingDenied : Day := date 2019 4 1
/-- Stand-in: the § 1983 complaint, more than two years after `trialDenied`. -/
def filed : Day := date 2019 6 1

def fromRehearing : Facts :=
  { claim := { action := .personalInjury }, start := rehearingDenied, personalAction := true }
def fromTrialCourt : Facts :=
  { claim := { action := .personalInjury }, start := trialDenied, personalAction := true }

#rules fromRehearing fromTrialCourt filed

#claim "The period is two years" :
  period fromRehearing.claim = some { years := 2, clock := .accrual }

#claim "Counted from the trial court's denial (the Fifth Circuit's premise) the suit is late" :
  timely fromTrialCourt filed = some false

#claim "Counted from the denial of rehearing (the Court's rule) the suit is timely" :
  timely fromRehearing filed = some true

#rejected "The suit was late, as the Fifth Circuit held" :
  timely fromRehearing filed = some false

end Cases.Scotus2023ReedVGoertz
