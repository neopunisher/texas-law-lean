import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! McKithan v. State and Welsh v. State, Nos. PD-0969-09 & PD-0811-09
(Tex. Crim. App. 2010). See case.md. -/

namespace Cases.C2942790

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "McKithan's offense was committed" (date 2006 12 17)

/-- Penal Code § 22.01(a)(3), offensive-contact assault. -/
def offensiveContact : Offense :=
  { mental := .knowing, victim := "complainant",
    elements := ["causes physical contact with another",
                 "knows or should reasonably believe the other will regard the contact as offensive or provocative"] }

/-- Penal Code § 22.01(a)(1), bodily-injury assault. -/
def bodilyInjury : Offense :=
  { mental := .reckless, injury := 1, victim := "complainant" }

/-- Welsh: bodily-injury assault of a family member "by kicking" her with his
foot, with a prior family-violence assault. Kicking is contact. -/
def welsh : Offense :=
  { mental := .knowing, injury := 1, victim := "complainant",
    elements := ["causes physical contact with another", "kicked her with his foot",
                 "complainant is a family or household member",
                 "previous family-violence assault conviction"] }

/-- McKithan, first paragraph: aggravated sexual assault by penetration with a
finger, compelled by physical force and violence, with fear of imminent serious
bodily injury. No injury is alleged to have been caused. -/
def mckithan : Offense :=
  { mental := .knowing, victim := "complainant",
    elements := ["penetrated the complainant's sexual organ with a finger", "without consent",
                 "compelled by the use of physical force and violence",
                 "placed her in fear of imminent serious bodily injury"] }

#rules offensiveContact welsh
#rules bodilyInjury mckithan

#claim "Welsh: offensive-contact assault is not a lesser-included offense of assault by kicking" :
  lesserIncluded offensiveContact welsh = false

#claim "McKithan: bodily-injury assault is not included in the aggravated sexual assault as charged" :
  lesserIncluded bodilyInjury mckithan = false

#claim "McKithan: offensive-contact assault is not included in the aggravated sexual assault as charged" :
  lesserIncluded offensiveContact mckithan = false

#claim "Welsh: the requested instruction was rightly refused" :
  defenseEntitled true offensiveContact welsh
    [{ denies := ["knows or should reasonably believe the other will regard the contact as offensive or provocative"] }]
    = false

#rejected "Welsh's argument: injury by kicking is equivalent to offensive contact, so (a)(3) is included" :
  lesserIncluded offensiveContact welsh = true

end Cases.C2942790
