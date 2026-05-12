# Git Toolkit

Over the years I’ve written a handful of Git helpers that smooth out daily workflows—from force-syncing branches across remotes to interactively undoing mistakes without memorizing every `git reset` permutation. This toolkit gathers those scripts alongside a sample `.gitconfig` so you can wire them into your own setup quickly.

> Want the broader environment context? Check out my companion repo, [**env-configs**](https://github.com/IvanBassov/env-configs), which packages these Git tools alongside Bash, Vim, Emacs, and VS Code settings.

## What’s Inside

- **Shell scripts (`scripts/git/`)**  
  Small, focused helpers like `git_fpull.sh`, `git_rdiff.sh`, `git_undo.sh`, and more. Each script is thoroughly documented and designed to be consumed via Git aliases.

- **Sample `.gitconfig`**  
  A ready-to-copy section that shows how I bind each script behind an alias (e.g., `git fpull`, `git rdiff`, `git undo`). Drop the snippets into your personal Git configuration and adjust paths if needed—no non-Git settings included.

- **`hgit` pointer**  
  I version dotfiles with a bare repository (`hgit`). This toolkit links to the same instructions; grab the step-by-step guide in [**env-configs**](https://github.com/IvanBassov/env-configs) if you want to adopt that workflow.

- **Additional aliases & VS Code integration**  
  The sample config bundles everyday helpers (`git lol`, `git swim`, etc.) plus VS Code difftool/mergetool defaults so CLI comparisons and editor workflows stay in sync. These non-script settings appear here and in [**env-configs**](https://github.com/IvanBassov/env-configs) so both repos stay aligned.

## Script Highlights

- **Force sync helpers**  
  - `git_fp**` scripts (`git_fpull`, `git_fpullall`, `git_fpush`) reconcile branches aggressively when you know your local copy should trump the remote (or vice versa).  
  - `git_pullall` keeps traditional pulls and submodule updates in lockstep.

- **Diff tooling**  
  - `git_rdf.sh` compares file lists between two ranges, surfacing renamed or added files.  
  - `git_rdiff.sh` compares line-level changes between ranges, complementing `git range-diff`.  
  - `git_ls.sh` lists every tracked file for a ref—handy when auditing releases.

- **Commit hygiene**  
  - `git_save.sh` commits all tracked changes with a default “just in case” message unless you override it.  
  - `git_squash.sh` collapses a feature branch down to one commit based on the merge-base of a target branch.

- **Recovery tools**  
  - `git_undo.sh` walks you through restoring or unstaging specific files; when run without arguments it offers to clean, restore, or even soft-reset the last commit interactively.

Every script uses `set -euo pipefail` and quotes user input carefully, so they behave predictably even in edge cases.

## Getting Started

1. **Clone the toolkit**
   ```bash
   git clone git@github.com:<you>/git-toolkit.git
   cd git-toolkit
   ```
2. **Add the scripts to your path**  
   I keep them in `~/scripts/git/`. Symlink or copy them there, or update the aliases to point wherever you prefer.
3. **Borrow the `.gitconfig` snippet**  
   Open `.gitconfig` and merge the `[alias]`, `[pull]`, and `[color]` sections into your own Git configuration. Adjust paths if your script directory differs.
4. **Test the aliases**  
   Run a dry run: e.g., `git rdiff HEAD~3..HEAD HEAD~3..main` or `git fpull` on a throwaway branch to confirm the wiring.

## Related Projects

- [**env-configs**](https://github.com/IvanBassov/env-configs) — my broader environment repository housing Bash, Vim, Emacs, and VS Code configurations along with the `hgit` bare-repo workflow. Grab it if you want everything wired up like my day-to-day setup.

Feel free to fork, adapt, or file issues if you see room for improvement. I’m always up for new tricks that keep Git fast, safe, and a little more forgiving.
