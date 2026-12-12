import TxLaw.Rules.Core

/-!
# Words a court has struck down

A court can hold that a provision cannot be enforced while the Legislature
leaves its words in the code: Penal Code § 21.06 still reads as it did before
*Lawrence v. Texas*. The corpus, and a definition that models the text, show
the words. They do not show whether anyone can be punished under them.

So a rules block keeps the two apart:

* a definition named for the subdivision says what **the words** reach;
* an `Invalidation` records what a court held about them;
* a definition that answers "can this be punished?" asks both (`barred`).

A facial invalidation of a penal statute reaches offenses committed before the
decision too: a facially unconstitutional law is void from its start
(*Smith v. State*, 463 S.W.3d 890 (Tex. Crim. App. 2015)). It stops reaching
new conduct only when the Legislature replaces the struck words
(`repairedOn`) or a later decision overrules the holding (`overruledOn`);
conduct before that day stays protected.
-/

namespace TxLaw.Rules

/-- Who held it. -/
inductive Tribunal where
  /-- The Supreme Court of the United States. -/
  | scotus
  /-- The Court of Criminal Appeals or the Supreme Court of Texas. -/
  | texasHighest
  /-- A federal court below the Supreme Court. -/
  | federal
  /-- A Texas court of appeals. -/
  | appeals
  deriving DecidableEq, Repr

/-- A court's holding that a provision may not be enforced. -/
structure Invalidation where
  /-- The section whose words were struck. -/
  target : Code × String
  /-- The subdivision, such as "(b)(1)"; "" for the whole section. -/
  provision : String
  /-- Case name and citation. -/
  citation : String
  court : Tribunal
  decided : Day
  /-- Whether the words are void for everyone (`true`), or only as applied to
  facts like that case's (`false`). -/
  facial : Bool
  /-- The court's own words, copied exactly. -/
  words : String
  /-- What was held, in plain words. -/
  holding : String
  /-- The day new words replaced the ones struck, if the Legislature has. -/
  repairedOn : Option Day := none
  /-- The day a later decision overruled this one, if one has. -/
  overruledOn : Option Day := none

/-- Does this holding bar punishment for conduct on day `d` under the struck
words? Only a facial holding answers this by the date alone; an as-applied one
depends on facts a block has to model itself. -/
def Invalidation.bars (i : Invalidation) (d : Day) : Bool :=
  i.facial &&
    (match i.repairedOn with | none => true | some r => decide (d < r)) &&
    (match i.overruledOn with | none => true | some r => decide (d < r))

/-- Is the section barred on `d` by any of these holdings? -/
def barred (is : List Invalidation) (sec : Code × String) (d : Day) : Bool :=
  is.any fun i => i.target.1 == sec.1 && i.target.2 == sec.2 && i.bars d

/-- One line saying what was held, for a case report. -/
def Invalidation.describe (i : Invalidation) : String :=
  s!"{repr i.target.1} § {i.target.2}{i.provision} " ++
  (if i.facial then "held invalid on its face" else "held invalid as applied") ++
  s!" by {i.citation}: {i.holding}" ++
  (match i.repairedOn with | none => "" | some r => s!" (words replaced {repr r})") ++
  (match i.overruledOn with | none => "" | some r => s!" (overruled {repr r})")

end TxLaw.Rules
