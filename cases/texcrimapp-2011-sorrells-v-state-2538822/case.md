# Sorrells v. State

- Court: Court of Criminal Appeals of Texas (unanimous)
- Docket: PD-1802-09
- Decided: 22 June 2011
- CourtListener cluster: 2538822
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

The corpus holds the same opinion again as clusters 2944843 and 2944842; it is
formalized once, here.

## Facts (from the opinion)

Early on 30 January 2005, outside an Austin nightclub, Sorrells told Frances
Reynolds to get off a parked SUV and struck her on the head with a gun in his
hand. When Nathaniel Rice approached, Sorrells turned, pulled back the slide
and asked whether Rice had a problem too; Rice punched him, Sorrells hit Rice
with the gun, and others joined in. Rice's necklace (about $1,000) was missing
right after the assault; a witness saw it on the ground during the assault. It
was later found in Sorrells's jacket, worn by a companion.

## What the court held

The Thirteenth Court of Appeals held the evidence insufficient: the assault had
another motive (to get Reynolds away from the SUV and keep Rice from
interfering), so it could not be found "in the course of committing theft"; it
reformed the judgment to assault by threat. The Court of Criminal Appeals
reversed. A rational juror could find Sorrells took the necklace and that the
assault and theft were simultaneous, and the assault's motive is not an element:

> "may be probative of the nexus element, but it is not itself an element of the offense of robbery"

Results checked:

1. Aggravated robbery (first degree) although the assault had another motive.
2. The court of appeals' result (not aggravated robbery) is rejected.

## Formalization notes

- Governing date: the offense, 30 January 2005.
- The robbery alleged is the threat to Rice under § 29.02(a)(2) with the gun
  (§ 29.03(a)(2)); no injury theory is entered.
- `timing := .duringTheft`: the court's reading of the evidence that the
  necklace left Rice during the assault.
- `intendedToGetOrKeep := false`: the block's docstring for this field is "what
  the violence or threat was for". The court decided the case on the footing
  that the assault's motive (moving Reynolds, keeping Rice off) need not be the
  theft, so the field is set to that alternative motive.
- Law of parties was not reached by the court and is not modelled.

## Analysis: both claims fail

With these facts `theftNexus` is false and the block gives no robbery. Changing
only `intendedToGetOrKeep` to `true` gives first degree (the `example` in
`Case.lean`).

The words of § 29.02(a) are "in the course of committing theft ... and with
intent to obtain or maintain control of the property". They require an intent
about the property. They do not say the violence or threat must be *for* that
purpose. The block's field adds that gloss ("what the violence or threat was
for"), which follows the practice commentary and the line of cases it quotes
(*Lane*, *Ibanez*). *Sorrells* separates the two: the taking shows the intent
to obtain the necklace, and the motive of the assault is only evidence on the
nexus. The same field also says it is `false` for "a theft thought of only
afterwards", which does not describe a theft simultaneous with the assault.

So the disagreement is about how the field is described, not about the court
departing from the statute. A reader who takes `intendedToGetOrKeep` to mean
"intent to obtain or keep the property, held when the violence happened" gets
the court's result. The claims are left failing as a finding: the block should
either reword the field or record an open question on whether the violence
must be for the purpose of the theft. Not legal advice.
