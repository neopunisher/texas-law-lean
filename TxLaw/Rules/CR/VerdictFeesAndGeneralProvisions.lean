import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 1.07, 3.01, 12.06, 37.10, 103.006:
# right to bail, words and phrases, presentment, informal verdicts, the bill of
# costs on transfer or appeal

Written from the official text as downloaded (current through the 89th
Legislature, 2nd Called Session, 2025).

**Modelled:**
* art. 1.07 (`Bail`): who the article makes eligible for bail, and the earlier
  text for a person arrested before January 1, 2022.
* art. 3.01 (`Words`): which meaning a word used in the code takes, and how far
  Gov't Code ch. 311 reaches it (§ 311.002).
* art. 12.06 (`Presentment`): when an indictment is "presented".
* art. 37.10 (`Verdict`): (a) the informal verdict; (b) the verdict that
  assesses both authorized and unauthorized punishment.
* art. 103.006 (`TransferBill`): the bill of costs when an action is
  transferred or appealed.

**Transition the codified text does not carry** (read from the session law):
S.B. 6, 87th Leg., 2nd C.S. (2021), § 2 rewrote art. 1.07. Under § 24 its
changes "apply only to a person who is arrested on or after" January 1, 2022;
"A person arrested before the effective date of this Act is governed by the law
in effect on the date the person was arrested" (modelled; the former words are
those the enrolled bill strikes).

**Version note:** art. 37.10(b) was added effective June 11, 1985. *Ex parte
Johnson*, 697 S.W.2d 605 (Tex. Crim. App. 1985), applied it to verdicts
returned before that day. No date is modelled: `Verdict.b` is the current rule.

**Not modelled:** the grounds for denying bail themselves (Tex. Const. art. I,
§§ 11-11d; arts. 17.152, 17.153 and other statutes), whether a statute that
permits denial is constitutional, the manner of granting bail after indictment
and the amount of bail; the definitions the code does give; absence from the
state and pendency, which toll limitations under art. 12.05 and are modelled
in `TxLaw.Rules.CR.CriminalLimitations` (art. 12.06 only says when an
indictment is presented); when an information is presented (art. 12.07);
delivery and record entry of an indictment (arts. 20A.303, 20A.304); what
makes a verdict "informal" or shows an intended acquittal; receiving and
polling (arts. 37.04, 37.05); which punishments a statute authorizes; whether a
cost is payable (art. 103.001, in `TxLaw.Rules.CR.CourtCostsAndRestitution`).
Art. 103.006 sets no fee: it is about sending the bill of costs. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.VerdictFeesAndGeneralProvisions

/-! ## Art. 1.07: right to bail -/

namespace Bail

/-- What art. 1.07, in either text, asks about the person. -/
structure Accused where
  /-- The day the person was arrested (S.B. 6, § 24). -/
  arrested : Day
  /-- "denial of bail is expressly permitted by the Texas Constitution" -/
  constitutionPermitsDenial : Bool := false
  /-- "or by other law" -/
  otherLawPermitsDenial : Bool := false
  /-- Former text: "capital offenses". -/
  capitalOffense : Bool := false
  /-- Former text: "when the proof is evident". -/
  proofEvident : Bool := false
  /-- "after indictment found upon examination of the evidence" -/
  indictmentFound : Bool := false
  deriving DecidableEq, Repr

/-- "Any person shall be eligible for bail unless denial of bail is expressly
permitted by the Texas Constitution or by other law." `false` means the
article's guarantee does not reach the person. It does not mean bail must be
denied. "Other law" is taken at its word (`CaseLaw.otherLawAlone`). -/
def current (x : Accused) : Bool := !(x.constitutionPermitsDenial || x.otherLawPermitsDenial)

/-- The text before S.B. 6: "All prisoners shall be bailable unless for capital
offenses when the proof is evident." -/
def former (x : Accused) : Bool := !(x.capitalOffense && x.proofEvident)

