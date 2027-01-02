import TxLaw.Rules.TX.RollCorrectionAndJudicialReview

/-!
# Tax Code §§ 1.111, 11.31, 23.1241, 34.04, 111.016, 151.318

Designation of a property tax agent, the pollution control exemption, valuation
of a dealer's heavy equipment inventory, claims to the excess proceeds of a tax
sale, trust liability for collected taxes, and the manufacturing exemption from
sales and use tax. Written from the official text as downloaded (current through
the 89th Legislature, 2025): the facts asked about, the text clause by clause,
what follows. Where the show tool drops an indented line (the statement of
§ 1.111(h)), the fuller text of the same section is quoted.

**Modelled.** § 1.111(a)–(l). § 11.31(a)–(n), with (f) and (g) as checks on a
fee and on the commission's rules. § 23.1241(a)–(g) and (j), with the one
exception § 23.1242(k) makes to (f). § 34.04(a)–(j). § 111.016(a)–(d).
§ 151.318(a)–(f) and (n)–(t).
Shortfalls within one rank of § 34.04(c) other than lienholders are shared pro rata
(`CaseLaw.sameClassShortfall`).

**Versions and transition clauses.** Only these earlier texts are modelled:
§ 1.111(k) (a written request made before September 1, 2025 also reached the
computer's Internet Protocol address; H.B. 1533 (2025) §§ 2, 11),
§ 151.318(b)(3) (tax liability accruing before July 1, 2007 needed a $150 million
facility begun before August 31, 2004; H.B. 3319 (2007) §§ 6, 16), and
§ 111.016(a-2), which does not reach liability accruing before October 1, 2019
(H.B. 2358 (2019) §§ 3, 5). Otherwise do not use this file for: § 1.111(b), (k)
or (l) and a designation of agent made before September 1, 2011 (H.B. 1203
(2009) § 2 and H.B. 3216 (2011) § 3 leave it to former law); § 23.1241 for a tax
year beginning before January 1, 2014 (H.B. 826 (2013) § 3; H.B. 2476 (2011)
§ 9); § 11.31(g-1) and (n) for an application filed before January 1, 2009 (H.B.
3206 (2009) § 3, H.B. 3544 (2009) § 5); or § 111.016(a-1) and (b-1) before they
were added in 2007 (H.B. 3314). § 34.04 as amended in 2009 reaches excess
proceeds whenever paid to the clerk (H.B. 406 § 3).

**Deadlines.** "Not later than" includes the day named; "before" is strictly
earlier; "on or after" includes the day. § 1.06 (a last day on a Saturday,
Sunday or legal holiday moves to the next regular business day) is applied with
`lastDay` and `lastDayBefore` of `TX.RollCorrectionAndJudicialReview`, whose
question `beforeDeadlinesRoll` covers the deadlines counted back.

**Not modelled.** § 11.31: the conduct of the commission's meetings and of an
appeal, the wording of its rules, Government Code ch. 2110; the yearly
qualification date (§ 11.42) and application (§ 11.43). § 23.1241(h), (i)
(repealed); prepayment, statements, escrow, refunds and appeals under
§§ 23.1242–.1243 except § 23.1242(k); § 23.123 confidentiality. § 34.04: the
clerk's notice and the taxing units' share of unclaimed money (§ 34.03), the
order of sale proceeds (§ 34.02), Rule 21a itself, and the "applicable law" that
ranks one lienholder against another. § 111.016: the assessment and limitation periods
themselves (§§ 111.201–.207; see `TX.FranchiseLiabilityAndRefunds`) and other
personal liability (§§ 111.0611, 171.255). § 151.318(g)–(m) (repealed);
divergent use of exempted property (§ 151.3181) and the other exemptions of
ch. 151. "Wilfully", "manufacturer", "necessary", "essential", "predominately"
and the like stay findings. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.ValuationTaxSalesAndRefunds

open TxLaw.Rules.TX.RollCorrectionAndJudicialReview (lastDay lastDayBefore le_lastDay)

/-! ## § 1.111: representation of the property owner -/

namespace S1111

/-- (a): "A property owner may designate a lessee or other person to act as the
agent of the owner for any purpose under this title in connection with the
property or the property owner." -/
def a_mayDesignate (byOwner purposeUnderTitle1 connectedWithPropertyOrOwner : Bool) : Bool :=
  byOwner && purposeUnderTitle1 && connectedWithPropertyOrOwner

#guard a_mayDesignate true true true && !a_mayDesignate true false true

/-- (a-1), in force from January 1, 2016: a lessee designated as the owner's
agent. -/
structure SubDesignation where
  /-- "A lessee designated by a property owner as the owner's agent under
  Subsection (a)". -/
  byDesignatedLessee : Bool
  /-- "subject to the property owner's approval". -/
  ownerApproves : Bool
  /-- A purpose "for which the lessee is authorized to act on behalf of the
  owner". -/
  withinLesseeAuthority : Bool
  made : Day
  deriving DecidableEq, Repr

/-- (a-1), first sentence: may the lessee's designee act for that purpose? -/
def a1_mayAct (s : SubDesignation) : Bool :=
  decide (date 2016 1 1 ≤ s.made) && s.byDesignatedLessee && s.ownerApproves
    && s.withinLesseeAuthority

#guard a1_mayAct ⟨true, true, true, date 2026 3 1⟩
#guard !a1_mayAct ⟨true, false, true, date 2026 3 1⟩ && !a1_mayAct ⟨true, true, false, date 2026 3 1⟩
#guard !a1_mayAct ⟨true, true, true, date 2015 12 31⟩
-- (a-1), second sentence, is `a1_agentFor`, after (d).

/-- (a-1): the sub-agent never reaches a purpose the lessee could not. -/
theorem a1_within_lessee (s : SubDesignation) (h : a1_mayAct s = true) :
    s.withinLesseeAuthority = true := by
  simp only [a1_mayAct, Bool.and_eq_true] at h; exact h.2

/-- (b): who signs. "signed by the owner, a property manager authorized to
designate agents for the owner, or another person authorized to act on behalf of
the owner other than the person being designated as agent". -/
inductive Signer where
  | owner
  | propertyManager (authorizedToDesignate isTheAgent : Bool)
  | otherAuthorizedPerson (isTheAgent : Bool)
  | unauthorized
  deriving DecidableEq, Repr

/-- (b). **A choice:** "other than the person being designated as agent"
qualifies only "another person", so an authorized property manager may sign a
designation of the manager. See `CaseLaw.managerSignsForSelf`. -/
def b_signedProperly : Signer → Bool
  | .owner => true
  | .propertyManager authorized _ => authorized
  | .otherAuthorizedPerson isTheAgent => !isTheAgent
  | .unauthorized => false

#guard b_signedProperly .owner && b_signedProperly (.propertyManager true true)
#guard !b_signedProperly (.otherAuthorizedPerson true) && b_signedProperly (.otherAuthorizedPerson false)
#guard !b_signedProperly (.propertyManager false false)

/-- Who files a revocation (c). -/
inductive Revoker where
  | owner | designatedAgent | someoneElse
  deriving DecidableEq, Repr

/-- (c): a revocation. -/
structure Revocation where
  inWriting : Bool
  /-- Filed with the appraisal district. -/
  filed : Option Day
  by_ : Revoker
  /-- A revoking agent's notice "by certified mail to the property owner at the
  owner's last known address". -/
  certifiedNoticeToOwner : Bool := false
  deriving DecidableEq, Repr

/-- A designation of agent. -/
structure Designation where
  agent : String
  inWriting : Bool := true
  /-- "on a form prescribed by the comptroller under Subsection (h)". -/
  onComptrollerForm : Bool := true
  signer : Signer := .owner
  /-- "must clearly indicate that the person is authorized to act on behalf of
  the property owner in property tax matters". -/
  clearlyIndicates : Bool := true
  /-- "all property tax matters" (`none`) "or in specific property tax matters as
  identified in the designation". -/
  matters : Option (List String) := none
  /-- The items of property it is in connection with. -/
  items : List Nat
  /-- Copy filed with the appraisal district. -/
  filed : Option Day
  /-- The last day it runs "according to its own terms", if it says. -/
  expires : Option Day := none
  revocation : Option Revocation := none
  /-- (f), last sentence: the designation provides that the agent is the person to
  whom "notices, tax bills, orders, and other communications are to be
  delivered". -/
  deliversNotices : Bool := false
  /-- (f): it gives "the person's address to which" they are to be delivered. -/
  givesDeliveryAddress : Bool := false
  deriving DecidableEq, Repr

/-- (b), first sentence: the designation is in the required form. -/
def b_valid (d : Designation) : Bool :=
  d.inWriting && d.onComptrollerForm && b_signedProperly d.signer && d.clearlyIndicates

/-- (b): "The designation does not take effect with respect to an appraisal
district or a taxing unit participating in the appraisal district until a copy of
the designation is filed with the appraisal district." -/
def b_inEffectForDistrict (d : Designation) (on : Day) : Bool :=
  b_valid d && match d.filed with
    | some f => decide (f ≤ on)
    | none => false

/-- (b): is the matter one the designation authorizes? -/
def b_covers (d : Designation) (matter : String) : Bool :=
  match d.matters with
  | none => true
  | some ms => ms.contains matter

/-- (b), last sentence: "Each appraisal district established for a county having
a population of 500,000 or more shall implement a system that allows a
designation to be signed and filed electronically." -/
def b_mustAllowElectronic (countyPopulation : Nat) : Bool := 500000 ≤ countyPopulation

#guard b_mustAllowElectronic 500000 && !b_mustAllowElectronic 499999
#guard !b_inEffectForDistrict { agent := "A", items := [1], filed := none } (date 2026 5 1)
#guard b_inEffectForDistrict { agent := "A", items := [1], filed := some (date 2026 5 1) } (date 2026 5 1)
#guard !b_inEffectForDistrict { agent := "A", items := [1], filed := some (date 2026 5 2) } (date 2026 5 1)
#guard b_covers { agent := "A", items := [1], filed := none } "protest"
#guard !b_covers { agent := "A", items := [1], filed := none, matters := some ["protest"] } "refund"

/-- (b): an unfiled designation binds no district, however well signed. -/
theorem b_unfiled_no_effect (d : Designation) (on : Day) (h : d.filed = none) :
    b_inEffectForDistrict d on = false := by
  simp [b_inEffectForDistrict, h]

/-- (c): "until revoked in a written revocation filed with the appraisal district
by the property owner or designated agent". -/
def c_revokedBy (r : Revocation) (on : Day) : Bool :=
  r.inWriting && r.by_ != .someoneElse && match r.filed with
    | some f => decide (f ≤ on)
    | none => false

/-- (c), second sentence: "The designated agent revoking the designation must send
notice of the revocation by certified mail". **A choice:** the sentence is a duty
of the agent; a filed revocation works even if the notice is not sent
(`CaseLaw.agentRevocationWithoutNotice`). -/
def c_agentNoticeDutyMet (r : Revocation) : Bool :=
  r.by_ != .designatedAgent || r.certifiedNoticeToOwner

/-- (c): has the designation run out under its own terms or been revoked? "A
designation may be made to expire according to its own terms but is still subject
to prior revocation". -/
def c_ended (d : Designation) (on : Day) : Bool :=
  (match d.revocation with | some r => c_revokedBy r on | none => false)
    || (match d.expires with | some e => decide (e < on) | none => false)

#guard !c_ended { agent := "A", items := [1], filed := none, expires := some (date 2026 12 31) } (date 2026 12 31)
#guard c_ended { agent := "A", items := [1], filed := none, expires := some (date 2026 12 31) } (date 2027 1 1)
#guard c_ended { agent := "A", items := [1], filed := none, expires := some (date 2026 12 31)
                 revocation := some ⟨true, some (date 2026 6 1), .owner, false⟩ } (date 2026 6 1)
#guard !c_revokedBy ⟨false, some (date 2026 6 1), .owner, false⟩ (date 2026 7 1)
#guard !c_revokedBy ⟨true, some (date 2026 6 1), .someoneElse, false⟩ (date 2026 7 1)
#guard c_revokedBy ⟨true, some (date 2026 6 1), .designatedAgent, false⟩ (date 2026 7 1)
#guard !c_agentNoticeDutyMet ⟨true, some (date 2026 6 1), .designatedAgent, false⟩

/-- The later filed of two designations; the second on a tie. -/
def laterFiled (best : Option Designation) (d : Designation) : Option Designation :=
  match best with
  | none => some d
  | some b =>
    match b.filed, d.filed with
    | some x, some y => if x ≤ y then some d else some b
    | _, _ => some d

/-- (d): "A property owner may not designate more than one agent to represent the
property owner in connection with an item of property. The designation of an agent
in connection with an item of property revokes any previous designation". So the
designation in force for an item is the last filed designation for it, if that
one has not ended; an ended later designation revives no earlier one.
**A choice:** the revocation works when the new designation takes effect (on
filing), not when it is signed (`CaseLaw.revocationOnSigning`). -/
def d_current (ds : List Designation) (item : Nat) (on : Day) : Option Designation :=
  match (ds.filter fun d => d.items.contains item && b_inEffectForDistrict d on).foldl
      laterFiled none with
  | none => none
  | some d => if c_ended d on then none else some d

/-- (d): the agent for an item. -/
def d_agentFor (ds : List Designation) (item : Nat) (on : Day) : Option String :=
  (d_current ds item on).map (·.agent)

def exOld : Designation := { agent := "Old", items := [1, 2], filed := some (date 2025 1 10) }
def exNew : Designation := { agent := "New", items := [1], filed := some (date 2026 2 10) }

#guard d_agentFor [exOld, exNew] 1 (date 2026 2 9) == some "Old"
#guard d_agentFor [exOld, exNew] 1 (date 2026 2 10) == some "New"
#guard d_agentFor [exOld, exNew] 2 (date 2026 3 1) == some "Old"
#guard d_agentFor [exOld, { exNew with expires := some (date 2026 2 28) }] 1 (date 2026 3 1) == none
#guard d_agentFor [exOld] 3 (date 2026 3 1) == none

/-- (a-1), second sentence: "An agent designated by a lessee under this subsection
has the same authority and is subject to the same limitations as an agent
designated by a property owner under Subsection (a)." So the lessee's designee is
the agent for an item only through a designation that meets (b), is filed, has
not ended under (c) and has not been replaced under (d). `made` pairs each
lessee's designation with its form; `withinLesseeAuthority` is taken as of `on`.
**A choice:** (d) is applied among the lessee's designees, and appointing one does
not revoke the lessee's own agency (`CaseLaw.lesseeAgentOneAgentRule`).
**A choice:** (c) names "the property owner or designated agent", so a lessee who
is not filing as either is `.someoneElse` and cannot revoke its designee's
authority by that filing (`CaseLaw.lesseeRevokesSubAgent`). -/
def a1_agentFor (made : List (SubDesignation × Designation)) (item : Nat) (on : Day) :
    Option String :=
  d_agentFor ((made.filter fun m => a1_mayAct m.1).map (·.2)) item on

def exSub : SubDesignation := ⟨true, true, true, date 2026 3 1⟩
def exSubForm : Designation :=
  { agent := "Sub", items := [1], signer := .otherAuthorizedPerson false
    filed := some (date 2026 3 5) }

#guard a1_agentFor [(exSub, exSubForm)] 1 (date 2026 3 5) == some "Sub"
#guard a1_agentFor [(exSub, { exSubForm with filed := none })] 1 (date 2026 3 5) == none
#guard a1_agentFor [(exSub, { exSubForm with onComptrollerForm := false })] 1 (date 2026 3 5) == none
#guard a1_agentFor [(exSub, { exSubForm with
  revocation := some ⟨true, some (date 2026 4 1), .owner, false⟩ })] 1 (date 2026 4 1) == none
#guard a1_agentFor [({ exSub with ownerApproves := false }, exSubForm)] 1 (date 2026 3 5) == none
#guard a1_agentFor [(exSub, { exSubForm with
  revocation := some ⟨true, some (date 2026 4 1), .someoneElse, false⟩ })] 1 (date 2026 4 1) ==
  some "Sub"

/-- Who agrees with the chief appraiser (e). -/
inductive Party where
  | propertyOwner | ownersAgent | someoneElse
  deriving DecidableEq, Repr

/-- (e): an agreement with the chief appraiser. -/
structure Agreement where
  party : Party
  withChiefAppraiser : Bool := true
  /-- (e)(1): the matter "may be protested to the appraisal review board". -/
  mayBeProtested : Bool := false
  /-- (e)(1): "a protest has been filed but not determined by the board". -/
  protestPending : Bool := false
  /-- (e)(2): the matter "may be corrected under Section 25.25". -/
  mayBeCorrected : Bool := false
  /-- (e)(2): a § 25.25 motion "has been filed but not determined by the board". -/
  motionPending : Bool := false
  /-- A finding that the agreement was induced by fraud. -/
  fraudulentlyInduced : Bool := false
  /-- In writing. The text asks for none (`CaseLaw.oralAgreement_ruling`). -/
  written : Bool := true
  deriving DecidableEq, Repr

