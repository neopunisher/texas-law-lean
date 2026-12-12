import TxLaw.Invalid

/-!
# Election Code § 273.021: may the Attorney General prosecute an election offense?

Two texts of (a), read from the official text and from S.B. 12 (89th Leg., 2nd
C.S.), whose change reaches only offenses committed on or after 4 December 2025:

* until then (as last amended in 1997): "The attorney general may prosecute a
  criminal offense prescribed by the election laws of this state.";
* since: "The attorney general has jurisdiction to prosecute and shall
  represent the state in the prosecution of a criminal offense prescribed by the
  election laws of this state as provided by Subchapter E, Chapter 402,
  Government Code." That subchapter "applies to a criminal offense under the
  Election Code" (Gov't Code § 402.151).

**The words and their force are kept apart.** *State v. Stephens*, 663 S.W.3d 45
(Tex. Crim. App. 2021), held the grant unconstitutional under Tex. Const. art.
II, § 1: the power to prosecute in the trial courts belongs to the county and
district attorneys (art. V, § 21). `textAuthorizes` says what the words reach;
`aloneEnforceable` also asks whether they are barred. The same decision left
the Attorney General able to assist when the local prosecutor asks or deputizes
(`mayAssist`, Gov't Code § 402.028).

Whether *Stephens* reaches the 2025 words is not decided here or, as far as was
found, by a court: it rested partly on the statute saying "may" and partly on
the Constitution, which S.B. 12 did not change (`CaseLaw.doesStephensReach2025`).

**Not modelled.** Offenses committed before 1 September 1997; venue (§ 273.024);
subpoenas (§ 273.023); investigation (§ 273.001); whether the facts show an
offense at all. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.EL.AttorneyGeneralProsecution

/-! ## 1. Types -/

/-- One count the Attorney General wants to prosecute. -/
structure Charge where
  /-- The section that defines the offense charged. -/
  offense : Code × String
  /-- The conduct charged breaks a law about elections (for example, a false
  campaign finance report), wherever that law is codified. -/
  concernsElection : Bool := true
  /-- A district or county attorney with jurisdiction asked for the Attorney
  General's assistance, or deputized an assistant attorney general. (Gov't Code
  § 402.028(a)–(b)) -/
  localRequestOrDeputization : Bool := false
  /-- The offense involves the state Medicaid program. (Penal Code § 37.10(i)) -/
  involvesMedicaid : Bool := false
  deriving DecidableEq

/-! ## 2. The text, clause by clause -/

/-- The day S.B. 12's words took effect. -/
def sb12 : Day := date 2025 12 4

/-- § 273.021(a) before S.B. 12: "a criminal offense prescribed by the election
laws of this state". **A reading:** "election laws" includes laws outside the
Election Code that are broken by election conduct, as the First Court of
Appeals held in *Stephens*; the trial court had limited it to the Code
(`codeOnly`), and the Court of Criminal Appeals did not reach the question. -/
def s273_021a_former (c : Charge) : Bool := c.offense.1 == .EL || c.concernsElection

/-- The narrower reading: offenses in the Election Code only. -/
def codeOnly (c : Charge) : Bool := c.offense.1 == .EL

/-- § 273.021(a) since 4 December 2025, read with its cross-reference: "as
provided by Subchapter E, Chapter 402, Government Code", which "applies to a
criminal offense under the Election Code" (§ 402.151). **A reading**: see
`CaseLaw.does2025ReachOutsideTheCode`. -/
def s273_021a (c : Charge) : Bool := codeOnly c

/-- Do the words of § 273.021(a), as in force for an offense committed on
`committed`, reach this charge? -/
def textAuthorizes (committed : Day) (c : Charge) : Bool :=
  if committed < sb12 then s273_021a_former c else s273_021a c

/-- *State v. Stephens*: the grant in § 273.021 violates the separation of powers
clause. -/
def stephens : Invalidation where
  target := (.EL, "273.021")
  provision := ""
  citation := "State v. Stephens, 663 S.W.3d 45 (Tex. Crim. App. 2021)"
  court := .texasHighest
  decided := date 2021 12 15
  facial := true
  words := "We hold that the grant of prosecutorial authority in section 273.021 of the Texas Election Code violates article II, section 1 of the Texas Constitution, the Separation of Powers Clause."
  holding := "The Attorney General may not prosecute an election offense on his own authority in a district or inferior court; only with the consent or at the request of the county or district attorney."

/-- Penal Code § 37.10(i): the Attorney General's concurrent jurisdiction over an
offense under § 37.10 is only "with the consent of the appropriate local county
or district attorney" and over one "that involves the state Medicaid program".
*Stephens* held this specific limit prevails over § 273.021. `true`: (i) does not
stand in the way. -/
def s37_10i (c : Charge) : Bool :=
  c.offense != (.PE, "37.10") || (c.localRequestOrDeputization && c.involvesMedicaid)

/-- May the Attorney General prosecute on the authority of § 273.021, without
being asked: the words reach the charge, they are not barred, and no specific
statute limits it. -/
def aloneEnforceable (committed : Day) (c : Charge) : Bool :=
  textAuthorizes committed c && !barred [stephens] (.EL, "273.021") committed && s37_10i c

