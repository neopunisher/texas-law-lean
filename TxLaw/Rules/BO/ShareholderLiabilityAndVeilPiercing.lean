import TxLaw.Rules.Core

/-!
# Business Organizations Code §§ 21.223–21.225: shareholder liability and veil piercing

When a holder of shares (or an LLC member, § 101.002) can be held liable for
what the corporation owes. Written from the text in `data/derived/text/BO.jsonl`.

* § 21.223(a)(1)–(3): three limits. With respect to the shares, only the unpaid
  consideration; for a contractual obligation and matters relating to it, no
  alter ego, fraud, sham or similar theory; for any obligation, no liability for
  failing to observe corporate formalities.
* § 21.223(b): actual fraud on the obligee, primarily for the defendant's direct
  personal benefit, takes (a)(2) away, and only (a)(2).
* § 21.224: for an obligation that § 21.223 limits, the liability is exclusive:
  other liability imposed for that obligation is preempted.
* § 21.225: express promises and statutory liability to the obligee survive.
* § 101.002: all of this applies to limited liability companies, subject to
  § 101.114, so liability that the company agreement specifically imposes on a
  member is not barred (`Basis.companyAgreement`).

`barred` says whether these sections stand in the way of a claim. A claim that
is not barred still has to be made out: the tests for alter ego and the other
theories are common law and are **not** modelled, and neither are the statutes
that § 21.225(2) preserves. `barred` applies the current text, with the persons
as named since September 1, 2009; `barredOn` takes a day.

**Version notes.** Before September 1, 2007, § 21.223(a) reached "any affiliate
of such a holder, owner, or subscriber of the corporation"; H.B. 1737, § 74,
added "or" before "of the corporation". § 21.224 got the same "or" on
September 1, 2009 (S.B. 1442, § 34). See `covered223On`, `covered224On` and
`barredOn`; neither Act has a transition clause for these sections, and which
day picks the text is a choice (`CaseLaw.whichDayPicksTheText`). § 101.002 took
effect September 1, 2011 (S.B. 323), with no transition clause; LLC claims from
before then are not modelled.

Also not modelled: Business Corporation Act art. 2.21, which governs acts of
entities formed before 2006 that occurred before they became subject to the
code (§§ 402.005, 402.006, 402.014); § 21.226 (pledgees and trust
administrators); how consideration is fixed and valued (§§ 21.157–21.162: the
amount fixed in compliance with them is a fact supplied); who has "control"
(§ 1.002(1)), and what "actual fraud" is, which the sections do not define
(a finding); the liability of officers, directors or agents as such; close
corporations (Subchapter O); reverse veil piercing.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BO.ShareholderLiabilityAndVeilPiercing

open TxLaw.Rules

/-! ## 1. Which entities, which persons -/

/-- What was formed. § 21.002(5): "'Corporation' or 'domestic corporation' means
a domestic for-profit corporation subject to this chapter." § 101.002 adds the
limited liability company. `other` includes a foreign entity, whose owners'
liability is governed by the law of its formation (§ 1.104), and entities these
sections do not name. -/
inductive EntityKind where
  | texasCorporation | texasLLC | other
  deriving DecidableEq, Repr

/-- Whether §§ 21.223–21.225 speak to the entity at all. -/
def reaches : EntityKind → Bool
  | .texasCorporation => true
  | .texasLLC => true
  | .other => false

#guard reaches .texasCorporation && reaches .texasLLC && !reaches .other

/-- § 1.002(1): "'Affiliate' means a person who controls, is controlled by, or
is under common control with another person." Which of the three. -/
inductive Control where
  | controls | controlledBy | underCommonControl
  deriving DecidableEq, Repr

/-- What the defendant is to the corporation. -/
structure Person where
  /-- "A holder of shares" -/
  holdsShares : Bool := false
  /-- "an owner of any beneficial interest in shares" -/
  ownsBeneficialInterest : Bool := false
  /-- "a subscriber for shares" -/
  subscribed : Bool := false
  /-- "whose subscription has been accepted" (§ 21.165(a): by notifying the
  subscriber in writing). -/
  subscriptionAccepted : Bool := false
  /-- How he is affiliated with a holder, owner or accepted subscriber
  (§ 1.002(1)), if he is. -/
  affiliateOfHolder : Option Control := none
  /-- How he is affiliated with the corporation (§ 1.002(1)), if he is. -/
  affiliateOfCorporation : Option Control := none
  deriving DecidableEq, Repr

/-- "a subscriber for shares whose subscription has been accepted" -/
def Person.acceptedSubscriber (p : Person) : Bool := p.subscribed && p.subscriptionAccepted

/-- The persons of § 21.223(a) as first enacted (2006 to August 31, 2007):
"any affiliate of such a holder, owner, or subscriber of the corporation".
**A choice:** read as written, these are affiliates of holders only, not of the
corporation (`CaseLaw.corporateAffiliateBefore2007`). -/
def Person.coveredAsEnacted (p : Person) : Bool :=
  p.holdsShares || p.ownsBeneficialInterest || p.acceptedSubscriber || p.affiliateOfHolder.isSome

/-- The persons of § 21.223(a) now: "A holder of shares, an owner of any
beneficial interest in shares, or a subscriber for shares whose subscription has
been accepted, or any affiliate of such a holder, owner, or subscriber or of the
corporation". §§ 21.224 and 21.225 name holders, beneficial owners, subscribers
and affiliates.

