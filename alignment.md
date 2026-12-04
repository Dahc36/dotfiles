# The prompt shows the node and go versions that would run

## Facts

- The `bureau` theme of oh-my-zsh draws the prompt.
  - Its right side is `$(nvm_prompt_info) $(bureau_git_prompt)`.
  - `nvm_prompt_info` comes from oh-my-zsh's own library, not from a plugin.
  - It prints nothing here, because the shell has no `nvm` command.
  - With nvm it would print a bold `⬡` and the version without its leading `v`.
  - The hexagon stands for node, whose logo it is.
  - The theme's git status already uses green, yellow, red, cyan, magenta and blue marks.
- mise manages node on this machine, among other tools such as ruby, go and python.
- The `mise` plugin of oh-my-zsh activates mise and sets up its completion.
  - It shows no version anywhere.
  - `src/.zshrc` activates mise on a line of its own, after oh-my-zsh loads.
- `mise current node` prints the node version active in the current directory.
  - `mise current go` does the same for go.
  - Each call takes between 10 and 25ms.
  - Where no version is set, it prints nothing and warns on stderr.
  - Where the version set is not installed, it still prints that version.
    - mise warns of the missing version on entering the directory.
    - Running the tool there makes mise install that version first, then run it.
  - Where several versions are set, it prints them all on one line.
    - mise puts each version's `bin` on `PATH` in the order given, so `node` runs the first.
- `mise current` prints every active tool with its version, one tool per line.
- mise has no symbol a terminal can print.
  - Its logo is a drawing of its own, and the project uses no emoji for itself.
  - `mise ls` prints tool names in bright blue and versions in bright green.
- Rex draws its terminals in Hack Nerd Font Mono.
  - That font has a chef hat, `md-chef_hat` at U+F0B7C, which takes a colour like any letter.
  - It has a beer mug too, `md-beer` at U+F0098, and a bare question mark, `md-help` at U+F02D6.
  - A terminal with another font shows an empty box in its place.
  - iTerm uses the same font.
  - VS Code sets no font for its terminal, and its `settings.json` is not kept in this repo.
- The cook emoji keeps its own colours, and is three code points joined into one.
- zsh can colour prompt text with an exact colour such as `%F{#ed9fbc}`, and Rex shows it.
- No node or go version is set globally, so mise has one active only inside a project that sets it.
  - Outside such a project `go` runs Homebrew's go, and there is no `node` to run.
  - Homebrew's go sits under `$HOMEBREW_PREFIX`, which the shell sets, so its path tells it is Homebrew's.
  - mise's shim for go comes before it on `PATH`, and hands over to it.
  - `go version` reports that go in about the same time as a call to mise.
  - `node --version` takes several times longer.
- mise does not read `.nvmrc` here.
- A line of `src/.zshrc` after `source $ZSH/oh-my-zsh.sh` can replace the right side the theme set.
- `src/.zshrc` sources `~/.zsh/git.zsh`, where the shell functions of this repo live.
  - Each file under `src/` is linked into the home directory one by one, by `make link`.
- The repo has had no pull request so far.
  - The current branch, `rex`, is ahead of `main` and not pushed.
- Nothing in `tests/` covers `src/.zshrc` or `src/.zsh/git.zsh`.
  - The tests are bash scenarios, one suite per script of `scripts/` and `src/bin/`, run by `make test`.

## Decisions

- oh-my-zsh stays, with the `bureau` theme.

### Which tools the prompt shows

- node
- go

### How a version is labelled

- By the tool's name in bold, then the version: `node 22.13.0 go 1.25.3`.
  - The version is the bare number, without the `v` or `go` the tool prints before it.

### Where the versions go

- On the right of the second line, before the git status.
  - They take the place of nvm's version.
- node comes first, then go.

### Which version a tool shows

- The version mise has active, where mise sets one.
- Otherwise the version of the tool that would run.
  - Today that is Homebrew's go.
- Nothing, where the tool is not there to run.
- The version that runs, where a project sets several for one tool.
- The version mise sets, shown as any other, where mise has not installed it yet.

### How the prompt tells where a version comes from

- Every version carries an icon for its source:
  - mise
  - Homebrew
  - anywhere else
- The icon of mise is the chef hat of the terminal's font, `󰭼`.
  - It is drawn in `#ed9fbc`, the pink of mise's landing page.
- The icon of Homebrew is the beer mug of the terminal's font, `󰂘`.
  - It is drawn in `#ffd79a`.
- The icon of anywhere else is the bare question mark of the terminal's font, `󰋖`.
  - It is drawn in the colour of the text around it.
- The icon comes before the tool's name: `󰭼 node 22.13.0 󰂘 go 1.27.4`.

### When the versions are worked out

- On every prompt.

### Where the code lives

- In a file of its own, `src/.zsh/prompt.zsh`.
- `src/.zshrc` sources it, as it does `git.zsh`.

### Tests

- None.

### Terminals without the icon font

- Nothing is done for them.
  - VS Code's terminal may show empty boxes for the icons.

### How the work ships

- No PR.
- The commits go on the current branch.
