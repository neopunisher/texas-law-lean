import TxLaw.Precedent.Mandamus

/-!
# Contractual waiver, and the contract rules that decide its reach

The rules that the 4 December 2026 opinions take from:

* *MCI Telecommunications Corp. v. Texas Utilities Electric Co.*, 995 S.W.2d 647
  (Tex. 1999): a contract is read as a whole; a third party may enforce it only
  if the intent to benefit that party is clearly spelled out (pp. 651-52).
* *Ulico Casualty Co. v. Allied Pilots Ass'n*, 262 S.W.3d 773 (Tex. 2008): an
  insurer must assert an exclusion or limitation to avoid liability (p. 778);
  consideration is a benefit to the promisor or a detriment to the promisee,
  including surrender of a legal right (pp. 790-91).
* *Utica National Insurance Co. of Texas v. American Indemnity Co.*, 141 S.W.3d
  198 (Tex. 2004): "arising out of" asks only for but-for causation (p. 203).
* *In re Bank of America, N.A.*, 278 S.W.3d 342 (Tex. 2009): a contractual jury
  waiver is treated as an arbitration clause is, with no presumption against it.

*In re Prudential*, 148 S.W.3d 124, 138-40, is also why a wrong refusal to
enforce a jury waiver is corrected by mandamus; its node is in
`TxLaw.Precedent.Mandamus`.
-/

namespace TxLaw.Precedent.Waiver

open TxLaw.Authority
open TxLaw.Precedent

def mci : Node :=
  { key := "995_SW2d_647", kind := .precedent
    cite := "MCI Telecomms. Corp. v. Tex. Utils. Elec. Co., 995 S.W.2d 647, 651-52 (Tex. 1999)"
    supplies := "A contract is read as a whole to give effect to every provision, and a third party may enforce it only if the intent to confer a direct benefit on that party is clearly and fully spelled out."
    source := "data/raw/scotx/precedents/995_SW2d_647.txt"
    words := "we examine the entire agreement in an effort to harmonize and give effect to all provisions of the contract"
    alsoRelies := ["City of Midland v. Waller, 430 S.W.2d 473 (Tex. 1968)",
      "Corpus Christi Bank & Trust v. Smith, 525 S.W.2d 501 (Tex. 1975)"] }

def ulico : Node :=
  { key := "262_SW3d_773", kind := .precedent
    cite := "Ulico Cas. Co. v. Allied Pilots Ass'n, 262 S.W.3d 773, 778, 790-91 (Tex. 2008)"
    supplies := "An insurer must assert an exclusion or limitation to avoid liability; consideration is a benefit to the promisor or a detriment to the promisee, and surrendering a legal right is consideration."
    source := "data/raw/scotx/precedents/262_SW3d_773.txt"
    words := "the insurer must assert any applicable exclusion or limitation to avoid liability"
    alsoRelies := ["Emps. Cas. Co. v. Block, 744 S.W.2d 940 (Tex. 1988)",
      "N. Nat. Gas Co. v. Conoco, Inc., 986 S.W.2d 603 (Tex. 1998)", "Tex. R. Civ. P. 94"] }

def utica : Node :=
  { key := "141_SW3d_198", kind := .precedent
    cite := "Utica Nat'l Ins. Co. of Tex. v. Am. Indem. Co., 141 S.W.3d 198, 203 (Tex. 2004)"
    supplies := "\"Arising out of\" requires a causal connection in the sense of but-for causation, not direct or proximate cause."
    source := "data/raw/scotx/precedents/141_SW3d_198.txt"
    words := "there is but for causation, though not necessarily direct or proximate causation"
    alsoRelies := ["Mid-Century Ins. Co. of Tex. v. Lindsey, 997 S.W.2d 153 (Tex. 1999)"] }

def bankOfAmerica : Node :=
  { key := "278_SW3d_342", kind := .precedent
    cite := "In re Bank of Am., N.A., 278 S.W.3d 342, 343-44 (Tex. 2009) (per curiam)"
    supplies := "Contractual jury waivers follow the rules for arbitration clauses: no presumption against them, and a conspicuous one is prima facie knowing and voluntary."
    source := "data/raw/scotx/precedents/278_SW3d_342.txt"
    words := "We see no reason why there should be a different rule for contractual jury waivers."
    restsOn := ["148_SW3d_124"]
    alsoRelies := ["In re Gen. Elec. Capital Corp., 203 S.W.3d 314 (Tex. 2006)"] }

/-! ## Reading the whole agreement (*MCI*, p. 652) -/

/-- A proposed reading of an agreement: for each provision, in order, whether the
reading leaves it with something to do. -/
structure Reading where
  givesEffect : List Bool

/-- The reading leaves no provision meaningless. -/
def harmonizes (r : Reading) : Bool := r.givesEffect.all id

/-- A reading that takes one clause alone and leaves another with no work to do
is not the contract's meaning. -/
theorem meaningless_provision_rejected (r : Reading) (h : false ∈ r.givesEffect) :
    harmonizes r = false := by
  unfold harmonizes
  rw [List.all_eq_false]
  exact ⟨false, h, by simp⟩

/-! ## Who may enforce (*MCI*, p. 651; *Ulico*, pp. 790-91) -/

