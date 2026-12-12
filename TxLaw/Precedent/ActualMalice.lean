import TxLaw.Authority

/-!
# Defamation of a public official: actual malice

*New York Times v. Sullivan*, 376 U.S. 254 (1964), and the rules built on it
for telling whether a piece of evidence bears on the speaker's knowledge or
reckless disregard when the statement was made: *Harte-Hanks*, 491 U.S. 657
(1989); *Time v. Pape*, 401 U.S. 279 (1971); *Huckabee v. Time Warner*, 19
S.W.3d 413 (Tex. 2000); *Turner v. KTRK*, 38 S.W.3d 103 (Tex. 2000); *Forbes v.
Granada*, 124 S.W.3d 167 (Tex. 2003).

The U.S. Supreme Court's opinions are not on disk: their nodes quote *Chabot v.
Frazier* (Tex. 2026) stating them.

`probative` says only whether an item can count at all. How much the items that
survive must add up to (clear and specific evidence at the TCPA stage, clear
and convincing at trial) is the court's judgment and is not computed.
-/

namespace TxLaw.Precedent.ActualMalice

open TxLaw.Authority

def sullivan : Node :=
  { key := "376_US_254", kind := .precedent
    cite := "N.Y. Times Co. v. Sullivan, 376 U.S. 254, 279-80, 286 (1964)"
    supplies := "A public official must prove actual malice: knowledge of falsity or reckless disregard; failure to retract on demand is not adequate evidence of it."
    source := "data/raw/scotx/2026-12-04/txt/250995.txt"
    words := "a failure to retract upon demand is “not adequate evidence of malice for constitutional purposes.”" }

def harteHanks : Node :=
  { key := "491_US_657", kind := .precedent
    cite := "Harte-Hanks Commc'ns, Inc. v. Connaughton, 491 U.S. 657, 688, 691 n.37 (1989)"
    supplies := "Failure to investigate, without more, is not reckless disregard, and mere denials hardly alert a speaker to error."
    source := "data/raw/scotx/2026-12-04/txt/250995.txt"
    words := "before publishing, even when a reasonably prudent person would have done so, is not sufficient to establish reckless disregard."
    restsOn := ["376_US_254"] }

def pape : Node :=
  { key := "401_US_279", kind := .precedent
    cite := "Time, Inc. v. Pape, 401 U.S. 279, 290 (1971)"
    supplies := "Adopting one of several rational readings of an ambiguous document is not actual malice."
    source := "data/raw/scotx/2026-12-04/txt/250995.txt"
    words := "possible rational interpretations of a document that bristle[s] with ambiguities” does not act with actual malice"
    restsOn := ["376_US_254"] }

def huckabee : Node :=
  { key := "19_SW3d_413", kind := .precedent
    cite := "Huckabee v. Time Warner Ent. Co., 19 S.W.3d 413, 420, 426-28 (Tex. 2000)"
    supplies := "Reckless disregard means serious doubts about truth; a public figure's denial is not evidence of them; an omission that does not grossly distort is not actual malice; purposeful avoidance of the truth is some evidence of it."
    source := "data/raw/scotx/precedents/19_SW3d_413.txt"
    words := "entertained serious doubts as to the truth of his publication"
    restsOn := ["376_US_254", "401_US_279", "491_US_657"]
    alsoRelies := ["St. Amant v. Thompson, 390 U.S. 727 (1968)"] }

def turner : Node :=
  { key := "38_SW3d_103", kind := .precedent
    cite := "Turner v. KTRK Television, Inc., 38 S.W.3d 103, 121 (Tex. 2000)"
    supplies := "An omission is evidence of actual malice only if the publisher knew or strongly suspected it could create a substantially false impression."
    source := "data/raw/scotx/precedents/38_SW3d_103.txt"
    words := "the plaintiff must prove that the publisher knew or strongly suspected that it could create a substantially false impression"
    restsOn := ["19_SW3d_413"] }

def forbes : Node :=
  { key := "124_SW3d_167", kind := .precedent
    cite := "Forbes Inc. v. Granada Biosciences, Inc., 124 S.W.3d 167, 173-74 (Tex. 2003)"
    supplies := "Actual malice is judged at publication; later events have little if any bearing."
    source := "data/raw/scotx/precedents/124_SW3d_167.txt"
    words := "Evidence concerning events after an article has been printed and distributed, has little, if any, bearing on that issue."
    restsOn := ["376_US_254", "19_SW3d_413"]
    alsoRelies := ["Herbert v. Lando, 441 U.S. 153 (1979)"] }

/-- What an item offered to show actual malice is. -/
inductive Sort' where
  /-- A document or other information the speaker had. -/
  | document
  /-- The subject's denial, with no proof attached. -/
  | denial
  /-- The speaker did not retract when asked. -/
  | refusalToRetract
  /-- The speaker did not look further. -/
  | failureToInvestigate
  /-- The speaker asked for more information. -/
  | soughtMoreInformation
  /-- Something the speaker's words left out. -/
  | omission
  deriving DecidableEq, Repr

