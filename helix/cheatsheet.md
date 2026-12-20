# Helix keybinding reference

Press `F3` in Helix normal mode to open this page; search it with `/`.

## Discover keys without memorizing

- **Everything list (`F1`):** fuzzy-search every command, with its key
  bindings and description (same as `Space ?`).
- **Which-key:** press a prefix and pause — `Space`, `g`, `C-w`, `z`, `Z`, `m`,
  `[`, `]` — Helix instantly pops up the available follow-up keys with
  descriptions.
- **This page:** `F3`; **file search:** `F2`; **tutor:** `hx --tutor` or `:tutor`.
- **Yazi:** `?`, `~` or `F1` opens its full keymap; prefixes (`g`, `t`, `m`,
  `,`) show which-key popups too.

## Our custom keys

| Key | Action |
| --- | --- |
| `F1` or `Space ?` | Command palette: every command with bindings and docs |
| `F2` or `Space f` / `Space F` | Fuzzy file picker (workspace / current folder) with preview |
| `F3` | This full keybinding reference |
| `C-e` or `Space E` | File explorer for the current buffer's folder |
| `Space e` | File explorer for the workspace root |
| `C-y` | Open Yazi file tree picker; chosen files open here as tabs |
| `C-t` or `Space t` | Tab / buffer picker |
| `A-t` or `Space n` | New scratch tab |
| `A-w` or `Space x` | Close current tab / buffer |
| `C-s` | Save |
| `Esc` | Normal mode / collapse selection |
| `C-z` | Suspend Helix (return with `fg`) |

## Space menu (press `Space` to see these)

| Key | Action |
| --- | --- |
| `Space f` / `Space F` | File picker: workspace / current folder |
| `Space e` / `Space E` | File explorer: workspace / current buffer's folder |
| `Space b` | Buffer picker (open tabs) |
| `Space j` | Jump list picker |
| `Space s` / `Space S` | Symbols: current buffer / workspace |
| `Space d` / `Space D` | Diagnostics: current buffer / workspace |
| `Space g` | Changed git files picker |
| `Space a` | Code actions |
| `Space k` | Hover / documentation |
| `Space r` | Rename symbol |
| `Space h` | Select references to symbol |
| `Space /` | Global search in workspace |
| `Space '` | Reopen the last picker |
| `Space c` / `Space C` / `Space A-c` | Toggle comments / block comments / line comments |
| `Space y` / `Space Y` | Yank selection / main selection to clipboard |
| `Space p` / `Space P` | Paste clipboard after / before |
| `Space R` | Replace selections with clipboard |
| `Space w` | Window menu (see below) |
| `Space ?` | Command palette |
| `Space t` / `Space n` / `Space x` | Tab picker / new scratch tab / close tab |

### Pickers (file, buffer, symbol, diagnostics, search…)

`Enter` open · `Ctrl-t` toggle preview · `Ctrl-v` open in vertical split ·
`Ctrl-s` open in horizontal split · `Esc` cancel · type to filter fuzzily ·
`Up`/`Down` or `Ctrl-p`/`Ctrl-n` or `Tab`/`Shift-Tab` move.

## Windows and splits

| Key | Action |
| --- | --- |
| `C-w v` / `C-w s` | Vertical / horizontal split |
| `C-w f` / `C-w F` | Open file picker result in horizontal / vertical split |
| `C-w h/j/k/l` or `C-w arrows` | Move to left / down / up / right split |
| `C-w H/J/K/L` | Swap current split with left / down / up / right |
| `C-w w` | Rotate focus through splits |
| `C-w t` | Transpose splits |
| `C-w q` | Close current split |
| `C-w o` | Keep only current split |
| `C-w n s` / `C-w n v` | New scratch split: horizontal / vertical |

## Goto menu (`g`)

| Key | Action |
| --- | --- |
| `g g` / `g e` | File start / end |
| `g h` / `g l` | Line start / end |
| `g s` | First non-whitespace character |
| `g f` | Goto file (open file) |
| `g \|` | Goto column |
| `g d` / `g D` / `g y` / `g r` / `g i` | Definition / declaration / type definition / references / implementation |
| `g t` / `g c` / `g b` | Window top / center / bottom |
| `g a` / `g m` | Last accessed / last modified file |
| `g n` / `g p` | Next / previous buffer (tab) |
| `g k` / `g j` | Move line up / down |
| `g .` | Last modification |
| `G` | Goto line number |