/-- (e): "An agreement between a property owner or the owner's agent and the chief
appraiser is final if the agreement relates to a matter" of (1) or (2). -/
def e_final (a : Agreement) : Bool :=
  a.party != .someoneElse && a.withChiefAppraiser
    && (a.mayBeProtested || a.protestPending || a.mayBeCorrected || a.motionPending)

/-- (e) as the Supreme Court of Texas reads "final": the agreement still may be
avoided for fraud (`CaseLaw.fraudulentAgreement_ruling`). -/
def e_binds (a : Agreement) : Bool := e_final a && !a.fraudulentlyInduced

/-- (e) does not make the chief appraiser's agreement a determination of who
actually owns the property (`CaseLaw.agreementFixesOwnership_ruling`). -/
def e_determinesActualOwnership (_ : Agreement) : Bool := false

#guard e_final { party := .ownersAgent, protestPending := true }
#guard !e_final { party := .someoneElse, mayBeProtested := true }
#guard !e_final { party := .propertyOwner }
#guard e_final { party := .propertyOwner, mayBeCorrected := true, written := false }
#guard !e_binds { party := .propertyOwner, mayBeProtested := true, fraudulentlyInduced := true }

/-- (e): whether it is written changes nothing. -/
theorem e_writing_irrelevant (a : Agreement) (w : Bool) :
    e_binds { a with written := w } = e_binds a := rfl

/-- (f): a direction to send "all notices, tax bills, orders, and other
communications" to someone else. -/
structure Direction where
  inWriting : Bool
  filedWithDistrict : Bool
  /-- "must clearly identify the person by name". -/
  namesPerson : Bool
  /-- "and give the person's address". -/
  givesAddress : Bool
  person : String
  /-- "one or more specified items of the owner's property". -/
  items : List Nat
  deriving DecidableEq, Repr

def f_effective (d : Direction) : Bool :=
  d.inWriting && d.filedWithDistrict && d.namesPerson && d.givesAddress

/-- (f): who receives the communications about an item. The person "may but is not
required to" be the tax agent, so `d.person` is free. -/
def f_recipient (d : Direction) (item : Nat) (owner : String) : String :=
  if f_effective d && d.items.contains item then d.person else owner

#guard f_recipient ⟨true, true, true, true, "Acme", [7]⟩ 7 "Owner" == "Acme"
#guard f_recipient ⟨true, true, true, true, "Acme", [7]⟩ 8 "Owner" == "Owner"
#guard f_recipient ⟨true, true, true, false, "Acme", [7]⟩ 7 "Owner" == "Owner"

/-- (f), last sentence: "The designation of an agent for other tax matters under
Subsection (a) may also provide that the agent is the person to whom notices, tax
bills, orders, and other communications are to be delivered under this
subsection." The recipient where the designation in force for the item so
provides. **A choice:** delivery being "under this subsection", the designation
must give the delivery address, as the (f) instrument must
(`CaseLaw.designationDeliveryAddress`). -/
def f_recipientByDesignation (ds : List Designation) (item : Nat) (on : Day) (owner : String) :
    String :=
  match d_current ds item on with
  | some d => if d.deliversNotices && d.givesDeliveryAddress then d.agent else owner
  | none => owner

def exNotices : Designation :=
  { exOld with deliversNotices := true, givesDeliveryAddress := true }

#guard f_recipientByDesignation [exNotices] 1 (date 2026 3 1) "Owner" == "Old"
#guard f_recipientByDesignation [exOld] 1 (date 2026 3 1) "Owner" == "Owner"
#guard f_recipientByDesignation [{ exNotices with givesDeliveryAddress := false }] 1
  (date 2026 3 1) "Owner" == "Owner"
#guard f_recipientByDesignation [exNotices, exNew] 1 (date 2026 3 1) "Owner" == "Owner"

/-- (g): a district, board or unit "may not require a person to designate an agent
to represent the person in a property tax matter other than as provided by this
section." -/
def g_mayRequire (asThisSectionProvides : Bool) : Bool := asThisSectionProvides

#guard !g_mayRequire false

/-- (h): the boldfaced statement. -/
def h_statement : String :=
  "In some cases, you may want to contact your appraisal district or other local taxing units \
    for free information and/or forms concerning your case before designating an agent."

/-- (h): on a form "for a single-family residential property in which the property
owner resides". -/
def h_formMustCarryStatement (singleFamilyResidential ownerResidesThere : Bool) : Bool :=
  singleFamilyResidential && ownerResidesThere

#guard h_formMustCarryStatement true true && !h_formMustCarryStatement true false

/-- (i): "shall accept and consider a motion or protest filed by an agent ... if an
agency authorization is filed at or before the hearing". Times are instants, not
days, so that an authorization filed later on the day of the hearing is late. -/
def i_boardMustAccept (authorizationFiled : Option Nat) (hearing : Nat) : Bool :=
  match authorizationFiled with
  | some t => decide (t ≤ hearing)
  | none => false

#guard i_boardMustAccept (some 100) 100 && !i_boardMustAccept (some 101) 100
#guard !i_boardMustAccept none 100

/-- (j): the person who files a protest for the owner. -/
structure Filer where
  individual : Bool := true
  /-- "exempt from registration as a property tax consultant under Section
  1152.002, Occupations Code". -/
  exemptFromRegistration : Bool
  /-- "supervised, directed, or compensated by a person required to register". -/
  supervised : Bool := false
  directed : Bool := false
  compensated : Bool := false
  filesProtest : Bool := true
  authorityRevoked : Bool := false
  /-- Designated to receive communications under (f) or § 1.11. -/
  designatedToReceive : Bool := false
  deriving DecidableEq, Repr

/-- (j): "An individual to which this subsection applies". -/
def j_applies (f : Filer) : Bool :=
  f.individual && f.exemptFromRegistration && !(f.supervised || f.directed || f.compensated)
    && f.filesProtest

/-- (j), first sentence: entitled to the district's and board's notices about the
property until the authority is revoked. -/
def j_entitledToNotices (f : Filer) : Bool := j_applies f && !f.authorityRevoked

/-- The statement of (j)(1)–(3). -/
structure FilerStatement where
  nameAndAddress : Bool
  actingForOwner : Bool
  basisForExemption : Bool
  deriving DecidableEq, Repr

/-- (j), second sentence: must the statement be filed with the protest? -/
def j_mustFileStatement (f : Filer) : Bool := j_applies f && !f.designatedToReceive

def j_statementComplete (s : FilerStatement) : Bool :=
  s.nameAndAddress && s.actingForOwner && s.basisForExemption

#guard j_entitledToNotices { exemptFromRegistration := true }
#guard !j_entitledToNotices { exemptFromRegistration := true, compensated := true }
#guard j_mustFileStatement { exemptFromRegistration := true }
#guard !j_mustFileStatement { exemptFromRegistration := true, designatedToReceive := true }
#guard !j_statementComplete ⟨true, true, false⟩

/-- What the chief appraiser may ask about an electronic signature (k). -/
inductive SignatureFact where
  | electronicSignature
  | dateSigned
  /-- Former (k)(3), struck in 2025. -/
  | computerIpAddress
  deriving DecidableEq, Repr

/-- (k), by the day of the chief appraiser's written request. (k) was added for
designations made from September 1, 2011; the 2025 amendment applies to requests
made on or after September 1, 2025. -/
def k_versions : List (Day × List SignatureFact) :=
  [(date 2011 9 1, [.electronicSignature, .dateSigned, .computerIpAddress]),
   (date 2025 9 1, [.electronicSignature, .dateSigned])]

def k_mustProvide (writtenRequest electronicSubmission : Bool) (requested : Day) :
    List SignatureFact :=
  if writtenRequest && electronicSubmission then
    ((inForceOn (·.1) k_versions requested).map (·.2)).getD []
  else []

#guard k_mustProvide true true (date 2025 8 31) ==
  [.electronicSignature, .dateSigned, .computerIpAddress]
#guard k_mustProvide true true (date 2025 9 1) == [.electronicSignature, .dateSigned]
#guard k_mustProvide false true (date 2026 9 1) == []

/-- (l): "A person may not knowingly make a false entry in, or false alteration of,
a designation of agent form that has been signed as provided by Subsection (b)." -/
def l_violation (knowingly falseEntry falseAlteration signedUnderB : Bool) : Bool :=
  knowingly && (falseEntry || falseAlteration) && signedUnderB

#guard l_violation true false true true && !l_violation false true true true
#guard !l_violation true true false false

end S1111

/-! ## § 11.31: pollution control property -/

namespace S1131

/-- (b): what the property is. -/
inductive Kind where
  | land (acquired : Day)
  /-- "any structure, building, installation, excavation, machinery, equipment, or
  device, and any attachment or addition to or reconstruction, replacement, or
  improvement". -/
  | structureOrEquipment
  | motorVehicle
  deriving DecidableEq, Repr

/-- (a): "used wholly or partly". -/
inductive Use where
  | wholly | partly | notSoUsed
  deriving DecidableEq, Repr

structure Property where
  owned : Bool := true
  kind : Kind := .structureOrEquipment
  use : Use
  /-- (b): "used, constructed, acquired, or installed wholly or partly to meet or
  exceed rules or regulations adopted by any environmental protection agency of
  the United States, this state, or a political subdivision of this state for the
  prevention, monitoring, control, or reduction of air, water, or land
  pollution". -/
  toMeetRules : Bool
  /-- The only ground is that the person "manufactures or produces a product or
  provides a service that prevents, monitors, controls, or reduces" pollution. -/
  onlyGroundIsProduct : Bool := false
  residential : Bool := false
  /-- "recreational, park, or scenic uses as defined by Section 23.81". -/
  recreationalParkScenic : Bool := false
  /-- (j): the day a tax abatement agreement covering it was executed. -/
  abatementExecuted : Option Day := none
  deriving DecidableEq, Repr

/-- (b), "facility, device, or method for the control of air, water, or land
pollution"; "This section does not apply to a motor vehicle." Land must be
"acquired after January 1, 1994". **A choice:** the clause "that is used,
constructed, acquired, or installed wholly or partly to meet or exceed rules"
governs land too (`CaseLaw.landMustMeetRules`). -/
def b_isFacility (p : Property) : Bool :=
  match p.kind with
  | .land acquired => decide (date 1994 1 1 < acquired) && p.toMeetRules
  | .structureOrEquipment => p.toMeetRules
  | .motorVehicle => false

/-- (j): "subject to a tax abatement agreement executed before January 1, 1994". -/
def j_excluded (p : Property) : Bool :=
  match p.abatementExecuted with
  | some d => decide (d < date 1994 1 1)
  | none => false

/-- (a), the entitlement to "an exemption from taxation of all or part" of the
property. -/
def a_entitled (p : Property) : Bool :=
  p.owned && b_isFacility p && p.use != .notSoUsed && !p.onlyGroundIsProduct
    && !(p.residential || p.recreationalParkScenic) && !j_excluded p

#guard a_entitled { use := .partly, toMeetRules := true }
#guard !a_entitled { use := .partly, toMeetRules := false }
#guard !a_entitled { use := .wholly, toMeetRules := true, kind := .motorVehicle }
#guard !a_entitled { use := .wholly, toMeetRules := true, kind := .land (date 1994 1 1) }
#guard a_entitled { use := .wholly, toMeetRules := true, kind := .land (date 1994 1 2) }
#guard !a_entitled { use := .wholly, toMeetRules := true, abatementExecuted := some (date 1993 12 31) }
#guard a_entitled { use := .wholly, toMeetRules := true, abatementExecuted := some (date 1994 1 1) }
#guard !a_entitled { use := .wholly, toMeetRules := true, recreationalParkScenic := true }
#guard !a_entitled { use := .wholly, toMeetRules := true, onlyGroundIsProduct := true }

/-- A motor vehicle is never exempt under this section. -/
theorem b_no_motor_vehicle (p : Property) (h : p.kind = .motorVehicle) : a_entitled p = false := by
  simp [a_entitled, b_isFacility, h]

/-- (c): the information presented "in a permit application or permit exemption
request to the executive director". -/
structure Application where
  /-- (c)(1) -/
  anticipatedBenefits : Bool
  /-- (c)(2) -/
  estimatedCost : Bool
  /-- (c)(3): purpose, and the proportion that is pollution control property. -/
  purposeAndProportion : Bool
  /-- The further data the rules require when not wholly used for control. -/
  proportionData : Bool := false
  deriving DecidableEq, Repr

/-- (c). -/
def c_complete (whollyForControl : Bool) (a : Application) : Bool :=
  a.anticipatedBenefits && a.estimatedCost && a.purposeAndProportion
    && (whollyForControl || a.proportionData)

#guard c_complete true ⟨true, true, true, false⟩ && !c_complete false ⟨true, true, true, false⟩

/-- (d): the three things the executive director sends. -/
structure DirectorActions where
  /-- "notice ... to the chief appraiser ... that the person has applied". -/
  noticeOfApplication : Bool
  /-- A letter to the person "stating the executive director's determination ...
  and, if applicable, the proportion". -/
  letterToApplicant : Bool
  /-- "a copy of the letter ... to the chief appraiser". -/
  copyToChiefAppraiser : Bool
  deriving DecidableEq, Repr

def d_done (a : DirectorActions) : Bool :=
  a.noticeOfApplication && a.letterToApplicant && a.copyToChiefAppraiser

#guard !d_done ⟨true, true, false⟩

/-- Who wishes to appeal the determination (e). -/
inductive Appellant where
  | personSeeking | chiefAppraiser | taxingUnit | other
  deriving DecidableEq, Repr

/-- (e): "Not later than the 20th day after the date of receipt of the letter ...,
the person seeking the exemption or the chief appraiser may appeal". § 1.06
applies. -/
def e_lastDay (closed : Holidays) (received : Day) : Day := lastDay closed (received.plus 20)

def e_mayAppeal (closed : Holidays) (who : Appellant) (received filed : Day) : Bool :=
  (who == .personSeeking || who == .chiefAppraiser) && decide (filed ≤ e_lastDay closed received)

-- Received Monday March 2, 2026: the 20th day is Sunday the 22nd, so Monday the 23rd.
#guard e_mayAppeal noHolidays .chiefAppraiser (date 2026 3 2) (date 2026 3 23)
#guard !e_mayAppeal noHolidays .chiefAppraiser (date 2026 3 2) (date 2026 3 24)
#guard !e_mayAppeal noHolidays .taxingUnit (date 2026 3 2) (date 2026 3 10)

/-- (e): what the commission "may" do with an appeal. -/
inductive AppealResult where
  /-- "remand the matter to the executive director for a new determination". -/
  | remand
  /-- "deny the appeal and affirm". -/
  | denyAndAffirm
  deriving DecidableEq, Repr

/-- (e): a new determination after a remand "may be appealed to the commission in
the manner provided by this subsection". -/
def e_newLetterFollows (r : AppealResult) : Bool := r == .remand

#guard e_newLetterFollows .remand && !e_newLetterFollows .denyAndAffirm

/-- (e-1): the letter, and final action on an initial appeal, "not later than the
first anniversary of the date the executive director declares the application to
be administratively complete". -/
def e1_lastDay (closed : Holidays) (declaredComplete : Day) : Day :=
  lastDay closed (plusYears declaredComplete 1)

/-- (e-1): "the initial appeal under Subsection (e) if an appeal is made". -/
inductive InitialAppeal where
  | notMade
  /-- Made, with no final action yet. -/
  | pending
  | finalAction (on : Day)
  deriving DecidableEq, Repr

/-- (e-1), as things stand on `asOf`: a pending appeal is still in time only
while the last day has not passed. -/
def e1_timely (closed : Holidays) (declaredComplete letter : Day) (appeal : InitialAppeal)
    (asOf : Day) : Bool :=
  decide (letter ≤ e1_lastDay closed declaredComplete) && match appeal with
    | .notMade => true
    | .pending => decide (asOf ≤ e1_lastDay closed declaredComplete)
    | .finalAction d => decide (d ≤ e1_lastDay closed declaredComplete)

#guard e1_timely noHolidays (date 2025 3 3) (date 2026 3 3) .notMade (date 2027 1 1)
#guard !e1_timely noHolidays (date 2025 3 3) (date 2025 6 1) (.finalAction (date 2026 3 4))
  (date 2026 3 4)
#guard e1_timely noHolidays (date 2025 3 3) (date 2025 6 1) .pending (date 2026 3 3)
#guard !e1_timely noHolidays (date 2025 3 3) (date 2025 6 1) .pending (date 2027 1 1)

/-- (f): "an additional fee not to exceed its administrative costs". -/
def f_feeAllowed (fee administrativeCosts : Cents) : Bool := decide (fee ≤ administrativeCosts)

#guard f_feeAllowed 500_00 500_00 && !f_feeAllowed 500_01 500_00

/-- (g)(1)–(3) and (g-1): what the commission's rules must do. -/
structure Rules where
  specificStandards : Bool
  ensureEqualAndUniform : Bool
  distinguishProportion : Bool
  /-- (g-1): the standards and methods "apply uniformly to all applications",
  including those for listed property. -/
  uniformIncludingListed : Bool
  deriving DecidableEq, Repr

