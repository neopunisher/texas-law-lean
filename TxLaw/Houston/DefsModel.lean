import TxLaw.Houston.Model

/-!
# Houston definitions as data

Every entry of every "Definitions" section of the Code of Ordinances, as
`tools/houston_defs.py` splits it out of the print: the term, where it is
defined, and what it is defined as. `TxLaw/Houston/Defs.lean` holds the data,
`TxLaw/Houston/DefsCheck.lean` what the kernel checks about it.

Terms and wordings are compared through keys, as labels are elsewhere:

- `key` is `keyOf` of the term's letters (`letters`), so "Multi-family
  residential" and "multifamily residential" are one term, whatever the case;
- `wording` is `keyOf` of the definition's letters and digits (`alnum`), so two
  definitions have the same wording exactly when they say the same words,
  ignoring case, spacing and punctuation.

`#guard`s in `DefsCheck.lean` recompute both keys from the stored strings.

The entries are sorted by `key`, so all the definitions of one term stand
together, and the terms defined more than once are the runs of equal keys
(`runsOf`). The kernel computes those runs from the data and checks them
against the lists the generator wrote.
-/

namespace TxLaw.Houston

/-- The ASCII letters of `s`. -/
def letters (s : String) : String := String.ofList (s.toList.filter Char.isAlpha)

/-- The ASCII letters and digits of `s`. -/
def alnum (s : String) : String := String.ofList (s.toList.filter Char.isAlphanum)

/-- One entry of a definitions section. -/
structure HDef where
  /-- The term as printed, spacing collapsed. -/
  term : String
  /-- `keyOf (letters term)` -/
  key : Nat
  /-- Where the defining section is in `Gen.code`, and its key. -/
  chap : Nat
  sec : Nat
  secKey : Nat
  /-- The entry says "has the meaning ascribed in section ...". -/
  refers : Bool
  /-- The definition as printed, from the verb on (at most 1200 characters). -/
  text : String
  /-- `keyOf (alnum text)` -/
  wording : Nat

/-- The entry's section is where the entry says it is. -/
def HDef.placed (code : List HChapter) (d : HDef) : Bool :=
  sectionAt code d.chap d.sec d.secKey

/-- Keys never decrease along the list. -/
def keysSorted : List HDef → Bool
  | a :: b :: rest => Nat.ble a.key b.key && keysSorted (b :: rest)
  | _ => true

/-- The runs of equal keys from index `start`, with `len` entries of key `k`
seen so far; only runs of two or more are kept, as (first index, length). -/
def runsGo : List HDef → Nat → Nat → Nat → Nat → List (Nat × Nat)
  | [], _, start, len, _ => if Nat.ble 2 len then [(start, len)] else []
  | d :: rest, i, start, len, k =>
    if Nat.beq d.key k then runsGo rest (i + 1) start (len + 1) k
    else (if Nat.ble 2 len then [(start, len)] else []) ++ runsGo rest (i + 1) i 1 d.key

/-- Terms defined more than once: maximal runs of equal keys, of length two or
more, as (index of the first entry, number of entries). -/
def runsOf : List HDef → List (Nat × Nat)
  | [] => []
  | d :: rest => runsGo rest 1 0 1 d.key

/-- The entries of a run. -/
def runEntries (defs : List HDef) (r : Nat × Nat) : List HDef :=
  (defs.drop r.1).take r.2

/-- Some two definitions in the run use different words. -/
def runDiffers (defs : List HDef) (r : Nat × Nat) : Bool :=
  match runEntries defs r with
  | [] => false
  | a :: rest => rest.any fun b => !Nat.beq a.wording b.wording

/-- Does the section at `(chap, sec)` define the term keyed `key`? -/
def definesAt (defs : List HDef) (chap sec key : Nat) : Bool :=
  defs.any fun d => Nat.beq d.chap chap && Nat.beq d.sec sec && Nat.beq d.key key

/-- A pointer: entry `src` says its term "has the meaning ascribed in section"
at `(chap, sec)`, keyed `secKey`. -/
structure HPointer where
  src : Nat
  chap : Nat
  sec : Nat
  secKey : Nat

def HPointer.placed (code : List HChapter) (p : HPointer) : Bool :=
  sectionAt code p.chap p.sec p.secKey

/-- The target section defines the pointing entry's term. -/
def HPointer.resolves (defs : List HDef) (p : HPointer) : Bool :=
  match nth defs p.src with
  | none => false
  | some d => d.refers && definesAt defs p.chap p.sec d.key

/-- Is `pat` a contiguous part of `s`? -/
def occursIn (pat : List Char) : List Char → Bool
  | [] => pat.isEmpty
  | c :: cs => (pat.isPrefixOf (c :: cs)) || occursIn pat cs

/-- A pointer the target does not resolve, with the letters of the term and of
the target section's whole text, lower-cased. -/
structure HMiss where
  ptr : HPointer
  term : String
  text : String

/-- The target section's text does not contain the term at all. -/
def HMiss.absent (m : HMiss) : Bool := !occursIn m.term.toList m.text.toList

end TxLaw.Houston
