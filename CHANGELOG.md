# Changelog

## 0.1.0 - 2026-12-13

### Changed

- The grammar is now tree-sitter-yarn-spinner 0.1.0, which follows the syntax
  of Yarn Spinner 3.3. All queries were rewritten for it.
- The outline lists nodes only. Nodes of a node group show their `when`
  condition.
- Only node titles are runnable, with the task tag `yarn-node` and the title
  in `$ZED_CUSTOM_node_title` as before. The tags `yarn-conditional-node`,
  `yarn-function-call`, `yarn-jump`, `yarn-detour`, `yarn-dynamic-jump`,
  `yarn-dynamic-detour`, `yarn-conditional-block`, `yarn-once-block`,
  `yarn-enum`, `yarn-choice` and `yarn-group` are removed.
- Redaction covers strings, numbers and header values. Variables and whole
  expressions are no longer redacted.
- Automatic indentation: the body of `<<if>>`, `<<once>>` and `<<enum>>` is
  indented, and `<<elseif>>`, `<<else>>`, `<<endif>>`, `<<endonce>>`,
  `<<endenum>>` and `===` return to the column of the line that opened them.
  A new line in the body of an option or a line group item keeps the
  indentation of the line before it.
- Brackets and quotes are no longer closed automatically inside comments.
- The language server is downloaded from `yuna0x0/YarnSpinner-LSP`. The
  repository was renamed.
- Zed 0.205 or later is required (`zed_extension_api` 0.7.0).
- Dependencies are updated. This includes `slab` 0.4.12, which fixes
  GHSA-qx2v-8332-m4fv.

### Added

- Highlighting for character names, markup and escaped characters.
- Bracket matching for markup tags.
- Snippets for nodes, options, line group items, `<<if>>` with `<<else>>` and
  `<<once>>` with `<<else>>`.
- With `semantic_tokens` turned on, node titles and jump destinations keep
  the colour they have without it.
- Files ending in `.yarn.txt` are recognised.
- `binary.env`, `initialization_options` and `settings` under
  `lsp.yarn-spinner-lsp` are passed to the language server.
- When the check for a new language server release fails, the copy that is
  already installed is used.
- Example scripts for character names, markup, options, line groups and
  commands.
