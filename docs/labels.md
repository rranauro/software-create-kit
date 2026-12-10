# A label is a claim about a record

Every label this kit writes is a cheap stand-in for something expensive to
read. `kit-hold` stands for a person's own decision to hold — set on the issue
and carried onto the PR, or set on the PR. `kit-blocked` stands for the "Blocked by"
section a person's decision at filing or design wrote. A stopped ticket's mark,
whatever the project declares it to be, stands for the `<!-- kit-stop -->`
comment the stopping pass posted (`build:stop-ticket`).

A label without its record is therefore not a partial success. It is the one
state that suppresses every later look: the PR reads as handled, no gate re-runs
it, and what was decided is unrecoverable.

## Write the record, then the mark — and only then

The mark is conditional on the record. A pass whose record did not land has not
done the thing the label claims, so it does not apply the label, and it reports
what failed rather than completing.

Failing that way costs a later firing that finds the work already done. Failing
the other way costs the decision itself. There is no ordering where both are
cheap, so the kit always pays the recoverable one.

## A mark that will not apply is reported, never skipped

A pass applies a label that already exists and never creates one that does
not: the prompts direct no `gh label` write, and a pass whose session permits
one still does not run it. So the first repo to adopt a newly defined label
gets a pass that decides correctly and records nothing — silently, unless the
failure is spoken.

That is deliberate — a pass may not invent repo-wide vocabulary, least of all
one nobody is answering. What the kit adds is that the failure is spoken. A pass that could not
apply a label says which label and why, in the same breath as the decision it
was recording, so the reader knows the decision stands without its mark. Never
treat a rejected `gh pr edit --add-label` or `gh issue edit --add-label` as a
no-op, and never create the label to get past it.

A label the project says it does not use is not this case: the project chose
its vocabulary, and `core:project-rules` *Labels* skips it. The invariant above
still holds — skipping the mark never skips the decision it stood for.

The fix is one command, and it belongs to whoever owns the repo:

```
gh label create kit-hold
gh label create kit-blocked
```
