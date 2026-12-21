# Prism Black · Neovim shortcuts

Press the keys in order in Normal mode. Uppercase letters use Shift. For example, press Space, then z, then b to build. Press Esc to leave Insert mode.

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

The playground name comes from `src/LANGUAGE/NAME/`. The nearest matching project marker or Git root sets the working directory. A Makefile takes precedence over CMake in the same directory. Each project needs its own tools and targets. Go is not installed on this machine. Node can only run TypeScript syntax supported by the installed Node version. JSX and TSX typically need a project script.

The nearest-test command uses a name filter, so related tests can match too. Zig tests that require build-time imports may need the project test command. For unsupported actions, custom arguments or a different test framework use Space z f.

## Inspect and debug

For Zig, Rust, C and C++, build with debug information first. Set a breakpoint on an executable line with Space d b. Press Space d c and confirm the path of the compiled binary. Check the suggested path before launching, especially in projects with multiple executables. Use the Watches panel to track a variable while stepping.

| Keys | Action |
|---|---|
| Space d b | Toggle a breakpoint |
| Space d c | Launch GDB or continue |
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
