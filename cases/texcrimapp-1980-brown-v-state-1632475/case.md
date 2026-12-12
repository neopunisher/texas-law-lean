# Brown v. State

- Court: Court of Criminal Appeals of Texas
- Date: 23 January 1980
- CourtListener cluster: 1632475

## Facts

An officer went into a San Antonio restaurant. Brown was shouting and screaming
at a waitress about her food. The officer told her to quiet down; she kept
yelling, loud enough to be heard by his partner outside through a glass door. He
arrested her for disorderly conduct. A search of her purse, on 24 August 1975,
found a syringe, a burned bottle cap and a capsule of heroin.

## What the court held

Unreasonable noise in a public place is an offense (Penal Code § 42.01(a)).
"The officer was authorized to arrest." (art. 14.01(b)). The purse search was
upheld because *United States v. Chadwick* did not apply retroactively.
Affirmed.

## Results checked

1. Art. 14.01 authorized the officer's arrest for disorderly conduct committed in
   his presence.

## Formalization notes

- `offense := .classC`: disorderly conduct by unreasonable noise under § 42.01.
- `perceived := .theOffense`: the officer heard and saw the shouting. The trial
  court was free to disbelieve the witnesses who heard nothing.
- `violence` and `endangersOthers` are left false: nothing of that kind is stated,
  and the court relied on art. 14.01(b), which needs neither.
- The claim is made dated by asserting the arrest is after 28 August 1967, the
  start of the text the block has.
- Not tested: the purse search. It turned on whether *Chadwick* was retroactive,
  which no block computes.

Not legal advice.
