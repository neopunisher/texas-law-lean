import TxLaw.Cases.Harness
import TxLaw.Rules.CP.ExemplaryDamagesCap
open TxLaw.Rules TxLaw.Cases

/-! K&K Inez Properties, LLC v. Kolle (Tex. 2026), No. 24-0045.
The facts of `case.md`, formalized. -/

namespace Cases.KKInezPropertiesVKolle

-- The filing date is not in the opinion (court of appeals 2023); 1 January 2020 is assumed.
#date "the suit was filed (not stated; assumed)" (date 2020 1 1)

/-! The jury's one economic award to the Kolles jointly, as reduced by the court
of appeals: $175,000 (diminished market value). No noneconomic damages. David
Kucera 40%, K&K 40%, Valerie Kucera 20%. -/

/-- The block's reading: "the amount of economic damages" is the trier of fact's
finding, $175,000. -/
def jointAward : CP.ExemplaryDamagesCap.Findings := { economic := 175_000_00 }
/-- The Supreme Court's reading: the economic damages attributable to the
defendant by its percentage of responsibility, 40% of $175,000. -/
def fortyPctShare : CP.ExemplaryDamagesCap.Findings := { economic := 70_000_00 }

def davidFull : CP.ExemplaryDamagesCap.Claim := { findings := jointAward }
def davidShare : CP.ExemplaryDamagesCap.Claim := { findings := fortyPctShare }
-- K&K's figures are the same as David's (40% each).
def kkShare : CP.ExemplaryDamagesCap.Claim := { findings := fortyPctShare }

#rules davidFull jointAward
#rules davidShare fortyPctShare

#claim "Supreme Court: cap against David Kucera is $200,000 (economic damages taken as his 40% share)" :
  CP.ExemplaryDamagesCap.limit davidShare = some 200_000_00

#claim "Supreme Court: cap against David Kucera is $200,000 (economic damages taken as the jury's $175,000 finding)" :
  CP.ExemplaryDamagesCap.limit davidFull = some 200_000_00

#claim "Supreme Court: David's $400,000 total ($200,000 to each Kolle) exceeds the cap" :
  CP.ExemplaryDamagesCap.withinLimit davidShare 400_000_00 = false

#claim "Supreme Court: K&K's $500,000 total ($250,000 to each Kolle) exceeds the cap" :
  CP.ExemplaryDamagesCap.withinLimit kkShare 500_000_00 = false

/-! The court of appeals affirmed the trial court's awards, applying the cap to
each plaintiff's award separately and (on the Kolles' reading) to the whole
$175,000: a $350,000 cap per award. -/

def kkFull : CP.ExemplaryDamagesCap.Claim := { findings := jointAward }

#rejected "Court of appeals (reversed): David's $200,000 to Clay Kolle is within the cap" :
  CP.ExemplaryDamagesCap.withinLimit davidFull 200_000_00 = true

#rejected "Court of appeals (reversed): K&K's $250,000 to each Kolle is within the cap" :
  CP.ExemplaryDamagesCap.withinLimit kkFull 250_000_00 = true

#rejected "Court of appeals (reversed): David's $400,000 in all was within the cap (share reading)" :
  CP.ExemplaryDamagesCap.withinLimit davidShare 400_000_00 = true

end Cases.KKInezPropertiesVKolle
