# Simons v. State

- Court: Court of Appeals of Texas, Fifth District (Dallas), memorandum opinion (not designated for publication)
- Docket: 05-12-01539-CR (PD-1078-14 in the Court of Criminal Appeals)
- Decided: 24 July 2014
- CourtListener cluster: 4261980
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

The sampled CourtListener document is filed under court "tex", 23 January
2015. It is appellant's pro se petition for discretionary review with the Dallas
court's opinion attached as an appendix. The holding tested here is that
opinion's; the petition's arguments are not.

## Facts (from the opinion)

A convenience store clerk was shot and killed during a robbery in Dallas on
11 April 2008. Justin Smith, charged as a co-defendant, testified that
appellant took Smith's gun, went toward the store and came back with money.
Other evidence:

- Kara Pickens, Smith's girlfriend, joined the men in the car that evening and
  heard appellant say "Man, I had to shoot him"; the next day he told her he
  had gone in to rob the store and shot the clerk who reached for a gun. She saw
  the money divided.
- The clerk's cell phone was missing. From about an hour after the shooting it
  was used to call appellant's two girlfriends and his cousin.
- Shaquan Morgan saw appellant with a Metro PCS flip phone, cash and a small
  gun, and heard him say he had "hit a lick" (robbed someone).
- Simeulle Hickson, a girlfriend, testified he told her he had "merked"
  (killed) someone over money.
- When police came to arrest him he jumped from a second-story window.

The jury was charged that Smith was an accomplice and that his testimony needed
corroboration.

## What the court held

The non-accomplice evidence tended to connect appellant with the offense, so the
jury could consider Smith's testimony; judgment affirmed.

> "accomplice evidence tends to connect appellant to the offense."

(From "the non-accomplice evidence", which is split across a line in the
sampled text.)

Results checked:

1. Smith is an accomplice as a matter of law, so art. 38.14 asks for
   corroboration.
2. The other evidence is enough for the conviction to rest on Smith's testimony.

## Formalization notes

- Governing date: the offense, 11 April 2008. Art. 38.14 has not changed since
  1965.
- `smith.chargedSameOrLesser := true` from "was charged as a co-defendant".
- `items`: the statements to Pickens, Morgan and Hickson are `ownAdmission`; the
  use of the clerk's missing phone among appellant's associates, with Morgan
  seeing him with a phone of that kind, is read as `fruitsOrWeapon` (a judgment:
  the phone was not found on him); being in the car with Smith that evening is
  `withAccompliceNearOffense`; the jump from the window is `suspiciousConduct`
  (stated in the facts, not relied on in the discussion). The result does not
  depend on the phone or the window: an admission connects by itself.
- Not used: LaShell Simon's earlier statement, admitted only to impeach her.
- Appellant's petition argues Pickens was also an accomplice. The opinion does
  not address that, and she is treated as a non-accomplice here, as the court
  treated her.
