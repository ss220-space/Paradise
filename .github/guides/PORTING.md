# Porting from tgstation

SS1984 is a standalone codebase. We take whole systems from tgstation and then change them as we need, core systems included. Nothing here limits those changes. This guide keeps one thing possible: bringing later tgstation changes into a system we adopted, after we have changed it.

A Russian translation is in [PORTING.ru.md](PORTING.ru.md); the English text wins where they differ. A PR that changes this guide updates the translation too.

## The registry

Every system we adopted from tgstation, directly or through another codebase such as ParadiseSS13, has a row in [PORTING_REGISTRY.md](PORTING_REGISTRY.md): the donor codebase, our PRs, the donor's PRs, the base commit, the paths (ours -> donor), and what we changed. The base commit is the donor commit our copy was taken from; a later port merges the donor's changes since that commit into our version. A system rewritten here past the point where a merge helps says "port by hand" instead of a commit.

- A PR that adopts a system adds a row.
- A PR that brings later donor changes into an adopted system moves its base commit to the donor commit it merged up to.
- A PR that changes an adopted system in a way a later merge must know about (a rewrite, a removed part, a moved file) adds a few words to "Our changes". A rewrite that leaves nothing to merge sets the base to "port by hand".

## Porting a change into an adopted system

First list what the donor changed under the row's paths since the base: `git -C <donor clone> diff --name-status <base commit> <new donor commit> -- <donor paths>`. For each modified file, merge three versions with `git merge-file`, using a local clone of the donor:

```sh
git -C <donor clone> show <base commit>:<donor path> > base.dm
git -C <donor clone> show <new donor commit>:<donor path> > theirs.dm
git merge-file <our path> base.dm theirs.dm
```

Our file keeps our changes and gains the donor's; conflict markers appear where both sides changed the same lines. Resolve them, build, run the tests, then, once every file in that list is handled, move the row's base commit to `<new donor commit>`.

- The donor renamed a file: use its new path for `theirs.dm` and update the row.
- The donor added a file: copy it in, include it in `paradise.dme` (DM) or import it where the donor does (TGUI), and add its path to the row.
- The donor deleted a file: delete ours and its `paradise.dme` include, unless our code still uses it; then say so in "Our changes".
- A system with no row: find the donor commit closest to our copy first (`git log` on the donor path, then the smallest `diff -w` between our file and each version), and add the row in the same PR.

## Port PRs

In «Почему именно так», the PR body names the donor PRs and the donor commit the code was taken at.

## Assets

Ported icons and sounds keep their licence. Files under a folder with its own licence in the donor (such as `icons/goonstation`) go into the same-named folder here; a new such folder also gets its licence line in the README's LICENSE section.
