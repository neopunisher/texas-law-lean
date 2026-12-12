import TxLaw.Cases.Harness
import TxLaw.Precedent.PermissiveAppeal

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Precedent.PermissiveAppeal

/-! The facts of `cases/tex-2026-shumway-v-state/case.md`, formalized. -/

namespace Cases.Tex2026ShumwayVState

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-shumway-v-state", kind := .decision
    cite := "Shumway v. State, No. 25-1128 (Tex. Dec. 4, 2026) (per curiam)"
    supplies := "Whether after-discovered evidence of a condemned property's condition on the date of taking is admissible is a proper permissive-appeal question, and the court of appeals must accept the appeal."
    source := "data/raw/scotx/2026-12-04/txt/251128pc.txt"
    words := "We hold merely that the trial court properly certified the question, that it satisfies the requirements of Section 51.014(d), and that the court of appeals should therefore address the question on the merits."
    restsOn := ["CP-51.014", "TRCP-168", "567_SW3d_725", "741_SW3d_165"]
    alsoRelies := ["Moorehead Econ. Dev. Auth. v. Anda, 789 N.W.2d 860, 884 (Minn. 2010)",
      "State v. Shein, 662 A.2d 1020, 1026 (N.J. Super. Ct. App. Div. 1995)",
      "Ill. State Toll Hwy. Auth. v. Dicke, 566 N.E.2d 1003, 1011-12 (Ill. App. Ct. 1991)",
      "Tex. Const. art. I, § 17"] }

#date "the court of appeals refused the appeal" (date 2025 10 22)

/-- The certified question: is evidence of the property's physical condition
on the date of taking, discovered after the taking but before trial,
admissible? The day the trial court signed the order and the day the suit was
filed are not in the opinion (the taking was February 28, 2018); only that the
suit is later than 2011 matters. -/
def certified : Permissive :=
  { signed := date 2025 9 1, actionFiled := date 2018 3 1, writtenPermission := true,
    questionOfLaw := true, controlsTheCase := true,
    -- courts of other states are said to have answered it differently
    courtsDisagree := true,
    -- it is almost the only question and nearly dispositive of value
    couldAdvanceEnd := true }

/-- The day the application reached the court of appeals: not in the opinion;
some day before October 22, 2025. -/
def applied : Day := date 2025 9 10

#rules certified applied

#claim "The trial court properly certified the question under Section 51.014(d)" :
  d_mayBePermitted certified = true

#claim "Both prongs are met: substantial ground for difference of opinion, and material advancement" :
  d1 certified = true ∧ d2 certified = true

#rejected "Court of appeals: the expert-evidence standard is well established, so the appeal is not warranted" :
  d_mayBePermitted certified = false

#claim "The Supreme Court may direct the court of appeals to accept the appeal" :
  h_mayDirectAcceptance certified applied = true

#claim "Three courses were open: deny, decide the merits, or direct acceptance" :
  options certified applied = [.denyPetition, .decideMerits, .directAcceptance]

#claim "Until Section 51.014(h), the choice was to decide the merits or deny" :
  options certified (date 2019 6 1) = [.denyPetition, .decideMerits]

#claim "With no reason to depart from ordinary practice, the Court directs acceptance" :
  ordinaryCourse certified applied false = some .directAcceptance

#rejected "Shumway: the Court should resolve the merits itself in the first instance" :
  ordinaryCourse certified applied false = some .decideMerits

end Cases.Tex2026ShumwayVState