def g_rulesSufficient (r : Rules) : Bool :=
  r.specificStandards && r.ensureEqualAndUniform && r.distinguishProportion
def g1_uniform (r : Rules) : Bool := r.uniformIncludingListed

#guard g_rulesSufficient ⟨true, true, true, false⟩ && !g1_uniform ⟨true, true, true, false⟩

/-- A use determination: the proportion that is pollution control property, in
hundredths of a percent. `0` is a negative determination. -/
abbrev Proportion := Nat

/-- (h) and (m): may the executive director lawfully reach this determination?
(h) bars a positive one unless "the property meets the standards established
under rules". (m), "Notwithstanding the other provisions of this section",
requires that listed property be determined to be used wholly or partly for
pollution control (`CaseLaw.listedNegativeDetermination_ruling`). -/
def h_lawful (listed meetsStandards : Bool) (p : Proportion) : Bool :=
  decide (p ≤ 10000) && if listed then decide (0 < p) else (p == 0 || meetsStandards)

#guard h_lawful false true 4000 && !h_lawful false false 4000 && h_lawful false false 0
#guard !h_lawful true true 0 && h_lawful true false 1

/-- (m): listed property never lawfully gets a negative determination. -/
theorem m_listed_positive (meets : Bool) (p : Proportion) (h : h_lawful true meets p = true) :
    0 < p := by
  simp only [h_lawful, Bool.and_eq_true, ↓reduceIte, decide_eq_true_eq] at h; exact h.2

/-- (h) against (m): for listed property that does not meet the rules' standards,
(h) would allow only `0` and (m) forbids it. The "Notwithstanding" clause gives
(m) the last word. -/
theorem h_m_listed_substandard :
    h_lawful false false 4000 = false ∧ h_lawful true false 4000 = true := by decide

/-- (i): the chief appraiser "shall accept a final determination by the executive
director as conclusive evidence that the facility, device, or method is used
wholly or partly as pollution control property." The exempt part of the value.
**A choice:** the letter's proportion is applied too, and nothing is exempt before
a final determination (`CaseLaw.proportionConclusive`). Rounded down. -/
def i_exemptValue (value : Cents) (letterProvided : Bool) (final : Option Proportion) : Cents :=
  match final with
  | some p => if letterProvided then value * min p 10000 / 10000 else 0
  | none => 0

#guard i_exemptValue 1_000_000_00 true (some 4000) == 400_000_00
#guard i_exemptValue 1_000_000_00 false (some 4000) == 0
#guard i_exemptValue 1_000_000_00 true none == 0

/-- (i): the exemption is never more than the value. -/
theorem i_le_value (v : Cents) (l : Bool) (f : Option Proportion) : i_exemptValue v l f ≤ v := by
  unfold i_exemptValue
  split
  · split
    · rename_i p _
      exact Nat.div_le_of_le_mul (by
        rw [Nat.mul_comm 10000]; exact Nat.mul_le_mul_left v (Nat.min_le_right p 10000))
    · exact Nat.zero_le _
  · exact Nat.zero_le _

/-- (k)(1)–(18): what the commission's list "must include". -/
inductive ListItem where
  | coalCleaningOrRefining | fluidizedBedAndGasification | ultraSupercriticalBoilers
  | flueGasRecirculation | syngasPurification | enhancedHeatRecovery | exhaustHeatRecoveryBoilers
  | heatRecoverySteamGenerators | superheatersAndEvaporators | enhancedSteamTurbines
  | methanation | coalByproductHandling | biomassCofiring | coalCleaningOrDrying
  | oxyFuelAndRelated | carbonCapture | fuelCells | otherCriteriaPollutantEquipment
  deriving DecidableEq, Repr

def k_items : List ListItem :=
  [.coalCleaningOrRefining, .fluidizedBedAndGasification, .ultraSupercriticalBoilers,
   .flueGasRecirculation, .syngasPurification, .enhancedHeatRecovery, .exhaustHeatRecoveryBoilers,
   .heatRecoverySteamGenerators, .superheatersAndEvaporators, .enhancedSteamTurbines,
   .methanation, .coalByproductHandling, .biomassCofiring, .coalCleaningOrDrying,
   .oxyFuelAndRelated, .carbonCapture, .fuelCells, .otherCriteriaPollutantEquipment]

#guard k_items.length == 18

/-- (l): the commission may remove an item on "compelling evidence" that it "does
not provide pollution control benefits". -/
def l_mayRemove (compellingEvidenceOfNoBenefit : Bool) : Bool := compellingEvidenceOfNoBenefit

#guard l_mayRemove true && !l_mayRemove false

/-- (k) with (l): must the item be on the list? (16) applies "if the United States
Environmental Protection Agency adopts a final rule or regulation regulating
carbon dioxide as a pollutant". -/
def k_mustBeListed (item : ListItem) (epaRegulatesCO2 removedUnderL : Bool) : Bool :=
  !removedUnderL && (item != .carbonCapture || epaRegulatesCO2)

/-- (k)(16): property that captures "carbon dioxide from an anthropogenic source
in this state that is geologically sequestered in this state". -/
def k16_property (capturesCO2 anthropogenicTexasSource sequesteredInTexas : Bool) : Bool :=
  capturesCO2 && anthropogenicTexasSource && sequesteredInTexas

#guard k_mustBeListed .heatRecoverySteamGenerators false false
#guard !k_mustBeListed .carbonCapture false false && k_mustBeListed .carbonCapture true false
#guard !k_mustBeListed .fuelCells true true
#guard !k16_property true true false

/-- (l): "at least once every three years". -/
def l_updateDue (lastUpdate : Day) : Day := plusYears lastUpdate 3

#guard l_updateDue (date 2025 6 1) == date 2028 6 1

/-- (m): for listed property the determination is due "not later than the 30th day
after the date of receipt of the information required by Subsections (c)(2) and
(3) and without regard to whether the information required by Subsection (c)(1)
has been submitted". -/
def m_informationIn (a : Application) : Bool := a.estimatedCost && a.purposeAndProportion

def m_lastDay (closed : Holidays) (received : Day) : Day := lastDay closed (received.plus 30)

#guard m_informationIn ⟨false, true, true, false⟩
#guard m_lastDay noHolidays (date 2026 3 2) == date 2026 4 1

/-- (m): the benefits statement of (c)(1) does not matter to the 30-day clock. -/
theorem m_ignores_benefits (a : Application) (b : Bool) :
    m_informationIn { a with anticipatedBenefits := b } = m_informationIn a := rfl

/-- (n): a member of the advisory committee. -/
inductive MemberKind where
  | industry | appraisalDistrict | taxingUnit | environmentalGroup
  /-- Not a representative of any of those, with substantial technical expertise. -/
  | technicalExpert
  deriving DecidableEq, Repr

structure Member where
  kind : MemberKind
  /-- Represents "a school district or junior college district in which property is
  located that is or previously was subject to an exemption under this section". -/
  affectedSchoolDistrict : Bool := false
  deriving DecidableEq, Repr

/-- (n): "At least one member of the advisory committee must be a representative of
a school district or junior college district". -/
def n_hasSchoolDistrictMember (members : List Member) : Bool :=
  members.any (·.affectedSchoolDistrict)

#guard n_hasSchoolDistrictMember [⟨.industry, false⟩, ⟨.taxingUnit, true⟩]
#guard !n_hasSchoolDistrictMember [⟨.industry, false⟩]

/-- (n), first sentence: "representatives of industry, appraisal districts, taxing
units, and environmental groups, as well as members who are not representatives
of any of those entities but have substantial technical expertise". **A choice:**
at least one of each; the plurals ask no particular number
(`CaseLaw.committeeNumbers`). -/
def n_hasRequiredKinds (members : List Member) : Bool :=
  [MemberKind.industry, .appraisalDistrict, .taxingUnit, .environmentalGroup,
    .technicalExpert].all fun k => members.any (·.kind == k)

/-- (n): the committee's composition, both sentences. -/
def n_committeeProper (members : List Member) : Bool :=
  n_hasRequiredKinds members && n_hasSchoolDistrictMember members

def exCommittee : List Member :=
  [⟨.industry, false⟩, ⟨.appraisalDistrict, false⟩, ⟨.taxingUnit, true⟩,
   ⟨.environmentalGroup, false⟩, ⟨.technicalExpert, false⟩]

#guard n_committeeProper exCommittee
#guard !n_committeeProper [⟨.taxingUnit, true⟩]
#guard !n_committeeProper (exCommittee.filter (·.kind != .technicalExpert))
#guard n_hasRequiredKinds (exCommittee.map fun m => { m with affectedSchoolDistrict := false })
#guard !n_committeeProper (exCommittee.map fun m => { m with affectedSchoolDistrict := false })

end S1131

/-! ## § 23.1241: a dealer's heavy equipment inventory -/

namespace S231241

/-- (a)(6): the uses named. -/
inductive IntendedUse where
  | agricultural | construction | industrial | maritime | mining | forestry | other
  deriving DecidableEq, Repr

structure Machine where
  /-- "self-propelled, self-powered, or pull-type equipment, including farm
  equipment or a diesel engine". -/
  selfPropelledPoweredOrPullType : Bool
  pounds : Nat
  intendedUse : IntendedUse
  /-- (A): a motor vehicle "required by ... Chapter 501, Transportation Code, to be
  titled". -/
  motorVehicleMustBeTitled : Bool := false
  /-- (B): or "Chapter 502 ... to be registered". -/
  motorVehicleMustBeRegistered : Bool := false
  deriving DecidableEq, Repr

/-- (a)(6), "Heavy equipment": "weighs at least 1,500 pounds". -/
def a6_heavyEquipment (m : Machine) : Bool :=
  m.selfPropelledPoweredOrPullType && decide (1500 ≤ m.pounds) && m.intendedUse != .other
    && !(m.motorVehicleMustBeTitled || m.motorVehicleMustBeRegistered)

#guard a6_heavyEquipment ⟨true, 1500, .mining, false, false⟩
#guard !a6_heavyEquipment ⟨true, 1499, .mining, false, false⟩
#guard !a6_heavyEquipment ⟨true, 20000, .construction, false, true⟩
#guard !a6_heavyEquipment ⟨false, 20000, .construction, false, false⟩

structure Business where
  /-- "engaged in the business in this state of selling, leasing, or renting heavy
  equipment". -/
  sellsLeasesOrRentsHeavyEquipment : Bool
  /-- "a bank, savings bank, savings and loan association, credit union, or other
  finance company". -/
  financeCompany : Bool := false
  /-- Renders the inventory for this tax year by a rendition statement or property
  report under Chapter 22. -/
  rendersUnderChapter22 : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1), "Dealer", for a tax year. -/
def a1_dealer (b : Business) : Bool :=
  b.sellsLeasesOrRentsHeavyEquipment && !b.financeCompany && !b.rendersUnderChapter22

#guard a1_dealer ⟨true, false, false⟩ && !a1_dealer ⟨true, true, false⟩
#guard !a1_dealer ⟨true, false, true⟩

/-- (a)(2), "Dealer's heavy equipment inventory": "all items of heavy equipment
that a dealer holds for sale, lease, or rent in this state during a 12-month
period." -/
def a2_inInventory (m : Machine) (heldForSaleLeaseOrRentInTexas : Bool) : Bool :=
  a6_heavyEquipment m && heldForSaleLeaseOrRentInTexas

#guard !a2_inInventory ⟨true, 9000, .forestry, false, false⟩ false

/-- The terms of a financed sale. -/
structure Finance where
  atRetail : Bool
  dealerFinances : Bool
  dealerSoleLender : Bool
  dealerKeepsExclusiveEnforcement : Bool
  deriving DecidableEq, Repr

/-- (a)(3), "Dealer-financed sale". -/
def a3_dealerFinanced (f : Finance) : Bool :=
  f.atRetail && f.dealerFinances && f.dealerSoleLender && f.dealerKeepsExclusiveEnforcement

#guard a3_dealerFinanced ⟨true, true, true, true⟩ && !a3_dealerFinanced ⟨true, true, false, true⟩

/-- (a)(4), "Declaration": the comptroller's declaration form. Its contents are at
(f). -/
def a4_declaration (comptrollerDeclarationForm : Bool) : Bool := comptrollerDeclarationForm

#guard a4_declaration true && !a4_declaration false

/-- What one transaction from the inventory is. -/
inductive Deal where
  | sale (price : Cents) (financing : Option Finance)
  /-- A lease or rental: "the total amount of the lease or rental payments", and
  the payments "received" in the 12-month period in question, which for a longer
  lease are fewer. -/
  | leaseOrRental (total received : Cents)
  deriving DecidableEq, Repr

structure Txn where
  item : Nat
  buyer : Nat
  buyerIsDealer : Bool := false
  deal : Deal
  deriving DecidableEq, Repr

def isSale (t : Txn) : Bool :=
  match t.deal with
  | .sale .. => true
  | .leaseOrRental .. => false

/-- (a)(7), "Sales price": money paid or to be paid for the purchase, or for a lease
or rental "the total amount of the lease or rental payments". -/
def a7_salesPrice (t : Txn) : Cents :=
  match t.deal with
  | .sale p _ => p
  | .leaseOrRental total _ => total

/-- What one transaction puts into (a)(9): the sales price of a sale, or the lease
and rental payments received in the period. -/
def a9_amount (t : Txn) : Cents :=
  match t.deal with
  | .sale p _ => p
  | .leaseOrRental _ received => received

#guard a7_salesPrice ⟨1, 10, false, .leaseOrRental 36_000_00 12_000_00⟩ == 36_000_00
#guard a9_amount ⟨1, 10, false, .leaseOrRental 36_000_00 12_000_00⟩ == 12_000_00

def isDealerFinancedSale (t : Txn) : Bool :=
  match t.deal with
  | .sale _ (some f) => a3_dealerFinanced f
  | _ => false

/-- (a)(5), "Fleet transaction": "the sale of five or more items of heavy equipment
from a dealer's heavy equipment inventory to the same person in one calendar
year". `year` is the dealer's transactions of one calendar year. The five are
items, so an item sold to the same buyer again is counted once. -/
def a5_fleet (year : List Txn) (buyer : Nat) : Bool :=
  decide (5 ≤ ((year.filter fun t => isSale t && t.buyer == buyer).map (·.item)).eraseDups.length)

#guard a5_fleet ((List.range 5).map fun i => ⟨i, 7, false, .sale 30_00 none⟩) 7
#guard !a5_fleet (List.replicate 5 ⟨1, 7, false, .sale 120_00 none⟩) 7

/-- (a)(8), "Subsequent sale": a dealer-financed sale of an item already "the subject
of a dealer-financed sale from the same dealer's heavy equipment inventory in the
same calendar year". "The term does not include a rental or lease". `earlier` is
the year's transactions before this one. -/
def a8_subsequent (earlier : List Txn) (t : Txn) : Bool :=
  isDealerFinancedSale t && earlier.any fun u => u.item == t.item && isDealerFinancedSale u

/-- (a)(9), "Total annual sales": sales prices of the sales, plus lease and rental
payments received. -/
def a9_totalAnnualSales (year : List Txn) : Cents := (year.map a9_amount).sum

/-- The lease and rental payments received for an item. -/
def leasePaymentsFor (ts : List Txn) (item : Nat) : Cents :=
  ((ts.filter fun u => u.item == item && !isSale u).map a9_amount).sum

/-- (b-1): "the sales price of an item of heavy equipment that is sold during the
preceding tax year after being leased or rented for a portion of that same tax
year is considered to be the sum of the sales price of the item plus the total
lease and rental payments received for the item in the preceding tax year." Folded
into the first sale after the lease. -/
def b1_salesPrice (year earlier : List Txn) (t : Txn) : Cents :=
  if isSale t && earlier.any (fun u => u.item == t.item && !isSale u)
      && !earlier.any (fun u => u.item == t.item && isSale u) then
    a7_salesPrice t + leasePaymentsFor year t.item
  else a7_salesPrice t

/-- (b): is the sale one of the "sales to dealers, fleet transactions, and
subsequent sales"? Each is taken out once, however many ways it qualifies.
**A choice:** a lease or rental to a dealer is not among the "sales to dealers"
and stays in (`CaseLaw.leasesToDealersDeducted`). -/
def b_excludedSale (year earlier : List Txn) (t : Txn) : Bool :=
  isSale t && (t.buyerIsDealer || a5_fleet year t.buyer || a8_subsequent earlier t)

/-- The amount (b) takes out, going through the year in order. -/
def b_deducted (year : List Txn) : List Txn → List Txn → Cents
  | _, [] => 0
  | earlier, t :: ts =>
    (if b_excludedSale year earlier t then b1_salesPrice year earlier t else 0)
      + b_deducted year (earlier ++ [t]) ts

