import TxLaw.Authority

/-!
# Tortious interference with an existing contract

What must be interfered with and how, the rule that inducing an obligor to do
what it may do is not interference, and the defense of legal justification.
*Prudential v. Financial Review Services*, 29 S.W.3d 74 (Tex. 2000), is not on
disk: its requirement is taken from the words of *In re Liberty County Mutual*
(Tex. Dec. 4, 2026), which quotes it.
-/

namespace TxLaw.Precedent.TortiousInterference

open TxLaw.Authority

def finReview : Node :=
  { key := "29_SW3d_74", kind := .precedent
    cite := "Prudential Ins. Co. of Am. v. Fin. Review Servs., Inc., 29 S.W.3d 74, 77 (Tex. 2000)"
    supplies := "Tortious interference requires, among other things, a willful and intentional act of interference with the contract."
    source := "data/raw/scotx/2026-12-04/txt/250880_250932.txt"
    words := "requires, among other things, a willful and intentional act of interference with the" }

def acs : Node :=
  { key := "943_SW2d_426", kind := .precedent
    cite := "ACS Invs., Inc. v. McLaughlin, 943 S.W.2d 426, 430 (Tex. 1997)"
    supplies := "Ordinarily, merely inducing a contract obligor to do what it has a right to do is not actionable interference."
    source := "data/raw/scotx/precedents/943_SW2d_426.txt"
    words := "merely inducing a contract obligor to do what it has a right to do is not actionable interference."
    restsOn := ["29_SW3d_74"] }

def sterner : Node :=
  { key := "767_SW2d_686", kind := .precedent
    cite := "Sterner v. Marathon Oil Co., 767 S.W.2d 686, 691 (Tex. 1989)"
    supplies := "Interference is privileged when done in a bona fide exercise of one's own rights, or by one with an equal or superior right in the subject matter."
    source := "data/raw/scotx/precedents/767_SW2d_686.txt"
    words := "if it is done in a bona fide exercise of his own rights, or (2) if he has an equal or superior right in the subject matter"
    alsoRelies := ["Sakowitz, Inc. v. Steck, 669 S.W.2d 105 (Tex. 1984)"] }

/-- One alleged interference. -/
structure Interference where
  /-- There is an existing contract subject to interference. -/
  contractExists : Bool := true
  /-- The defendant's act of interference was willful and intentional. -/
  willfulAct : Bool := true
  /-- What the defendant induced the obligor to do, the obligor had a right to do. -/
  obligorHadRight : Bool := false
  /-- The act proximately caused actual damage. -/
  causedDamage : Bool := true
  /-- The defendant was in a bona fide exercise of its own rights. -/
  bonaFideOwnRight : Bool := false
  /-- The defendant had an equal or superior right in the subject matter. -/
  equalOrSuperiorRight : Bool := false
  deriving DecidableEq, Repr

/-- Whether there is interference the law counts (*ACS*'s "ordinarily" is read
as the rule; its exceptions are not modelled). -/
def actionableInterference (i : Interference) : Bool :=
  i.contractExists && i.willfulAct && !i.obligorHadRight

/-- *Sterner*'s two kinds of privilege. -/
def justified (i : Interference) : Bool := i.bonaFideOwnRight || i.equalOrSuperiorRight

/-- The claim on the elements modelled. -/
def liable (i : Interference) : Bool :=
  actionableInterference i && !justified i && i.causedDamage

/-- Either ground that defeats the claim as a matter of law. -/
def legalBar (i : Interference) : Bool := i.obligorHadRight || justified i

/-- Inducing someone to do what it may do is no tort, however deliberate. -/
theorem inducing_a_right_not_actionable (i : Interference) (h : i.obligorHadRight = true) :
    liable i = false := by
  simp [liable, actionableInterference, h]

/-- A bar is enough by itself. -/
theorem legalBar_defeats (i : Interference) (h : legalBar i = true) : liable i = false := by
  cases hr : i.obligorHadRight with
  | true => exact inducing_a_right_not_actionable i hr
  | false =>
    have hj : justified i = true := by simpa [legalBar, hr] using h
    simp [liable, hj]

/-- The two bars are independent: justification defeats a claim even where the
obligor had no right to do what was induced. -/
theorem justification_independent :
    liable { bonaFideOwnRight := true, obligorHadRight := false } = false := by decide

end TxLaw.Precedent.TortiousInterference
