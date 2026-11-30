## Task

<!-- The id from docs/platform/docs/tasks, e.g. P1.4. One task per pull request. -->

`P?.?` —

## What changed and why

<!-- Two or three sentences. Link the ADR when a decision was made. -->

## Definition of Done

- [ ] The task's **Verify** line is satisfied and recorded in
      `docs/platform/docs/tasks/verification/<id>-verification.md`
- [ ] `dart format --set-exit-if-changed .` is clean
- [ ] `flutter analyze --fatal-infos` is clean
- [ ] `dart run tool/check_boundaries.dart` passes
- [ ] Tests cover the new behaviour (and the coverage gate holds)
- [ ] No secret, token or real customer data in the diff or the logs
- [ ] A decision that changes the architecture has an ADR
- [ ] The task's status line in `docs/platform/docs/tasks/p*.md` is updated
- [ ] Only this task is in the branch (no drive-by refactors)

## How it was verified

<!-- Commands and their outcomes, and what was NOT verified. -->

## Screenshots / recordings

<!-- For UI changes; delete the section when not applicable. -->
