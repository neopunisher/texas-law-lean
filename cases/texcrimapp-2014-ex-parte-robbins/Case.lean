import TxLaw.Cases.Harness
import TxLaw.Rules.CR.NewScienceAndCompetency
import TxLaw.Rules.PE.CapitalMurder
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE TxLaw.Rules.CR
open TxLaw.Rules.CR.NewScienceAndCompetency (Application)

/-! The facts of `cases/texcrimapp-2014-ex-parte-robbins/case.md`, formalized. -/

namespace Cases.TexcrimappExParteRobbins

/-- A day in 1998 before the June 1998 cause number; the opinion gives no exact date. -/
def died : Day := date 1998 5 1

def trialDay : Day := date 1999 2 22
def originalFiled : Day := date 2007 6 4
def subsequentFiled : Day := date 2013 9 3
/-- Dr. Moore's letter changing her opinion to "undetermined". -/
def revisedOpinion : Day := date 2007 5 13

#date "the death, and so the offense" (date 1998 5 1)

/-! ## The offense -/

def charge : CapitalMurder.Charge :=
  { deaths := [{ age := 1, intentionally := true }], actorAge := 30 }

#rules charge died

#claim "Causing the death of the 17-month-old was charged as capital murder (a child under six)" :
  CapitalMurder.gradeOn died charge = some .capital

#claim "Not seeking death, the sentence on conviction was life" :
  CapitalMurder.alternativeOn died charge = .life

/-! ## The subsequent application, filed 3 September 2013 -/

#date "the subsequent application" (date 2013 9 3)

def application (filed : Day) : Application :=
  { filed := filed, contradictsStateScience := true,
    changes := [(.expertsOwnKnowledge, revisedOpinion)], trial := trialDay,
    admissibleOnFilingDate := true, findsWouldNotHaveBeenConvicted := true,
    previousFiled := some originalFiled }

#rules (application subsequentFiled)

#claim "The evidence was not available at trial because the expert's knowledge changed after it" :
  NewScienceAndCompetency.b1A .v2013 .individual (application subsequentFiled) = true

#claim "The subsequent application may be considered: art. 11.073 is a new legal basis" :
  NewScienceAndCompetency.newLegalBasis originalFiled = true
    ∧ NewScienceAndCompetency.mayBeConsidered .v2013 .individual (application subsequentFiled) = true

#claim "Art. 11.073(c) alone would not have opened the door, the opinion having changed before the original application was filed (a point both Keller and Keasler took; the majority did not rely on (c))" :
  NewScienceAndCompetency.c .v2013 .individual (application subsequentFiled) originalFiled = false

#claim "Relief is granted" : NewScienceAndCompetency.relief (application subsequentFiled) = true

#claim "On the reading of (d) in the Keller and Keasler dissents (only a change in the science counts) there is no relief" :
  NewScienceAndCompetency.reliefUnder (application subsequentFiled) .fieldOnly = false

#claim "Measured from the original filing, as Judge Keasler's dissent would, there is no relief even counting one expert's knowledge" :
  NewScienceAndCompetency.reliefFromEarlierFiling (application subsequentFiled) .v2013 .individual = false

#claim "Under the 2015 words of (d) both readings would give relief" :
  NewScienceAndCompetency.reliefIn (application subsequentFiled) .v2015 .individual = true
    ∧ NewScienceAndCompetency.reliefIn (application subsequentFiled) .v2015 .fieldOnly = true

/-! ## The original application of 2007 -/

#claim "The 2007 application had no art. 11.073 to rely on" :
  NewScienceAndCompetency.relief
    { application originalFiled with previousFiled := none } = false

end Cases.TexcrimappExParteRobbins
