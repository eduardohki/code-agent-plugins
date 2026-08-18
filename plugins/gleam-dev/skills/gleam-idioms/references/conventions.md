# Gleam Conventions

Idioms the Gleam community expects in idiomatic code. Source:
<https://gleam.run/documentation/conventions-patterns-and-anti-patterns>

## Avoid unqualified importing of functions and constants

Import modules, then call functions and constants with `module.` qualification.
Qualified calls make the origin of every name obvious at the call site. Types
and record constructors *may* be imported unqualified when it reads well.

```gleam
import gleam/list
import gleam/string

pub fn reverse(input: String) -> String {
  input
  |> string.to_graphemes
  |> list.reverse
  |> string.concat
}
```

## Annotate all module functions

Every module-level function (public and private) gets type annotations on all
arguments and its return value. Annotations document intent and give the
compiler precise error locations even though inference could figure them out.

```gleam
fn calculate_total(amounts: List(Int), service_charge: Int) -> Int {
  int.sum(amounts) * service_charge
}
```

## Use Result for fallible functions

A function that can fail returns `Result(value, error)`. Use `Nil` as the error
type when the failure carries no useful information; use a descriptive error
type otherwise (see `patterns.md` → Design descriptive errors). Libraries must
not panic to signal failure.

```gleam
pub fn first(list: List(a)) -> Result(a, Nil) {
  case list {
    [item, ..] -> Ok(item)
    _ -> Error(Nil)
  }
}
```

## Use singular for module names

Name modules (and every directory segment) in the singular: `user`, not
`users`; `src/order/line_item.gleam`, not `orders/line_items`.

## Treat acronyms as single words

Capitalize acronyms as ordinary words (`Json`, `Http`, `Url`, `Sql`), not
`JSON`, `HTTP`. This matches the naming of the BEAM code Gleam generates and
keeps type/function names consistent.

## Conventional conversion function naming

Conversion functions follow `x_to_y`. Omit the source type name when the module
is already named after that type, so the call site reads naturally.

```gleam
json.to_string(data)          // module `json`, no redundant prefix
identifier.to_string(id)      // module named after the type
user_to_json(user)            // free function: keep both names
```

## Conventional fallible function naming

Result-returning functions take domain-appropriate names. Use a `try_` prefix
for the Result-handling variant of an existing non-fallible function.

```gleam
pub fn try_map(
  list: List(a),
  f: fn(a) -> Result(b, e),
) -> Result(List(b), e)
```

## Use the core libraries

Depend on the official Gleam packages rather than reimplementing them:
`gleam_stdlib`, `gleam_time`, `gleam_json`, `gleam_http`, `gleam_erlang`,
`gleam_otp`, `gleam_javascript`. Verify current APIs with `ctx7` before wiring
one in, since training data may be stale.

## Keep development tool config in gleam.toml

Configure dev tooling under `tools.$TOOL_NAME` keys in `gleam.toml` instead of
scattering separate config files across the project.

## Use the correct source code directory

- `src/`: application and library code. May import from dependencies and other
  `src/` modules only.
- `test/`: tests. May import from anywhere.
- `dev/`: development-only utilities (scripts, generators). May import from
  anywhere. Not shipped as part of the package.
