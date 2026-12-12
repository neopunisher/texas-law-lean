import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2457440

#date "the plea of guilty was taken (between June 19, 1975 and August 29, 1977)" (date 1976 1 1)
def pleaDay : Day := date 1976 1 1

/-- A felony plea of guilty (to a jury; the block has no field for that). -/
def context : PleaContext := {}

/-- No inquiry about fear or persuasion; only "Have you been promised anything". -/
def state : PleaState := { askedAboutFear := false, askedAboutPersuasion := false }

#rules context pleaDay
#rules state pleaDay

#claim "The plea could be accepted without the former fear and persuasion inquiries" :
  mayAcceptPlea state pleaDay = true

#rejected "Appellant: the former version's inquiries had to be made before the plea was accepted" :
  mayAcceptPlea state pleaDay = false

#disputed "On a plea before a jury the 'not binding' admonishment was not necessary"
  "Art. 26.13(a) says the court 'shall admonish' of it before accepting a plea of guilty, with no exception for a plea to a jury" :
  required context pleaDay .notBinding = false

end Cases.C2457440
