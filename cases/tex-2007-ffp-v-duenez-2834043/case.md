# F.F.P. Operating Partners, L.P. v. Duenez

- Court: Supreme Court of Texas
- Docket: 02-0381
- Decided: 11 May 2007, substituted on denial of rehearing (237 S.W.3d 680)
- CourtListener cluster: 2834043
- Blocks: `TxLaw.Rules.AL.FurnishingAlcoholAndDramShop`,
  `TxLaw.Rules.CP.ProportionateResponsibility`
- The withdrawn opinion of 3 November 2006 (cluster 2833663) states the same
  holding; the dissents are clusters 2834042, 2833662 and 2833661.

## Facts (from the opinion)

After drinking much of the day, Roberto Ruiz bought a twelve-pack at a Mr. Cut
Rate store owned by F.F.P.; the assistant manager sold it to him. About a mile
and a half on, he crossed the center line and hit the Duenez family's car (July
1997). The jury found that at the sale it was apparent to the seller that Ruiz
was obviously intoxicated to the extent that he presented a clear danger to
himself and others, and that his intoxication was a proximate cause of the
collision. It returned a $35 million verdict against F.F.P. No question was
submitted on Ruiz's share; F.F.P. had named him as a responsible third party
and contribution defendant.

## What the court decided

Reversed and remanded for a new trial. Chapter 33 applies to dram shop claims,
including a third party's; the provider owes its proportionate share unless
that share exceeds 50 percent. The court of appeals' vicarious liability, with
no apportionment, was rejected.

> "A tortfeasor who was found less than fifty-one percent responsible does not
> have to pay the entire amount of damages, only his or her proportionate
> share."

Results checked:

1. The jury's findings make out a § 2.02(b) claim against the store.
2. At any share of 50 percent or less, F.F.P. owes only that share.
3. At any share over 50 percent, F.F.P. owes all the recoverable damages.
4. Rejected (court of appeals): F.F.P. owes the whole recoverable amount
   whatever its share.

## Formalization notes

- Governing date: the collision, July 1997; the day of the month is not given,
  so 1 July stands in. The court says the 1995 version of chapter 33 applies.
- Dram shop facts: a sale (`trade := .otherSeller`, `gave`); both dangers and causation
  as the jury found. The ages of Ruiz and the seller are not given; 21 is a
  placeholder that § 2.02(b) does not read.
- No percentages were ever found, so none is invented: claims 2 to 4 range over
  every share of F.F.P., with the rest on Ruiz as responsible third party.
- `damages` is the $35 million verdict, used only as the base of the shares
  (three family members later settled; the claims hold for any base).
- `claimant := 0`: no negligence of the plaintiffs was alleged. The minors'
  claims had no settling persons.
- The blocks read today's §§ 2.02, 33.003 and 33.013 (2003 and 2005
  amendments), so the checker may mark claims stale.
- Not modelled: whether chapter 33 applies to the cause of action (§ 33.002),
  which was the point argued; contribution and severance.
- Claim 3 rests on the block's assumed reading of § 33.013(b)'s "in addition
  to" (`CaseLaw.inAdditionToMeaning`): a jointly liable defendant owes the
  § 33.012 amount once.
- `#rules` is run on the sale only (running the chapter 33 block would need an
  invented percentage), so the report lists no chapter 33 open questions.

Not legal advice.
