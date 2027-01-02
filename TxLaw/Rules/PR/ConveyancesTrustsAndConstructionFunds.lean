import TxLaw.Rules.Core

/-!
# Property Code §§ 5.021, 115.001, 162.001: conveyances, trust jurisdiction, construction funds

Written from the official text. The three sections are unrelated; each has its
own part below.

**Modelled.**
- § 5.021: which estates in land need a written, subscribed and delivered
  instrument, who may subscribe and deliver it, and (§ 5.002) what an
  instrument that fails can still be.
- § 115.001(a)-(d): the district court's jurisdiction over trusts, the courts
  (d) excepts, equity powers, intervention on invocation, and continuing
  supervision. "Trust" and "interested person" come from §§ 111.003, 111.004,
  and trusts under chapter 162 are outside (§ 162.004(b)).
- § 162.001(a)-(d): construction payments and loan receipts as trust funds, the
  contractor's fee, and trust funds paid to a creditor, with the trustees of
  § 162.002, the persons § 162.004(a) leaves out and the construction account of
  § 162.006.

**Dated.** § 162.001(c) as it read before September 1, 2009, and (d), which
H.B. 1513 (81st Leg.) added that day; the Act has no transition or saving
clause. § 115.001 is today's
text: "by or against a trustee" and (a-1) date from September 1, 2007 (H.B. 564
§ 23: trusts existing or created on or after that day); county courts at law
were added September 1, 2011, and S.B. 1197 § 9(d) calls that amendment a
clarification. Earlier texts of § 115.001, and of § 162.001 before September 1,
1997, are not modelled: the trust-fund answer for an earlier day is `none`. The
1997 amending Act (ch. 1018) has not been read, so any transition clause of its
own is not applied.

**Not modelled.**
- § 5.021 is not the whole law of a good deed: a description of the land, a
  grantee, words of grant and the grantor's intent come from other law, as do
  the exceptions courts make for part performance of a parol sale or gift. What
  is a freehold, what "subscribed" and "delivered" take, and capacity and fraud
  are findings. The statute of frauds (Bus. & Com. Code § 26.01) and recording
  (§§ 12.001, 13.001) are other sections.
- Venue and parties (§§ 115.002-115.017, but for § 115.011(a)); the
  jurisdiction other laws confer on the excepted courts, but for statutory
  probate courts (Est. Code § 32.006), a court that creates a management trust
  (Est. Code § 1301.151) and § 142.005(d).
- Beneficiaries (§ 162.003), account records (§ 162.007), misapplication,
  defenses and penalties (§§ 162.031-162.033); who is a contractor or
  subcontractor (findings).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PR.ConveyancesTrustsAndConstructionFunds

/-! ## § 5.021: instrument of conveyance -/

/-- "A conveyance of an estate of inheritance, a freehold, or an estate for more
than one year". -/
inductive Estate where
  | inheritance
  | freehold
  /-- An estate for a term: whole months, and days over (fewer than a month). -/
  | forTerm (months : Nat) (extraDays : Nat)
  deriving DecidableEq, Repr

/-- The three estates the section names. A term must be "more than one year":
exactly one year is not. -/
def Estate.named : Estate → Bool
  | .inheritance => true
  | .freehold => true
  | .forTerm months extraDays => 12 < months || (months == 12 && 0 < extraDays)

#guard !(Estate.forTerm 12 0).named && (Estate.forTerm 12 1).named && !(Estate.forTerm 11 30).named
#guard (Estate.forTerm 13 0).named && Estate.inheritance.named && Estate.freehold.named

/-- Who did the act: "by the conveyor or by the conveyor's agent authorized in
writing". -/
inductive Actor where
  | conveyor
  | agent (authorizedInWriting : Bool)
  /-- Anyone else: the grantee, or a person signing for the conveyor who is not
  the conveyor's agent. -/
  | someoneElse
  deriving DecidableEq, Repr

/-- **A choice:** only the conveyor's own act, or an agent's under written
authority, counts; no one else's, even at the conveyor's spoken direction
(`CaseLaw.signedAtDirection`, `CaseLaw.oralAgentDelivery`). -/
def Actor.qualifies : Actor → Bool
  | .conveyor => true
  | .agent written => written
  | .someoneElse => false

#guard Actor.conveyor.qualifies && (Actor.agent true).qualifies
#guard !(Actor.agent false).qualifies && !Actor.someoneElse.qualifies

structure Instrument where
  /-- "in land and tenements" -/
  inLand : Bool := true
  estate : Estate := .inheritance
  /-- "must be in writing" -/
  inWriting : Bool := true
  /-- Who subscribed it; `none` if no one did. -/
  subscribedBy : Option Actor := some .conveyor
  /-- Who delivered it; `none` if it was not delivered. -/
  deliveredBy : Option Actor := some .conveyor
  deriving DecidableEq, Repr

/-- Does § 5.021 reach the conveyance? -/
def reached (i : Instrument) : Bool := i.inLand && i.estate.named

#guard reached {} && !reached { inLand := false } && !reached { estate := .forTerm 12 0 }

