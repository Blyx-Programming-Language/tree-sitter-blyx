#!/usr/bin/env bash
# Run from the repository root on Linux x86-64.
set -euo pipefail
t=$(mktemp -d)
trap 'rm -rf -- "$t"' EXIT
curl -fsSL https://github.com/neovim/neovim/releases/download/v0.13.0/nvim-linux-x86_64.tar.gz -o "$t/nvim.tgz"
echo "c5729f72f4e1928b5a986237f6b9e0751471724734389c3d6110dab857a805a0  $t/nvim.tgz" | sha256sum -c -
tar -xf "$t/nvim.tgz" -C "$t"
curl -fsSL https://github.com/helix-editor/helix/releases/download/25.07.1/helix-25.07.1-x86_64-linux.tar.xz -o "$t/hx.tar.xz"
echo "3f08e63ecd388fff657ad39722f88bb03dcf326f1f2da2700d99e1dc40ab2e8b  $t/hx.tar.xz" | sha256sum -c -
tar -xf "$t/hx.tar.xz" -C "$t" --wildcards '*/hx'
curl -fsSL https://github.com/Rahulchaube1/blyxxxx/releases/download/v0.6.0/blyx-v0.6.0-x86_64-unknown-linux-gnu.tar.gz -o "$t/blyx.tgz"
echo "a1606851fff3fc83eac3d6c5d1bf696151b92c20a257795b137d97aa11236296  $t/blyx.tgz" | sha256sum -c -
mkdir "$t/cli"
tar -xf "$t/blyx.tgz" -C "$t/cli"
cp "$(find "$t/cli" -type f -name blyx -print -quit)" "$t/blyx"
export HOME="$t/home"
export XDG_CONFIG_HOME="$HOME/.config"
export PATH="$t:$t/nvim-linux-x86_64/bin:$t/helix-25.07.1-x86_64-linux:$PATH"
export HELIX_RUNTIME="$HOME/.config/helix/runtime"
n="$HOME/.config/nvim"
mkdir -p "$n/parser" "$n/queries/blyx" "$HELIX_RUNTIME/grammars" "$HELIX_RUNTIME/queries/blyx" "$HOME/demo/src"
cc -shared -fPIC -Isrc -o "$n/parser/blyx.so" src/parser.c src/scanner.c
cp "$n/parser/blyx.so" "$HELIX_RUNTIME/grammars/blyx.so"
cp queries/highlights.scm "$n/queries/blyx/"
cp editors/helix/queries/blyx/*.scm "$HELIX_RUNTIME/queries/blyx/"
cp editors/helix/languages.toml "$XDG_CONFIG_HOME/helix/"
cp editors/neovim/blyx.lua "$n/init.lua"
echo "pub fn add(x: i64) -> i64 { x + 1 }" > "$HOME/demo/src/test.blyx"
echo '[package]' > "$HOME/demo/Blyx.toml"
hx --health blyx | tee "$t/health"
grep -q "✓.*blyx:" "$t/health"
grep -q "Tree-sitter parser:.*✓" "$t/health"
grep -q "Highlight queries:.*✓" "$t/health"
grep -q "Textobject queries:.*✓" "$t/health"
grep -q "Indent queries:.*✓" "$t/health"
cat > "$HOME/test.lua" <<'LUA'
vim.cmd('filetype plugin on')
dofile(vim.env.HOME..'/.config/nvim/init.lua')
vim.cmd('edit '..vim.env.HOME..'/demo/src/test.blyx')
assert(vim.bo.filetype=="blyx",vim.inspect(vim.bo.filetype))
assert(vim.treesitter.get_parser(0,'blyx'):parse()[1]:root():has_error()==false)
assert(vim.treesitter.query.get('blyx','highlights')~=nil)
assert(vim.wait(6000,function() local c=vim.lsp.get_clients({bufnr=0,name='blyx'})[1];return c and c.initialized end,50),'server failed')
local c=vim.lsp.get_clients({bufnr=0,name='blyx'})[1]
assert(c.root_dir==vim.env.HOME..'/demo',vim.inspect(c.root_dir))
assert(c.server_capabilities.hoverProvider)
print("Neovim filetype, parser, query, workspace root and LSP initialization OK")
c:stop()
LUA
nvim --headless -l "$HOME/test.lua"