**A choice:** § 21.224 says "subscriber" without "accepted", but an unaccepted
subscriber is left outside it too: it reaches only an obligation "limited by
Section 21.223", read as limited as to the same person
(`CaseLaw.unacceptedSubscriberPreempted`). -/
def Person.covered (p : Person) : Bool :=
  p.coveredAsEnacted || p.affiliateOfCorporation.isSome

/-- Who § 21.223(a) covers on a day; `none` before the code took effect. -/
def covered223On (p : Person) (d : Day) : Option Bool :=
  (inForceOn Prod.fst
    [(date 2006 1 1, Person.coveredAsEnacted), (date 2007 9 1, Person.covered)] d).map (·.2 p)

/-- Who the preemption of § 21.224 names on a day: the "or" came two years
later than in § 21.223. -/
def covered224On (p : Person) (d : Day) : Option Bool :=
  (inForceOn Prod.fst
    [(date 2006 1 1, Person.coveredAsEnacted), (date 2009 9 1, Person.covered)] d).map (·.2 p)

/-- A shareholder; a subscriber not yet accepted; a parent company under the
"affiliate of the corporation" words, before and after they were added. -/
example : Person.covered { holdsShares := true } = true ∧
    Person.covered { subscribed := true } = false ∧
    Person.covered { subscribed := true, subscriptionAccepted := true } = true ∧
    covered223On { affiliateOfCorporation := some .controls } (date 2007 8 31) = some false ∧
    covered223On { affiliateOfCorporation := some .controls } (date 2007 9 1) = some true ∧
    covered224On { affiliateOfCorporation := some .controls } (date 2009 8 31) = some false ∧
    covered224On { affiliateOfCorporation := some .controls } (date 2009 9 1) = some true ∧
    covered223On { holdsShares := true } (date 2005 12 31) = none := by decide

/-- A person who is only an officer, director, employee or agent is not named. -/
example : Person.covered {} = false := by decide

/-- The text gave two lists from September 2007 to September 2009: a corporate
affiliate was within the limit of § 21.223 but not named in § 21.224. -/
theorem corporate_affiliate_gap_2007_2009 :
    covered223On { affiliateOfCorporation := some .controls } (date 2008 1 1) = some true ∧
    covered224On { affiliateOfCorporation := some .controls } (date 2008 1 1) = some false := by
  decide

/-! ### § 101.002: limited liability companies -/

/-- What the defendant is to a limited liability company. -/
structure LlcRelations where
  member : Bool := false
  assignee : Bool := false
  beneficialOwner : Bool := false
  subscribed : Bool := false
  subscriptionAccepted : Bool := false
  affiliateOfHolder : Option Control := none
  affiliateOfCompany : Option Control := none
  /-- A manager. § 101.002(a) does not list managers. -/
  manager : Bool := false
  deriving DecidableEq, Repr

/-- § 101.002(a), (b)(1)–(3): "apply to a limited liability company and the
company's members, owners, assignees, affiliates, and subscribers"; "shares"
includes "membership interests", "holder" includes a "member" and an
"assignee", "corporation" includes a "limited liability company". (b)(6) points
§ 21.223(a)(1) to Subchapter D of chapter 101; (b)(4) and (5) rename directors
and bylaws and change nothing here. -/
def s101_002 (r : LlcRelations) : Person :=
  { holdsShares := r.member || r.assignee
    ownsBeneficialInterest := r.beneficialOwner
    subscribed := r.subscribed
    subscriptionAccepted := r.subscriptionAccepted
    affiliateOfHolder := r.affiliateOfHolder
    affiliateOfCorporation := r.affiliateOfCompany }

/-- A member is a holder; a manager who is nothing else is not brought in. -/
example : (s101_002 { member := true }).covered = true ∧
    (s101_002 { assignee := true }).covered = true ∧
    (s101_002 { manager := true }).covered = false := by decide

/-- § 101.114: "Except as and to the extent the company agreement specifically
provides otherwise, a member or manager is not liable for a debt, obligation, or
liability of a limited liability company". Whether the member or manager is
shielded by this default. § 101.002(a) is "Subject to" it: **a choice**, it
does not close the actual-fraud route of § 21.223(b)
(`CaseLaw.llcActualFraudDespite101114`). -/
def s101_114 (memberOrManager agreementSpecificallyProvides : Bool) : Bool :=
  memberOrManager && !agreementSpecificallyProvides

#guard s101_114 true false && !s101_114 true true && !s101_114 false false

/-! ## 2. The claim -/

/-- Who is suing. § 21.223(a) speaks of "the corporation or its obligees"; (b)
and § 21.225 of the obligee only. -/
inductive Claimant where
  | corporation | obligee
  deriving DecidableEq, Repr

/-- What the liability is "with respect to". -/
inductive About where
  /-- (a)(1): "the shares" -/
  | shares
  /-- (a)(2): "any contractual obligation of the corporation" -/
  | contractualObligation
  /-- (a)(2): "any matter relating to or arising from the obligation" -/
  | relatedMatter
  /-- Any other obligation of the corporation: a tort or a tax unconnected with
  a contract. -/
  | otherObligation
  deriving DecidableEq, Repr

/-- The theories of (a)(2): "alter ego", "actual or constructive fraud, a sham
to perpetrate a fraud, or other similar theory". The last two constructors are
not named there (`CaseLaw.unnamedTheoriesNeedFraud`). -/
inductive Theory where
  | alterEgo | actualFraud | constructiveFraud | shamToPerpetrateFraud
  | otherSimilarTheory
  | inadequateCapitalization | misuseOfCorporateForm
  deriving DecidableEq, Repr

