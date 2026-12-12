import TxLaw.Cases.Harness
import TxLaw.Rules.LA.EmploymentDiscriminationRemedies
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.LA.EmploymentDiscriminationRemedies

/-! The facts of `case.md`, formalized. -/

namespace Cases.C894587

#date "the termination that ended the harassment claim" (date 1994 12 31)

/-- A private employer with about 1,000 employees. -/
def roche : Respondent :=
  { workforce := { current := List.replicate 52 1000, preceding := List.replicate 52 1000 } }

def jury : Finding := { intentional := true, maliceOrRecklessIndifference := true }

/-- The jury's awards on the harassment claim. -/
def award : Award :=
  { backPay := 835_963_00, nonpecuniary := 500_000_00, punitive := 8_000_000_00 }

#rules roche jury award

#claim "The cap for an employer of Roche's size is $300,000" :
  cap (employeesForCap roche.workforce) = 300_000_00

#claim "Statutory recovery of mental anguish and punitive damages is capped at $300,000" :
  recovery roche jury award = 300_000_00

end Cases.C894587