/-- Who is asking the court to enforce the promise. -/
inductive Enforcer where
  /-- The party to the contract to whom the promise was made. -/
  | promisee
  /-- Someone who did not sign. -/
  | nonSignatory
  deriving DecidableEq, Repr

structure Enforcement where
  enforcer : Enforcer
  /-- The contract clearly and fully spells out an intent to give the
  non-signatory a direct benefit. Read only for a non-signatory. -/
  intentToBenefitClearlySpelledOut : Bool := false

/-- *MCI*'s clear-statement rule. Estoppel routes to enforcement are not modeled. -/
def mayEnforce (e : Enforcement) : Bool :=
  match e.enforcer with
  | .promisee => true
  | .nonSignatory => e.intentToBenefitClearlySpelledOut

/-- The clear-statement rule does not touch enforcement between the contracting
parties. -/
theorem promisee_needs_no_clear_statement (b : Bool) :
    mayEnforce ⟨.promisee, b⟩ = true := rfl

/-- What was given for a promise. -/
structure Consideration where
  benefitToPromisor : Bool := false
  lossOrDetrimentToPromisee : Bool := false
  /-- A legal right was surrendered. -/
  surrendersLegalRight : Bool := false

def isConsideration (c : Consideration) : Bool :=
  c.benefitToPromisor || c.lossOrDetrimentToPromisee || c.surrendersLegalRight

/-- Surrendering a right is enough, with no benefit shown to anyone. -/
theorem surrender_suffices (b d : Bool) : isConsideration ⟨b, d, true⟩ = true := by
  simp [isConsideration]

/-! ## Limitations of coverage (*Ulico*, p. 778) -/

/-- An exclusion or limitation the insurer relies on. *Ulico* calls these
affirmative defenses, which is why the insurer must both plead and prove them. -/
structure Limitation where
  /-- The insured has shown a loss the policy's grant of coverage reaches. -/
  insuredShowedCoverage : Bool := false
  /-- The insurer pleaded the limiting provision. -/
  pleaded : Bool := false
  /-- The insurer proved the facts that bring the claim within it. -/
  proved : Bool := false

/-- The limitation cuts off liability: there is coverage to cut, and the insurer
carried its burden. -/
def limits (l : Limitation) : Bool := l.insuredShowedCoverage && l.pleaded && l.proved

theorem unpleaded_does_not_limit (l : Limitation) (h : l.pleaded = false) : limits l = false := by
  simp [limits, h]

theorem unproved_does_not_limit (l : Limitation) (h : l.proved = false) : limits l = false := by
  simp [limits, h]

/-! ## "Arising out of" (*Utica*, p. 203) -/

/-- How a claim is connected to the thing it is said to arise out of. -/
structure Causation where
  /-- Without it, there would be no claim. -/
  butFor : Bool
  direct : Bool := false
  proximate : Bool := false

def arisesOutOf (c : Causation) : Bool := c.butFor

/-- Neither directness nor proximate cause changes the answer. -/
theorem only_but_for_matters (b d p d' p' : Bool) :
    arisesOutOf ⟨b, d, p⟩ = arisesOutOf ⟨b, d', p'⟩ := rfl

/-! ## Jury waivers (*Bank of America*; *Prudential*) -/

/-- Whether the waiver was knowing and voluntary. A conspicuous provision is
prima facie so, and the other side must rebut it; otherwise the party relying on
it must show it. -/
def knowingAndVoluntary (conspicuous rebutted otherwiseShown : Bool) : Bool :=
  if conspicuous then !rebutted else otherwiseShown

/-- One claim against one defendant, under a jury waiver worded to reach any
claim arising out of a relationship. -/
structure WaivedClaim where
  /-- The party bringing the claim made the waiver promise. -/
  claimantPromised : Bool
  /-- The waiver's words reach any claim arising out of the relationship, not
  only claims against the other signatory. -/
  reachesAnyClaim : Bool
  /-- The claim's connection to the relationship. -/
  connection : Causation

/-- The claim is within the claimant's own promise. Who the defendant is does not
enter: the words are about claims. -/
def withinPromise (c : WaivedClaim) : Bool :=
  c.claimantPromised && c.reachesAnyClaim && arisesOutOf c.connection

/-- The jury demand on the claim is struck: the claim is within the promise, the
one asking may enforce it, and the waiver stands. -/
def strikeJury (c : WaivedClaim) (e : Enforcement) (valid : Bool) : Bool :=
  withinPromise c && mayEnforce e && valid

/-- When the promisee moves to strike, a clear statement of third-party benefit
is irrelevant. -/
theorem promisee_strikes (c : WaivedClaim) (b valid : Bool) :
    strikeJury c ⟨.promisee, b⟩ valid = (withinPromise c && valid) := by
  simp [strikeJury, mayEnforce]

/-- *Prudential*, 148 S.W.3d at 138-40: a legally incorrect refusal to enforce a
jury waiver is itself both halves of the mandamus test. -/
def refusalFacts (legallyIncorrectRefusal : Bool) : Mandamus.Facts :=
  { misappliedLaw := legallyIncorrectRefusal
    benefitsOutweighDetriments := legallyIncorrectRefusal }

theorem refusal_writ (b : Bool) : Mandamus.writIssues (refusalFacts b) = b := by
  cases b <;> rfl

end TxLaw.Precedent.Waiver