/-- (b): "total annual sales, less sales to dealers, fleet transactions, and
subsequent sales, for the 12-month period corresponding to the preceding tax year,
divided by 12." Rounded down to the cent. **A choice:** lease payments folded into
a sale price by (b-1) are counted once, not again under (a)(9)(B)
(`CaseLaw.leasedThenSoldCountedOnce`). -/
def b_marketValue (year : List Txn) : Cents :=
  (a9_totalAnnualSales year - b_deducted year [] year) / 12

/-- What (b-1) adds on top of the sale prices, going through the year in order. -/
def b1_folded (year : List Txn) : List Txn → List Txn → Cents
  | _, [] => 0
  | earlier, t :: ts =>
    (b1_salesPrice year earlier t - a7_salesPrice t) + b1_folded year (earlier ++ [t]) ts

/-- The other reading of (b-1): the deemed sales price is added to the lease
payments already in total annual sales. -/
def b_marketValueCountingTwice (year : List Txn) : Cents :=
  (a9_totalAnnualSales year + b1_folded year [] year - b_deducted year [] year) / 12

def exLeaseThenSale : List Txn :=
  [⟨1, 10, false, .leaseOrRental 12_000_00 12_000_00⟩, ⟨1, 11, false, .sale 48_000_00 none⟩]

#guard b_marketValue exLeaseThenSale == 5_000_00
#guard b_marketValueCountingTwice exLeaseThenSale == 6_000_00

/-- (b-1): the two readings give two values for one year. -/
theorem b1_two_answers :
    b_marketValue exLeaseThenSale ≠ b_marketValueCountingTwice exLeaseThenSale := by decide

def exFin : Finance := ⟨true, true, true, true⟩

-- A sale to a dealer is taken out; a lease to a dealer is not.
#guard b_marketValue [⟨1, 10, true, .sale 120_00 none⟩, ⟨2, 10, true, .leaseOrRental 240_00 240_00⟩] == 20_00
-- A second dealer-financed sale of the item in the year is taken out.
#guard b_marketValue [⟨1, 10, false, .sale 120_00 (some exFin)⟩,
  ⟨1, 11, false, .sale 240_00 (some exFin)⟩] == 10_00
-- Four sales to one person stay in; five are a fleet transaction and all go.
#guard b_marketValue ((List.range 4).map fun i => ⟨i, 7, false, .sale 30_00 none⟩) == 10_00
#guard b_marketValue ((List.range 5).map fun i => ⟨i, 7, false, .sale 30_00 none⟩) == 0
-- One item sold to one person five times is no fleet transaction.
#guard b_marketValue (List.replicate 5 ⟨1, 7, false, .sale 120_00 none⟩) == 50_00
-- A 36-month lease with $12,000 received in the year counts $12,000, not $36,000.
#guard b_marketValue [⟨1, 10, false, .leaseOrRental 36_000_00 12_000_00⟩] == 1_000_00

/-- (b) and (c): a dealer who "was not a dealer on January 1 of the preceding tax
year" gets the chief appraiser's estimate, extrapolated from sales data if any. -/
def c_marketValue (dealerOnPrecedingJan1 : Bool) (year : List Txn)
    (chiefAppraiserEstimate : Cents) : Cents :=
  if dealerOnPrecedingJan1 then b_marketValue year else chiefAppraiserEstimate

#guard c_marketValue false exLeaseThenSale 9_00 == 9_00
#guard c_marketValue true exLeaseThenSale 9_00 == 5_000_00

/-- Which rule appraises a dealer's personal property (d). -/
inductive Method where
  | s23_1241
  | s23_12
  | otherProvisions
  deriving DecidableEq, Repr

/-- (d): other personal property "is appraised as provided by the other sections";
where the inventory sales "are made predominately to other dealers" the inventory
is appraised under § 23.12. -/
def d_method (isHeavyEquipmentInventory predominatelyToDealers : Bool) : Method :=
  if !isHeavyEquipmentInventory then .otherProvisions
  else if predominatelyToDealers then .s23_12 else .s23_1241

#guard d_method true true == .s23_12 && d_method false true == .otherProvisions

/-- (e): presumed an owner of the inventory on January 1 if in the preceding
calendar year the dealer "sold, leased, or rented an item of heavy equipment to a
person other than a dealer". -/
def e_presumedOwner (precedingYear : List Txn) : Bool :=
  precedingYear.any (!·.buyerIsDealer)

/-- What is offered against the presumption. -/
inductive Rebuttal where
  | noneOnHandJanuary1
  | other (persuades : Bool)
  deriving DecidableEq, Repr

/-- (e), second sentence: "The presumption is not rebutted by the fact that a dealer
has no item of heavy equipment physically on hand". Does the presumption stand?
`false` does not say the dealer is not the owner: without the presumption,
ownership is left to proof. -/
def e_presumptionStands (presumed : Bool) : Rebuttal → Bool
  | .noneOnHandJanuary1 => presumed
  | .other persuades => presumed && !persuades

#guard e_presumedOwner exLeaseThenSale && !e_presumedOwner [⟨1, 10, true, .sale 1 none⟩]
#guard e_presumptionStands true .noneOnHandJanuary1
#guard !e_presumptionStands true (.other true) && e_presumptionStands true (.other false)

/-- (f): the last day to file the declaration, "not later than February 1 of each
year, or, in the case of a dealer who was not in business on January 1, not later
than 30 days after commencement of business". § 1.06 applies. -/
def f_lastDay (closed : Holidays) (year : Nat) (inBusinessJanuary1 : Bool) (commenced : Day) :
    Day :=
  lastDay closed (if inBusinessJanuary1 then date year 2 1 else commenced.plus 30)

-- February 1, 2026 is a Sunday.
#guard f_lastDay noHolidays 2026 true (date 2000 1 1) == date 2026 2 2
#guard f_lastDay noHolidays 2026 false (date 2026 3 3) == date 2026 4 2

/-- (f) "Except as provided by Section 23.1242(k)": one who "agrees to pay current
year heavy equipment inventory taxes ... is not required to file a declaration
until the year following the acquisition." -/
def f_required (agreedToPayUnder1242k : Bool) (acquisitionYear year : Nat) : Bool :=
  !(agreedToPayUnder1242k && decide (year ≤ acquisitionYear))

#guard !f_required true 2026 2026 && f_required true 2026 2027 && f_required false 2026 2026

/-- (f)(1)–(3): what a sufficient declaration sets forth. -/
structure DeclarationContents where
  nameAndAddressOfEachLocation : Bool
  statesOwnsInventory : Bool
  marketValueUnderB : Bool
  deriving DecidableEq, Repr

def f_sufficient (d : DeclarationContents) : Bool :=
  d.nameAndAddressOfEachLocation && d.statesOwnsInventory && d.marketValueUnderB

#guard f_sufficient ⟨true, true, true⟩ && !f_sufficient ⟨true, true, false⟩

/-- (f): filed "with the chief appraiser" and a copy "with the collector", on
time. -/
def f_timely (closed : Holidays) (year : Nat) (inBusinessJanuary1 : Bool) (commenced : Day)
    (withChiefAppraiser copyWithCollector : Day) : Bool :=
  let last := f_lastDay closed year inBusinessJanuary1 commenced
  decide (withChiefAppraiser ≤ last) && decide (copyWithCollector ≤ last)

#guard f_timely noHolidays 2026 true (date 2000 1 1) (date 2026 2 2) (date 2026 1 30)
#guard !f_timely noHolidays 2026 true (date 2000 1 1) (date 2026 2 2) (date 2026 2 3)

/-- (g): the chief appraiser's request to examine books and records. -/
structure Request where
  inWriting : Bool
  /-- "delivered personally to the custodian of the records at a location at which
  the dealer conducts business". -/
  deliveredToCustodianAtBusiness : Bool
  delivered : Day
  responseDue : Day
  statesRightToJudicialRelief : Bool
  deriving DecidableEq, Repr

/-- (g): "a period of not less than 15 days". -/
def g_validRequest (r : Request) : Bool :=
  r.inWriting && r.deliveredToCustodianAtBusiness && decide (r.delivered.plus 15 ≤ r.responseDue)
    && r.statesRightToJudicialRelief

#guard g_validRequest ⟨true, true, date 2026 3 1, date 2026 3 16, true⟩
#guard !g_validRequest ⟨true, true, date 2026 3 1, date 2026 3 15, true⟩

/-- Records asked for (g). -/
inductive Records where
  /-- (g)(1): whether §§ 23.1241 and 23.1242 apply to the person. -/
  | applicability
  /-- (g)(2): sales records, to substantiate the declaration filed. -/
  | salesForDeclaration
  | other
  deriving DecidableEq, Repr

def g_mayExamine (r : Request) (what : Records) : Bool := g_validRequest r && what != .other

#guard !g_mayExamine ⟨true, true, date 2026 3 1, date 2026 3 16, true⟩ .other

/-- (j): the number of months "or part of a month" after the due day up to the
filing day. **A choice:** months are counted from the due date, not as calendar
months (`CaseLaw.penaltyMonthsCalendar`). -/
def j_months (due filed : Day) : Nat :=
  ((List.range (daysBetween due filed / 28 + 1)).filter
    fun k => decide (plusMonths due k < filed)).length

/-- The calendar-month reading: each calendar month that has a day late. -/
def j_calendarMonths (due filed : Day) : Nat :=
  if filed ≤ due then 0
  else (Date.ofDay filed).monthIndex - (Date.ofDay (due.plus 1)).monthIndex + 1

/-- (j): "A penalty forfeited under this subsection is $1,000 for each month or part
of a month in which a declaration is not filed or timely filed after it is due."
`filed` is the day of filing, or the day counted to if none has been. -/
def j_penalty (due filed : Day) : Cents := 1000_00 * j_months due filed

#guard j_penalty (date 2026 2 2) (date 2026 2 2) == 0
#guard j_penalty (date 2026 2 2) (date 2026 2 3) == 1000_00
#guard j_penalty (date 2026 2 2) (date 2026 3 2) == 1000_00
#guard j_penalty (date 2026 2 2) (date 2026 3 3) == 2000_00
#guard j_penalty (date 2027 2 1) (date 2028 2 1) == 12_000_00

/-- (j): the two readings of "month" give two penalties. -/
theorem j_two_answers :
    j_months (date 2026 2 2) (date 2026 3 2) = 1 ∧
      j_calendarMonths (date 2026 2 2) (date 2026 3 2) = 2 := by decide

/-- Who collects the penalty of (j), and in whose name. -/
inductive Collector where
  | chiefAppraiser
  /-- The district, criminal district, or county attorney. -/
  | prosecutor
  | other
  deriving DecidableEq, Repr

inductive InNameOf where
  | collector | chiefAppraiser
  deriving DecidableEq, Repr

def j_collectsInNameOf : Collector → Option InNameOf
  | .chiefAppraiser => some .chiefAppraiser
  | .prosecutor => some .collector
  | .other => none

/-- (j): venue is "in the county in which the violation occurred or in the county in
which the owner maintains the owner's principal place of business or residence". -/
def j_venue (county violationCounty ownerPrincipalCounty : String) : Bool :=
  county == violationCounty || county == ownerPrincipalCounty

/-- (j): the court "may award attorney's fees" to one of the named officials who
prevails. -/
def j_mayAwardFees (who : Collector) (prevails : Bool) : Bool := who != .other && prevails

/-- (j): "A tax lien attaches to the dealer's business personal property to secure
payment of the penalty." -/
def j_lienSecures (penalty : Cents) (businessPersonalProperty : Bool) : Bool :=
  decide (0 < penalty) && businessPersonalProperty

#guard j_collectsInNameOf .prosecutor == some .collector
#guard j_venue "Harris" "Bexar" "Harris" && !j_venue "Travis" "Bexar" "Harris"
#guard !j_mayAwardFees .other true && j_mayAwardFees .prosecutor true
#guard j_lienSecures 1000_00 true && !j_lienSecures 0 true

end S231241

/-! ## § 34.04: claims for excess proceeds -/

namespace S3404

/-- (a): "A person, including a taxing unit and the Title IV-D agency, may file a
petition in the court that ordered the seizure or sale". "The petition must be
filed before the second anniversary of the date of the sale". § 1.06 applies. -/
def a_lastDay (closed : Holidays) (sale : Day) : Day := lastDayBefore closed (plusYears sale 2)

structure Petition where
  inCourtThatOrderedSale : Bool := true
  filed : Day
  /-- Filed under the cause number of the underlying suit, not as an original suit.
  Either is allowed. -/
  underOriginalCause : Bool := true
  deriving DecidableEq, Repr

def a_timely (closed : Holidays) (sale : Day) (p : Petition) : Bool :=
  p.inCourtThatOrderedSale && decide (p.filed ≤ a_lastDay closed sale)

#guard a_timely noHolidays (date 2025 3 4) { filed := date 2027 3 3 }
#guard !a_timely noHolidays (date 2025 3 4) { filed := date 2027 3 4 }
-- A leap-day sale: the second anniversary is February 28, so the 27th is the last day before it,
-- and February 27, 2026 is a Friday.
#guard a_lastDay noHolidays (date 2024 2 29) == date 2026 2 27

/-- (a), last sentence: the petition need not be an original suit. -/
theorem a_either_cause_number (closed : Holidays) (sale : Day) (p : Petition) (b : Bool) :
    a_timely closed sale { p with underOriginalCause := b } = a_timely closed sale p := rfl

/-- (b): a copy "shall be served, in the manner prescribed by Rule 21a ..., on all
parties to the underlying action not later than the 20th day before the date set
for a hearing". § 1.06 applies. -/
def b_lastDay (closed : Holidays) (hearing : Day) : Day := lastDay closed (hearing.minus 20)

def b_served (closed : Holidays) (hearing served : Day) (onAllParties byRule21a : Bool) : Bool :=
  onAllParties && byRule21a && decide (served ≤ b_lastDay closed hearing)

#guard b_served noHolidays (date 2026 6 30) (date 2026 6 10) true true
#guard !b_served noHolidays (date 2026 6 30) (date 2026 6 11) true true
#guard !b_served noHolidays (date 2026 6 30) (date 2026 6 1) false true

/-- (c)(5): a former owner. -/
structure FormerOwner where
  /-- (A): "was a defendant in the judgment". -/
  wasDefendant : Bool := false
  /-- (B): the degree, by consanguinity or affinity, of relation "to a former owner
  that was a defendant". -/
  degreeToDefendantOwner : Option Nat := none
  /-- (C): "acquired by will or intestate succession the interest in the property of
  a former owner that was a defendant". -/
  tookByWillOrIntestacy : Bool := false
  /-- The day the deed by which this owner acquired the interest was recorded. -/
  deedRecorded : Option Day := none
  deriving DecidableEq, Repr

/-- (c)(5)(B): "related within the third degree". -/
def c5B (f : FormerOwner) : Bool :=
  match f.degreeToDefendantOwner with
  | some n => decide (n ≤ 3)
  | none => false

def c5_qualifies (f : FormerOwner) : Bool := f.wasDefendant || c5B f || f.tookByWillOrIntestacy

/-- (c-1), second sentence: acquired after the judgment "if the deed by which the
former owner acquired the interest was recorded ... after the date of the
judgment". -/
def c1_acquiredAfter (judgment : Day) (f : FormerOwner) : Bool :=
  match f.deedRecorded with
  | some r => decide (judgment < r)
  | none => false

/-- (c-1): "Except as provided by Subsections (c)(5)(B) and (C), a former owner of
the property that acquired an interest in the property after the date of the
judgment may not establish a claim". -/
def c1_barred (judgment : Day) (f : FormerOwner) : Bool :=
  !(c5B f || f.tookByWillOrIntestacy) && c1_acquiredAfter judgment f

def c_formerOwnerEligible (judgment : Day) (f : FormerOwner) : Bool :=
  c5_qualifies f && !c1_barred judgment f

#guard c_formerOwnerEligible (date 2025 5 1) { wasDefendant := true, deedRecorded := some (date 2025 5 1) }
#guard !c_formerOwnerEligible (date 2025 5 1) { wasDefendant := true, deedRecorded := some (date 2025 5 2) }
#guard c_formerOwnerEligible (date 2025 5 1) { degreeToDefendantOwner := some 3, deedRecorded := some (date 2025 6 1) }
#guard !c_formerOwnerEligible (date 2025 5 1) { degreeToDefendantOwner := some 4 }
#guard c_formerOwnerEligible (date 2025 5 1) { tookByWillOrIntestacy := true }
#guard !c_formerOwnerEligible (date 2025 5 1) {}

/-- (c-1) bars no relative within the third degree and no heir or devisee, whenever
the deed was recorded. -/
theorem c1_spares_B_and_C (judgment : Day) (f : FormerOwner)
    (h : c5B f = true ∨ f.tookByWillOrIntestacy = true) : c1_barred judgment f = false := by
  rcases h with h | h <;> simp [c1_barred, h]