/-- January 1, 2022, when S.B. 6 took effect. -/
def sb6 : Day := date 2022 1 1

/-- The text that governs, by the day of arrest. -/
def eligible (x : Accused) : Bool := if sb6 ≤ x.arrested then current x else former x

/-- "This provision may not be construed to prevent bail after indictment found
upon examination of the evidence, in such manner as may be prescribed by law."
The indictment changes nothing in the answer, under either text. -/
theorem indictment_irrelevant (x : Accused) (b : Bool) :
    eligible { x with indictmentFound := b } = eligible x := rfl

/-- Since S.B. 6 the person is eligible exactly when neither source expressly
permits denial. -/
theorem current_iff (x : Accused) : current x = true ↔
    x.constitutionPermitsDenial = false ∧ x.otherLawPermitsDenial = false := by
  simp [current]

-- A noncapital charge for which a statute permits denial: guaranteed under the
-- former words to one arrested on December 31, 2021, not to one arrested on
-- January 1, 2022.
def heldUnderStatute : Accused := { arrested := date 2022 1 1, otherLawPermitsDenial := true }
#guard !eligible heldUnderStatute
#guard eligible { heldUnderStatute with arrested := date 2021 12 31 }
#guard eligible { arrested := date 2026 3 1 }
#guard !eligible { arrested := date 2026 3 1, constitutionPermitsDenial := true }
-- Former text: a capital charge with evident proof is not bailable; without it, it is.
#guard !eligible { arrested := date 2020 5 1, capitalOffense := true, proofEvident := true }
#guard eligible { arrested := date 2020 5 1, capitalOffense := true, indictmentFound := true }

end Bail

/-! ## Art. 3.01: words and phrases -/

namespace Words

/-- The meaning a word takes. -/
inductive Meaning where
  | specialDefinition | technical | commonLanguage
  deriving DecidableEq, Repr

/-- A word, phrase or term, as art. 3.01 and the question under it ask. -/
structure Term where
  /-- The code it is used in: the article speaks of "this Code". -/
  code : Code := .CR
  /-- "specially defined" -/
  speciallyDefined : Bool := false
  /-- It has "acquired a technical or particular meaning" (Gov't Code
  § 311.011(b)) without a definition. -/
  technicalMeaning : Bool := false
  /-- The latest Legislature that enacted, amended, revised or reenacted the
  provision in which the word is used (§ 311.002). The code itself was enacted by
  the 59th. -/
  legislature : Nat

/-- The article's words alone: "All words, phrases and terms used in this Code
are to be taken and understood in their usual acceptation in common language,
except where specially defined." `none`: not used in this code. -/
def art301 (t : Term) : Option Meaning :=
  if t.code != .CR then none
  else some (if t.speciallyDefined then .specialDefinition else .commonLanguage)

/-- Gov't Code § 311.002(1)-(2), as it bears on a provision of this code: the
chapter applies to "each amendment, repeal, revision, and reenactment of a code or
code provision by the 60th or a subsequent legislature". The code was enacted by
the 59th, so a provision unchanged since then is not reached. -/
def s311_002_reaches (t : Term) : Bool := 60 ≤ t.legislature

/-- The meaning computed here. A choice: where chapter 311 reaches the provision,
an undefined word with an acquired technical meaning takes that meaning, as
§ 311.011(b) directs, although art. 3.01 names only the special definition; where
it does not, art. 3.01 is applied as written (`CaseLaw.technicalMeaning`). -/
def meaning (t : Term) : Option Meaning :=
  if t.code != .CR then none
  else if t.speciallyDefined then some .specialDefinition
  else if t.technicalMeaning && s311_002_reaches t then some .technical
  else some .commonLanguage

/-- A special definition governs under either reading. -/
theorem special_governs (t : Term) (hc : t.code = .CR) (h : t.speciallyDefined = true) :
    meaning t = some .specialDefinition ∧ art301 t = some .specialDefinition := by
  simp [meaning, art301, hc, h]

