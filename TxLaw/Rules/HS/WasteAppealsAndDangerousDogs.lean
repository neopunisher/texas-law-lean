import TxLaw.Rules.WA.OverflowAndCommissionReview

/-!
# Health and Safety Code §§ 361.321 and 822.005: solid waste appeals, and attack by a dog

From the official text as downloaded (current through 2025). Two unrelated
sections that Texas courts cite often.

**Modelled.**
* § 361.321(a)–(e), all five subsections: who may appeal, where, by when, service
  of citation for local appeals, diligent prosecution and abandonment, and the
  issue on appeal. Also the appeal § 361.322(a) gives a person subject to an order
  under § 361.272. Read with it: "person affected" (§ 361.003(24)), the political
  subdivisions of § 361.165, the exception that (e) takes from § 361.322 (its
  subsections (g) and (h)), and the time of Water Code § 5.351, which
  `TxLaw/Rules/WA/OverflowAndCommissionReview.lean` already computes and this
  file borrows.
* § 822.005(a)–(d), all four subsections, with the definitions they turn on
  (§§ 822.001, 822.0011, 822.041, 822.042(g); Penal Code §§ 1.07(46), 6.03), who
  may destroy the dog (§ 822.004), every defense and affirmative defense of
  § 822.006, and what each of the two labels asks of the proof (Penal Code
  §§ 2.03–2.04, by § 1.03(b)).

**Dates.**
* S.B. 211 (87th Leg., 2021), effective September 1, 2021, amended § 361.321(a)
  and (c) and has no transition clause. Before it, a commission appeal was filed
  "not later than the 30th day after the date of the ruling" under (c), which
  also required service of citation within 30 days. Both texts are computed,
  chosen by the day of the act appealed (`CaseLaw.formerTextByActDate`).
* § 822.005 as an offense, and § 822.006, date from H.B. 1355 (80th Leg., 2007),
  which applies only to an offense committed on or after September 1, 2007; one
  with any element before that date is under the former law (§ 9 of the Act),
  which defined no such offense in this section. S.B. 219 (2015) reworded
  § 822.006(d) ("disabled" became "a person with a disability").
