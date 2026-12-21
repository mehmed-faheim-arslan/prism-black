# Prism Black

A LazyVim configuration for a centered, 100-column editor with a pure black background. Six accent colors trace chained calls and nested fields. The same build and run shortcuts follow the active file across languages.

[Shortcut guide](docs/shortcuts.md) · [Palette](colors/prism-black.lua) · [Project detection](lua/config/project.lua)

## Try it alongside your existing Neovim setup

Tested on Linux with Neovim 0.12.6. Install Git, a C toolchain, curl, tar, the Tree-sitter CLI, ripgrep and fd. Use a true-color terminal and a Nerd Font. Language servers, GDB, compilers, runtimes and project dependencies are separate installations.

From the root of this checkout, run the following in Bash. It creates a new profile and leaves the default Neovim configuration alone.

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

## Verify the installation

After the plugins and parsers are installed, run this from the repository root.

~~~bash
NVIM_APPNAME=prism-black nvim -n -i NONE --headless +'luafile tests/smoke.lua'
~~~

Expect nine languages with four chain levels each, then `Prism Black checks passed`. A failed assertion exits nonzero. The check covers the theme, shortcuts and query captures. It does not run project builds.

## Credits

Built on [LazyVim](https://www.lazyvim.org/) with [Nightfox](https://github.com/EdenEast/nightfox.nvim) as the base for plugin highlights. The starter configuration, clipboard integration and transparency helpers were adapted from the local Omarchy setup. See [LICENSE](LICENSE) for the starter license. Dependencies retain their own licenses.
