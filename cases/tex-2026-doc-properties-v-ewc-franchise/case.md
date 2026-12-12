# DOC Properties, LLC v. EWC Franchise, LLC

Supreme Court of Texas, No. 25-1068, per curiam, December 4, 2026.
Opinion: `data/raw/scotx/2026-12-04/txt/251068pc.txt`.

## Facts

EWC, holding a domesticated Florida judgment against George Lohmann, sued him
and his company DOC Properties, LLC (and later two more of his companies) for
fraudulent transfer. Lohmann, DOC's registered agent and not a lawyer, attended
the temporary injunction hearing. The trial court recorded that he appeared for
himself and the companies; EWC did not object; he argued the merits and objected
to evidence. No answer was filed, and a month later EWC obtained a default
judgment without a hearing. The court of appeals set it aside as to Lohmann and
the two later defendants but affirmed it against DOC.

## What was decided

Lohmann's participation was a general appearance, and his appearance on DOC's
behalf, "even if technically defective", entitled DOC to notice and precluded a
no-answer
default. Reversed as to DOC.

## Formalization notes

* `TxLaw/Precedent/DefaultJudgment.lean` (*Fairley*, *LBL Oil*, *Schoendienst*,
  *Mabon*, *Kinder Morgan*, *Unger*, *DOC*).
* Inputs: what Lohmann did (invoked the court's judgment, recognized the
  action), that the court acknowledged him as appearing for DOC, that EWC did
  not object, that no notice was given. All are recited in the opinion. That the
  lack of notice was not the defendants' own fault is assumed: the opinion states
  the condition and does not discuss it.
* Whether an unobjected-to, acknowledged appearance in person counts is the
  holding itself, entered as a rule in `appears`; what is computed is the general
  appearance and what follows for notice.
* The holding is limited to "these circumstances". The module therefore says
  nothing (`none`) about a non-lawyer in person without acknowledgment or over
  objection.
* The date of the default is a placeholder; nothing turns on it.
* Substituted service, on which the court of appeals reversed for the two later
  defendants, was not before the Court and is not modelled.

## Doubts about the opinion

* In applying the rule it quotes the trial court's remark that Lohmann's
  "physical presence" settled service. *Fairley*, at the page the opinion cites,
  also says a silent observer has not appeared. The result does not depend on
  presence: the opinion also says Lohmann "presented argument", and the module
  uses his contest of the merits and objection to evidence.
* *Kinder Morgan* concerned a lawyer's authority to file an appeal; its
  statement about non-lawyers' filings is made in passing, quoting a court of
  appeals.
* *Unger*, quoted for the rule, itself says it differs from the court of
  appeals' decision in this case because Lohmann filed no answer. The cases the
  opinion cites concern written filings; it cites none applying the rule to an
  appearance in person.