* A deadline whose last day is a Saturday, Sunday or legal holiday is extended
  (Gov't Code § 311.014(b), which § 1.002 makes applicable).

**Not modelled.**
* The rest of the appeal of an administrative order under § 361.322
  (diligence, rehearing, joinder, finality, injunction, apportionment). The
  Administrative Procedure Act's
  requirements (Gov't Code § 2001.171 and following), including who is sent a
  copy of the petition. On whom citation of a local appeal is served, and what
  follows if it is late: the section does not say.
* Whether an injury or damage was "demonstrated", what "reasonable diligence",
  "good and sufficient cause" and a county "adjacent or contiguous" are:
  findings.
* Seizure, hearing and destruction of a dog without a conviction (§§ 822.002,
  822.003), the duties of a dangerous dog's owner and the determination that a
  dog is dangerous (§§ 822.042–822.0424, apart from § 822.042(g)), the other
  offenses (§§ 822.012, 822.044, 822.045), causation (Penal Code § 6.04), double
  jeopardy, and civil liability.
* What "unprovoked", "criminal negligence" as a finding, and the "reasonable
  person" of § 822.001(4) require on given facts.

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.HS.WasteAppealsAndDangerousDogs

open TxLaw.Rules.WA.OverflowAndCommissionReview
  (Challenge TrialCourt closed thirtiethDay lastDay exhaustionMet properCourt oneYearLastDay)

/-! ## § 361.321(a)–(b): who may appeal what -/

/-- A political subdivision other than a county, and what § 361.165 asks of it. -/
structure Subdivision where
  /-- (a)(1): the number of counties in which it has territory. -/
  counties : Nat
  /-- (a)(2): "has been granted the power by the legislature to regulate solid
  waste handling or disposal practices or activities". -/
  grantedPower : Bool
  /-- (b): its governing body has, "by resolution", assumed the exclusive
  authority. -/
  assumedByResolution : Bool
  /-- (d)(2): the resolution is still effective. -/
  resolutionEffective : Bool
  deriving DecidableEq, Repr

/-- § 361.165: a subdivision "exercising the authority granted". (a): "has
jurisdiction of territory in more than one county; and" has the power; (b) and
(d)(2): it has assumed the authority by a resolution still effective. -/
def exercises361165 (s : Subdivision) : Bool :=
  decide (1 < s.counties) && s.grantedPower && s.assumedByResolution && s.resolutionEffective

#guard exercises361165 ⟨2, true, true, true⟩ && !exercises361165 ⟨1, true, true, true⟩
  && !exercises361165 ⟨2, true, false, true⟩ && !exercises361165 ⟨2, true, true, false⟩

/-- Whose "ruling, order, decision, or other act" it is. -/
inductive Actor where
  | commission
  | county
  | subdivision (s : Subdivision)
  /-- Any other body: § 361.321 gives no appeal from it. -/
  | otherBody
  deriving DecidableEq, Repr

/-- (b): "a county, or ... a political subdivision exercising the authority
granted by Section 361.165". -/
def isLocal : Actor → Bool
  | .county => true
  | .subdivision s => exercises361165 s
  | .commission | .otherBody => false

/-- (a) and (b): the acts § 361.321 lets a person affected appeal. -/
def appealLies (a : Actor) : Bool := a == .commission || isLocal a

#guard appealLies .commission && appealLies .county && !appealLies .otherBody
  && appealLies (.subdivision ⟨3, true, true, true⟩) && !appealLies (.subdivision ⟨1, true, true, true⟩)

/-- What § 361.003(24) asks of one who would be a "person affected". -/
structure Complainant where
  /-- "demonstrates that the person has suffered or will suffer actual injury or
  economic damage". -/
  demonstratesInjury : Bool
  localGovernment : Bool := false
  /-- (A): "a resident of a county, or a county adjacent or contiguous to the
  county, in which a solid waste facility is to be located". -/
  residentThereOrAdjacent : Bool := false
  /-- (B): "doing business or owns land in the county or adjacent or contiguous
  county". -/
  businessOrLandThere : Bool := false
  /-- § 361.322(a): a "person subject to an administrative order under Section
  361.272", the order appealed. -/
  subjectToOrder : Bool := false
  deriving DecidableEq, Repr

/-- § 361.003(24): actual injury or economic damage, "and, if the person is not a
local government", (A) or (B).

A choice: this chapter definition governs "person affected" in § 361.321(a)–(b).
Section 361.003 gives its definitions "unless the context requires a different
definition" (`CaseLaw.personAffectedDefinition`). -/
def personAffected (c : Complainant) : Bool :=
  c.demonstratesInjury && (c.localGovernment || c.residentThereOrAdjacent || c.businessOrLandThere)

#guard personAffected { demonstratesInjury := true, residentThereOrAdjacent := true }
  && personAffected { demonstratesInjury := true, localGovernment := true }
  && !personAffected { demonstratesInjury := true }
  && !personAffected { demonstratesInjury := false, businessOrLandThere := true }

/-- The court the petition is filed in. -/
structure Forum where
  court : TrialCourt
  county : String
  /-- The court has "jurisdiction in the county or political subdivision" whose
  act is appealed. -/
  jurisdictionThere : Bool := false
  deriving DecidableEq, Repr

/-- (a): "a district court of Travis County" for the commission. (b): "a district
court with jurisdiction in the county or political subdivision". `false` where no
appeal lies. -/
def properForum (a : Actor) (f : Forum) : Bool :=
  match a with
  | .commission => properCourt f.court f.county
  | _ => isLocal a && f.court == .district && f.jurisdictionThere

#guard properForum .commission ⟨.district, "Travis", false⟩
  && !properForum .commission ⟨.district, "Harris", true⟩
  && properForum .county ⟨.district, "Harris", true⟩
  && !properForum .county ⟨.district, "Travis", false⟩

/-! ## § 361.321(a) and (c): by when -/

/-- S.B. 211 took effect September 1, 2021. -/
def sb211Effective : Day := date 2021 9 1

/-- The act appealed. -/
structure Action where
  actor : Actor
  /-- "the date of the ruling, order, decision, or other act". -/
  acted : Day
  /-- For a commission act, what Water Code § 5.351 counts from: its effective
  date, the day it was performed, or the executive director's decision. Unless
  said otherwise, a ruling effective the day it was made. -/
  challenge : Challenge := .commission (.ruling acted)
  /-- The petition is the appeal § 361.322(a) gives from an administrative order
  issued under § 361.272. Another person affected by the same order appeals under
  § 361.321(a) and is entered with `false`. -/
  order272 : Bool := false
  /-- For such an order, "the date of receipt, hand delivery, or publication
  service of the order", which the former § 361.322(a) counted from. -/
  orderReceived : Day := acted
  deriving DecidableEq, Repr

/-- The current text governs. A choice: by the day of the act appealed, S.B. 211
having no transition clause (`CaseLaw.formerTextByActDate`). -/
def underSB211 (x : Action) : Bool := sb211Effective ≤ x.acted

/-- The last day to file.

(a), as amended: a commission appeal is filed "in the time required by Section
5.351, Water Code". (c): "A petition described by Subsection (b) must be filed
not later than the 30th day after the date of the ruling, order, decision, or
other act". Before S.B. 211, (c)'s 30 days from the date of the act governed
both kinds, "Except as provided by Section 361.322(a)", which then gave an order
under § 361.272 until "before the 46th day after the date of receipt, hand
delivery, or publication service of the order": the 45th day is the last.

`none` where no day is fixed: no appeal lies (`appealLies`), or an authorized
appeal to the commission is still undecided under § 5.351(c). -/
def filingLastDay (holiday : Holidays) (x : Action) : Option Day :=
  match x.actor with
  | .commission =>
    if underSB211 x then lastDay holiday x.challenge
    else if x.order272 then some ((x.orderReceived.plus 45).rollPast (closed holiday))
    else some (thirtiethDay holiday x.acted)
  | a => if isLocal a then some (thirtiethDay holiday x.acted) else none

/-- § 5.351(c) asks that administrative remedies be exhausted on a matter
delegated to the executive director, "Notwithstanding Subsection (b) or another
provision of law to the contrary". It is asked only of commission appeals under
the current text.

A choice: § 361.321(a) borrows "the time required by Section 5.351", and with it
this condition that § 5.351(c) puts on the same petition
(`CaseLaw.delegatedExhaustion`). -/
def remediesExhausted (x : Action) : Bool :=
  x.actor != .commission || !underSB211 x || exhaustionMet x.challenge

/-- Who may bring it. § 361.321(a)–(b): "A person affected". § 361.322(a): "Any
person subject to an administrative order under Section 361.272 may appeal the
order", with no showing of injury or of residence. -/
def hasStanding (who : Complainant) (x : Action) : Bool :=
  if x.actor == .commission && x.order272 then who.subjectToOrder else personAffected who

/-- (a)–(c), and § 361.322(a): may this person's petition, filed in this court on
`filed`, be brought? -/
def petitionOpen (holiday : Holidays) (who : Complainant) (x : Action) (f : Forum)
    (filed : Day) : Bool :=
  appealLies x.actor && hasStanding who x && properForum x.actor f && remediesExhausted x &&
    (filingLastDay holiday x).all (fun d => decide (filed ≤ d))

-- A county order of Monday 2 June 2025: Wednesday 2 July is the last day.
#guard filingLastDay noHolidays { actor := .county, acted := date 2025 6 2 } == some (date 2025 7 2)
-- The 30th day after Thursday 5 June is a Saturday: Monday 7 July.
#guard filingLastDay noHolidays { actor := .county, acted := date 2025 6 5 } == some (date 2025 7 7)
-- A commission order made 2 June and effective 1 July: § 5.351(b) counts from 1 July.
#guard filingLastDay noHolidays
    { actor := .commission, acted := date 2025 6 2, challenge := .commission (.order (date 2025 7 1)) }
  == some (date 2025 7 31)
-- The same facts in 2020, under the former (c): from the date of the order.
#guard filingLastDay noHolidays
    { actor := .commission, acted := date 2020 6 2, challenge := .commission (.order (date 2020 7 1)) }
  == some (date 2020 7 2)
#guard filingLastDay noHolidays { actor := .otherBody, acted := date 2025 6 2 } == none
-- A § 361.272 order received 3 June 2020: the 45th day, Saturday 18 July, runs to Monday 20 July.
#guard filingLastDay noHolidays
    { actor := .commission, acted := date 2020 6 1, order272 := true, orderReceived := date 2020 6 3 }
  == some (date 2020 7 20)
#guard filingLastDay noHolidays { actor := .commission, acted := date 2020 6 1, order272 := true }
  == some (date 2020 7 16)

private def neighbor : Complainant := { demonstratesInjury := true, residentThereOrAdjacent := true }
private def travis : Forum := { court := .district, county := "Travis" }

#guard petitionOpen noHolidays neighbor { actor := .commission, acted := date 2025 6 2 } travis
  (date 2025 7 2)
#guard !petitionOpen noHolidays neighbor { actor := .commission, acted := date 2025 6 2 } travis
  (date 2025 7 3)
#guard !petitionOpen noHolidays { demonstratesInjury := true }
  { actor := .commission, acted := date 2025 6 2 } travis (date 2025 6 3)
-- The subject of a § 361.272 order need not be a "person affected".
#guard petitionOpen noHolidays { demonstratesInjury := false, subjectToOrder := true }
  { actor := .commission, acted := date 2025 6 2, order272 := true } travis (date 2025 6 3)
#guard !petitionOpen noHolidays neighbor
  { actor := .commission, acted := date 2025 6 2, order272 := true } travis (date 2025 6 3)
#guard !petitionOpen noHolidays { demonstratesInjury := false, subjectToOrder := true }
  { actor := .commission, acted := date 2025 6 2 } travis (date 2025 6 3)

/-- (c): "Service of citation of the petition must be accomplished not later than
the 30th day after the date on which the petition is filed." The last day for it;
`none` where this section sets none. Under the current text (c) speaks only of "A
petition described by Subsection (b)"; before S.B. 211 it reached commission
appeals too. -/
def citationLastDay (holiday : Holidays) (x : Action) (filed : Day) : Option Day :=
  if isLocal x.actor || (x.actor == .commission && !underSB211 x) then
    some (thirtiethDay holiday filed)
  else none

/-- (c): citation served on `served`, if at all, is in time. Asks nothing of an
appeal for which the section sets no day. -/
def citationTimely (holiday : Holidays) (x : Action) (filed : Day) (served : Option Day) : Bool :=
  (citationLastDay holiday x filed).all (fun d => served.any (fun s => decide (s ≤ d)))

-- Filed 2 July 2025: the 30th day is Friday 1 August.
#guard citationTimely noHolidays { actor := .county, acted := date 2025 6 2 } (date 2025 7 2)
  (some (date 2025 8 1))
#guard !citationTimely noHolidays { actor := .county, acted := date 2025 6 2 } (date 2025 7 2)
  (some (date 2025 8 4))
#guard !citationTimely noHolidays { actor := .county, acted := date 2025 6 2 } (date 2025 7 2) none
#guard citationLastDay noHolidays { actor := .commission, acted := date 2025 6 2 } (date 2025 7 2) == none
#guard citationLastDay noHolidays { actor := .commission, acted := date 2021 8 31 } (date 2021 9 30)
  == some (date 2021 11 1)

/-- Whom a commission appeal names. -/
inductive Served where
  | commission
  /-- A party of record to the agency proceeding. -/
  | partyOfRecord
  deriving DecidableEq, Repr

/-- The former (c): "Service of citation must be accomplished not later than the
30th day ...". Who must be served with citation in a commission appeal. Following
*Sierra Club* (`CaseLaw.citationParties_ruling`): the commission, and not the
other parties of record. -/
def formerCitationRequired : Served → Bool
  | .commission => true
  | .partyOfRecord => false

#guard formerCitationRequired .commission && !formerCitationRequired .partyOfRecord

/-! ## § 361.321(d): diligence and abandonment -/

/-- (d), second sentence: "The court shall presume that the action has been
abandoned if the plaintiff does not prosecute the action within one year after it
is filed". `prosecuted` is the finding that the plaintiff did so; asked on `asOf`,
nothing is presumed until the year has run. -/
def presumedAbandoned (holiday : Holidays) (filed : Day) (prosecuted : Bool) (asOf : Day) : Bool :=
  decide (oneYearLastDay holiday filed < asOf) && !prosecuted

/-- A motion to dismiss for want of prosecution. -/
structure Motion where
  /-- Made "by the governmental entity whose action is appealed". -/
  byEntityAppealedFrom : Bool
  /-- The plaintiff received "notice". -/
  notice : Bool
  /-- The plaintiff showed "good and sufficient cause for the delay". -/
  goodCause : Bool
  deriving DecidableEq, Repr

/-- (d): the court "shall dismiss the suit on a motion for dismissal made by the
governmental entity whose action is appealed unless the plaintiff, after
receiving notice, can show good and sufficient cause for the delay." Without
notice the plaintiff has had no chance to show cause. `false` means this sentence
does not require dismissal, not that dismissal is barred.

A choice: "the delay" is the one that raises the presumption, so dismissal is not
mandatory before the year has run (`CaseLaw.dismissalBeforeYear`). -/
def mustDismiss (holiday : Holidays) (filed : Day) (prosecuted : Bool) (m : Motion)
    (asOf : Day) : Bool :=
  presumedAbandoned holiday filed prosecuted asOf && m.byEntityAppealedFrom && m.notice &&
    !m.goodCause

#guard mustDismiss noHolidays (date 2025 3 3) false ⟨true, true, false⟩ (date 2026 3 4)
#guard !mustDismiss noHolidays (date 2025 3 3) false ⟨true, true, false⟩ (date 2026 3 3)
#guard !mustDismiss noHolidays (date 2025 3 3) true ⟨true, true, false⟩ (date 2026 3 4)
#guard !mustDismiss noHolidays (date 2025 3 3) false ⟨false, true, false⟩ (date 2026 3 4)
#guard !mustDismiss noHolidays (date 2025 3 3) false ⟨true, false, false⟩ (date 2026 3 4)
#guard !mustDismiss noHolidays (date 2025 3 3) false ⟨true, true, true⟩ (date 2026 3 4)

/-! ## § 361.321(e): the issue on appeal -/

/-- What the court is asked. -/
inductive Issue where
  /-- "whether the action is invalid, arbitrary, or unreasonable". -/
  | invalidArbitraryUnreasonable
  /-- The test of § 361.322(g)–(h) for an order under § 361.272. -/
  | section361322
  deriving DecidableEq, Repr

/-- (e): "Except as provided by Section 361.322(e), in an appeal from an action of
the commission, a county, or a political subdivision exercising the authority
granted by Section 361.165, the issue is whether the action is invalid,
arbitrary, or unreasonable." `none` where no appeal lies.

A choice: today's § 361.322(e) sets no standard (it lets the remedial program go
on), so the exception is read to reach the test of § 361.322(g)–(h), in the
§ 361.322(a) appeal of a commission order under § 361.272
(`CaseLaw.standardCrossReference`). -/
def issueOnAppeal (x : Action) : Option Issue :=
  if !appealLies x.actor then none
  else if x.actor == .commission && x.order272 then some .section361322
  else some .invalidArbitraryUnreasonable

#guard issueOnAppeal { actor := .county, acted := date 2025 1 2 } == some .invalidArbitraryUnreasonable
#guard issueOnAppeal { actor := .commission, acted := date 2025 1 2, order272 := true }
  == some .section361322
#guard issueOnAppeal { actor := .otherBody, acted := date 2025 1 2 } == none

/-- What the court finds about the action. -/
structure Defects where
  invalid : Bool := false
  arbitrary : Bool := false
  unreasonable : Bool := false
  deriving DecidableEq, Repr

/-- (e): "invalid, arbitrary, or unreasonable": any one of the three answers the
issue against the action. -/
def actionFails (d : Defects) : Bool := d.invalid || d.arbitrary || d.unreasonable

#guard actionFails { arbitrary := true } && actionFails { invalid := true } && !actionFails {}

/-- What the commission proves by a preponderance in an appeal of a § 361.272
order. -/
structure Proof272 where
  /-- (g)(1): "an actual or threatened release of solid waste or hazardous
  substances that is an imminent and substantial endangerment to the public health
  and safety or the environment". -/
  endangeringRelease : Bool
  /-- (g)(2): the person ordered "is liable for the elimination of the release or
  threatened release, in whole or in part". -/
  liable : Bool
  deriving DecidableEq, Repr

/-- § 361.322(g): "The district court shall uphold the administrative order if the
commission proves" (1) and (2). -/
def mustUpholdOrder (p : Proof272) : Bool := p.endangeringRelease && p.liable

/-- § 361.322(h): a contested remedial action "shall be upheld unless the court
determines that the remedy is arbitrary or unreasonable." -/
def remedyUpheld (arbitrary unreasonable : Bool) : Bool := !(arbitrary || unreasonable)

#guard mustUpholdOrder ⟨true, true⟩ && !mustUpholdOrder ⟨true, false⟩ && !mustUpholdOrder ⟨false, true⟩
#guard remedyUpheld false false && !remedyUpheld true false && !remedyUpheld false true

/-! ## § 822.005: the owner and the dog -/

/-- § 822.041(5), which § 822.001(3) adopts: "a person who owns or has custody or
control of the dog". -/
structure Keeper where
  owns : Bool := false
  custody : Bool := false
  control : Bool := false
  deriving DecidableEq, Repr

def isOwner (k : Keeper) : Bool := k.owns || k.custody || k.control

#guard isOwner { custody := true } && isOwner { control := true } && !isOwner {}

/-- § 822.041(3): "a domesticated animal that is a member of the canine family". -/
structure Animal where
  domesticated : Bool
  canine : Bool
  deriving DecidableEq, Repr

def isDog (a : Animal) : Bool := a.domesticated && a.canine

#guard isDog ⟨true, true⟩ && !isDog ⟨false, true⟩ && !isDog ⟨true, false⟩

/-- What the two definitions of "serious bodily injury" ask about. -/
structure Injury where
  /-- Penal Code § 1.07(46) is about "bodily injury". -/
  bodilyInjury : Bool := true
  substantialRiskOfDeath : Bool := false
  causesDeath : Bool := false
  seriousPermanentDisfigurement : Bool := false
  protractedLossOrImpairment : Bool := false
  /-- § 822.001(2): "severe bite wounds or severe ripping and tearing of
  muscle". -/
  severeBitesOrTearing : Bool := false
  /-- It "would cause a reasonably prudent person to seek treatment from a medical
  professional". -/
  prudentPersonWouldSeekTreatment : Bool := false
  /-- It "would require hospitalization". -/
  wouldRequireHospitalization : Bool := false
  /-- Whether the person actually sought treatment: § 822.001(2) is "without
  regard to" this. -/
  soughtTreatment : Bool := false
  deriving DecidableEq, Repr

/-- Penal Code § 1.07(46), for § 822.005(a)(1): "bodily injury that creates a
substantial risk of death or that causes death, serious permanent disfigurement,
or protracted loss or impairment of the function of any bodily member or
organ." -/
def seriousBodilyInjuryPC (i : Injury) : Bool :=
  i.bodilyInjury && (i.substantialRiskOfDeath || i.causesDeath || i.seriousPermanentDisfigurement
    || i.protractedLossOrImpairment)

/-- § 822.001(2), for § 822.005(a)(2): severe bites or tearing "that would cause a
reasonably prudent person to seek treatment from a medical professional and would
require hospitalization without regard to whether the person actually sought
medical treatment." -/
def seriousBodilyInjuryHS (i : Injury) : Bool :=
  i.severeBitesOrTearing && i.prudentPersonWouldSeekTreatment && i.wouldRequireHospitalization

/-- Bites needing a hospital stay, with no risk of death and no lasting harm. -/
private def hospitalBites : Injury :=
  { severeBitesOrTearing := true, prudentPersonWouldSeekTreatment := true,
    wouldRequireHospitalization := true }

/-- A fall while the dog attacked, leaving an arm impaired, with no bite. -/
private def brokenArm : Injury := { protractedLossOrImpairment := true }

#guard seriousBodilyInjuryHS hospitalBites && !seriousBodilyInjuryPC hospitalBites
#guard seriousBodilyInjuryPC brokenArm && !seriousBodilyInjuryHS brokenArm

/-- What § 822.001(4) asks about securing the dog. -/
structure Securing where
  /-- The person took "steps that a reasonable person would take to ensure a dog
  remains on the owner's property". -/
  reasonableSteps : Bool
  /-- The dog was confined "in an enclosure that is capable of preventing the
  escape or release of the dog". -/
  capableEnclosure : Bool := false
  deriving DecidableEq, Repr

/-- § 822.001(4): "to take steps that a reasonable person would take ...,
including confining the dog in an enclosure that is capable of preventing the
escape or release of the dog."

A choice: such confinement is itself one of the reasonable steps, so it secures
the dog whatever else was done; "including" enlarges (Gov't Code § 311.005(13))
(`CaseLaw.securingByEnclosure`). -/
def secured (s : Securing) : Bool := s.reasonableSteps || s.capableEnclosure

#guard secured ⟨false, true⟩ && secured ⟨true, false⟩ && !secured ⟨false, false⟩

/-- What § 822.041(4) asks of an enclosure. -/
structure Enclosure where
  fencedAreaOrStructure : Bool
  /-- (A) -/
  locked : Bool
  /-- (B): "capable of preventing the entry of the general public, including
  children". -/
  keepsPublicOut : Bool
  /-- (C): "capable of preventing the escape or release of a dog". -/
  keepsDogIn : Bool
  /-- (D): "clearly marked as containing a dangerous dog". -/
  marked : Bool
  /-- (E): meets "the requirements for enclosures established by the local animal
  control authority". -/
  meetsLocalRequirements : Bool
  deriving DecidableEq, Repr

/-- § 822.041(4): a fenced area or structure that meets (A) through (E), all of
them. -/
def secureEnclosure (e : Enclosure) : Bool :=
  e.fencedAreaOrStructure && e.locked && e.keepsPublicOut && e.keepsDogIn && e.marked &&
    e.meetsLocalRequirements

/-- An earlier thing the dog did, for § 822.041(2). -/
structure Incident where
  unprovoked : Bool
  /-- It happened in "an enclosure in which the dog was being kept". -/
  inKeepingEnclosure : Bool
  /-- That enclosure "was reasonably certain to prevent the dog from leaving the
  enclosure on its own". -/
  reasonablyCertainToHold : Bool
  /-- (A): an "attack on a person that causes bodily injury". -/
  attackCausedBodilyInjury : Bool := false
  /-- (B): acts that "cause a person to reasonably believe that the dog will attack
  and cause bodily injury to that person". -/
  reasonableFearOfAttack : Bool := false
  deriving DecidableEq, Repr

/-- § 822.041(2)(A) "or" (B): unprovoked, in a place other than a keeping
enclosure reasonably certain to hold the dog, and either an injuring attack or
acts causing a reasonable belief of one. -/
def dangerousIncident (i : Incident) : Bool :=
  i.unprovoked && !(i.inKeepingEnclosure && i.reasonablyCertainToHold) &&
    (i.attackCausedBodilyInjury || i.reasonableFearOfAttack)

/-- § 822.041(2): "Dangerous dog" means a dog that has done either. -/
def dangerousDog (history : List Incident) : Bool := history.any dangerousIncident

private def bitNeighbor : Incident :=
  { unprovoked := true, inKeepingEnclosure := false, reasonablyCertainToHold := false,
    attackCausedBodilyInjury := true }

#guard dangerousDog [bitNeighbor] && !dangerousDog []
#guard !dangerousDog [{ bitNeighbor with unprovoked := false }]
#guard !dangerousDog [{ bitNeighbor with inKeepingEnclosure := true, reasonablyCertainToHold := true }]
#guard dangerousDog [{ bitNeighbor with inKeepingEnclosure := true }]
#guard dangerousDog [{ bitNeighbor with attackCausedBodilyInjury := false, reasonableFearOfAttack := true }]

/-- § 822.042(g): the three ways "a person learns that the person is the owner of
a dangerous dog". § 822.005(a)(2) counts no other. -/
inductive Learned where
  /-- (1): "the owner knows of an attack described in Section 822.041(2)(A) or
  (B)". -/
  | knowsOfAttack
  /-- (2): "notice that a justice court, county court, or municipal court has
  found that the dog is a dangerous dog under Section 822.0423". -/
  | courtFindingNotice
  /-- (3): "informed by the animal control authority that the dog is a dangerous
  dog under Section 822.0421". -/
  | informedByAuthority
  deriving DecidableEq, Repr

/-! ## § 822.005(a): the offense -/

/-- One attack. -/
structure Attack where
  keeper : Keeper
  animal : Animal := ⟨true, true⟩
  /-- The day the first element of the offense occurred. -/
  firstElement : Day
  /-- The person's culpable mental state in failing to secure the dog, if any
  (Penal Code § 6.03). -/
  mental : Option Culpability := none
  securing : Securing := ⟨false, false⟩
  /-- What the dog had done before, for § 822.041(2). -/
  history : List Incident := []
  /-- How the person had learned, by the time of this attack, that the person is
  the owner of a dangerous dog, if at all. -/
  learned : Option Learned := none
  unprovoked : Bool
  /-- The victim is "another person". -/
  victimIsAnother : Bool := true
  injury : Injury
  /-- "the attack causes death". -/
  death : Bool := false
  /-- The place is the owner's real property, which "includes property the person
  is entitled to possess or occupy under a lease or other agreement"
  (§ 822.0011). -/
  onOwnersProperty : Bool := false
  /-- The attack was "in or on the owner's motor vehicle or boat". -/
  inOwnersVehicleOrBoat : Bool := false
  /-- The enclosure in which the dog was restrained where the attack occurred, if
  it occurred in one. -/
  enclosure : Option Enclosure := none
  deriving Repr

/-- H.B. 1355 § 9: "an offense is committed before the effective date of this Act
if any element of the offense occurs before that date." -/
def inForce (a : Attack) : Bool := date 2007 9 1 ≤ a.firstElement

/-- (a), the words before (1): "the person is the owner of a dog". -/
def ownerOfDog (a : Attack) : Bool := isOwner a.keeper && isDog a.animal

/-- (a)(1): "with criminal negligence ... fails to secure the dog and the dog
makes an unprovoked attack on another person that occurs at a location other than
the owner's real property or in or on the owner's motor vehicle or boat and that
causes serious bodily injury, as defined by Section 1.07, Penal Code, or death to
the other person". A higher culpable state proves criminal negligence (Penal Code
§ 6.02(e)).

A choice: "other than" governs all that follows it, so the attack must be off the
owner's real property and also not in or on the owner's vehicle or boat
(`CaseLaw.vehicleClause`). -/
def unsecuredAttack (a : Attack) : Bool :=
  ownerOfDog a && a.mental.any (·.proves .criminalNegligence) && !secured a.securing &&
    a.unprovoked && a.victimIsAnother && !(a.onOwnersProperty || a.inOwnersVehicleOrBoat) &&
    (seriousBodilyInjuryPC a.injury || a.death)

/-- (a)(2): "a secure enclosure in which the dog is restrained in accordance with
Subchapter D". -/
def inSecureEnclosure (a : Attack) : Bool := a.enclosure.any secureEnclosure

/-- (a)(2): "knows the dog is a dangerous dog by learning in a manner described by
Section 822.042(g) ..., and the dangerous dog makes an unprovoked attack on
another person that occurs at a location other than a secure enclosure ... and
that causes serious bodily injury, as defined by Section 822.001, or death to the
other person." No period of grace: the 30 days of § 822.042(a) to register and
restrain are not in this subdivision.

A choice: the dog must in fact be one § 822.041(2) describes; learning of a
court's finding or the authority's determination supplies the knowledge and does
not by itself make the dog dangerous (`CaseLaw.determinationConclusive`). -/
def dangerousDogAttack (a : Attack) : Bool :=
  ownerOfDog a && dangerousDog a.history && a.learned.isSome && a.unprovoked &&
    a.victimIsAnother && !inSecureEnclosure a && (seriousBodilyInjuryHS a.injury || a.death)

/-- (a): (1) "or" (2), for an offense to which H.B. 1355 applies. Defenses are
`§ 822.006`, below. -/
def offense (a : Attack) : Bool := inForce a && (unsecuredAttack a || dangerousDogAttack a)

/-- A dog left loose bites a stranger in a public park. -/
private def parkAttack : Attack :=
  { keeper := { owns := true }, firstElement := date 2025 5 1, mental := some .criminalNegligence,
    unprovoked := true,
    injury := { hospitalBites with seriousPermanentDisfigurement := true } }

#guard offense parkAttack && unsecuredAttack parkAttack && !dangerousDogAttack parkAttack
#guard !offense { parkAttack with mental := none }
#guard offense { parkAttack with mental := some .reckless }
#guard !offense { parkAttack with securing := ⟨false, true⟩ }
#guard !offense { parkAttack with unprovoked := false }
#guard !offense { parkAttack with victimIsAnother := false }
#guard !offense { parkAttack with onOwnersProperty := true }
#guard !offense { parkAttack with inOwnersVehicleOrBoat := true }
#guard !offense { parkAttack with injury := {} }
#guard offense { parkAttack with injury := {}, death := true }
#guard !offense { parkAttack with keeper := {} }
#guard !offense { parkAttack with firstElement := date 2007 8 31 }
#guard offense { parkAttack with firstElement := date 2007 9 1 }

private def goodPen : Enclosure := ⟨true, true, true, true, true, true⟩

/-- A known dangerous dog attacks a visitor in the owner's yard. -/
private def yardAttack : Attack :=
  { keeper := { owns := true }, firstElement := date 2025 5 1, history := [bitNeighbor],
    learned := some .knowsOfAttack, unprovoked := true, injury := hospitalBites,
    onOwnersProperty := true }

#guard offense yardAttack && dangerousDogAttack yardAttack && !unsecuredAttack yardAttack
#guard !offense { yardAttack with learned := none }
#guard !offense { yardAttack with history := [] }
#guard !offense { yardAttack with history := [], learned := some .informedByAuthority }
#guard offense { yardAttack with learned := some .courtFindingNotice }
#guard !offense { yardAttack with enclosure := some goodPen }
#guard offense { yardAttack with enclosure := some { goodPen with marked := false } }
#guard offense { yardAttack with enclosure := some { goodPen with locked := false } }

/-! ## § 822.005(b)–(d): grade, the dog, other prosecutions -/

/-- (b): "a felony of the third degree unless the attack causes death, in which
event the offense is a felony of the second degree." -/
def offenseGrade (a : Attack) : Option Grade :=
  if offense a then some (if a.death then .second else .third) else none

#guard offenseGrade parkAttack == some .third
#guard offenseGrade { parkAttack with death := true } == some .second
#guard offenseGrade { parkAttack with unprovoked := false } == none

/-- § 822.004: who performs the destruction. -/
inductive Destroyer where
  /-- (1): "a licensed veterinarian". -/
  | licensedVeterinarian
  /-- (2): "personnel of a recognized animal shelter or humane society who are
  trained in the humane destruction of animals". -/
  | shelterPersonnel (trained : Bool)
  /-- (3): "personnel of a governmental agency responsible for animal control who
  are trained in the humane destruction of animals". -/
  | animalControlPersonnel (trained : Bool)
  | other
  deriving DecidableEq, Repr

def mayDestroy : Destroyer → Bool
  | .licensedVeterinarian => true
  | .shelterPersonnel trained | .animalControlPersonnel trained => trained
  | .other => false

/-- (c): "If a person is found guilty of an offense under this section, the court
may order the dog destroyed by a person listed in Section 822.004." Whether this
order is open: a permission, not a duty. § 822.003 is a separate route that this
file does not model. -/
def mayOrderDestroyed (foundGuilty : Bool) (who : Destroyer) : Bool :=
  foundGuilty && mayDestroy who

#guard mayOrderDestroyed true .licensedVeterinarian && mayOrderDestroyed true (.shelterPersonnel true)
  && !mayOrderDestroyed true (.animalControlPersonnel false) && !mayOrderDestroyed true .other
  && !mayOrderDestroyed false .licensedVeterinarian

/-- Under what the person may be prosecuted for one set of facts. -/
inductive Route where
  | thisSection
  | otherLaw
  | both
  deriving DecidableEq, Repr

/-- (d): "A person who is subject to prosecution under this section and under any
other law may be prosecuted under this section, the other law, or both." The
choices open; with only one law reaching the person, only that one. -/
def routes (underThis underOther : Bool) : List Route :=
  (if underThis then [.thisSection] else []) ++ (if underOther then [.otherLaw] else []) ++
    (if underThis && underOther then [.both] else [])

#guard routes true true == [.thisSection, .otherLaw, .both]
#guard routes true false == [.thisSection] && routes false true == [.otherLaw]

/-! ## § 822.006: defenses to prosecution under § 822.005(a) -/

/-- The positions (a) and (c) name. -/
inductive Position where
  | veterinarian
  | veterinaryClinicEmployee
  | peaceOfficer
  | animalShelterEmployee
  /-- Employed by the state or a political subdivision "to deal with stray
  animals". -/
  | strayAnimalEmployee
  | dogTrainer
  /-- An employee of a guard dog company under Occupations Code ch. 1702. -/
  | guardDogCompanyEmployee
  deriving DecidableEq, Repr

/-- The activities (h) names. -/
inductive Activity where
  /-- (h)(1): "a lawful hunting activity". -/
  | lawfulHunting
  /-- (h)(2): "a farming or ranching activity, including herding livestock,
  typically performed by a working dog on a farm or ranch". -/
  | farmOrRanchDogWork
  /-- Anything else, unlawful hunting included. -/
  | otherActivity
  deriving DecidableEq, Repr

/-- Who sponsors a show or event, for (g). -/
inductive Sponsor where
  | nationallyRecognizedKennelClub
  | stateRecognizedKennelClub
  | otherSponsor
  deriving DecidableEq, Repr

/-- The facts § 822.006 asks about, each as of the conduct charged. -/
structure Circumstances where
  position : Option Position := none
  /-- (a), (c): "has temporary ownership, custody, or control of the dog in
  connection with that position". -/
  temporaryCustodyForPosition : Bool := false
  /-- (b): "an employee of the Texas Department of Criminal Justice or a law
  enforcement agency". -/
  tdcjOrAgencyEmployee : Bool := false
  /-- (b): "trains or uses dogs for law enforcement or corrections purposes". -/
  worksWithDogsForThosePurposes : Bool := false
  /-- (b): "is training or using the dog in connection with the person's official
  capacity". -/
  usingDogOfficially : Bool := false
  /-- (d): "a person with a disability". -/
  disability : Bool := false
  /-- (d): "uses the dog to provide assistance". -/
  usesDogForAssistance : Bool := false
  /-- (d): "the dog is trained to provide assistance to a person with a
  disability". -/
  assistanceTrained : Bool := false
  /-- (d): is using it "in connection with the person's disability". -/
  assistingWithDisability : Bool := false
  /-- (e): the Penal Code chapters that prohibit what the person attacked was doing
  at the time of the attack. -/
  victimConductChapters : List Nat := []
  /-- (f): person and dog are "participating in an organized search and rescue
  effort". -/
  searchAndRescue : Bool := false
  /-- (f): "at the request of law enforcement". -/
  requestedByLawEnforcement : Bool := false
  /-- (g): the sponsor of the "organized dog show or event" in which person and dog
  are participating, if any. -/
  showSponsor : Option Sponsor := none
  /-- (h): what "the person and the dog are engaged in". -/
  activity : Activity := .otherActivity
  /-- (i): "the person's dog was on a leash". -/
  onLeash : Bool := false
  /-- (i)(1) -/
  immediateControl : Bool := false
  /-- (i)(2): "making immediate and reasonable attempts to regain control". -/
  attemptingToRegainControl : Bool := false
  deriving Repr

/-- (a): "a veterinarian, a veterinary clinic employee, a peace officer, a person
employed by a recognized animal shelter, or a person employed by this state or a
political subdivision of this state to deal with stray animals and has temporary
ownership, custody, or control of the dog in connection with that position."

A choice: "and has" is a second predicate of "the person", so the custody
condition reaches all five positions and not only the stray-animal employee
(`CaseLaw.custodyConditionScope`). -/
def defenseA (c : Circumstances) : Bool :=
  (match c.position with
   | some .veterinarian | some .veterinaryClinicEmployee | some .peaceOfficer
   | some .animalShelterEmployee | some .strayAnimalEmployee => true
   | _ => false) && c.temporaryCustodyForPosition

/-- (b): an employee of TDCJ or a law enforcement agency, who trains or uses dogs
for those purposes, "and is training or using the dog in connection with the
person's official capacity". -/
def defenseB (c : Circumstances) : Bool :=
  c.tdcjOrAgencyEmployee && c.worksWithDogsForThosePurposes && c.usingDogOfficially

/-- (c): "a dog trainer or an employee of a guard dog company ... and has
temporary ownership, custody, or control of the dog in connection with that
position." -/
def defenseC (c : Circumstances) : Bool :=
  (c.position == some .dogTrainer || c.position == some .guardDogCompanyEmployee) &&
    c.temporaryCustodyForPosition

/-- (d): a person with a disability who uses the dog for assistance, the dog being
trained for it, "and the person is using the dog to provide assistance in
connection with the person's disability." -/
def defenseD (c : Circumstances) : Bool :=
  c.disability && c.usesDogForAssistance && c.assistanceTrained && c.assistingWithDisability

/-- (e)'s list: "Chapters 19, 20, 21, 22, 28, 29, and 30, Penal Code". -/
def defenseEChapters : List Nat := [19, 20, 21, 22, 28, 29, 30]

/-- (e): "the person attacked by the dog was at the time of the attack engaged in
conduct prohibited by" the listed chapters.

A choice: conduct prohibited by any one of them suffices; "and" joins the list of
chapters and does not ask for conduct under all seven
(`CaseLaw.victimConductAnyChapter`). -/
def defenseE (c : Circumstances) : Bool :=
  c.victimConductChapters.any (defenseEChapters.contains ·)

/-- (f), affirmative: "participating in an organized search and rescue effort at
the request of law enforcement." -/
def defenseF (c : Circumstances) : Bool := c.searchAndRescue && c.requestedByLawEnforcement

/-- (g), affirmative: "an organized dog show or event sponsored by a nationally
recognized or state-recognized kennel club." -/
def defenseG (c : Circumstances) : Bool :=
  c.showSponsor == some .nationallyRecognizedKennelClub ||
    c.showSponsor == some .stateRecognizedKennelClub

/-- (h), affirmative: "(1) a lawful hunting activity; or (2) a farming or ranching
activity". -/
def defenseH (c : Circumstances) : Bool :=
  c.activity == .lawfulHunting || c.activity == .farmOrRanchDogWork

/-- (i): the dog "was on a leash and the person: (1) was in immediate control of
the dog; or (2) if the person was not in control of the dog, the person was making
immediate and reasonable attempts to regain control". -/
def defenseI (c : Circumstances) : Bool :=
  c.onLeash && (c.immediateControl || (!c.immediateControl && c.attemptingToRegainControl))

/-- The two labels. -/
inductive Label where
  /-- "It is a defense to prosecution": (a)–(e) and (i). -/
  | defense
  /-- "It is an affirmative defense to prosecution": (f)–(h). -/
  | affirmativeDefense
  deriving DecidableEq, Repr

/-- The defenses of one label that the circumstances make out. -/
def madeOut (l : Label) (c : Circumstances) : Bool :=
  match l with
  | .defense => defenseA c || defenseB c || defenseC c || defenseD c || defenseE c || defenseI c
  | .affirmativeDefense => defenseF c || defenseG c || defenseH c

/-- Penal Code §§ 2.03(c)–(d) and 2.04(c)–(d), which § 1.03(b) carries to this
offense. Neither is submitted without supporting evidence. A defense then
acquits on a reasonable doubt; an affirmative defense only if the defendant
proves it by a preponderance. -/
def acquits (l : Label) (evidenceAdmitted reasonableDoubt provedByPreponderance : Bool) : Bool :=
  evidenceAdmitted &&
    match l with
    | .defense => reasonableDoubt
    | .affirmativeDefense => provedByPreponderance

#guard acquits .defense true true false && !acquits .affirmativeDefense true true false
  && acquits .affirmativeDefense true true true && !acquits .defense false true true

/-- May the person be convicted: the offense, and none of § 822.006 made out on
the facts as the jury must take them under `acquits`. -/
def convictable (a : Attack) (c : Circumstances) : Bool :=
  offense a && !madeOut .defense c && !madeOut .affirmativeDefense c

#guard convictable parkAttack {}
#guard !convictable parkAttack { position := some .veterinarian, temporaryCustodyForPosition := true }
#guard convictable parkAttack { position := some .veterinarian }
#guard !convictable parkAttack { position := some .dogTrainer, temporaryCustodyForPosition := true }
#guard !convictable parkAttack
  { tdcjOrAgencyEmployee := true, worksWithDogsForThosePurposes := true, usingDogOfficially := true }
#guard convictable parkAttack { tdcjOrAgencyEmployee := true, worksWithDogsForThosePurposes := true }
#guard !convictable parkAttack
  { disability := true, usesDogForAssistance := true, assistanceTrained := true,
    assistingWithDisability := true }
#guard convictable parkAttack
  { disability := true, usesDogForAssistance := true, assistingWithDisability := true }
-- A burglar (ch. 30) is listed; a thief (ch. 31) is not.
#guard !convictable yardAttack { victimConductChapters := [30] }
#guard convictable yardAttack { victimConductChapters := [31] }
#guard !convictable parkAttack { searchAndRescue := true, requestedByLawEnforcement := true }
#guard convictable parkAttack { searchAndRescue := true }
#guard !convictable parkAttack { showSponsor := some .stateRecognizedKennelClub }
#guard convictable parkAttack { showSponsor := some .otherSponsor }
#guard !convictable parkAttack { activity := .farmOrRanchDogWork }
#guard !convictable parkAttack { onLeash := true, immediateControl := true }
#guard !convictable parkAttack { onLeash := true, attemptingToRegainControl := true }
#guard convictable parkAttack { onLeash := true }
#guard convictable parkAttack { immediateControl := true }

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.HS, "361.321"), (.HS, "361.322"), (.HS, "361.165"), (.HS, "361.003"), (.HS, "1.002"),
   (.HS, "822.001"), (.HS, "822.0011"), (.HS, "822.004"), (.HS, "822.005"), (.HS, "822.006"),
   (.HS, "822.041"), (.HS, "822.042"), (.HS, "822.0421"), (.HS, "822.0423"),
   (.WA, "5.351"), (.WA, "5.354"), (.PE, "1.03"), (.PE, "1.07"), (.PE, "2.03"), (.PE, "2.04"), (.PE, "6.02"),
   (.PE, "6.03"), (.GV, "311.005"), (.GV, "311.014")]

