import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CriminalMischief
open TxLaw.Rules TxLaw.Cases

/-! State v. Gallegos (Tex. App.—El Paso 2015). See case.md. -/

namespace Cases.C4287048

#date "the offense was committed" (date 2011 6 26)

/-- The Mazda's door handle, repaired for $120. -/
def handle : PE.CriminalMischief.Facts := { loss := 120_00, act := .damaged }

#rules handle

#claim "$120 of damage is a class B misdemeanor" :
  PE.CriminalMischief.gradeLiteral handle = .classB

#rejected "The jury's class A misdemeanor, on a loss of $120" :
  PE.CriminalMischief.gradeLiteral handle = .classA

#rejected "The trial court's acquittal: no offense of criminal mischief" :
  PE.CriminalMischief.offense handle = false

end Cases.C4287048
