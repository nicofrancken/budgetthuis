# Budget Thuis Usage

Domain terms are defined in `CONTEXT.md`. Use them in code, tests and names, and never the words listed under _Avoid_.

## Naming tests

Every test is a Swift Testing `@Test` with a function name and a display name.

**Function name**: `<functionName><condition><expectedResult>`, in lowerCamelCase.

- `<functionName>`: the method, property or `init` the test calls. Include the action when the method is generic (`performLoad`, not `perform`). When no function is called (a rendered view, a screen), use the feature's domain term from `CONTEXT.md` (`callingBundleDetail`, `renewalDetail`).
- `<condition>`: omit it for normal behaviour.

  | Condition | Keyword | Example |
  |---|---|---|
  | Invalid or specific input | `With` / `Without` | `loginWithInvalidPasswordThrowsError` |
  | State or missing data | `When` | `loadUserWhenUserIsMissingReturnsNil` |
  | Boundary | `At` | `calculateDiscountAtMinimumAmountReturnsZero` |
  | Sequence | `After` | `fetchAfterEarlierFetchReturnsFreshData` |
  | Concurrency | `While` | `refreshWhileLoadIsInFlightCancelsLoad` |
  | Parameterized, once per argument | `ForEach` / `ForEvery` | `mapForEachInvalidDateReturnsNil` |

- `<expectedResult>`: `Returns…` for a value, `Throws…` for an error, and a concrete verb for a side effect (`Writes…`, `Removes…`, `Saves…`, `Sends…`, `Calls…`). Use `DoesNotThrow` or `DoesNothing` when nothing is the result.

**Display name**: the function name written out in words, as a sentence with a capital first letter and no final period. Keep identifiers and acronyms as written (`init`, `API`, `HTTP`, `UIKit`). It says the same as the function name and adds nothing.

```swift
@Test("Login with invalid password throws error")
func loginWithInvalidPasswordThrowsError() { … }
```

A test name is unique within its type. Helpers (`makeSut`, `Environment`) are not tests and are not named this way.

## Running the tests

Use Xcode, not the command line tools: `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`. Package tests run from the package directory with the `<Package>-Package` scheme (`DesignSystem`, `Localization` and `Navigation` use their own name). The app tests run from the repository root with the `BudgetThuisDemo` scheme. Pass `-skipPackagePluginValidation` (see ADR-0003).
