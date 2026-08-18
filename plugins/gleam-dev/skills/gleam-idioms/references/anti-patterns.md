# Gleam Anti-patterns

Things to avoid, with the idiomatic alternative. Source:
<https://gleam.run/documentation/conventions-patterns-and-anti-patterns>

## Abbreviations

Do not abbreviate names to save keystrokes: `count`, not `cnt`; `request`, not
`req`. Full names read faster than they type. Code is read far more than
written.

## Fragmented modules

Do not split modules prematurely or by reflex. Organize around the business
domain and the API to expose to the user. A large, well-designed module is
better than many tiny fragmented ones that force readers to jump around.

## Panicking in libraries

Library code must never `panic`, must never use `let assert`, and must never
call functions that can crash on bad input. Return a `Result` so the user
decides how to handle failure. (Narrow exception: some OTP-related libraries
where a crash is the intended supervision behavior.)

## Global namespace pollution

Put a package's modules inside a directory named after the package, so module
names can't collide with those of other packages.

```
src/
├── my_package.gleam
└── my_package/
    ├── distribution.gleam
    └── inventory.gleam
```

## Namespace trespassing

Do not place modules inside a directory that belongs to another package. Only a
package's own maintainers may reuse its namespace across related packages.

## Grouping by design pattern

Organize modules by business domain, not by technical category. Avoid
directories like `controllers/`, `helpers/`, `types/`, or `models/`. Group
`order`-related code together, not all "models" together.

## Check-then-assert

Do not check a condition and then assert the same fact afterwards, since it
discards the type-system knowledge the check produced. Pattern-match or use
`Result` combinators so the compiler carries the proof forward.

```gleam
// good: the match binds the value; no second assertion needed
case data {
  Ok(value) -> process(value)
  Error(e) -> Error(e)
}
```

## Using Dynamic with FFI

Do not type FFI values as `Dynamic`, since it accepts any value and defers
failures to runtime. Define a specific type for the value crossing the FFI
boundary, and decode into it, so the type checker guards the boundary.

## Match all variants

Avoid catch-all patterns (`_ -> ...`) in `case` expressions over a custom type.
Match every variant explicitly. Then, when a variant is later added, the
compiler's exhaustiveness check flags every `case` that must be updated. A
catch-all silently swallows the new variant instead.

## Category theory overuse

Do not build elaborate category-theory abstractions (generic monads, functors,
typeclass emulation). Gleam intentionally lacks the ergonomics and optimizations
to make them pay off. Solve the concrete problem with concrete, direct code.
