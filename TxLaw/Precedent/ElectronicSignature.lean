import TxLaw.Rules.BC.ElectronicSignature

/-!
# Compelling arbitration on an electronic signature

*Aerotek, Inc. v. Boyd*, 624 S.W.3d 199 (Tex. 2021), and *Ridge Natural
Resources, L.L.C. v. Double Eagle Royalty, L.P.*, 564 S.W.3d 105 (Tex.
App.—El Paso 2018, no pet.), on Bus. & Com. Code § 322.009.

The text of *Aerotek* used here is `624_SW3d_199__4887612.txt`, the opinion of
the Court; the file without a suffix holds the dissent. *Aerotek*'s "Mere
denials do not suffice" was said of security procedures found to be proved
conclusively. The 4 December 2026 opinion in No. 25-0994 applies it where the
movant's proof was only sufficient; `compel` follows that opinion.

Not modelled: the other contract defenses (consideration, conditions
precedent, waiver) and the scope of the arbitration clause. A reading aid, not
legal advice.
-/

namespace TxLaw.Precedent.ElectronicSignature

open TxLaw.Authority TxLaw.Rules.BC.ElectronicSignature

def ridge : Node :=
  { key := "564_SW3d_105", kind := .precedent
    cite := "Ridge Nat. Res., L.L.C. v. Double Eagle Royalty, L.P., 564 S.W.3d 105, 117-18 (Tex. App.—El Paso 2018, no pet.)"
    supplies := "The movant bears the initial burden to show an arbitration agreement; a party's signature on a contract strongly presumes assent, and the burden shifts to the party resisting."
    source := "data/raw/scotx/precedents/564_SW3d_105.txt"
    words := "The fact that a party has signed a contract creates a strong presumption that the party has assented to the terms of the contract."
    alsoRelies := ["Wright v. Hernandez, 469 S.W.3d 744 (Tex. App.—El Paso 2015, no pet.)"] }

def aerotek : Node :=
  { key := "624_SW3d_199", kind := .precedent
    cite := "Aerotek, Inc. v. Boyd, 624 S.W.3d 199, 204-10 (Tex. 2021)"
    supplies := "Proof of an effective signing process attributes the electronic signature; denying the result it produces does not raise a fact issue."
    source := "data/raw/scotx/precedents/624_SW3d_199__4887612.txt"
    words := "Mere denials do not suffice."
    restsOn := ["BC-322.009", "BC-322.002"] }

/-- The evidence of the person resisting. -/
structure Response where
  /-- Says they do not recall signing, or cannot confirm the signature. -/
  noRecollection : Bool := false
  /-- Says they did not sign, and no more. -/
  bareDenial : Bool := false
  /-- Says they did not intend to agree to arbitrate. -/
  noIntent : Bool := false
  /-- Evidence calling into question the efficacy of the signing process. -/
  impugnsProcess : Bool := false
  /-- Other evidence that the signature is not theirs. -/
  showsNotTheirs : Bool := false
  deriving DecidableEq, Repr

/-- A motion to compel arbitration on an electronically signed agreement. -/
structure Motion where
  /-- A copy of the agreement bearing the other party's signature is produced. -/
  signedCopy : Bool
  /-- The showing about the signature (§ 322.009(a)). -/
  attribution : Attribution
  /-- The movant's showing is so strong that reasonable people could not differ. -/
  conclusive : Bool := false
  response : Response := {}
  deriving DecidableEq, Repr

/-- The movant's initial burden. -/
def initialBurdenMet (m : Motion) : Bool := m.signedCopy && attributable m.attribution

/-- Whether the response raises a genuine fact dispute about the signature. -/
def factIssue (r : Response) : Bool := r.impugnsProcess || r.showsNotTheirs

/-- Arbitration is compelled, so far as the signature is concerned, without an
evidentiary hearing. -/
def compel (m : Motion) : Bool := initialBurdenMet m && !factIssue m.response

/-- For contrast only, the court of appeals' reading in No. 25-0994: without
conclusive proof, a statement of no recollection makes a fact issue. -/
def compelIfConclusive (m : Motion) : Bool :=
  initialBurdenMet m && !factIssue m.response && (m.conclusive || !m.response.noRecollection)

/-- **Memory, denial and intent make no fact issue**, separately or together. -/
theorem denials_raise_nothing (a b c : Bool) :
    factIssue { noRecollection := a, bareDenial := b, noIntent := c } = false := rfl

/-- The movant need not prove the matter conclusively. -/
theorem conclusiveness_not_required (m : Motion) (b : Bool) :
    compel { m with conclusive := b } = compel m := rfl

end TxLaw.Precedent.ElectronicSignature
