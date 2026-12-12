import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CriminalMischief
open TxLaw.Rules TxLaw.Cases

/-! Campbell v. State (Tex. Crim. App. 2014). See case.md. -/

namespace Cases.C2949770

#date "the offense was committed" (date 2009 3 28)

/-- The restaurant, on the owner's $1,000,000 replacement figure. -/
def byReplacement : PE.CriminalMischief.Facts := { loss := 1_000_000_00, act := .damaged }

/-- The same, on the insurer's figure of about $400,000. -/
def byInsurance : PE.CriminalMischief.Facts := { loss := 400_000_00, act := .damaged }

#rules byReplacement

#claim "Burning down the restaurant, on the replacement figure, is first degree criminal mischief" :
  PE.CriminalMischief.gradeLiteral byReplacement = .first

#claim "The same on the insurance figure" :
  PE.CriminalMischief.gradeLiteral byInsurance = .first

end Cases.C2949770
