# The Joe Horn shooting (grand jury no-bill)

Harris County grand jury, no bill announced 30 June 2008. **There was no
indictment, trial or court opinion.** A grand jury's refusal to indict is not a
holding, states no reasons, and binds no one.

It is contested because a man left his house, against a 911 dispatcher's
requests, and shot two men he saw leaving a neighbor's house with a bag.

## Facts

Sources: CBS News, "Man Kills Suspects While On Phone With 911" (with a
transcript of the call); CBS News, NBC News (AP) and ABC News reports of
30 June 2008; and, secondary, Wikipedia, "Joe Horn shooting controversy" (for
the day of the shooting and the police accounts below). None is a court record.

On 14 November 2007 in Pasadena, in daylight, Joe Horn, 61 (62 in some
reports), saw two men breaking into the house next door and called 911. He said
he did not know those neighbors well. The dispatcher repeatedly told him to
stay inside. He saw one man come out of the window, said "They just stole
something" and "They got a bag of loot", went out with a 12-gauge shotgun and
shot both men, who died: Hernando Riascos Torres, 38, and Diego Ortiz, 30.
News reports say both were shot in the back. Wikipedia reports that the medical
examiner could not say so from the shotgun wounds, and that a police spokesman
said one man ran toward Horn before angling away. Afterwards he told the dispatcher "They
came in the front yard with me", and his lawyer said he shot out of fear when
they came into his yard and threatened him. AP and CBS reported that it was not
clear whether the neighbor had asked him to watch the house.

The district attorney said the grand jury concluded that the use of deadly
force "did not rise to a criminal offense", and that it had to consider both
self-defense and defense of property.

## What the court held (results checked)

No court held anything. What is checked:

1. Whether, on the reported facts, the property sections leave a route to
   justification.
2. What that route depends on.

## Formalization notes

- Governing date 14 November 2007: §§ 9.31–9.32 as amended that September;
  §§ 9.41–9.43 unchanged since 1994. S.B. 378, in its enrolled text, amends
  §§ 9.01, 9.31 and 9.32 of the Penal Code and § 83.001 of the Civil Practice
  and Remedies Code, and nothing in the property sections.
- `ownProperty := false`, `theftOrMischief := true` (§ 9.43(1), so no request
  by the neighbor is needed), `fleeingAfter := burglary`,
  `nighttime := false`.
- **Assumed, not reported as found:** `believedNoOtherMeans := true`,
  `foundReasonable := true`, `believedDeadlyNecessary := true`. Police had been
  called and were coming, and Wikipedia reports that a plainclothes detective
  had arrived before the shots; a factfinder could well find the § 9.42(3) belief
  missing or unreasonable. Claim 1 says only that a route exists if those
  beliefs are found. `believedOtherForceRisky` (§ 9.42(3)(B), the other way to
  meet (3)) is left false; Horn told the dispatcher the men had a crowbar, which
  bears on it.
- Not modelled: § 9.05 (not in play, no third person was hurt); civil liability.

## Analysis

Both claims pass. The property route runs through § 9.42(2)(B), preventing one
"fleeing immediately after committing burglary" from escaping with the
property, and it is open in daylight only if "during the nighttime" at the end
of that list limits theft alone. The block reads it that way, because (2)(A)
repeats the phrase after each crime it limits, and records the other reading as
the open question `nighttimeInFleeingClause`; under it the property route
closes. The route also depends on a belief that the property could not be
recovered otherwise, which is the contested fact here.

For the other ground, a fear for his life in his own yard, the block shows that
under the 2007 text a finding that a reasonable person would have stayed inside
does not by itself defeat the defense, while under the 1995 text it could
(hypothetical in `Case.lean`). Provocation by going out armed would defeat
§ 9.32's presumption and no-retreat rule and could defeat the defense under
§ 9.31(b)(4); it is a jury question no one answered.

This is a reading of a statute against a reported case, not legal advice.
