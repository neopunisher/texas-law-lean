# Via Net v. TIG Insurance Co.

- Court: Supreme Court of Texas (per curiam)
- Docket: 05-0785
- Decided: 22 December 2006
- CourtListener cluster: 3008459
- Block: `TxLaw.Rules.CP.CivilLimitations` (Civ. Prac. & Rem. Code § 16.004(a)(3))

## Facts (from the opinion)

Via Net agreed in early 1996 to add its customer Safety Lights as an additional
insured. Its broker issued a certificate in February 1997, but no endorsement
was ever issued. A Via Net employee was injured in June 1997. Safety Lights
received the insurer's denial on 9 December 1997 and filed this breach of
contract suit on 7 December 2001. The parties agreed the four-year statute
applies. The court of appeals held the discovery rule could defer accrual to
9 December 1997.

## What the court held

The discovery rule does not apply; the claim accrued at breach and is barred.
Reversed and take-nothing judgment rendered.

> "That suit was filed less than four years after coverage was denied,
> but more than four years after the promise to provide coverage was breached."

> "Because the discovery rule does not apply to this type of claim, we reverse."

Results checked: the suit came more than four years after breach and less than
four years after the denial; the court of appeals' result is rejected.

## Formalization notes

- Action `debt` (§ 16.004(a)(3), the subdivision the opinion cites).
- Breach date: the opinion gives no day. 28 February 1997 (the certificate) is
  used. Any breach before 7 December 1997, including the June 1997 injury, gives
  the same result.
- The discovery rule is not modelled. The block takes the accrual day as an
  input; accrual at breach is the court's ruling. From the denial date the same
  block gives a timely suit (third claim), which is why the discovery rule was
  outcome-determinative.
- Not legal advice.

## Analysis

All claims hold. The checker marks them stale because § 16.003, one of the
block's primary sections, was amended in 1997 and 2005; those amendments do not
touch the four-year period for debt in § 16.004(a)(3).
