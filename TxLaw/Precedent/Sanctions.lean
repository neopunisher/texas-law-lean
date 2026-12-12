import TxLaw.Precedent.Mandamus

/-!
# Sanctions: bad faith, proportion, and payment before appeal

* *Brewer v. Lennox Hearth Products, LLC*, 601 S.W.3d 704 (Tex. 2020): a
  sanction under inherent power needs a finding of bad faith, which is set aside
  if the record does not support it or it rests on an error of law.
* *TransAmerican Natural Gas Corp. v. Powell*, 811 S.W.2d 913 (Tex. 1991): a
  sanction must relate to the abuse and be no more severe than needed.
* *Braden v. Downey*, 811 S.W.2d 922 (Tex. 1991), and *In re Casey*, 589 S.W.3d
  850 (Tex. 2019): a monetary sanction payable before judgment that impairs
  access to the courts must be deferred.
* *Travelers Indemnity Co. of Connecticut v. Mayfield*, 923 S.W.2d 590 (Tex.
  1996): making a party fund the other side's litigation so skews the case that
  appeal is inadequate.
-/

namespace TxLaw.Precedent.Sanctions

open TxLaw.Authority
open TxLaw.Precedent

def brewer : Node :=
  { key := "601_SW3d_704", kind := .precedent
    cite := "Brewer v. Lennox Hearth Prods., LLC, 601 S.W.3d 704, 716-18 (Tex. 2020)"
    supplies := "An inherent-power sanction needs a finding of bad faith, set aside if unsupported or based on an error of law; the conduct need not violate a statute, rule or order."
    source := "data/raw/scotx/precedents/601_SW3d_704.txt"
    words := "invocation of the court’s inherent power to sanction necessitates a finding of bad faith."
    alsoRelies := ["In re Bennett, 960 S.W.2d 35 (Tex. 1997)",
      "Eichelberger v. Eichelberger, 582 S.W.2d 395 (Tex. 1979)"] }

def transAmerican : Node :=
  { key := "811_SW2d_913", kind := .precedent
    cite := "TransAmerican Nat. Gas Corp. v. Powell, 811 S.W.2d 913, 917 (Tex. 1991)"
    supplies := "A sanction must relate directly to the abuse and be no more severe than necessary; lesser sanctions must be considered."
    source := "data/raw/scotx/precedents/811_SW2d_913.txt"
    words := "The punishment should fit the crime." }

def braden : Node :=
  { key := "811_SW2d_922", kind := .precedent
    cite := "Braden v. Downey, 811 S.W.2d 922, 929-30 (Tex. 1991)"
    supplies := "A monetary sanction said to preclude access to the courts is deferred until judgment unless the court, after a prompt hearing, makes written findings why it does not."
    source := "data/raw/scotx/precedents/811_SW2d_922.txt"
    words := "if a litigant contends that a monetary sanction award precludes access to the court, the district judge must either (1) provide that the sanction is payable only at a date that coincides with or follows entry of a final order terminating the litigation; or (2) makes express written findings, after a prompt hearing, as to why the award does not have such a preclusive effect." }

def casey : Node :=
  { key := "589_SW3d_850", kind := .precedent
    cite := "In re Casey, 589 S.W.3d 850, 851, 855-56 (Tex. 2019) (per curiam)"
    supplies := "Payment must be deferred if the sanctioned party contends immediate payment would impair access and the court does not promptly hear it and find the contrary in writing."
    source := "data/raw/scotx/precedents/589_SW3d_850.txt"
    words := "payment of monetary sanctions must be deferred until rendition of an appealable judgment if (1) the sanctioned party contends immediate payment would impair access to the courts and (2) the trial court does not promptly hold a hearing and make express written findings to the contrary."
    restsOn := ["811_SW2d_922"] }

def mayfield : Node :=
  { key := "923_SW2d_590", kind := .precedent
    cite := "Travelers Indem. Co. of Conn. v. Mayfield, 923 S.W.2d 590, 595 (Tex. 1996)"
    supplies := "Requiring a party to advance the opponent's litigation costs as well as its own skews the litigation so that appeal is inadequate."
    source := "data/raw/scotx/precedents/923_SW2d_590.txt"
    words := "Requiring a party to advance the litigation costs of the opposition in addition to its own expenses so skews the litigation process that any subsequent remedy by appeal is inadequate."
    restsOn := ["827_SW2d_833"] }

/-! ## Bad faith (*Brewer*) -/

/-- One ground on which a court finds bad faith. -/
structure Finding where
  /-- The record has evidence for it. -/
  supportedByRecord : Bool
  /-- It depends on a mistaken view of the law. -/
  restsOnLegalError : Bool := false

