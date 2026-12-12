import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2007-farmers-group-v-lubin-894855/case.md`, formalized. -/

namespace Cases.C894855

def signed : Day := date 2003 3 1
def filed : Day := date 2002 12 1

#date "the trial court signed the order appealed" (date 2003 3 1)

def certification : Order :=
  { signed := signed, actionFiled := filed, motion := .classCertification, outcome := .granted }

/-- Petitions filed March 2005 (the 1st stands in); no dissent or conflict relied
on. The appeal turns on construing Insurance Code art. 21.21. -/
def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := subdivisions certification, statuteConstruction := true,
    petitionFiled := some (date 2005 3 1) }

#rules certification
#rules review

#claim "The certification order was appealable under § 51.014(a)(3)" :
  subdivisions { certification with signed := signed } = [3]

#claim "§ 22.225(d) allows the petition for review filed in March 2005" :
  d_petitionAllowed { review with orderSigned := signed } = true

#claim "The Supreme Court has jurisdiction over the certification appeal" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C894855
