import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! *Ex parte Glenn*, 690 S.W.2d 578 (Tex. Crim. App. 1985). Facts in `case.md`. -/

namespace Cases.C1782253

#date "the application was filed (stand-in day)" (date 1983 1 1)
def filed : Day := date 1983 1 1

/-- Parole revoked without the hearing former art. 42.12 § 22 gave. -/
def statutoryGround (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d,
    claim := { attacks := .sentenceAdministration, ground := .statutoryOnly } }

#rules (statutoryGround filed)

#disputed "Relief on the statutory right to a parole revocation hearing"
  "Art. 11.07 has no words on cognizability; today's case law (Carter, 2017), which the block applies to all dates, bars a purely statutory complaint." :
  CR.HabeasCorpus.screen1107 (statutoryGround filed) = .merits

end Cases.C1782253