#guard citesExist cites

/-- **A local appeal filed on the 30th day is in time.** (c): "not later than". -/
theorem local_thirtieth_day (holiday : Holidays) (x : Action) (h : isLocal x.actor = true) :
    (filingLastDay holiday x).all (fun d => decide (x.acted.plus 30 ≤ d)) = true := by
  have le : x.acted.plus 30 ≤ thirtiethDay holiday x.acted := Day.le_rollPast _ _ _
  obtain ⟨actor, acted, challenge, order272⟩ := x
  cases actor <;> simp [filingLastDay, isLocal] at h ⊢ <;> simp [h, le]

/-- **The current text sets no day for citation in a commission appeal.** -/
theorem no_citation_day_for_commission (holiday : Holidays) (x : Action) (filed : Day)
    (ha : x.actor = .commission) (hd : underSB211 x = true) :
    citationLastDay holiday x filed = none := by
  simp [citationLastDay, ha, hd, isLocal]

/-- **Nothing is presumed abandoned within the year**: (d) raises the
presumption only on a failure to prosecute "within one year after it is
filed". -/
theorem no_presumption_in_year (holiday : Holidays) (filed asOf : Day) (p : Bool)
    (h : asOf ≤ oneYearLastDay holiday filed) : presumedAbandoned holiday filed p asOf = false := by
  have : ¬ oneYearLastDay holiday filed < asOf := Nat.not_lt.mpr h
  simp [presumedAbandoned, this]