/-- "must be in writing and must be subscribed and delivered by the conveyor or
by the conveyor's agent authorized in writing". Each of the two acts may be the
conveyor's or such an agent's. -/
def formalitiesMet (i : Instrument) : Bool :=
  i.inWriting && i.subscribedBy.any Actor.qualifies && i.deliveredBy.any Actor.qualifies

#guard formalitiesMet {} && !formalitiesMet { inWriting := false }
#guard !formalitiesMet { subscribedBy := none } && !formalitiesMet { deliveredBy := none }
#guard formalitiesMet { subscribedBy := some .conveyor, deliveredBy := some (.agent true) }
#guard !formalitiesMet { subscribedBy := some (.agent false) }

inductive Result where
  /-- § 5.021 says nothing about this conveyance. -/
  | notReached
  | meets
  | fails
  deriving DecidableEq, Repr

def section5021 (i : Instrument) : Result :=
  if reached i then (if formalitiesMet i then .meets else .fails) else .notReached

#guard section5021 {} == .meets
#guard section5021 { subscribedBy := some .someoneElse } == .fails
/-- An unsigned one-year lease is outside § 5.021; one a day longer is not. -/
example : section5021 { estate := .forTerm 12 0, subscribedBy := none } = .notReached ∧
    section5021 { estate := .forTerm 12 1, subscribedBy := none } = .fails := by decide

/-- § 5.002: "An instrument intended as a conveyance of real property or an
interest in real property that, because of this chapter, fails as a conveyance
in whole or in part is enforceable to the extent permitted by law as a contract
to convey the property or interest." It speaks of an "instrument", so a
conveyance with no writing is outside it. Whether other law permits enforcement
is a finding. -/
def enforceableAsContract (i : Instrument) (intendedAsConveyance permittedByLaw : Bool) : Bool :=
  i.inWriting && section5021 i == .fails && intendedAsConveyance && permittedByLaw

#guard enforceableAsContract { deliveredBy := none } true true
#guard !enforceableAsContract { deliveredBy := none } true false
#guard !enforceableAsContract {} true true
#guard !enforceableAsContract { inWriting := false } true true

/-- **§ 5.002 gives an oral conveyance nothing.** -/
theorem oral_not_saved_by_5002 (i : Instrument) (a b : Bool) (h : i.inWriting = false) :
    enforceableAsContract i a b = false := by
  simp [enforceableAsContract, h]

/-- No one with authority to do so signed a conveyance § 5.021 reaches. The El
Paso court holds such a deed void, passing no title even to an innocent
purchaser from the grantee (`CaseLaw.unsignedDeedVoid_ruling`). -/
def voidForWantOfSignature (i : Instrument) : Bool :=
  reached i && !i.subscribedBy.any Actor.qualifies

#guard voidForWantOfSignature { subscribedBy := some .someoneElse }
#guard !voidForWantOfSignature {}
#guard !voidForWantOfSignature { estate := .forTerm 6 0, subscribedBy := none }

