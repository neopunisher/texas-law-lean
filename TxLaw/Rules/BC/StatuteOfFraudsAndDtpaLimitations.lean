import TxLaw.Rules.Core
import TxLaw.Rules.CP.CivilLimitations

/-!
# Business and Commerce Code §§ 2.201 and 17.565

The statute of frauds for sales of goods, and the limitation period for actions
under the Deceptive Trade Practices Act. From the official text, current
through 2025.

**Modelled.**

* § 2.201(a), (b), (c)(1)–(3), as the quantity of goods the section does not
  bar, with "merchant" and "between merchants" from § 2.104(a), (c), and
  § 2.209(c) on a modified contract.
* § 17.565: both two-year periods, the 180-day extension, and the last day as
  Civ. Prac. & Rem. Code § 16.072 moves it off a weekend or holiday (the
  function is the one in `TxLaw.Rules.CP.CivilLimitations`).
* An action for contribution or indemnity under § 17.555, on the reading that
  § 17.565 governs it (a choice: `CaseLaw.indemnityActionPeriod`).

Every subsection and clause of § 2.201 and both sentences of § 17.565 are in.
The source notes show no amendment of either (§ 2.201 took effect 1 September
1967; § 17.565 was added 27 August 1979 as § 17.56A and renumbered in 1987), so
there are no dated versions.

**Not modelled.**

* What is a contract for the sale of "goods" (§§ 2.105, 2.107) and how a mixed
  contract for goods and services is classed (a finding).
* Whether goods were accepted under § 2.606 (the counts are facts), whether a
  time was "reasonable" (§ 1.205), and whether a person had "reason to know"
  (§ 1.202) or "signed" (§ 1.201(b)(37)), beyond the fields that record them.
* Judge-made answers to the statute of frauds (estoppel and the like), pleading
  and waiving it, § 2.209(b), (d), (e), and § 2.202.
* Whether the contract is otherwise valid, beyond one finding.
* For § 17.565: suits on a cause that arose before 27 August 1979; the
  counterclaim rule of Civ. Prac. & Rem. Code § 16.069 and the disabilities of
  § 16.001; agreements to shorten the period (§ 17.42; § 16.070); the excuse
  from pre-suit notice when limitations is about to run (§ 17.505(b), in
  `BC.DtpaDamagesAndNotice`); the two-year limit on the damages the State may
  recover for consumers (§ 17.47(d), in `BC.DtpaStateEnforcementPenalties`);
  and other statutes with their own period that borrow the DTPA's remedies.
* For § 17.565 too: class-action tolling, including an Attorney General's
  § 17.47 suit tolling the participating consumers' claims (*Bara v. Major
  Funding Corp. Liquidating Trust*, 876 S.W.2d 469, 471-73 (Tex. App.—Austin
  1994, writ denied)), and bankruptcy-stay or injunction tolling. `periodEnd`,
  `lastDay` and `timely` add no time for these.

§ 26.01, the general statute of frauds, is in `BC.StatuteOfFrauds`; § 2.725,
the four-year limit on a sale of goods, is in `BC.SalesDepositAndLimitations`.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.StatuteOfFraudsAndDtpaLimitations

/-! ## § 2.104: merchants -/

/-- What § 2.104(a) asks about one party. -/
structure Trader where
  /-- "deals in goods of the kind" -/
  dealsInGoodsOfKind : Bool := false
  /-- "by his occupation holds himself out as having knowledge or skill peculiar
  to the practices or goods involved in the transaction" -/
  holdsOutByOccupation : Bool := false
  /-- Employs "an agent or broker or other intermediary who by his occupation
  holds himself out as having such knowledge or skill". -/
  intermediaryHoldsOut : Bool := false
  deriving DecidableEq, Repr

/-- § 2.104(a): "Merchant" — any one of the three routes. -/
def merchant (t : Trader) : Bool :=
  t.dealsInGoodsOfKind || t.holdsOutByOccupation || t.intermediaryHoldsOut

/-- § 2.104(c): "Between merchants" — "both parties are chargeable with the
knowledge or skill of merchants". -/
def betweenMerchants (x y : Trader) : Bool := merchant x && merchant y

#guard merchant { dealsInGoodsOfKind := true } && merchant { intermediaryHoldsOut := true }
#guard !merchant {}
#guard betweenMerchants { dealsInGoodsOfKind := true } { holdsOutByOccupation := true }
#guard !betweenMerchants { dealsInGoodsOfKind := true } {}

/-! ## § 2.201: the statute of frauds for goods -/

/-- Who signed a writing. § 2.201(a) -/
inductive Signer where
  /-- "the party against whom enforcement is sought" -/
  | partyCharged
  /-- "his authorized agent or broker" -/
  | authorizedAgentOrBroker
  /-- Anyone else, the other party included. -/
  | someoneElse
  | unsigned
  deriving DecidableEq, Repr

/-- A writing offered against a party. § 2.201(a) -/
structure Writing where
  /-- "sufficient to indicate that a contract for sale has been made between the
  parties" (a finding). -/
  indicatesContract : Bool
  signer : Signer
  /-- "the quantity of goods shown in such writing"; `none` if it shows none. -/
  quantityShown : Option Nat
  /-- It "omits or incorrectly states a term agreed upon". -/
  omitsOrMisstatesTerm : Bool := false
  deriving DecidableEq, Repr

