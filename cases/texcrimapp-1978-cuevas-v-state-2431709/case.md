# Cuevas v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 20 December 1978 (575 S.W.2d 543)
- CourtListener cluster: 2431709
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder of a hostage in the 1974 Huntsville prison siege; death
sentence. Venireman Whorton said that unless the defendant was insane he would
assess death and did not think he would consider life. Questioned by the court,
he said he would answer the punishment questions on the evidence and that his
earlier answer would be different. The defense challenge was overruled. The
defense used its last peremptory challenge on Whorton, asked for another and was
refused, and said it would have struck juror Thomas, who sat.

## What the court held

The challenge was improperly overruled; reversed and remanded. Four judges
dissented, saying the answers conflicted and the trial court resolved them.

> "We hold that appellant's challenge for cause was improperly overruled."

Results checked:

1. Whorton was subject to the defense's challenge under art. 35.16(c)(2).
2. Overruling the challenge was not upheld.
3. The error was preserved.
4. The denial reversed the conviction.

## Formalization notes

- `wouldNotConsiderMinimum`: life was the minimum for capital murder.
- `vacillates := true`: the record quoted has answers both ways, and the field
  is "Gives inconsistent or equivocal answers about following the law".
- The art. 35.16 rules are the current ones; `challengeableOn` starts in 1991.

## Analysis (claims 2 and 4 fail)

The block is off for this case. `rulingUpheld` and `denialReverses` stop
reviewing once a juror has vacillated at all. The court reversed although the
juror's last answers went the other way, holding that basing answers on the
evidence is not the same as considering a life sentence. The later deference
rule (*Granados*, 2002) is applied here without a date, and `vacillates` cannot
tell a retraction that misses the point from real doubt. The dissent's position
is what the block computes. Setting `vacillates := false` would make the claims
pass, but only by adopting the majority's view of the answers as a fact.

`case.py` labels these two failures *stale* because the functions take no day.
No amendment to art. 35.16 causes them: they come from case-law rules on
deference and preservation that the block applies without a date.

Not legal advice.
