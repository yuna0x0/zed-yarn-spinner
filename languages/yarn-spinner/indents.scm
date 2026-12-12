; The statements of a clause are indented under the command that opens it.
; Only clauses of a closed block count: a clause of a block that is still open
; ends at its last statement, and Zed would outdent the line typed after it.
(if_statement
  (if_clause) @indent)

(if_statement
  (else_if_clause) @indent)

(if_statement
  (else_clause) @indent)

(once_statement
  (once_primary_clause) @indent)

(once_statement
  (once_alternate_clause) @indent)

(enum_statement
  "<<" @end
  .
  "endenum") @indent

; The statements that belong to an option or to a line group item. An item
; that is followed by more text ends at a line break. At the end of the file it
; ends at the cursor instead, and Zed would outdent the line typed there, so
; the range is only set in the first case.
((shortcut_option) @indent
  (#match? @indent "\\n$"))

((line_group_item) @indent
  (#match? @indent "\\n$"))

; `===` goes back to the column of the node's first header.
(node
  .
  (_) @start.node)

; Blocks that are not closed yet. `increase_indent_pattern` in config.toml
; indents the line after the opening command, and `decrease_indent_patterns`
; aligns `<<else>>`, `<<endif>>` and the other closing commands with the
; captures below while the closing command is being typed.
(ERROR
  (if_clause) @start.if)

(ERROR
  (once_primary_clause) @start.once)

(ERROR
  "<<" @start.if
  .
  "if")

(ERROR
  "<<" @start.once
  .
  "once")

(ERROR
  "<<" @start.enum
  .
  "enum")