## Searching and selection

| Key | Action |
| --- | --- |
| `/` / `?` | Search forward / backward |
| `n` / `N` | Next / previous match |
| `*` / `A-*` | Search selection |
| `v` | Visual (select) mode |
| `%` | Select all |
| `;` | Collapse selection |
| `s` | Select regex matches |
| `S` | Split selection on regex |
| `C` | Copy selection to next line (multi-cursor) |
| `A-C` | Copy selection to previous line |
| `,` / `A-,` | Keep primary / remove primary selection |
| `K` / `A-K` | Keep / remove selections |
| `A-;` | Flip selections |
| `A-s` | Split selection on newlines |
| `A-minus` / `A-_` | Merge selections / merge consecutive selections |
| `A-o` / `A-i` | Expand / shrink selection (syntax tree) |
| `A-p` / `A-n` | Select previous / next sibling |
| `A-e` / `A-b` | Move to parent node end / start |
| `A-a` | Select all siblings |

## Editing

| Key | Action |
| --- | --- |
| `i` / `a` / `I` / `A` | Insert / append / insert at line start / append at line end |
| `o` / `O` | Open new line below / above |
| `Esc` | Normal mode |
| `d` / `c` / `y` / `p` / `P` | Delete / change / yank / paste after / paste before |
| `x` / `X` | Extend selection to line / shrink to line bounds |
| `> ` / `<` | Indent / unindent |
| `J` / `A-J` | Join lines / join with spaces |
| `=` | Format selection (LSP formatter) |
| `u` / `U` | Undo / redo |
| `C-a` / `C-x` | Increment / decrement number |
| `C-c` | Toggle line comments |
| `r` / `R` | Replace char / replace with yanked text |
| `~` / backtick / `A-backtick` | Switch case / lowercase / uppercase |
| `"` | Select register (then `y`/`p`) |
| `Q` / `q` | Record macro / replay macro |
| `\|` / `A-\|` / `$` | Shell pipe / pipe to / keep pipe |
| `!` / `A-!` | Insert / append shell output |
| `z` / `Z` | View menu / sticky view menu (`z z` center, `z t`/`z b` top/bottom, `z m` middle, `z j`/`z k` scroll, `z C-d`/`z C-u` half page, `/` search) |
| `m` | Match menu: `m m` match bracket, `m s` surround add, `m r` surround replace, `m d` surround delete, `m a`/`m i` textobject around/inner |
| `[` / `]` | Previous / next: `d` diagnostic, `g` change, `f` function, `t` class, `a` parameter, `c` comment, `e` entry, `T` test, `p` paragraph |
| `Home` / `End` | Line start / end |
| `w` `b` `e` (`W` `B` `E`) | Word / WORD motions |
| `t` / `f` / `T` / `F` | Find / till next / previous char |
| `C-b` / `C-f` / `C-u` / `C-d` | Page up / page down / half page up / half page down |

## Commands (`:`)

`:w` write · `:wq` write and quit · `:q` close view · `:q!` force quit ·
`:bc` close buffer · `:new` new scratch buffer · `:tutor` tutorial ·
`:config-reload` reload config · `:config-open` open config ·
`:theme` theme picker · `:sh <cmd>` run a shell command and show output.

## Yazi

| Key | Action |
| --- | --- |
| `Enter` / `o` | Enter folder, or open file in Helix |
| `Space` | Select file (multi-select); `Enter` opens them all in Helix |
| `z` / `Z` | Jump with fzf / zoxide |
| `s` / `S` | Search by name (fd) / content (rg) |
| `F2` | Live fuzzy search in Yazi's search panel (fd) |
| `f` / `F` | Filter current folder / smart filter (live; enters unique folder) |
| `.` | Toggle hidden files |
| `h` / `l` or arrows | Parent / enter folder |
| `g r` | Jump to the Git repository root |
| `g j <char>` | Jump to the next file starting with `<char>` |
| `C-t` / `T` | Hide/show the preview pane / maximize it |
| `!` | Open your interactive `$SHELL` here (`exit` returns to Yazi) |
| `q` | Quit Yazi |
| `?` / `~` / `F1` | Help and full keymap |
| `<Esc>` | Close/cancel the current input or search panel |
