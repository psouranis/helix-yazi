# Helix + Yazi cheat sheet

Press `F1` in Helix normal mode to reopen this page.

## Discover keys (no memorizing)

- **Which-key:** press a prefix and pause — `Space`, `g`, `C-w`, `z`, `m`, `[`, `]` —
  Helix pops up the available follow-up keys with descriptions.
- **Command palette:** `Space ?` fuzzy-searches every command and shows its
  bindings and description; `Enter` runs it.
- **Tutor:** `hx --tutor` or `:tutor` in Helix.
- **Yazi:** `?`, `~` or `F1` opens its full keymap help; multi-key prefixes
  like `g`, `t`, `m`, `,` show a which-key popup too.

## Files and fuzzy finding (Helix)

| Key | Action |
| --- | --- |
| `F2` or `Space f` / `Space F` | File picker (workspace / current folder), fuzzy, with preview |
| `Space e` / `Space E` | File explorer (workspace / current buffer's folder), with preview |
| `C-e` | File explorer for the current buffer's folder |
| `C-y` | Yazi file tree picker; chosen files open here as tabs |
| `Space /` | Search workspace text |
| `Space s` / `Space S` | Symbols (current buffer / workspace) |
| `Space d` | Diagnostics |
| `Space g` | Changed git files |
| `Space j` | Jump list |
| `Space '` | Reopen the last picker |
| `Space k` | Hover / info |

Inside any picker: `Enter` open · `Ctrl-t` toggle preview · `Ctrl-v` open in
vertical split · `Ctrl-s` open in horizontal split · `Esc` cancel · arrows or
`Ctrl-p`/`Ctrl-n` move.

## Tabs (buffers) and windows

| Key | Action |
| --- | --- |
| `C-t` or `Space t` | Tab / buffer picker |
| `A-t` or `Space n` | New scratch tab |
| `A-w` or `Space x` | Close current tab / buffer |
| `gn` / `gp` or `Space b` | Next / previous buffer, or pick one |
| `:bc` | Close current buffer |
| `C-w v` / `C-w s` | Vertical / horizontal split |
| `C-w h` / `j` / `k` / `l` | Move between splits |
| `C-w q` | Close current split |
| `C-w o` | Keep only the current split |

## Editing (Helix essentials)

| Key | Action |
| --- | --- |
| `i` / `a` / `Esc` | Insert / append / normal mode |
| `C-s` | Save |
| `u` / `U` | Undo / redo |
| `/` then `n` / `N` | Search, next / previous match |
| `w` `b` `e` | Word motions; `x` selects the line; `%` selects all |
| `d` / `c` / `y` / `p` | Delete / change / yank / paste selection |
| `g d` | Go to definition (`g` opens more `g` actions) |

## Yazi

| Key | Action |
| --- | --- |
| `Enter` / `o` | Enter folder, or open file in Helix |
| `Space` | Select file (multi-select); `Enter` opens them all in Helix |
| `z` / `Z` | Jump with fzf / zoxide |
| `s` / `S` | Search by name (fd) / content (rg) |
| `F2` | Live fuzzy search in Yazi's search panel (fd); Enter shows results, Enter opens in Helix |
| `f` | Filter current folder |
| `.` | Toggle hidden files |
| `h` / `l` or arrows | Parent / enter folder |
| `q` | Quit Yazi |
| `!` | Open your interactive `$SHELL` here (`exit` returns to Yazi) |
| `g r` | Jump to the root of the current Git repository |
| `?` / `~` / `F1` | Help and full keymap |
| `C-t` / `T` | Hide/show the preview pane / maximize it |
| `F` | Smart filter (enters a unique folder or opens the only match) |
| `g j <char>` | Jump to the next file starting with `<char>` |
| `<Esc>` | Close/cancel the current input or search panel |
