; Each node is an outline item, named by its title. The `when` header is shown
; after the title, which tells the nodes of a node group apart.
(node
  (when_header
    "when" @context.extra
    (header_when_expression) @context.extra)?
  (title_header
    title: (identifier) @name)
  (when_header
    "when" @context.extra
    (header_when_expression) @context.extra)?) @item