/-- The formalities of (a)(3): "including the failure to" (A) or (B), and any
other. -/
inductive Formality where
  /-- (A): "comply with this code or the certificate of formation or bylaws" -/
  | complyWithCodeCertificateOrBylaws
  /-- (B): "observe any requirement prescribed by this code or the certificate
  of formation or bylaws ... for acts to be taken" -/
  | observeRequirementForActs
  | anyOtherFormality
  deriving DecidableEq, Repr

/-- § 21.225(1): "expressly assumes, guarantees, or agrees to be personally
liable". -/
inductive PromiseKind where
  | assumes | guarantees | agreesToBePersonallyLiable
  deriving DecidableEq, Repr

structure Promise where
  kind : PromiseKind
  /-- "expressly". **A choice:** it governs all three verbs, not "assumes"
  alone (`CaseLaw.expresslyGovernsEachVerb`). -/
  express : Bool
  /-- "to the obligee". **A choice:** this and "for the obligation" qualify all
  three verbs, not only "agrees to be personally liable"
  (`CaseLaw.obligeeWordsGovernEachVerb`). -/
  toObligee : Bool
  /-- "for the obligation" -/
  forTheObligation : Bool
  deriving DecidableEq, Repr

/-- Where a liability comes from, as § 21.225(2) sorts it: "under this code or
other applicable statute". -/
inductive LawSource where
  | thisCode | otherStatute | commonLaw
  deriving DecidableEq, Repr

/-- The ground on which the defendant is said to be liable. -/
inductive Basis where
  /-- (a)(1): the unpaid consideration for the shares. -/
  | unpaidConsideration
  /-- (a)(2): disregarding the corporation. -/
  | veil (t : Theory)
  /-- (a)(3): a corporate formality not observed. -/
  | formalityFailure (f : Formality)
  /-- The defendant's own conduct, such as a fraud he committed himself.
  `asOwner`: done in the role of shareholder, not as officer, agent or on his
  own account. -/
  | ownConduct (asOwner : Bool)
  /-- A common-law ground that is none of the above for holding the defendant
  liable for the corporation's obligation, such as having accepted the benefits
  of the contract. A liability of his own that is not for that obligation is
  not this. -/
  | otherCommonLaw
  /-- For a limited liability company only: § 101.114, "to the extent the
  company agreement specifically provides otherwise". Enter it only as far as
  the agreement specifically makes this member liable. Whether the claimant can
  enforce the agreement is not modelled. -/
  | companyAgreement
  /-- § 21.225(1). -/
  | promise (p : Promise)
  /-- § 21.225(2): a liability "to the obligee for the obligation" or not. -/
  | liabilityUnder (source : LawSource) (toObligee forTheObligation : Bool)
  deriving DecidableEq, Repr

/-- Whom the fraud mainly served, for "primarily for the direct personal
benefit". -/
inductive Benefit where
  | primarilyDirectPersonalToDefendant
  | primarilyIndirectToDefendant
  | primarilyToCorporation
  | primarilyToSomeoneElse
  deriving DecidableEq, Repr

/-- What the obligee has demonstrated under § 21.223(b). -/
structure FraudShown where
  /-- "caused the corporation to be used for the purpose of perpetrating" an
  actual fraud -/
  causedCorporationToBeUsed : Bool
  /-- "and did perpetrate an actual fraud". Constructive fraud is not. -/
  perpetratedActualFraud : Bool
  /-- "on the obligee" -/
  onThisObligee : Bool
  /-- "primarily for the direct personal benefit of the holder, beneficial
  owner, subscriber, or affiliate": the same one whose liability is in issue. -/
  benefit : Benefit
  deriving DecidableEq, Repr

structure Claim where
  claimant : Claimant
  about : About
  basis : Basis
  /-- `none`: nothing demonstrated under (b). -/
  fraud : Option FraudShown := none
  deriving DecidableEq, Repr

/-! ## 3. § 21.223 -/

/-- § 21.223(a)(1): with respect to "the shares", no liability "other than the
obligation to pay to the corporation the full amount of consideration". -/
def s223_a1 (c : Claim) : Bool :=
  c.about == .shares && c.basis != .unpaidConsideration

/-- (a)(1): what is still owed on the shares. `fixed` is the consideration
"fixed in compliance with Sections 21.157-21.162, for which the shares were or
are to be issued"; `paid` is what the corporation has had of it. It is owed "to
the corporation".

**A choice:** (a)(1) excepts that obligation whoever sues to have it performed,
so these sections do not bar an obligee's suit for the unpaid amount either
(`CaseLaw.obligeeSuesForUnpaidConsideration`). Whether an obligee has such a
suit, and who is paid, are not decided here. -/
def s223_a1_owed (fixed paid : Cents) : Cents := fixed - paid

#guard s223_a1_owed 1_000_00 400_00 = 600_00
#guard s223_a1_owed 1_000_00 1_000_00 = 0
#guard s223_a1 { claimant := .obligee, about := .shares, basis := .otherCommonLaw }
#guard !s223_a1 { claimant := .corporation, about := .shares, basis := .unpaidConsideration }

/-- Paying what was fixed ends the exposure on the shares. -/
theorem paid_in_full_owes_nothing (fixed paid : Cents) (h : fixed ≤ paid) :
    s223_a1_owed fixed paid = 0 :=
  Nat.sub_eq_zero_of_le h