/-- A written notice, or other notice, of objection to a confirmation. § 2.201(b) -/
structure Objection where
  /-- Day it was given (§ 1.202(d): sent in the ordinary course, "whether or not
  the other person actually comes to know of it"). -/
  given : Day
  written : Bool := true
  deriving DecidableEq, Repr

/-- A writing in confirmation of the contract, sent to the party charged. § 2.201(b) -/
structure Confirmation where
  /-- "sufficient against the sender": it indicates a contract was made ... -/
  indicatesContract : Bool := true
  /-- ... and the sender, or the sender's authorized agent or broker, signed it. -/
  signedForSender : Bool := true
  /-- Day it was received; `none` if never received. -/
  received : Option Day
  /-- Received "within a reasonable time" (a finding, § 1.205). -/
  withinReasonableTime : Bool := true
  /-- "the party receiving it has reason to know its contents" -/
  reasonToKnowContents : Bool := true
  quantityShown : Option Nat
  objection : Option Objection := none
  deriving DecidableEq, Repr

/-- Where a party said that a contract was made. § 2.201(c)(2) -/
inductive AdmittedIn where
  | pleading | testimony | otherwiseInCourt
  /-- Anywhere outside court. -/
  | outOfCourt
  deriving DecidableEq, Repr

/-- The party charged "admits ... that a contract for sale was made". § 2.201(c)(2) -/
structure Admission where
  place : AdmittedIn
  /-- "the quantity of goods admitted" -/
  quantity : Nat
  deriving DecidableEq, Repr

/-- The facts § 2.201(c)(1) asks about goods made to order. -/
structure SpecialOrder where
  /-- "the goods are to be specially manufactured for the buyer" -/
  speciallyManufactured : Bool
  /-- They "are not suitable for sale to others in the ordinary course of the
  seller's business". -/
  unsuitableForOthers : Bool
  /-- Day of "a substantial beginning of their manufacture", if any. -/
  substantialBeginning : Option Day := none
  /-- Day of "commitments for their procurement", if any. -/
  procurementCommitment : Option Day := none
  /-- The beginning or commitments were made "under circumstances which
  reasonably indicate that the goods are for the buyer". -/
  circumstancesIndicateBuyer : Bool := true
  /-- Day "notice of repudiation is received" by the seller, if ever. -/
  repudiationReceived : Option Day := none
  deriving DecidableEq, Repr

/-- A contract for sale, as enforcement is sought against one party. -/
structure Sale where
  /-- "a contract for the sale of goods" -/
  saleOfGoods : Bool := true
  /-- "for the price of", in cents. -/
  price : Cents
  /-- Units of goods the parties in fact agreed on. -/
  agreedQuantity : Nat
  /-- The buyer and seller, for § 2.104(c). -/
  buyer : Trader := {}
  seller : Trader := {}
  /-- A writing under (a), if any. -/
  writing : Option Writing := none
  /-- A confirmation under (b) received by the party charged, if any. -/
  confirmation : Option Confirmation := none
  /-- (c), opening words: "valid in other respects". -/
  validOtherwise : Bool := true
  specialOrder : Option SpecialOrder := none
  admission : Option Admission := none
  /-- (c)(3): units "for which payment has been made and accepted". -/
  unitsPaidAndAccepted : Nat := 0
  /-- (c)(3): further units, not counted above, "which have been received and
  accepted (Section 2.606)". -/
  otherUnitsReceivedAndAccepted : Nat := 0
  deriving DecidableEq, Repr

/-- § 2.201(a), opening words: "a contract for the sale of goods for the price
of $500 or more". Below that, or for anything but goods, the section asks
nothing. -/
def aApplies (s : Sale) : Bool := s.saleOfGoods && 500_00 ≤ s.price

#guard aApplies { price := 500_00, agreedQuantity := 1 }
#guard !aApplies { price := 499_99, agreedQuantity := 1 }
#guard !aApplies { saleOfGoods := false, price := 10_000_00, agreedQuantity := 1 }

/-- § 2.201(a): "signed by the party against whom enforcement is sought or by
his authorized agent or broker". -/
def aSigned : Signer → Bool
  | .partyCharged | .authorizedAgentOrBroker => true
  | .someoneElse | .unsigned => false

#guard aSigned .partyCharged && aSigned .authorizedAgentOrBroker
#guard !aSigned .someoneElse && !aSigned .unsigned

/-- § 2.201(a): "some writing sufficient to indicate that a contract for sale
has been made between the parties and signed". "A writing is not insufficient
because it omits or incorrectly states a term agreed upon", so
`omitsOrMisstatesTerm` is not read. -/
def aSufficient (w : Writing) : Bool := w.indicatesContract && aSigned w.signer

#guard aSufficient { indicatesContract := true, signer := .partyCharged, quantityShown := none,
                     omitsOrMisstatesTerm := true }
#guard !aSufficient { indicatesContract := true, signer := .someoneElse, quantityShown := some 5 }

/-- § 2.201(a): units the writing makes enforceable. "the contract is not
enforceable under this paragraph beyond the quantity of goods shown in such
writing", and never beyond what was agreed.

A choice: a sufficient writing that shows no quantity makes nothing enforceable,
there being no quantity "shown". -/
def aQuantity (s : Sale) : Nat :=
  match s.writing with
  | some w => if aSufficient w then min (w.quantityShown.getD 0) s.agreedQuantity else 0
  | none => 0

/-- Ten units agreed, a signed note showing six. -/
def sixOfTen : Sale :=
  { price := 5_000_00, agreedQuantity := 10,
    writing := some { indicatesContract := true, signer := .partyCharged, quantityShown := some 6 } }