/-- What is computed parts from art. 3.01's words alone exactly on an undefined
technical word in a provision of this code that chapter 311 reaches. -/
theorem readings_differ_iff (t : Term) : meaning t ≠ art301 t ↔
    t.code = .CR ∧ t.speciallyDefined = false ∧ t.technicalMeaning = true ∧
      60 ≤ t.legislature := by
  obtain ⟨c, s, k, n⟩ := t
  cases s <;> cases k <;> by_cases h : c = .CR <;> by_cases hn : 60 ≤ n <;>
    simp [meaning, art301, s311_002_reaches, h, hn]

-- "officers" (art. 3.03) and "public servant" (art. 3.04(2)) are specially
-- defined; "conviction" is not.
#guard meaning { speciallyDefined := true, legislature := 59 } == some .specialDefinition
#guard meaning { legislature := 59 } == some .commonLanguage &&
  art301 { legislature := 59 } == some .commonLanguage
#guard !s311_002_reaches { legislature := 59 } && s311_002_reaches { legislature := 60 }
#guard meaning { technicalMeaning := true, legislature := 60 } == some .technical
#guard art301 { technicalMeaning := true, legislature := 60 } == some .commonLanguage
-- A technical word in an article unchanged since 1965: chapter 311 does not reach it.
#guard meaning { technicalMeaning := true, legislature := 59 } == some .commonLanguage
#guard meaning { code := .PE, legislature := 63 } == none

end Words

/-! ## Art. 12.06: when an indictment is "presented" -/

namespace Presentment

