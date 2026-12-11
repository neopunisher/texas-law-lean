import TxLaw.Cases.Harness
import TxLaw.Rules.PR.MechanicsLienDeadlines
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1992-valdez-v-diamond-shamrock/case.md`, formalized. -/

namespace Cases.ValdezVDiamondShamrock

#date "Valdez last performed work (August 1986)" (date 1986 8 31)

/-- Valdez, a concrete subcontractor to the general contractor Ambassador on
a commercial development, finished work in August 1986. -/
def valdez : PR.MechanicsLienDeadlines.DerivFacts :=
  { project := .other,
    lastLabor := { year := 1986, month := 8, day := 31 },
    fabDue := none,
    retainage := false,
    originalEnded := { year := 1986, month := 8, day := 31 } }

def filed : PR.MechanicsLienDeadlines.Date := { year := 1986, month := 9, day := 16 }

#rules valdez

#claim "Valdez timely filed a mechanic's lien affidavit to perfect his lien on September 16, 1986" :
  filed.le (PR.MechanicsLienDeadlines.S003.e PR.MechanicsLienDeadlines.noHolidays
    (PR.MechanicsLienDeadlines.S052.derivative valdez)) = true

end Cases.ValdezVDiamondShamrock
