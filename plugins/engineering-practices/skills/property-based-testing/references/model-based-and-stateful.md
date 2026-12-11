# Model-Based and Stateful Testing

Drawn from John Hughes's "How to Specify It!" and "Experiences with QuickCheck: Testing the Hard Stuff and Staying Sane", and from Scott Wlaschin's note on testing a "virtual model" of a system's core logic.

## Model-based properties

Map the real value to a simpler model with an abstraction function, and check that each operation on the real value matches the same operation on the model. For a binary search tree used as a map, the model is the sorted list of key and value pairs, and the abstraction function is `toList`:

```fsharp
let ``inserting a key matches inserting into the model`` () =
    // given any key, value and tree
    forAll anyKeyValueAndTree (fun (key, value, tree) ->

        // when the key is inserted into the tree
        let actual = toList (insert key value tree)

        // and into the model: drop any old pair for the key, add the new one in key order
        let expected =
            toList tree
            |> List.filter (fun (k, _) -> k <> key)
            |> List.append [ (key, value) ]
            |> List.sortBy fst

        // then both hold the same pairs
        actual = expected)
```

- **One property per operation** forms a complete specification of the API.
- **They find bugs fast:** in Hughes's measurements, model-based properties needed 5.8 tests on average to fail, against 56 for metamorphic properties and 77 for postconditions, because they check the whole result rather than one observation.
- **Watch the model.** A model that is expensive to build, or resembles the implementation closely enough to share its bugs, loses the point; metamorphic properties are then the alternative. Hughes's first model for `insert` used the list library's insertion, which keeps duplicate keys, and the property failed until the model dropped the old pair first.

## Stateful testing

Code with side effects has an implicit state argument and result. Test it with a state machine model:

| Part | Role | Hughes's queue example |
|---|---|---|
| Model state | An abstract description of the system's state | the list of integers that should be in the queue |
| Precondition per operation | When the operation may be called | `get` only when the queue is non-empty; `put` only when it is not full |
| Next-state function per operation | How the model state changes | `put` appends to the list; `get` removes its head |
| Postcondition per operation | Relates the real result to the model state | `get` returns the head of the list |

The library generates sequences of calls that respect the preconditions, runs them against the real system, and tracks the model state; the property is "if every precondition holds, every postcondition holds". A failing sequence shrinks to the few calls that matter.

His circular-buffer queue in C shows the loop:

- **The model can be the one that is wrong.** The first failure put two items into a queue of size one: abuse of the API, so the precondition of `put` was missing, not the code broken.
- **One model finds many bugs.** With `size` added to the model, it found that `size` always returned 0 for a queue of size one, that a full queue looked empty, and that `size` could be negative because `%` is a remainder, not a modulo.
- **Keep generating after a fix.** Taking the absolute value made the shrunk counterexample pass, and more random tests immediately showed the fix was wrong.
- **Label what runs.** Statistics on which operations were called showed that `size` had never been tested at all.

## Parallel testing

Concurrency bugs need parallel test cases, whose expected results cannot be listed: in Hughes's ticket dispenser example, a parallel test of just a few resets and ticket calls already has thirty correct outcomes. The property is instead that some interleaving of the parallel calls matches the model, reusing the same state machine.

- **Make the model agree with the system sequentially first.** Inconsistencies found by sequential tests are cheaper to understand, and are often bugs in the model.
- **Expect tiny counterexamples.** The race conditions Hughes found in Erlang's `dets` storage, after a six-week hunt in production, shrank to a table with at most one record and five or six calls.