/-- **On this file's reading, nothing must be dismissed within the year.** The
words of the dismissal sentence set no such floor; the result comes from reading
"the delay" as the one that raises the presumption
(`CaseLaw.dismissalBeforeYear`). -/
theorem no_dismissal_in_year (holiday : Holidays) (filed asOf : Day) (p : Bool) (m : Motion)
    (h : asOf ≤ oneYearLastDay holiday filed) : mustDismiss holiday filed p m asOf = false := by
  simp [mustDismiss, no_presumption_in_year holiday filed asOf p h]

/-- **Every appeal that lies has an issue, and only those.** -/
theorem issue_iff_appeal (x : Action) : (issueOnAppeal x).isSome = appealLies x.actor := by
  unfold issueOnAppeal
  cases h : appealLies x.actor
  · simp
  · simp only [Bool.not_true, Bool.false_eq_true, ite_false]
    split <;> rfl

/-- **Death raises the grade and nothing else does**: an offense is a second degree
felony if the attack causes death, and otherwise a third. -/
theorem grade_by_death (a : Attack) (h : offense a = true) :
    offenseGrade a = some (if a.death then .second else .third) := by
  simp [offenseGrade, h]

/-- **(a)(1) never reaches an attack on the owner's own property**; (a)(2) can
(`yardAttack`). -/
theorem unsecured_not_on_property (a : Attack) (h : a.onOwnersProperty = true) :
    unsecuredAttack a = false := by
  simp [unsecuredAttack, h]

