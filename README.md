# PureDarwin Tracker

What is planned for which PureDarwin release, what blocks the next one, and where each piece of
work stands. It's plain Markdown in git, built with mdBook and the same theme as the
[PureDarwin documentation](https://puredarwin.org/), so it doesn't depend on any one host's issue
tracker or project board.

## Reading it

    nix run            # serves it on http://127.0.0.1:3001
    nix build          # static HTML in result/

Without Nix, `mdbook serve` or `mdbook build` from the repository root.

## Publishing

Every push to `main` builds the tracker with Nix and publishes it to GitHub Pages at
https://puredarwin.org/tracker/ (`.github/workflows/deploy.yml`). In the repository settings,
Pages takes its source from GitHub Actions.

If Actions are ever unavailable, `tools/publish.sh` does the same by hand: it builds here and
commits the HTML to the `gh-pages` branch. Push that branch and switch the Pages source to
"Deploy from a branch", `gh-pages`, root folder.

## Adding or updating an item

Each release has one page under `src/releases/`. An item is a level 3 heading followed by
four fields, then any notes:

    ### Short name of the item

    - **Area:** USB, graphics, desktop, browser, hardware, release, ...
    - **Status:** planned, in progress, blocker, done, or dropped
    - **Where:** branch, commits, issue numbers or files, so the work can be found
    - **Owner:** who is on it, or "nobody yet"

    What it is, why it's in this release, and what "done" means for it.

When an item moves to another release, move it to that page and say why in its notes. When it's
done, set the status and leave it on the page until the release ships, so the release page reads
as a record of what went in.

Machines on the test bench and what each one checks are in `src/hardware.md`.

## Licence

The text is MPL-2.0 OR BSD-2-Clause, like PureDarwin's own code. `theme/` is copied from the
PureDarwin documentation.