/-- A deed void for want of a signature does not meet § 5.021. -/
theorem void_fails (i : Instrument) (h : voidForWantOfSignature i = true) :
    section5021 i = .fails := by
  simp only [voidForWantOfSignature, Bool.and_eq_true, Bool.not_eq_true'] at h
  simp [section5021, formalitiesMet, h.1, h.2]

/-- **Every instrument gets one answer**, and it is "fails" only for a
conveyance the section reaches. -/
theorem fails_iff (i : Instrument) :
    section5021 i = .fails ↔ reached i = true ∧ formalitiesMet i = false := by
  cases h₁ : reached i <;> cases h₂ : formalitiesMet i <;> simp [section5021, h₁, h₂]

/-! ## § 115.001: jurisdiction over trusts -/

/-- § 111.003: "a 'trust' is an express trust only and does not include" a
resulting, constructive or business trust or a security instrument. § 162.004(b):
"The Texas Trust Act (Chapters 111 through 115) does not apply to any trust
created under this chapter". -/
inductive TrustKind where
  | express | resulting | constructive | business | securityInstrument
  /-- Trust funds under chapter 162. -/
  | constructionFunds
  deriving DecidableEq, Repr

def TrustKind.withinTrustCode (t : TrustKind) : Bool := t == .express

#guard TrustKind.express.withinTrustCode && !TrustKind.constructive.withinTrustCode
#guard !TrustKind.constructionFunds.withinTrustCode && !TrustKind.business.withinTrustCode

/-- What the proceeding is to do: § 115.001(a)(1)-(10), or something else. -/
inductive Matter where
  | construeInstrument          -- (1)
  | applicableLaw              -- (2)
  | appointOrRemoveTrustee     -- (3)
  | trusteePowersAndLiability  -- (4)
  | ascertainBeneficiaries     -- (5)
  | factsOfAdministration      -- (6)
  | questionOfAdministration   -- (7)
  | relieveTrustee             -- (8)
  | accountingAndFees          -- (9)
  | surcharge                  -- (10)
  /-- Relief (a) does not list; `which` tells one such request from another. -/
  | notListed (which : Nat)
  deriving DecidableEq, Repr

/-- Is the matter one of (a)(1)-(10)? -/
def Matter.listed : Matter → Bool
  | .notListed _ => false
  | _ => true

#guard Matter.surcharge.listed && !(Matter.notListed 1).listed

/-- How a trustee is a party, if at all. -/
inductive TrusteeParty where
  | none
  | asTrustee
  | personally
  deriving DecidableEq, Repr

structure Proceeding where
  trust : TrustKind := .express
  matter : Matter := .construeInstrument
  trustee : TrusteeParty := .none
  /-- A "proceeding concerning trusts". -/
  concernsTrust : Bool := true
  deriving DecidableEq, Repr

/-- (a): "all proceedings by or against a trustee and all proceedings concerning
trusts". (a-1): a proceeding is within (a) "whether or not the proceeding is
listed", so `matter` is not asked.

**A choice:** "by or against a trustee" means the trustee as trustee; a suit
against the person on a private matter that does not concern the trust is not
one (`CaseLaw.trusteePersonalCapacity`). -/
def withinA (p : Proceeding) : Bool :=
  p.trust.withinTrustCode && (p.trustee == .asTrustee || p.concernsTrust)

#guard withinA {} && withinA { trustee := .asTrustee, concernsTrust := false }
#guard !withinA { trustee := .personally, concernsTrust := false }
#guard !withinA { trust := .constructive }
#guard !withinA { trust := .constructionFunds, trustee := .asTrustee }

/-- (a-1): "The list of proceedings described by Subsection (a) ... is not
exhaustive." -/
theorem list_not_exhaustive (p : Proceeding) (m : Matter) :
    withinA { p with matter := m } = withinA p := rfl

inductive CourtLevel where
  | district | statutoryProbate | justice | countyAtLaw | constitutionalCounty | other
  deriving DecidableEq, Repr

/-- A court, as it stands toward the trust in question. -/
structure Forum where
  level : CourtLevel
  /-- (d)(2): it "creates" this trust "under Subchapter B, Chapter 1301, Estates Code". -/
  createdUnder1301 : Bool := false
  /-- (d)(3): it "creates" this trust "under Section 142.005". -/
  createdUnder142 : Bool := false
  /-- Other law confers jurisdiction of this proceeding on it (a finding). -/
  conferredByOtherLaw : Bool := false
  deriving DecidableEq, Repr

/-- (d)(1)-(5): the courts the exception names. -/
def excepted (f : Forum) : Bool :=
  f.level == .statutoryProbate            -- (1)
    || f.createdUnder1301                 -- (2)
    || f.createdUnder142                  -- (3)
    || f.level == .justice                -- (4)
    || f.level == .countyAtLaw            -- (5)

#guard excepted { level := .countyAtLaw } && excepted { level := .justice }
#guard !excepted { level := .constitutionalCounty } && !excepted { level := .district }
#guard excepted { level := .constitutionalCounty, createdUnder142 := true }

/-- "jurisdiction conferred by law". Est. Code § 32.006 gives a statutory probate
court "an action by or against a trustee" and "an action involving" a trust;
Est. Code § 1301.151 gives a court that creates a management trust "the same
jurisdiction to hear matters relating to the trust" as it has over guardianship;
§ 142.005(d) gives the court that creates a trust under it "continuing
jurisdiction and supervisory power over the trust". -/
def conferred (f : Forum) (p : Proceeding) : Bool :=
  (f.level == .statutoryProbate && withinA p) || f.createdUnder1301 || f.createdUnder142
    || f.conferredByOtherLaw

#guard conferred { level := .statutoryProbate } {}
#guard !conferred { level := .countyAtLaw } {}
#guard conferred { level := .other, createdUnder142 := true } {}
#guard conferred { level := .constitutionalCounty, createdUnder1301 := true } {}

/-- (a), (d): may this court hear the proceeding? -/
def hasJurisdiction (f : Forum) (p : Proceeding) : Bool :=
  withinA p && (f.level == .district || (excepted f && conferred f p))

#guard hasJurisdiction { level := .district } {}
#guard hasJurisdiction { level := .statutoryProbate } {}
#guard !hasJurisdiction { level := .countyAtLaw } {}
#guard hasJurisdiction { level := .countyAtLaw, conferredByOtherLaw := true } {}
#guard !hasJurisdiction { level := .constitutionalCounty, conferredByOtherLaw := true } {}
#guard !hasJurisdiction { level := .district } { trust := .resulting }
#guard hasJurisdiction { level := .constitutionalCounty, createdUnder1301 := true } {}

/-- (d): "The jurisdiction of the district court is exclusive except for
jurisdiction conferred by law on" the listed courts. Is it exclusive, given the
other courts there are? -/
def districtExclusive (p : Proceeding) (others : List Forum) : Bool :=
  withinA p && others.all fun f => f.level == .district || !hasJurisdiction f p

#guard districtExclusive {} [{ level := .countyAtLaw }, { level := .constitutionalCounty }]
#guard !districtExclusive {} [{ level := .statutoryProbate }]

/-- **The exception takes away exclusivity, never the district court's own
jurisdiction.** -/
theorem district_always (f : Forum) (p : Proceeding) (hf : f.level = .district)
    (h : withinA p = true) : hasJurisdiction f p = true := by
  simp [hasJurisdiction, hf, h]

/-- **No other court has it**: one outside (d)(1)-(5) has none, whatever other
law says. -/
theorem unlisted_court_none (f : Forum) (p : Proceeding) (hf : f.level ≠ .district)
    (h : excepted f = false) : hasJurisdiction f p = false := by
  simp [hasJurisdiction, h, hf]

/-- **A statutory probate court shares it** (Est. Code §§ 32.006, 32.007(2)-(3)),
for every proceeding within (a). -/
theorem probate_concurrent (f : Forum) (p : Proceeding) (hf : f.level = .statutoryProbate)
    (h : withinA p = true) :
    hasJurisdiction f p = true ∧ districtExclusive p [f] = false := by
  have : hasJurisdiction f p = true := by simp [hasJurisdiction, excepted, conferred, hf, h]
  exact ⟨this, by simp [districtExclusive, h, this, hf]⟩

/-- (b): "The district court may exercise the powers of a court of equity in
matters pertaining to trusts." Does (b) itself grant the power? It names only
the district court; `false` for another court means (b) grants it nothing, not
that it has no equity power under other law. -/
def equityPowersGrantedByB (f : Forum) (pertainsToTrusts : Bool) : Bool :=
  f.level == .district && pertainsToTrusts

#guard equityPowersGrantedByB { level := .district } true
#guard !equityPowersGrantedByB { level := .district } false

/-- § 111.004(7): "'Interested person' means a trustee, beneficiary, or any other
person having an interest in or a claim against the trust or any person who is
affected by the administration of the trust." For anyone but "a trustee or named
beneficiary" it "must be determined according to the particular purposes of and
matter involved". § 115.011(a): "Any interested person may bring an action". -/
inductive Person where
  | trustee
  | namedBeneficiary
  /-- Anyone else, with the determination for this matter. -/
  | other (foundInterested : Bool)
  deriving DecidableEq, Repr

def Person.interested : Person → Bool
  | .trustee => true
  | .namedBeneficiary => true
  | .other found => found

#guard Person.trustee.interested && Person.namedBeneficiary.interested
#guard !(Person.other false).interested && (Person.other true).interested

/-- (c), first sentence: "The court may intervene in the administration of a trust
to the extent that the court's jurisdiction is invoked by an interested person or
as otherwise provided by law." `invoked` is who asked for what; `byLaw` the
matters other law opens. -/
def mayIntervene (m : Matter) (invoked : List (Person × Matter)) (byLaw : List Matter) : Bool :=
  invoked.any (fun (who, what) => who.interested && what == m) || byLaw.contains m

#guard mayIntervene .accountingAndFees [(.namedBeneficiary, .accountingAndFees)] []
#guard !mayIntervene .surcharge [(.namedBeneficiary, .accountingAndFees)] []
#guard !mayIntervene .surcharge [(.other false, .surcharge)] []
#guard mayIntervene .surcharge [] [.surcharge]
-- Asking for one unlisted thing does not open another.
#guard mayIntervene (.notListed 1) [(.namedBeneficiary, .notListed 1)] []
#guard !mayIntervene (.notListed 2) [(.namedBeneficiary, .notListed 1)] []

/-- **"To the extent"**: with no interested person asking and no other law, there
is nothing the court may do. -/
theorem no_invocation (m : Matter) (invoked : List (Person × Matter))
    (h : ∀ x ∈ invoked, x.1.interested = false) : mayIntervene m invoked [] = false := by
  simp only [mayIntervene, List.contains_nil, Bool.or_false, List.any_eq_false]
  intro x hx
  simp [h x hx]

/-- (c), second sentence: "A trust is not subject to continuing judicial
supervision unless the court orders continuing judicial supervision."

**A choice:** § 142.005(d), the narrower provision, gives the court that creates
a trust under it "continuing jurisdiction and supervisory power" with no further
order (`CaseLaw.supervisionOf142Trust`). -/
def continuingSupervision (courtOrdersIt createdUnder142 : Bool) : Bool :=
  courtOrdersIt || createdUnder142

#guard !continuingSupervision false false && continuingSupervision true false
#guard continuingSupervision false true

/-! ## § 162.001: construction payments and loan receipts as trust funds -/

/-- The persons chapter 162 sorts. -/
inductive Principal where
  | contractor | subcontractor | owner | anyoneElse
  deriving DecidableEq, Repr

/-- In their own right, or as "an officer, director, or agent" of one. -/
inductive Capacity where
  | ownRight | officer | director | agent
  deriving DecidableEq, Repr

/-- § 162.004(a): "This chapter does not apply to" these. -/
inductive LeftOut where
  /-- (1): "a bank, savings and loan, or other lender". -/
  | lender
  /-- (2): "a title company or other closing agent". -/
  | closingAgent
  /-- (3): "a corporate surety who issues a payment bond covering the contract". -/
  | paymentBondSurety
  deriving DecidableEq, Repr

structure Party where
  principal : Principal
  capacity : Capacity := .ownRight
  leftOut : Option LeftOut := none
  deriving DecidableEq, Repr

/-- The real property, as both (a) and (b) ask: "specific real property in this
state". -/
inductive Land where
  | specificInTexas | specificElsewhere | notSpecific
  deriving DecidableEq, Repr

/-- A payment said to be a construction payment. § 162.004(c): the chapter
applies to "a public or private construction contract", bonded or not, so
neither is asked. -/
structure Payment where
  payee : Party
  /-- "under a construction contract" -/
  underConstructionContract : Bool := true
  improves : Land := .specificInTexas
  deriving DecidableEq, Repr

/-- (a): "Construction payments are trust funds under this chapter if the payments
are made to a contractor or subcontractor or to an officer, director, or agent of
a contractor or subcontractor, under a construction contract for the improvement
of specific real property in this state." -/
def paymentIsTrust (p : Payment) : Bool :=
  p.payee.leftOut.isNone
    && (p.payee.principal == .contractor || p.payee.principal == .subcontractor)
    && p.underConstructionContract && p.improves == .specificInTexas

#guard paymentIsTrust { payee := { principal := .contractor } }
#guard paymentIsTrust { payee := { principal := .subcontractor, capacity := .agent } }
#guard !paymentIsTrust { payee := { principal := .owner } }
#guard !paymentIsTrust { payee := { principal := .contractor }, underConstructionContract := false }
#guard !paymentIsTrust { payee := { principal := .contractor }, improves := .specificElsewhere }
#guard !paymentIsTrust { payee := { principal := .contractor, leftOut := some .lender } }

/-- **(a) does not name the owner**, though (b) does. -/
theorem owner_payment_not_trust (p : Payment) (h : p.payee.principal = .owner) :
    paymentIsTrust p = false := by
  simp [paymentIsTrust, h]

/-- What secures the loan. -/
inductive Security where
  | unsecured
  /-- Security, but no lien on the property to be improved. -/
  | otherCollateralOnly
  | lienOnPropertyInPart
  | lienOnPropertyInWhole
  deriving DecidableEq, Repr

/-- "secured in whole or in part by a lien on the property" -/
def Security.lienOnProperty : Security → Bool
  | .lienOnPropertyInPart => true
  | .lienOnPropertyInWhole => true
  | _ => false

#guard Security.lienOnPropertyInPart.lienOnProperty && !Security.otherCollateralOnly.lienOnProperty

structure Loan where
  borrower : Party
  /-- Borrowed "for the purpose of improving" the property. -/
  forImproving : Bool := true
  property : Land := .specificInTexas
  security : Security := .lienOnPropertyInWhole
  deriving DecidableEq, Repr

/-- (b): "Loan receipts are trust funds under this chapter if the funds are
borrowed by a contractor, subcontractor, or owner or by an officer, director, or
agent of a contractor, subcontractor, or owner for the purpose of improving
specific real property in this state, and the loan is secured in whole or in part
by a lien on the property." No construction contract is asked for. -/
def loanIsTrust (l : Loan) : Bool :=
  l.borrower.leftOut.isNone && l.borrower.principal != .anyoneElse
    && l.forImproving && l.property == .specificInTexas && l.security.lienOnProperty

#guard loanIsTrust { borrower := { principal := .owner } }
#guard loanIsTrust
  { borrower := { principal := .owner, capacity := .director }, security := .lienOnPropertyInPart }
#guard !loanIsTrust { borrower := { principal := .owner }, security := .unsecured }
#guard !loanIsTrust { borrower := { principal := .contractor }, security := .otherCollateralOnly }
#guard !loanIsTrust { borrower := { principal := .contractor }, forImproving := false }
#guard !loanIsTrust { borrower := { principal := .anyoneElse } }

/-- The two ways money becomes trust funds. -/
inductive Receipt where
  | payment (p : Payment)
  | loan (l : Loan)
  deriving DecidableEq, Repr

def trustFunds : Receipt → Bool
  | .payment p => paymentIsTrust p
  | .loan l => loanIsTrust l

#guard trustFunds (.payment { payee := { principal := .contractor } })
#guard trustFunds (.loan { borrower := { principal := .owner } })

/-- The contract (c)(1) describes, and what § 162.006 asks of it. -/
structure FeeContract where
  written : Bool := true
  /-- Entered by "the contractor and property owner". -/
  betweenContractorAndOwner : Bool := true
  improves : Land := .specificInTexas
  /-- The day it was entered into. -/
  entered : Day
  /-- "the payment by the owner of the costs of construction" -/
  ownerPaysCosts : Bool := true
  /-- "a ... fee specified in the contract payable to the contractor" -/
  feeSpecified : Bool := true
  /-- "a reasonable fee" (a finding). -/
  feeReasonable : Bool := true
  /-- § 162.006(a): "improvements to a residential homestead". -/
  residentialHomestead : Bool := false
  /-- § 162.006(a): the contract "amount". -/
  amount : Cents := 0
  deriving DecidableEq, Repr

/-- § 162.006(a): "A contractor who enters into a written contract with a property
owner to construct improvements to a residential homestead for an amount
exceeding $5,000 shall deposit the trust funds in a construction account". -/
def accountRequired (k : FeeContract) : Bool :=
  k.written && k.betweenContractorAndOwner && k.residentialHomestead && 5_000_00 < k.amount

#guard !accountRequired { entered := date 2026 1 1, residentialHomestead := true, amount := 5_000_00 }
#guard accountRequired { entered := date 2026 1 1, residentialHomestead := true, amount := 5_000_01 }
#guard !accountRequired { entered := date 2026 1 1, amount := 90_000_00 }

structure Fee where
  /-- The fee is "payable to a contractor". -/
  payableToContractor : Bool := true
  contract : FeeContract
  /-- The day construction of the improvement commenced. -/
  commenced : Day
  /-- "the fee is earned as provided by the contract" -/
  earned : Bool := true
  paidToContractor : Bool := true
  /-- "disbursed from a construction account described by Section 162.006" -/
  disbursedFromAccount : Bool := false
  deriving DecidableEq, Repr

/-- (c)(1): "a written construction contract for the improvement of specific real
property in this state before the commencement of construction of the improvement
and the contract provides for the payment by the owner of the costs of
construction and a reasonable fee specified in the contract payable to the
contractor".

**A choice:** "before" is compared by day, so a contract entered the day work
began is not "before" (`CaseLaw.sameDayContract`). -/
def feeContractQualifies (f : Fee) : Bool :=
  f.contract.written && f.contract.betweenContractorAndOwner
    && f.contract.improves == .specificInTexas && decide (f.contract.entered < f.commenced)
    && f.contract.ownerPaysCosts && f.contract.feeSpecified && f.contract.feeReasonable

/-- (c)(2): "the fee is earned as provided by the contract and paid to the
contractor or disbursed from a construction account described by Section 162.006,
if applicable".

**A choice:** either route serves, even where an account is required: paid
straight to the contractor is enough (`CaseLaw.feeRouteWhenAccountRequired`). -/
def feeEarnedAndPaid (f : Fee) : Bool :=
  f.earned && (f.paidToContractor || (accountRequired f.contract && f.disbursedFromAccount))

/-- (c), since September 1, 2009: "A fee payable to a contractor is not considered
trust funds if" (1) "and" (2). -/
def feeExcluded (f : Fee) : Bool :=
  f.payableToContractor && feeContractQualifies f && feeEarnedAndPaid f

/-- (c) before September 1, 2009 (back to September 1, 1997; earlier text is not
modelled, and `feeExcludedOn` gives it no answer): with the contract of today's
(1), "the fee paid to the contractor is not considered trust funds". Nothing
about its being earned or disbursed from an account. -/
def feeExcludedBefore2009 (f : Fee) : Bool :=
  f.payableToContractor && feeContractQualifies f && f.paidToContractor

/-- The day H.B. 1513 (81st Leg.) took effect. -/
def amended2009 : Day := date 2009 9 1

/-- The earliest day whose text of (c) is modelled. -/
def amended1997 : Day := date 1997 9 1

/-- (c) as of the day the fee was paid or disbursed; `none` before September 1,
1997.

**A choice:** H.B. 1513 has no transition clause, so the text in force on that
day is used (`CaseLaw.whichTextAcross2009`). -/
def feeExcludedOn (paid : Day) (f : Fee) : Option Bool :=
  if paid < amended1997 then none
  else some (if amended2009 ≤ paid then feeExcluded f else feeExcludedBefore2009 f)

def sampleFee : Fee := { contract := { entered := date 2026 1 5 }, commenced := date 2026 1 12 }

#guard feeContractQualifies sampleFee && feeEarnedAndPaid sampleFee && feeExcluded sampleFee
-- Entered the day work began: not "before".
#guard !feeExcluded { sampleFee with commenced := date 2026 1 5 }
#guard feeExcluded { sampleFee with commenced := date 2026 1 6 }
#guard !feeExcluded { sampleFee with payableToContractor := false }
#guard !feeExcluded { sampleFee with contract := { sampleFee.contract with written := false } }
#guard !feeExcluded { sampleFee with contract := { sampleFee.contract with feeReasonable := false } }
#guard !feeExcluded { sampleFee with paidToContractor := false }
-- Disbursed from an account counts only where § 162.006 calls for one.
#guard !feeEarnedAndPaid { sampleFee with paidToContractor := false, disbursedFromAccount := true }
#guard feeEarnedAndPaid { sampleFee with paidToContractor := false, disbursedFromAccount := true, contract := { sampleFee.contract with residentialHomestead := true, amount := 80_000_00 } }
-- An unearned fee already paid: excluded under the old words, not under today's.
#guard feeExcludedOn (date 2009 8 31) { sampleFee with earned := false } == some true
#guard feeExcludedOn (date 2009 9 1) { sampleFee with earned := false } == some false
#guard feeExcludedOn (date 1997 8 31) sampleFee == none

/-- And the other way: a fee disbursed from a required account, not shown as paid
to the contractor, is out under today's words and was not under the old ones. -/
example :
    let f : Fee := { sampleFee with
      paidToContractor := false, disbursedFromAccount := true
      contract := { sampleFee.contract with residentialHomestead := true, amount := 80_000_00 } }
    feeExcluded f = true ∧ feeExcludedBefore2009 f = false := by decide

/-- Is the money trust funds, on the day it was paid? (a) or (b) must make it
so, and (c), where the money is a contractor's fee, must not take it out. `none`
before September 1, 1997. -/
def trustFundsAfterFee (r : Receipt) (fee : Option Fee) (paid : Day) : Option Bool :=
  match fee with
  | none => if paid < amended1997 then none else some (trustFunds r)
  | some f => (feeExcludedOn paid f).map fun out => trustFunds r && !out

def contractorPaid : Receipt := .payment { payee := { principal := .contractor } }

#guard trustFundsAfterFee contractorPaid none (date 2026 2 1) == some true
#guard trustFundsAfterFee contractorPaid (some sampleFee) (date 2026 2 1) == some false
#guard trustFundsAfterFee contractorPaid (some { sampleFee with earned := false })
  (date 2026 2 1) == some true
#guard trustFundsAfterFee contractorPaid none (date 1990 1 1) == none

/-- **(c) only takes away**: nothing becomes trust funds by being a fee. -/
theorem fee_only_narrows (r : Receipt) (fee : Option Fee) (paid : Day)
    (h : trustFundsAfterFee r fee paid = some true) : trustFunds r = true := by
  cases fee with
  | none =>
    simp only [trustFundsAfterFee] at h
    split at h
    · cases h
    · exact Option.some.inj h
  | some f =>
    simp only [trustFundsAfterFee, Option.map_eq_some_iff] at h
    obtain ⟨out, _, hout⟩ := h
    simp only [Bool.and_eq_true] at hout
    exact hout.1

/-- **An unearned fee stays in trust** under today's words. -/
theorem unearned_not_excluded (f : Fee) (h : f.earned = false) : feeExcluded f = false := by
  simp [feeExcluded, feeEarnedAndPaid, h]

/-- § 162.002: "A contractor, subcontractor, or owner or an officer, director, or
agent of a contractor, subcontractor, or owner, who receives trust funds or who
has control or direction of trust funds, is a trustee of the trust funds." -/
def isTrustee (p : Party) (receives controlsOrDirects : Bool) : Bool :=
  p.leftOut.isNone && p.principal != .anyoneElse && (receives || controlsOrDirects)

#guard isTrustee { principal := .owner, capacity := .officer } false true
#guard !isTrustee { principal := .contractor } false false
#guard !isTrustee { principal := .contractor, leftOut := some .closingAgent } true true

/-- The facts (d) turns on. -/
structure CreditorPayment where
  /-- How the money paid over was received. -/
  funds : Receipt
  /-- Where that money is a contractor's fee: the fee, and the day it was paid or
  disbursed, which dates (c). -/
  fee : Option (Fee × Day) := none
  debtor : Party
  /-- The debtor "receives" the funds, or "has control or direction of" them
  (§ 162.002). -/
  receives : Bool := true
  controlsOrDirects : Bool := false
  /-- Paid to a creditor "under this chapter" (a finding). -/
  underChapter : Bool := true
  /-- The day the creditor was paid. -/
  paid : Day
  deriving DecidableEq, Repr

/-- The "trust funds" of (d): (a) or (b), less a fee (c) takes out. -/
def CreditorPayment.trust (c : CreditorPayment) : Bool :=
  match c.fee with
  | none => trustFunds c.funds
  | some (f, feePaid) => trustFundsAfterFee c.funds (some f) feePaid == some true

/-- (d): "Trust funds paid to a creditor under this chapter are not property or an
interest in property of a debtor who is a trustee described by Section 162.002."
Added September 1, 2009; dated by the day the creditor was paid, as a choice like
that for (c). `false` means (d) does not take the funds out of the debtor's
property, not that they are in it. -/
def notDebtorsProperty (c : CreditorPayment) : Bool :=
  decide (amended2009 ≤ c.paid) && c.trust && c.underChapter
    && isTrustee c.debtor c.receives c.controlsOrDirects

def paidOver : CreditorPayment :=
  { funds := contractorPaid, debtor := { principal := .contractor }, paid := date 2026 3 1 }

#guard notDebtorsProperty paidOver
#guard notDebtorsProperty { paidOver with paid := date 2009 9 1 }
#guard !notDebtorsProperty { paidOver with paid := date 2009 8 31 }
#guard !notDebtorsProperty { paidOver with underChapter := false }
#guard !notDebtorsProperty
  { paidOver with funds := .payment { payee := { principal := .owner } } }
#guard !notDebtorsProperty { paidOver with fee := some (sampleFee, date 2026 2 1) }
#guard notDebtorsProperty
  { paidOver with fee := some ({ sampleFee with earned := false }, date 2026 2 1) }
#guard !notDebtorsProperty { paidOver with receives := false }
#guard !notDebtorsProperty
  { paidOver with debtor := { principal := .contractor, leftOut := some .lender } }

/-- **A debtor whom § 162.004(a) leaves out gets nothing from (d).** -/
theorem leftOut_debtor_not_within_d (c : CreditorPayment) (k : LeftOut)
    (h : c.debtor.leftOut = some k) : notDebtorsProperty c = false := by
  simp [notDebtorsProperty, isTrustee, h]

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.PR, "5.002"), (.PR, "5.021"), (.PR, "111.003"), (.PR, "111.004"), (.PR, "115.001"),
    (.PR, "115.011"), (.PR, "142.005"), (.PR, "162.001"), (.PR, "162.002"), (.PR, "162.004"),
    (.PR, "162.006"), (.ES, "32.006"), (.ES, "32.007"),
    (.ES, "1301.151")]