/-- **Without learning in one of the three ways there is no offense under
(a)(2)**, however dangerous the dog. -/
theorem no_knowledge_no_a2 (a : Attack) (h : a.learned = none) : dangerousDogAttack a = false := by
  simp [dangerousDogAttack, h]

/-- **The two subdivisions measure injury differently.** One set of bites, needing
a hospital but leaving no lasting harm, is "serious bodily injury" for the
dangerous dog and not for the unsecured one; an impaired arm with no bite is the
reverse. -/
theorem two_injury_tests :
    (seriousBodilyInjuryHS hospitalBites = true ∧ seriousBodilyInjuryPC hospitalBites = false) ∧
    (seriousBodilyInjuryPC brokenArm = true ∧ seriousBodilyInjuryHS brokenArm = false) := by
  decide

/-- **A dog on a leash and in hand bars conviction**, whatever the attack. A
leash is not a secure enclosure, so (a)(2) can be met by a dangerous dog kept as
§ 822.042(a)(2) allows; § 822.006(i) is what answers. -/
theorem leash_saves (a : Attack) :
    convictable a { onLeash := true, immediateControl := true } = false := by
  simp [convictable, madeOut, defenseI]

/-! ## Questions only case law can settle -/

namespace CaseLaw

def formerTextByActDate : OpenQuestion where
  sections := [(.HS, "361.321")]
  question := "S.B. 211 (2021) has no transition clause. Does the amended § 361.321 govern an \
    appeal by the day of the act appealed, or by the day the petition is filed?"
  assumed := "By the day of the act: an act before September 1, 2021 is under the former text."

