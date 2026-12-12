import TxLaw.Cases.Harness
import TxLaw.Rules.GV.PersonalInformationExceptions
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.GV.PersonalInformationExceptions

/-! The facts of `cases/tex-2010-comptroller-v-attorney-general/case.md`, formalized. -/

namespace Cases.TexComptrollerVAttorneyGeneral

#date "the payroll request was made (before the 2006 ruling; no day given)" (date 2005 12 31)

def asked : Day := date 2005 12 31

/-- A state employee on no special list, hired in 2000, who never chose. -/
def silent : Person := { ties := [{ position := .governmentalBodyStaff }] }

/-- The same employee who refused public access within 14 days of hire. -/
def elected : Person :=
  { silent with choice024 := some { triggered := date 2000 3 1,
                                    stated := some (date 2000 3 1, true) } }

#rules elected Info.dateOfBirth Record.governmentalBody asked

#claim "Block, not the holding: date of birth is not excepted by § 552.117, even with an election" :
  excepted117 elected .dateOfBirth .governmentalBody asked = false

#claim "Block, not the holding: nor confidential under § 552.1175 for an ordinary employee" :
  confidential1175 { elected with chooses1175 := true, form1175 := true, evidence1175 := true }
    .dateOfBirth .governmentalBody = false

#claim "Block, not the holding: the home address of an employee who elected is excepted" :
  excepted117 elected .homeAddress .governmentalBody asked = true

#claim "Block, not the holding: the home address of one who never chose is not" :
  excepted117 silent .homeAddress .governmentalBody asked = false

end Cases.TexComptrollerVAttorneyGeneral
