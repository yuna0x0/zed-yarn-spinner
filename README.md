# Yarn Spinner Extension for Zed

A [Yarn Spinner](https://www.yarnspinner.dev) extension for [Zed](https://zed.dev).

Tree-sitter: [yuna0x0/tree-sitter-yarn-spinner](https://github.com/yuna0x0/tree-sitter-yarn-spinner)

## Features

- Syntax highlighting for Yarn Spinner 3 scripts (`.yarn` and `.yarn.txt`)
- Outline of the nodes in a file
- Automatic indentation of `<<if>>`, `<<once>>` and `<<enum>>` blocks
- Bracket matching for commands, markup and expressions
- Text objects for nodes, blocks, options and comments
- Snippets for nodes, options, line groups and blocks
- Diagnostics, completions, hover, go to definition, references, rename and
  code lenses from the Yarn Spinner language server

## Installation

Open the extensions page in Zed (`zed: extensions`), search for "Yarn Spinner"
and install it. Zed 0.205 or later is required.

## Language server

The extension downloads a build of the Yarn Spinner language server from the
releases of
[yuna0x0/YarnSpinner-LSP](https://github.com/yuna0x0/YarnSpinner-LSP). Builds
exist for Linux, macOS and Windows on x64 and arm64. They include the .NET
runtime.

A `YarnLanguageServer` executable on the `PATH` is used instead of the
download. A path can also be set in the Zed settings:

```json
{
  "lsp": {
    "yarn-spinner-lsp": {
      "binary": {
        "path": "/path/to/YarnLanguageServer",
        "arguments": [],
        "env": {}
      }
    }
  }
}
```

The server reads `.ysls.json` files in the project to learn about the commands
and functions of a game. [`examples/actions.ysls.json`](examples/actions.ysls.json)
describes the commands used in the example scripts.

## Semantic highlighting

The language server can add its own highlighting. Zed does not ask for it by
default. This setting turns it on for Yarn Spinner:

```json
{
  "languages": {
    "Yarn Spinner": {
      "semantic_tokens": "combined"
    }
  }
}
```

With it, the arguments of custom commands get their own colour. Command
brackets and option arrows take the keyword colour, because the server reports
them as keywords.

## Code lenses

The language server counts the jumps and detours that go to each node. Zed
does not show code lenses by default. This setting shows the count above each
node title:

```json
{
  "code_lens": "on"
}
```

With `"menu"`, the count is in the code actions menu of the title line
instead. Selecting a count goes to those jumps and detours.

## Snippets

Type one of these words at the start of a line and accept the completion:

| Word | Inserts |
| --- | --- |
| `node` | A node with a title |
| `nodetags` | A node with a title and tags |
| `nodewhen` | A node with a `when` condition |
| `option` | An option with a body |
| `optionif` | An option with a condition |
| `linegroup` | A line group item |
| `linegroupif` | A line group item with a condition |
| `ifelse` | An `<<if>>` block with `<<else>>` |
| `onceelse` | A `<<once>>` block with `<<else>>` |

The language server completes single statements in the same way: `if`,
`elseif`, `else`, `endif`, `set`, `declare`, `jump`, `detour`, `return`, `enum`,
`once`, `endonce` and `stop`.

## Yarn project files

Zed has no file type for `.yarnproject` files. They are JSON with comments, so
this setting gives them highlighting:

```json
{
  "file_types": {
    "JSONC": ["*.yarnproject"]
  }
}
```

## Running a node

Each node title has the task tag `yarn-node`. A task with this tag adds a run
button next to the title. The title is passed as `$ZED_CUSTOM_node_title`.

This example for `.zed/tasks.json` runs a node with
[ysc](https://github.com/YarnSpinnerTool/YarnSpinner-Console):

```json
[
  {
    "label": "Run $ZED_CUSTOM_node_title",
    "command": "ysc",
    "args": ["run", "$ZED_FILE", "--start-node", "$ZED_CUSTOM_node_title"],
    "tags": ["yarn-node"]
  }
]
```

## Development

To develop this extension, see the [Developing Extensions](https://zed.dev/docs/extensions/developing-extensions) section of the Zed docs.

Build the extension:

```sh
rustup target add wasm32-wasip2
cargo build --release --target wasm32-wasip2
```

Check the queries and the example files (needs the
[tree-sitter CLI](https://tree-sitter.github.io/tree-sitter/creating-parsers/1-getting-started.html)):

```sh
script/check-queries.sh
```

Changes are listed in [CHANGELOG.md](CHANGELOG.md).

## License

This project is licensed under the [MIT License](LICENSE).