def personAffectedDefinition : OpenQuestion where
  sections := [(.HS, "361.321"), (.HS, "361.003")]
  question := "Does the definition of 'person affected' in § 361.003(24), which speaks of where \
    a solid waste facility 'is to be located', limit who may appeal under § 361.321?"
  assumed := "Yes: the definition applies as written. The subject of a § 361.272 order appeals \
    under § 361.322(a) and need not meet it (`hasStanding`)."

def standardCrossReference : OpenQuestion where
  sections := [(.HS, "361.321"), (.HS, "361.322")]
  question := "§ 361.321(e) excepts what is 'provided by Section 361.322(e)', which today states \
    no standard of review. What does the exception reach?"
  assumed := "The test of § 361.322(g)-(h), in the § 361.322(a) appeal of a commission order \
    under § 361.272."

def dismissalBeforeYear : OpenQuestion where
  sections := [(.HS, "361.321")]
  question := "Must the court dismiss on the governmental entity's motion for a delay within the \
    first year, before the presumption of abandonment can arise?"
  assumed := "No: the mandatory sentence is read with the presumption (`mustDismiss`)."

def citationParties : OpenQuestion where
  sections := [(.HS, "361.321")]
  question := "Under § 361.321(c) before S.B. 211, on whom did an appeal of a commission action \
    require service of citation: the commission only, or also each party of record?"
  assumed := "The commission only (`formerCitationRequired`)."

