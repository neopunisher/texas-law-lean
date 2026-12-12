import TxLaw.Cases.Harness
import TxLaw.Precedent.Mandamus
import TxLaw.Precedent.Waiver
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent

/-! The facts of `cases/tex-2026-in-re-stidham/case.md`, formalized. -/

namespace Cases.Tex2026InReStidham

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-in-re-stidham", kind := .decision
    cite := "In re Stidham, No. 26-0826 (Tex. Dec. 4, 2026) (per curiam)"
    supplies := "A promise to waive a jury on any claim arising out of an employment relationship covers the promisor's claims against non-signatories, and the other signatory may enforce it; the third-party clear-statement rule does not apply."
    source := "data/raw/scotx/2026-12-04/txt/260826pc.txt"
    words := "It is not relevant to the enforcement of the contracting parties’ obligations to each other"
    restsOn := ["278_SW3d_342", "141_SW3d_198", "995_SW2d_647", "262_SW3d_773",
      "148_SW3d_124", "827_SW2d_833"] }

-- Signed in 2023; the day is not given.
#date "the employment agreement" (date 2023 1 1)

/-! ### Weldfit's claims against the STATS defendants -/

/-- Tortious interference, knowing participation and aiding a breach of fiduciary
duty, conspiracy and trade secrets: each depends on Stidham's work at Weldfit. -/
def statsClaim : Waiver.WaivedClaim :=
  { claimantPromised := true        -- "Employee and Employer irrevocably waive"
    reachesAnyClaim := true         -- "any claim ... arising out of the employment relationship"
    connection := { butFor := true, direct := false, proximate := false } }

/-- Stidham, the other party to the promise, moves to strike. -/
def stidham : Waiver.Enforcement := { enforcer := .promisee }

/-- Weldfit gave up a jury on its claims; Stidham gave his work and the same
promise. -/
def given : Waiver.Consideration := { surrendersLegalRight := true }

#rules statsClaim stidham
#rules given

#claim "The claims against STATS are within Weldfit's own promise" :
  Waiver.withinPromise statsClaim = true
#claim "Weldfit's surrender of a jury is consideration Stidham may enforce" :
  Waiver.isConsideration given = true ∧ Waiver.mayEnforce stidham = true
#claim "Stidham may have the jury demand struck as to the STATS claims" :
  Waiver.strikeJury statsClaim stidham true = true
#rejected "Court of appeals: the waiver reaches only claims against Stidham" :
  Waiver.strikeJury statsClaim stidham true = false
#rejected "Weldfit: without a clear statement benefiting a non-signatory it cannot be enforced" :
  Waiver.mayEnforce stidham = false

/-! ### The writ -/

/-- The court of appeals directed the trial court to undo an order that correctly
enforced the waiver. -/
def review : Mandamus.Facts :=
  Waiver.refusalFacts (Waiver.strikeJury statsClaim stidham true)

#rules review

#claim "Mandamus is conditionally granted against the court of appeals' order" :
  Mandamus.writIssues review = true

end Cases.Tex2026InReStidham
