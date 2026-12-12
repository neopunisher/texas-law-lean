# Chamberlain, Hrdlicka v. ESL Ventures

- Court: Supreme Court of Texas
- Docket: 24-0825
- Date: 4 December 2026
- Author: Lehrmann, J.
- Opinion text: `data/raw/scotx/2026-12-04/txt/240825.txt`

## Facts (from the opinion)

Chamberlain, a law firm, hired a consulting firm, Expense Reduction Analysts,
to recommend cost savings; the contract was later assigned to ESL Ventures.
Chamberlain could terminate early for a fee that depended on timing: after
the Baseline Report but before the Recommendation Report, 10% of annual
expenditure or $40,000 per project, whichever is less (the Low Fee); after a
Successful Recommendation, 50% of projected savings (the High Fee). Chamberlain
terminated; which side of the Recommendation Report it did so on was disputed.
ESL pleaded the High Fee. After the evidence closed ESL moved orally for a
directed verdict on liability, arguing only the Baseline Report and the unpaid
$40,000; the court granted it. Asked whether the ruling was on the $40,000
bullet, ESL's counsel answered that on liability Chamberlain had failed to
comply and only damages remained; the court said "Right" and "Yes", and said
"Okay" when Chamberlain then stated its objection to a finding on that bullet.
The charge told the jury Chamberlain had failed to comply and asked only
damages. Chamberlain's requested High Fee liability question was refused on
ESL's objection, and Chamberlain objected to the omission. The jury awarded
$700,000. The trial court denied JNOV; the court of appeals affirmed
(736 S.W.3d 31), holding the order ambiguous and reading it, by the charge and
closing arguments, as covering liability generally, with the timing (and so the
fee) left to the jury through the damages question.

## What was decided

1. The fee promises are mutually exclusive: to recover the High Fee, ESL had to
   prove breach after the Recommendation Report.
2. The directed verdict reached only the Low Fee. An ambiguous order is read in
   light of the motion when the record holds it.
3. ESL waived recovery under the High Fee provision: no finding was obtained,
   and none can be deemed over Chamberlain's objection.
4. Reversed and remanded to the trial court to reconsider the JNOV motion and
   render judgment consistent with the directed verdict.

## Formalization notes

- Blocks: `CourtRules.JuryCharge` (TRCP 268, 279), `Precedent.DirectedVerdict`
  (*Sbrusch*, *Lone Star*), `Precedent.OmittedElements` (*Ramos*, *Payne*).
- The order is taken as ambiguous (the court of appeals' premise). The opinion
  also says it "unambiguously" reached only the Low Fee; either way the block
  gives the same result.
- What the motion presented (`motionStates`) is entered from reading it. With
  the motion in the record `reaches` returns that input, so the claims about the
  order's scope apply the Court's reading; they do not derive it.
- The mutual exclusivity of the two fees is contract construction, used to
  treat High Fee breach as something needing its own finding. It is an input.
- `groundSubmittedOrRequested := true` because Chamberlain requested the High
  Fee question. On Rule 279's words ("no element of which is submitted or
  requested") the High Fee is then not "waived" by the rule's first sentence:
  the block says `notFound`. The result is the same, no judgment can rest on it,
  and the claim is stated that way. The opinion's short paraphrase of the waiver
  sentence leaves out the "submitted or requested" clause.
- Rule 279 speaks of "factually sufficient evidence"; *Ramos* and this opinion
  say "some evidence". One input stands for both.
- The remedy (remand for the amount, with fee segregation, a $20,000 credit and
  Rule 167 offsets open) is discretion, not computed. So is Chamberlain's
  request to render $40,000. The opinion's "contractual maximum" of $40,000
  appears in its account of what Chamberlain asked for; the Low Fee cap is per
  project and footnote 1 leaves the number of projects (one or two) open, so
  the claim uses two.
- *Sbrusch* does not itself hold that a directed verdict cannot rest on an
  unpresented ground. It holds that a judgment n.o.v. granted without stated
  reasons is affirmed if any ground in the motion sustains it; the opinion
  cites it with "see" for the converse.
- *Lone Star*'s record held no written motion, so its "light of the motion"
  sentence is stated there as the general rule it did not apply. The opinion
  says as much.
- Not modelled: broad-form submission (Rule 277), which the Court says it does
  not disturb; the condition-precedent argument it did not reach.
- Governing date: the opinion gives no trial date; 1 January 2024 stands for
  "before the court of appeals decided". Nothing turns on it.

Not legal advice.
