# Common Pitfalls

Examples come from Scott Wlaschin's property-based testing series and from [worked-example.md](worked-example.md).

## 1. Rebuilding the expected value with the code's formula

- **Symptom:** testing `add x y` by comparing it with `x + y` for random `x` and `y`.
- **Why it misleads:** one implementation tests another; a shared mistake passes.
- **Instead:** assert properties any correct implementation satisfies: parameter order doesn't matter, adding 1 twice equals adding 2, adding zero does nothing, grouping doesn't matter. An independent, simpler oracle (insertion sort for a sort) is fine.

## 2. Treating the current code as the oracle

- **Symptom:** "the property passes, so it is right"; properties tuned until they pass.
- **Why it misleads:** a property that encodes the code's behaviour encodes its bugs too.
- **Instead:** justify every property from the domain. A pass means code and property agree; a failure needs a domain decision about which side is wrong.

## 3. Mutation scores as evidence of safety

- **Symptom:** "the suite killed every mutant", where the mutants were produced mechanically from the code's lines.
- **Why it misleads:** mechanical mutants test the tests against the code's shape rather than the domain, and the score reads as safety it does not provide. The same holds for example-based suites.
- **Instead:** write adversaries and plausible planted bugs from the domain, run them, and see which properties catch them (choosing-properties.md). A bug nothing catches is a gap to close with a property.

## 4. Testing a dependency by accident

- **Symptom:** tests whose failures would point at the standard library, a framework or an external system rather than the domain code (the worked example's rejected distribution tests of a shuffle that delegates to the standard library).
- **Why it misleads:** the suite measures someone else's code without anyone deciding it should, often with thresholds and chance failures.
- **Instead:** decide what is under test. If the dependency is in scope, test it on purpose and say so; otherwise test what the domain code adds.

## 5. Generators that miss the domain

- **Symptom:** default random strings for run-length encoding, none of which has a run; random strings for a comma splitter, almost none of which has a comma.
- **Why it misleads:** the property passes without meeting its main case.
- **Instead:** build inputs from structure (runs; lists joined with commas), keep edge cases in the sample, size to the domain, or check small domains exhaustively (generators.md).

## 6. Concepts from another domain in the tests

- **Symptom:** rules of a more specific domain than the code models (the worked example's rejected multi-deck shoe in a generic card game).
- **Why it misleads:** the tests check rules the code never declared; readers of the code cannot know them.
- **Instead:** test the domain the code declares. If the domain should be more specific, change the model first, or ask.

## 7. Tautologies and redundant properties

- **Symptom:** both sides of an assertion computed by the function under test (the worked example's rejected "deal into a hand, then deal the rest"); a property implied by two others; properties for a setter the type no longer has (the immutable `Dollar`).
- **Why it misleads:** it costs runtime and reading time without constraining any implementation.
- **Instead:** expand helpers and check what is left; drop implied properties and cases the types make unrepresentable.

## 8. Relying on examples alone

- **Symptom:** only example tests such as `add 1 2 = 3` and `add 2 2 = 4`.
- **Why it misleads:** a lookup-table cheat passes them; they check the cases someone thought of.
- **Instead:** generalize each example into the rule behind it, and keep the examples that still earn their place: documenting a case, pinning a boundary, or recording a past failure. Remove only true duplicates, and only with the user's agreement.

## 9. Helpers that can hang

- **Symptom:** a loop that deals until the deck is empty, with no bound (worked example).
- **Why it misleads:** an implementation that never empties hangs the suite instead of failing a test.
- **Instead:** bound every such loop by the largest possible input plus one.

## 10. Non-properties presented as properties

- **Symptom:** "shuffling changes the order" (worked example).
- **Why it misleads:** valid outcomes violate it, so it fails at random or gathers exclusions until it says nothing.
- **Instead:** drop it. If the worry behind it is a statistical claim, decide whether that randomness is under test (pitfall 4).

## 11. Settling domain questions by reading the code

- **Symptom:** "the hand is a list, so order matters"; "the code puts new cards first, so that is the rule" (worked example).
- **Why it misleads:** the representation is an implementation choice, not a domain decision.
- **Instead:** ask the user. Once decided, consider carrying the decision in types and API, and test it with properties.

## 12. Preconditions that exclude the tricky cases

- **Symptom:** "inserting two keys in either order gives equivalent trees, when the keys differ".
- **Why it misleads:** the excluded case is where the bugs hide; Hughes's "weak" properties with such preconditions missed bugs their full versions caught.
- **Instead:** handle the tricky case inside the property ("if the keys are equal, the last insert wins") instead of excluding it.

## 13. Generators nobody tested

- **Symptom:** confusing failures in properties unrelated to the bug; a generator that never reaches part of the domain (subset sizes clustering in the middle, keys that never collide).
- **Why it misleads:** invalid generated data causes false failures, and unreachable cases are silently untested.
- **Instead:** keep generator and shrinker validity and completeness properties in the suite, and label the distribution on every run (generators.md).
