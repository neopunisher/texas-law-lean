import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! *Ex parte Barfield* (Tex. Crim. App. 1985). Facts in `case.md`. -/

namespace Cases.C1714535

#date "the application was filed (stand-in day)" (date 1985 1 1)
def filed : Day := date 1985 1 1

/-- No evidence of the date of the second prior felony's offense. -/
def complaint : CR.HabeasCorpus.Claim := { ground := .constitutional, couldHaveAppealed := true }

def application (d : Day) : CR.HabeasCorpus.Application := { filed := d, claim := complaint }

#rules (application filed) complaint filed

#disputed "A no-evidence complaint may be raised by habeas corpus after appeal and is decided"
  "The no-evidence route is case law on which art. 11.07 has no words; the block applies forfeiture and does not model it." :
  CR.HabeasCorpus.screen1107 (application filed) = .merits

end Cases.C1714535
