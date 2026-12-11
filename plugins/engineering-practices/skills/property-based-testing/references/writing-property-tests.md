# Writing Property Tests

Examples come from Scott Wlaschin's property-based testing series and from [worked-example.md](worked-example.md).

## Name the test after the rule

The test name is the rule in domain words: `sorting keeps the length of the list`, `adding zero does nothing`, `decoding an encoded Roman numeral gives back the number`. Avoid names that describe mechanics (`sort_returns_list`) or technique (`property_1`).

## Given/When/Then for properties

Mark the steps with Given/When/Then comments, as in example-based tests. The generated input is the Given, phrased as "any". Wlaschin's combined sort property, in FsCheck with comments:

```fsharp
open FsCheck
open FsCheck.FSharp

let anyIntList = Arb.fromGen (Gen.listOf (Gen.choose (-1000, 1000)))

let ``sorting gives an ordered permutation of the list`` () =
    // given any list of integers
    Prop.forAll anyIntList (fun list ->

        // when it is sorted
        let sorted = List.sort list

        // then every adjacent pair is in order
        let ordered = sorted |> List.pairwise |> List.forall (fun (x, y) -> x <= y)

        // and it holds the same items as the list
        let sameItems = isPermutationOf list sorted

        (ordered |> Prop.label "adjacent pairs are ordered")
        .&. (sameItems |> Prop.label "sorted list is a permutation of original list"))
```

- One lean comment per clause, directly above its code, with a blank line between steps.
- `and` continues the previous clause: extra setup after a given, extra checks after a then.
- Never drop the `when`: if the action hides inside the assertion, pull it out into a named value.
- One check per `then` or `and`. When the library combines checks into one result, label each, so a failure names the clause that broke ("sorted list is a permutation of original list").
- No rationale a doc comment already carries, and no numbers the code shows right below.

## Helpers

- **Name them in domain words:** `isPermutationOf`, the worked example's `dealEveryCard`.
- **Keep them independent of the function under test.** `isPermutationOf` removes matching items one by one instead of sorting both lists; a helper that called `sort` would let a broken sort check itself:

  ```fsharp
  /// Removes the first occurrence of `x`, if any.
  let rec withoutElement x list =
      match list with
      | [] -> []
      | head :: tail when head = x -> tail
      | head :: tail -> head :: withoutElement x tail

  let rec isPermutationOf list1 list2 =
      match list1 with
      | [] -> List.isEmpty list2
      | head :: tail -> List.contains head list2 && isPermutationOf tail (withoutElement head list2)
  ```
- **Never let a helper hang.** A loop that waits for the code under test to signal "done" stops after a bound tied to the largest possible input (the worked example's `dealEveryCard` stops after 53 deals).
- **Group the file:** properties, then generators, then helpers, each under a short section separator.

## Keep properties fast

Each property runs many times, and shrinking reruns it on every smaller candidate. Checking "the result is one of the input's permutations" by listing them all means 3,628,800 permutations for a 10-item list; a direct `isPermutationOf` check does the same job in linear passes.

## Reading a failure

1. Read the shrunk counterexample: the smallest input that breaks the rule (`8, 2, 10` for the cheating `add`). Every part of it is relevant to the failure. Give it a readable display if the library prints it poorly, such as generated functions.
2. Phrase it in domain words.
3. Decide from the domain which side is wrong (the code, the property, the generator or the model), without assuming the code is right because it existed first. "Errors are often in the model, rather than the code":
   - the two Roman numeral encoders disagree at 4000, the edge of the range the domain defines, so the generator is restricted to 1 to 4000;
   - two `Dollar` values with the same amount were not equal, because the type compared references; the model became a record with structural equality;
   - "removing `I` and `V`, then shifting each symbol down, equals encoding `n / 10`" fails at 9, and Wlaschin leaves the verdict as an exercise: deciding whether the property or the encoder is at fault is exactly this step.
4. Fix that side, rerun the counterexample, then keep generating. A fix that makes the shrunk case pass can still be wrong: in Hughes's queue example, taking an absolute value fixed the counterexample, and the next random tests showed it was the wrong fix.
5. If the failure taught something new about the domain, encode it right away as a property, a type or a kept example.

## Tests with thresholds

Properties are deterministic statements and need no tolerances. A test with thresholds, sample counts and a false-failure rate measures randomness or performance instead. That can be a legitimate choice, but it is a different kind of test: decide deliberately what it is testing, and keep it apart from the properties.
