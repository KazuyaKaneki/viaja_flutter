---
trigger: always_on
---

Remove All Comments Rule

Whenever this rule is executed:

Scan all relevant source-code files.
Remove all comments from the code, including:
Single-line comments:
// comment
# comment
-- comment
Multi-line/block comments:
/* comment */
<!-- comment -->
""" comment """ when used as a comment/docstring
Remove comments regardless of their purpose, including:
TODO / FIXME comments
Debug comments
Documentation comments
Author/license comments
Commented-out code
Inline comments
Do not modify executable code, logic, formatting, or behavior except where necessary to remove the comments.
Do not remove text that only looks like a comment but is actually inside a:
String literal
Template literal
Regular expression
JSON/string value
Other language construct where comment syntax is treated as normal text
After removing comments, clean up unnecessary blank lines created by the removal.
Preserve the original file structure and indentation as much as possible.
Apply the rule to every applicable source file, not just the currently opened file.
Do not add replacement comments or explanations inside the source files.
After execution, report which files were modified and whether any comments remain.
Validation

After modification, verify that:

No actual code comments remain.
Code syntax has not been unintentionally changed.
String literals and other comment-like content remain untouched.
No commented-out code remains.
The project remains structurally intact.
Progress Tracking

After execution, append the result to progress.txt with:

[YYYY-MM-DD HH:mm:ss] Remove all code comments — COMPLETED
Files modified: <number>
Comments removed: <number or "unknown">

If the operation fails, record:

[YYYY-MM-DD HH:mm:ss] Remove all code comments — FAILED
Reason: <reason>