#guard aQuantity sixOfTen = 6
-- A note that overstates the quantity reaches only what was agreed.
#guard aQuantity { sixOfTen with
  writing := some { indicatesContract := true, signer := .partyCharged, quantityShown := some 15 } } = 10
#guard aQuantity { sixOfTen with
  writing := some { indicatesContract := true, signer := .partyCharged, quantityShown := none } } = 0

/-- § 2.201(b): the last day for "written notice of objection", "within ten days
after it is received". The day of receipt is not counted and the tenth day is
(Gov't Code § 311.014(a)).

A choice: a tenth day that is a Saturday, Sunday or legal holiday extends the
time to the next day that is none of those (§ 311.014(b)). -/
def bObjectionLastDay (received : Day) (holiday : Holidays := noHolidays) : Day :=
  (received.plus 10).rollPast fun d => isWeekend d || holiday d

-- Received Monday 2 March 2026: Thursday the 12th is the tenth day.
#guard bObjectionLastDay (date 2026 3 2) = date 2026 3 12
-- Received Wednesday 4 March: the tenth day is a Saturday, so Monday the 16th.
#guard bObjectionLastDay (date 2026 3 4) = date 2026 3 16

/-- § 2.201(b): a written objection given in time. Oral notice does not count. -/
def bObjected (c : Confirmation) (holiday : Holidays := noHolidays) : Bool :=
  match c.received, c.objection with
  | some r, some o => o.written && o.given ≤ bObjectionLastDay r holiday
  | _, _ => false

/-- § 2.201(b): "Between merchants if within a reasonable time a writing in
confirmation of the contract and sufficient against the sender is received and
the party receiving it has reason to know its contents, it satisfies the
requirements of Subsection (a) against such party unless written notice of
objection to its contents is given within ten days after it is received." -/
def bSatisfies (s : Sale) (holiday : Holidays := noHolidays) : Bool :=
  match s.confirmation with
  | some c =>
    betweenMerchants s.buyer s.seller && c.received.isSome && c.withinReasonableTime &&
      c.indicatesContract && c.signedForSender && c.reasonToKnowContents && !bObjected c holiday
  | none => false

/-- § 2.201(b) with (a): units a confirmation makes enforceable. It "satisfies
the requirements of Subsection (a)", so (a)'s quantity limit goes with it. -/
def bQuantity (s : Sale) (holiday : Holidays := noHolidays) : Nat :=
  if bSatisfies s holiday then
    min ((s.confirmation.bind (·.quantityShown)).getD 0) s.agreedQuantity
  else 0

/-- Two merchants; a signed confirmation of 10 units received 2 March 2026. -/
def confirmed : Sale :=
  { price := 5_000_00, agreedQuantity := 10,
    buyer := { dealsInGoodsOfKind := true }, seller := { dealsInGoodsOfKind := true },
    confirmation := some { received := some (date 2026 3 2), quantityShown := some 10 } }

/-- The same, with an objection. -/
def objectedOn (d : Day) (written : Bool := true) : Sale :=
  { confirmed with
    confirmation := some { received := some (date 2026 3 2), quantityShown := some 10,
                           objection := some { given := d, written := written } } }

#guard bQuantity confirmed = 10
#guard bQuantity (objectedOn (date 2026 3 12)) = 0
#guard bQuantity (objectedOn (date 2026 3 13)) = 10
#guard bQuantity (objectedOn (date 2026 3 5) (written := false)) = 10
-- Not between merchants: the buyer is a householder.
#guard bQuantity { confirmed with buyer := {} } = 0

/-- § 2.201(c)(1): goods specially manufactured for the buyer, unsuitable for
others, where "the seller, before notice of repudiation is received and under
circumstances which reasonably indicate that the goods are for the buyer, has
made either a substantial beginning of their manufacture or commitments for
their procurement".

**A choice:** days being the unit here, "before" means on an earlier day: a
beginning or commitment on the day repudiation is received does not count,
whatever the hour (`CaseLaw.sameDayAsRepudiation`). -/
def c1 (o : SpecialOrder) : Bool :=
  let before : Option Day → Bool
    | some d => match o.repudiationReceived with
      | some r => decide (d < r)
      | none => true
    | none => false
  o.speciallyManufactured && o.unsuitableForOthers && o.circumstancesIndicateBuyer &&
    (before o.substantialBeginning || before o.procurementCommitment)

/-- Custom goods, work begun 1 April 2026. -/
def custom : SpecialOrder :=
  { speciallyManufactured := true, unsuitableForOthers := true,
    substantialBeginning := some (date 2026 4 1) }

#guard c1 custom
#guard c1 { custom with repudiationReceived := some (date 2026 4 2) }
#guard !c1 { custom with repudiationReceived := some (date 2026 4 1) }
#guard c1 { custom with substantialBeginning := none, procurementCommitment := some (date 2026 4 1) }
#guard !c1 { custom with unsuitableForOthers := false }

/-- § 2.201(c)(1): units enforceable. The clause sets no quantity limit of its
own, unlike (a) and (c)(2), so it reaches the whole agreed quantity.

A choice: either party may rely on it; the text says the contract "is
enforceable" and names no side. -/
def c1Quantity (s : Sale) : Nat :=
  match s.specialOrder with
  | some o => if c1 o then s.agreedQuantity else 0
  | none => 0

#guard c1Quantity { price := 900_00, agreedQuantity := 40, specialOrder := some custom } = 40
#guard c1Quantity { price := 900_00, agreedQuantity := 40 } = 0

/-- § 2.201(c)(2): admitted "in his pleading, testimony or otherwise in court". -/
def c2InCourt : AdmittedIn → Bool
  | .pleading | .testimony | .otherwiseInCourt => true
  | .outOfCourt => false

#guard c2InCourt .pleading && c2InCourt .testimony && c2InCourt .otherwiseInCourt
#guard !c2InCourt .outOfCourt

/-- § 2.201(c)(2): "not enforceable under this provision beyond the quantity of
goods admitted". -/
def c2Quantity (s : Sale) : Nat :=
  match s.admission with
  | some a => if c2InCourt a.place then min a.quantity s.agreedQuantity else 0
  | none => 0

#guard c2Quantity { price := 900_00, agreedQuantity := 10, admission := some ⟨.testimony, 4⟩ } = 4
#guard c2Quantity { price := 900_00, agreedQuantity := 10, admission := some ⟨.outOfCourt, 4⟩ } = 0

/-- § 2.201(c)(3): "with respect to goods for which payment has been made and
accepted or which have been received and accepted". Only those goods.

A choice: a unit counts only if it was paid for and the payment accepted, or
it was received and accepted; part payment toward one unit that cannot be
divided is not counted as a unit. -/
def c3Quantity (s : Sale) : Nat :=
  min (s.unitsPaidAndAccepted + s.otherUnitsReceivedAndAccepted) s.agreedQuantity

#guard c3Quantity { price := 900_00, agreedQuantity := 10, unitsPaidAndAccepted := 3,
                    otherUnitsReceivedAndAccepted := 2 } = 5
