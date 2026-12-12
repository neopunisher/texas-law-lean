# Gill v. State

- Court: Court of Criminal Appeals of Texas (en banc); opinion by Campbell, J.
- Decided: 23 March 1994
- CourtListener cluster: 2433114
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

On 5 February 1990 Percy Westmoreland, 78, was thrown to the floor under a
blanket in his home and a sack of store receipts was taken. The accomplice,
Steve Evans, testified that he and Gill did it. Two other witnesses saw Gill and
Evans come into an apartment about 45 to 60 minutes later, Evans carrying a
sack, go straight to a bedroom without speaking and pour out money and other
items. Gill knew Westmoreland and lived near him. Convicted of aggravated
robbery of a person 65 or older; 50 years.

## What the court held

The court of appeals reversed for want of corroboration, requiring possession of
stolen property to be exclusive. The Court of Criminal Appeals disavowed that
rule (*Rubio*) and reversed: the evidence taken as a whole tended to connect
Gill to the offense. Clinton, J., dissented.

> "we hold that the non-accomplice evidence adduced at appellant’s trial was sufficient to satisfy the accomplice witness rule"

Results checked:

1. Evans was an accomplice as a matter of law.
2. The corroboration sufficed.
3. The court of appeals' result is rejected.

## Formalization notes

- `evans`: his own account makes him a participant (the opinion calls him an
  accomplice as a matter of law).
- Items: "acted secretively" is `suspiciousConduct`; together with Evans within
  the hour is `withAccompliceNearOffense`; the jointly held items are
  `fruitsOrWeapon` ("found with him"), which the block counts whether or not
  possession is exclusive. That matches the court's holding; the block has no
  field for exclusivity.
- The result does not hang on that item: without `fruitsOrWeapon` the block
  still connects, by proximity plus suspicious conduct. The court judged the
  evidence as a whole and did not say either route alone would do.
- Not modelled: the sufficiency of the proof of aggravated robbery itself (not
  in issue).

## Stale marks

The checker marks all three claims stale because the block also reads art. 38.22,
amended in 2001. That amendment does not touch art. 38.14, which the block says
is unchanged since 1965. This is not a finding.

Not legal advice.
