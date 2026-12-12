import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1909-petty-v-state-4210995/case.md`, formalized. -/

namespace Cases.C4210995

open CR.JurySizeAndPeremptoryChallenges

#date "the judgment of conviction was rendered" (date 1908 11 30)

/-- Theft of five goats, tried in the District Court of Bandera County; two
years in the penitentiary, so a felony. 1908 law had no felony degrees; every
felony grade gets the same jury, so third degree stands for "a felony". -/
def theftTrial : Trial := { court := .district, grade := .third }

/-- Jurors the judgment names as "duly selected, empaneled and sworn". The
foreman who signed the verdict is not among them; the court treated that name
as a copying error. -/
def jurorsSworn : Nat := 12

#rules theftTrial

#claim "Constitutional jury: a felony in District Court takes twelve, and the judgment names twelve" :
  jurySize theftTrial = jurorsSworn

end Cases.C4210995
