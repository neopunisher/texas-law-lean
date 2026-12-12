import TxLaw.Cases.Harness
import TxLaw.Rules.ED.PublicSchoolAdmission
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/scotus-1982-plyler-v-doe/case.md`, formalized. -/

namespace Cases.PlylerVDoe

open TxLaw.Rules.ED.PublicSchoolAdmission

#date "the district's tuition policy and the suit (September 1977)" (date 1977 9 1)
def school1977 : Day := date 1977 9 1

/-- A school-age child of Mexican origin living with a parent in the Tyler
district who could not establish legal admission to the United States. The
class is of many children; 10 stands for one age. -/
def child : Applicant := { age := 10 }

/-- The same child living outside the district with parents who do too. -/
def outsideChild : Applicant := { child with resides := false, parentResides := false }

/-- A citizen child of the same age in the district. -/
def citizen : Applicant := { child with citizen := true }

#rules child school1977

#claim "Former § 21.031 withheld state school funds for children not legally admitted" :
  textFundedOn school1977 child = some false

#claim "Former § 21.031 did not require a district to admit the child free" :
  textMustAdmitOn school1977 child = some false

#claim "Texas may not deny this child the free public education it offers other resident children" :
  mustAdmitOn school1977 child = some true

#rejected "The district's position: it may charge the child full tuition or keep the child out" :
  mustAdmitOn school1977 child = some false

#claim "The same holds for every school age from five through twenty" :
  (List.range 16).all (fun i =>
    mustAdmitOn school1977 { child with age := i + 5 } == some true) = true

#claim "The funds may not be withheld on account of the child's status" :
  fundedOn school1977 child = some true

#claim "Residence may still be required: a child living outside the district is not admitted by this holding" :
  mustAdmitOn school1977 outsideChild = some false

#claim "A citizen child was admitted free by the words themselves" :
  textMustAdmitOn school1977 citizen = some true

end Cases.PlylerVDoe
