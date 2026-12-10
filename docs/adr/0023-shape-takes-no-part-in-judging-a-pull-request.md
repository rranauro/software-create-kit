# Shape takes no part in judging a pull request

Partly superseded by [ADR 0025](0025-answering-review-comments-leaves-the-kit.md):
the kit no longer ships the review round named below. The decision stands.

Shape is judged before the PR, by the lead that takes a ticket to it, and no
shape review takes part in judging a PR. The PR review takes its advice from two
votes, `criteria-reviewer` and `stakes-reviewer`; the review round collects no
shape findings; no script labels a PR `kit-shape-lead`, and the architecture scan
harvests no leads from merged PRs. The kit no longer ships `build:reshape` or the
`reshape-inventory` agent, which only a PR held on a shape review reached.

`build:shape-review` and the `shape-reviewer` agent stay, judging a diff between
two refs or a PR's when asked. A separate change gives them their caller before
the PR opens.

This supersedes ADR 0014, as its status line says.

## Considered Options

**Keep the shape vote in the PR review as non-voting context: launch
`shape-reviewer` beside the two votes and print its review on the page and in
the posted comment, moving nothing.** Rejected: the shape vote already voted
trust automation whatever it found, so it was context in all but name, and
nothing on the PR side acted on it — no pass holds a PR on shape, and a
finding posted after the code is written arrives when moving it costs the most.
It paid for a third agent on every PR the kit opens to print a section nobody
was asked to read. Judged before the PR, a shape finding reaches the lead while
the code is still its own to change.

## Consequences

Every PR the kit opens pays for two agents, not three. A shape finding never
reaches a PR's review round, so a PR merges with no shape record unless a
person runs a shape review and posts it; nothing on the PR side reads one that
is posted.

The in-flight reshape (ADR 0007) is no longer reachable: nothing ships the
skill that took it.