/-- Who claims. -/
inductive Claimant where
  /-- (c)(1) -/
  | purchaser (saleAdjudgedVoid prevailedUnder34_07d finalJudgment : Bool)
  /-- (c)(2): taxes, penalties or interest due or delinquent after the date of the
  judgment, or omitted from it "by accident or mistake". -/
  | unitLaterTaxes (becameDueAfterJudgment omittedByAccidentOrMistake : Bool)
  /-- (c)(3): "any other lienholder, consensual or otherwise". -/
  | lienholder (hasLien : Bool)
  /-- (c)(4): amounts adjudged due that the sale proceeds did not satisfy. -/
  | unitUnsatisfiedJudgment (unsatisfied : Bool)
  | formerOwner (f : FormerOwner)
  | other
  deriving DecidableEq, Repr

/-- (c): the priority class a claimant falls in, 1 first; `none` if in no class. -/
def c_priority (judgment : Day) : Claimant → Option Nat
  | .purchaser void prevailed final => if void && prevailed && final then some 1 else none
  | .unitLaterTaxes later omitted => if later || omitted then some 2 else none
  | .lienholder lien => if lien then some 3 else none
  | .unitUnsatisfiedJudgment u => if u then some 4 else none
  | .formerOwner f => if c_formerOwnerEligible judgment f then some 5 else none
  | .other => none

#guard c_priority (date 2025 5 1) (.purchaser true true true) == some 1
#guard c_priority (date 2025 5 1) (.purchaser true true false) == none
#guard c_priority (date 2025 5 1) (.unitLaterTaxes false true) == some 2
#guard c_priority (date 2025 5 1) .other == none

structure Claim where
  who : Claimant
  /-- The amount claimed: for a former owner, the amount that answers to the
  owner's interest, "as the interest of each may appear". -/
  amount : Cents
  /-- (c): only "each party that establishes its claim" is paid. -/
  established : Bool := true
  deriving DecidableEq, Repr

/-- Pay claims in the order given while money lasts. -/
def payInOrder : Cents → List Claim → List (Claim × Cents)
  | _, [] => []
  | left, c :: cs => (c, min c.amount left) :: payInOrder (left - min c.amount left) cs

/-- (c): the established claims of one priority class, in the order given. -/
def c_class (judgment : Day) (claims : List Claim) (p : Nat) : List Claim :=
  claims.filter fun c => c.established && c_priority judgment c.who == some p

/-- (c): one class paid out of what is left. Lienholders (3) are paid "in
accordance with the priorities established by applicable law", taken as the
order given. Former owners (5) take "as the interest of each may appear".
**A choice:** when the money runs short, former owners and the taxing units of
(2) or of (4) share it in proportion to their amounts, rounded down to the cent
(`CaseLaw.sameClassShortfall`). -/
def c_payClass (p : Nat) (left : Cents) (cs : List Claim) : List (Claim × Cents) :=
  if p = 3 then payInOrder left cs
  else if (cs.map (·.amount)).sum ≤ left then cs.map fun c => (c, c.amount)
  else cs.map fun c => (c, c.amount * left / (cs.map (·.amount)).sum)

/-- The classes in turn. A class takes up to the total of its claims, so nothing
reaches a lower class while a higher one is short. -/
def c_payClasses (judgment : Day) (claims : List Claim) :
    List Nat → Cents → List (Claim × Cents)
  | [], _ => []
  | p :: ps, left =>
    c_payClass p left (c_class judgment claims p)
      ++ c_payClasses judgment claims ps (left - ((c_class judgment claims p).map (·.amount)).sum)

def c_distribute (judgment : Day) (excess : Cents) (claims : List Claim) : List (Claim × Cents) :=
  c_payClasses judgment claims [1, 2, 3, 4, 5] excess

def exOwner : Claim := { who := .formerOwner { wasDefendant := true }, amount := 900_00 }
def exLien : Claim := { who := .lienholder true, amount := 700_00 }
def exUnit : Claim := { who := .unitLaterTaxes true false, amount := 200_00 }

#guard (c_distribute (date 2025 5 1) 1000_00 [exOwner, exLien, exUnit]).map (·.2) ==
  [200_00, 700_00, 100_00]
#guard (c_distribute (date 2025 5 1) 1000_00 [exOwner, { exLien with established := false }]).map
  (·.2) == [900_00]
-- Two co-owners with equal interests share what the lien leaves, in either order.
#guard (c_distribute (date 2025 5 1) 1000_00
  [exLien, { exOwner with amount := 500_00 }, { exOwner with amount := 500_00 }]).map (·.2) ==
  [700_00, 150_00, 150_00]
#guard (c_distribute (date 2025 5 1) 300_00
  [{ exUnit with amount := 400_00 }, exUnit, exLien]).map (·.2) == [200_00, 100_00, 0]

/-- Paying in order gives out no more than is there, nor than is claimed. -/
theorem payInOrder_total_le (left : Cents) (cs : List Claim) :
    ((payInOrder left cs).map (·.2)).sum ≤ left ∧
      ((payInOrder left cs).map (·.2)).sum ≤ (cs.map (·.amount)).sum := by
  induction cs generalizing left with
  | nil => exact ⟨Nat.zero_le _, Nat.zero_le _⟩
  | cons c cs ih =>
    simp only [payInOrder, List.map_cons, List.sum_cons]
    have rest := ih (left - min c.amount left)
    have first := Nat.min_le_right c.amount left
    have claimed := Nat.min_le_left c.amount left
    exact ⟨Nat.le_trans (Nat.add_le_add_left rest.1 _) (Nat.le_of_eq (Nat.add_sub_cancel' first)),
      Nat.add_le_add claimed rest.2⟩

/-- Shares rounded down add to no more than the whole rounded down. -/
theorem shares_sum_le (left total : Nat) (cs : List Claim) :
    (cs.map fun c => c.amount * left / total).sum ≤ (cs.map (·.amount)).sum * left / total := by
  induction cs with
  | nil => exact Nat.zero_le _
  | cons c cs ih =>
    simp only [List.map_cons, List.sum_cons]
    refine Nat.le_trans (Nat.add_le_add_left ih _) ?_
    rcases Nat.eq_zero_or_pos total with h | h
    · simp [h]
    · rw [Nat.le_div_iff_mul_le h, Nat.add_mul, Nat.add_mul]
      exact Nat.add_le_add (Nat.div_mul_le_self _ _) (Nat.div_mul_le_self _ _)

/-- A class is paid no more than is left, nor than it claims. -/
theorem c_payClass_total_le (p : Nat) (left : Cents) (cs : List Claim) :
    ((c_payClass p left cs).map (·.2)).sum ≤ left ∧
      ((c_payClass p left cs).map (·.2)).sum ≤ (cs.map (·.amount)).sum := by
  unfold c_payClass
  split
  · exact payInOrder_total_le _ _
  · split
    · rename_i h
      simp only [List.map_map, Function.comp_def]
      exact ⟨h, Nat.le_refl _⟩
    · rename_i h
      simp only [List.map_map, Function.comp_def]
      have short : left < (cs.map (·.amount)).sum := Nat.lt_of_not_le h
      have shares := shares_sum_le left (cs.map (·.amount)).sum cs
      rw [Nat.mul_div_cancel_left left (Nat.lt_of_le_of_lt (Nat.zero_le _) short)] at shares
      exact ⟨shares, Nat.le_trans shares (Nat.le_of_lt short)⟩

theorem c_payClasses_total_le (judgment : Day) (claims : List Claim) (ps : List Nat)
    (left : Cents) : ((c_payClasses judgment claims ps left).map (·.2)).sum ≤ left := by
  induction ps generalizing left with
  | nil => exact Nat.zero_le _
  | cons p ps ih =>
    simp only [c_payClasses, List.map_append, List.sum_append]
    have now := c_payClass_total_le p left (c_class judgment claims p)
    have rest := ih (left - ((c_class judgment claims p).map (·.amount)).sum)
    rcases Nat.le_total ((c_class judgment claims p).map (·.amount)).sum left with h | h
    · exact Nat.le_trans (Nat.add_le_add now.2 rest) (Nat.le_of_eq (Nat.add_sub_cancel' h))
    · rw [Nat.sub_eq_zero_of_le h] at rest ⊢
      exact Nat.le_trans (Nat.add_le_add_left rest _) now.1

/-- No more is paid out than was there. -/
theorem c_total_le (judgment : Day) (excess : Cents) (claims : List Claim) :
    ((c_distribute judgment excess claims).map (·.2)).sum ≤ excess :=
  c_payClasses_total_le _ _ _ _

/-- (d): "Interest or costs may not be allowed under this section." **A choice:**
it bars an award of interest on the proceeds or of costs, not interest that is
part of a debt (c)(2)–(4) ranks (`CaseLaw.interestWithinClaim`). -/
def d_allowedOnTopOfClaim (_interestOrCosts : Cents) : Cents := 0

#guard d_allowedOnTopOfClaim 50_00 == 0

/-- (e): "An order under this section directing that all or part of the excess
proceeds be paid to a party is appealable." -/
def e_appealable (directsPayment : Bool) : Bool := directsPayment

#guard e_appealable true && !e_appealable false

/-- (f)(5)(A)–(I): the sworn statement. -/
structure SwornStatement where
  voluntary : Bool
  /-- (B): the date, "and that the date was not earlier than the 36th day". -/
  dateNotBefore36th : Bool
  receivedClerksNotice : Bool
  natureAndAmountOfConsideration : Bool
  circumstancesInRegistry : Bool
  amountOfClaim : Bool
  noOtherAssignments : Bool
  knowsMayRetainCounsel : Bool
  /-- (I): paid in full that day, at least 80 percent. -/
  paidInFullAtLeast80 : Bool
  deriving DecidableEq, Repr

def f5_complete (s : SwornStatement) : Bool :=
  s.voluntary && s.dateNotBefore36th && s.receivedClerksNotice && s.natureAndAmountOfConsideration
    && s.circumstancesInRegistry && s.amountOfClaim && s.noOtherAssignments
    && s.knowsMayRetainCounsel && s.paidInFullAtLeast80

def exSworn : SwornStatement := ⟨true, true, true, true, true, true, true, true, true⟩

/-- An assignment or transfer of an owner's claim. -/
structure Assignment where
  taken : Day
  inWriting : Bool := true
  signed : Bool := true
  /-- (3): the result "of an in-person or telephone solicitation". -/
  solicitedInPersonOrByPhone : Bool := false
  /-- The day the consideration was paid, and how much. -/
  paidOn : Day
  paid : Cents
  /-- "the amount of the assignor's or transferor's claim". -/
  claim : Cents
  sworn : SwornStatement := exSworn
  deriving DecidableEq, Repr

/-- (f)(1): "on or after the 36th day after the date the excess proceeds are
deposited in the registry of the court". (f)(2)–(5). -/
def f_mayTake (deposited : Day) (a : Assignment) : Bool :=
  decide (deposited.plus 36 ≤ a.taken) && a.inWriting && a.signed && !a.solicitedInPersonOrByPhone
    && decide (a.paidOn = a.taken) && decide (a.claim * 80 ≤ a.paid * 100) && f5_complete a.sworn

def exAssignment : Assignment :=
  { taken := date 2026 4 6, paidOn := date 2026 4 6, paid := 800_00, claim := 1000_00 }

#guard f_mayTake (date 2026 3 1) exAssignment
#guard !f_mayTake (date 2026 3 2) exAssignment
#guard !f_mayTake (date 2026 3 1) { exAssignment with paid := 799_99 }
#guard !f_mayTake (date 2026 3 1) { exAssignment with paidOn := date 2026 4 7 }
#guard !f_mayTake (date 2026 3 1) { exAssignment with solicitedInPersonOrByPhone := true }

/-- (g): what a noncomplying assignee or transferee owes the assignor. -/
structure Liability where
  amount : Cents
  /-- "attorney's fees and expenses". -/
  feesAndExpenses : Bool
  deriving DecidableEq, Repr

/-- (g): one "who obtains excess proceeds without complying" owes the amount
obtained plus fees and expenses; one "who attempts to obtain" them owes fees and
expenses. -/
def g_liability (complied attempted : Bool) (obtained : Cents) : Liability :=
  if complied then ⟨0, false⟩
  else if 0 < obtained then ⟨obtained, true⟩
  else ⟨0, attempted⟩

#guard g_liability false true 500_00 == ⟨500_00, true⟩
#guard g_liability false true 0 == ⟨0, true⟩
#guard g_liability true true 500_00 == ⟨0, false⟩

/-- (h): what an assignee or transferee brings. -/
structure HearingProof where
  copyAttached : Bool
  originalAssignmentProduced : Bool
  originalAssignmentLost : Bool := false
  /-- Every original of evidence verifying the payment that still exists is at
  the hearing (also true where none exists, as for cash without a receipt). -/
  existingPaymentOriginalsProduced : Bool
  /-- "the original of any evidence of the payment is lost". -/
  originalPaymentEvidenceLost : Bool := false
  paidInCash : Bool := false
  assignorTestifies : Bool := false
  deriving DecidableEq, Repr

/-- (h): the original assignment, or, if lost, the assignor's presence; "the original
of any evidence" of payment; and, "If the original of any evidence of the payment
is lost or if the payment was in cash", the assignor's presence too.
**A choice:** the testimony is added to the duty to produce, so a cash payer still
brings the originals that exist (`CaseLaw.cashTestimonyInAddition`). -/
def h_met (p : HearingProof) : Bool :=
  p.copyAttached
    && (p.originalAssignmentProduced || (p.originalAssignmentLost && p.assignorTestifies))
    && p.existingPaymentOriginalsProduced
    && (!(p.originalPaymentEvidenceLost || p.paidInCash) || p.assignorTestifies)

#guard h_met { copyAttached := true, originalAssignmentProduced := true,
               existingPaymentOriginalsProduced := true }
#guard !h_met { copyAttached := true, originalAssignmentProduced := true,
                existingPaymentOriginalsProduced := true, paidInCash := true }
#guard h_met { copyAttached := true, originalAssignmentProduced := false,
               originalAssignmentLost := true, existingPaymentOriginalsProduced := true,
               originalPaymentEvidenceLost := true, assignorTestifies := true }
-- Cash, the assignor testifies, but a receipt that exists is not brought.
#guard !h_met { copyAttached := true, originalAssignmentProduced := true,
                existingPaymentOriginalsProduced := false, paidInCash := true,
                assignorTestifies := true }

/-- (i): an attorney's fee "to obtain excess proceeds for an owner may not be greater
than 25 percent of the amount obtained or $1,000, whichever is less. A person who
is not an attorney may not charge a fee". -/
def i_feeAllowed (attorney : Bool) (fee obtained : Cents) : Bool :=
  if attorney then decide (fee * 4 ≤ obtained) && decide (fee ≤ 1000_00) else fee == 0

#guard i_feeAllowed true 250_00 1000_00 && !i_feeAllowed true 250_01 1000_00
#guard i_feeAllowed true 1000_00 100_000_00 && !i_feeAllowed true 1000_01 100_000_00
#guard !i_feeAllowed false 1 1000_00 && i_feeAllowed false 0 1000_00

/-- (j): an order to an assignee "may not exceed 125 percent of the amount the
assignee or transferee paid ... on the date of the assignment". Rounded down. -/
def j_cap (paidOnDateOfAssignment : Cents) : Cents := paidOnDateOfAssignment * 125 / 100

#guard j_cap 800_00 == 1000_00 && j_cap 10_00 == 12_50

/-- 125 percent of anything at least 80 percent of `x` is at least `x`. -/
theorem eighty_then_125 (x y : Nat) (h : x * 80 ≤ y * 100) : x ≤ y * 125 / 100 := by omega

/-- (f)(4) with (j): whoever paid the 80 percent that (f) requires can be ordered
paid the whole claim. -/
theorem f_j_whole_claim (deposited : Day) (a : Assignment) (h : f_mayTake deposited a = true) :
    a.claim ≤ j_cap a.paid := by
  simp only [f_mayTake, Bool.and_eq_true, decide_eq_true_eq] at h
  exact eighty_then_125 _ _ h.1.2

end S3404

/-! ## § 111.016: payment to the state of tax collections -/

namespace S111016

/-- (a): "Any person who receives or collects a tax or any money represented to be a
tax from another person holds the amount so collected in trust for the benefit of
the state". -/
def a_holdsInTrust (receivedOrCollected : Bool) (amount : Cents) : Cents :=
  if receivedOrCollected then amount else 0

/-- (a): "and is liable to the state for the full amount collected plus any accrued
penalties and interest". -/
def a_liability (collected penalties interest : Cents) : Cents := collected + penalties + interest

#guard a_holdsInTrust true 825_00 == 825_00 && a_liability 825_00 41_25 10_00 == 876_25

/-- (a-1): presumed to have collected by filing "a tax return or report with the
comptroller showing tax due"; rebutted "by providing satisfactory documentation
to the comptroller that the tax ... was not collected". -/
def a1_presumed (filedReturnShowingTaxDue satisfactoryDocumentationNotCollected : Bool) : Bool :=
  filedReturnShowingTaxDue && !satisfactoryDocumentationNotCollected

/-- (a) with (a-1): treated as collected, by fact or by the presumption. -/
def a1_treatedAsCollected (actuallyCollected filedReturn documentedNotCollected : Bool) : Bool :=
  actuallyCollected || a1_presumed filedReturn documentedNotCollected