#guard c3Quantity { price := 900_00, agreedQuantity := 10 } = 0

/-- § 2.201(c): "A contract which does not satisfy the requirements of
Subsection (a) but which is valid in other respects is enforceable" under (1),
"or" (2), "or" (3).

A choice: where more than one reaches some units, the largest figure is taken;
the figures are not added, since the units may be the same ones. -/
def cQuantity (s : Sale) : Nat :=
  if s.validOtherwise then max (c1Quantity s) (max (c2Quantity s) (c3Quantity s)) else 0

/-- § 2.201(a), "Except as otherwise provided in this section": the units of
goods whose sale this section does not bar enforcing, "by way of action or
defense", against the party charged. It says nothing about whether the
contract is good for other reasons. -/
def enforceableQuantity (s : Sale) (holiday : Holidays := noHolidays) : Nat :=
  if aApplies s then max (aQuantity s) (max (bQuantity s holiday) (cQuantity s))
  else s.agreedQuantity

#guard enforceableQuantity sixOfTen = 6
#guard enforceableQuantity confirmed = 10
-- Six in writing, eight received and accepted: eight, not fourteen.
#guard enforceableQuantity { sixOfTen with otherUnitsReceivedAndAccepted := 8 } = 8
#guard enforceableQuantity { price := 500_00, agreedQuantity := 10 } = 0
#guard enforceableQuantity { price := 499_99, agreedQuantity := 10 } = 10
#guard cQuantity { sixOfTen with validOtherwise := false, unitsPaidAndAccepted := 8 } = 0

/-- § 2.209(c): "The requirements of the statute of frauds section of this
chapter (Section 2.201) must be satisfied if the contract as modified is within
its provisions." The test is the contract as modified, not as first made. -/
def modificationWithin2201 (asModified : Sale) : Bool := aApplies asModified

#guard modificationWithin2201 { price := 600_00, agreedQuantity := 6 }
#guard !modificationWithin2201 { price := 400_00, agreedQuantity := 4 }

/-! ### What § 2.201 guarantees -/

/-- The section never makes more enforceable than was agreed. -/
theorem enforceable_le_agreed (s : Sale) (holiday : Holidays) :
    enforceableQuantity s holiday ≤ s.agreedQuantity := by
  have ha : aQuantity s ≤ s.agreedQuantity := by
    unfold aQuantity; repeat' split
    all_goals omega
  have hb : bQuantity s holiday ≤ s.agreedQuantity := by
    unfold bQuantity; split <;> omega
  have h1 : c1Quantity s ≤ s.agreedQuantity := by
    unfold c1Quantity; repeat' split
    all_goals omega
  have h2 : c2Quantity s ≤ s.agreedQuantity := by
    unfold c2Quantity; repeat' split
    all_goals omega
  have h3 : c3Quantity s ≤ s.agreedQuantity := Nat.min_le_right _ _
  unfold enforceableQuantity cQuantity; repeat' split
  all_goals omega

/-- Under $500 the whole agreed quantity is untouched, writing or none. -/
theorem under_500_not_barred (s : Sale) (holiday : Holidays) (h : s.price < 500_00) :
    enforceableQuantity s holiday = s.agreedQuantity := by
  have : aApplies s = false := by
    simp only [aApplies, Bool.and_eq_false_imp, decide_eq_false_iff_not]
    exact fun _ => Nat.not_le_of_lt h
  simp [enforceableQuantity, this]

/-- With no writing, no confirmation and no exception, a $500 sale of goods
cannot be enforced at all. -/
theorem barred_without_writing_or_exception (s : Sale) (holiday : Holidays)
    (h : aApplies s = true) (hw : s.writing = none) (hc : s.confirmation = none)
    (ho : s.specialOrder = none) (ha : s.admission = none) (hp : s.unitsPaidAndAccepted = 0)
    (hr : s.otherUnitsReceivedAndAccepted = 0) : enforceableQuantity s holiday = 0 := by
  simp [enforceableQuantity, h, aQuantity, bQuantity, bSatisfies, cQuantity, c1Quantity,
    c2Quantity, c3Quantity, hw, hc, ho, ha, hp, hr]

