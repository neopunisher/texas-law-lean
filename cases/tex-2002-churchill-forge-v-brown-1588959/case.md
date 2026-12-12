# Churchill Forge, Inc. v. Brown

- Court: Supreme Court of Texas
- Docket: 00-0270
- Decided: 15 November 2001; rehearing overruled 10 January 2002 (61 S.W.3d 368)
- CourtListener cluster: 1588959
- Block: `TxLaw.Rules.PR.RepairAndDeductRemedies`

## Facts (from the opinion)

JoAnn Brown co-signed an apartment lease with her adult son Jeff. Jeff
allegedly caused a fire that extensively damaged the complex. Churchill Forge,
a commercial landlord, sued JoAnn under a lease clause requiring the tenant to
reimburse it for damage caused by the tenant's or a guest's negligence. The
Court expressly did not decide whether Jeff was negligent or caused the fire.

## What the court decided

The trial court granted JoAnn summary judgment and the court of appeals
affirmed. The Supreme Court reversed and remanded: Property Code § 92.052(b)
gives the landlord no duty to repair a condition the tenant caused, the tenant
has no Subchapter B remedy for it, so § 92.006(c) and (e) do not stop the
parties from contracting about who pays.

> "Subchapter B therefore provides no remedy for JoAnn if Jeff damaged Churchill Forge's property."

Results checked:

1. No landlord liability under § 92.056(b) for a condition the tenant caused.
2. No Subchapter B remedy for it.
3. Rejected: that the landlord bears that repair and shifting it waives a
   tenant remedy.

## Formalization notes

- The holding is conditional ("if Jeff damaged"). `causedByTenantSide := true`
  is Churchill Forge's allegation, the premise of the holding, not its
  conclusion; liability is computed from it by § 92.056(a) with § 92.052(b).
- The opinion says nothing about notices, rent or repair efforts. Every other
  element of § 92.056(b) is filled in the tenant's favour (tracked notice, a
  condition materially affecting health or safety, two months elapsed, no
  diligent effort, no delinquency), so only the cause decides. An `example` in
  Case.lean shows the same record is liable when the tenant did not cause it.
- `insuredCasualty := false`: the opinion does not say whether the loss was
  insured; § 92.054(a) could only postpone liability.
- Governing date: the opinion gives no lease or fire date. 1 January 1999
  stands in. The block has no dated rules.
- Not modelled: § 92.006(c), (e), (f) (when a waiver or cost-shifting clause
  is valid), which is what the court of appeals' judgment rested on, and the
  fair notice doctrine. The dissent (four justices) read § 92.006(e) as
  applying whether or not the landlord had a duty; no block computes that.
- Not legal advice.