#guard a1_treatedAsCollected false true false && !a1_treatedAsCollected false true true
#guard a1_treatedAsCollected true false true

/-- (a-2): the retailer who says it will pay the tax. -/
structure Absorption where
  /-- "advertises, holds out, or states that the retailer will pay the tax". -/
  saysItWillPay : Bool
  /-- The statement meets the three conditions of § 151.704(b). -/
  conformsTo151_704b : Bool
  /-- "and makes a sale of a taxable item". -/
  makesSale : Bool
  liabilityAccrued : Day
  deriving DecidableEq, Repr

/-- (a-2), not reaching liability accruing before October 1, 2019. **A choice:**
"as provided by Section 151.704(b)" confines it to a statement that meets (b)
(`CaseLaw.nonconformingAbsorption`). -/
def a2_applies (r : Absorption) : Bool :=
  decide (date 2019 10 1 ≤ r.liabilityAccrued) && r.saysItWillPay && r.conformsTo151_704b
    && r.makesSale

/-- (a-2)(1)–(3): presumed collected, held in trust, and owed with penalties and
interest. **A choice:** (a-1)'s showing that the tax was not collected does not
undo this presumption, since such a retailer never collects it
(`CaseLaw.a2PresumptionRebuttable`). -/
def a2_liability (r : Absorption) (tax penalties interest : Cents) : Cents :=
  if a2_applies r then tax + penalties + interest else 0

#guard a2_liability ⟨true, true, true, date 2019 10 1⟩ 100_00 5_00 1_00 == 106_00
#guard a2_liability ⟨true, true, true, date 2019 9 30⟩ 100_00 5_00 1_00 == 0
#guard a2_liability ⟨true, false, true, date 2026 1 1⟩ 100_00 5_00 1_00 == 0

/-- (b): an individual. -/
structure Individual where
  /-- "controls or supervises the collection of tax or money from another person". -/
  controlsCollection : Bool
  /-- "or ... the accounting for and paying over of the tax or money". -/
  controlsAccountingAndPayment : Bool
  /-- "wilfully fails to pay or cause to be paid". -/
  wilfullyFailsToPay : Bool
  deriving DecidableEq, Repr

/-- (b): liable "as a responsible individual". -/
def b_liable (moneyUnderAOrA2 : Bool) (i : Individual) : Bool :=
  moneyUnderAOrA2 && (i.controlsCollection || i.controlsAccountingAndPayment) && i.wilfullyFailsToPay

/-- (b) with (d)(2): "an amount equal to the tax or money not paid"; "Tax" includes
"the penalty and interest computed by reference to the amount". "in addition to any
other penalty provided by law." -/
def b_amount (moneyUnderAOrA2 : Bool) (i : Individual) (taxNotPaid penalty interest : Cents) :
    Cents :=
  if b_liable moneyUnderAOrA2 i then taxNotPaid + penalty + interest else 0

#guard b_liable true ⟨false, true, true⟩ && !b_liable true ⟨true, true, false⟩
#guard !b_liable true ⟨false, false, true⟩
#guard b_amount true ⟨true, false, true⟩ 100_00 10_00 2_00 == 112_00

/-- (b), last sentence: "The dissolution of a corporation, association, limited
liability company, or partnership does not affect a responsible individual's
liability". -/
def b_liableAfterDissolution (_entityDissolved : Bool) (moneyUnderAOrA2 : Bool) (i : Individual) :
    Bool :=
  b_liable moneyUnderAOrA2 i

theorem b_dissolution_irrelevant (d money : Bool) (i : Individual) :
    b_liableAfterDissolution d money i = b_liable money i := rfl

/-- (b-1): the entity's liability, as it bears on the time to assess the
individual. -/
structure Entity where
  /-- "has ... not become final". -/
  notFinal : Bool
  /-- "is subject to tolling of limitations under Section 111.207". -/
  tolledUnder111_207 : Bool
  /-- "is the subject of a federal bankruptcy proceeding". -/
  inBankruptcy : Bool
  -- The three above are as things stand now. The two days below show that the
  -- liability was unsettled before, and keep the one-year tail running.
  /-- The day the liability became final, if it has. -/
  becameFinal : Option Day := none
  /-- The day the bankruptcy was closed or dismissed, if it has been. -/
  bankruptcyEnded : Option Day := none
  deriving DecidableEq, Repr

/-- (b-1): is the stay engaged? A liability that has since become final, or a
bankruptcy since closed or dismissed, engaged it while it was open, and the stay
runs on "until the first anniversary" of that day. -/
def b1_applies (e : Entity) : Bool :=
  e.notFinal || e.tolledUnder111_207 || e.inBankruptcy || e.becameFinal.isSome
    || e.bankruptcyEnded.isSome

inductive Stay where
  | none_
  /-- Stayed, and the event that starts the year has not happened. -/
  | openEnded
  | until_ (day : Day)
  deriving DecidableEq, Repr

/-- (b-1): the limitation period for assessing the individual "is stayed until the
first anniversary of the date the liability becomes final or the date the
bankruptcy proceeding is closed or dismissed". **Choices:** the anniversary is of
either date (`CaseLaw.anniversaryOfBankruptcyClose`), and with both events in play
the later one governs (`CaseLaw.laterStayEvent`). -/
def b1_stay (e : Entity) : Stay :=
  if !b1_applies e then .none_
  else
    match e.notFinal || e.tolledUnder111_207 || e.becameFinal.isSome,
        e.inBankruptcy || e.bankruptcyEnded.isSome, e.becameFinal, e.bankruptcyEnded with
    | true, false, some f, _ => .until_ (plusYears f 1)
    | false, true, _, some c => .until_ (plusYears c 1)
    | true, true, some f, some c => .until_ (plusYears (f.later c) 1)
    | _, _, _, _ => .openEnded

#guard b1_stay ⟨false, false, false, none, none⟩ == .none_
#guard b1_stay ⟨true, false, false, some (date 2025 6 2), none⟩ == .until_ (date 2026 6 2)
#guard b1_stay ⟨false, false, true, none, none⟩ == .openEnded
-- The one-year tail survives the event: final, or closed, and no longer pending.
#guard b1_stay ⟨false, false, false, some (date 2025 6 2), none⟩ == .until_ (date 2026 6 2)
#guard b1_stay ⟨false, false, false, none, some (date 2025 6 2)⟩ == .until_ (date 2026 6 2)
#guard b1_stay ⟨true, false, true, some (date 2025 6 2), some (date 2024 1 5)⟩ ==
  .until_ (date 2026 6 2)

/-- (c): "The district courts of Travis County have exclusive, original
jurisdiction of a suit arising under this section." -/
def c_jurisdiction (travisCounty districtCourt : Bool) : Bool := travisCounty && districtCourt

#guard c_jurisdiction true true && !c_jurisdiction false true

inductive Position where
  | officer | manager | director | employee | member | other
  deriving DecidableEq, Repr

inductive EntityKind where
  | corporation | association | limitedLiabilityCompany | partnership | other
  deriving DecidableEq, Repr

/-- (d)(1): "Responsible individual" includes an officer, manager, director, or
employee of a corporation, association, or limited liability company, or a member
of a partnership, who as such "is under a duty to perform an act with respect to
the collection, accounting, or payment". "Includes": the list is not closed, and
(b) states the test for liability. -/
def d1_named (p : Position) (k : EntityKind) (underDuty : Bool) : Bool :=
  underDuty && match p, k with
    | .officer, .corporation | .officer, .association | .officer, .limitedLiabilityCompany => true
    | .manager, .corporation | .manager, .association | .manager, .limitedLiabilityCompany => true
    | .director, .corporation | .director, .association | .director, .limitedLiabilityCompany => true
    | .employee, .corporation | .employee, .association | .employee, .limitedLiabilityCompany => true
    | .member, .partnership => true
    | _, _ => false

#guard d1_named .employee .limitedLiabilityCompany true && d1_named .member .partnership true
#guard !d1_named .officer .corporation false && !d1_named .employee .partnership true

end S111016

/-! ## § 151.318: property used in manufacturing -/

namespace S151318

/-- (d): where a step falls. "'manufacturing' includes each operation beginning with
the first stage in the production of tangible personal property and ending with the
completion of tangible personal property having the physical properties (including
packaging, if any) that it has when transferred by the manufacturer to another." -/
inductive Stage where
  | beforeFirstStage
  /-- From the first stage to completion, packaging included. -/
  | production
  | afterCompletion
  deriving DecidableEq, Repr

def d_manufacturing (s : Stage) : Bool := s == .production

#guard d_manufacturing .production && !d_manufacturing .afterCompletion

/-- (p): steps in making computer software. -/
inductive SoftwareStep where
  | design | writingCode | testing | demonstration | other
  deriving DecidableEq, Repr

/-- (p): it "begins with the design and writing of the code or program ... and
includes the testing or demonstration". -/
def p_manufacturing : SoftwareStep → Bool
  | .other => false
  | _ => true

#guard p_manufacturing .demonstration && !p_manufacturing .other

/-- (o): a free news publication. -/
structure Publication where
  newsOfGeneralCharacterAndInterest : Bool
  printedOnNewsprint : Bool
  freeToGeneralPublic : Bool
  atShortIntervals : Bool
  deriving DecidableEq, Repr

/-- (o): its production "is considered 'manufacturing'". -/
def o_manufacturing (p : Publication) : Bool :=
  p.newsOfGeneralCharacterAndInterest && p.printedOnNewsprint && p.freeToGeneralPublic
    && p.atShortIntervals

#guard !o_manufacturing ⟨true, true, false, true⟩

/-- The "for ultimate sale" element of (a). **A choice:** production of a
publication that (o) "considered 'manufacturing' for purposes of this section"
meets it although the paper is given away; otherwise (o) would do nothing for the
paragraphs of (a) that ask for a sale (`CaseLaw.freePublicationForSale`). It does
not reach (a)(3)'s "distribution for sale" or (a)(4)'s electricity "for ultimate
sale". -/
def o_forUltimateSale (forUltimateSale : Bool) (publication : Option Publication) : Bool :=
  forUltimateSale || publication.any o_manufacturing

#guard o_forUltimateSale false (some ⟨true, true, true, true⟩)
#guard !o_forUltimateSale false none && !o_forUltimateSale false (some ⟨true, true, false, true⟩)

/-- (a)(2)(A), (B): what the property "directly makes or causes a chemical or
physical change to". -/
inductive Changes where
  | theProduct
  /-- An intermediate or preliminary product that will, or will not, "become an
  ingredient or component part of the product". -/
  | intermediate (willBecomePart : Bool)
  | nothing
  deriving DecidableEq, Repr

def a2AB : Changes → Bool
  | .theProduct => true
  | .intermediate part => part
  | .nothing => false

/-- The findings shared by (a)(2), (5), (8) and (10): used "during the actual
manufacturing" of property "for ultimate sale", and "necessary", "essential". -/
structure Actual where
  stage : Stage
  forUltimateSale : Bool := true
  necessary : Bool := true
  essential : Bool := true
  /-- The publication being produced, where that is what is made (o). -/
  publication : Option Publication := none
  deriving DecidableEq, Repr

def duringActual (a : Actual) : Bool :=
  d_manufacturing a.stage && o_forUltimateSale a.forUltimateSale a.publication
/-- "necessary and essential". -/
def andBoth (a : Actual) : Bool := a.necessary && a.essential

/-- (a)(1): an ingredient or component part. -/
def a1 (becomesIngredientOrPart forUltimateSale : Bool) : Bool :=
  becomesIngredientOrPart && forUltimateSale

#guard a1 true true && !a1 true false && !a1 false true

/-- (a)(2): "directly used or consumed", "necessary or essential", "and directly
makes or causes a chemical or physical change". -/
def a2 (a : Actual) (directlyUsed : Bool) (c : Changes) : Bool :=
  duringActual a && directlyUsed && (a.necessary || a.essential) && a2AB c

/-- (a)(3): services "performed directly on the product being manufactured prior to
its distribution for sale and for the purpose of making the product more
marketable". -/
def a3 (directlyOnProduct beforeDistributionForSale toMakeMoreMarketable : Bool) : Bool :=
  directlyOnProduct && beforeDistributionForSale && toMakeMoreMarketable

#guard a3 true true true && !a3 true false true && !a3 true true false

/-- (a)(4): the equipment named. -/
inductive A4 where
  /-- The first list (actuators through hydraulic units): it must be "used to power,
  supply, support, or control equipment that qualifies for exemption under
  Subdivision (2) or (5) or to generate electricity, chilled water, or steam for
  ultimate sale". -/
  | listed (powersQualifiedEquipment generatesForSale : Bool)
  /-- Step-up transformers at a generating facility, the cable to them, and the
  related gear. -/
  | stepUp (atGeneratingFacility electricityForUltimateSale : Bool)
  /-- Step-down transformers of electricity generated for ultimate sale, and the
  related gear. -/
  | stepDown (electricityForUltimateSale : Bool)
  | notListed
  deriving DecidableEq, Repr

def a4 : A4 → Bool
  | .listed powers generates => powers || generates
  | .stepUp at_ forSale => at_ && forSale
  | .stepDown forSale => forSale
  | .notListed => false

/-- (a)(5): necessary and essential "to a pollution control process". -/
def a5 (a : Actual) (toPollutionControlProcess : Bool) : Bool :=
  duringActual a && andBoth a && toPollutionControlProcess

/-- (a)(6): lubricants, chemicals, gases or liquids necessary and essential to
prevent the decline "of equipment exempted by this section". -/
def a6 (a : Actual) (lubricantChemicalGasOrLiquid preventsDecline equipmentExempt : Bool) : Bool :=
  duringActual a && andBoth a && lubricantChemicalGasOrLiquid && preventsDecline && equipmentExempt

#guard a6 { stage := .production } true true true && !a6 { stage := .production } true true false
#guard !a6 { stage := .production, necessary := false } true true true

/-- (a)(7): gases "used on the premises of a manufacturing plant" against
contamination, fire, explosion or other hazard "at any stage in the manufacturing
process or in loading or storage". -/
def a7 (gas onPlantPremises preventsContamination preventsHazard : Bool) : Bool :=
  gas && onPlantPremises && (preventsContamination || preventsHazard)

/-- (a)(8): a quality control process "that tests tangible personal property that is
being manufactured". -/
def a8 (a : Actual) (toQualityControlTesting : Bool) : Bool :=
  duringActual a && andBoth a && toQualityControlTesting

#guard a8 { stage := .production } true && !a8 { stage := .production } false
#guard !a8 { stage := .afterCompletion } true

/-- (a)(9): safety apparel or work clothing, if "(A) the manufacturing process
would not be possible without" it "and (B)" it "is not resold to the employee". -/
def a9 (a : Actual) (safetyApparelOrWorkClothing processImpossibleWithout resoldToEmployee : Bool) :
    Bool :=
  duringActual a && safetyApparelOrWorkClothing && processImpossibleWithout && !resoldToEmployee

/-- (a)(10): necessary and essential to comply with laws on public health. -/
def a10 (a : Actual) (toComplyWithPublicHealthLaw : Bool) : Bool :=
  duringActual a && andBoth a && toComplyWithPublicHealthLaw

#guard a10 { stage := .production } true && !a10 { stage := .production, essential := false } true

/-- (a)(11): the purposes of water property. -/
inductive Water where
  /-- (A): "reduce water use and wastewater flow volumes". -/
  | reduce
  /-- (B): "reuse and recycle wastewater streams generated within" the operation. -/
  | recycle
  /-- (C): "treat wastewater from another industrial or municipal source for the
  purpose of replacing existing freshwater sources". -/
  | treatToReplaceFreshwater
  | other
  deriving DecidableEq, Repr

/-- (a)(11): "specifically installed"; it reaches a "repair operation" too, and asks
for no ultimate sale. -/
def a11 (specificallyInstalled manufacturingOrRepairOperation : Bool) (w : Water) : Bool :=
  specificallyInstalled && manufacturingOrRepairOperation && w != .other

#guard a2 { stage := .production, essential := false } true .theProduct
#guard !a5 { stage := .production, essential := false } true
#guard !a2 { stage := .afterCompletion } true .theProduct
#guard !a2 { stage := .production } true (.intermediate false)
#guard a4 (.listed true false) && !a4 (.listed false false) && !a4 (.stepUp false true)
#guard a9 { stage := .production } true true false && !a9 { stage := .production } true true true
#guard a7 true true false true && !a7 true false true true
#guard a11 true true .recycle && !a11 false true .recycle

/-- "necessary or essential" in (a)(2), "necessary and essential" in (a)(5): the
same property can meet one and not the other. -/
theorem a2_or_a5_and :
    ∃ a : Actual, a2 a true .theProduct = true ∧ a5 a true = false :=
  ⟨{ stage := .production, essential := false }, by decide, by decide⟩

