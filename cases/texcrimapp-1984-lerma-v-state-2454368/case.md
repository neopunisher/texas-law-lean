# Lerma v. State

- Court: Court of Criminal Appeals of Texas, Nos. 62537, 62981
- Decided: panel opinion 24 November 1982; opinion on the State's motions for
  rehearing (en banc) 21 November 1984 (679 S.W.2d 488)
- CourtListener cluster: 2454368
- Block: `TxLaw.Rules.PE.CulpabilityAndParties` (§§ 7.01, 7.02(a))

## Facts (from the opinion)

On 25 March 1978 Guadalupe Lerma and his brother Salustrio argued with several
men outside a bar in Rosenberg. With the men around their van, Salustrio loaded
a shotgun; Guadalupe told him to shoot into the air to scare the men away so
that they could drive off. Salustrio fired once into the air; a man grabbed the
barrel and the gun discharged again. Johnny Vasquez was killed. Both brothers
were convicted of involuntary manslaughter (recklessly causing death); the
State's theory for Guadalupe was that he was a party.

## What the court held

The panel held the evidence sufficient to convict Guadalupe as a party: a party
to the reckless offense is one who solicited, encouraged or directed the
reckless act with intent to promote or assist its commission. (His conviction
was reversed, and on rehearing stayed reversed, for the trial court's failure to
inquire into a conflict of interest; that is not modelled.)

> "Since Guadalupe's own testimony showed that he told Salustrio to shoot into the air to scare the men away, the jury could rationally find that the appellant was guilty as a party."

Results checked:

1. Guadalupe is a party by another's conduct (§ 7.02(a)(2)).
2. So he is criminally responsible as a party (§ 7.01(a)), though he did not fire.

## Formalization notes

- Governing date: the offense, 25 March 1978. § 7.02(a) is unchanged since.
- `acts := [.directed]`: he told his brother to shoot.
- `wantedOffense := true` is the judgment call. Guadalupe wanted the shot fired,
  not anyone killed. The court asks for intent to promote or assist "that
  reckless act"; the field is filled in that sense. The block says it does not
  model how "intent to promote or assist" applies to a reckless offense, so this
  reading is an input here, not something the block proves. Read as wanting the
  death, the field would be false and § 7.02(a)(2) would not reach him.
- `required := some .reckless`, element `.result`: these matter only to
  § 7.02(a)(1), not used (Salustrio was not an innocent or nonresponsible person).
- The court decided sufficiency ("could rationally find"); the claim is that
  these facts, if found, make him a party.
- Not legal advice.

## Analysis

All three claims hold. The checker marks them stale only because the block's
dated-section list includes § 15.01 (amended 1 September 1994) and the §§ 7.01
and 7.02(a) rules take no day. § 15.01 plays no part here, and §§ 7.01 and
7.02(a) read as they did on 25 March 1978.
