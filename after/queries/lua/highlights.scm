; extends
([
  (dot_index_expression field: (identifier) @prism.level1)
  (method_index_expression method: (identifier) @prism.level1)
  (function_call name: (identifier) @prism.level1)
]
 (#prism-level? @prism.level1 "1")
 (#set! priority 150))
([
  (dot_index_expression field: (identifier) @prism.level2)
  (method_index_expression method: (identifier) @prism.level2)
  (function_call name: (identifier) @prism.level2)
]
 (#prism-level? @prism.level2 "2")
 (#set! priority 150))
([
  (dot_index_expression field: (identifier) @prism.level3)
  (method_index_expression method: (identifier) @prism.level3)
  (function_call name: (identifier) @prism.level3)
]
 (#prism-level? @prism.level3 "3")
 (#set! priority 150))
([
  (dot_index_expression field: (identifier) @prism.level4)
  (method_index_expression method: (identifier) @prism.level4)
  (function_call name: (identifier) @prism.level4)
]
 (#prism-level? @prism.level4 "4")
 (#set! priority 150))
([
  (dot_index_expression field: (identifier) @prism.level5)
  (method_index_expression method: (identifier) @prism.level5)
  (function_call name: (identifier) @prism.level5)
]
 (#prism-level? @prism.level5 "5")
 (#set! priority 150))
([
  (dot_index_expression field: (identifier) @prism.level6)
  (method_index_expression method: (identifier) @prism.level6)
  (function_call name: (identifier) @prism.level6)
]
 (#prism-level? @prism.level6 "6")
 (#set! priority 150))