/-- One item offered as evidence. Days are plain day numbers. -/
structure Item where
  sort : Sort'
  /-- When the thing happened, or the speaker could first have had it. -/
  day : Nat
  /-- Though later, it shows what the speaker thought when speaking (a later
  admission would). *Forbes* says later events have "little, if any" bearing;
  this finding is the "little". -/
  showsEarlierState : Bool := false
  /-- A document: the statement is one of several rational readings of it. -/
  rationalReading : Bool := false
  /-- A document: the speaker understood that it showed the statement false
  (knowledge). -/
  appreciatedFalsity : Bool := false
  /-- A document: it left the speaker entertaining serious doubts about the
  truth of the statement (reckless disregard: *Huckabee*). -/
  seriousDoubt : Bool := false
  /-- A failure to investigate: it was a purposeful avoidance of the truth, not
  mere neglect (*Harte-Hanks*, as *Huckabee* at 427-28 applies it). -/
  purposefulAvoidance : Bool := false
  /-- An omission: the speaker knew or strongly suspected it could create a
  substantially false impression (*Turner*). -/
  knewFalseImpression : Bool := false
  /-- An omission: it grossly distorts or changes the character of the
  statement (*Huckabee*). -/
  grosslyDistorts : Bool := false
  deriving DecidableEq, Repr

/-- Whether the item can be evidence of actual malice for a statement made on
`statementDay`. -/
def probative (statementDay : Nat) (i : Item) : Bool :=
  (i.day ≤ statementDay || i.showsEarlierState) &&
    match i.sort with
    | .document => !i.rationalReading && (i.appreciatedFalsity || i.seriousDoubt)
    | .denial => false
    | .refusalToRetract => false
    | .failureToInvestigate => i.purposefulAvoidance
    | .soughtMoreInformation => false
    | .omission => i.knewFalseImpression && i.grosslyDistorts

/-- Some item offered can count. A necessary condition only: without one there
is no evidence of actual malice. -/
def someEvidence (statementDay : Nat) (items : List Item) : Bool :=
  items.any (probative statementDay)

/-- **A later event does not count** unless it shows the earlier state of mind. -/
theorem later_event_not_probative (d : Nat) (i : Item) (hl : d < i.day)
    (hs : i.showsEarlierState = false) : probative d i = false := by
  have : ¬ i.day ≤ d := by omega
  simp [probative, hs, this]

/-- **A bare denial, a refusal to retract and asking for more information never
count by themselves**, whenever they happen. -/
theorem never_probative (d : Nat) (i : Item)
    (h : i.sort = .denial ∨ i.sort = .refusalToRetract ∨ i.sort = .soughtMoreInformation) :
    probative d i = false := by
  rcases h with h | h | h <;> simp [probative, h]

/-- **A failure to investigate does not count unless it was purposeful
avoidance of the truth.** -/
theorem mere_failure_to_investigate (d : Nat) (i : Item) (hk : i.sort = .failureToInvestigate)
    (ha : i.purposefulAvoidance = false) : probative d i = false := by
  simp [probative, hk, ha]

/-- **A rational reading of an ambiguous document is safe**, even mistaken. -/
theorem rational_reading_not_probative (d : Nat) (i : Item) (hk : i.sort = .document)
    (hr : i.rationalReading = true) : probative d i = false := by
  simp [probative, hk, hr]

/-- **Evidence only accumulates backwards**: what counts for an earlier
statement counts for a later one. -/
theorem probative_mono (d d' : Nat) (i : Item) (h : d ≤ d') (hp : probative d i = true) :
    probative d' i = true := by
  unfold probative at hp ⊢
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hp ⊢
  refine ⟨?_, hp.2⟩
  rcases hp.1 with h1 | h1
  · exact Or.inl (by omega)
  · exact Or.inr h1

/-- The elements of a defamation claim as the TCPA prima facie case tests them,
one statement at a time. -/
structure Statement where
  /-- Identified as defamatory in the operative petition. -/
  pleaded : Bool
  /-- Published, false, defamatory of the plaintiff. -/
  publishedFalseDefamatory : Bool
  /-- Damages shown, or not required. -/
  damages : Bool
  /-- The plaintiff is a public official or public figure. -/
  publicPlaintiff : Bool
  /-- A private plaintiff: the defendant was negligent. -/
  negligent : Bool := false
  /-- When it was made. -/
  day : Nat
  deriving DecidableEq, Repr

/-- The fault element: actual malice for a public plaintiff, which needs at
least one probative item and a court satisfied by it (`courtSatisfied`). -/
def fault (s : Statement) (items : List Item) (courtSatisfied : Bool) : Bool :=
  if s.publicPlaintiff then someEvidence s.day items && courtSatisfied else s.negligent

/-- A prima facie case for one pleaded statement. An unpleaded statement is not
a claim before the court. -/
def primaFacie (s : Statement) (items : List Item) (courtSatisfied : Bool) : Bool :=
  s.pleaded && s.publishedFalseDefamatory && s.damages && fault s items courtSatisfied

/-- **Assuming falsity and damage does not save a public official** with no
probative evidence, whatever a court might think of the rest. -/
theorem no_evidence_no_case (s : Statement) (items : List Item) (j : Bool)
    (hp : s.publicPlaintiff = true) (h : someEvidence s.day items = false) :
    primaFacie s items j = false := by
  simp [primaFacie, fault, hp, h]

end TxLaw.Precedent.ActualMalice
