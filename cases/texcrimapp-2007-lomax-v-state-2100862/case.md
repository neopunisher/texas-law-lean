# Lomax v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0944-06 (233 S.W.3d 302)
- Decided: 27 June 2007
- CourtListener cluster: 2100862 (cluster 2938938 is the same opinion)
- Blocks: `TxLaw.Rules.PE.CulpabilityAndParties`, `TxLaw.Rules.PE.CapitalMurder`

## Facts (from the opinion)

Lomax was committing felony DWI (he had two prior DWI convictions) on a crowded
street, tailgating, speeding and weaving, with about three times the legal
alcohol concentration. His car collided with another and a five-year-old girl
died. He was convicted of felony murder under § 19.02(b)(3) with felony DWI as
the underlying felony, and sentenced as an habitual offender to 55 years. He
argued that the underlying felony must supply a culpable mental state, which
DWI cannot.

## What the court held

"We hold that Section 19.02(b)(3) plainly dispenses with a culpable mental
state." Felony DWI can be the underlying felony; judgment affirmed. Johnson,
J., dissented (in pari materia with intoxication manslaughter).

Results checked:

1. § 19.02(b)(3) requires no culpable mental state.
2. Felony DWI itself requires none (§ 49.11).
3. The conviction stands with no culpable mental state proved, as murder in the
   first degree.
4. Rejected: that § 19.02(b)(3) requires at least recklessness.

## Formalization notes

- Governing date: the opinion gives no date for the collision. 1 January 2002 is
  a stand-in (the appeal in the Tenth Court of Appeals is a 2003 docket). No
  claim turns on the day within 1995–2002.
- **Not an independent test of claim 1.** The block takes the rule that
  § 19.02(b)(3) dispenses from this opinion (`Silent.felonyMurder`). The claim
  is a regression check of the block against its source. Claim 2 comes from the
  words of § 49.11.
- `actorAge := 30` is a stand-in; the opinion gives no age and the result does
  not turn on it. The victim's age (5) would make an intentional or knowing
  killing capital; this one was neither alleged nor found.
- Not modelled: in pari materia (Gov't Code § 311.026), the vagueness
  challenge, the habitual-offender range (§ 12.42(d)).
- Not legal advice.
