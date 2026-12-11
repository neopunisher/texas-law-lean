import TxLaw.Cases.Harness
import TxLaw.Rules.CP.ExemplaryDamagesCap
open TxLaw.Rules TxLaw.Cases

/-! Bennett v. Reynolds, 315 S.W.3d 867 (Tex. 2010), No. 08-0074: the
exemplary-damages cap. The facts of `case.md`, formalized. -/

namespace Cases.BennettVReynoldsCap

-- Reynolds sued "in early 2002", on Bennett's indictment; the day is not stated.
#date "the suit was filed (early 2002; day not stated)" (date 2002 3 1)

/-- The jury's compensatory finding: $5,327.11, the cattle's market value, all
economic. Reynolds sought no mental-anguish damages. -/
def findings : CP.ExemplaryDamagesCap.Findings :=
  { economic := 5_327_11, noneconomic := 0, jury := true }

/-- The civil jury found theft of 10 or more head of cattle in a single
transaction, aggregate value under $100,000: third-degree felony theft under
then-Penal Code § 31.03(e)(5)(A). Theft requires intent to deprive. -/
def cattleTheft : CP.ExemplaryDamagesCap.Conduct :=
  { item := .c13, grade := .third, mental := .intentional }

/-- Against Bennett ($250,000) and against the Corporation ($1,000,000): the
same finding and conduct (the Corporation through its vice-principal). -/
def claim : CP.ExemplaryDamagesCap.Claim :=
  { findings := findings, conduct := some cattleTheft }

#rules claim findings cattleTheft

#claim "The felony-theft exception lifts the § 41.008 cap" :
  CP.ExemplaryDamagesCap.applies claim = false

#claim "No statutory limit on the exemplary award" :
  CP.ExemplaryDamagesCap.limit claim = none

#claim "Without the exception the ceiling would be the general $200,000" :
  CP.ExemplaryDamagesCap.b findings = 200_000_00

#claim "The $250,000 against Bennett is not limited by § 41.008" :
  CP.ExemplaryDamagesCap.withinLimit claim 250_000_00 = true

#claim "The $1,000,000 against the Corporation is not limited by § 41.008" :
  CP.ExemplaryDamagesCap.withinLimit claim 1_000_000_00 = true

end Cases.BennettVReynoldsCap
