; A run indicator on the title of each node. A task with the tag `yarn-node`
; receives the title in `$ZED_CUSTOM_node_title`.
((node
  (title_header
    title: (identifier) @run @node_title))
  (#set! tag yarn-node))
