import TxLaw.Cases.Harness
import TxLaw.Rules.HS.MarihuanaGrading
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `cases/texcrimapp-2005-harris-v-state-1401328/case.md`, formalized. -/

namespace Cases.C1401328

#date "the offense was committed (assumed)" (date 2002 1 1)
def committed : Day := date 2002 1 1

/-- "more than five pounds but less than 50 pounds": 20 pounds stands for it. -/
def marihuana : HS.MarihuanaGrading.Weight := HS.MarihuanaGrading.lb 20

/-- The grade the marihuana block gives that weight. -/
def offenseGrade : Grade :=
  HS.MarihuanaGrading.Possession.grade (HS.MarihuanaGrading.Possession.sub marihuana)

/-- The first sentencing: no enhancement found true on the record. -/
def asSentenced : Facts := { grade := offenseGrade }

/-- Had two sequential priors been found true. Not claimed; shown only. -/
def ifFound : Facts :=
  { grade := offenseGrade,
    priors := [{ offenseDay := 0, daysToFinal := 400 },
               { offenseDay := 900, daysToFinal := 300 }] }

#rules asSentenced committed
#rules ifFound committed

#claim "Possession of 5 to 50 pounds of marihuana is a third degree felony" :
  offenseGrade = .third

#claim "No enhancement found: punished as a third degree felony" :
  punishmentOn committed asSentenced = some (.forGrade .third)

#claim "Ten years was within the range for that punishment" :
  (punishmentOn committed asSentenced).map (fun p =>
    match p with
    | .forGrade g => noShorter (maxConfinement g) (.years 10) && noShorter (.years 10) (minConfinement g)
    | _ => false) = some true

#rejected "The ten-year sentence was below the required minimum" :
  (punishmentOn committed asSentenced).map (fun p => noShorter (.years 10) (minimum p)) = some false

end Cases.C1401328