def citationParties_ruling : Ruling citationParties where
  citation := "Tex. Nat. Res. Conservation Comm'n v. Sierra Club, 70 S.W.3d 809 (Tex. 2002)"
  opinion := 1591426
  court := .highest
  words := "Although the Solid Waste Disposal Act requires service of citation on the TNRCC, it \
    does not require service of citation on all parties of record to the agency proceedings."
  holding := "§ 361.321(c) required citation on the commission, whose ruling was appealed, and not \
    on the other parties of record; the Administrative Procedure Act's separate demand that each \
    party of record be served with a copy of the petition, not citation, still applied."
  changed := false
  currency := "S.B. 211 (2021) limited § 361.321(c) to petitions under Subsection (b), so the \
    holding answers only for commission appeals under the former text. It decides nothing about \
    whom to serve in a county or subdivision appeal."

def delegatedExhaustion : OpenQuestion where
  sections := [(.HS, "361.321"), (.WA, "5.351")]
  question := "Must one appealing under § 361.321(a) an executive director's decision on a \
    delegated matter first exhaust administrative remedies, as Water Code § 5.351(c) asks?"
  assumed := "Yes (`remediesExhausted`)."

def determinationConclusive : OpenQuestion where
  sections := [(.HS, "822.005"), (.HS, "822.042")]
  question := "In a prosecution under § 822.005(a)(2), does a court finding or animal control \
    determination that the dog is dangerous, of which the owner learned, settle that it is, or \
    must the State prove conduct described by § 822.041(2)?"
  assumed := "The conduct must be proved."

