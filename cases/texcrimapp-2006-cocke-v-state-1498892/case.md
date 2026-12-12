# Cocke v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1351-05 · Decided: 20 September 2006
- CourtListener cluster: 1498892
- Also: cluster 2937541 (slip-opinion copy of the same opinion)
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

In May 2003 a truck and several guns were stolen from the home of Cocke's former
father-in-law. Cocke gave two of the rifles to Bundrant as "rent" for staying on
Bundrant's property and sold a rifle and a handgun to Sneed below market value.
Both men testified that they first met him when he came to the property already
holding the guns, that they took no part in any burglary with him, did not know
the victim or where he lived, and did not know the guns were stolen. Bundrant
suspected the truck might be stolen. Neither was a defendant. Cocke asked for an
accomplice-witness instruction; it was refused, and a jury convicted him of
burglary of a habitation.

## What the court held

Neither man was an accomplice as a matter of law or of fact, so the evidence did
not raise the instruction. The court of appeals, which had reversed, was reversed.

> "The trial court did not err in failing to submit an accomplice-witness instruction because the evidence did not raise the issue."

Results checked: neither witness is an accomplice; no instruction (and no
question for the jury) on either; the court of appeals' result rejected.

## Formalization notes

- `affirmativeAct := false`: on the testimony, both met Cocke after he already
  had the property, so neither did anything before or during the burglary.
  `sharedIntent := false`: neither knew of the burglary.
  `participationDisputed` stays `false`: the opinion reports no conflicting
  evidence on those two points.
- Receiving or buying the stolen guns afterwards is entered as help or knowledge
  only afterwards. The court's separate point that a below-market price does not
  by itself make a buyer an accomplice (*Peaden*) is about receiving, which the
  block treats as after the offense.
- The court of appeals' second holding (an instruction on the reasonableness of
  their explanations for possessing the property) is not modelled.
- The life sentence as a habitual offender (§ 12.42) was not in issue.

Not legal advice.