#guard citesExist cites

/-! ## Questions -/

namespace CaseLaw

/-- `voidForWantOfSignature`. -/
def unsignedDeedVoid : OpenQuestion where
  sections := [(.PR, "5.021")]
  question := "§ 5.021 says a conveyance \"must\" be subscribed but not what follows if it \
    is not. Does a deed signed by neither the conveyor nor an authorized agent pass any \
    title, say to an innocent purchaser from the grantee?"
  assumed := "No: it is void and passes nothing (`voidForWantOfSignature`)."

def unsignedDeedVoid_ruling : Ruling unsignedDeedVoid where
  citation := "Sanchez v. Telles, 960 S.W.2d 762, 768 (Tex. App.—El Paso 1997, pet. denied)"
  opinion := 2427912
  court := .appeals
  words := "the failure of Montoya or her attorney-in-fact to sign the deed created a void \
    deed ab initio. A deed which is void cannot pass title even to an innocent purchaser \
    from the grantee."
  holding := "A deed the grantor and her attorney-in-fact did not sign is void from the \
    start under § 5.021 and passes no title, even to an innocent purchaser from the grantee."
  changed := false
  currency := "§ 5.021 has not been amended since its codification effective January 1, \
    1984; the opinion quotes it in the present words."

/-- `Actor.qualifies`. -/
def signedAtDirection : OpenQuestion where
  sections := [(.PR, "5.021")]
  question := "Is a deed \"subscribed ... by the conveyor\" when another person writes the \
    conveyor's name in the conveyor's presence and at the conveyor's direction, with no \
    written authority?"
  assumed := "No: only the conveyor's own act or that of an agent authorized in writing \
    counts."