/-- § 21.223(b): "Subsection (a)(2) does not prevent or limit the liability ...
if the obligee demonstrates that the ... [defendant] caused the corporation to
be used for the purpose of perpetrating and did perpetrate an actual fraud on
the obligee primarily for the direct personal benefit of" that defendant. Only
an obligee can do this, and all four parts are needed. -/
def s223_b (c : Claim) : Bool :=
  c.claimant == .obligee &&
    c.fraud.any fun f =>
      f.causedCorporationToBeUsed && f.perpetratedActualFraud && f.onThisObligee &&
        f.benefit == .primarilyDirectPersonalToDefendant

/-- (a)(2) speaks of "any contractual obligation of the corporation or any
matter relating to or arising from the obligation". -/
def contractRelated : About → Bool
  | .contractualObligation => true
  | .relatedMatter => true
  | .shares => false
  | .otherObligation => false

/-- The grounds that are "on the basis that" the defendant is the alter ego,
"or on the basis of" fraud, sham or a similar theory. **A choice:** a person's
own conduct done outside the shareholder's role is not one of them
(`CaseLaw.ownConductNotAsOwner`). -/
def onAnA2Theory : Basis → Bool
  | .veil _ => true
  | .ownConduct asOwner => asOwner
  | _ => false

/-- § 21.223(a)(2), with (b): the bar for a contractual obligation and related
matters. -/
def s223_a2 (c : Claim) : Bool :=
  contractRelated c.about && onAnA2Theory c.basis && !s223_b c

/-- § 21.223(a)(3): "any obligation of the corporation on the basis of the
failure of the corporation to observe any corporate formality". Every formality,
every obligation, both claimants; (b) does not touch it. -/
def s223_a3 (c : Claim) : Bool :=
  match c.basis with
  | .formalityFailure _ => true
  | _ => false

/-- A fraud shown in all four parts. -/
def fullFraud : FraudShown :=
  { causedCorporationToBeUsed := true, perpetratedActualFraud := true,
    onThisObligee := true, benefit := .primarilyDirectPersonalToDefendant }

/-- An obligee's alter ego claim on a contract. -/
def contractAlterEgo (fraud : Option FraudShown) : Claim :=
  { claimant := .obligee, about := .contractualObligation, basis := .veil .alterEgo, fraud }

#guard s223_a2 (contractAlterEgo none)
#guard !s223_a2 (contractAlterEgo (some fullFraud))
#guard s223_a2 (contractAlterEgo (some { fullFraud with causedCorporationToBeUsed := false }))
#guard s223_a2 (contractAlterEgo (some { fullFraud with perpetratedActualFraud := false }))
#guard s223_a2 (contractAlterEgo (some { fullFraud with onThisObligee := false }))
#guard s223_a2 (contractAlterEgo (some { fullFraud with benefit := .primarilyIndirectToDefendant }))
#guard s223_a2 (contractAlterEgo (some { fullFraud with benefit := .primarilyToCorporation }))
#guard s223_b (contractAlterEgo (some fullFraud))
#guard !s223_b { contractAlterEgo (some fullFraud) with claimant := .corporation }
#guard !s223_a2 { contractAlterEgo none with about := .otherObligation }
#guard s223_a3 { claimant := .obligee, about := .otherObligation,
                 basis := .formalityFailure .observeRequirementForActs }

/-! ## 4. § 21.224: preemption -/

/-- "an obligation that is limited by Section 21.223". **A choice:** one within
(a)(2). (a)(3) touches "any obligation", but only as to formalities, and that
is not read as preempting every other ground for every obligation
(`CaseLaw.preemptionBeyondContracts`). -/
def limitedBy223 (a : About) : Bool := contractRelated a

/-- § 21.224: the liability for such an obligation "is exclusive and preempts
any other liability imposed for that obligation under common law or otherwise".
This is the part (a) does not already bar: the other grounds. Only liability
"imposed for that obligation" is preempted, so a promise or a statutory
liability that is not `forTheObligation` is left alone. **A choice:** an obligee
who meets (b) is outside the limit, so for him nothing is preempted
(`CaseLaw.preemptionAfterFraud`). § 21.225 and, for a company agreement,
§ 101.114 are applied in `barred`. -/
def s224 (c : Claim) : Bool :=
  limitedBy223 c.about &&
    (match c.basis with
     | .otherCommonLaw => true
     | .promise p => p.forTheObligation
     | .liabilityUnder _ _ forTheObligation => forTheObligation
     | .companyAgreement => true
     | _ => false) &&
    !s223_b c

#guard s224 { claimant := .obligee, about := .relatedMatter, basis := .otherCommonLaw }
#guard !s224 { claimant := .obligee, about := .otherObligation, basis := .otherCommonLaw }
#guard !s224 { claimant := .obligee, about := .relatedMatter, basis := .otherCommonLaw,
               fraud := some fullFraud }
#guard s224 { claimant := .obligee, about := .relatedMatter,
              basis := .liabilityUnder .commonLaw true true }
#guard !s224 { claimant := .obligee, about := .relatedMatter,
               basis := .liabilityUnder .otherStatute true false }

/-! ## 5. § 21.225: exceptions -/

/-- § 21.225(1): the defendant "expressly assumes, guarantees, or agrees to be
personally liable to the obligee for the obligation". -/
def s225_1 : Basis → Bool
  | .promise p => p.express && p.toObligee && p.forTheObligation
  | _ => false

/-- § 21.225(2): "is otherwise liable to the obligee for the obligation under
this code or other applicable statute". -/
def s225_2 : Basis → Bool
  | .liabilityUnder source toObligee forTheObligation =>
      source != .commonLaw && toObligee && forTheObligation
  | _ => false

