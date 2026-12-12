# Fogo v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 15 April 1992
- CourtListener cluster: 1766905
- Block: `TxLaw.Rules.PE.CulpabilityAndParties` (§§ 7.01, 7.02(a)(2))

## Facts (from the opinion)

Fogo was indicted for knowingly making, on 12 October 1988, a cash political
contribution of more than $100 to a candidate and officeholder. Election Code
§ 253.033(a) forbids the candidate to accept such a contribution; no provision
forbids in words the making of it. The State relied on § 253.003(a) and, in the
alternative, on the law of parties: Fogo aided the candidate's offense. He was
convicted and fined $250.

## What the court decided

The indictment alleged no offense and had to be quashed; the judgment was
reversed with instructions to dismiss. On the party theory the court granted
that § 7.02's words are sweeping, but held that

> "an application of that language to the facts of this case would lead to a
> result that is so unlikely the Legislature could not have intended it."

The Legislature, having penalized only the recipient, apparently intended not
to criminalize the giver.

Results checked:

1. The law of parties does not make the contributor guilty of the candidate's
   acceptance offense.

## Formalization notes

- Governing date: the act charged, 12 October 1988. § 7.02(a) has not changed.
- To test the party theory as the court took it, everything it needs is granted:
  the candidate committed the acceptance offense, Fogo aided it by giving, and
  he wanted it accepted. The opinion does not find the candidate's knowledge;
  the court decided on the indictment.
- The construction of § 253.003(a) and the vagueness point are not modelled (no
  Election Code block covers them).

## Analysis: the court departed from the words

The block makes Fogo a party, and so do the words: "acting with intent to
promote or assist the commission of the offense, he solicits, encourages,
directs, aids, or attempts to aid the other person to commit the offense"
(§ 7.02(a)(2)). They have no exception. The court said the plain language "is
sweeping" and supplied one because applying it would give a result the
Legislature could not have intended (footnote 4 quotes LaFave and Scott on a
participant "inevitably incident" to the offense). The claim is therefore marked
`#disputed`; the rules are unchanged, and the block's "Not modelled" now names
this limit, so its "he is a party" is not the law for this kind of participant.

The checker still labels the result stale because of the 1994 amendment to
§ 15.01, which the claim does not use; §§ 7.01 and 7.02(a) read as they did in
1988. The disagreement is not an effect of the date.