/-- "A writing is not insufficient because it omits or incorrectly states a term
agreed upon". -/
theorem omitted_term_immaterial (w : Writing) (x : Bool) :
    aSufficient { w with omitsOrMisstatesTerm := x } = aSufficient w := rfl

/-- (b) helps no one outside a dealing between merchants. -/
theorem confirmation_needs_merchants (s : Sale) (holiday : Holidays)
    (h : betweenMerchants s.buyer s.seller = false) : bQuantity s holiday = 0 := by
  unfold bQuantity bSatisfies; cases s.confirmation <;> simp [h]

/-! ## § 17.565: limitations under the DTPA -/

/-- How the claim is brought. -/
inductive Brought where
  /-- An action "brought under this subchapter" by a consumer, whatever the
  right it enforces (a breach of warranty included). -/
  | consumerUnderSubchapter
  /-- The consumer protection division's action in the name of the State, § 17.47. -/
  | stateUnder17_47
  /-- § 17.555: "A person against whom an action has been brought under this
  subchapter may seek contribution or indemnity". -/
  | contributionOrIndemnity17_555
  /-- A claim not brought under the DTPA, such as a common-law one. -/
  | notUnderSubchapter
  deriving DecidableEq, Repr

/-- What the plaintiff proves to have the extension. -/
structure Inducement where
  /-- The defendant's "knowingly engaging in" the conduct. -/
  knowingly : Bool
  /-- Conduct "solely calculated to induce the plaintiff to refrain from or
  postpone the commencement of the action". -/
  solelyCalculatedToInduce : Bool
  /-- The "failure timely to commence the action was caused by" it. -/
  causedFailure : Bool
  deriving DecidableEq, Repr

/-- The dates and proof § 17.565 turns on. -/
structure Action where
  brought : Brought := .consumerUnderSubchapter
  /-- "the date on which the false, misleading, or deceptive act or practice occurred" -/
  occurred : Day
  /-- The day the consumer in fact discovered it: knew of the wrongfully caused
  injury, not of each wrongful act (`CaseLaw.whatMustBeDiscovered_ruling`). -/
  discovered : Day
  /-- The day "in the exercise of reasonable diligence" the consumer "should have
  discovered" it (a finding). -/
  shouldHaveDiscovered : Day
  inducement : Option Inducement := none
  deriving DecidableEq, Repr

/-- § 17.565: the day "the consumer discovered or in the exercise of reasonable
diligence should have discovered the occurrence".

A choice: the earlier of the two days. Taking the later would leave "should have
discovered" with nothing to do. -/
def discoveryDay (a : Action) : Day := a.discovered.earlier a.shouldHaveDiscovered

/-- A deceit on 15 March 2024, that diligence would have found on 10 January 2025,
noticed in June 2025. -/
def hidden : Action :=
  { occurred := date 2024 3 15, discovered := date 2025 6 1,
    shouldHaveDiscovered := date 2025 1 10 }

#guard discoveryDay hidden = date 2025 1 10
#guard discoveryDay { hidden with discovered := date 2024 9 1 } = date 2024 9 1

/-- § 17.565, first sentence: "within two years after the date on which the ...
act or practice occurred or within two years after the consumer discovered or
... should have discovered" it. Within either is enough, so the last day is the
later of the two anniversaries: the same day of the month two years on, or the
month's last day if there is none (Gov't Code § 311.014(c)). -/
def twoYearDay (a : Action) : Day :=
  (plusYears a.occurred 2).later (plusYears (discoveryDay a) 2)

#guard twoYearDay hidden = date 2027 1 10
#guard twoYearDay { hidden with discovered := hidden.occurred,
                                shouldHaveDiscovered := hidden.occurred } = date 2026 3 15

/-- § 17.565, second sentence: the plaintiff proves that failure to sue in time
"was caused by the defendant's knowingly engaging in conduct solely calculated
to induce the plaintiff to refrain from or postpone" suit. All of it. -/
def extensionProved (a : Action) : Bool :=
  match a.inducement with
  | some i => i.knowingly && i.solelyCalculatedToInduce && i.causedFailure
  | none => false

#guard extensionProved { hidden with inducement := some ⟨true, true, true⟩ }
#guard !extensionProved { hidden with inducement := some ⟨true, false, true⟩ }
#guard !extensionProved { hidden with inducement := some ⟨false, true, true⟩ }
#guard !extensionProved { hidden with inducement := some ⟨true, true, false⟩ }
#guard !extensionProved hidden

/-- § 17.565: the period's last day before any weekend or holiday: "may be
extended for a period of 180 days".

A choice: the proof entitles the plaintiff to the extension, and the 180 days
run from the two-year day itself. -/
def periodEnd (a : Action) : Day :=
  if extensionProved a then (twoYearDay a).plus 180 else twoYearDay a

#guard periodEnd hidden = date 2027 1 10
#guard periodEnd { hidden with inducement := some ⟨true, true, true⟩ } = date 2027 7 9

/-- The last day to commence the action: `periodEnd`, moved by Civ. Prac. & Rem.
Code § 16.072 off a Saturday, Sunday or holiday (`closed`: days the county
offices are not open). -/
def lastDay (a : Action) (holiday : Holidays := noHolidays)
    (closed : Holidays := holiday) : Day :=
  TxLaw.Rules.CP.CivilLimitations.s072 holiday closed (periodEnd a)

