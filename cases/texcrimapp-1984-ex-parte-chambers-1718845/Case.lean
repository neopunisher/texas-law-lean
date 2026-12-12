import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! *Ex parte Chambers*, 688 S.W.2d 483 (Tex. Crim. App. 1984). Facts in `case.md`. -/

namespace Cases.C1718845

#date "the trial at which no objection was made" (date 1976 1 1)

/-- The objection rested on *Estelle v. Smith*, decided after the trial. -/
def omitted : CR.PleasAndWaivers.Right := .objectionNotYetAvailable

#rules omitted

#rejected "District court: the complaint was waived by failure to object at a trial held before Estelle v. Smith" :
  CR.PleasAndWaivers.lostBySilence omitted = true

#date "the application was filed (stand-in day)" (date 1983 1 1)
def filed : Day := date 1983 1 1

def complaint : CR.HabeasCorpus.Claim := { ground := .constitutional, newEvidence := true }

def application (d : Day) : CR.HabeasCorpus.Application :=
  { judgment := { disposition := .death }, filed := d, claim := complaint }

#rules (application filed) complaint filed

#claim "The Fifth Amendment complaint may be raised by habeas corpus" :
  CR.HabeasCorpus.cognizable filed complaint = true

#claim "The death-sentenced applicant's art. 11.07 application is decided on the merits" :
  CR.HabeasCorpus.screen1107 (application filed) = .merits

end Cases.C1718845
