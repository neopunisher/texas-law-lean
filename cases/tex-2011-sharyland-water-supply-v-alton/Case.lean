import TxLaw.Cases.Harness
import TxLaw.Rules.CP.ProportionateResponsibility
open TxLaw.Rules TxLaw.Cases

/-! Sharyland Water Supply Corp. v. City of Alton, 354 S.W.3d 407 (Tex. 2011),
No. 09-0223. The facts of `case.md`, formalized. -/

namespace Cases.SharylandWaterSupplyVAlton

-- "Construction was completed in 1999. A year later, Sharyland sued"; day not stated.
#date "the suit was filed (2000; day not stated)" (date 2000 6 1)

def carterBurgess : CP.ProportionateResponsibility.Defendant := { pct := 20 }
def cris : CP.ProportionateResponsibility.Defendant := { pct := 40 }
def turnerCollie : CP.ProportionateResponsibility.Defendant := { pct := 40 }

/-- Negligence against the contractors: $14,000 past + $1,125,000 future
repair costs. No percentage for Sharyland is reported. -/
def negligence : CP.ProportionateResponsibility.Case :=
  { damages := 1_139_000_00, claimant := 0,
    defendants := [carterBurgess, cris, turnerCollie] }

#rules negligence carterBurgess
#rules negligence cris

#claim "Supreme Court: Carter & Burgess (20%) is not jointly and severally liable" :
  CP.ProportionateResponsibility.s013b carterBurgess = false
#claim "Supreme Court: Cris (40%) is not jointly and severally liable" :
  CP.ProportionateResponsibility.s013b cris = false
#claim "Supreme Court: Turner, Collie & Braden (40%) is not jointly and severally liable" :
  CP.ProportionateResponsibility.s013b turnerCollie = false

#rejected "Trial court (reversed): the contractors are jointly and severally liable (Cris)" :
  CP.ProportionateResponsibility.s013b cris = true

end Cases.SharylandWaterSupplyVAlton
