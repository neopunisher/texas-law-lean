import TxLaw.Harris.Coverage
import TxLaw.Harris.Norms.S01
import TxLaw.Harris.Norms.S02
import TxLaw.Harris.Norms.S03
import TxLaw.Harris.Norms.S04a
import TxLaw.Harris.Norms.S04b
import TxLaw.Harris.Norms.S05a
import TxLaw.Harris.Norms.S05b
import TxLaw.Harris.Norms.S06
import TxLaw.Harris.Norms.S07a
import TxLaw.Harris.Norms.S07b
import TxLaw.Harris.Norms.S08
import TxLaw.Harris.Norms.S09
import TxLaw.Harris.Norms.S10
import TxLaw.Harris.Norms.S11
import TxLaw.Harris.Norms.S12
import TxLaw.Harris.Norms.S13
import TxLaw.Harris.Norms.S14
import TxLaw.Harris.Norms.S15
import TxLaw.Harris.Norms.S16a
import TxLaw.Harris.Norms.S16b
import TxLaw.Harris.Norms.S17
import TxLaw.Harris.Norms.S18
import TxLaw.Harris.Norms.S19
import TxLaw.Harris.Norms.S20
import TxLaw.Harris.Norms.S21
import TxLaw.Harris.Norms.S22
import TxLaw.Harris.Norms.S23
import TxLaw.Harris.Norms.S24a
import TxLaw.Harris.Norms.S24b
import TxLaw.Harris.Norms.S25
import TxLaw.Harris.Norms.S26
import TxLaw.Harris.Norms.S27
import TxLaw.Harris.Norms.S28a
import TxLaw.Harris.Norms.S28b
import TxLaw.Harris.Norms.S29
import TxLaw.Harris.Norms.S30
import TxLaw.Harris.Norms.S31
import TxLaw.Harris.Norms.S32
import TxLaw.Harris.Norms.S33a
import TxLaw.Harris.Norms.S33b
import TxLaw.Harris.Norms.S34
import TxLaw.Harris.Norms.S35
import TxLaw.Harris.Norms.S36
import TxLaw.Harris.Norms.S37a
import TxLaw.Harris.Norms.S37b
import TxLaw.Harris.Norms.S38a
import TxLaw.Harris.Norms.S38b
import TxLaw.Harris.Norms.S39
import TxLaw.Harris.Norms.S40a
import TxLaw.Harris.Norms.S40b
import TxLaw.Harris.Norms.S41
import TxLaw.Harris.Norms.S42a
import TxLaw.Harris.Norms.S42b
import TxLaw.Harris.Norms.S43a
import TxLaw.Harris.Norms.S43b
import TxLaw.Harris.Norms.S44

/-! # Every encoded provision is formalized

Each shard checks that every non-blank line of each of its provisions is covered
by a norm, a `SameAs` link to identical text, or an aside (history note, editor's
note, caption, placeholder, example). This module checks that the shards together
take in every provision the coverage ledger marks `encoded`. -/

namespace TxLaw.Harris.Norms
open TxLaw.Harris TxLaw.Harris.Coverage
open TxLaw.Harris.Norm (Shard Norm SameAs Aside Src dupIds lns coveredBy)

def shards : List Shard := [S01.shard, S02.shard, S03.shard, S04a.shard, S04b.shard, S05a.shard, S05b.shard, S06.shard, S07a.shard, S07b.shard, S08.shard, S09.shard, S10.shard, S11.shard, S12.shard, S13.shard, S14.shard, S15.shard, S16a.shard, S16b.shard, S17.shard, S18.shard, S19.shard, S20.shard, S21.shard, S22.shard, S23.shard, S24a.shard, S24b.shard, S25.shard, S26.shard, S27.shard, S28a.shard, S28b.shard, S29.shard, S30.shard, S31.shard, S32.shard, S33a.shard, S33b.shard, S34.shard, S35.shard, S36.shard, S37a.shard, S37b.shard, S38a.shard, S38b.shard, S39.shard, S40a.shard, S40b.shard, S41.shard, S42a.shard, S42b.shard, S43a.shard, S43b.shard, S44.shard]

def allNorms : List Norm := shards.flatMap (·.norms)
def allSameAs : List SameAs := shards.flatMap (·.sameAs)
def allAsides : List Aside := shards.flatMap (·.asides)

/-- Encoded ledger entries no shard takes in. -/
def unformalized : List (Nat × Nat) :=
  let keys := shards.flatMap fun s => s.items.map fun (c, n) => (c, keyOf n)
  (ledger.filter (·.status == .encoded)).filterMap fun e =>
    if keys.contains (e.chap, e.key) then none else some (e.chap, e.key)

#guard unformalized.isEmpty
#guard shards.all (·.problems.isEmpty)
-- Norm ids are unique across the whole code, not just within a shard.
#guard (dupIds (allNorms.map (·.id))).isEmpty

/-! ## Whole-code line coverage

Every non-blank line of every one of the 2,560 provisions, whatever its ledger
status, is covered by some shard's norm, `SameAs` link or aside. Headings have
no lines; narrative and external provisions are covered by `S44` or by the shard
of the regulation they sit in. -/

def allSrcs : List Src :=
  allNorms.map (·.src) ++ allSameAs.map (·.src) ++ allAsides.map (·.src)

/-- Sources grouped by chapter, so each provision searches only its chapter's. -/
def srcsOf (chap : Nat) : List Src := allSrcs.filter (·.chap == chap)

/-- Provisions with a non-blank line no shard covers, and those lines. -/
def uncoveredAnywhere : List (Nat × String × List Nat) :=
  let chaps := (lineTable.map (·.chap)).eraseDups
  chaps.flatMap fun c =>
    let srcs := srcsOf c
    (lineTable.filter (·.chap == c)).filterMap fun i =>
      match coveredBy i.chap i.name srcs with
      | none => none
      | some ls =>
        match (lns 1 i.lines).filter fun l => !i.blank.contains l && !ls.contains l with
        | [] => none
        | miss => some (i.chap, i.name, miss)

#guard lineTable.length == 2560
#guard uncoveredAnywhere.isEmpty

end TxLaw.Harris.Norms
