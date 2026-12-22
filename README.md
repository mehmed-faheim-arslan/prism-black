# Prism Black

A LazyVim configuration for a centered, 100-column editor with a pure black background. Six accent colors trace chained calls and nested fields. The same build and run shortcuts follow the active file across languages.

[Shortcut guide](docs/shortcuts.md) · [V2 palette](lua/config/prism_v2.lua) · [Project detection](lua/config/project.lua)

[Colors](#reading-the-colors) · [Documentation](#documentation-and-navigation) · [Diagnostics](#diagnostics) · [Zig](#zig-library-and-examples) · [Build](#build-and-run-the-active-file-or-project) · [Debug](#inspect-and-debug) · [Customize](#customization) · [Troubleshooting](#troubleshooting)

## Color variants

![Zig sample rendered with the four Prism palettes](docs/variants.png)

Switch with `:colorscheme prism-black-v2`, `:colorscheme prism-graphite` or `:colorscheme prism-midnight`. V2 is the default. Select the original with `:colorscheme prism-black`. The comparison uses Tree-sitter captures without a language server.

The three alternatives soften ordinary syntax, keep six chain accents and distinguish floating surfaces from the editor. When a diagnostic opens on cursor hold, its border shows severity and the affected range on the current line is shaded until movement. Zig highlights error handling, compile-time keywords and identifiers named `allocator` or `Allocator`. The allocator cue is name-based.

## Try it alongside your existing Neovim setup

Tested on Linux with Neovim 0.12.6. Install Git, a C toolchain, curl, tar, the Tree-sitter CLI, ripgrep and fd. Use a true-color terminal and a Nerd Font. Language servers, GDB, compilers, runtimes and project dependencies are separate installations.

Clone with `git clone https://github.com/mehmed-faheim-arslan/prism-black.git` and enter the directory with `cd prism-black`. From the root of this checkout, run the following in Bash. It creates a new profile and leaves the default Neovim configuration alone.

~~~bash
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$config_dir"
ln -sT "$PWD" "$config_dir/prism-black" && NVIM_APPNAME=prism-black nvim
~~~

The link command stops if the profile already exists. Keep the checkout in place. The first launch needs internet access to download lazy.nvim, plugins and parsers. Let installation finish, then restart with `NVIM_APPNAME=prism-black nvim`. Use `:Lazy restore` to restore locked plugin revisions. Run `:checkhealth` to diagnose missing tools.

For a regular installation, place the checkout at your Neovim config path (usually `~/.config/nvim`) after backing up your existing config. The optional [Kitty fragment](kitty/prism-black.conf) sets JetBrains Mono Nerd Font at 13 points with extra line spacing. Include it from Kitty's configuration using its absolute path. It affects every Kitty window.

## Start editing

- Launch without a filename for the dashboard. A saved session in the current project takes precedence. Opening a file directly bypasses session restoration.
- Press **Space u M** to toggle centering and **Space u z** for Zen Mode. Split views use the available width.
- Press **Space z b** to build, **Space z r** to run and **Space z t** to test. Save your files first. Only run commands in trusted projects.
- Use **Space d b** to toggle a breakpoint and **Space d c** to launch GDB for C, C++, Rust or Zig.
- Use `:colorscheme glacier`, `:colorscheme inkstone` or `:colorscheme prism` to try the other included themes. Change the default in [theme.lua](lua/plugins/theme.lua).

The [project selector](lua/config/project.lua) recognizes Make, CMake, Cargo, Zig, Python and Node projects, plus two playground layouts. The shortcut guide describes fallbacks and requirements. Chain coloring requires Tree-sitter parsers for Zig, C, C++, Rust, Python, JavaScript, TypeScript, TSX and Lua. Semantic detail also depends on the language server.

## Reading the colors

The full configuration combines [Nightfox-based highlights](colors/prism-black.lua), [Tree-sitter queries](after/queries), a [chain-depth calculation](plugin/prism.lua) and LazyVim plugins. Copying the color file alone leaves out the queries, shortcuts and editor behavior.

### How chain coloring works

Try the expression used in the [parser tests](tests/chain.lua).

```text
app.window().title(format(read(x)))
```

| Token | Color | Why |
|---|---|---|
| `window` | Cyan `#2bd8ff` | First member of the receiver |
| `title` | Gold `#ffce4e` | Next member of the result |
| `format` | Violet `#c088ff` | Call inside the arguments to title |
| `read` | Mint `#3ef0a6` | Call inside format |

Levels five and six use pink `#ff7692` and blue `#81b1ff`. Level seven returns to cyan. Method parentheses count together with the member name as one step. The calculation follows supported indexing, grouping and dereference expressions. Rainbow delimiters track bracket nesting independently. Chain highlighting works in the Prism and Prism Black schemes.

### Syntax and editing cues

| Element | Appearance |
|---|---|
| Active editor | Black `#000000` and near-white `#f2f4f8`. Inactive panes use `#0b1016`. |
| Keywords, functions, types | Copper, cyan and blue before more specific highlights apply |
| Strings, numbers, comments | Green, gold and muted gray-green |
| Semantic tokens | Gold read-only variables, violet enums and italic ice-blue parameters when reported by the language server |
| Zig operators | Mint pointer types, copper assignments, gold comparisons, violet logic and pale blue arithmetic |
| References | Blue backgrounds for reads and amber for writes. The Zig handler checks the syntax tree for direct writes when ZLS returns generic references. |
| Search and navigation | Pale gold matches, a copper current match, blue-gray selections and highlighted matching brackets |
| Changes | Green additions, cyan changes, red deletions, shaded diff blocks and a dark red background behind trailing whitespace |

### Layout and focus

- The first regular editor centers up to 100 text columns plus the gutter. Toggle margins in a single regular window with Zen Mode off. Narrow windows use the available space.
- Absolute line numbers are enabled. Four indentation shades show depth and a brighter guide marks the current scope. Tree-sitter keeps up to three enclosing lines visible in windows at least 12 rows high.
- Closed folds show the first line and line count. Long cursor jumps and scrolling use short animations. Automatic formatting on save is off.
- The status line shows mode, filename, enclosing symbol, diagnostics, selection size, branch, file type and position. Symbol breadcrumbs require a syntax tree and at least 80 columns. Normal mode is cyan, Insert mint, Visual violet, Replace red and Command gold.
- The dashboard shows shortcuts, startup time and up to three recent projects when height permits. Neo-tree, completion, pickers, WhichKey and plugin managers share the palette. Modified buffers have gold markers.

## Documentation and navigation

Press keys in sequence in Normal mode. Uppercase means Shift. **Space D** opens documentation shortcuts. **Space d** groups debugger commands, with **Space d d** reserved for the documentation split. Pause after a prefix to discover keys or use `Space s k` to search mappings.

| Keys | Action |
|---|---|
| Space k / K / Space D t | Show hover documentation and inferred types where available. Lowercase k still moves up. |
| Space d d / Space D d | Collect language server hover replies in a read-only Markdown split on the right. Scroll normally and close with q. |
| Space c k / Space D s / gK | Request a signature. In Insert mode use Ctrl-k. Noice also requests help on server trigger characters and highlights the active argument when available. |
| Space D g / Space D r | Jump to the definition or list references. Ctrl-o returns through the jump list. |
| Space D p | Preview a definition without immediately jumping to it |
| Space D c | Choose incoming or outgoing calls. Use references when the server lacks call hierarchy support. |
| Space D i | Toggle inlay hints for this buffer |
| Space m / Space D m | Open the manual for the current word, or the manual picker if the word is empty |
| Space D M / Space s M | Search installed manuals. Try `:Man 3 printf` for a specific section. |
| Space D h / Space s h | Search Neovim help |

The split gives you more reading room for the same information as hover. It stays on the requested symbol. Moving the cursor or changing windows before the reply arrives cancels display of the stale result. Documentation depth depends on the attached language server. System manuals require `man` and the relevant manual packages.

## Diagnostics

Errors use red undercurls, warnings gold, information cyan and hints blue. Inline messages and virtual lines are off. Pause **on the marked range** in Normal mode until CursorHold fires. Check the delay with `:set updatetime?`. The popup leaves focus in the editor and skips special buffers and existing LSP previews.

| Keys | Action |
|---|---|
| Space c d | Show diagnostics for the entire line |
| Space c a | Request code actions for the cursor or selection |
| Space x x / Space x X | Show known diagnostics across buffers or just the active buffer |
| Space D x | Search up to 200 recent diagnostic arrivals with timestamps, severity, file, line and message |
| Space z e | Open the current quickfix list, including parsed build failures |

History lasts until Neovim exits. A continuously reported issue appears once. If it clears and returns, it appears again. Historical locations can drift after edits. Use the live list to check what remains unresolved.

## Zig library and examples

Install compatible `zig` and `zls` executables on PATH. This configuration manages ZLS outside Mason. Put the cursor on `Allocator` in `std.mem.Allocator`. Try **Space k** for its type, **Space D p** for the definition and **Space D e** to see how the installed library uses it.

| Keys | Action |
|---|---|
| Space z s | Browse files in the standard library directory reported by zig env |
| Space D e | Search that directory for the word under the cursor. Results include tests, comments and implementation code. Edit the query to narrow it. |
| Space D l | Open the bundled offline doc/langref.html in your browser |
| Space D z | Start `zig std --open-browser` for local API docs. Press again to stop the server. Neovim also stops it on exit. |
| Space z F | Format the current Zig buffer through ZLS. Save with :w afterward. Lowercase Space z f opens the terminal. |

## Build and run the active file or project

Save changes first with `:w`. Each shortcut checks the current buffer again. Build and test scripts can execute project code, so use them in projects you trust.

| Keys | Action |
|---|---|
| Space z b | Build or check syntax |
| Space z r | Run in an interactive floating terminal |
| Space z t | Run project tests |
| Space z n | Filter tests by the name under the cursor in Zig, Rust or Python |
| Space z f | Open a floating terminal in the detected project directory |
| [ q / ] q | Previous or next parsed compiler message |
| Space c d | Show diagnostics on the current line |

### Which command runs?

| File or project | Build | Run | Test |
|---|---|---|---|
| Multilanguage playground | `./play build NAME` | `./play run NAME` | `./play test NAME` |
| Original playground, C | `make bin/NAME` | `make run PROJECT=NAME` | `make test PROJECT=NAME` |
| Original playground, Zig | `zig build -Dtry=NAME` | `zig build run -Dtry=NAME` | `zig build test -Dtry=NAME` |
| Zig project | `zig build` | `zig build run` | `zig build test` |
| Standalone Zig | `zig build-exe` | `zig run` | `zig test` |
| C or C++ with Make | `make` | Run target or select a binary | `make test` |
| C or C++ with CMake | Configure and build in build/ | Build and select a binary | Build and run CTest |
| Standalone C or C++ | Compile with debug symbols | Compile and run | Requires a project test target |
| Rust | Cargo or rustc | Cargo or compiled binary | Cargo or rustc test harness |
| Python | Bytecode check | Run script | pytest when detected, otherwise unittest discovery |
| JavaScript or TypeScript project | Build script or syntax/type check | start or dev script | Test script or Node test runner |
| Standalone JavaScript or TypeScript | Node syntax check or tsc | Node | Node test runner |
| Lua | luac syntax check | Lua interpreter | No default |
| Go | go build | go run | go test |

The playground name comes from `src/LANGUAGE/NAME/`. The nearest matching project marker or Git root sets the working directory. A Makefile takes precedence over CMake in the same directory. Each project needs its own tools and targets. Node can only run TypeScript syntax supported by the installed Node version. JSX and TSX typically need a project script.

The nearest-test command uses a name filter, so related tests can match too. Zig tests that require build-time imports may need the project test command. For unsupported actions, custom arguments or a different test framework use Space z f.

Builds and tests run asynchronously, one at a time. Interactive runs open in a floating terminal. On failure Prism jumps to the first recognized compiler location and populates quickfix. Unrecognized output opens in a preview. Other commands can replace the quickfix list.

Python prefers the project virtual environment at `.venv/bin/python`. JavaScript and TypeScript scripts use pnpm or Yarn when their lockfiles are present, otherwise npm. A package without a start or dev script needs a manual run command. Standalone compiled programs use a per-file path in Neovim's cache.

## Inspect and debug

For Zig, Rust, C and C++, build with debug information first. Set a breakpoint on an executable line with Space d b. Press Space d c and confirm the path of the compiled binary. Check the suggested path before launching, especially in projects with multiple executables. Use the Watches panel to track a variable while stepping.

| Keys | Action |
|---|---|
| Space d b | Toggle a breakpoint |
| Space d c or Space z d | Launch GDB or continue |
| Space d i / Space d O / Space d o | Step into, over, or out |
| Space d u | Toggle debugger panels |
| Space d e | Evaluate the expression under the cursor |
| Space d r | Open the debugger console |
| Space d t | Terminate debugging |
| Space z m | Read up to 128 bytes at a hex address in the paused process |
| Space z h | View the first 64 KiB of the current file on disk in hexadecimal |
| Space z a | Choose a binary and symbol for disassembly, e.g. `main.main` for Zig or `main` for C |

## Read and navigate

| Keys | Action |
|---|---|
| Space u h | Toggle inlay hints from the language server |
| Space c p | Preview definitions, then Esc to return or Enter to open |
| Space c s | Toggle the symbol outline |
| s | Type a search and then a visible jump label |
| z a | Toggle the current fold |
| z M / z R | Close or open all folds |
| Space u M | Toggle centered editing |
| Space u z | Toggle Zen Mode |
| Space g h b | Show Git blame for the line |
| Space g h d | Compare the file with Git in a split |
| Space g h p | Preview a Git change inline |

Inlay hints start off. The status line shows the current symbol where the syntax tree supports it. Search counts appear beside matches. Use comments such as `// SAFETY: the index is in bounds` to flag important notes.

## Resume a project

Launch `nvim` without file arguments in the same project directory to restore a saved session. Opening a specific file bypasses automatic restoration. Session files remember editor state, not unsaved edits. Save changes before exiting.

| Keys | Action |
|---|---|
| Space q s | Restore the current project session |
| Space q S | Select a saved session |
| Space q d | Stop saving the current session until Neovim restarts |

## Remote clipboard

Under SSH, tmux or Herdr, the [clipboard helper](lua/config/remote_clipboard.lua) supports terminal copying through OSC 52. Reads use Wayland or tmux when available, then fall back to the last local copy. The helper avoids terminal clipboard queries that can stall pastes. Use terminal paste for new host text when reads are unavailable.

## Customization

| Change | Where to look |
|---|---|
| Editor width and centering | [Centered editor](lua/plugins/centered-code.lua) |
| Dashboard, context, indentation and status line | [Prism plugin settings](lua/plugins/zz-prism-black.lua) |
| Popups and documentation | [Cursor diagnostics](plugin/prism-cursor.lua), [quick lookups](plugin/prism-docs.lua), [documentation menu](plugin/prism-menu.lua) and [additional tools](lua/plugins/prism-tools.lua) |
| Commands and debugging | [Project detection](lua/config/project.lua), [execution](lua/config/studio.lua) and [debug adapter](lua/plugins/studio.lua) |
| Personal preferences | [Options](lua/config/options.lua), [keymaps](lua/config/keymaps.lua) and [autocommands](lua/config/autocmds.lua) |

## Troubleshooting

- **Missing colors or chains** — Check `:colorscheme`, use `:Inspect` on a token and confirm the parser is installed. Terminals without undercurl support may draw straight lines.
- **Missing symbol information** — Run `:checkhealth vim.lsp` in the source buffer. For Zig, check `zig version`, `zls --version` and `zig env` in the environment that starts Neovim.
- **Unexpected shortcut** — Use `:verbose nmap <Space>dd` to see where a mapping was last assigned.
- **Build refused** — Save the active file, wait for any current build to finish and check the target in the project terminal.
- **Debugger or inspection fails** — Install GDB with DAP support and build with symbols. Assembly requires GNU objdump and disk byte previews require hexdump. Memory inspection needs a paused process and adapter support for readMemory.

## Verify the installation

After the plugins and parsers are installed, run this from the repository root.

~~~bash
NVIM_APPNAME=prism-black nvim -n -i NONE --headless +'luafile tests/smoke.lua'
~~~

Expect nine languages with four chain levels each, then `Prism Black checks passed`. A failed assertion exits nonzero. The check covers the theme, shortcuts and query captures. It does not run project builds.

## Credits

Built on [LazyVim](https://www.lazyvim.org/) with [Nightfox](https://github.com/EdenEast/nightfox.nvim) as the base for plugin highlights. The starter configuration, clipboard integration and transparency helpers were adapted from the local Omarchy setup. See [LICENSE](LICENSE) for the starter license. Dependencies retain their own licenses.
