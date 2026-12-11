# Choosing Properties

Examples come from Scott Wlaschin's property-based testing series (sorting, list reversal, string splitting, addition, Roman numerals, a `Dollar` type), from John Hughes's "How to Specify It!" (a binary search tree with `insert`, `delete`, `union` and `find`), and from [worked-example.md](worked-example.md).

## Start from domain rules

Write each rule in the domain's words before thinking about code: "sorting a list never changes its length or its items", "decoding an encoded Roman numeral gives back the number". A rule that cannot be phrased without naming a function's internals is probably not a domain rule.

Check each rule twice:

- **Is it true of the domain?** Ask what happens in the world the code models, not what the code does. Where the domain leaves a decision open (ordering, repetition, limits), ask the user and record the answer.
- **Is it true for every correct implementation?** A rule only one implementation satisfies describes that implementation. "Avoid replicating your code in your tests."

Existing example tests are a good source: each one is an instance of a rule waiting to be generalized.

## Kinds of property

Hughes's five kinds, each with its typical strength:

| Kind | What it checks | Example | Strength |
|---|---|---|---|
| Validity | Every operation returns a value that satisfies the type's invariant | every tree `insert` returns is a valid search tree | Essential when a type has an invariant, but weak alone: it caught only 3 of 8 planted bugs |
| Postcondition | A relation between one call's arguments and its result | after `insert k v t`, finding `k` gives `v` and other keys are unchanged | Effective; each one caught every bug in its operation |
| Metamorphic | Related calls give related results | inserting two different keys in either order gives equivalent trees | A fertile source of ideas; weaker one by one, strong together |
| Inductive | A call relates to calls on smaller arguments, covering every case of an inductive proof | `union nil t = t`, and `union (insert k v t) t'` equals `insert k v (union t t')` | A complete test when the set covers every case |
| Model-based | The result, mapped to a simpler model, equals the model's operation | the tree's sorted contents after `insert` equal inserting into a sorted list | Most effective and fastest at finding bugs; see model-based-and-stateful.md |

When time is short, Hughes's results favour model-based properties together with validity properties (the validity properties keep invalid data from causing confusing failures elsewhere). When a model would be expensive, or would resemble the implementation too closely, metamorphic properties are the alternative.

**Make the outcome easy to predict.** When a postcondition seems to need a reimplementation (finding a key needs to know whether the key is there), construct the case so the outcome is known: find a key just after inserting it, or just after deleting it. Then check that this construction covers every case: every tree either already holds the key with its value, or does not hold it.

**Equivalence and structural equality.** Some properties should compare contents (two trees with the same keys and values, in different shapes, are equivalent); others need structural equality. If the code defines equivalence, test that each operation preserves it, which needs a generator of equivalent pairs.

## Categories that suggest properties

Wlaschin's categories overlap with the kinds above; use either list to find candidates.

| Category | Idea | Example |
|---|---|---|
| Different paths, same destination (metamorphic) | Two orders of operations give the same result | negating then sorting equals sorting, negating, then reversing |
| There and back again | An operation and its inverse return the start | decoding an encoded Roman numeral gives back the number |
| Some things never change (validity, invariants) | A transformation preserves something | sorting keeps the length and the items; a Roman numeral never has more than three `I`s |
| The more things change, the more they stay the same | Doing it twice equals doing it once | sorting a sorted list changes nothing; any query |
| Solve a smaller problem first (inductive) | Holds for the parts, so for the whole | a list is sorted if its first two items are ordered and its tail is sorted |
| Hard to prove, easy to verify | Checking an answer is easier than finding it | splitting a string on commas and joining the tokens with commas gives the string back |
| Test oracle | An independent, simpler implementation agrees | a sort against insertion sort; two Roman numeral encoders against each other |
| Model-based | A simplified model tracks the same operations | the tree's contents against a sorted list of pairs |

Idempotence assumes immutable state. A query on a service with mutable state can legitimately answer differently on each call; test such code through a state machine model (model-based-and-stateful.md).

