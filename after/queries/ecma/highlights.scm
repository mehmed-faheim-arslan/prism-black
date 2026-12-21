; extends
([
  (member_expression property: (property_identifier) @prism.level1)
  (call_expression function: (identifier) @prism.level1)
]
 (#prism-level? @prism.level1 "1")
 (#set! priority 150))
([
  (member_expression property: (property_identifier) @prism.level2)
  (call_expression function: (identifier) @prism.level2)
]
 (#prism-level? @prism.level2 "2")
 (#set! priority 150))
([
  (member_expression property: (property_identifier) @prism.level3)
  (call_expression function: (identifier) @prism.level3)
]
 (#prism-level? @prism.level3 "3")
 (#set! priority 150))
([
  (member_expression property: (property_identifier) @prism.level4)
  (call_expression function: (identifier) @prism.level4)
]
 (#prism-level? @prism.level4 "4")
 (#set! priority 150))
([
  (member_expression property: (property_identifier) @prism.level5)
  (call_expression function: (identifier) @prism.level5)
]
 (#prism-level? @prism.level5 "5")
 (#set! priority 150))
([
  (member_expression property: (property_identifier) @prism.level6)
  (call_expression function: (identifier) @prism.level6)
]
 (#prism-level? @prism.level6 "6")
 (#set! priority 150))
