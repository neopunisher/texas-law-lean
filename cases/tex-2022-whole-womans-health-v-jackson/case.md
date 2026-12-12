# Whole Woman's Health v. Jackson

- Court: Supreme Court of Texas, on a certified question from the Fifth Circuit
- Citation: 642 S.W.3d 569 (No. 22-0033)
- Decided: 11 March 2022
- CourtListener clusters: 10018459, 6450544 (opinion by Justice Boyd)
- Block: `TxLaw.Rules.HS.Abortion` (Health and Safety Code ch. 171, subchapter H)

The case is contested because its answer left the 2021 heartbeat law (S.B. 8)
enforceable by private civil suit only, with no state officer to enjoin.

## Facts

Abortion providers and funders sued in federal court to stop enforcement of S.B.
8, which bars a physician from performing an abortion after detecting a fetal
heartbeat, or without testing for one. Among the defendants were the executive
directors of the Texas Medical Board, Board of Nursing and Board of Pharmacy and
the executive commissioner of the Health and Human Services Commission. The
Fifth Circuit asked whether Texas law authorizes the Attorney General or those
agencies, "directly or indirectly, to take disciplinary or adverse action of any
sort against individuals or entities that violate the Texas Heartbeat Act".

## What the court held (results checked)

"Texas law does not authorize the state-agency executives to enforce the Act's
requirements, either directly or indirectly."

1. A violation of subchapter H is what the question supposes.
2. The named agencies may not discipline licensees for it (section 171.207(a)).
3. A private person may sue under section 171.208; a state official may not.
4. The savings clause, section 171.207(b)(3), still allows enforcement of "other
   laws" that regulate or prohibit abortion, "whether directly or indirectly
   through disciplinary actions".
5. The Act "even prohibits criminal prosecutions" for homicide or assault in
   response to a violation.

## Formalization notes

- Governing date: the decision. The question is about the law as it then stood;
  no particular abortion was before the court, so the act is the supposed one.
- `Basis` says what a proceeding alleges was violated. The court's construction
  that a licensing statute is not itself a law that "regulate[s] or prohibit[s]
  abortion" is built into `barredBy207On`: discipline whose only basis is
  subchapter H counts as enforcing subchapter H.
- Section 171.005, which also names the private action as the exclusive one, is
  not a separate rule in the block.
- Not modelled: the federal suit (*Ex parte Young*, standing), the
  constitutionality of the Act, the agencies' general disciplinary powers.
- In March 2022 *Roe* still barred arts. 4512.1-4512.6 and chapter 170A was not
  yet in force, so "other laws" meant less then than after June 2022.

## Analysis

All claims hold. Sections 171.207(a) and 171.208(a) and (h) state most of the
result on their face. The one step that is construction, not words, is that the
savings clause does not reach the licensing statutes; the block takes that step
from this opinion, so the discipline claim is not an independent test of it.
That claim is also the rejection of the plaintiffs' position that the agencies
may enforce the Act indirectly, and is stated once.
