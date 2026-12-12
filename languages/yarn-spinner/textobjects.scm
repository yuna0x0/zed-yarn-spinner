; Nodes are the large sections of a file.
(node
  (body) @class.inside) @class.around

; Options, line group items and the block commands are the small sections.
(shortcut_option
  (block) @function.inside) @function.around

(line_group_item
  (block) @function.inside) @function.around

(if_statement) @function.around

(if_clause
  ">>"
  (statement)+ @function.inside)

(else_if_clause
  ">>"
  (statement)+ @function.inside)

(else_clause
  ">>"
  (statement)+ @function.inside)

(once_statement) @function.around

(once_primary_clause
  ">>"
  (statement)+ @function.inside)

(once_alternate_clause
  ">>"
  (statement)+ @function.inside)

(enum_statement
  (enum_case_statement)+ @function.inside) @function.around

(comment)+ @comment.around