/-- *Brewer*, 601 S.W.3d at 717, as *In re Delta Equine Center* (Dec. 4, 2026)
states it. *Brewer*'s own text there says that a decision lacking factual support
is set aside and that conclusions of law do not bind the reviewing court. The
legal-error half is *Delta Equine*'s paraphrase, which it does not put in
quotation marks. -/
def survives (f : Finding) : Bool := f.supportedByRecord && !f.restsOnLegalError

/-- An inherent-power sanction can rest only on a finding that survives. -/
def badFaithStands (fs : List Finding) : Bool := fs.any survives

theorem no_finding_no_sanction : badFaithStands [] = false := rfl

theorem all_set_aside (fs : List Finding) (h : ∀ f ∈ fs, survives f = false) :
    badFaithStands fs = false := by
  simp only [badFaithStands, List.any_eq_false]
  intro f hf
  simp [h f hf]

/-- A finding that counsel violated a court order: there has to have been an
order. An agreement between counsel is not one. -/
def violatedOrder (orderEntered conductBreachesIt : Bool) : Finding :=
  { supportedByRecord := orderEntered && conductBreachesIt }

theorem no_order_no_violation (b : Bool) : survives (violatedOrder false b) = false := rfl

/-! ## Proportion (*TransAmerican*) -/

structure Tailoring where
  /-- The harm the sanction is measured by is one the offense caused. -/
  directRelation : Bool
  /-- It is shown that a much less severe sanction would not serve the
  sanction's legitimate purposes. -/
  lesserShownInadequate : Bool

/-- A sanction is within bounds only if it fits the offense. -/
def fitsOffense (t : Tailoring) : Bool := t.directRelation && t.lesserShownInadequate

theorem unrelated_is_excessive (b : Bool) : fitsOffense ⟨false, b⟩ = false := rfl

/-! ## Payment before appeal (*Braden*, *Casey*, *Mayfield*) -/

/-- Ways an immediately payable sanction can impair access to the courts. Acute
financial hardship is one; it is not required. -/
inductive Impairment where
  | financialHardship
  | threatensContinuingSuit
  | penalizesExerciseOfRights
  /-- The party must fund the opponent's litigation (*Mayfield*). -/
  | skewsTheCase
  | pressuresSurrender
  | interferesWithChosenCounsel
  deriving DecidableEq, Repr

/-- What the sanctioned party told the trial court. -/
structure Contention where
  /-- That immediate payment would impair its ability to litigate, in whatever
  words. -/
  impairmentAsserted : Bool := false
  deferralRequested : Bool := false
  /-- Severance, so that the order could be appealed (and superseded) at once. -/
  severanceSought : Bool := false

/-- The *Braden* step as *Delta Equine* states it: an assertion of impairment and
a request to put payment off, or its functional equivalent. (The sentence of
*Casey*, 589 S.W.3d at 851, names only the assertion.) -/
def raised (c : Contention) : Bool :=
  c.impairmentAsserted && (c.deferralRequested || c.severanceSought)

structure Order where
  /-- Payable before there is a judgment that can be appealed. -/
  dueBeforeAppealableJudgment : Bool
  contention : Contention
  /-- The court promptly held a hearing. -/
  promptHearing : Bool := false
  /-- It made express written findings that payment would not impair access. -/
  writtenFindingsOfNoImpairment : Bool := false
  /-- The ways the record shows that it does. -/
  impairments : List Impairment := []

/-- The findings excuse deferral only if made, and not erroneous: they are
erroneous if the record shows an impairment. -/
def findingsStand (o : Order) : Bool :=
  o.promptHearing && o.writtenFindingsOfNoImpairment && o.impairments.isEmpty

/-- *Casey*, 589 S.W.3d at 851, 856. -/
def mustDefer (o : Order) : Bool :=
  o.dueBeforeAppealableJudgment && raised o.contention && !findingsStand o

/-- Whether appeal is an adequate remedy for the sanction: it is, unless the
sanction should have been deferred and was not. -/
def appealAdequate (o : Order) : Bool := !mustDefer o

/-- A sanction deferred to judgment is reviewed on appeal. -/
theorem deferred_means_appeal (o : Order) (h : o.dueBeforeAppealableJudgment = false) :
    appealAdequate o = true := by
  simp [appealAdequate, mustDefer, h]

/-- A written finding of no impairment does not stand when the record shows an
impairment, of whatever kind. -/
theorem impairment_defeats_findings (o : Order) (h : o.impairments ≠ []) :
    findingsStand o = false := by
  have : o.impairments.isEmpty = false := by
    cases hl : o.impairments with
    | nil => exact absurd hl h
    | cons => rfl
  simp [findingsStand, this]

/-- *Mayfield*: a party made to advance the other side's litigation costs on top
of its own. *Delta Equine* holds that it makes little difference whether they
are paid as incurred or tallied ahead and made due at once. -/
def skewedByAdvancingCosts (advancesOpponentsFees paysOwnFees : Bool) : Bool :=
  advancesOpponentsFees && paysOwnFees

end TxLaw.Precedent.Sanctions