def vehicleClause : OpenQuestion where
  sections := [(.HS, "822.005")]
  question := "In § 822.005(a)(1), 'a location other than the owner's real property or in or on \
    the owner's motor vehicle or boat': is an attack in the owner's vehicle or boat excluded, or \
    is it one of the places where the offense can occur?"
  assumed := "Excluded, like the owner's real property."

def securingByEnclosure : OpenQuestion where
  sections := [(.HS, "822.001"), (.HS, "822.005")]
  question := "Has an owner who confined the dog in an enclosure capable of holding it 'secured' \
    it under § 822.001(4), whatever other steps a reasonable person would have taken?"
  assumed := "Yes: such confinement is one of the reasonable steps the definition includes."

def victimConductAnyChapter : OpenQuestion where
  sections := [(.HS, "822.006")]
  question := "Does § 822.006(e) need conduct prohibited by any one of Penal Code chapters 19, \
    20, 21, 22, 28, 29 and 30, or by all of them?"
  assumed := "Any one."

def custodyConditionScope : OpenQuestion where
  sections := [(.HS, "822.006")]
  question := "In § 822.006(a), does 'and has temporary ownership, custody, or control of the \
    dog in connection with that position' condition all five positions, or only a person employed \
    to deal with stray animals?"
  assumed := "All five (`defenseA`)."

theorem custodyConditionScope_settled : Settled custodyConditionScope := sorry
theorem formerTextByActDate_settled : Settled formerTextByActDate := sorry
theorem personAffectedDefinition_settled : Settled personAffectedDefinition := sorry
theorem standardCrossReference_settled : Settled standardCrossReference := sorry
theorem dismissalBeforeYear_settled : Settled dismissalBeforeYear := sorry
theorem delegatedExhaustion_settled : Settled delegatedExhaustion := sorry
theorem determinationConclusive_settled : Settled determinationConclusive := sorry
theorem vehicleClause_settled : Settled vehicleClause := sorry
theorem securingByEnclosure_settled : Settled securingByEnclosure := sorry

def victimConductAnyChapter_statute : StatuteAnswer victimConductAnyChapter where
  citation := "Tex. Health & Safety Code § 822.006(e)"
  code := .HS
  sect := "822.006"
  words := "that the person attacked by the dog was at the time of the attack engaged in conduct \
    prohibited by Chapters 19, 20, 21, 22, 28, 29, and 30, Penal Code."
  holding := "Any one. Subsection (e) asks whether the person attacked was engaged in conduct those \
    chapters prohibit, and the list names the chapters whose prohibitions count. Requiring \
    conduct prohibited by all seven at once would leave the defense without practical effect \
    (Gov't Code § 311.021(2), (4), applied by Health & Safety Code § 1.002)."
  changed := false

end CaseLaw

end TxLaw.Rules.HS.WasteAppealsAndDangerousDogs
