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

The [v0.2.0 downloads](https://github.com/Blyx-Programming-Language/tree-sitter-blyx/releases/tag/v0.2.0) include packages for parsing Blyx from other tools. Verify them against `SHA256SUMS`. Building a binding from source needs a C compiler. The generated parser and scanner are included.

- **Node.js 22 or later**. Run `npm install tree-sitter@0.25 ./tree-sitter-blyx-0.2.0.tgz`. Import `Parser` from `tree-sitter` and the default language from `tree-sitter-blyx`. After `const parser = new Parser()`, call `parser.setLanguage(language)` and `parser.parse("fn main() {}")`.
- **Python 3.10 or later**. Install `tree-sitter==0.25.2` and the wheel for your platform or the source archive `tree_sitter_blyx-0.2.0.tar.gz`. Import `Language, Parser` from `tree_sitter` and `tree_sitter_blyx`. Use `Parser(Language(tree_sitter_blyx.language())).parse(b"fn main() {}")`.
- **Rust**. Run `cargo test --locked` in a checkout to try the parser and the example in `bindings/rust/lib.rs`. Use `parser.set_language(&tree_sitter_blyx::LANGUAGE.into())` with a compatible Tree-sitter parser.

Install the [Blyx CLI](https://www.blyx-lang.space/download) on your PATH for diagnostics, hover, go to definition and rename. Both editors invoke `blyx lsp` over standard I/O. Open the folder containing `Blyx.toml` for project-wide renames.

- **Helix**. Merge [languages.toml](editors/helix/languages.toml) into your user configuration. Copy [highlights.scm](editors/helix/queries/blyx/highlights.scm) to `runtime/queries/blyx/highlights.scm` under your Helix configuration directory. Fetch and build the grammar, then check `hx --health blyx`.
- **Neovim 0.11 or later**. Load [blyx.lua](editors/neovim/blyx.lua) from your init file. Language server features work independently of the optional local parser. See [the Linux test](test/editors.sh) for the runtime files.
- **IntelliJ IDEA**. Extract `Blyx.tmbundle.zip`. Enable the bundled TextMate Bundles plugin, open Settings → Editor → TextMate Bundles and add the extracted `Blyx.tmbundle` directory for syntax highlighting. See the [JetBrains import guide](https://www.jetbrains.com/help/idea/textmate.html). Rebuild the archive with `python editors/jetbrains/build_bundle.py Blyx.tmbundle.zip`.
