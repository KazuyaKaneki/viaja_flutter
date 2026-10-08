---
trigger: always_on
---

# Progress Tracking Rule

This rule defines how execution progress must be tracked and persisted.

## Activation

**Always On**

This rule will always be applied whenever the associated skill, task, workflow, or agent is executed.

## Progress File

The execution must use:

```text
progress.txt
```

The file should be located in the current project/workspace root unless another location is explicitly specified.

## Rules

### 1. Read Existing Progress

At the beginning of every execution:

1. Check whether `progress.txt` exists.
2. If it exists, read it before starting work.
3. Use it to determine:

   * what has been completed
   * what is currently in progress
   * what remains
   * important decisions
   * known issues or blockers
   * the next action

Never assume previous progress without reading the file.

### 2. Continue From Previous Progress

When previous progress exists:

* Do not unnecessarily repeat completed work.
* Continue from the last incomplete step.
* Preserve previous decisions unless explicitly changed.
* Update the progress when the current execution changes the project state.

### 3. Save Progress During Execution

Update `progress.txt` after every meaningful checkpoint, including:

* completing a feature
* modifying a significant component
* fixing a bug
* making an architectural decision
* encountering a blocker
* reaching a milestone
* before stopping an incomplete task

### 4. Always Record the Date

Every progress update must include the **current date and time**.

Use:

```text
YYYY-MM-DD HH:mm:ss
```

Example:

```text
2026-10-07 01:25:43
```

Do not use an estimated or manually invented date. Use the actual current date and time available during execution.

### 5. Save Progress Before Completion

Before returning the final response, always update `progress.txt`.

The file must accurately describe the state of the work at the end of execution.

The final progress update must include the current date and time.

### 6. Progress Format

Use this structure:

```text
# Project Progress

## Status
IN_PROGRESS | COMPLETED | BLOCKED

## Last Updated
2026-10-07 01:25:43

## Current Task
<description of the current task>

## Completed
- <completed item>
- <completed item>

## In Progress
- <currently active item>

## Remaining
- <remaining item>
- <remaining item>

## Decisions
- <important decision>

## Issues / Blockers
- <issue or blocker>

## Next Step
<exact next action>

## Progress History

### 2026-10-07 01:25:43
- <what was completed or changed>

### 2026-10-06 23:40:12
- <previous progress>
```

### 7. Progress History

Whenever a meaningful change is made, add a dated entry to `Progress History`.

Each entry must contain:

```text
### YYYY-MM-DD HH:mm:ss
- <change made>
```

This creates a chronological record of the work.

Do not modify historical timestamps unless correcting an actual mistake.

### 8. Keep Progress Actionable

Use specific descriptions.

Good:

```text
## Completed
- Created BookingRepository interface.
- Added BookingRepositoryImpl.
- Connected BookingViewModel through dependency injection.

## Remaining
- Implement API error handling.
- Add repository unit tests.

## Next Step
Implement API error handling in BookingApiService.
```

Avoid vague descriptions:

```text
- Worked on booking.
- Made some changes.
```

### 9. Source of Truth

`progress.txt` is the persistent source of truth for execution progress.

The assistant must read it at the beginning of each execution and update it before finishing.

### 10. Error Handling

If `progress.txt` cannot be read or written:

1. Continue the task if possible.
2. Do not claim that progress was successfully persisted.
3. Report the failure.
4. Provide the progress information that should have been saved.

## Execution Flow

```text
START
  ↓
Read progress.txt
  ↓
Read latest dated progress
  ↓
Determine next action
  ↓
Execute work
  ↓
Update progress.txt with current date/time
  ↓
Continue work
  ↓
Update progress.txt at meaningful checkpoints
  ↓
Final verification
  ↓
Update progress.txt with final date/time
  ↓
Return result
```

## Final Requirement

**Every execution must leave `progress.txt` updated with the latest accurate project state and the current date/time before the execution is considered finished.**
