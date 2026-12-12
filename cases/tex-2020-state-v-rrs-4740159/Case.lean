import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/tex-2020-state-v-rrs-4740159/case.md`, formalized. -/

namespace Cases.C4740159

#date "the offense was committed (stand-in; the opinion gives no day)" (date 2015 1 1)
def committed : Day := date 2015 1 1

/-- The first admitted act: the actor's sexual organ penetrating the anus of a
five-year-old brother. The actor was thirteen. -/
def anal : Facts :=
  { victimAge := 5, victimMale := true, sameSex := true, monthsActorOlder := 96,
    penetratedAnus := true }

/-- The second admitted act: the other five-year-old's sexual organ penetrating
the actor's mouth. -/
def oral : Facts :=
  { victimAge := 5, victimMale := true, sameSex := true, monthsActorOlder := 96,
    victimOrganContact := true }

#rules anal committed

#claim "Anal penetration of the five-year-old is aggravated sexual assault" :
  offense22021On committed anal = some true

#claim "Causing the other brother's sexual organ to penetrate the actor's mouth is aggravated sexual assault" :
  offense22021On committed oral = some true

#claim "The first act is the offense even if the child 'agreed'" :
  offense22021On committed { anal with consented := true } = some true

#claim "The second act is the offense even if the child 'agreed'" :
  offense22021On committed { oral with consented := true } = some true

#rejected "Court of appeals: unable to consent as a child under fourteen, he had a defense to aggravated sexual assault" :
  offense22021On committed { anal with consented := true } = some false

#claim "Same result under the text in force on 1 September 2010" :
  offense22021On (date 2010 9 1) anal = some true

#claim "Same result under the text in force on 31 August 2017" :
  offense22021On (date 2017 8 31) anal = some true

end Cases.C4740159