theorem signedAtDirection_settled : Settled signedAtDirection := sorry

/-- `Actor.qualifies`, for delivery. -/
def oralAgentDelivery : OpenQuestion where
  sections := [(.PR, "5.021")]
  question := "Must an agent who only delivers a deed the conveyor signed be \"authorized in \
    writing\"?"
  assumed := "Yes: the words \"agent authorized in writing\" govern delivery as well as \
    subscription."

theorem oralAgentDelivery_settled : Settled oralAgentDelivery := sorry

/-- `withinA`. -/
def trusteePersonalCapacity : OpenQuestion where
  sections := [(.PR, "115.001")]
  question := "Does \"all proceedings by or against a trustee\" reach a suit against a \
    trustee on a private matter that does not concern the trust?"
  assumed := "No: the trustee must be a party as trustee."

theorem trusteePersonalCapacity_settled : Settled trusteePersonalCapacity := sorry

/-- `continuingSupervision`. -/
def supervisionOf142Trust : OpenQuestion where
  sections := [(.PR, "115.001"), (.PR, "142.005")]
  question := "§ 115.001(c) requires an order for continuing judicial supervision; \
    § 142.005(d) gives the creating court \"continuing jurisdiction and supervisory power\". \
    Is a § 142.005 trust under continuing supervision without an order?"
  assumed := "Yes: § 142.005(d) controls."

