import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code: long-arm "doing business", sanctions for
signed pleadings, turnover relief, and parties to a declaratory judgment

§§ 17.041–17.042, 10.001–10.005, 31.002 (with § 31.0025) and 37.001, 37.006,
from the official text, current through 2025.

**Modelled.**
* Who is a "nonresident" (§ 17.041) and the three acts that are doing business
  in Texas (§ 17.042).
* The certificate a signature makes (§ 10.001), the motion, show-cause order and
  fee award (§ 10.002), notice (§ 10.003), who may be sanctioned, how, and the
  limits (§ 10.004), and what the order must say (§ 10.005). Chapter 10 ends at
  § 10.005.
* Turnover (§ 31.002(a)–(h)), with the wage bar of § 31.0025, which applies
  "Notwithstanding any other law", and the manner of service that § 31.002(g)
  takes from Finance Code § 59.008.
* "Person" (§ 37.001) and parties and service in a declaratory proceeding
  (§ 37.006).

**Transition clauses.** The amendments to § 31.002 of 2005 (subsection (h)),
2017 (which took out the requirement that the property "cannot readily be
attached or levied on by ordinary legal process") and 2019 (justice courts)
each apply to the collection of any judgment, whenever it was rendered. The
text as it read when an earlier order was made is not modelled. Chapter 10 took
effect September 1, 1995; the transition clause of that act is not on disk and
is not modelled.

**Not modelled.** Service of process on a nonresident (§§ 17.043–17.045). Due
process, which limits how far § 17.042 reaches: "doing business" here is not
"subject to personal jurisdiction", and whether a tort was committed or a claim
arises from the business is left to the facts. Rule 13 of the Rules of Civil
Procedure and Chapter 9 (frivolous pleadings; § 9.012(h) gives way where
§ 10.004 applies). Turnover by a financial institution and its protection
(§ 31.010), receivers under chapter 64, and which property is exempt (a
finding). The rest of chapter 37, and the court's own notice to the attorney
general of a challenge to a state statute (Gov't Code § 402.010). "Reasonable
inquiry", "improper purpose", "due diligence" and what is sufficient to deter
are findings. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.LongArmSanctionsAndTurnover

open TxLaw.Rules

/-! ## § 17.041: "nonresident" -/

/-- The kinds of entity § 17.041(2) names. -/
inductive ForeignKind where
  | corporation | jointStockCompany | association | partnership
  deriving DecidableEq, Repr

inductive Defendant where
  /-- A natural person, and whether a resident of this state. -/
  | individual (resident : Bool)
  /-- A foreign corporation, joint-stock company, association or partnership. -/
  | foreign (kind : ForeignKind)
  /-- Anyone else. The definition only "includes", so whether such a defendant
  is a nonresident is a finding (a domestic company is not; a foreign limited
  liability company may well be). -/
  | other (nonresident : Bool)
  deriving DecidableEq, Repr

/-- § 17.041(1): "an individual who is not a resident of this state". -/
def s17_041_1 : Defendant → Bool
  | .individual resident => !resident
  | _ => false

/-- § 17.041(2): "a foreign corporation, joint-stock company, association, or
partnership". -/
def s17_041_2 : Defendant → Bool
  | .foreign _ => true
  | _ => false

/-- § 17.041: "'nonresident' includes" (1) and (2). -/
def isNonresident (d : Defendant) : Bool :=
  s17_041_1 d || s17_041_2 d ||
    (match d with
     | .other n => n
     | _ => false)

#guard isNonresident (.individual false) && !isNonresident (.individual true)
#guard isNonresident (.foreign .partnership) && isNonresident (.other true) &&
  !isNonresident (.other false)

/-! ## § 17.042: acts constituting business in this state -/

/-- A contract of the nonresident, made "by mail or otherwise": the means do
not matter. -/
structure Contract where
  /-- The other party is a Texas resident. -/
  withTexasResident : Bool
  /-- The nonresident is to perform in this state, in whole or in part. -/
  nonresidentPerformsInTexas : Bool := false
  /-- The Texas resident is to perform in this state, in whole or in part. -/
  residentPerformsInTexas : Bool := false
  deriving DecidableEq, Repr

/-- How the nonresident recruits. (3) names two routes: "directly or through an
intermediary located in this state". -/
inductive Channel where
  | directly
  | intermediaryInTexas
  | intermediaryOutsideTexas
  deriving DecidableEq, Repr

structure Recruiting where
  /-- The persons recruited are Texas residents. One is enough, since "the
  plural includes the singular" (Gov't Code § 311.012(b), applied by § 1.002). -/
  texasResident : Bool
  channel : Channel
  /-- Where the work is to be done. (3) says it does not matter. -/
  employmentInTexas : Bool := false
  deriving DecidableEq, Repr

structure Conduct where
  contracts : List Contract := []
  /-- A tort was committed by the nonresident "in whole or in part in this state". -/
  tortInTexas : Bool := false
  recruiting : List Recruiting := []
  /-- One of the "other acts that may constitute doing business". -/
  otherDoingBusiness : Bool := false
  deriving DecidableEq, Repr

/-- (1): "contracts by mail or otherwise with a Texas resident and either party
is to perform the contract in whole or in part in this state". -/
def s17_042_1 (c : Contract) : Bool :=
  c.withTexasResident && (c.nonresidentPerformsInTexas || c.residentPerformsInTexas)

/-- (2): "commits a tort in whole or in part in this state". -/
def s17_042_2 (c : Conduct) : Bool := c.tortInTexas

/-- (3): "recruits Texas residents, directly or through an intermediary located
in this state, for employment inside or outside this state". -/
def s17_042_3 (r : Recruiting) : Bool :=
  r.texasResident && (r.channel == .directly || r.channel == .intermediaryInTexas)

/-- One of (1)–(3). -/
def listedAct (c : Conduct) : Bool :=
  c.contracts.any s17_042_1 || s17_042_2 c || c.recruiting.any s17_042_3

/-- § 17.042: a nonresident does business in this state by a listed act, or by
another act that is doing business ("In addition to other acts"; the statute
reaches as far as due process allows, `CaseLaw.reachBeyondList_ruling`). -/
def doesBusiness (d : Defendant) (c : Conduct) : Bool :=
  isNonresident d && (listedAct c || c.otherDoingBusiness)

-- The Texas resident's performance in Texas is enough: "either party".
#guard s17_042_1 { withTexasResident := true, residentPerformsInTexas := true }
-- Performance in Texas under a contract with a non-Texan is not within (1).
#guard !s17_042_1 { withTexasResident := false, nonresidentPerformsInTexas := true }
#guard !s17_042_1 { withTexasResident := true }
#guard s17_042_2 { tortInTexas := true } && !s17_042_2 {}
-- Work abroad still counts; an intermediary outside Texas does not.
#guard s17_042_3 { texasResident := true, channel := .intermediaryInTexas }
#guard !s17_042_3 { texasResident := true, channel := .intermediaryOutsideTexas }
#guard doesBusiness (.foreign .corporation) { tortInTexas := true }
#guard !doesBusiness (.individual true) { tortInTexas := true }
#guard doesBusiness (.individual false) { otherDoingBusiness := true }

/-- **Where the recruit is to work does not matter.** -/
theorem employment_place_irrelevant (r : Recruiting) (b : Bool) :
    s17_042_3 { r with employmentInTexas := b } = s17_042_3 r := rfl

/-- **A listed act by a nonresident is always doing business.** -/
theorem listed_act_suffices (d : Defendant) (c : Conduct) (h : isNonresident d = true)
    (ha : listedAct c = true) : doesBusiness d c = true := by
  simp [doesBusiness, h, ha]

/-- **The section says nothing about a Texas resident.** -/
theorem resident_not_reached (c : Conduct) : doesBusiness (.individual true) c = false := rfl

/-! ## § 10.001: the certificate -/

/-- A contention in a pleading or motion, sorted as § 10.001(2)–(4) sort them.
The certificate is only "to the signatory's best knowledge, information, and
belief, formed after reasonable inquiry", so each field records how the matter
stood to that knowledge, information and belief, not how it later turned out: an
allegation the signatory reasonably believed supported has `evidentiarySupport`,
though it proves unsupported. -/
inductive Contention where
  /-- "claim, defense, or other legal contention". -/
  | legal (warrantedByExistingLaw nonfrivolousArgumentForChange : Bool)
  /-- "allegation or other factual contention". -/
  | factual (evidentiarySupport specificallyIdentified likelyAfterInquiry : Bool)
  /-- "denial ... of a factual contention". -/
  | denial (warrantedOnEvidence specificallyIdentified reasonablyBasedOnLack : Bool)
  /-- A general denial under Rule 92, Tex. R. Civ. P. (§ 10.004(f)). -/
  | generalDenial
  deriving DecidableEq, Repr

/-- The part of § 10.001 a filing breaks. -/
inductive Standard where
  /-- The lead-in: "formed after reasonable inquiry". -/
  | reasonableInquiry
  /-- (1). -/
  | improperPurpose
  /-- (2). -/
  | legalContention
  /-- (3). -/
  | factualContention
  /-- (4). -/
  | denial
  deriving DecidableEq, Repr

/-- (2): "warranted by existing law or by a nonfrivolous argument for the
extension, modification, or reversal of existing law or the establishment of new
law". -/
def s10_001_2 (existing argument : Bool) : Bool := existing || argument

/-- (3): "has evidentiary support or, for a specifically identified allegation or
factual contention, is likely to have evidentiary support after a reasonable
opportunity for further investigation or discovery". -/
def s10_001_3 (support identified likely : Bool) : Bool := support || (identified && likely)

/-- (4): "warranted on the evidence or, for a specifically identified denial, is
reasonably based on a lack of information or belief". -/
def s10_001_4 (warranted identified lack : Bool) : Bool := warranted || (identified && lack)

def Contention.meets : Contention → Bool
  | .legal e a => s10_001_2 e a
  | .factual s i l => s10_001_3 s i l
  | .denial w i l => s10_001_4 w i l
  | .generalDenial => true

def Contention.standard : Contention → Standard
  | .legal .. => .legalContention
  | .factual .. => .factualContention
  | .denial .. => .denial
  | .generalDenial => .denial

inductive PaperKind where
  | pleading
  | motion
  /-- A letter, affidavit or other paper: § 10.001 does not speak of it. -/
  | other
  deriving DecidableEq, Repr

structure Filing where
  kind : PaperKind
  /-- Signed "as required by the Texas Rules of Civil Procedure". -/
  signedAsRequired : Bool := true
  /-- The signatory's knowledge, information and belief was "formed after
  reasonable inquiry". The two fields below are also judged to that knowledge,
  information and belief. -/
  reasonableInquiry : Bool := true
  /-- Presented for an improper purpose, "including to harass or to cause
  unnecessary delay or needless increase in the cost of litigation". -/
  improperPurpose : Bool := false
  /-- The contentions, each judged to the signatory's best knowledge,
  information and belief. -/
  contentions : List Contention := []
  deriving DecidableEq, Repr

/-- Is there a certificate at all? A signed pleading or motion. -/
def certifies (f : Filing) : Bool := f.kind != .other && f.signedAsRequired

/-- (1)–(4): the items that fail. (1) is the improper purpose; (2)–(4) take
"each" contention, so one bad one is enough. -/
def failedItems (f : Filing) : List Standard :=
  (if f.improperPurpose then [.improperPurpose] else []) ++
    (f.contentions.filter fun c => !c.meets).map Contention.standard

/-- § 10.004(f): is the filing a general denial and nothing else? -/
def isGeneralDenialOnly (f : Filing) : Bool :=
  !f.contentions.isEmpty && f.contentions.all (· == .generalDenial)

/-- § 10.001 with § 10.004(f): the standards a filing violates. "The filing of a
general denial ... shall not be deemed a violation of this chapter": a filing
that is only a general denial violates nothing, and a general denial in a fuller
pleading excuses itself but not what is pleaded beside it.
**A choice:** a missing reasonable inquiry breaks the certificate even when every
item turns out to hold; it is listed by itself only then, so that a contention
unwarranted and uninquired is still a violation "of Section 10.001(2)" for
§ 10.004(d) (`CaseLaw.inquiryAlone`). -/
def violations (f : Filing) : List Standard :=
  if !certifies f || isGeneralDenialOnly f then []
  else if (failedItems f).isEmpty && !f.reasonableInquiry then [.reasonableInquiry]
  else failedItems f

def violates (f : Filing) : Bool := !(violations f).isEmpty

#guard s10_001_2 false true && !s10_001_2 false false
-- Likelihood helps only a specifically identified allegation.
#guard s10_001_3 false true true && !s10_001_3 false false true
#guard s10_001_4 false true true && !s10_001_4 false false true
#guard violations { kind := .pleading, contentions := [.legal true false, .factual false false true] }
  == [.factualContention]
#guard violations { kind := .motion, improperPurpose := true, contentions := [.legal true true] }
  == [.improperPurpose]
#guard violations { kind := .pleading, reasonableInquiry := false } == [.reasonableInquiry]
#guard violations { kind := .pleading, reasonableInquiry := false, contentions := [.legal false false] }
  == [.legalContention]
#guard !violates { kind := .other, improperPurpose := true }
#guard !violates { kind := .pleading, signedAsRequired := false, improperPurpose := true }
#guard !violates { kind := .pleading, contentions := [.generalDenial] }
#guard !violates { kind := .pleading, contentions := [.generalDenial], improperPurpose := true }
-- a groundless defense beside a general denial is still a violation
#guard violations { kind := .pleading, contentions := [.generalDenial, .legal false false] }
  == [.legalContention]

/-- **An improper purpose is a violation even if every contention is sound**,
unless the filing is a general denial and nothing else (§ 10.004(f)). -/
theorem improper_purpose_alone (f : Filing) (hc : certifies f = true)
    (hg : isGeneralDenialOnly f = false) (hp : f.improperPurpose = true) : violates f = true := by
  simp [violates, violations, failedItems, hc, hg, hp]

/-- **A filing that is only a general denial violates nothing.** -/
theorem general_denial_safe (f : Filing) (h : isGeneralDenialOnly f = true) :
    violates f = false := by
  simp [violates, violations, h]

/-- **A general denial excuses nothing pleaded beside it.** -/
theorem general_denial_excuses_only_itself (f : Filing) (c : Contention)
    (hm : c ∈ f.contentions) (hc : c.meets = false) (hs : certifies f = true) :
    violates f = true := by
  have hg : isGeneralDenialOnly f = false := by
    have : f.contentions.all (· == .generalDenial) = false := by
      rw [List.all_eq_false]
      refine ⟨c, hm, ?_⟩
      intro h
      have : c = .generalDenial := by simpa using h
      subst this
      simp [Contention.meets] at hc
    simp [isGeneralDenialOnly, this]
  have hf : c.standard ∈ failedItems f := by
    simp only [failedItems, List.mem_append, List.mem_map, List.mem_filter]
    exact Or.inr ⟨c, ⟨hm, by simp [hc]⟩, rfl⟩
  have hne : (failedItems f).isEmpty = false := by
    cases h : failedItems f with
    | nil => rw [h] at hf; cases hf
    | cons _ _ => rfl
  simp [violates, violations, hs, hg, hne]

/-- **A filing that meets every item after inquiry violates nothing.** -/
theorem sound_filing_safe (f : Filing) (hp : f.improperPurpose = false)
    (hi : f.reasonableInquiry = true) (hc : ∀ c ∈ f.contentions, c.meets = true) :
    violates f = false := by
  have h : f.contentions.filter (fun c => !c.meets) = [] := by
    rw [List.filter_eq_nil_iff]
    intro c hm; simp [hc c hm]
  simp [violates, violations, failedItems, hp, hi, h]

/-! ## §§ 10.002–10.003: how the question is raised -/

/-- § 10.002(a): "A party may make a motion for sanctions, describing the
specific conduct violating Section 10.001." -/
def s10_002a (movantIsParty describesConduct : Bool) : Bool := movantIsParty && describesConduct

/-- § 10.002(b): the court's own order "describing the specific conduct that
appears to violate Section 10.001 and direct the alleged violator to show
cause". -/
def s10_002b (describesConduct directsShowCause : Bool) : Bool :=
  describesConduct && directsShowCause

/-- What was spent, for § 10.002(c). -/
structure MotionCosts where
  /-- "reasonable expenses and attorney's fees incurred in presenting or
  opposing the motion". -/
  onTheMotion : Cents
  /-- "all costs for inconvenience, harassment, and out-of-pocket expenses
  incurred or caused by the subject litigation". -/
  ofTheLitigation : Cents
  deriving DecidableEq, Repr

/-- § 10.002(c): the most the court "may award" to a party. Only "a party
prevailing on a motion under this section", movant or opponent; the costs of the
litigation only "if no due diligence is shown" (a finding). -/
def s10_002c (onMotion prevailed noDueDiligenceShown : Bool) (c : MotionCosts) : Cents :=
  if onMotion && prevailed then
    c.onTheMotion + (if noDueDiligenceShown then c.ofTheLitigation else 0)
  else 0

/-- § 10.003: notice and a reasonable opportunity to respond are owed to "a
party who is the subject of a motion for sanctions under Section 10.002".
**A choice:** the words are read as they stand, so the section does not itself
reach a signatory who is not a party, or the court's own show-cause order, which
has its own occasion to respond (`CaseLaw.noticeToOthers`). -/
def s10_003_owed (onMotion subjectIsParty : Bool) : Bool := onMotion && subjectIsParty

/-- § 10.003: both halves, where owed. -/
def s10_003_met (onMotion subjectIsParty noticeOfAllegations opportunityToRespond : Bool) : Bool :=
  !s10_003_owed onMotion subjectIsParty || (noticeOfAllegations && opportunityToRespond)

#guard s10_002a true true && !s10_002a true false && !s10_002a false true
#guard s10_002b true true && !s10_002b true false
#guard s10_002c true true false ⟨500_00, 900_00⟩ == 500_00
#guard s10_002c true true true ⟨500_00, 900_00⟩ == 1400_00
#guard s10_002c true false true ⟨500_00, 900_00⟩ == 0 && s10_002c false true true ⟨500_00, 900_00⟩ == 0
#guard s10_003_met true true true true && !s10_003_met true true true false &&
  s10_003_met false true false false

/-- **Without a want of due diligence, only the motion's own expenses.** -/
theorem diligence_caps (m p : Bool) (c : MotionCosts) :
    s10_002c m p false c ≤ c.onTheMotion := by
  simp [s10_002c]; split
  · exact Nat.le_refl _
  · exact Nat.zero_le _

/-! ## § 10.004: sanctions -/

/-- (a): "on the person, a party represented by the person, or both". "Both" is
two sanctions, one on each. -/
inductive Target where
  | signatory
  | representedParty
  deriving DecidableEq, Repr

/-- (c). "A sanction may include any of the following", and "include" does not
limit (Gov't Code § 311.005(13)), so there are others. -/
inductive SanctionKind where
  /-- (c)(1): "a directive to the violator to perform, or refrain from
  performing, an act". -/
  | directive
  /-- (c)(2): "an order to pay a penalty into court". -/
  | penalty (amount : Cents)
  /-- (c)(3): an order to pay the other party's reasonable expenses, including
  attorney's fees, `incurred` "because of the filing of the pleading or motion". -/
  | expenses (amount incurred : Cents)
  /-- Not listed, and whether it is monetary. -/
  | other (monetary : Bool)
  deriving DecidableEq, Repr

def SanctionKind.monetary : SanctionKind → Bool
  | .directive => false
  | .penalty _ => true
  | .expenses _ _ => true
  | .other m => m

/-- (c)(3): no more than what the filing caused the other party to incur. -/
def s10_004c3 : SanctionKind → Bool
  | .expenses amount incurred => decide (amount ≤ incurred)
  | _ => true

structure Sanction where
  target : Target
  kind : SanctionKind
  /-- The violations this sanction is imposed for: the "conduct the court has
  determined violated Section 10.001" that it answers (§ 10.005). -/
  restsOn : List Standard
  /-- (b): it goes beyond "what is sufficient to deter repetition of the conduct
  or comparable conduct by others similarly situated". -/
  exceedsDeterrence : Bool := false
  deriving DecidableEq, Repr

/-- (d): "The court may not award monetary sanctions against a represented party
for a violation of Section 10.001(2)." It is the violation the money is awarded
for that counts, so another violation in the same filing does not open a (2)
award. **A choice:** one award resting on (2) and on another violation together
is not barred (`CaseLaw.awardOnSeveralViolations`). -/
def s10_004d_bars (s : Sanction) : Bool :=
  s.target == .representedParty && s.kind.monetary && s.restsOn.all (· == .legalContention)

/-- (a), and § 10.005: a sanction answers at least one violation of § 10.001, and
only violations the filing has. -/
def restsOnViolations (f : Filing) (s : Sanction) : Bool :=
  !s.restsOn.isEmpty && s.restsOn.all (fun v => (violations f).contains v)

/-- How the sanction came up, for (e). -/
structure Proceeding where
  onOwnInitiative : Bool
  /-- The day the court issued its order to show cause. -/
  showCauseIssued : Option Day := none
  /-- The first voluntary dismissal or settlement of the claims made by or
  against the party who, or whose attorney, is to be sanctioned. -/
  dismissalOrSettlement : Option Day := none
  deriving Repr

/-- § 10.002(b): on its own initiative the court proceeds by an order to show
cause. **A choice:** no sanction, monetary or not, is imposed on the court's own
initiative without that order, the one such route the chapter gives
(`CaseLaw.ownInitiativeWithoutOrder`). -/
def s10_002b_opened (p : Proceeding) : Bool := !p.onOwnInitiative || p.showCauseIssued.isSome

/-- (e): on its own initiative the court may not award money "unless the court
issues its order to show cause before a voluntary dismissal or settlement".
**A choice:** "before" is an earlier day, so an order issued the day of the
dismissal is not shown to be before it (`CaseLaw.sameDayShowCause`). -/
def s10_004e_bars (p : Proceeding) (s : Sanction) : Bool :=
  p.onOwnInitiative && s.kind.monetary &&
    !(match p.showCauseIssued, p.dismissalOrSettlement with
      | some o, some d => decide (o < d)
      | some _, none => true
      | none, _ => false)

/-- § 10.004(a)–(f): may this sanction be imposed for this filing? `represented`:
the signatory signed for the party to be sanctioned. -/
def maySanction (f : Filing) (represented : Bool) (p : Proceeding) (s : Sanction) : Bool :=
  violates f && restsOnViolations f s && (s.target == .signatory || represented) &&
    !s.exceedsDeterrence && s10_004c3 s.kind && s10_002b_opened p && !s10_004d_bars s &&
    !s10_004e_bars p s

/-- § 10.005: an order imposing a sanction "shall describe ... the conduct the
court has determined violated Section 10.001 and explain the basis for the
sanction imposed". -/
def s10_005 (describesConduct explainsBasis : Bool) : Bool := describesConduct && explainsBasis

def groundlessPleading : Filing := { kind := .pleading, contentions := [.legal false false] }
def onMotion : Proceeding := { onOwnInitiative := false }

#guard maySanction groundlessPleading true onMotion
  ⟨.signatory, .penalty 1000_00, [.legalContention], false⟩
#guard !maySanction groundlessPleading true onMotion
  ⟨.representedParty, .penalty 1000_00, [.legalContention], false⟩
#guard maySanction groundlessPleading true onMotion
  ⟨.representedParty, .directive, [.legalContention], false⟩
-- an improper purpose and a groundless claim: the client pays for the first, not the second
def improperAndGroundless : Filing := { groundlessPleading with improperPurpose := true }
#guard maySanction improperAndGroundless true onMotion
  ⟨.representedParty, .expenses 200_00 200_00, [.improperPurpose], false⟩
#guard !maySanction improperAndGroundless true onMotion
  ⟨.representedParty, .penalty 5000_00, [.legalContention], false⟩
#guard maySanction improperAndGroundless true onMotion
  ⟨.representedParty, .penalty 5000_00, [.improperPurpose, .legalContention], false⟩
-- a sanction answers a violation the filing has
#guard !maySanction groundlessPleading true onMotion
  ⟨.representedParty, .penalty 1_00, [.improperPurpose], false⟩
#guard !maySanction groundlessPleading true onMotion ⟨.signatory, .directive, [], false⟩
#guard !maySanction groundlessPleading true onMotion
  ⟨.signatory, .expenses 200_01 200_00, [.legalContention], false⟩
#guard !maySanction groundlessPleading true onMotion
  ⟨.signatory, .directive, [.legalContention], true⟩
#guard !maySanction groundlessPleading false onMotion
  ⟨.representedParty, .directive, [.legalContention], false⟩
def penaltyOnSigner : Sanction := ⟨.signatory, .penalty 1_00, [.legalContention], false⟩
def directiveOnSigner : Sanction := ⟨.signatory, .directive, [.legalContention], false⟩
-- Show cause on 1 March, nonsuit on 2 March: in time. The same day: not.
#guard maySanction groundlessPleading true
  ⟨true, some (date 2026 3 1), some (date 2026 3 2)⟩ penaltyOnSigner
#guard !maySanction groundlessPleading true
  ⟨true, some (date 2026 3 2), some (date 2026 3 2)⟩ penaltyOnSigner
-- A directive is not timed by (e), but the court's own route still needs its order.
#guard maySanction groundlessPleading true
  ⟨true, some (date 2026 3 2), some (date 2026 3 2)⟩ directiveOnSigner
#guard !maySanction groundlessPleading true ⟨true, none, none⟩ penaltyOnSigner
#guard !maySanction groundlessPleading true ⟨true, none, none⟩ directiveOnSigner
#guard s10_005 true true && !s10_005 true false

/-- **A represented party is never made to pay for an unwarranted legal position
alone**, whatever else is wrong with the filing. -/
theorem no_money_for_law_against_client (f : Filing) (r : Bool) (p : Proceeding) (s : Sanction)
    (hv : ∀ v ∈ s.restsOn, v = .legalContention) (ht : s.target = .representedParty)
    (hm : s.kind.monetary = true) : maySanction f r p s = false := by
  have : s.restsOn.all (· == .legalContention) = true := by
    rw [List.all_eq_true]
    intro v hv'
    simp [hv v hv']
  simp [maySanction, s10_004d_bars, this, ht, hm]

/-- **(e) does not limit a sanction sought by motion.** -/
theorem motion_not_limited_by_e (p : Proceeding) (s : Sanction) (h : p.onOwnInitiative = false) :
    s10_004e_bars p s = false := by
  simp [s10_004e_bars, h]

/-- **No violation, no sanction.** -/
theorem no_violation_no_sanction (f : Filing) (r : Bool) (p : Proceeding) (s : Sanction)
    (h : violates f = false) : maySanction f r p s = false := by
  simp [maySanction, h]

/-! ## § 31.002: turnover -/

/-- A piece of property, including a present or future right to property. -/
structure Asset where
  debtorOwns : Bool
  /-- "exempt from attachment, execution, or seizure for the satisfaction of
  liabilities" (a finding, for the liability being enforced). -/
  exempt : Bool := false
  /-- (b)(1): "in the debtor's possession". -/
  inDebtorPossession : Bool := false
  /-- (b)(1): "subject to the debtor's control". -/
  subjectToDebtorControl : Bool := false
  /-- (f): it is "the proceeds of, or the disbursement of, property exempt under
  any statute". -/
  proceedsOfExempt : Bool := false
  /-- § 31.0025: wages for the debtor's personal services not yet paid to the
  debtor, "in any form, including paycheck, cash, or property". -/
  unpaidWages : Bool := false
  deriving DecidableEq, Repr

/-- (a): the creditor is "entitled to aid" if a judgment creditor asks a court
"of appropriate jurisdiction, including a justice court" and the debtor owns
property that is not exempt. -/
def s31_002a (judgmentCreditor appropriateCourt : Bool) (assets : List Asset) : Bool :=
  judgmentCreditor && appropriateCourt && assets.any fun a => a.debtorOwns && !a.exempt

/-- (f): no order for the proceeds or disbursement of exempt property, except to
enforce "a child support obligation or a judgment for past due child support". -/
def s31_002f_bars (childSupport : Bool) (a : Asset) : Bool := a.proceedsOfExempt && !childSupport

/-- § 31.0025(a)–(c): no turnover of wages before they are paid, except for child
support. -/
def s31_0025_bars (childSupport : Bool) (a : Asset) : Bool := a.unpaidWages && !childSupport

/-- The property an order under this section may reach. The child support
exceptions lift the bars of (f) and § 31.0025 only: property still exempt is not
"nonexempt". -/
def reachable (childSupport : Bool) (a : Asset) : Bool :=
  a.debtorOwns && !a.exempt && !s31_002f_bars childSupport a && !s31_0025_bars childSupport a

inductive Person where
  | judgmentDebtor | thirdParty
  deriving DecidableEq, Repr

/-- To whom (b)(1) has the property turned over. -/
inductive Recipient where
  | sheriff | constable | other
  deriving DecidableEq, Repr

inductive Order where
  /-- (b)(1). -/
  | turnover (ordered : Person) (to : Recipient)
  /-- (b)(2): "otherwise apply the property to the satisfaction of the judgment". -/
  | otherwiseApply
  /-- (b)(3): a receiver with authority to take possession, sell and pay. -/
  | receiver
  deriving DecidableEq, Repr

/-- (b)(1)–(3): may the court make this order as to this property? (b)(1) orders
only "the judgment debtor", to a designated sheriff or constable, as to property
in the debtor's possession or control. Property a third party
holds may be ordered turned over if it is subject to the debtor's possession or
control (`CaseLaw.thirdPartyHeld_ruling`). -/
def s31_002b (childSupport : Bool) (a : Asset) (o : Order) : Bool :=
  reachable childSupport a &&
    match o with
    | .turnover who to_ =>
      who == .judgmentDebtor && (to_ == .sheriff || to_ == .constable) &&
        (a.inDebtorPossession || a.subjectToDebtorControl)
    | .otherwiseApply => true
    | .receiver => true

/-- (b)(3): the receiver pays the creditor the proceeds "to the extent required to
satisfy the judgment". -/
def s31_002b3_pays (proceeds unsatisfied : Cents) : Cents := min proceeds unsatisfied

/-- (c): enforcement "by contempt proceedings or by other appropriate means in
the event of refusal or disobedience". -/
def s31_002c (refused disobeyed : Bool) : Bool := refused || disobeyed

/-- Where the creditor moves. -/
inductive Vehicle where
  | sameProceeding
  | independentProceeding
  /-- Some other suit already pending, which did not render the judgment. -/
  | otherPendingSuit
  deriving DecidableEq, Repr

/-- (d): "in the same proceeding in which the judgment is rendered or in an
independent proceeding". **A choice:** a suit already pending that did not render
the judgment is not "the same proceeding", and is counted as an independent one
(`CaseLaw.pendingSuitIndependent`). -/
def s31_002d : Vehicle → Bool
  | .sameProceeding => true
  | .independentProceeding => true
  | .otherPendingSuit => true

/-- (e): "The judgment creditor is entitled to recover reasonable costs,
including attorney's fees." It is a creditor who obtains turnover relief that
recovers them (`CaseLaw.feesNeedSuccess_ruling`). -/
def s31_002e (judgmentCreditor obtainedRelief : Bool) : Bool := judgmentCreditor && obtainedRelief

/-- How the order of receivership reached a financial institution. -/
structure Service where
  certifiedCopy : Bool
  /-- Delivered or served "as otherwise required or permitted by law". -/
  lawfulManner : Bool
  /-- The institution has filed a registration naming a registered agent. -/
  registered : Bool
  /-- At the address designated as that of the registered agent. -/
  atRegisteredAgent : Bool := false
  deriving DecidableEq, Repr

/-- Finance Code § 59.008(a), (b), (d): the manner of service. A registered
institution is served at its registered agent's address; elsewhere is "not
effective". -/
def fi59_008 (s : Service) : Bool := s.lawfulManner && (!s.registered || s.atRegisteredAgent)

/-- (g): have a receiver's rights attached? For property a financial institution
holds for the debtor "as customer", not until it is served with a certified copy
of the order in that manner. -/
def s31_002g (heldByInstitution : Bool) (service : Option Service) : Bool :=
  !heldByInstitution ||
    (match service with
     | some s => s.certifiedCopy && fi59_008 s
     | none => false)

/-- (h): an order is not bad for failing to identify the property. -/
def s31_002h (orderValidOtherwise _identifiesProperty : Bool) : Bool := orderValidOtherwise

def car : Asset := { debtorOwns := true, inDebtorPossession := true }
def iraPayout : Asset := { car with proceedsOfExempt := true }
def paycheckDue : Asset := { car with unpaidWages := true }

#guard s31_002a true true [car] && !s31_002a true true [{ car with exempt := true }]
#guard !s31_002a true true [] && !s31_002a false true [car] && !s31_002a true false [car]
#guard s31_002b false car (.turnover .judgmentDebtor .constable)
#guard !s31_002b false car (.turnover .thirdParty .sheriff) &&
  !s31_002b false car (.turnover .judgmentDebtor .other)
#guard s31_002b false { debtorOwns := true } .receiver &&
  !s31_002b false { debtorOwns := true } (.turnover .judgmentDebtor .sheriff)
#guard !reachable false iraPayout && reachable true iraPayout
#guard !reachable false paycheckDue && reachable true paycheckDue
#guard !reachable true { car with exempt := true } && !reachable false { debtorOwns := false }
#guard s31_002b3_pays 900_00 500_00 == 500_00 && s31_002b3_pays 300_00 500_00 == 300_00
#guard s31_002c false true && !s31_002c false false
#guard s31_002d .sameProceeding && s31_002d .independentProceeding && s31_002d .otherPendingSuit
#guard s31_002e true true && !s31_002e true false
#guard s31_002g false none && !s31_002g true none
#guard s31_002g true (some ⟨true, true, true, true⟩) && !s31_002g true (some ⟨true, true, true, false⟩)
#guard s31_002g true (some { certifiedCopy := true, lawfulManner := true, registered := false })
#guard !s31_002g true (some { certifiedCopy := false, lawfulManner := true, registered := false })
#guard s31_002h true false

/-- **No order reaches exempt property or property the debtor does not own**,
even to collect child support. -/
theorem order_needs_nonexempt (cs : Bool) (a : Asset) (o : Order) (h : s31_002b cs a o = true) :
    a.debtorOwns = true ∧ a.exempt = false := by
  simp [s31_002b, reachable] at h
  exact ⟨h.1.1.1.1, h.1.1.1.2⟩

/-- **For child support, ownership and non-exemption are the whole test.** -/
theorem child_support_lifts_bars (a : Asset) :
    reachable true a = (a.debtorOwns && !a.exempt) := by
  simp [reachable, s31_002f_bars, s31_0025_bars]

/-- **A third party is never ordered to turn over under (b)(1).** -/
theorem third_party_not_ordered (cs : Bool) (a : Asset) (r : Recipient) :
    s31_002b cs a (.turnover .thirdParty r) = false := by
  simp [s31_002b]

/-! ## §§ 37.001 and 37.006: parties to a declaratory judgment -/

/-- The kinds § 37.001 lists, and the rest. -/
inductive PersonKind where
  | individual
  | partnership
  | jointStockCompany
  | unincorporatedAssociation
  | unincorporatedSociety
  | municipalCorporation
  /-- A "corporation of any character" that is not municipal. -/
  | otherCorporation
  /-- None of those listed. -/
  | unlisted
  deriving DecidableEq, Repr

/-- § 37.001: "'person' means" the listed kinds. -/
def s37_001 (k : PersonKind) : Bool := k != .unlisted

structure Claimant where
  kind : PersonKind
  /-- "have ... any interest". -/
  hasInterest : Bool := false
  /-- "or claim any interest". -/
  claimsInterest : Bool := false
  /-- The interest "would be affected by the declaration". -/
  wouldBeAffected : Bool
  madeParty : Bool
  deriving DecidableEq, Repr

/-- § 37.006(a), first sentence: "all persons who have or claim any interest that
would be affected by the declaration must be made parties". **A choice:**
"persons" has the meaning of § 37.001 (`CaseLaw.unlistedInterest`). -/
def s37_006a (c : Claimant) : Bool :=
  s37_001 c.kind && (c.hasInterest || c.claimsInterest) && c.wouldBeAffected

/-- Those who must be parties and are not. -/
def missingParties (cs : List Claimant) : List Claimant :=
  cs.filter fun c => s37_006a c && !c.madeParty

/-- § 37.006(a), second sentence: "A declaration does not prejudice the rights of
a person not a party to the proceeding." `false`: it cannot. -/
def mayPrejudice (c : Claimant) : Bool := c.madeParty

/-- Does a missing party take away the court's jurisdiction? The text says
"must", and gives the absent person's protection, not a consequence for the suit.
**A choice:** the missing joinder does not (`CaseLaw.nonJoinder`). Whether there
is a controversy between those before the court is a separate matter, not
modelled. -/
def nonJoinderDefeatsJurisdiction (_missing : List Claimant) : Bool := false

/-- What is alleged to be unconstitutional. -/
inductive Instrument where
  | statute | municipalOrdinance | franchise
  deriving DecidableEq, Repr

structure Challenge where
  /-- The proceeding "involves the validity of a municipal ordinance or franchise". -/
  ordinanceOrFranchiseValidity : Bool
  allegedUnconstitutional : Option Instrument := none
  deriving DecidableEq, Repr

/-- (b): "the municipality must be made a party and is entitled to be heard". -/
def s37_006b_municipality (c : Challenge) : Bool := c.ordinanceOrFranchiseValidity

/-- (b): the attorney general "must also be served with a copy of the proceeding
and is entitled to be heard" when "the statute, ordinance, or franchise is alleged
to be unconstitutional". **A choice:** in any such declaratory proceeding,
since "statute" would otherwise have nothing to refer to
(`CaseLaw.statuteOutsideOrdinance`). -/
def s37_006b_attorneyGeneral (c : Challenge) : Bool := c.allegedUnconstitutional.isSome

/-- The other reading: only within a proceeding about a municipal ordinance or
franchise, where the sentence begins. -/
def s37_006b_attorneyGeneralNarrow (c : Challenge) : Bool :=
  c.ordinanceOrFranchiseValidity && c.allegedUnconstitutional.isSome

def lienholder : Claimant :=
  { kind := .otherCorporation, claimsInterest := true, wouldBeAffected := true, madeParty := false }

#guard s37_001 .unincorporatedSociety && !s37_001 .unlisted
#guard s37_006a lienholder && !s37_006a { lienholder with wouldBeAffected := false }
#guard !s37_006a { lienholder with claimsInterest := false }
#guard missingParties [lienholder, { lienholder with madeParty := true }] == [lienholder]
#guard !mayPrejudice lienholder
#guard !nonJoinderDefeatsJurisdiction [lienholder]
#guard s37_006b_municipality ⟨true, none⟩ && !s37_006b_attorneyGeneral ⟨true, none⟩
#guard s37_006b_attorneyGeneral ⟨true, some .municipalOrdinance⟩

/-- **The two readings of the attorney general clause part ways** on a statute
challenged with no ordinance or franchise in the case. -/
theorem ag_readings_differ :
    ∃ c, s37_006b_attorneyGeneral c = true ∧ s37_006b_attorneyGeneralNarrow c = false :=
  ⟨⟨false, some .statute⟩, rfl, rfl⟩

/-- **The narrow reading is included in the one used.** -/
theorem narrow_le (c : Challenge) (h : s37_006b_attorneyGeneralNarrow c = true) :
    s37_006b_attorneyGeneral c = true := by
  simp [s37_006b_attorneyGeneralNarrow] at h
  exact h.2

/-- **One who is missing and had to be joined is not prejudiced.** -/
theorem missing_not_prejudiced (cs : List Claimant) (c : Claimant) (h : c ∈ missingParties cs) :
    mayPrejudice c = false := by
  simp [missingParties] at h
  exact h.2.2

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.CP, "17.041"), (.CP, "17.042"), (.CP, "10.001"), (.CP, "10.002"), (.CP, "10.003"),
   (.CP, "10.004"), (.CP, "10.005"), (.CP, "31.002"), (.CP, "31.0025"), (.CP, "37.001"),
   (.CP, "37.006"), (.CP, "1.002"), (.FI, "59.008"), (.GV, "311.005"), (.GV, "311.012")]

#guard citesExist cites

/-! ## Questions for case law -/

namespace CaseLaw

/-- `doesBusiness`. -/
def reachBeyondList : OpenQuestion where
  sections := [(.CP, "17.042")]
  question := "§ 17.042 lists three acts 'In addition to other acts that may constitute doing \
    business'. Is the statute's reach limited to the listed acts or acts like them?"
  assumed := "No: the list does not limit; another act that is doing business counts \
    (`Conduct.otherDoingBusiness`)."

def reachBeyondList_ruling : Ruling reachBeyondList :=
  { citation := "Goldstein v. Sabatino, No. 22-0678, slip op. at 13 (Tex. May 24, 2024)"
    opinion := 9974005
    court := .highest
    words := "because Texas’s long-arm statute extends personal jurisdiction as far as the \
      federal constitutional requirements allow, the “federal due process requirements shape \
      the contours of Texas courts’ jurisdictional reach.”"
    holding := "The long-arm statute reaches as far as federal due process allows, so the three \
      listed acts do not limit it."
    changed := false
    currency := "Section 17.042 has not been amended since 1985." }

/-- `violations`. -/
def inquiryAlone : OpenQuestion where
  sections := [(.CP, "10.001"), (.CP, "10.004")]
  question := "Is a signature without reasonable inquiry a violation of § 10.001 when every \
    contention turns out to be warranted and no purpose is improper?"
  assumed := "Yes, listed as a violation of the lead-in alone; where an item also fails, the \
    violation is of that item."

theorem inquiryAlone_settled : Settled inquiryAlone := sorry

/-- `s10_004d_bars`. -/
def awardOnSeveralViolations : OpenQuestion where
  sections := [(.CP, "10.004"), (.CP, "10.005")]
  question := "May one monetary sanction against a represented party rest on a violation of \
    § 10.001(2) together with another violation, though § 10.004(d) forbids awarding it for the \
    (2) violation?"
  assumed := "Yes. Only an award resting on (2) alone is barred."

theorem awardOnSeveralViolations_settled : Settled awardOnSeveralViolations := sorry

/-- `s10_002b_opened`. -/
def ownInitiativeWithoutOrder : OpenQuestion where
  sections := [(.CP, "10.002"), (.CP, "10.004")]
  question := "May a court on its own initiative impose a non-monetary sanction under Chapter 10 \
    without first entering the show-cause order § 10.002(b) describes?"
  assumed := "No. The court's own initiative proceeds by that order, whatever the sanction."

theorem ownInitiativeWithoutOrder_settled : Settled ownInitiativeWithoutOrder := sorry

/-- `s10_003_owed`. -/
def noticeToOthers : OpenQuestion where
  sections := [(.CP, "10.003"), (.CP, "10.002")]
  question := "§ 10.003 speaks of 'a party who is the subject of a motion for sanctions'. Does \
    it require notice and an opportunity to respond for an attorney who is not a party, or on the \
    court's own show-cause order?"
  assumed := "Not by § 10.003 itself; other law may require it."

theorem noticeToOthers_settled : Settled noticeToOthers := sorry

/-- `s10_004e_bars`. -/
def sameDayShowCause : OpenQuestion where
  sections := [(.CP, "10.004")]
  question := "Under § 10.004(e), is an order to show cause issued on the day of the voluntary \
    dismissal or settlement, but earlier that day, issued 'before' it?"
  assumed := "No: the rule is applied by days, and the order must be on an earlier day."

theorem sameDayShowCause_settled : Settled sameDayShowCause := sorry

/-- `s31_002e`. -/
def feesNeedSuccess : OpenQuestion where
  sections := [(.CP, "31.002")]
  question := "§ 31.002(e) says the judgment creditor 'is entitled to recover reasonable costs, \
    including attorney's fees' without saying on what condition. Must the creditor obtain \
    turnover relief?"
  assumed := "Yes: a creditor who obtains relief recovers them (`s31_002e`)."

def feesNeedSuccess_ruling : Ruling feesNeedSuccess :=
  { citation := "Stanley v. Reef Sec., Inc., 314 S.W.3d 659, 669 (Tex. App.—Dallas 2010, no pet.)"
    opinion := 1466562
    court := .appeals
    words := "A judgment creditor that is successful in obtaining turnover relief through a court \
      proceeding is entitled to recover reasonable costs, including attorney’s fees."
    holding := "A creditor who obtains turnover relief recovers reasonable costs and fees. \
      Conversely, fees awarded for turnover that should not have been ordered were an abuse of \
      discretion in Burns v. Miller, Hiersche, Martens & Hayward, P.C., 948 S.W.2d 317, 327–28 \
      (Tex. App.—Dallas 1997, writ denied)."
    changed := false
    currency := "Subsection (e) still gives the creditor 'reasonable costs, including attorney's \
      fees'; the 2017 and 2019 amendments changed (a) only." }

/-- `s31_002d`. -/
def pendingSuitIndependent : OpenQuestion where
  sections := [(.CP, "31.002")]
  question := "May a judgment creditor seek turnover under § 31.002(d) in a suit already pending \
    that did not render the judgment?"
  assumed := "Yes. Whatever is not the proceeding that rendered the judgment is an independent \
    proceeding."

theorem pendingSuitIndependent_settled : Settled pendingSuitIndependent := sorry

/-- `s31_002b`. -/
def thirdPartyHeld : OpenQuestion where
  sections := [(.CP, "31.002")]
  question := "Does § 31.002 reach the debtor's property that is in a third party's hands?"
  assumed := "Yes, property the debtor owns, though (b)(1) orders only the debtor, as to \
    property in the debtor's possession or control."

def thirdPartyHeld_ruling : Ruling thirdPartyHeld :=
  { citation := "Burns v. Miller, Hiersche, Martens & Hayward, P.C., 948 S.W.2d 317, 323–24 \
      (Tex. App.—Dallas 1997, writ denied)"
    opinion := 1711679
    court := .appeals
    words := "A trial court may order a judgment debtor to turn over nonexempt property that a \
      third party holds if the trial court makes a factual finding that the property is subject \
      to the possession or control of the judgment debtor."
    holding := "Property a third party holds may be ordered turned over by the debtor, on a \
      finding that it is subject to the debtor's possession or control."
    changed := false
    currency := "Decided before the amendments of 1999 to 2019; the opinion states (b)'s test of \
      the debtor's possession or control as it reads now." }

/-- `s37_006a`. -/
def unlistedInterest : OpenQuestion where
  sections := [(.CP, "37.001"), (.CP, "37.006")]
  question := "§ 37.001's list of 'person' does not name a trust, an estate or a state agency. \
    Must one that has an interest the declaration would affect be made a party under § 37.006(a)?"
  assumed := "Not by § 37.006(a): 'persons' there has the § 37.001 meaning."

theorem unlistedInterest_settled : Settled unlistedInterest := sorry

/-- `nonJoinderDefeatsJurisdiction`. Likely answered by *Brooks v. Northglen
Ass'n*, 141 S.W.3d 158, 162–63 (Tex. 2004): absent owners in sections that had a
party before the court did not deprive it of jurisdiction, though it could not
declare rights for sections with no party at all, for want of a controversy.
The opinion is not on disk as an opinion of that court (only a reporter copy
attached to a brief), so no `Ruling` quotes it. -/
def nonJoinder : OpenQuestion where
  sections := [(.CP, "37.006")]
  question := "When a person § 37.006(a) says 'must be made' a party is not joined, does the \
    court lack jurisdiction to render the declaration?"
  assumed := "No: the text protects the absent person's rights and states no jurisdictional \
    consequence."

def nonJoinder_ruling : Ruling nonJoinder where
  citation := "Indian Beach Prop. Owners' Ass'n v. Linden, 222 S.W.3d 682 (Tex. App.—Houston [1st Dist.] \
    2007)"
  opinion := 2004949
  court := .appeals
  words := "we hold that the failure to join the other property owners affected by the restrictive \
    covenants in this lawsuit did not deprive the trial court of jurisdiction to enter the \
    declaratory judgment"
  holding := "Not as a rule. Failure to join the other property owners affected by restrictive covenants \
    did not deprive the trial court of jurisdiction to render the declaratory judgment. \
    Complete relief could be given among those before it, and a declaration does not prejudice \
    a non-party (following Wilchester West and Brooks; Cooper says a person whose absence \
    defeats jurisdiction would be rare)."
  changed := false
  currency := "Sec. 37.006 has not been amended since its 1985 codification."

/-- `s37_006b_attorneyGeneral`. -/
def statuteOutsideOrdinance : OpenQuestion where
  sections := [(.CP, "37.006")]
  question := "Must the attorney general be served under § 37.006(b) when a statute is alleged \
    to be unconstitutional in a declaratory proceeding that involves no municipal ordinance or \
    franchise?"
  assumed := "Yes (`ag_readings_differ`)."

theorem statuteOutsideOrdinance_settled : Settled statuteOutsideOrdinance := sorry

end CaseLaw

end TxLaw.Rules.CP.LongArmSanctionsAndTurnover
