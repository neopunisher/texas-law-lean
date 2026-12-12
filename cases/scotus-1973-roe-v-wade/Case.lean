import TxLaw.Cases.Harness
import TxLaw.Rules.HS.Abortion
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.HS.Abortion

/-! The facts of `cases/scotus-1973-roe-v-wade/case.md`, formalized. -/

namespace Cases.Scotus1973RoeVWade

#date "Roe's suit: pregnant and unable to obtain the abortion (March 1970)" (date 1970 3 1)
def committed : Day := date 1970 3 1

/-- The abortion Jane Roe sought: by a licensed physician, with her consent, her
life not appearing to be threatened. `onMedicalAdvice` is set so that the
exception turns on the purpose alone. -/
def sought : OldAct :=
  { byLicensedPhysician := true, onMedicalAdvice := true, toSaveMothersLife := false }

/-- No finding of a medical emergency; the 1970 exception does not read it. -/
def none_found : Judgments := []

#rules sought committed none_found

#claim "The Texas articles reach the abortion Roe sought (art. 1196 does not except it)" :
  reaches4512_1On committed sought none_found = true

#claim "Held: the statute cannot be applied to it" :
  punishable4512_1On committed sought none_found = false

#claim "The abortion statutes fall as a unit (Penal Code arts. 1191-1194 and 1196)" :
  (barredOn committed "4512.1" && barredOn committed "4512.2" && barredOn committed "4512.3"
    && barredOn committed "4512.4" && barredOn committed "4512.6") = true

#rejected "Strike only the exception of art. 1196 and leave the prohibition" :
  barredOn committed "4512.6" = true ∧ barredOn committed "4512.1" = false

#claim "Art. 1195 (destroying a child during birth) was not attacked and is not struck" :
  barredOn committed "4512.5" = false

#claim "The text excepts a life-saving abortion on medical advice" :
  reaches4512_1On committed { sought with toSaveMothersLife := true } none_found = false

#claim "Dobbs (24 June 2022): Roe's holding stops barring art. 4512.1 from that day, not before" :
  barredOn (date 2022 6 23) "4512.1" = true ∧ barredOn (date 2022 6 24) "4512.1" = false

end Cases.Scotus1973RoeVWade
