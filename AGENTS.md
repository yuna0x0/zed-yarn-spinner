# Agent conventions

Zed extension for Yarn Spinner: a tree-sitter grammar reference, query files, a
language configuration and a small Rust (WebAssembly) part that starts the
language server.

## Layout

- `extension.toml`: manifest. Pins the grammar revision and declares the
  language server.
- `languages/yarn-spinner/config.toml`: language configuration (brackets,
  indent patterns, file suffixes).
- `languages/yarn-spinner/*.scm`: queries. Node names come from
  [tree-sitter-yarn-spinner](https://github.com/yuna0x0/tree-sitter-yarn-spinner)
  at the pinned revision (`src/node-types.json` there).
- `languages/yarn-spinner/semantic_token_rules.json`: styles for the language
  server's semantic tokens, used when a user turns `semantic_tokens` on.
- `snippets/yarn spinner.json`: snippets. Zed takes the language of a snippet
  file from its name: the language name in lower case.
- `src/lib.rs`: finds or downloads the language server.
- `examples/`: scripts that the checks parse and that are used to look at the
  result in Zed. `examples/actions.ysls.json` declares the commands they use.
- `script/check-queries.sh`: parses the examples and compiles every query
  against the pinned grammar revision. CI runs it.

## Rules

- The README is for users: what the extension is, how to install, use and
  build it. Internals go in this file.
- User-visible changes get an entry in `CHANGELOG.md`.
- The versions in `extension.toml` and `Cargo.toml` are the same.
- No Codeberg mirror for this repository.
- No `FUNDING.yml`, `SECURITY.md` or `CODE_OF_CONDUCT.md` here. The account
  defaults apply.
- The examples are original text. Nothing is copied from the official VS Code
  extension, which is under the Yarn Spinner Public Licence.

## Checks before a commit

```sh
cargo fmt --check
cargo clippy --locked --target wasm32-wasip2 -- -D warnings
cargo build --locked --release --target wasm32-wasip2
script/check-queries.sh
```

A query that compiles can still be wrong in Zed. After a change to
`indents.scm`, `config.toml`, `brackets.scm` or `outline.scm`, install the
extension with `zed: install dev extension` and try it on the examples. For
indentation, type the text: do not only read existing files.

## Scope of the queries

The reference for behaviour is the official Yarn Spinner extension for VS Code.
Where Zed offers more, it is used.

- Outline: nodes only, as in the official extension. A `when` header is shown
  as extra context so that the nodes of a node group can be told apart.
- Runnables: node titles only, tag `yarn-node`, title in
  `$ZED_CUSTOM_node_title`.
- Redactions: strings, numbers and header values.
- Hashtags are attributes. `#line:` and `#shadow:` hashtags are captured as
  comments so that they are dimmed.
- Character names are `@label`. The text of a custom command, including its
  arguments, is one `command_text` node and is `@function`.
- `.yarnproject` is not mapped to a language. An extension cannot add a suffix
  to Zed's JSONC language, so the README gives the `file_types` setting.
- `highlights.scm` is ordered from general to specific. For the same node, Zed
  uses the last pattern that matches.

## Semantic tokens and snippets

- The server uses standard token types only. It reports node titles and jump
  destinations as `class`, which Zed styles as a type. The rule file maps
  `class` to `title` so that these keep the colour from `highlights.scm`.
- The server reports `<<`, `>>` and `->` as `keyword`, header keys as
  `property`, hashtags as `comment` and command arguments as `parameter`.
  These are left to Zed's default rules. A rule without a style would hide
  them, but it would also leave them uncoloured for users of
  `"semantic_tokens": "full"`.
- Snippets cover what the server's completions do not. From `v3.3.2-lsp.1`
  the server completes `if`, `elseif`, `else`, `endif`, `set`, `declare`,
  `jump`, `detour`, `return`, `enum`, `once`, `endonce` and `stop` as whole
  statements while a word is typed at the start of a line in a node body, so
  there are no snippets for those. Older servers offer them only on an empty
  line.
- Zed does not offer the snippets after `<<`, so their bodies include the
  brackets.
- The snippet texts are original. The snippets of the official VS Code
  extension are not a source.

## Text objects

`@function.inside` of a clause or an option is the range of its statements. In
the grammar a statement includes its line break, so after `dif` in vim mode the
next line (`<<else>>`, `<<endif>>`) moves up to the indentation of the removed
lines. The result still parses.

## Indentation

`indents.scm` and the patterns in `config.toml` work together. These points were
found by typing in Zed and are easy to break.

- A clause (`if_clause` and the others) is an `@indent` range only inside a
  closed `if_statement` or `once_statement`. In a block that is still open, the
  clause ends at its last statement. Zed reads the end of a range as the end of
  the block and outdents the next line.
- Open blocks are handled by `increase_indent_pattern` (the line after the
  opening command) and `decrease_indent_patterns` (the continuing and closing
  commands). `valid_after` refers to the `@start.*` captures, which mark open
  blocks only.
- The patterns for `<<endif>>`, `<<endonce>>` and `<<endenum>>` stop matching
  when `>>` is typed. From then on the block is closed and its range places the
  line. Without this, an inner block that was just closed is aligned with the
  outer block that is still open.
- An option or a line group item is an `@indent` range only when its text ends
  with a line break, which is the case when something follows it. At the end of
  the file it ends at the cursor, and Zed outdents the line typed there.
- There is no indentation after a bare option. Whether the next line belongs to
  the option is the writer's decision.
- `<<` is not closed automatically. Zed types over an inserted closing bracket
  only when it is one character long, so typing `>>` would leave `>>>>`.

## Language server

- The server is the C# language server that upstream Yarn Spinner removed after
  3.1. It is kept on the `language-server` branch of
  [yuna0x0/YarnSpinner-LSP](https://github.com/yuna0x0/YarnSpinner-LSP), based
  on the upstream release tag it is built against.
- That repository was named `yuna0x0/YarnSpinner` until 2026-12-13. Extension
  versions up to 0.0.9 ask GitHub for the old name, and GitHub redirects it.
  The redirect ends if a repository with the old name is created.
- A tag of the form `v3.3.2-lsp.1` on that branch runs the release workflow. It
  builds self-contained executables for six targets and publishes them as a
  pre-release. The tag has no slash: the extension uses it as a directory name.
- The extension asks GitHub for the latest release that is not a pre-release.
  Marking a pre-release as the latest release is what ships it to every
  installed extension version.
- Asset names are `yarnspinner.languageserver-<os>-<arch>.zip` with `linux`,
  `osx` or `win` and `x64` or `arm64`. The executable `YarnLanguageServer`
  (`.exe` on Windows) is at the root of the zip. Released extension versions
  depend on both, so neither may change.
- The download is unpacked into `yarn-spinner-lsp-<tag>` in the extension's work
  directory. Other directories with that prefix are removed after a download.
- The server ignores the language id. It selects documents by the glob
  `**/*.yarn`.
- Code lenses: Zed runs the lens command `editor.action.showReferences`
  itself. It sends any other lens command to the server, and only if the
  server lists that command. From `v3.3.2-lsp.1` the server uses
  `editor.action.showReferences` for the reference count. With an older server
  the lenses are shown in Zed and selecting them does nothing.

## Release

1. Set the version in `extension.toml` and `Cargo.toml`, run `cargo update -w`,
   add the changelog entry.
2. Commit, tag `v<version>`, push the branch and the tag.
3. In a fork of [zed-industries/extensions](https://github.com/zed-industries/extensions):
   update the submodule `extensions/yarn-spinner` to the new commit, set the
   same version in `extensions.toml`, run `pnpm sort-extensions`, and open a
   pull request. One extension per pull request.
