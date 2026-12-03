# A planted crash, read from the stack trace

Planted on purpose: the server sends `position` as text.

```dart
Placement.fromJson(const {
  'id': '7',
  'title': 'Wave',
  'room': 'annex',
  'position': '2',
  'installOn': '2026-12-08',
  'hung': false,
});
```

The trace, as printed:

```
FormatException: field "position": expected num, got String
package:curator/core/api/json_read.dart 5:3               readField
package:curator/features/exhibition/placement.dart 35:17  new Placement.fromJson
test/planted_crash_test.dart 6:15                         main.<fn>
```

How to read it:

| Part | What it says |
|---|---|
| The message | `field "position": expected num, got String`. The field and both types are named, so the cause is known before any code is opened. |
| First own frame | `json_read.dart 5:3`, line 5, column 3: the `throw` inside `readField`. This is where the error was noticed, not where it was caused. |
| The frame that matters | `placement.dart 35:17`, line 35, column 17: `position: readField<num>(json, 'position').toInt()`. Column 17 is the start of the `readField` call. |
| The path | bottom to top: the caller → `Placement.fromJson` → `readField`. Read from the bottom to see how the data got there. |

In the running app this exception never reaches the screen as a crash. `HttpPlacementRepository` catches `FormatException` and throws `BadResponseException('placements: field "position": expected num, got String')`, and the list shows "Something went wrong. We are looking into it." with no Retry, because trying again would get the same JSON.

The test that keeps it that way: `test/features/exhibition/placement_test.dart`, "a position sent as text names the field".