## Combine properties

No single property defines a behaviour; a set of them narrows the implementations that pass. "Sorting keeps the length" and "adjacent pairs are ordered" both pass a sort that repeats the first item, until "the result is a permutation of the input" joins them.

Prefer the more general property when it implies a more specific one: for the `Dollar` type, "creating then mapping a function equals mapping then creating" replaces the property written for `Times` alone.

**Preconditions weaken properties.** A property that excludes tricky cases with a precondition ("only when the two keys differ") lets the bugs in those cases escape. Handle the tricky case inside the property instead ("if the keys are equal, the last insert wins").

## Adversaries and planted bugs

Imagine a developer who must pass every property but wants to cheat the domain, write the cheat, and run the properties against it. Wlaschin's cheats for `add`:

| Cheat | Passes |
|---|---|
| A lookup table for the example inputs (`1, 2 → 3`, `2, 2 → 4`) | every example-based test |
| `x * y` | "parameter order doesn't matter" |
| `0` for every input | order doesn't matter, and "adding 1 twice equals adding 2", because nothing ties the result to the inputs |
| `x + y` when either is below 10, `x * y` otherwise | commutativity, adding 1 twice and adding zero; associativity then fails with `8, 2, 10` |

For each cheat:

1. **Does it pass every property?** If not, the set is strong enough against it.
2. **Would the domain reject it?** If the domain does not care, the cheat is harmless.
3. **Can the public API observe the difference?** If only an internal representation differs, it is not a distinct behaviour (the worked example's "dealing from the bottom").
4. Otherwise, **add the property the domain implies** and run the cheat again.

**Planted bugs** measure a set of properties the same way: Hughes wrote eight buggy versions of his tree, from blatant (`insert` discards the existing tree) to subtle (`union` loses left priority only when both trees hold the same key), and recorded which properties fail for each. A bug no property catches is a gap.

Draw cheats and planted bugs from the domain: classic ones are ignoring the input, returning a constant, returning the input unchanged, and behaving correctly only for small inputs. A mutant produced mechanically from the code's lines is a different thing (common-pitfalls.md, pitfall 3).

**Avoid special values in properties.** "Appending `Int32.MinValue` then sorting equals sorting then prepending it" is beaten by a sort that only moves `Int32.MinValue` to the front. The negation property has no special value to detect, and catches that cheat.

## Properties as a design tool

- **A trivial implementation that passes** means the properties or the design leave something unsaid. Decide from the domain which, and add the property or the type.
- **A failure can reveal a missing concept.** The Roman numeral encoders accepted any `int` and broke; the domain needed a positive integer type, not a raw `int`.
- **A design change can remove properties.** Once the `Dollar` type became immutable, the properties for its setter (set then get, set twice) no longer applied.
- **A rule stated only in a name or comment** is a candidate for a type or a property, so it is checked rather than promised (the worked example's `cardsInDealtOrder`).

## Remove redundancy

- **Implied properties:** if A and B together force C, drop C unless the user wants it as a readable statement of the rule.
- **Tautologies through helpers:** if both sides of an assertion are computed by repeatedly calling the function under test, the property may hold for any implementation. Expand the helpers and check what remains (the worked example's rejected "deal into a hand, then deal the rest").
- **Cases a type makes unrepresentable:** a test for a case that cannot be constructed adds nothing. The code that builds or parses the type still deserves properties.

## Things that look like properties but aren't

- **Outcomes of randomness:** "shuffling changes the order" is false: the unchanged order is a valid result (worked example).
- **Statistical claims:** "the shuffle is fair" needs a distribution test with sample sizes and tolerances, not a property. Decide deliberately whether that randomness is under test at all, and record the decision (worked example, Scope).
- **Restatements of the implementation:** testing `add` by comparing it with `x + y` is one implementation testing another.
- **Rules of a different domain:** rules of a more specific domain than the code models do not belong until the code declares it (the worked example's rejected multi-deck shoe).
