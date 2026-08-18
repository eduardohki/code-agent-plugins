# Gleam Patterns

Design techniques worth reaching for. Source:
<https://gleam.run/documentation/conventions-patterns-and-anti-patterns>

## Design descriptive errors

Give error types variants named in business-domain terms, each carrying the
fields a caller or debugger needs, including the lower-level error that caused
it. This beats a single opaque `Error(String)` because callers can pattern-match
on the specific failure.

```gleam
pub type NoteBookError {
  NoteAlreadyExists(path: String)
  NoteCouldNotBeCreated(path: String, reason: simplifile.FileError)
  NoteCouldNotBeRead(path: String, reason: simplifile.FileError)
  NoteInvalidFrontmatter(path: String, reason: tom.ParseError)
}
```

## Comment liberally

Comments that explain *what* a dense step does and *why* it is written that way
are valuable. Well-written code and helpful comments are not in tension, so
aim for both.

> **Note:** some projects narrow this to a stricter rule: a comment must carry
> information the reader cannot recover from the code (a *what* gloss on a dense
> pipeline, a precondition/invariant the code can't enforce locally, or design
> rationale that actually explains the decision). Where the project defines its
> own comment conventions, follow those.

## Make invalid states impossible

Model business rules with custom types so illegal data simply cannot be
constructed, rather than using optional/nullable fields and validating at
runtime. If a guest has no id or email, don't give a user record nullable
fields. Split the states into distinct variants.

```gleam
pub type Visitor {
  LoggedInUser(id: Int, email: String)
  Guest
}
```

## Replace bools with custom types

Prefer a custom type over a `Bool` for domain flags. A named type documents
meaning at every call site, prevents mixing up unrelated booleans, and leaves
room to add a third state later without changing every signature.

```gleam
pub type Role {
  Student
  Teacher
}
```

## The sans-io pattern

Structure API clients and SDKs as pairs of pure functions: one that *builds* an
HTTP request value, and one that *parses* a response value. Do not perform I/O
inside the library. This removes any dependency on a specific HTTP client and
lets the user drive the request however they like (sync, async, test double).

```gleam
// builds a gleam/http request, sends nothing
pub fn create_user_request(user: NewUser) -> Request(String)

// parses whatever response the caller obtained
pub fn create_user_response(response: Response(String)) -> Result(User, ApiError)
```

## The builder pattern

Build records that have optional fields through a pipeline. Required fields are
arguments to the `new` constructor; each optional field is a function that takes
the record and returns a modified copy. A terminal function turns the builder
into the final value.

```gleam
button.new(text: "Continue")
|> button.colour("green")
|> button.large
|> button.to_html
```
