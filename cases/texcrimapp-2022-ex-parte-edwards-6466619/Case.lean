import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2022-ex-parte-edwards-6466619/case.md`, formalized. -/

namespace Cases.C6466619

#date "the offense was committed" (date 2003 12 31)

/-- Aggravated sexual assault of an adult, as the indictment reads. -/
def onItsFace : CR.CriminalLimitations.Facts := { kind := .aggSexualAssault, grade := .first }

/-- The same with the DNA exception the State relied on. -/
def withDna : CR.CriminalLimitations.Facts := { onItsFace with dna := true }

def dates : CR.CriminalLimitations.Dates :=
  { committed := date 2003 12 31, presented := date 2017 1 1 }

#rules onItsFace dates (CR.CriminalLimitations.periodOf onItsFace)

#claim "General limitation: ten years" :
  CR.CriminalLimitations.periodOf onItsFace = .fromCommission 10

#claim "On its face the indictment is outside limitations" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf onItsFace) dates = false

#claim "With the DNA exception there is no limitation" :
  CR.CriminalLimitations.periodOf withDna = .noLimit

#claim "Amended to allege the exception, the prosecution is in time" :
  CR.CriminalLimitations.timely (CR.CriminalLimitations.periodOf withDna) dates = true

end Cases.C6466619
