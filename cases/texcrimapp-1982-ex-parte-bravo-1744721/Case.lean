import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! *Ex parte Bravo*, 702 S.W.2d 189 (Tex. Crim. App. 1982). Facts in `case.md`. -/

namespace Cases.C1744721

#date "the application was filed (stand-in day)" (date 1982 6 1)
def filed : Day := date 1982 6 1

/-- A juror excused over an exception; not raised on appeal. -/
def complaint : CR.HabeasCorpus.Claim := { ground := .constitutional, couldHaveAppealed := true }

def application (d : Day) : CR.HabeasCorpus.Application :=
  { judgment := { disposition := .death }, filed := d, claim := complaint }

#rules (application filed) complaint filed

#claim "Filed before 1 September 1995, the death-sentence application is an art. 11.07 one" :
  CR.HabeasCorpus.vehicleOn filed (application filed).judgment = .art1107

#disputed "The death-sentenced applicant's art. 11.07 application is decided on the merits"
  "Art. 11.07 has no words on cognizability. The block applies today's forfeiture rule (Townsend, 2004) whatever the filing day." :
  CR.HabeasCorpus.screen1107 (application filed) = .merits

#disputed "Constitutional error may be raised by habeas though not raised on direct appeal"
  "Art. 11.07 has no words on cognizability. The block applies today's forfeiture rule (Townsend, 2004) whatever the filing day." :
  CR.HabeasCorpus.cognizable filed complaint = true

end Cases.C1744721
