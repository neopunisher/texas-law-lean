import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-tucker-v-state-1794507/case.md`, formalized. -/

namespace Cases.C1794507

open CR.PleasAndWaivers

#date "the plea of guilty was taken" (date 1976 10 25)
def pleaDay : Day := date 1976 10 25

def plea : PleaContext := {}
/-- The range of punishment, which the trial court gave. -/
def rangeGiven : Complaint := { item := .range, delivery := .correct }

#rules plea rangeGiven pleaDay

#claim "Only the range and not-binding admonishments were required; the warning complained of was not" :
  requiredList plea pleaDay = [.range, .notBinding]

#claim "No error in the admonishment on the range" :
  (review plea rangeGiven pleaDay (date 1977 10 19)).upheld = some true

#date "the first taking" (date 1976 4 10)
def committed : Day := date 1976 4 10

/-- The two takings, in cents, as one scheme. -/
def takings : List Nat := [150_00, 176_25]
def theft : Theft.Facts := { value := Theft.aggregate takings }

#rules theft committed

#claim "Aggregated under § 31.09, the value passes the $200 felony line, though neither taking does" :
  (200_00 ≤ Theft.aggregate takings ∧ takings.all (· < 200_00) = true)

#claim "Third degree felony theft" :
  Theft.gradeOn committed theft = some .third

end Cases.C1794507
