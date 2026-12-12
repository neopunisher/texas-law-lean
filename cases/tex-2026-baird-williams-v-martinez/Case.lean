import TxLaw.Cases.Harness
import TxLaw.Precedent.ContractorControl
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent
open TxLaw.Precedent.ContractorControl

/-! Baird/Williams Construction II, Ltd. v. Martinez, No. 25-1097 (Tex. Dec. 4,
2026). The facts of `case.md`, formalized. -/

namespace Cases.Tex2026BairdWilliams

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-baird-williams-v-martinez", kind := .decision
    cite := "Baird/Williams Constr. II, Ltd. v. Martinez, No. 25-1097 (Tex. Dec. 4, 2026)"
    supplies := "Read as a whole, a subcontract that leaves means and methods to the subcontractor gives the general contractor no contractual control by putting the work under its direction, requiring its safety procedure and letting it stop unsafe work."
    source := "data/raw/scotx/2026-12-04/txt/251097.txt"
    words := "Because Baird didn’t retain a contractual right to control the manner of Amos’s work, Baird owed no duty of care to Martinez under a theory of contractual control."
    restsOn := ["196_SW3d_788", "11_SW3d_153", "89_SW3d_602", "952_SW2d_523", "612_SW3d_289",
      "622_SW3d_860", "995_SW2d_647"]
    alsoRelies := ["Shell Oil Co. v. Khan, 138 S.W.3d 288 (Tex. 2004)",
      "Lee Lewis Constr., Inc. v. Harrison, 70 S.W.3d 778 (Tex. 2001)",
      "JMI Contractors, LLC v. Medellin, 738 S.W.3d 775, 784 (Tex. 2026)",
      "Gonzalez v. Ramirez, 463 S.W.3d 499, 506 (Tex. 2015)"] }

#date "Martinez's fall (date not stated; 1 January 2020 stands in)" (date 2020 1 1)

/-- "All Work ... shall be done under the direction of and to the satisfaction
of Contractor and Architect": what is built, read with the next sentence. -/
def direction : Clause := { right := .whatToDo, reachesInjuryActivity := true }

/-- Further specifications, drawings or explanations "to detail ... the Work". -/
def specifications : Clause := { right := .whatToDo, reachesInjuryActivity := true }

/-- "Subcontractor agrees to abide by [Baird's] Safety Procedure." -/
def safetyProcedure : Clause := { right := .safetyRules, reachesInjuryActivity := false }

/-- Baird may stop Amos's work until Amos takes corrective action. -/
def stopWork : Clause := { right := .stopUnsafeWork, reachesInjuryActivity := true }

def subcontract : Contract := ⟨[direction, specifications, safetyProcedure, stopWork]⟩

#rules subcontract

#claim "Baird retained no contractual control over how the fixtures were installed" :
  contractualControl subcontract = false

#rejected "Court of appeals: the three clauses give Baird contractual control" :
  contractualControl subcontract = true

#claim "The safety clause supports at most the narrow duty about the rules themselves" :
  narrowSafetyRuleDuty ⟨[safetyProcedure]⟩ = true ∧ contractualControl ⟨[safetyProcedure]⟩ = false

#claim "The right to stop unsafe work is not control" :
  contractualControl ⟨[stopWork]⟩ = false

#claim "Had the subcontract prescribed how to install the fixtures, there would be control" :
  contractualControl ⟨{ right := .meansMethodsDetails, reachesInjuryActivity := true }
    :: subcontract.clauses⟩ = true

end Cases.Tex2026BairdWilliams