/-- The other view of the 2025 text: that S.B. 12 replaced the struck words, so
that *Stephens* no longer bars offenses committed since. -/
def aloneIfSB12Repaired (committed : Day) (c : Charge) : Bool :=
  textAuthorizes committed c &&
    !barred [{ stephens with repairedOn := some sb12 }] (.EL, "273.021") committed && s37_10i c

/-- Gov't Code § 402.028(a)–(b): the Attorney General "may provide assistance in
the prosecution of all manner of criminal cases" at the request of a district or
county attorney, who may deputize an assistant attorney general. § 273.021(c):
the subchapter "does not affect the authority derived from other law". -/
def mayAssist (c : Charge) : Bool := c.localRequestOrDeputization

/-- May the Attorney General take part in prosecuting this charge at all? -/
def mayProsecute (committed : Day) (c : Charge) : Bool :=
  aloneEnforceable committed c || mayAssist c

/-- § 273.022: the Attorney General "may direct" the local prosecutor to
prosecute, or to assist, an offense he "is authorized to prosecute under Section
273.021". No authorization, no direction. -/
def s273_022 (committed : Day) (c : Charge) : Bool := aloneEnforceable committed c

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.EL, "273.021"), (.EL, "273.022"), (.EL, "273.024"), (.GV, "402.028"), (.GV, "402.151"),
   (.GV, "402.153"), (.PE, "37.10"), (.CN, "2.1"), (.CN, "4.22"), (.CN, "5.21")]

#guard citesExist cites

/-- The sections whose amendments since 1997 the dated rules account for. -/
def versioned : List (Code × String) := [(.EL, "273.021"), (.EL, "273.022")]

/-- *Stephens* leaves the Attorney General no power of his own under § 273.021,
whatever the charge. This holds for every date only because the block assumes the
holding reaches the 2025 words too (`CaseLaw.doesStephensReach2025`). -/
theorem no_independent_power (d : Day) (c : Charge) :
    aloneEnforceable d c = false := by
  have h : barred [stephens] (.EL, "273.021") d = true := by
    simp [barred, stephens, Invalidation.bars]
  simp [aloneEnforceable, h]

/-- So on the reading assumed, the Attorney General takes part exactly when the
local prosecutor has asked. -/
theorem only_by_request (d : Day) (c : Charge) :
    mayProsecute d c = c.localRequestOrDeputization := by
  simp [mayProsecute, no_independent_power, mayAssist]

/-- **The two views of S.B. 12 give two answers** for an Election Code offense
committed in 2026 with no local request. -/
theorem sb12_readings_differ :
    let c : Charge := { offense := (.EL, "64.012") }
    aloneEnforceable (date 2026 3 3) c = false ∧
    aloneIfSB12Repaired (date 2026 3 3) c = true := by decide

/-- Even on the repaired view, S.B. 12 changes nothing for earlier offenses. -/
theorem repaired_view_does_not_reach_back :
    aloneIfSB12Repaired (date 2025 12 3) { offense := (.EL, "64.012") } = false := by decide

/-- The words reach a Penal Code offense about an election before S.B. 12, and
not after it. -/
theorem sb12_narrows_the_words :
    let c : Charge := { offense := (.PE, "37.10") }
    textAuthorizes (date 2016 11 8) c = true ∧ textAuthorizes (date 2026 3 3) c = false := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `s273_021a_former`, `codeOnly`. -/
def electionLawsOutsideTheCode : OpenQuestion where
  sections := [(.EL, "273.021")]
  question := "Does 'a criminal offense prescribed by the election laws of this state' \
    include an offense defined outside the Election Code, such as tampering with a \
    governmental record (Penal Code § 37.10) by a false campaign report?"
  assumed := "Yes, for offenses committed before S.B. 12 (`s273_021a_former`), as the \
    First Court of Appeals held in Stephens."

/-- `aloneEnforceable`, `aloneIfSB12Repaired`. -/
def doesStephensReach2025 : OpenQuestion where
  sections := [(.EL, "273.021"), (.GV, "402.153"), (.CN, "2.1"), (.CN, "5.21")]
  question := "Does the holding of State v. Stephens bar the Attorney General from \
    prosecuting on his own authority under the words S.B. 12 (2025) put in § 273.021 and \
    Gov't Code § 402.153 ('has jurisdiction to prosecute and shall represent the state')?"
  assumed := "Yes: the holding rests on the Constitution, which S.B. 12 did not amend \
    (`aloneEnforceable`)."

/-- `s273_021a`. -/
def does2025ReachOutsideTheCode : OpenQuestion where
  sections := [(.EL, "273.021"), (.GV, "402.151")]
  question := "Since S.B. 12, does § 273.021(a) reach an election offense defined outside \
    the Election Code, given that it says 'election laws of this state as provided by \
    Subchapter E, Chapter 402' and that subchapter applies to offenses under the Election \
    Code?"
  assumed := "No: the cross-reference limits it to the Election Code (`s273_021a`)."

theorem electionLawsOutsideTheCode_settled : Settled electionLawsOutsideTheCode := sorry
theorem doesStephensReach2025_settled : Settled doesStephensReach2025 := sorry
theorem does2025ReachOutsideTheCode_settled : Settled does2025ReachOutsideTheCode := sorry

end CaseLaw

end TxLaw.Rules.EL.AttorneyGeneralProsecution