/-- (q), (q-1): property "used in connection with the manufacturing ... in a
cleanroom environment" of a semiconductor or pharmaceutical biotechnology
product. -/
structure Cleanroom where
  tangiblePersonalProperty : Bool
  usedInCleanroomManufacturing : Bool
  /-- "affixed to or incorporated into realty": immaterial. -/
  affixedToRealty : Bool := false
  /-- "actually contained in the cleanroom environment": immaterial. -/
  insideCleanroom : Bool := true
  /-- "the building or a permanent, nonremovable component of the building" that
  houses the cleanroom. Moveable partitions and lighting are not this. -/
  buildingOrPermanentComponent : Bool := false
  deriving DecidableEq, Repr

def q_cleanroomProperty (c : Cleanroom) : Bool :=
  c.tangiblePersonalProperty && c.usedInCleanroomManufacturing && !c.buildingOrPermanentComponent

theorem q_affixing_immaterial (c : Cleanroom) (x y : Bool) :
    q_cleanroomProperty { c with affixedToRealty := x, insideCleanroom := y } =
      q_cleanroomProperty c := rfl

/-- (b)(1): "chemicals, catalysts, and other materials that are used during a
manufacturing ... operation to produce or induce a chemical or physical change, to
remove impurities, or to make the product more marketable". **A choice:** (b)'s
items need not also satisfy a paragraph of (a) (`CaseLaw.bNeedsA`). -/
def b1 (s : Stage) (material producesChange removesImpurities moreMarketable : Bool) : Bool :=
  d_manufacturing s && material && (producesChange || removesImpurities || moreMarketable)

#guard b1 .production true false true false && !b1 .production true false false false
#guard !b1 .afterCompletion true true false false

/-- (b)(2): semiconductor cleanrooms and equipment. -/
def b2 (c : Cleanroom) (semiconductorProduct : Bool) : Bool :=
  semiconductorProduct && q_cleanroomProperty c

#guard b2 ⟨true, true, false, false, false⟩ true && !b2 ⟨true, true, false, false, false⟩ false
#guard !b2 ⟨true, true, false, false, true⟩ true

/-- (b)(3)'s facts. -/
structure Facility where
  partOfConstructionOfNewFacility : Bool
  constructionBegan : Day
  value : Cents
  /-- The day the tax liability in question accrues. -/
  liabilityAccrued : Day
  deriving DecidableEq, Repr

/-- (b)(3): a "new facility on which construction began after July 1, 2003". For
liability accruing before July 1, 2007: also "with a value of at least $150
million" and begun "before August 31, 2004". -/
def b3_facility (f : Facility) : Bool :=
  f.partOfConstructionOfNewFacility && decide (date 2003 7 1 < f.constructionBegan)
    && if date 2007 7 1 ≤ f.liabilityAccrued then true
       else decide (150_000_000_00 ≤ f.value) && decide (f.constructionBegan < date 2004 8 31)

def b3 (c : Cleanroom) (pharmaBiotechProduct : Bool) (f : Facility) : Bool :=
  pharmaBiotechProduct && q_cleanroomProperty c && b3_facility f

#guard !b3_facility ⟨true, date 2003 7 1, 0, date 2026 1 1⟩
#guard b3_facility ⟨true, date 2003 7 2, 0, date 2026 1 1⟩
#guard !b3_facility ⟨true, date 2006 1 1, 200_000_000_00, date 2007 6 30⟩
#guard b3_facility ⟨true, date 2006 1 1, 0, date 2007 7 1⟩

/-- The ways an item can be listed by (a) or (b). -/
inductive Ground where
  | ingredient (becomesIngredientOrPart forUltimateSale : Bool)
      (publication : Option Publication := none)
  | changes (a : Actual) (directlyUsed : Bool) (c : Changes)
  | service (directlyOnProduct beforeDistribution moreMarketable : Bool)
  | support (k : A4)
  | pollution (a : Actual) (toProcess : Bool)
  | upkeep (a : Actual) (lubricantEtc preventsDecline equipmentExempt : Bool)
  | gases (gas onPremises contamination hazard : Bool)
  | quality (a : Actual) (testing : Bool)
  | apparel (a : Actual) (apparel impossibleWithout resold : Bool)
  | publicHealth (a : Actual) (toComply : Bool)
  | water (installed operation : Bool) (w : Water)
  | chemicals (s : Stage) (material change impurities marketable : Bool)
  | semiconductorCleanroom (c : Cleanroom) (semiconductor : Bool)
  | pharmaCleanroom (c : Cleanroom) (pharma : Bool) (f : Facility)
  deriving DecidableEq, Repr

def listedBy : Ground → Bool
  | .ingredient b s p => a1 b (o_forUltimateSale s p)
  | .changes a d c => a2 a d c
  | .service d b m => a3 d b m
  | .support k => a4 k
  | .pollution a p => a5 a p
  | .upkeep a l p e => a6 a l p e
  | .gases g o c h => a7 g o c h
  | .quality a t => a8 a t
  | .apparel a ap i r => a9 a ap i r
  | .publicHealth a t => a10 a t
  | .water i o w => a11 i o w
  | .chemicals s m c i k => b1 s m c i k
  | .semiconductorCleanroom c s => b2 c s
  | .pharmaCleanroom c p f => b3 c p f

#guard listedBy (.ingredient true true) && !listedBy (.ingredient true false)
#guard listedBy (.ingredient true false (some ⟨true, true, true, true⟩))
#guard listedBy (.service true true true) && !listedBy (.service false true true)
#guard listedBy (.upkeep { stage := .production } true true true)
#guard listedBy (.quality { stage := .production } true)
#guard listedBy (.publicHealth { stage := .production } true)
#guard listedBy (.chemicals .production true true false false)
#guard listedBy (.semiconductorCleanroom ⟨true, true, false, false, false⟩ true)

/-- (s): is the item one of the cleanroom items of (b)(2) or (3)? (s) names the
property "in Subsection (q-1)", and (q-1) itself asks for no new facility; that
condition is (b)(3)'s. **A choice:** (s) reaches only what (b) includes, so
(b)(3)'s test is applied (`CaseLaw.cleanroomLimitsOldFacility`). -/
def s_cleanroom (grounds : List Ground) : Bool :=
  grounds.any fun g => match g with
    | .semiconductorCleanroom .. => listedBy g
    | .pharmaCleanroom .. => listedBy g
    | _ => false

/-- (c)(1) and (f): how property moves material. -/
inductive Route where
  /-- (c)(1)(A): "a component part of a single item of manufacturing equipment or
  pollution control equipment eligible for the exemption under Subsection (a)(2),
  (a)(4), or (a)(5)". -/
  | partOfEligibleSingleItem
  /-- (B): recycles "in a loop between the single item of manufacturing equipment
  and the ancillary equipment that supports only that single item", the two
  performing a specific step together. -/
  | loopWithOwnAncillary
  /-- (C): "recycled back to another single item of manufacturing equipment and its
  ancillary equipment in the same manufacturing process". -/
  | recycledBackToAnotherItem
  /-- (f): "transported forward from one single item of manufacturing equipment ...
  to another". -/
  | forwardBetweenItems
  | otherRoute
  deriving DecidableEq, Repr

inductive Transport where
  | notTransportation
  | piping (r : Route)
  /-- A conveyor keeps the exemption only under (A). -/
  | conveyor (partOfEligibleSingleItem : Bool)
  | otherIntraplant
  deriving DecidableEq, Repr

/-- (c)(1), with (f). -/
def c1_excluded : Transport → Bool
  | .notTransportation => false
  | .piping .partOfEligibleSingleItem => false
  | .piping .loopWithOwnAncillary => false
  | .piping .recycledBackToAnotherItem => false
  | .piping .forwardBetweenItems => true
  | .piping .otherRoute => true
  | .conveyor part => !part
  | .otherIntraplant => true

/-- (f), last sentence: "An integrated group of manufacturing and processing
machines and ancillary equipment that operate together ... is not a single item". -/
def f_singleItem (integratedGroup : Bool) : Bool := !integratedGroup

#guard c1_excluded (.piping .forwardBetweenItems) && !c1_excluded (.piping .loopWithOwnAncillary)
#guard c1_excluded (.conveyor false) && !c1_excluded (.conveyor true)
#guard !f_singleItem true

/-- (c)(3). -/
inductive C3 where
  | maintenanceSupplies | maintenanceEquipment | janitorial | office | salesOrDistribution
  | researchOrDevelopment | transportation
  deriving DecidableEq, Repr

/-- (c)(5): electric property. -/
inductive Electric where
  | notTransmissionOrDistribution
  /-- "transformers, cable, switches, ... and telemetry units". -/
  | gear
  | linesConduitTowersPoles
  /-- Any other "tangible personal property used in the transmission or
  distribution of electricity": the list after "including" does not close it. -/
  | otherTransmissionOrDistribution
  deriving DecidableEq, Repr

/-- What the item is, for (c). -/
structure Character where
  transport : Transport := .notTransportation
  handTool : Bool := false
  category : Option C3 := none
  maintainsOrStores : Bool := false
  electric : Electric := .notTransmissionOrDistribution
  deriving DecidableEq, Repr

/-- (c)(3). **A choice:** "not otherwise exempted under this section" qualifies only
"maintenance supplies", as punctuated (`CaseLaw.c3QualifierReach`). -/
def c3_excluded (otherwiseExempt : Bool) : Option C3 → Bool
  | some .maintenanceSupplies => !otherwiseExempt
  | some _ => true
  | none => false

#guard c3_excluded false (some .maintenanceSupplies) && !c3_excluded true (some .maintenanceSupplies)
#guard c3_excluded true (some .maintenanceEquipment) && !c3_excluded false none

/-- (c)(5). **A choice:** "not otherwise exempted" reaches the transformers-to-
telemetry list, not "lines, conduit, towers, and poles", nor transmission or
distribution property the list does not name (`CaseLaw.c5QualifierReach`). -/
def c5_excluded (otherwiseExempt : Bool) : Electric → Bool
  | .notTransmissionOrDistribution => false
  | .gear => !otherwiseExempt
  | .linesConduitTowersPoles => true
  | .otherTransmissionOrDistribution => true

#guard !c5_excluded false .notTransmissionOrDistribution && !c5_excluded true .gear
#guard c5_excluded false .otherTransmissionOrDistribution
#guard c5_excluded true .otherTransmissionOrDistribution

/-- (c), with (s): for cleanroom items (c)(1) and (c)(4) "do not apply". -/
def c_excluded (cleanroom otherwiseExempt : Bool) (x : Character) : Bool :=
  (!cleanroom && c1_excluded x.transport)
    || x.handTool
    || c3_excluded otherwiseExempt x.category
    || (!cleanroom && x.maintainsOrStores && !otherwiseExempt)
    || c5_excluded otherwiseExempt x.electric

/-- (c)(4) excludes only what is "not otherwise exempted", so it never removes
what another provision lists. -/
theorem c4_never_removes (cleanroom b : Bool) (x : Character) :
    c_excluded cleanroom true { x with maintainsOrStores := b } = c_excluded cleanroom true x := by
  simp [c_excluded]

/-- (s) does not lift (c)(2): a hand tool is excluded in a cleanroom too. -/
theorem s_keeps_c2 (o : Bool) (x : Character) :
    c_excluded true o { x with handTool := true } = true := by
  simp [c_excluded]

/-- How the item was obtained. -/
inductive Acquisition where
  | purchase
  | storeUseOrConsume
  /-- Rented or leased from `start` up to, not including, `termEnd`. -/
  | rentOrLease (start termEnd : Day)
  deriving DecidableEq, Repr

/-- (e): "This section does not apply to any taxable item rented or leased for less
than one year to a person engaged in manufacturing." -/
def e_shortLease : Acquisition → Bool
  | .rentOrLease start termEnd => decide (termEnd < plusYears start 1)
  | _ => false

#guard e_shortLease (.rentOrLease (date 2026 3 1) (date 2027 2 28))
#guard !e_shortLease (.rentOrLease (date 2026 3 1) (date 2027 3 1))

/-- (e), whole: the short lease is one "to a person engaged in manufacturing". A
lease to anyone else is not reached. -/
def e_excluded (how : Acquisition) (toPersonEngagedInManufacturing : Bool) : Bool :=
  e_shortLease how && toPersonEngagedInManufacturing

#guard e_excluded (.rentOrLease (date 2026 1 1) (date 2026 7 1)) true
#guard !e_excluded (.rentOrLease (date 2026 1 1) (date 2026 7 1)) false

structure Claim where
  /-- Sold, leased or rented to, or stored, used or consumed by, "a manufacturer". -/
  manufacturer : Bool
  acquisition : Acquisition := .purchase
  grounds : List Ground
  character : Character := {}

/-- (a) with (b), (c), (e) and (s): is the item exempt? -/
def a_exempt (x : Claim) : Bool :=
  x.manufacturer && !e_shortLease x.acquisition && x.grounds.any listedBy
    && !c_excluded (s_cleanroom x.grounds) (x.grounds.any listedBy) x.character

def exPress : Claim :=
  { manufacturer := true, grounds := [.changes { stage := .production } true .theProduct] }

#guard a_exempt exPress
#guard !a_exempt { exPress with manufacturer := false }
#guard !a_exempt { exPress with character := { handTool := true } }
#guard !a_exempt { exPress with character := { transport := .piping .forwardBetweenItems } }
#guard a_exempt { exPress with character := { maintainsOrStores := true } }
#guard !a_exempt { exPress with acquisition := .rentOrLease (date 2026 1 1) (date 2026 7 1) }
-- (s): cleanroom piping needs no chemical change and is not "intraplant transportation".
#guard a_exempt { manufacturer := true
                  grounds := [.semiconductorCleanroom ⟨true, true, true, false, false⟩ true]
                  character := { transport := .piping .forwardBetweenItems } }

/-- (e): a short lease defeats every ground. -/
theorem e_defeats (x : Claim) (h : e_shortLease x.acquisition = true) : a_exempt x = false := by
  simp [a_exempt, h]

/-- (c)(2) defeats every ground. -/
theorem c2_defeats (x : Claim) (h : x.character.handTool = true) : a_exempt x = false := by
  simp [a_exempt, c_excluded, h]

-- (o): a free weekly's plate-maker, with and without the publication.
#guard a_exempt { manufacturer := true, grounds := [.changes
  { stage := .production, forUltimateSale := false,
    publication := some ⟨true, true, true, true⟩ } true .theProduct] }
#guard !a_exempt { manufacturer := true, grounds := [.changes
  { stage := .production, forUltimateSale := false } true .theProduct] }

/-- Pharma cleanroom piping running forward, also listed under (a)(2), in a
facility begun in 2000. -/
def exOldPharma : Claim :=
  { manufacturer := true
    grounds := [.changes { stage := .production } true .theProduct,
      .pharmaCleanroom ⟨true, true, false, true, false⟩ true
        ⟨true, date 2000 1 1, 0, date 2026 1 1⟩]
    character := { transport := .piping .forwardBetweenItems } }

#guard !a_exempt exOldPharma

/-- (s): the two readings differ for that claim. On the one computed (c)(1)
applies; on the other, (s)(2) switches it off. -/
theorem s_two_answers :
    c_excluded (s_cleanroom exOldPharma.grounds) true exOldPharma.character = true ∧
      c_excluded true true exOldPharma.character = false := by decide

/-- (r): "A taxpayer claiming an exemption under this section has the burden of
proof that the exemption is applicable and that no exclusion under Subsection (c)
applies." -/
def r_sustained (provedApplicable provedNoExclusion : Bool) : Bool :=
  provedApplicable && provedNoExclusion

#guard !r_sustained true false

/-- (n): what an overhauler of jet turbine aircraft engines buys. -/
inductive JetItem where
  /-- "machinery, equipment, or replacement parts or accessories". -/
  | machineryPartsOrAccessories (usefulLifeMonths : Nat)
  /-- "supplies, including aluminum oxide, nitric acid, and sodium cyanide, used in
  electrochemical plating or a similar process". -/
  | supplies (usedInElectrochemicalPlatingOrSimilar : Bool)
  deriving DecidableEq, Repr

/-- (n), subject to (e). "Purchase" includes a lease or rental (§ 151.005), so a
lease of a year or more is not left out. **A choice:** the useful life "in excess
of six months" goes with the machinery, equipment, parts and accessories, the
plating words with the supplies, and "used or consumed in the overhauling,
retrofitting, or repairing" with both (`CaseLaw.jetQualifierReach`). -/
def n_exempt (engagedInOverhaulRetrofitRepair usedInThatWork engagedInManufacturing : Bool)
    (how : Acquisition) (i : JetItem) : Bool :=
  engagedInOverhaulRetrofitRepair && usedInThatWork && !e_excluded how engagedInManufacturing
    && match i with
      | .machineryPartsOrAccessories m => decide (6 < m)
      | .supplies plating => plating

#guard n_exempt true true false .purchase (.machineryPartsOrAccessories 7)
#guard !n_exempt true true false .purchase (.machineryPartsOrAccessories 6)
#guard n_exempt true true false .purchase (.supplies true)
#guard !n_exempt true true false .purchase (.supplies false)
-- A short lease defeats it only for one engaged in manufacturing.
#guard n_exempt true true false (.rentOrLease (date 2026 1 1) (date 2026 7 1)) (.supplies true)
#guard !n_exempt true true true (.rentOrLease (date 2026 1 1) (date 2026 7 1)) (.supplies true)

