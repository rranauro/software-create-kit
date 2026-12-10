# Releasing

A release is a git tag on a commit of `main`, with a GitHub release whose notes
say what changed since the one before. A user who pins the marketplace to the
tag stays on it until they move; ADR 0030 has why it is a tag and not a
`version`. Nothing in the repository changes to cut one: no manifest is edited,
and lint still fails a `version`.

## Cut a release

1. **Pick the commit.** Cut from a commit already on `main`, normally its head,
   with CI green on it:

   ```sh
   git fetch origin
   sha="$(git rev-parse origin/main)"
   gh run list --commit "$sha" --workflow lint.yml
   ```

2. **Name it by date.** A tag is `YYYY.MM.DD`, the day it is cut, so a user can
   read how old their pin is from its name. A second release on one day takes
   `.2`, then `.3`. The name carries no compatibility promise; the notes do the
   telling.

   ```sh
   tag="$(date +%Y.%m.%d)"
   prev="$(gh release list --exclude-drafts --exclude-pre-releases --limit 1 --json tagName --jq '.[0].tagName')"
   ```

3. **Create the tag and the release together**, with notes generated from the
   pull requests merged since the previous release:

   ```sh
   gh release create "$tag" --target "$sha" --title "$tag" \
     --generate-notes --notes-start-tag "$prev"
   ```

   For the first release, leave out `--notes-start-tag`.

4. **Lead the notes with what a user would notice.** Edit the release
   (`gh release edit "$tag" --notes-file …`, or on GitHub) and put a short
   summary above the generated list: a skill rewritten or removed, a new
   plugin or dependency, a section a project must now add to its `CLAUDE.md`,
   anything that changes what a pinned user gets by moving. The list of pull
   requests stays below it as the record.

A tag, once a user may have pinned it, is never moved or deleted: a pinned
install would silently change, or stop resolving. A bad release is followed by
a new one, whose notes say what it fixes.