-- 10 January 2027 is a Sunday.
#guard lastDay hidden = date 2027 1 11

/-- Is an action commenced on `filed` in time under § 17.565? `none` for a claim
not brought under the subchapter, which this section does not govern. The State
is not bound (`CaseLaw.stateActionBound_ruling`).

**A choice:** an action for contribution or indemnity under § 17.555 is among
"All actions brought under this subchapter", so it has the same period, counted
from the act and the consumer's discovery of it, not from the day the defendant
was sued or paid (`CaseLaw.indemnityActionPeriod`). The counterclaim rule of
Civ. Prac. & Rem. Code § 16.069 is not applied. -/
def timely (a : Action) (filed : Day) (holiday : Holidays := noHolidays)
    (closed : Holidays := holiday) : Option Bool :=
  match a.brought with
  | .consumerUnderSubchapter => some (decide (filed ≤ lastDay a holiday closed))
  | .stateUnder17_47 => some true
  | .contributionOrIndemnity17_555 => some (decide (filed ≤ lastDay a holiday closed))
  | .notUnderSubchapter => none

#guard timely hidden (date 2027 1 11) = some true
#guard timely hidden (date 2027 1 12) = some false
#guard timely { hidden with inducement := some ⟨true, true, true⟩ } (date 2027 7 9) = some true
#guard timely { hidden with inducement := some ⟨true, true, true⟩ } (date 2027 7 10) = some false
#guard timely { hidden with brought := .stateUnder17_47 } (date 2040 1 1) = some true
#guard timely { hidden with brought := .notUnderSubchapter } (date 2027 1 1) = none
#guard timely { hidden with brought := .contributionOrIndemnity17_555 } (date 2027 1 11) = some true
#guard timely { hidden with brought := .contributionOrIndemnity17_555 } (date 2027 3 15) = some false

/-! ### What § 17.565 guarantees -/

/-- The discovery alternative and the extension only add time: no action has
less than two years from the act itself. -/
theorem at_least_two_years_from_act (a : Action) : plusYears a.occurred 2 ≤ periodEnd a := by
  have h : plusYears a.occurred 2 ≤ twoYearDay a := Day.le_later _ _
  unfold periodEnd
  split
  · exact Nat.le_trans h (Nat.le_add_right _ _)
  · exact h

/-- Filing within two years of the act is always in time. -/
theorem within_two_years_of_act_timely (a : Action) (filed : Day) (holiday closed : Holidays)
    (hb : a.brought = .consumerUnderSubchapter) (h : filed ≤ plusYears a.occurred 2) :
    timely a filed holiday closed = some true := by
  have h2 : periodEnd a ≤ lastDay a holiday closed := by
    unfold lastDay TxLaw.Rules.CP.CivilLimitations.s072
    split
    · exact Nat.le_trans (Nat.le_succ _) (Day.le_rollPast _ _ _)
    · exact Nat.le_refl _
  have := Nat.le_trans h (Nat.le_trans (at_least_two_years_from_act a) h2)
  simp only [timely, hb, Option.some.injEq, decide_eq_true_eq]
  exact this

/-- The extension is exactly 180 days, and nothing without the proof. -/
theorem extension_is_180_days (a : Action) :
    (periodEnd a).n = (twoYearDay a).n + if extensionProved a then 180 else 0 := by
  unfold periodEnd; split <;> rfl

/-! ## Every section read for this file -/

def cites : List (Code × String) :=
  [(.BC, "2.201"), (.BC, "2.104"), (.BC, "2.105"), (.BC, "2.107"), (.BC, "2.209"),
   (.BC, "2.606"), (.BC, "2.725"), (.BC, "1.201"), (.BC, "1.202"), (.BC, "1.205"),
   (.BC, "17.565"), (.BC, "17.42"), (.BC, "17.45"), (.BC, "17.47"), (.BC, "17.505"),
   (.BC, "17.555"),
   (.CP, "16.001"), (.CP, "16.069"), (.CP, "16.070"), (.CP, "16.072"), (.GV, "311.014")]

#guard citesExist cites

/-! ## Questions only case law can settle -/

namespace CaseLaw

/-- `aQuantity`. -/
def noQuantityShown : OpenQuestion where
  sections := [(.BC, "2.201")]
  question := "A signed writing indicates that a sale was made but shows no quantity. Is any \
    of the contract enforceable under § 2.201(a)?"
  assumed := "No: (a) enforces nothing beyond the quantity shown, and none is shown."

def noQuantityShown_statute : StatuteAnswer noQuantityShown where
  citation := "Tex. Bus. & Com. Code § 2.201(a)"
  code := .BC
  sect := "2.201"
  words := "the contract is not enforceable under this paragraph beyond the quantity of goods shown in \
    such writing."
  holding := "No. If the writing shows no quantity, there is no shown quantity up to which (a) can \
    enforce the contract. The exceptions in (b) and (c) are separate questions."
  changed := false

/-- `bObjectionLastDay`. -/
def tenthDayOnWeekend : OpenQuestion where
  sections := [(.BC, "2.201"), (.GV, "311.014")]
  question := "The tenth day after a confirmation is received is a Saturday, Sunday or legal \
    holiday. Is a written objection given on the next business day within § 2.201(b)?"
  assumed := "Yes, by Gov't Code § 311.014(b) (`bObjectionLastDay`)."

