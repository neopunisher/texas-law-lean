import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2400522

#date "the offense was committed (trial date not given)" (date 1966 9 23)

def trial : Trial := { capital := true, stateSeeksDeath := true }

/-- One of the 38: could never vote to impose death in any case. -/
def neverVenireman : Juror := { stances := [.neverDeath] }

/-- Reynolds, Wilson or Holt: scruples, answers not wholly clear. -/
def equivocal : Juror := { vacillates := true }

/-- Buckey: could never vote death for a teenager. -/
def buckey : Juror := { stances := [.wouldNotConsiderMaximum] }

#rules neverVenireman trial

#claim "A venireman who could never vote for death: State's challenge good" :
  challengeable trial neverVenireman .state = true

#claim "Equivocal veniremen: sustaining the State's challenge is upheld" :
  rulingUpheld trial equivocal .state true = true

#claim "Buckey, who could never vote death for a teenager, was challengeable by the State" :
  challengeable trial buckey .state = true

end Cases.C2400522
