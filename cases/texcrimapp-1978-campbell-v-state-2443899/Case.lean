import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-campbell-v-state-2443899/case.md`, formalized. -/

namespace Cases.C2443899

open CR.JuryChargeAndPunishment

#date "the offense was committed (30 April 1975)" (date 1975 4 30)

/-- Aggravated robbery as indicted, §§ 29.02(a)(2), 29.03(a)(2). -/
def aggravatedRobbery : Offense :=
  { mental := .intentional,
    elements := ["in the course of committing theft",
      "intent to obtain or maintain control of the property",
      "threatens or places another in fear of imminent bodily injury or death",
      "uses or exhibits a deadly weapon"] }

/-- Theft, § 31.03(a)(1), (b)(1), as the requested charge had it. -/
def theft : Offense :=
  { mental := .intentional,
    elements := ["obtains the property", "without the owner's effective consent",
      "intent to deprive the owner of the property"] }

/-- Appellant's testimony: he took the purse, but had no gun and made no threat. -/
def appellant : Account :=
  { denies := ["threatens or places another in fear of imminent bodily injury or death",
      "uses or exhibits a deadly weapon"] }

#rules theft aggravatedRobbery

#claim "Appellant's testimony raised that, if guilty, he was guilty only of theft" :
  secondStep theft aggravatedRobbery [appellant] = true

#disputed "Appellant was entitled to have theft submitted as a lesser included offense of aggravated robbery"
  "art. 37.09(1) asks whether theft is established by the same or less than the facts required for the offense charged. 'In the course of committing theft' includes an attempt (§ 29.01(1)), so obtaining the property is not required. The majority looked to the State's evidence of a completed theft, the dissent's reading of the words is the block's, and Hall v. State (2007) adopted the pleadings approach." :
  defenseEntitled true theft aggravatedRobbery [appellant] = true

end Cases.C2443899