/-- (t): "pre-press machinery, equipment, and supplies ... necessary and essential
to and used in connection with the printing process", purchased by "a person
engaged in: (1) printing or imprinting tangible personal property for sale; or
(2) producing a publication" of the kind (o) describes. "In addition to the other
items exempted": (c) is not applied (`CaseLaw.prepressExclusions`); (e) is, and a
producer under (t)(2) is engaged in manufacturing by (o). -/
def t_exempt (prepress necessaryAndEssential usedInPrinting printsForSale : Bool)
    (publication : Option Publication) (engagedInManufacturing : Bool) (how : Acquisition) :
    Bool :=
  prepress && necessaryAndEssential && usedInPrinting
    && (printsForSale || publication.any o_manufacturing)
    && !e_excluded how (engagedInManufacturing || publication.any o_manufacturing)

def exWeekly : Publication := ⟨true, true, true, true⟩

#guard t_exempt true true true false (some exWeekly) false .purchase
#guard !t_exempt true true true false none false .purchase
#guard t_exempt true true true true none true (.rentOrLease (date 2026 1 1) (date 2028 1 1))
#guard !t_exempt true true true true none true (.rentOrLease (date 2026 1 1) (date 2026 7 1))
#guard t_exempt true true true true none false (.rentOrLease (date 2026 1 1) (date 2026 7 1))
#guard !t_exempt true true true false (some exWeekly) false
  (.rentOrLease (date 2026 1 1) (date 2026 7 1))

end S151318

/-- Sections this block reads. -/
def cites : List (Code × String) :=
  [(.TX, "1.111"), (.TX, "1.11"), (.TX, "1.06"), (.TX, "11.31"), (.TX, "23.81"), (.TX, "23.1241"),
   (.TX, "23.1242"), (.TX, "23.1243"), (.TX, "23.12"), (.TX, "11.42"), (.TX, "11.43"),
   (.TX, "25.25"), (.TX, "34.02"), (.TX, "34.03"), (.TX, "34.04"), (.TX, "34.07"),
   (.TX, "111.016"), (.TX, "111.207"), (.TX, "151.005"), (.TX, "151.704"), (.TX, "151.318"),
   (.TX, "151.3181"), (.OC, "1152.002")]

#guard citesExist cites

/-! ## Questions the text leaves open, and the courts' answers -/

namespace CaseLaw

def fraudulentAgreement : OpenQuestion where
  sections := [(.TX, "1.111")]
  question := "§ 1.111(e) says an agreement with the chief appraiser \"is final\". May one that \
    fits (e) still be avoided for fraud?"
  assumed := "Yes: it is voidable on proof of fraud (`S1111.e_binds`)."

def fraudulentAgreement_ruling : Ruling fraudulentAgreement where
  citation := "Willacy Cnty. Appraisal Dist. v. Sebastian Cotton & Grain, Ltd., 555 S.W.3d 29 \
    (Tex. 2018)"
  opinion := 6109716
  court := .highest
  words := "We further hold that an otherwise valid agreement under section 1.111(e) of the \
    Property Tax Code may be voidable if there is factually and legally sufficient evidence to \
    support a finding of fraud"
  holding := "An otherwise valid § 1.111(e) agreement may be voidable for fraud."
  changed := false
  currency := "§ 1.111 was amended in 2025 only in (k) (H.B. 1533 § 2); (e) reads as the court \
    quoted it."

def oralAgreement : OpenQuestion where
  sections := [(.TX, "1.111")]
  question := "Must a § 1.111(e) agreement be in writing?"
  assumed := "No (`S1111.e_writing_irrelevant`)."

def oralAgreement_ruling : Ruling oralAgreement where
  citation := "Willacy Cnty. Appraisal Dist. v. Sebastian Cotton & Grain, Ltd., 555 S.W.3d 29 \
    (Tex. 2018)"
  opinion := 6109716
  court := .highest
  words := "we are inclined to agree with the courts of appeals that have held that these \
    agreements need not be in writing"
  holding := "A § 1.111(e) agreement may be oral."
  changed := false
  currency := "§ 1.111 was amended in 2025 only in (k) (H.B. 1533 § 2); (e) reads as the court \
    quoted it."

def agreementFixesOwnership : OpenQuestion where
  sections := [(.TX, "1.111"), (.TX, "25.25")]
  question := "Does a § 1.111(e) agreement that resolves an ownership correction determine who \
    actually owned the property?"
  assumed := "No (`S1111.e_determinesActualOwnership`)."

def agreementFixesOwnership_ruling : Ruling agreementFixesOwnership where
  citation := "Willacy Cnty. Appraisal Dist. v. Sebastian Cotton & Grain, Ltd., 555 S.W.3d 29 \
    (Tex. 2018)"
  opinion := 6109716
  court := .highest
  words := "the terms of a section 1.111(e) agreement do not and cannot determine actual \
    ownership as a legal matter, as ownership cannot be finally and permanently locked in place \
    by a chief appraiser's agreement"
  holding := "The agreement can settle what the appraisal roll shows, not who owns the property \
    as a matter of law."
  changed := false
  currency := "§ 1.111 was amended in 2025 only in (k) (H.B. 1533 § 2); (e) reads as the court \
    quoted it."

def listedNegativeDetermination : OpenQuestion where
  sections := [(.TX, "11.31")]
  question := "For property on the § 11.31(k) list, may the executive director determine that no \
    part of it is pollution control property?"
  assumed := "No: a listed item gets a proportion above zero (`S1131.h_lawful`)."

def listedNegativeDetermination_ruling : Ruling listedNegativeDetermination where
  citation := "Brazos Elec. Power Coop., Inc. v. Tex. Comm'n on Envtl. Quality, 576 S.W.3d 374 \
    (Tex. 2019)"
  opinion := 4394116
  court := .highest
  words := "the Commission has no discretion (apart from its authority under Subsection (l)) to \
    determine that property on the k-list is not at least partly pollution control property"
  holding := "While an item stays on the (k) list the agency may not issue a negative use \
    determination for it; it decides only the proportion."
  changed := false
  currency := "§ 11.31 was last amended in 2013 (H.B. 1897, adding (e-1)), before the opinion."

def designationDeliveryAddress : OpenQuestion where
  sections := [(.TX, "1.111")]
  question := "§ 1.111(f) lets a designation of agent provide that the agent receives notices \
    \"under this subsection\". Must it then give the delivery address that the (f) instrument \
    must give?"
  assumed := "Yes (`S1111.f_recipientByDesignation`)."

theorem designationDeliveryAddress_settled : Settled designationDeliveryAddress := sorry

def managerSignsForSelf : OpenQuestion where
  sections := [(.TX, "1.111")]
  question := "§ 1.111(b) lists the owner, an authorized property manager, \"or another person \
    ... other than the person being designated as agent\". May the manager sign a designation of \
    the manager?"
  assumed := "Yes (`S1111.b_signedProperly`)."

theorem managerSignsForSelf_settled : Settled managerSignsForSelf := sorry

def agentRevocationWithoutNotice : OpenQuestion where
  sections := [(.TX, "1.111")]
  question := "Is an agent's filed revocation under § 1.111(c) effective if the agent never sends \
    the certified-mail notice to the owner?"
  assumed := "Yes (`S1111.c_revokedBy`, `c_agentNoticeDutyMet`)."

theorem agentRevocationWithoutNotice_settled : Settled agentRevocationWithoutNotice := sorry

def revocationOnSigning : OpenQuestion where
  sections := [(.TX, "1.111")]
  question := "Under § 1.111(d) does a new designation revoke the old one when signed, or only \
    when it takes effect by filing under (b)?"
  assumed := "On filing (`S1111.d_agentFor`)."

theorem revocationOnSigning_settled : Settled revocationOnSigning := sorry

def landMustMeetRules : OpenQuestion where
  sections := [(.TX, "11.31")]
  question := "In § 11.31(b), does \"that is used, constructed, acquired, or installed ... to \
    meet or exceed rules\" qualify land as well as structures and equipment?"
  assumed := "Yes (`S1131.b_isFacility`)."

theorem landMustMeetRules_settled : Settled landMustMeetRules := sorry

def proportionConclusive : OpenQuestion where
  sections := [(.TX, "11.31")]
  question := "§ 11.31(i) makes the final determination conclusive that property is used \"wholly \
    or partly\" for pollution control. Is the letter's proportion binding on the chief appraiser \
    too?"
  assumed := "Yes (`S1131.i_exemptValue`)."

theorem proportionConclusive_settled : Settled proportionConclusive := sorry

def leasedThenSoldCountedOnce : OpenQuestion where
  sections := [(.TX, "23.1241")]
  question := "§ 23.1241(b-1) adds an item's lease payments into its sales price, and (a)(9)(B) \
    already counts them in total annual sales. Are they counted once or twice?"
  assumed := "Once (`S231241.b_marketValue`, `b1_two_answers`)."

theorem leasedThenSoldCountedOnce_settled : Settled leasedThenSoldCountedOnce := sorry

def leasesToDealersDeducted : OpenQuestion where
  sections := [(.TX, "23.1241")]
  question := "Does § 23.1241(b)'s \"less sales to dealers\" also take out lease and rental \
    payments received from dealers?"
  assumed := "No: only sales (`S231241.b_excludedSale`)."

theorem leasesToDealersDeducted_settled : Settled leasesToDealersDeducted := sorry

def committeeNumbers : OpenQuestion where
  sections := [(.TX, "11.31")]
  question := "§ 11.31(n) lists \"representatives\" of four interests and \"members\" with \
    technical expertise. How many of each must the advisory committee have?"
  assumed := "At least one of each (`S1131.n_hasRequiredKinds`)."

theorem committeeNumbers_settled : Settled committeeNumbers := sorry

def lesseeAgentOneAgentRule : OpenQuestion where
  sections := [(.TX, "1.111")]
  question := "§ 1.111(a-1) subjects a lessee's agent to the same limitations as an owner's. How \
    does (d)'s one agent for an item apply: does appointing the lessee's agent revoke the \
    lessee's own designation?"
  assumed := "No: (d) applies among the lessee's designees (`S1111.a1_agentFor`)."

theorem lesseeAgentOneAgentRule_settled : Settled lesseeAgentOneAgentRule := sorry

def lesseeRevokesSubAgent : OpenQuestion where
  sections := [(.TX, "1.111")]
  question := "§ 1.111(c) lets \"the property owner or designated agent\" file a revocation. May \
    a lessee who designated an agent under (a-1) revoke that designation itself?"
  assumed := "No: only the owner or the agent designated (`S1111.a1_agentFor`)."

theorem lesseeRevokesSubAgent_settled : Settled lesseeRevokesSubAgent := sorry

def sameClassShortfall : OpenQuestion where
  sections := [(.TX, "34.04")]
  question := "When the excess proceeds left cannot pay every claimant in one class of § 34.04(c), \
    how do former owners (\"as the interest of each may appear\"), or two taxing units, share?"
  assumed := "In proportion to the amounts of their claims (`S3404.c_payClass`)."

theorem sameClassShortfall_settled : Settled sameClassShortfall := sorry

def cashTestimonyInAddition : OpenQuestion where
  sections := [(.TX, "34.04")]
  question := "Under § 34.04(h), when the consideration was paid in cash, does the assignor's \
    testimony replace the duty to produce the original evidence of payment, or add to it?"
  assumed := "It adds to it: originals that exist are still produced (`S3404.h_met`)."

theorem cashTestimonyInAddition_settled : Settled cashTestimonyInAddition := sorry

def penaltyMonthsCalendar : OpenQuestion where
  sections := [(.TX, "23.1241")]
  question := "Is § 23.1241(j)'s \"each month or part of a month\" counted in months from the due \
    date or in calendar months?"
  assumed := "From the due date (`S231241.j_months`, `j_two_answers`)."

theorem penaltyMonthsCalendar_settled : Settled penaltyMonthsCalendar := sorry

def interestWithinClaim : OpenQuestion where
  sections := [(.TX, "34.04")]
  question := "Does § 34.04(d), \"Interest or costs may not be allowed under this section\", cut \
    interest out of a lien or tax claim ranked by (c), or only bar interest and costs on top of \
    the award?"
  assumed := "Only on top of the award (`S3404.d_allowedOnTopOfClaim`)."

theorem interestWithinClaim_settled : Settled interestWithinClaim := sorry

def nonconformingAbsorption : OpenQuestion where
  sections := [(.TX, "111.016"), (.TX, "151.704")]
  question := "Does § 111.016(a-2) reach a retailer who says it will pay the tax without meeting \
    the conditions of § 151.704(b)?"
  assumed := "No (`S111016.a2_applies`)."

theorem nonconformingAbsorption_settled : Settled nonconformingAbsorption := sorry

def a2PresumptionRebuttable : OpenQuestion where
  sections := [(.TX, "111.016")]
  question := "Can a retailer rebut § 111.016(a-2)'s presumption of collection as (a-1) allows \
    for its own presumption?"
  assumed := "No (`S111016.a2_liability`)."

theorem a2PresumptionRebuttable_settled : Settled a2PresumptionRebuttable := sorry

def anniversaryOfBankruptcyClose : OpenQuestion where
  sections := [(.TX, "111.016")]
  question := "Is § 111.016(b-1)'s stay to the first anniversary of the bankruptcy's closing or \
    dismissal, or only to the day of closing?"
  assumed := "The first anniversary (`S111016.b1_stay`)."

theorem anniversaryOfBankruptcyClose_settled : Settled anniversaryOfBankruptcyClose := sorry

def laterStayEvent : OpenQuestion where
  sections := [(.TX, "111.016")]
  question := "When the entity's liability is both not final and in bankruptcy, does \
    § 111.016(b-1)'s stay run from the earlier event or the later?"
  assumed := "The later (`S111016.b1_stay`)."

theorem laterStayEvent_settled : Settled laterStayEvent := sorry

def bNeedsA : OpenQuestion where
  sections := [(.TX, "151.318")]
  question := "Must an item in § 151.318(b) also satisfy one of the tests of (a)?"
  assumed := "No (`S151318.b1`, `b2`, `b3`)."

theorem bNeedsA_settled : Settled bNeedsA := sorry

def c3QualifierReach : OpenQuestion where
  sections := [(.TX, "151.318")]
  question := "In § 151.318(c)(3), does \"not otherwise exempted under this section\" qualify \
    only \"maintenance supplies\", or every category in the paragraph?"
  assumed := "Only maintenance supplies (`S151318.c3_excluded`)."

theorem c3QualifierReach_settled : Settled c3QualifierReach := sorry

def c5QualifierReach : OpenQuestion where
  sections := [(.TX, "151.318")]
  question := "In § 151.318(c)(5), does \"not otherwise exempted under this section\" reach \
    lines, conduit, towers and poles, or transmission and distribution property that the \
    \"including\" list does not name?"
  assumed := "No (`S151318.c5_excluded`)."

theorem c5QualifierReach_settled : Settled c5QualifierReach := sorry

def prepressExclusions : OpenQuestion where
  sections := [(.TX, "151.318")]
  question := "Do the exclusions of § 151.318(c), such as hand tools, reach the pre-press items \
    exempted by (t)?"
  assumed := "No (`S151318.t_exempt`)."

theorem prepressExclusions_settled : Settled prepressExclusions := sorry

def freePublicationForSale : OpenQuestion where
  sections := [(.TX, "151.318")]
  question := "§ 151.318(o) makes production of a free news publication \"manufacturing\". Does it \
    also meet the \"for ultimate sale\" element of the paragraphs of (a)?"
  assumed := "Yes (`S151318.o_forUltimateSale`)."

theorem freePublicationForSale_settled : Settled freePublicationForSale := sorry

def cleanroomLimitsOldFacility : OpenQuestion where
  sections := [(.TX, "151.318")]
  question := "§ 151.318(s) speaks of the pharmaceutical biotechnology cleanrooms and equipment \"in \
    Subsection (q-1)\", which asks for no new facility. Does (s) lift (a)(2)'s change \
    requirement, (c)(1) and (c)(4) for equipment that (b)(3) leaves out?"
  assumed := "No (`S151318.s_cleanroom`, `s_two_answers`)."

theorem cleanroomLimitsOldFacility_settled : Settled cleanroomLimitsOldFacility := sorry

def jetQualifierReach : OpenQuestion where
  sections := [(.TX, "151.318")]
  question := "In § 151.318(n), which items do the six-month useful life, the plating words and \
    \"used or consumed in the overhauling, retrofitting, or repairing\" modify?"
  assumed := "Useful life: machinery, equipment, parts and accessories. Plating: supplies. Used or \
    consumed in the work: both (`S151318.n_exempt`)."

theorem jetQualifierReach_settled : Settled jetQualifierReach := sorry

end CaseLaw

end TxLaw.Rules.TX.ValuationTaxSalesAndRefunds
