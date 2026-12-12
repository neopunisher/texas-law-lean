# Moore v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 72543
- Decided: 10 June 1998 (969 S.W.2d 4)
- CourtListener cluster: 1535016
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09, art. 36.19)

## Facts (from the opinion)

On 21 January 1994 Moore shot and killed Samuel Boyd and Patrick Clark in a
club parking lot; he was convicted of the capital murder of Boyd (more than one
person in one criminal transaction) and sentenced to death. A defense witness
testified that Boyd had pushed and grabbed at people, and that Clark twice
tried to run Moore over with his car before Moore fired. The judge charged
self-defense but refused his requests for voluntary manslaughter and murder, so
the jury had no lesser offense.

## What the court decided

Reversed. Voluntary manslaughter (former § 19.04) is a lesser included offense
of murder under art. 37.09(3), sudden passion being essentially a culpable
mental state; the evidence raised it. Murder of Boyd is included in capital
murder under art. 37.09(1), and the self-defense evidence as to Clark raised it.

> "We hold that voluntary manslaughter is a lesser included offense of murder
> under Code of Criminal Procedure Article 37.09(3)"

Results checked:

1. Voluntary manslaughter is a lesser included offense of murder.
2. Murder is a lesser included offense of capital murder.
3. Moore was entitled to the murder instruction.
4. Refusing it over objection, with no other lesser submitted, is reversible.

## Formalization notes

- Governing date: the offense, 21 January 1994, before the 1 September 1994
  repeal of the separate offense of voluntary manslaughter.
- Murder: intentional or knowing (`.knowing` as the floor), death of Boyd.
  Capital murder adds "more than one person murdered in one transaction".
- Voluntary manslaughter is written as former § 19.04 wrote it: murder "except
  that he caused the death under the immediate influence of sudden passion
  arising from an adequate cause". Same mental state, one more circumstance.
- The account for the murder instruction: the testimony that Clark was trying to
  run Moore over supports self-defense against Clark, so Clark's killing was no
  murder; it denies only the multiple-murder element. Whether the self-defense
  testimony is true is for the jury and is not decided.
- Not claimed: the second step for voluntary manslaughter (sudden passion is not
  one of the block's mental states).

## Analysis: claim 1 fails

Art. 37.09(3) reaches an offense that "differs from the offense charged only in
the respect that a less culpable mental state suffices to establish its
commission". The block compares the culpable mental states of § 6.02(d) and
matches other required facts as written. On the words of former § 19.04 voluntary
manslaughter had the same mental state as murder plus a further circumstance, so
`lesserIncluded` says no. The court held the opposite by reading sudden passion
as a mental state that tempers culpability (following *Johnson v. State*, 815
S.W.2d 707, and overruling *Bradley*). That is a binding judicial gloss the block
does not record, so this is left as a failing claim: a gap in the block (pre-1994
homicides), not a formalization error. It is not marked `#disputed`, since the
court's construction is the law for these offenses.

## Staleness

The checker marks the claims *stale* only because the block's heading also names
art. 37.07, amended often since the offense. These claims rest on arts. 37.09
and 36.19, which have not been amended since, so the results stand.

## Update: block revised

Claim 1 is now `#disputed`: former Penal Code § 19.04 is murder 'except that' the death was caused under sudden passion: a further fact, not the less culpable mental state of art. 37.09(3). The court's construction (*Moore*, following *Johnson*) governed these offenses; the block records that in the docstring of `s3709_3` and reads the words.
