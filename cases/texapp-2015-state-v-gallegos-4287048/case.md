# State v. Gallegos

- Court: Court of Appeals of Texas, Eighth District (El Paso), No. 08-14-00271-CR
  (not designated for publication; the case sample lists it under `texcrimapp`,
  but the document is the court of appeals' opinion)
- Decided: 9 December 2015
- CourtListener cluster: 4287048
- Block: `TxLaw.Rules.PE.CriminalMischief`

## Facts (from the opinion)

On 26 June 2011 Gallegos acted as lookout while a companion broke into
vehicles in a bar's parking lot. A Mazda's door handle, undamaged when its
owner went into the bar, was damaged when he came out; he paid $120 to repair
it, and there was no other evidence of loss. The information alleged class A
criminal mischief ($500 or more but less than $1,500). The jury convicted; at
the punishment hearing the trial court granted a directed verdict of
acquittal.

## What the court held

The acquittal was improper. The State conceded the loss was only $120, so the
evidence could not support class A; the judgment is reformed to the lesser
included class B offense.

> "Criminal mischief causing $120 in damage is a class-B misdemeanor."

Results checked:

1. $120 of damage is a class B misdemeanor.
2. Not the class A misdemeanor the jury found.
3. The offense was committed: the trial court's acquittal does not stand.

## Formalization notes

- Governing date: the offense, 26 June 2011.
- `loss := 120_00`, the repair cost.
- `act := .damaged`, no consent, intentional or knowing: elements the jury found
  and the court held supported. Claim 3 therefore adds little: it only checks
  that nothing in § 28.03(a) or (k) takes these facts out of the offense.
- Gallegos's liability as a party (lookout; Penal Code § 7.02(a)(2)) is not
  claimed: whether he acted with intent to promote or assist is the inference
  the court reviewed for sufficiency, not a fact to enter.
- The rule that a trial court has no power to enter judgment notwithstanding the
  verdict, and reformation to a lesser included offense on appeal, are not
  computed by any block.

## Analysis

All three agree with the block. The report marks them stale because § 28.03 was
amended in 2015 (the class B band went from $50–$500 to $100–$750); $120 falls
in class B under both. Not legal advice.