/-- The two events art. 12.06 names, each with its day, `none` if it has not
happened. -/
structure Indictment where
  /-- "duly acted upon by the grand jury" -/
  dulyActedUpon : Option Day := none
  /-- "received by the court" (art. 20A.303: delivered "to the judge or court
  clerk"). -/
  receivedByCourt : Option Day := none

/-- "An indictment is considered as "presented" when it has been duly acted
upon by the grand jury and received by the court." Whether it has been by day
`d`. No file mark or record entry is asked for
(`CaseLaw.presentmentNeedsRecordEntry`). -/
def presented (x : Indictment) (d : Day) : Bool :=
  x.dulyActedUpon.any (· ≤ d) && x.receivedByCourt.any (· ≤ d)

/-- The day of presentment: the first day on which both have happened. This is
the day arts. 12.01-12.04 count to. -/
def presentedOn (x : Indictment) : Option Day :=
  match x.dulyActedUpon, x.receivedByCourt with
  | some a, some r => some (a.later r)
  | _, _ => none

/-- An indictment is presented by a day exactly when its day of presentment has
come. -/
theorem presented_iff (x : Indictment) (d : Day) :
    presented x d = true ↔ ∃ p, presentedOn x = some p ∧ p ≤ d := by
  obtain ⟨a, r⟩ := x
  cases a <;> cases r <;> simp [presented, presentedOn, Day.le_def, Day.later_n, Nat.max_le]

/-- Neither event alone presents it. -/
theorem both_needed (x : Indictment) (h : x.dulyActedUpon = none ∨ x.receivedByCourt = none)
    (d : Day) : presented x d = false := by
  rcases h with h | h <;> simp [presented, h]

-- Voted on March 2, delivered to the clerk on March 4: presented on March 4.
def voted : Indictment :=
  { dulyActedUpon := some (date 2026 3 2), receivedByCourt := some (date 2026 3 4) }
#guard presentedOn voted == some (date 2026 3 4)
#guard !presented voted (date 2026 3 3) && presented voted (date 2026 3 4)
#guard !presented { voted with receivedByCourt := none } (date 2026 12 31)

end Presentment

/-! ## Art. 37.10: informal verdict -/

namespace Verdict

/-- The jury's answer when its attention is called to an informality. -/
inductive Response where
  | consents | refuses
  deriving DecidableEq, Repr

/-- What art. 37.10(a) asks about a verdict. -/
structure InformalVerdict where
  /-- "If the verdict of the jury is informal". The text does not define it.
  Unauthorized punishment beside authorized punishment is not informality: (b)
  governs it (`CaseLaw.unauthorizedAsInformal`). -/
  informal : Bool
  /-- `none` until the jury has answered. -/
  response : Option Response := none
  /-- "unless it manifestly appear that the verdict is intended as an
  acquittal" -/
  manifestlyAcquittal : Bool := false
  deriving DecidableEq, Repr

/-- The step art. 37.10(a) gives. -/
inductive Course where
  /-- Not informal: (a) does not apply. -/
  | notEngaged
  /-- "its attention shall be called to it" -/
  | callAttention
  /-- "the verdict may, under the direction of the court, be reduced to the
  proper form" -/
  | mayReduceToProperForm
  /-- "it shall again retire to its room to deliberate" -/
  | retireToDeliberate
  /-- "the judgment shall be rendered accordingly, discharging the defendant" -/
  | acquit
  deriving DecidableEq, Repr

/-- (a). The acquittal exception stands in the sentence on refusal, so it is
read only there. -/
def a (v : InformalVerdict) : Course :=
  if !v.informal then .notEngaged
  else match v.response with
    | none => .callAttention
    | some .consents => .mayReduceToProperForm
    | some .refuses => if v.manifestlyAcquittal then .acquit else .retireToDeliberate

/-- Whether the court may send the jury out again on an informal verdict without
first getting a refusal: *Reese v. State*
(`CaseLaw.sendBackWithoutRefusal_ruling`). A choice: not where the verdict is
manifestly meant as an acquittal, which the text keeps from further
deliberation after a refusal. -/
def maySendBack (v : InformalVerdict) : Bool := v.informal && !v.manifestlyAcquittal

/-- (a) ends in acquittal on exactly one set of facts. -/
theorem a_acquit_iff (v : InformalVerdict) : a v = .acquit ↔
    v.informal = true ∧ v.response = some .refuses ∧ v.manifestlyAcquittal = true := by
  obtain ⟨i, r, m⟩ := v
  cases i <;> cases m <;> rcases r with _ | _ | _ <;> simp [a]

/-- A refusal always ends in more deliberation or in acquittal. -/
theorem refusal_retires_or_acquits (v : InformalVerdict) (h : v.informal = true)
    (hr : v.response = some .refuses) : a v = .retireToDeliberate ∨ a v = .acquit := by
  cases hm : v.manifestlyAcquittal <;> simp [a, h, hr, hm]

#guard a { informal := false } == .notEngaged
#guard a { informal := true } == .callAttention
#guard a { informal := true, response := some .consents } == .mayReduceToProperForm
#guard a { informal := true, response := some .refuses } == .retireToDeliberate
#guard a { informal := true, response := some .refuses, manifestlyAcquittal := true } == .acquit
#guard a { informal := true, response := some .consents, manifestlyAcquittal := true }
  == .mayReduceToProperForm
#guard maySendBack { informal := true } && !maySendBack { informal := false }

/-- What a part of a punishment verdict assesses. -/
inductive PartKind where
  | confinement | fine | communitySupervision
  /-- A direction that sentences run one after another. -/
  | consecutiveDirection
  | otherCondition
  deriving DecidableEq, Repr

/-- One part of the punishment the verdict assesses. -/
structure Part where
  kind : PartKind
  /-- "punishment that is authorized by law for the offense", as other statutes
  decide it. Each part is authorized or not as a whole
  (`CaseLaw.excessWithinOneItem`). -/
  authorizedForOffense : Bool
  deriving DecidableEq, Repr

/-- A jury has no power to stack sentences, so such a direction is never
authorized (*Nixon v. State*, `CaseLaw.cumulationIsPunishment_ruling`). -/
def Part.authorized (p : Part) : Bool :=
  p.kind != .consecutiveDirection && p.authorizedForOffense

/-- A verdict as (b) asks about it. -/
structure PunishmentVerdict where
  /-- "If the jury assesses punishment in a case" -/
  assessedByJury : Bool := true
  parts : List Part
  deriving DecidableEq, Repr

/-- (b): the jury assessed, "in the verdict", "both punishment that is
authorized by law for the offense and punishment that is not". Then "the court
shall reform the verdict": no consent of the jury is asked, and the court may
not send it back instead (*Nixon v. State*,
`CaseLaw.unauthorizedAsInformal_ruling`). -/
def mustReform (v : PunishmentVerdict) : Bool :=
  v.assessedByJury && v.parts.any Part.authorized && v.parts.any (fun p => !p.authorized)

/-- The verdict as (b) leaves it: "to show the punishment authorized by law and
to omit the punishment not authorized by law". -/
def b (v : PunishmentVerdict) : List Part :=
  if mustReform v then v.parts.filter Part.authorized else v.parts

/-- (b), last sentence: "If the trial court is required to reform a verdict
under this subsection and fails to do so, the appellate court shall reform the
verdict". -/
def appellateMustReform (v : PunishmentVerdict) (trialCourtReformed : Bool) : Bool :=
  mustReform v && !trialCourtReformed

/-- A reformed verdict holds only authorized punishment. -/
theorem reformed_all_authorized (v : PunishmentVerdict) (h : mustReform v = true) :
    ∀ p ∈ b v, p.authorized = true := by
  intro p hp
  simp only [b, h, ite_true, List.mem_filter] at hp
  exact hp.2

/-- Reforming never drops authorized punishment. -/
theorem authorized_survives (v : PunishmentVerdict) (p : Part) (hp : p ∈ v.parts)
    (ha : p.authorized = true) : p ∈ b v := by
  unfold b; split
  · exact List.mem_filter.mpr ⟨hp, ha⟩
  · exact hp

/-- (b) needs both kinds: a verdict with nothing authorized is left as it is,
and (b) says nothing of what to do with it. -/
theorem nothing_authorized_untouched (v : PunishmentVerdict)
    (h : ∀ p ∈ v.parts, p.authorized = false) : b v = v.parts := by
  have : v.parts.any Part.authorized = false := by
    simpa [List.any_eq_false] using h
  simp [b, mustReform, this]

/-- The omitting reading of an item over its limit, `lawfulMax`: the item is not
authorized, so all of it goes. -/
def itemOmitted (assessed lawfulMax : Nat) : Option Nat :=
  if assessed ≤ lawfulMax then some assessed else none

/-- The other reading: only the excess is "punishment not authorized". -/
def itemCut (assessed lawfulMax : Nat) : Option Nat := some (min assessed lawfulMax)

/-- **Two answers** for every item over its limit, and one otherwise. -/
theorem excess_readings_agree_iff (assessed lawfulMax : Nat) :
    itemOmitted assessed lawfulMax = itemCut assessed lawfulMax ↔ assessed ≤ lawfulMax := by
  unfold itemOmitted itemCut
  split
  · rename_i h; simp [h, Nat.min_eq_left h]
  · rename_i h; simp [h]

-- Ten years and a fine the statute does not allow: the fine is omitted, by the
-- trial court or else on appeal.
def withBadFine : PunishmentVerdict :=
  { parts := [⟨.confinement, true⟩, ⟨.fine, false⟩] }
#guard mustReform withBadFine && b withBadFine == [⟨.confinement, true⟩]
#guard appellateMustReform withBadFine false && !appellateMustReform withBadFine true
-- Nixon: authorized years with a note that they run consecutively.
#guard b { parts := [⟨.confinement, true⟩, ⟨.consecutiveDirection, true⟩] }
  == [⟨.confinement, true⟩]
-- Punishment assessed by the judge, or nothing authorized: (b) does not apply.
#guard !mustReform { withBadFine with assessedByJury := false }
#guard !mustReform { parts := [⟨.fine, false⟩] }
#guard !mustReform { parts := [⟨.confinement, true⟩] }
#guard itemOmitted 15_000_00 10_000_00 == none
#guard itemCut 15_000_00 10_000_00 == some 10_000_00

end Verdict

/-! ## Art. 103.006: transfer of bill of costs -/

namespace TransferBill

/-- What happened to the action, with the court it went to. -/
inductive Move where
  /-- "transferred from one court to another" -/
  | transferred (to : Nat)
  /-- "or is appealed" -/
  | appealed (to : Nat)
  /-- Neither. -/
  | stays
  deriving DecidableEq, Repr

/-- The court "to which the action or proceeding is transferred or appealed". -/
def destination : Move → Option Nat
  | .transferred c | .appealed c => some c
  | .stays => none

/-- The bill of costs, as the article asks about it. -/
structure CostBill where
  /-- "an officer of the court shall certify and sign" -/
  byOfficerOfCourt : Bool
  /-- "certify" -/
  certified : Bool
  /-- "and sign" -/
  signed : Bool
  /-- "stating the costs that have accrued" -/
  statesAccruedCosts : Bool
  /-- The court it was sent to, if it was sent. -/
  sentTo : Option Nat
  deriving DecidableEq, Repr

/-- "If a criminal action or proceeding is transferred from one court to another
or is appealed, an officer of the court shall certify and sign a bill of costs
stating the costs that have accrued and send the bill of costs to the court to
which the action or proceeding is transferred or appealed." Whether the
article's duty is met. It sets no time (`CaseLaw.billPreparedLater_ruling`). -/
def complied (m : Move) (bill : Option CostBill) : Bool :=
  match destination m with
  | none => true
  | some c => bill.any fun x =>
      x.byOfficerOfCourt && x.certified && x.signed && x.statesAccruedCosts && x.sentTo == some c

/-- A transfer or an appeal with no bill is never compliance; an action that
stays owes none. -/
theorem no_bill (m : Move) : complied m none = true ↔ m = .stays := by
  cases m <;> simp [complied, destination]

/-- Transfer and appeal ask the same of the officer. -/
theorem transfer_as_appeal (c : Nat) (bill : Option CostBill) :
    complied (.transferred c) bill = complied (.appealed c) bill := rfl

def goodBill : CostBill :=
  { byOfficerOfCourt := true, certified := true, signed := true, statesAccruedCosts := true,
    sentTo := some 2 }
#guard complied (.transferred 2) (some goodBill) && complied (.appealed 2) (some goodBill)
#guard !complied (.appealed 3) (some goodBill)
#guard !complied (.appealed 2) (some { goodBill with certified := false })
#guard !complied (.appealed 2) (some { goodBill with signed := false })
#guard complied .stays none && !complied (.transferred 2) none

end TransferBill

/-! ## Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "1.07"), (.CR, "3.01"), (.CR, "3.03"), (.CR, "3.04"), (.CR, "12.04"), (.CR, "12.05"),
   (.CR, "12.06"), (.CR, "12.07"), (.CR, "17.152"), (.CR, "17.153"), (.CR, "20A.303"),
   (.CR, "20A.304"), (.CR, "21.02"), (.CR, "37.04"), (.CR, "37.05"), (.CR, "37.07"),
   (.CR, "37.10"), (.CR, "103.001"), (.CR, "103.006"), (.CN, "1.11"), (.CN, "1.11a"),
   (.CN, "1.11b"), (.CN, "1.11c"), (.CN, "1.11d"), (.GV, "311.002"), (.GV, "311.011")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The cited section whose amendment a dated claim accounts for: `Bail.eligible`
reads the text by the day of arrest. -/
def versioned : List (Code × String) := [(.CR, "1.07")]

/-! ## Questions for case law -/

namespace CaseLaw

/-- `Bail.current` depends on this. -/
def otherLawAlone : OpenQuestion where
  sections := [(.CR, "1.07"), (.CN, "1.11")]
  question := "Does a statute that expressly permits denial of bail take a person outside \
    art. 1.07 where no provision of the Constitution authorizes the denial?"
  assumed := "Yes, as far as art. 1.07 goes: 'or by other law' (`Bail.current`). The block \
    does not say the statute is constitutional or that bail may then be denied."

/-- `Words.meaning` depends on this (`Words.readings_differ_iff`). -/
def technicalMeaning : OpenQuestion where
  sections := [(.CR, "3.01"), (.GV, "311.002"), (.GV, "311.011")]
  question := "Does a word used in the Code of Criminal Procedure that has acquired a \
    technical meaning, and is not specially defined, take that meaning rather than its usual \
    one in common language under art. 3.01?"
  assumed := "Yes in a provision enacted, amended or reenacted by the 60th Legislature or \
    later, by Gov't Code §§ 311.002 and 311.011(b); no in a provision unchanged since the 59th \
    enacted the code, where art. 3.01 is applied as written (`Words.meaning`)."

/-- `Presentment.presented` depends on this. -/
def presentmentNeedsRecordEntry : OpenQuestion where
  sections := [(.CR, "12.06"), (.CR, "20A.304")]
  question := "Must an indictment be file-marked, or its presentment entered in the court's \
    record under art. 20A.304, before it is 'presented' under art. 12.06?"
  assumed := "No: action by the grand jury and receipt by the court are all art. 12.06 asks."

/-- `Verdict.maySendBack` depends on this. -/
def sendBackWithoutRefusal : OpenQuestion where
  sections := [(.CR, "37.10")]
  question := "Art. 37.10(a) sends the jury back to deliberate 'If the jury refuses to have \
    the verdict altered'. May the court send it back on an informal verdict without first \
    seeking its consent to an alteration?"
  assumed := "Yes (`Verdict.maySendBack`)."

/-- `Verdict.mustReform` depends on this. -/
def unauthorizedAsInformal : OpenQuestion where
  sections := [(.CR, "37.10")]
  question := "Where a punishment verdict assesses both authorized and unauthorized \
    punishment, may the court treat it as informal and send the jury back, instead of \
    reforming it under art. 37.10(b)?"
  assumed := "No: (b) says 'shall reform' (`Verdict.mustReform`)."

/-- `Verdict.Part.authorized` depends on this. -/
def cumulationIsPunishment : OpenQuestion where
  sections := [(.CR, "37.10")]
  question := "Is a jury's written direction that its terms of confinement run consecutively \
    'punishment that is not authorized by law' that art. 37.10(b) omits?"
  assumed := "Yes (`Verdict.Part.authorized`)."

/-- `Verdict.Part` depends on this (`Verdict.excess_readings_agree_iff`). -/
def excessWithinOneItem : OpenQuestion where
  sections := [(.CR, "37.10")]
  question := "Where one item of punishment exceeds its lawful maximum, does art. 37.10(b) \
    omit the whole item or only the excess?"
  assumed := "The whole item (`Verdict.itemOmitted`), on this block's reading of the words \
    alone. Ex parte Johnson, 697 S.W.2d 605, did not decide it: the fine it struck was not \
    allowed at all on enhanced punishment, though Nixon v. State (2016) describes it as over \
    a maximum. Nixon's footnote 47 contrasts courts of appeals that omitted an entire fine \
    (Russell, Bennett) with others that reduced over-limit punishment to the statutory \
    maximum (Vance, Howard), against this reading; none of the four was read for this block, \
    and Nixon reserved the question."

/-- `TransferBill.complied` asks nothing about when the bill was made. -/
def billPreparedLater : OpenQuestion where
  sections := [(.CR, "103.006")]
  question := "May the bill of costs that art. 103.006 calls for on appeal be prepared after \
    the record has gone up and be added to it by a supplemental clerk's record?"
  assumed := "Yes: art. 103.006 sets no time (`TransferBill.complied`)."

def sendBackWithoutRefusal_ruling : Ruling sendBackWithoutRefusal where
  citation := "Reese v. State, 773 S.W.2d 314, 317 (Tex. Crim. App. 1989)"
  opinion := 2466414
  court := .highest
  words := "It is not only within the power, but it is the duty of the trial judge, to reject \
    an informal or insufficient verdict, call to the attention of the jury the informality or \
    insufficiency, and have the same corrected with their consent, or send them out again to \
    consider their verdict."
  holding := "The court must not receive an informal verdict; it may have the jury correct it \
    by consent or send the jury out again."
  changed := false
  currency := "Art. 37.10 was last amended in 1985, before this decision, and the amendment \
    added (b). Nixon v. State (Tex. Crim. App. 2016) quotes the sentence."

def unauthorizedAsInformal_ruling : Ruling unauthorizedAsInformal where
  citation := "Nixon v. State, Nos. PD-0851-14 & PD-0852-14, slip op. at 6 (Tex. Crim. App. \
    Feb. 24, 2016)"
  opinion := 3180626
  court := .highest
  words := "And in the event of a partially authorized verdict, a trial judge has no choice \
    but to reform the verdict to show the punishment authorized by law and to omit the \
    punishment not authorized by law."
  holding := "A partly unauthorized punishment verdict is governed by (b), not by the \
    informal-verdict rule of (a): the court must reform it."
  changed := false
  currency := "Art. 37.10 has not been amended since 1985."

def cumulationIsPunishment_ruling : Ruling cumulationIsPunishment where
  citation := "Nixon v. State, Nos. PD-0851-14 & PD-0852-14, slip op. at 14 (Tex. Crim. App. \
    Feb. 24, 2016)"
  opinion := 3180626
  court := .highest
  words := "the jury intended that the cumulation serve a punitive purpose, and those \
    additions should be considered punishment for purposes of this statute."
  holding := "A jury's direction to stack the terms it assesses is unauthorized punishment, \
    which the court omits under (b)."
  changed := false
  currency := "Art. 37.10 has not been amended since 1985."

def billPreparedLater_ruling : Ruling billPreparedLater where
  citation := "Johnson v. State, 423 S.W.3d 385, 392 (Tex. Crim. App. 2014)"
  opinion := 9812446
  court := .highest
  words := "We conclude that a bill of costs is a relevant item that if omitted from the \
    record, can be prepared and added to the record via a supplemental clerk’s record."
  holding := "A bill of costs left out of the appellate record may be prepared and added by \
    supplement."
  changed := false
  currency := "Art. 103.006 has not been amended since it was added in 1985."

def otherLawAlone_statute : StatuteAnswer otherLawAlone where
  citation := "Tex. Code Crim. Proc. art. 1.07"
  code := .CR
  sect := "1.07"
  words := "Any person shall be eligible for bail unless denial of bail is expressly permitted by the \
    Texas Constitution or by other law."
  holding := "Yes, as far as art. 1.07 goes. The disjunctive 'or by other law' means an express \
    statutory permission removes the article's guarantee without a constitutional provision. \
    Whether the statute survives Tex. Const. art. I, § 11 is a separate question."
  changed := false

theorem technicalMeaning_settled : Settled technicalMeaning := sorry
theorem presentmentNeedsRecordEntry_settled : Settled presentmentNeedsRecordEntry := sorry
theorem excessWithinOneItem_settled : Settled excessWithinOneItem := sorry

end CaseLaw

end TxLaw.Rules.CR.VerdictFeesAndGeneralProvisions
