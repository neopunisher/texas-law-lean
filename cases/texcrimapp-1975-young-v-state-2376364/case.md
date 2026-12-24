# Young v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 3 December 1975
- CourtListener cluster: 2376364
- Block: `TxLaw.Rules.PE.SelfDefense`

## Facts (from the opinion)

The offense was on 21 January 1974. Young said the deceased had threatened him
earlier; fearing for his life, he went to the deceased's house to "try to get it
straight", armed with a gun. By his account and a defense witness's, the
deceased came at him with a broom, kneed and kicked him, and Young backed up and
shot him twice. A State witness said the deceased had told Young to leave, Young
started to pull a gun, and the deceased grabbed for it. The court charged on
self-defense and on provoking the difficulty, but refused to tell the jury that
arming himself and seeking an amicable settlement did not cut off self-defense.

## What the court held

Reversed. The testimony raised self-defense ("It is clear from the testimony of
appellant that he did raise the issue."), the evidence also raised provocation,
and once provocation is charged the jury must be told of the right to arm and
seek an explanation. The 1974 Penal Code did not abolish that rule.

Results checked:

1. Young's account raises self-defense with deadly force.
2. Going armed to seek a discussion does not by itself make his force
   unjustified.

## Formalization notes

- Governing date: the offense, 21 January 1974. The claims use
  `selfDefenseRaised`, which reads today's text.
- Claim 1 is Young's own account: no provocation (that is the State witness's
  version, which the jury had to weigh), deadly force believed necessary, and
  reasonableness left to the jury (`selfDefenseRaised`). His carrying is left
  as not found unlawful: the opinion makes no finding under § 46.02.
- Claim 2 adds what the law then made of the carrying: a handgun carried to
  another's house was an offense under the 1974 § 46.02, so
  `soughtDiscussionUnlawfullyArmed := true`.
- The place is someone else's home; whether Young was still allowed there when
  he fired is disputed and does not change the claims.

## Analysis

Claim 2 fails: § 9.31(b)(5) now says force is not justified if the actor sought
a discussion while carrying a weapon in violation of § 46.02. The 1974
§ 9.31(b) quoted in the opinion has only (1)-(4) and (b)(1)-(4) are all false
here, so the court was right on the text before it. (b)(5) came with the 1995
acts (the block dates the 1995-2007 text as Acts 1995, chs. 190 and 235) and
`justifiedOn` answers `none` before 1 September 1995, so the block has no 1974
version to test this with. The failure is a gap in the block's earlier texts,
not a disagreement with its reading of today's. The checker does not mark the
claim stale only because this block is not yet in the rules catalog. Today's
§ 46.02 is also much narrower, so the same carrying might not violate it now.
Not legal advice.

## Block change since the analysis above (December 2026)

`PE.SelfDefense` now has dated texts from 1 January 1974.
`selfDefenseRaisedOn (date 1974 1 21) armed` is `some true`, as the court held,
because the 1974 text had no § 9.31(b)(5). The claims here were not moved to it,
so claim 2 still shows as stale and failing.
