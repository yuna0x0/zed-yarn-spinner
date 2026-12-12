; Command delimiters. An enum statement has two pairs among its own children,
; so each pair is matched by its keyword.
([
  (if_clause "<<" @open ">>" @close)
  (else_if_clause "<<" @open ">>" @close)
  (else_clause "<<" @open ">>" @close)
  (if_statement "<<" @open ">>" @close)
  (once_primary_clause "<<" @open ">>" @close)
  (once_alternate_clause "<<" @open ">>" @close)
  (once_statement "<<" @open ">>" @close)
  (line_condition "<<" @open ">>" @close)
  (set_statement "<<" @open ">>" @close)
  (declare_statement "<<" @open ">>" @close)
  (jump_statement "<<" @open ">>" @close)
  (return_statement "<<" @open ">>" @close)
  (command_statement "<<" @open ">>" @close)
  (enum_case_statement "<<" @open ">>" @close)
  (enum_statement "<<" @open . "enum" (identifier) . ">>" @close)
  (enum_statement "<<" @open . "endenum" . ">>" @close)
]
  (#set! rainbow.exclude))

; Markup
((markup "[" @open "]" @close)
  (#set! rainbow.exclude))

; Expressions in lines, commands and markup
(("{" @open . (expression) . "}" @close)
  (#set! rainbow.exclude))

; Parentheses in expressions
(parenthesized_expression "(" @open ")" @close)

(function_call "(" @open ")" @close)