/-- "Section 21.223 or 21.224 does not limit the obligation ... to the obligee
of the corporation". **A choice:** what is freed is the liability on the promise
or the statute; a guarantee does not reopen alter ego and the other theories
(`CaseLaw.exceptionDoesNotReopenTheories`). -/
def s225 (c : Claim) : Bool :=
  c.claimant == .obligee && (s225_1 c.basis || s225_2 c.basis)

/-- An express guarantee of the debt. -/
def guarantee : Promise :=
  { kind := .guarantees, express := true, toObligee := true, forTheObligation := true }

#guard s225_1 (.promise guarantee)
#guard !s225_1 (.promise { guarantee with express := false })
#guard !s225_1 (.promise { guarantee with toObligee := false })
#guard !s225_1 (.promise { guarantee with forTheObligation := false })
#guard s225_2 (.liabilityUnder .otherStatute true true)
#guard s225_2 (.liabilityUnder .thisCode true true)
#guard !s225_2 (.liabilityUnder .commonLaw true true)
#guard !s225_2 (.liabilityUnder .otherStatute false true)

/-! ## 6. Putting them together -/

/-- § 101.002(a): "Subject to Section 101.114, Sections 21.223, 21.224, 21.225
... apply". **A choice:** liability the company agreement specifically imposes
is therefore neither limited nor preempted by them
(`CaseLaw.agreementLiabilityNotPreempted`). -/
def subjectTo101114 : Basis → Bool
  | .companyAgreement => true
  | _ => false

/-- Whether §§ 21.223–21.225 bar holding this person liable on this claim, on
the current text: the persons as named since September 1, 2009 (for a day, use
`barredOn`). `false` means they do not stand in the way, not that he is liable.
Use `s101_002` for an LLC, and check `reaches` for the entity. -/
def barred (p : Person) (c : Claim) : Bool :=
  p.covered && !s225 c && !subjectTo101114 c.basis &&
    (s223_a1 c || s223_a2 c || s223_a3 c || s224 c)

