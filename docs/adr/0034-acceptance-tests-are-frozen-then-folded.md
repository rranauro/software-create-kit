# Acceptance tests are frozen, then folded

`build:start-ticket` keeps a ticket's acceptance tests blind and frozen, one
file per criterion, through the build and the verifier's rounds. Before the PR
opens, the implementer, relaunched, folds them into test files organized by
behavior, in one commit. The verifier, relaunched, compares that commit with the
frozen tests. A fold that is refused or fails the check is undone once, and the
PR opens with the per-criterion files and says so.

## Considered Options

**Write the acceptance tests straight into the behavior files.** Rejected: the
build edits those files too, so a freeze on them cannot be checked by a diff,
and the freeze is what stops an agent bending a test to fit its code.

**Fold after the merge, or as periodic hygiene.** Rejected: the files pile up
until someone runs it, which is the problem itself, and by then nobody holds the
ticket's context.

**Let the agent that folds check its own fold.** Rejected: a moved test can lose
its meaning and still pass, and the agent that changed it is the one least
likely to see that.

**Retry a fold that fails.** Rejected: it is another unattended pass over the
tests that judge the change, to save a cost that is only file layout.

## Consequences

Each ticket takes two more agent launches. Some PRs still ship per-criterion
files, and say so. A re-run of a ticket undoes a standing fold before it builds,
and stops for a person where the folded tests were edited since.
