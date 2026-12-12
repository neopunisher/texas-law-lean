import TxLaw.Authority
import TxLaw.Precedent.Standing

/-!
# Taxpayer standing: a suit to stop an illegal expenditure

*Andrade v. Venable*, 372 S.W.3d 134 (Tex. 2012); *Jones v. Turner*, 646 S.W.3d
318 (Tex. 2022); *Perez v. Turner*, 653 S.W.3d 191 (Tex. 2022). The plaintiff
is a taxpayer, public funds are spent on an allegedly illegal activity, and the
expenditure would not otherwise be made; money the law directs to one service
and spent on another counts.

It is consulted only when the ordinary test fails (*Busse*, in
`TxLaw.Precedent.Standing`).
-/

namespace TxLaw.Precedent.TaxpayerStanding

open TxLaw.Authority
open TxLaw.Precedent

def andrade : Node :=
  { key := "372_SW3d_134", kind := .precedent
    cite := "Andrade v. Venable, 372 S.W.3d 134, 138-39 (Tex. 2012) (per curiam)"
    supplies := "Spending on something related to the illegal conduct is not enough: the challenged activity must involve an expenditure that would not otherwise be made."
    source := "data/raw/scotx/precedents/372_SW3d_134.txt"
    words := "involves an expenditure of public funds that would not otherwise be made."
    alsoRelies := ["Williams v. Lara, 52 S.W.3d 171 (Tex. 2001)"] }

def jones : Node :=
  { key := "646_SW3d_318", kind := .precedent
    cite := "Jones v. Turner, 646 S.W.3d 318, 323-25 (Tex. 2022)"
    supplies := "Money the law requires be directed to a specific service, alleged to be spent elsewhere, is an illegal expenditure."
    source := "data/raw/scotx/precedents/646_SW3d_318.txt"
    words := "when the law requires that a certain amount of money be directed to a specific service, and the plaintiff alleges that it is being directed and spent elsewhere"
    restsOn := ["372_SW3d_134"] }

def perez : Node :=
  { key := "653_SW3d_191", kind := .precedent
    cite := "Perez v. Turner, 653 S.W.3d 191, 199-200 (Tex. 2022)"
    supplies := "Taxpayer standing is a narrow exception, pleaded strictly: funds spent on an allegedly illegal activity that would not otherwise be spent."
    source := "data/raw/scotx/precedents/653_SW3d_191.txt"
    words := "the public funds are being expended on an allegedly illegal activity."
    restsOn := ["372_SW3d_134", "646_SW3d_318"] }

/-- What a taxpayer suit alleges about the money. -/
structure Challenge where
  taxpayer : Bool
  /-- Public funds are spent on the activity challenged. -/
  fundsSpent : Bool
  /-- The activity is alleged to be illegal (its illegality is not decided on
  standing: *Perez*). -/
  allegedIllegal : Bool
  /-- The challenged activity costs more than doing without it (*Andrade*). -/
  addsExpenditure : Bool := false
  /-- The law directs money to a specific service and it is alleged spent
  elsewhere (*Jones*). -/
  directedElsewhere : Bool := false
  deriving DecidableEq, Repr

/-- An expenditure that would not otherwise be made. -/
def notOtherwiseMade (c : Challenge) : Bool := c.addsExpenditure || c.directedElsewhere

def taxpayerStanding (c : Challenge) : Bool :=
  c.taxpayer && c.fundsSpent && c.allegedIllegal && notOtherwiseMade c

/-- *Busse*'s order: the ordinary test, then the taxpayer doctrine. -/
def standing (s : Standing.Showing) (c : Challenge) : Bool :=
  Standing.individual s || taxpayerStanding c

/-- **Illegality and spending together are not enough** when the spending would
be the same either way. -/
theorem same_spending_no_standing (c : Challenge) (ha : c.addsExpenditure = false)
    (hd : c.directedElsewhere = false) : taxpayerStanding c = false := by
  simp [taxpayerStanding, notOtherwiseMade, ha, hd]

/-- **One who meets the ordinary test needs no taxpayer doctrine.** -/
theorem individual_suffices (s : Standing.Showing) (c : Challenge)
    (h : Standing.individual s = true) : standing s c = true := by
  simp [standing, h]

end TxLaw.Precedent.TaxpayerStanding
