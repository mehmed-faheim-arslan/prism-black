; extends

([
  (field_expression member: (identifier) @prism.level1)
  (call_expression function: (identifier) @prism.level1)
  (builtin_function (builtin_identifier) @prism.level1)
]
 (#prism-level? @prism.level1 "1")
 (#set! priority 150))

([
  (field_expression member: (identifier) @prism.level2)
  (call_expression function: (identifier) @prism.level2)
  (builtin_function (builtin_identifier) @prism.level2)
]
 (#prism-level? @prism.level2 "2")
 (#set! priority 150))

([
  (field_expression member: (identifier) @prism.level3)
  (call_expression function: (identifier) @prism.level3)
  (builtin_function (builtin_identifier) @prism.level3)
]
 (#prism-level? @prism.level3 "3")
 (#set! priority 150))

([
  (field_expression member: (identifier) @prism.level4)
  (call_expression function: (identifier) @prism.level4)
  (builtin_function (builtin_identifier) @prism.level4)
]
 (#prism-level? @prism.level4 "4")
 (#set! priority 150))

([
  (field_expression member: (identifier) @prism.level5)
  (call_expression function: (identifier) @prism.level5)
  (builtin_function (builtin_identifier) @prism.level5)
]
 (#prism-level? @prism.level5 "5")
 (#set! priority 150))

([
  (field_expression member: (identifier) @prism.level6)
  (call_expression function: (identifier) @prism.level6)
  (builtin_function (builtin_identifier) @prism.level6)
]
 (#prism-level? @prism.level6 "6")
 (#set! priority 150))

((pointer_type "*" @prism.pointer) (#set! priority 140))
(["=" "+=" "-=" "*=" "/=" "%="] @prism.assignment (#set! priority 140))
(["==" "!=" "<" ">" "<=" ">="] @prism.comparison (#set! priority 140))
(["and" "or" "!"] @prism.logical (#set! priority 140))
((binary_expression ["+" "-" "*" "/" "%"] @prism.math) (#set! priority 140))

(["try" "catch" "errdefer"] @prism.error (#prism-v2?) (#set! priority 160))
("comptime" @prism.compile (#prism-v2?) (#set! priority 160))
((builtin_identifier) @prism.import (#eq? @prism.import "@import") (#prism-v2?) (#set! priority 165))
((identifier) @prism.allocator (#any-of? @prism.allocator "allocator" "Allocator") (#prism-v2?) (#set! priority 160))