theorem supervisionOf142Trust_settled : Settled supervisionOf142Trust := sorry

/-- `feeContractQualifies`. -/
def sameDayContract : OpenQuestion where
  sections := [(.PR, "162.001")]
  question := "Is a contract entered on the day construction commenced, but earlier that \
    day, entered \"before the commencement of construction\"?"
  assumed := "The days are compared: the same day is not before."

theorem sameDayContract_settled : Settled sameDayContract := sorry

/-- `feeEarnedAndPaid`. -/
def feeRouteWhenAccountRequired : OpenQuestion where
  sections := [(.PR, "162.001"), (.PR, "162.006")]
  question := "Where § 162.006 requires a construction account, must the contractor's fee \
    be disbursed from it to fall outside the trust, or is payment straight to the \
    contractor enough?"
  assumed := "Either serves: the text says \"paid to the contractor or disbursed from\" the \
    account."

theorem feeRouteWhenAccountRequired_settled : Settled feeRouteWhenAccountRequired := sorry

/-- `feeExcludedOn`, `notDebtorsProperty`. -/
def whichTextAcross2009 : OpenQuestion where
  sections := [(.PR, "162.001")]
  question := "H.B. 1513 (2009) has no transition clause. Which text of § 162.001(c) and (d) \
    governs money under a contract made before September 1, 2009, and paid on or after it?"
  assumed := "The text in force on the day of payment."

theorem whichTextAcross2009_settled : Settled whichTextAcross2009 := sorry

end CaseLaw

end TxLaw.Rules.PR.ConveyancesTrustsAndConstructionFunds
