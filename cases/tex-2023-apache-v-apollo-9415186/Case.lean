import TxLaw.Cases.Harness
import TxLaw.Rules.GV.ComputationOfTime
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2023-apache-v-apollo-9415186/case.md`, formalized. -/

namespace Cases.C9415186

#date "the lease took effect" (date 2007 1 1)

/-- The lease's effective date, the date "from" which the term is measured. -/
def effective : Date := ⟨2007, 1, 1⟩

/-- Primary term, in years. -/
def primaryYears : Nat := 3

/-- Drilling years after the primary term through the one not satisfied
(2010 to 2015). -/
def drillingYears : Nat := 6

#rules in GV.ComputationOfTime effective primaryYears

#claim "The primary term expired on 1 January 2010" :
  GV.ComputationOfTime.yearsEnd effective primaryYears = ⟨2010, 1, 1⟩

#rejected "The primary term expired on 31 December 2009 (the memorandum's date)" :
  GV.ComputationOfTime.yearsEnd effective primaryYears = ⟨2009, 12, 31⟩

#claim "The North Block expired on 1 January 2016" :
  GV.ComputationOfTime.yearsEnd (GV.ComputationOfTime.yearsEnd effective primaryYears)
    drillingYears = ⟨2016, 1, 1⟩

#rejected "The North Block expired on 31 December 2015" :
  GV.ComputationOfTime.yearsEnd (GV.ComputationOfTime.yearsEnd effective primaryYears)
    drillingYears = ⟨2015, 12, 31⟩

end Cases.C9415186
