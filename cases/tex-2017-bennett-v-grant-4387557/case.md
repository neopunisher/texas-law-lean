# Bennett v. Grant

- Court: Supreme Court of Texas
- Docket: 15-0338
- Decided: 28 April 2017
- CourtListener cluster: 4387557
- Block: `TxLaw.Rules.CP.ExemplaryDamagesCap`

## Facts (from the opinion)

After a ranch hand, Grant, turned photographs of Bennett's sale of another
rancher's cattle over to police, Bennett pursued criminal charges against him
until an indictment was returned. Grant had to post a $10,000 bond and hire
lawyers. The jury found malicious prosecution. Actual damages were $10,703
($5,000 mental anguish, $5,703 attorney fees). The trial court rendered $1
million exemplary damages against each of Bennett and Bonham Corporation; the
court of appeals reduced each to $512,109.

## What the court decided

The cap does not apply: securing execution of a document (the indictment) by
deception, § 32.46, is listed in § 41.008(c)(11). The awards were still
unconstitutionally excessive and were sent back for remittitur.

> "The court of appeals correctly applied Chapter 41’s cap-busting exception."

Results checked:

1. § 41.008 does not limit the exemplary damages.
2. The petitioners' position that the cap applies, rejected.

## Formalization notes

- Governing date: the indictment. The opinion gives no date; 1 January 2004 is
  a stand-in.
- `item := .c11`: that an indictment is a document affecting a pecuniary
  interest is the Court's construction of § 32.46(a), put into the item. The
  claim does not test it.
- `grade := .stateJail`: the Court says only that this is "a felony". Under
  § 32.46(b) the grade depends on the value of the pecuniary interest, and it
  is a felony only from $2,500 (today's ladder). No block computes § 32.46; I
  take the value to be between the $5,703 fees and the $10,000 bond. The Court
  made no value finding. Below that value the block would keep the cap
  (claim 3, not a holding).
- `mental := .intentional`: the jury found malice, and § 32.46 asks for intent
  to defraud or harm.
- The due process limit and the Corporation's liability are not modelled.

Not legal advice.