/-- The same with the persons each section named on day `d`: § 21.223 by
`covered223On`, the preemption of § 21.224 by `covered224On`. `none` before
January 1, 2006. **A choice:** `d` is the day the corporation's obligation
arose, statutes being presumed prospective (Gov't Code § 311.022)
(`CaseLaw.whichDayPicksTheText`). LLC claims from before September 1, 2011 are
not modelled. -/
def barredOn (p : Person) (c : Claim) (d : Day) : Option Bool :=
  (covered223On p d).bind fun named223 => (covered224On p d).map fun named224 =>
    !s225 c && !subjectTo101114 c.basis &&
      ((named223 && (s223_a1 c || s223_a2 c || s223_a3 c)) || (named224 && s224 c))

/-- A company that controls the corporation, sued on a common-law ground and on
alter ego: before "or of the corporation" was added to § 21.223, between the two
amendments, and after the second. -/
example :
    let parent : Person := { affiliateOfCorporation := some .controls }
    let accepted : Claim :=
      { claimant := .obligee, about := .contractualObligation, basis := .otherCommonLaw }
    let alterEgo : Claim :=
      { claimant := .obligee, about := .contractualObligation, basis := .veil .alterEgo }
    barredOn parent accepted (date 2005 12 31) = none ∧
    barredOn parent alterEgo (date 2007 8 31) = some false ∧
    barredOn parent alterEgo (date 2008 6 1) = some true ∧
    barredOn parent accepted (date 2008 6 1) = some false ∧
    barredOn parent accepted (date 2009 9 1) = some true ∧
    barred parent accepted = true := by decide

/-- A member whom the company agreement specifically makes liable for company
debts (§ 101.114). -/
example : barred (s101_002 { member := true })
    { claimant := .obligee, about := .contractualObligation,
      basis := .companyAgreement } = false := by decide

/-- A statutory liability or a promise that is not for the corporation's
obligation is not preempted; an implied promise that is for it is. -/
example : barred { holdsShares := true }
      { claimant := .obligee, about := .relatedMatter,
        basis := .liabilityUnder .otherStatute true false } = false ∧
    barred { holdsShares := true }
      { claimant := .obligee, about := .contractualObligation,
        basis := .promise { guarantee with kind := .assumes, forTheObligation := false } } = false ∧
    barred { holdsShares := true }
      { claimant := .obligee, about := .contractualObligation,
        basis := .promise { guarantee with express := false } } = true := by decide

/-- A shareholder who signed nothing, sued on a corporate debt: alter ego fails
without actual fraud, succeeds past the statute with it, and a guarantee or a
statute makes the limit irrelevant. -/
example : barred { holdsShares := true } (contractAlterEgo none) = true ∧
    barred { holdsShares := true } (contractAlterEgo (some fullFraud)) = false ∧
    barred { holdsShares := true }
      { claimant := .obligee, about := .contractualObligation, basis := .promise guarantee } = false ∧
    barred { holdsShares := true }
      { claimant := .obligee, about := .contractualObligation,
        basis := .liabilityUnder .otherStatute true true } = false ∧
    barred {} (contractAlterEgo none) = false := by decide

/-- An officer-shareholder's own fraud as the company's agent, and the same
words spoken as an owner. -/
example : barred { holdsShares := true }
      { claimant := .obligee, about := .relatedMatter, basis := .ownConduct false } = false ∧
    barred { holdsShares := true }
      { claimant := .obligee, about := .relatedMatter, basis := .ownConduct true } = true := by
  decide

/-- An LLC member is in the same place as a shareholder. -/
example : barred (s101_002 { member := true }) (contractAlterEgo none) = true ∧
    barred (s101_002 { member := true }) (contractAlterEgo (some fullFraud)) = false := by decide

/-! ## 7. What the text guarantees -/

/-- The sections bar nothing against a person they do not name. -/
theorem not_covered_not_barred (p : Person) (c : Claim) (h : p.covered = false) :
    barred p c = false := by
  simp [barred, h]

/-- **A failure of corporate formality is never a ground**, for any obligation,
for either claimant, whatever fraud is shown. -/
theorem formality_always_barred (p : Person) (h : p.covered = true) (who : Claimant)
    (a : About) (f : Formality) (fr : Option FraudShown) :
    barred p { claimant := who, about := a, basis := .formalityFailure f, fraud := fr } = true := by
  simp [barred, h, subjectTo101114, s225, s225_1, s225_2, s223_a3]

/-- **The corporation cannot use § 21.223(b)**: on a contract matter, no theory
of (a)(2) is open to it, fraud or no fraud. -/
theorem corporation_never_pierces (p : Person) (h : p.covered = true) (t : Theory)
    (a : About) (ha : contractRelated a = true) (fr : Option FraudShown) :
    barred p { claimant := .corporation, about := a, basis := .veil t, fraud := fr } = true := by
  simp [barred, h, subjectTo101114, s225, s223_a2, s223_b, ha, onAnA2Theory]

/-- From September 1, 2009 the dated reading and the current one agree. -/
theorem barredOn_current (p : Person) (c : Claim) (d : Day) (h : date 2009 9 1 ≤ d) :
    barredOn p c d = some (barred p c) := by
  have h6 : date 2006 1 1 ≤ d := Nat.le_trans (by decide) h
  have h7 : date 2007 9 1 ≤ d := Nat.le_trans (by decide) h
  have o7 : date 2006 1 1 ≤ date 2007 9 1 := by decide
  have o9 : date 2006 1 1 ≤ date 2009 9 1 := by decide
  have e3 : covered223On p d = some p.covered := by
    simp [covered223On, inForceOn, h6, h7, o7]
  have e4 : covered224On p d = some p.covered := by
    simp [covered224On, inForceOn, h, h6, o9]
  cases hp : p.covered <;> simp [barredOn, barred, e3, e4, hp]

/-- Off the shares, a statutory liability or a promise that is not for the
corporation's obligation is not barred: § 21.224 preempts only liability
"imposed for that obligation". -/
theorem liability_not_for_obligation_not_barred (p : Person) (who : Claimant) (a : About)
    (ha : a ≠ .shares) (fr : Option FraudShown) (source : LawSource) (toObligee : Bool)
    (pr : Promise) (hpr : pr.forTheObligation = false) :
    barred p { claimant := who, about := a,
               basis := .liabilityUnder source toObligee false, fraud := fr } = false ∧
    barred p { claimant := who, about := a, basis := .promise pr, fraud := fr } = false := by
  cases a <;>
    simp [barred, s223_a1, s223_a2, s223_a3, s224, limitedBy223, contractRelated, onAnA2Theory,
      hpr] at ha ⊢

/-- For an obligee on a contract matter, every theory of (a)(2) turns on (b) and
nothing else. -/
theorem obligee_contract_theory_iff (p : Person) (h : p.covered = true) (t : Theory)
    (a : About) (ha : contractRelated a = true) (fr : Option FraudShown) :
    barred p { claimant := .obligee, about := a, basis := .veil t, fraud := fr } =
      !s223_b { claimant := .obligee, about := a, basis := .veil t, fraud := fr } := by
  cases a <;>
    simp [contractRelated, barred, h, subjectTo101114, s225, s225_1, s225_2, s223_a1, s223_a2,
      s223_a3, s224, limitedBy223, onAnA2Theory] at ha ⊢

/-- Outside contracts and what relates to them, these sections leave the veil
theories to the common law. -/
theorem non_contract_theory_not_barred (p : Person) (who : Claimant) (t : Theory)
    (fr : Option FraudShown) :
    barred p { claimant := who, about := .otherObligation, basis := .veil t, fraud := fr } = false := by
  simp [barred, s223_a1, s223_a2, s223_a3, s224, limitedBy223, contractRelated]

/-- § 21.225 helps only the obligee. -/
theorem exceptions_only_for_obligee (c : Claim) (h : c.claimant = .corporation) :
    s225 c = false := by
  simp [s225, h]

/-- A claim for the unpaid consideration for the shares is never barred, for
either claimant. For an obligee this rests on the choice at `s223_a1_owed`. -/
theorem unpaid_consideration_survives (p : Person) (who : Claimant) (fr : Option FraudShown) :
    barred p { claimant := who, about := .shares, basis := .unpaidConsideration, fraud := fr } =
      false := by
  simp [barred, s223_a1, s223_a2, s223_a3, s224, limitedBy223, contractRelated]

/-- Showing actual fraud never makes a claim harder. -/
theorem fraud_never_adds_a_bar (p : Person) (c : Claim) (h : barred p c = false) :
    barred p { c with fraud := some fullFraud } = false := by
  obtain ⟨who, a, b, fr⟩ := c
  cases hp : p.covered
  · simp [barred, hp]
  · cases who <;> cases a <;> cases b <;>
      simp_all [barred, subjectTo101114, s225, s223_a1, s223_a2, s223_a3, s223_b, s224,
        limitedBy223, contractRelated, onAnA2Theory, fullFraud]

def cites : List (Code × String) :=
  [(.BO, "1.002"), (.BO, "1.104"), (.BO, "21.002"), (.BO, "21.157"), (.BO, "21.158"),
   (.BO, "21.159"), (.BO, "21.160"), (.BO, "21.161"), (.BO, "21.162"), (.BO, "21.165"),
   (.BO, "21.223"), (.BO, "21.224"), (.BO, "21.225"), (.BO, "101.002"), (.BO, "101.114"),
   (.GV, "311.022")]

#guard citesExist cites

/-! ## 8. Questions for the courts -/

namespace CaseLaw

/-- Whether a shareholder's own wrong, done as officer or agent, is within
(a)(2). The Supreme Court of Texas took up the question in *Keyes v. Weller*,
No. 22-1085 (June 28, 2024). Only the concurrence is on disk (opinion
10453731), so nothing is quoted and the question stays open here. -/
def ownConductNotAsOwner : OpenQuestion where
  sections := [(.BO, "21.223"), (.BO, "21.224")]
  question := "§ 21.223(a)(2) bars liability 'on the basis that' the shareholder is the alter ego \
    or 'on the basis of actual or constructive fraud'. Does it also shield a shareholder from \
    liability for a fraud or other wrong he committed himself, as an officer or agent, in a matter \
    relating to a corporate contract, absent the showing of (b)?"
  assumed := "No. Conduct outside the shareholder's role is not within (a)(2) (`ownConduct false`); \
    conduct as a shareholder is (`ownConduct true`)."

def ownConductNotAsOwner_ruling : Ruling ownConductNotAsOwner where
  citation := "Keyes v. Weller, No. 22-1085 (Tex. June 28, 2024)"
  opinion := 10453730
  court := .highest
  words := "We hold that Section 21.223 does not limit an individual’s liability under the common law \
    for tortious acts allegedly committed while acting as a corporate officer or agent, even \
    when the individual is also a shareholder or member"
  holding := "Section 21.223 does not limit liability for torts a person committed as a corporate \
    officer or agent, although he is also a shareholder or member, and no showing under (b) is \
    needed. The Court left open how (a)(2) applies to direct liability for conduct as a \
    shareholder (footnote 15)."
  changed := false
  currency := "BO 21.223 was last amended in 2007 and 21.224 in 2009. The 2024 opinion reads the current \
    text."

def preemptionBeyondContracts : OpenQuestion where
  sections := [(.BO, "21.223"), (.BO, "21.224")]
  question := "§ 21.224 preempts other liability for 'an obligation that is limited by Section \
    21.223', and § 21.223(a)(3) limits 'any obligation' as to corporate formalities. Is a tort \
    obligation unrelated to a contract therefore one whose other grounds are preempted?"
  assumed := "No. Only an obligation within (a)(2) is 'limited' for § 21.224 (`limitedBy223`)."

theorem preemptionBeyondContracts_settled : Settled preemptionBeyondContracts := sorry

def llcActualFraudDespite101114 : OpenQuestion where
  sections := [(.BO, "101.002"), (.BO, "101.114"), (.BO, "21.223")]
  question := "§ 101.002(a) applies § 21.223 to LLCs 'Subject to Section 101.114', under which a \
    member is not liable for the company's obligations except as the company agreement provides. \
    Can a member be held liable on an actual-fraud showing under § 21.223(b) when the agreement \
    provides nothing?"
  assumed := "Yes. § 101.114 is the default that membership alone makes no one liable, and \
    § 21.223(b) applies to members through § 101.002."

theorem llcActualFraudDespite101114_settled : Settled llcActualFraudDespite101114 := sorry

def unnamedTheoriesNeedFraud : OpenQuestion where
  sections := [(.BO, "21.223")]
  question := "§ 21.223(a)(2) names alter ego, fraud, sham 'or other similar theory'. For a \
    corporation's contract debt, is actual fraud also required on a theory it does not name, such \
    as inadequate capitalization or misuse of the corporate form?"
  assumed := "Yes. They are similar theories (`Theory.inadequateCapitalization`, \
    `Theory.misuseOfCorporateForm`)."

def unnamedTheoriesNeedFraud_ruling : Ruling unnamedTheoriesNeedFraud where
  citation := "Endsley Elec., Inc. v. Altech, Inc., 378 S.W.3d 15, 27 (Tex. App.—Texarkana 2012, \
    no pet.)"
  opinion := 5110884
  court := .appeals
  words := "made no effort to demonstrate that the Endsleys perpetrated any actual fraud on it \
    and for that reason alone, individual liability could not attach to this corporate debt."
  holding := "On a corporate contract debt, where the creditor urged alter ego, inadequate \
    capitalization and misuse of the corporate form and made no effort to show actual fraud, the \
    shareholder could not be held liable, for that reason alone."
  changed := false
  currency := "§ 21.223 was last amended in 2007; the opinion applies § 21.223(b) as in the 2012 \
    supplement. At the quoted passage the opinion's citation prints as § 21.228(b), evidently \
    § 21.223(b)."

def exceptionDoesNotReopenTheories : OpenQuestion where
  sections := [(.BO, "21.225")]
  question := "§ 21.225 says §§ 21.223 and 21.224 do not limit 'the obligation' of a person who \
    guarantees or is liable by statute. Does a guarantee also free the obligee to hold him on \
    alter ego or another theory without actual fraud?"
  assumed := "No. The exception frees the liability on the promise or the statute (`s225`)."

theorem exceptionDoesNotReopenTheories_settled : Settled exceptionDoesNotReopenTheories := sorry

def preemptionAgainstCorporation : OpenQuestion where
  sections := [(.BO, "21.224"), (.BO, "21.225")]
  question := "§ 21.225 saves express promises and statutory liability only 'to the obligee'. Is \
    the corporation's own claim against a shareholder on a promise or statute, concerning a \
    corporate contract obligation, preempted by § 21.224?"
  assumed := "Yes, absent any carve-out for the corporation, where the liability is for that \
    obligation (`s224`)."

theorem preemptionAgainstCorporation_settled : Settled preemptionAgainstCorporation := sorry

def preemptionAfterFraud : OpenQuestion where
  sections := [(.BO, "21.223"), (.BO, "21.224")]
  question := "When the obligee makes the actual-fraud showing of § 21.223(b), may he also hold the \
    shareholder on another common-law ground, such as accepting the benefits of the contract, or \
    is the liability under the fraud exception still 'exclusive' under § 21.224?"
  assumed := "He may. Once (b) is met nothing is preempted for him (`s224`)."

theorem preemptionAfterFraud_settled : Settled preemptionAfterFraud := sorry

def corporateAffiliateBefore2007 : OpenQuestion where
  sections := [(.BO, "21.223"), (.BO, "21.224")]
  question := "§ 21.223(a) before September 1, 2007, and § 21.224 before September 1, 2009, read \
    'any affiliate of such a holder, owner, or subscriber of the corporation'. Did they reach an \
    affiliate of the corporation that was not an affiliate of a holder?"
  assumed := "No. The words are read as written (`Person.coveredAsEnacted`)."

theorem corporateAffiliateBefore2007_settled : Settled corporateAffiliateBefore2007 := sorry

def whichDayPicksTheText : OpenQuestion where
  sections := [(.BO, "21.223"), (.BO, "21.224"), (.GV, "311.022")]
  question := "The 2007 and 2009 amendments adding 'or' have no transition clause for these \
    sections. For a claim against an affiliate of the corporation, which day decides the text: \
    the day the obligation arose, the day of the conduct complained of, or the day of suit or \
    judgment?"
  assumed := "The day the corporation's obligation arose (`barredOn`)."

theorem whichDayPicksTheText_settled : Settled whichDayPicksTheText := sorry

def unacceptedSubscriberPreempted : OpenQuestion where
  sections := [(.BO, "21.223"), (.BO, "21.224")]
  question := "§ 21.224 names a 'subscriber of shares' without § 21.223's 'whose subscription \
    has been accepted'. Is other liability for a corporate contract obligation preempted for a \
    subscriber whose subscription has not been accepted?"
  assumed := "No. The obligation is not 'limited by Section 21.223' as to him (`Person.covered`)."

theorem unacceptedSubscriberPreempted_settled : Settled unacceptedSubscriberPreempted := sorry

def expresslyGovernsEachVerb : OpenQuestion where
  sections := [(.BO, "21.225")]
  question := "§ 21.225(1) reads 'expressly assumes, guarantees, or agrees to be personally \
    liable'. Must a guarantee or an agreement to be liable also be express, or only an assumption?"
  assumed := "All three must be express (`s225_1`)."

theorem expresslyGovernsEachVerb_settled : Settled expresslyGovernsEachVerb := sorry

def obligeeWordsGovernEachVerb : OpenQuestion where
  sections := [(.BO, "21.225")]
  question := "In § 21.225(1), do the words 'to the obligee for the obligation' qualify 'assumes' \
    and 'guarantees' as well as 'agrees to be personally liable'? Would an assumption made with \
    the corporation, not with the obligee, be within it?"
  assumed := "They qualify all three verbs, so it would not (`s225_1`)."

theorem obligeeWordsGovernEachVerb_settled : Settled obligeeWordsGovernEachVerb := sorry

def obligeeSuesForUnpaidConsideration : OpenQuestion where
  sections := [(.BO, "21.223"), (.BO, "21.224")]
  question := "§ 21.223(a)(1) excepts 'the obligation to pay to the corporation' the unpaid \
    consideration. Is an obligee's own suit against the holder for that amount within the \
    exception, or barred, leaving the claim to the corporation?"
  assumed := "Within the exception: these sections do not bar it (`s223_a1`)."

theorem obligeeSuesForUnpaidConsideration_settled :
    Settled obligeeSuesForUnpaidConsideration := sorry

def agreementLiabilityNotPreempted : OpenQuestion where
  sections := [(.BO, "101.002"), (.BO, "101.114"), (.BO, "21.224")]
  question := "A company agreement specifically makes members liable for company debts, without \
    a promise to the obligee. § 101.002(a) applies § 21.224 'Subject to Section 101.114'. Is the \
    liability under the agreement nonetheless preempted?"
  assumed := "No. §§ 21.223 and 21.224 yield to the agreement's provision (`subjectTo101114`)."

def agreementLiabilityNotPreempted_statute : StatuteAnswer agreementLiabilityNotPreempted where
  citation := "Tex. Bus. Orgs. Code §§ 101.002(a), 101.114"
  code := .BO
  sect := "101.002"
  words := "Subject to Section 101.114, Sections 21.223, 21.224, 21.225, and 21.226 apply to a limited \
    liability company"
  holding := "Not preempted. § 21.224 applies to an LLC only 'Subject to Section 101.114', and § 101.114 \
    lets the company agreement specifically make members or managers liable. The preemption \
    yields to that provision. Who may enforce it is a separate question."
  changed := false

end CaseLaw

end TxLaw.Rules.BO.ShareholderLiabilityAndVeilPiercing