def tenthDayOnWeekend_statute : StatuteAnswer tenthDayOnWeekend where
  citation := "Tex. Gov't Code § 311.014(b); Tex. Bus. & Com. Code § 2.201(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. 'Within ten days after it is received' is a period, and its last day moves past a \
    weekend or legal holiday. Chapter 311 applies to the Business & Commerce Code (§ \
    311.002(1)), and § 2.201 supplies no computation rule of its own."
  changed := false

/-- `c1Quantity`. -/
def specialGoodsEitherSide : OpenQuestion where
  sections := [(.BC, "2.201")]
  question := "§ 2.201(c)(1) turns on what the seller has done. May the buyer, as well as the \
    seller, enforce an unwritten contract under it?"
  assumed := "Yes: the text says the contract is enforceable and names no side."

theorem specialGoodsEitherSide_settled : Settled specialGoodsEitherSide := sorry

/-- `c1`. -/
def sameDayAsRepudiation : OpenQuestion where
  sections := [(.BC, "2.201")]
  question := "The seller makes a substantial beginning, or commitments, on the day notice of \
    repudiation is received but before it arrives. Is that 'before notice of repudiation is \
    received' under § 2.201(c)(1), or are parts of a day disregarded?"
  assumed := "The block counts in days, so nothing done on that day counts (`c1`)."

theorem sameDayAsRepudiation_settled : Settled sameDayAsRepudiation := sorry

/-- `c3Quantity`. -/
def partPaymentOneUnit : OpenQuestion where
  sections := [(.BC, "2.201")]
  question := "Payment in part is made and accepted on a single unit that cannot be divided. Is \
    the contract for that unit enforceable under § 2.201(c)(3)?"
  assumed := "The block counts only units paid for or received and accepted, so a part \
    payment on one unit adds none."

theorem partPaymentOneUnit_settled : Settled partPaymentOneUnit := sorry

/-- `cQuantity`, `enforceableQuantity`. -/
def twoRoutesDifferentQuantities : OpenQuestion where
  sections := [(.BC, "2.201")]
  question := "A writing or admission reaches some units and delivery or payment reaches \
    others or more. Are the quantities added, or is the larger taken?"
  assumed := "The larger is taken (`enforceableQuantity`)."

theorem twoRoutesDifferentQuantities_settled : Settled twoRoutesDifferentQuantities := sorry

/-- `discoveryDay`. -/
def whichDiscovery : OpenQuestion where
  sections := [(.BC, "17.565")]
  question := "The consumer discovered the deception after the day reasonable diligence would \
    have uncovered it. From which day do the two years of § 17.565 run?"
  assumed := "The earlier day (`discoveryDay`)."

def whichDiscovery_ruling : Ruling whichDiscovery where
  citation := "Southwest Olshan Foundation Repair Co. v. Gonzales, 345 S.W.3d 431, 439 (Tex. App.—San \
    Antonio 2011), aff'd, 400 S.W.3d 52 (Tex. 2013)"
  opinion := 2541935
  court := .appeals
  words := "the issue here, consistent with the jury questions and the case law, is not when did Nelda \
    discover Olshan’s wrongful actions, but when should, in the exercise of reasonable \
    diligence, Nelda have discovered Ol-shan’s wrongful actions"
  holding := "Where reasonable diligence should have uncovered the act before the consumer says she \
    learned of it, the earlier day starts the two years: the question is not when she did \
    discover it but when she should have. The Supreme Court affirmed the time bar on the \
    ground that she actually knew of the injury by October 2003, without deciding this point."
  changed := false
  currency := "BC 17.565 has not changed since its 1987 renumbering."

/-- `periodEnd`. -/
def extensionDiscretionary : OpenQuestion where
  sections := [(.BC, "17.565")]
  question := "§ 17.565 says the period \"may be extended\" for 180 days on proof of the \
    defendant's inducement. Must the extension be given once the proof is made?"
  assumed := "Yes (`periodEnd`)."

theorem extensionDiscretionary_settled : Settled extensionDiscretionary := sorry

/-- `periodEnd`, `lastDay`. -/
def extensionFromWeekend : OpenQuestion where
  sections := [(.BC, "17.565"), (.CP, "16.072")]
  question := "The two years end on a Saturday, Sunday or holiday. Do the 180 days run from \
    that day, or from the next business day to which § 16.072 extends the period?"
  assumed := "From the two-year day itself; § 16.072 is applied once, to the end of the 180 days."

theorem extensionFromWeekend_settled : Settled extensionFromWeekend := sorry

/-- `Action.discovered`. -/
def whatMustBeDiscovered : OpenQuestion where
  sections := [(.BC, "17.565")]
  question := "Must the consumer learn the specific nature of each wrongful act before the two \
    years of § 17.565 begin to run?"
  assumed := "No: knowing, or being chargeable with knowing, of the wrongfully caused injury \
    is enough."

def whatMustBeDiscovered_ruling : Ruling whatMustBeDiscovered where
  citation := "KPMG Peat Marwick v. Harrison Cnty. Hous. Fin. Corp., 988 S.W.2d 746, 749 \
    (Tex. 1999)"
  opinion := 2424965
  court := .highest
  words := "The rule in those cases was, as it is in this one, that accrual occurs when the \
    plaintiff knew or should have known of the wrongfully caused injury."
  holding := "A DTPA claim accrues under § 17.565 when the consumer knew or should have known \
    of the wrongfully caused injury, not when it learns each wrongful act behind it."
  changed := false
  currency := "§ 17.565 has not been amended since 1987; the opinion quotes the current words. \
    The 1995 amendments to the DTPA did not change this section."

