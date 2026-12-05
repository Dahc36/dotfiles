# The prompt shows the node and go versions that would run

## Facts

- The `bureau` theme of oh-my-zsh draws the prompt.
  - Its git status already uses green, yellow, red, cyan, magenta and blue marks.
- The right of the prompt shows node and go, each by its name in bold and the version mise has active: `node 22.13.0 go 1.25.3`.
  - `_prompt_tool_versions` of `src/.zsh/prompt.zsh` works them out.
  - A tool mise has no version for is left out.
- mise manages node on this machine, among other tools such as ruby, go and python.
  - A call to it takes between 10 and 25ms.
  - It does not read `.nvmrc` here.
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
- The repo has had no pull request so far.
  - The current branch is `main`.
- Nothing in `tests/` covers `src/.zshrc` or the files of `src/.zsh/`.
  - The tests are bash scenarios, one suite per script of `scripts/` and `src/bin/`, run by `make test`.

## Decisions

- oh-my-zsh stays, with the `bureau` theme.

### Which version a tool shows

- The version of the tool that would run, where mise sets none.
  - Today that is Homebrew's go.
  - It is the bare number, without the `v` or `go` the tool prints before it.
- Nothing, where the tool is not there to run.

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

### Tests

- None.

### Terminals without the icon font

- Nothing is done for them.
  - VS Code's terminal may show empty boxes for the icons.

### How the work ships

- No PR.
- The commits go on the current branch.
