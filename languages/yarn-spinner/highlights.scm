; Later patterns take precedence over earlier ones for the same node.

(comment) @comment

; Punctuation

[
  "---"
  "==="
  "->"
  "=>"
  "{"
  "}"
] @punctuation.special

[
  "<<"
  ">>"
  "("
  ")"
  "["
  "]"
] @punctuation.bracket

[
  ":"
  ","
  "."
] @punctuation.delimiter

; Operators

[
  "="
  "+="
  "-="
  "*="
  "/="
  "%="
  "+"
  "-"
  "*"
  "%"
  "=="
  "!="
  "<"
  "<="
  ">"
  ">="
  "&&"
  "||"
  "^"
  "!"
] @operator

(binary_expression
  operator: "/" @operator)

[
  "and"
  "or"
  "xor"
  "not"
  "is"
  "eq"
  "neq"
  "lt"
  "lte"
  "gt"
  "gte"
  "to"
] @keyword.operator

; Keywords

[
  "title"
  "when"
  "always"
  "set"
  "declare"
  "as"
  "enum"
  "case"
  "endenum"
] @keyword

[
  "if"
  "elseif"
  "else"
  "endif"
  "once"
  "endonce"
  "jump"
  "detour"
  "return"
] @keyword.control

; Headers

(header
  key: (identifier) @property)

((header
  key: (identifier) @keyword)
  (#eq? @keyword "tags"))

(header_value) @string

(title_header
  title: (identifier) @title)

; Hashtags

(file_hashtag) @attribute

(hashtag) @attribute

; Line IDs are written by tools, so they are shown as comments.
((hashtag) @comment
  (#match? @comment "^#(line|shadow):"))

; Lines

(character_name) @label

(escape_sequence) @string.escape

; Markup

(markup
  "/" @punctuation.bracket)

(markup
  "=" @punctuation.delimiter)

(markup_property
  "=" @punctuation.delimiter)

(markup
  name: (identifier) @tag)

(markup
  value: (identifier) @string)

(markup_property
  name: (identifier) @attribute)

(markup_property
  value: (identifier) @string)

; Commands

(command_text) @function

; Expressions

(variable) @variable

(number) @number

(string) @string

[
  (true)
  (false)
] @boolean

(function_call
  function: (identifier) @function)

; Declarations and references

(declare_statement
  type: (identifier) @type)

(enum_statement
  name: (identifier) @type @enum)

(enum_case_statement
  name: (identifier) @constant @variant)

(type_member_reference
  type: (identifier) @type @enum)

(type_member_reference
  member: (identifier) @constant @variant)

(jump_statement
  destination: (identifier) @title)
