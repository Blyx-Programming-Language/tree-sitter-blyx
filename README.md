# Tree-sitter for Blyx

Parse Blyx source incrementally and highlight `.blyx` files in editors and technical documentation. The grammar includes control flow, nested block comments, typed functions, modules, arrays, calls and macros. The compiler remains the authority for name resolution, types and execution. [Blyx Programming Language](https://www.blyx-lang.space/) · [Compiler source](https://github.com/Rahulchaube1/blyxxxx)

## Parse a file

With Tree-sitter CLI 0.27.2 and a C toolchain installed, these commands build and exercise the parser from this checkout. The generated C parser and scanner are included for downstream editors.

```sh
tree-sitter generate
tree-sitter test
tree-sitter parse -p . program.blyx
tree-sitter query -p . queries/tags.scm program.blyx
```

Use `queries/highlights.scm` for tokens and `queries/tags.scm` for definitions and references.

## Highlight source on the web

The `highlighters` directory provides adapters for Highlight.js, Prism and Shiki. Load the relevant adapter when a renderer supports custom languages.

```js
const hljs = require("highlight.js/lib/core");
hljs.registerLanguage("blyx", require("./highlighters/highlightjs.cjs"));
const html = hljs.highlight("fn main() { println!(42); }", { language: "blyx" }).value;
```

For Prism, call `require("./highlighters/prism.cjs")(Prism)`, then use a `language-blyx` fence. For Shiki, load `highlighters/blyx.tmLanguage.json`, set its registration name to `blyx`, and pass it into `createHighlighter({ langs: [grammar], themes: ["github-dark"] })`. The TextMate grammar comes from the official Blyx compiler repository. Run the adapter tests using Node.js 22 or later.

```sh
npm ci
npm run test:highlighters
```

The corpus exercises a nested comment, a function with a typed argument, integer ranges, and vector expressions. The parser was also checked against the compiler's portable examples, conformance programs, and self-hosting source.

## Bindings and editor setup

### Node.js

Install the [npm package](https://www.npmjs.com/package/tree-sitter-blyx/v/0.2.1) with Node.js 22 or later, Python and the native C/C++ build tools used by node-gyp.

```sh
npm install tree-sitter@0.25.1 tree-sitter-blyx@0.2.1
```

Save this as `check.mjs` and run `node check.mjs`. The first program parses cleanly. The second is missing a closing parenthesis and brace.

```js
import Parser from "tree-sitter";
import blyx from "tree-sitter-blyx";

const parser = new Parser();
parser.setLanguage(blyx);
console.log(parser.parse("fn main() {}").rootNode.hasError); // false
console.log(parser.parse("fn main( {").rootNode.hasError);   // true
```

### Python

Use Python 3.10 or later in a virtual environment. [PyPI](https://pypi.org/project/tree-sitter-blyx/0.2.1/) provides CPython wheels for Windows x64 and macOS universal2. On Linux, pip builds the source distribution and needs a C compiler and Python development headers.

```sh
python -m pip install tree-sitter==0.25.2 tree-sitter-blyx==0.2.1
```

```python
from tree_sitter import Language, Parser
import tree_sitter_blyx

parser = Parser(Language(tree_sitter_blyx.language()))
assert not parser.parse(b"fn main() {}").root_node.has_error
assert parser.parse(b"fn main( {").root_node.has_error
```

### Rust and manual downloads

The [Rust crate](https://crates.io/crates/tree-sitter-blyx/0.2.1) exports `LANGUAGE`. See the [typed function example](bindings/rust/lib.rs) or run `cargo test --locked` in a checkout.

The [GitHub release](https://github.com/Blyx-Programming-Language/tree-sitter-blyx/releases/tag/v0.2.1) also includes a Linux x86-64 wheel tested on Ubuntu 24.04, the Node.js archive and the TextMate bundle. Verify downloads against `SHA256SUMS`. The generated C parser and scanner are included in the source packages.

### Editors

Install the [Blyx CLI](https://www.blyx-lang.space/download) on your PATH for diagnostics, hover, go to definition and rename. Both editors invoke `blyx lsp` over standard I/O. Open the folder containing `Blyx.toml` for project-wide renames.

- **Helix**. Merge [languages.toml](editors/helix/languages.toml) into your user configuration. Copy the [query files](editors/helix/queries/blyx) to `runtime/queries/blyx/` under your Helix configuration directory. Fetch and build the grammar, then check `hx --health blyx`.
- **Neovim 0.11 or later**. Load [blyx.lua](editors/neovim/blyx.lua) from your init file. Language server features work independently of the optional local parser. See [the Linux test](test/editors.sh) for the runtime files.
- **IntelliJ IDEA**. Extract `Blyx.tmbundle.zip`. Enable the bundled TextMate Bundles plugin, open Settings → Editor → TextMate Bundles and add the extracted `Blyx.tmbundle` directory for syntax highlighting. See the [JetBrains import guide](https://www.jetbrains.com/help/idea/textmate.html). Rebuild the archive with `python editors/jetbrains/build_bundle.py Blyx.tmbundle.zip`.