/-- `timely`, `Brought.consumerUnderSubchapter`. -/
def warrantyUnderDtpa : OpenQuestion where
  sections := [(.BC, "17.565"), (.BC, "2.725")]
  question := "A breach of warranty in a sale of goods is sued on under the DTPA. Does the \
    two years of § 17.565 or the four years of § 2.725 apply?"
  assumed := "§ 17.565: it governs every action brought under the subchapter."

def warrantyUnderDtpa_ruling : Ruling warrantyUnderDtpa where
  citation := "McAdams v. Capitol Prods. Corp., 810 S.W.2d 290, 293 (Tex. App.—Fort Worth 1991, \
    writ denied) (op. on reh'g)"
  opinion := 2445181
  court := .appeals
  words := "The statute of limitations of an action brought under the Texas Deceptive Trade \
    Practices Act is governed by section 17.565, the limitations applicable to all DTPA actions, \
    not the statute dealing generally with the underlying cause of action brought under the Act."
  holding := "A warranty claim brought under the DTPA has § 17.565's period, not § 2.725's."
  changed := false
  currency := "Neither § 17.565 nor § 2.725 has been amended since the opinion."

/-- `Brought.notUnderSubchapter`. -/
def claimOutsideDtpa : OpenQuestion where
  sections := [(.BC, "17.565")]
  question := "A claim that could be brought under the DTPA, such as breach of the implied \
    warranty of good and workmanlike repair, is pleaded at common law. Does § 17.565 apply?"
  assumed := "No: it reaches only actions brought under the subchapter."

def claimOutsideDtpa_ruling : Ruling claimOutsideDtpa where
  citation := "Nghiem v. Sajib, 567 S.W.3d 718, 720 (Tex. 2019)"
  opinion := 6110749
  court := .highest
  words := "The claim for breach of implied warranty in this case was not brought under the DTPA \
    and thus is not covered by that statute's two-year limitations period."
  holding := "A common-law claim for breach of the implied warranty of good and workmanlike \
    repair is not subject to § 17.565."
  changed := false
  currency := "§ 17.565 has not been amended since the opinion."

/-- `timely`, `Brought.stateUnder17_47`. -/
def stateActionBound : OpenQuestion where
  sections := [(.BC, "17.565"), (.BC, "17.47")]
  question := "§ 17.565 speaks of all actions brought under the subchapter. Is the State's \
    enforcement action under § 17.47 barred after two years?"
  assumed := "No: the section does not expressly apply to the State."

def stateActionBound_ruling : Ruling stateActionBound where
  citation := "Avila v. State, 252 S.W.3d 632, 646-47 (Tex. App.—Tyler 2008, no pet.)"
  opinion := 1384404
  court := .appeals
  words := "Furthermore, to allow the State to enforce its laws to protect the general public, \
    the State in its sovereign capacity is not subject to the defense of limitations ... \
    Therefore, an instruction to the jury that it should consider only evidence of violations \
    occurring in the two years before suit was filed would be erroneous."
  holding := "The State suing in its sovereign capacity under § 17.47 is not subject to \
    § 17.565."
  changed := false
  currency := "§ 17.565 has not been amended since the opinion. An alternative ground, after \
    waiver. Molano v. State, No. 13-10-00477-CV (Tex. App.—Corpus Christi Aug. 18, 2011) \
    (mem. op.), holds the same of § 17.565. The limit in § 17.47(d) on damages is a separate \
    rule."

/-- `timely`, `Brought.contributionOrIndemnity17_555`. -/
def indemnityActionPeriod : OpenQuestion where
  sections := [(.BC, "17.565"), (.BC, "17.555")]
  question := "Is a defendant's action for contribution or indemnity under § 17.555 an action \
    'brought under this subchapter' that must be commenced within the two years of § 17.565, \
    counted from the deceptive act or the consumer's discovery of it?"
  assumed := "Yes: § 17.565 speaks of all actions brought under the subchapter (`timely`)."

theorem indemnityActionPeriod_settled : Settled indemnityActionPeriod := sorry

/-- `periodEnd`: no Hughes tolling and no fraudulent concealment. Class-action and
bankruptcy-stay tolling are outside this question and not modelled. -/
def equitableTolling : OpenQuestion where
  sections := [(.BC, "17.565")]
  question := "Do equitable tolling doctrines such as Hughes tolling, or fraudulent \
    concealment, add to the time § 17.565 gives, beyond discovery and the 180-day extension?"
  assumed := "No (`periodEnd` adds neither)."

def equitableTolling_ruling : Ruling equitableTolling where
  citation := "Levinson Alcoser Assocs., L.P. v. El Pistolón II, Ltd., No. 21-0797 (Tex. \
    June 16, 2023)"
  opinion := 9402891
  court := .highest
  words := "equitable tolling does not apply to a claim under the Deceptive Trade \
    Practices–Consumer Protection Act because the DTPA conveys the Legislature’s explicit policy \
    determination that only the two exceptions expressed in the statute apply to the DTPA’s \
    statute of limitations."
  holding := "Equitable tolling (Underkofler: Hughes tolling) and fraudulent concealment \
    (Gonzales) do not add to § 17.565. Class-action and bankruptcy-stay tolling are not \
    decided by this opinion."
  changed := false
  currency := "§ 17.565 has not been amended since the opinion. § 16.072, a statute and not \
    an equitable rule, still moves a last day off a weekend or holiday."

end CaseLaw

end TxLaw.Rules.BC.StatuteOfFraudsAndDtpaLimitations
