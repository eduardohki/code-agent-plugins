# Generators

Examples come from Scott Wlaschin's series, John Hughes's "How to Specify It!", and [worked-example.md](worked-example.md).

## Start from the defaults, then measure

The library's default generators are often enough: Wlaschin tests sorting, list reversal and addition with FsCheck's defaults, and Hughes calls integers "generally an acceptable choice, although not necessarily ideal". Measure what the defaults draw before replacing them. Customize when the measurement shows the interesting cases missing: in Wlaschin's run-length encoding example, every default random string was "not interesting", because none had runs of repeated characters.

## Draw the domain's inputs

- **Build from structure, not by filtering.** Random strings rarely contain commas, so to test splitting on commas, generate a list of strings and join them with commas. Filtering for the rare valid case is slow and skews the distribution.
- **Make the main case appear.** For run-length encoding, the main case is a string with runs; generate runs directly. In the worked example, the full deck is generated explicitly.
- **Weight edge cases explicitly,** while keeping a share of plain cases: "a few empty strings and strings without runs" stay in the sample.
- **Size to the domain.** The Roman numeral encoders are only defined up to 4000, so the generator draws numbers from 1 to 4000.
- **Stay inside the declared domain.** Generate only what the code's types and rules describe.

## Generate collisions

Equal values in two places are often the interesting case. With keys and a tree generated independently, Hughes found the key present in the tree in only 21% of tests, so most tests of `insert` checked that inserting one key does not add another. Drawing keys from a smaller range raised that to 55%. Choose ranges so collisions happen often enough to matter.

## Check small domains exhaustively

When the domain is small enough, check every value instead of sampling: running both Roman numeral encoders over every number from 1 to 4000 found the single disagreement, at 4000. A known boundary can also get an explicit check (3999 to 4001).

## Generate from structure

A string of pixels with runs, after the run-length encoding example: start from a run of `0`s and flip a random subset to `1`. With FsCheck:

```fsharp
open FsCheck
open FsCheck.FSharp

let anyPixelRow : Gen<string> =
    gen {
        let! length = Gen.choose (1, 50)
        let! flipped = Gen.subListOf [ 0 .. length - 1 ]
        return String.init length (fun i -> if List.contains i flipped then "1" else "0")
    }
```

When one input constrains another, generate the first and bind the second to it in the same generator (the worked example's `anyDeckWithAHandSize`). Watch what combinators do to sizes: `Gen.subListOf` makes every subset equally likely, so subset sizes cluster around half the list; draw the size first when every size matters (the worked example's `anyDeck`).

## Test your generators and shrinkers

A generator or shrinker that produces invalid values causes failures in properties that have nothing to do with the bug. In Hughes's tree example, a buggy `insert` made the generator (built from `insert`) produce invalid trees, and properties of `delete` and `union` failed too. Keep these properties in the suite:

- **Validity of the generator:** every generated value satisfies the type's invariant. When it fails, fix the generator before looking at any other failure.
- **Validity of the shrinker:** every smaller value it proposes for a valid value is valid. Hughes adds a "valid input" precondition here so a failing case is not shrunk through invalid values before it is reported.
- **Completeness:** the generator can produce every case the API can construct. Hughes checks that every tree `delete` and `union` return can also be built by the insertions his generator uses.

## Label the distribution as tests run

Label each case inside the properties (FsCheck's `Prop.classify` and `Prop.collect`) and read the table after each run: how many empty, how many complete, how many at the domain's limits, how many with a collision. Hughes collects statistics on every run; that is how he saw a queue's `size` operation had never been called. `Gen.sample` gives a quick look while writing a generator.

## One generator per property

Combine generators (tuple, map, bind) into a single input and run one `Prop.forAll` per test. Nesting `Prop.forAll` multiplies the cases (100 runs of 100 runs) and confuses shrinking.

## Randomness inside the property

Generator randomness comes from the library, so failures replay and shrink. If the code under test is itself random, calling it inside the property body is fine: the property must hold for every outcome (the worked example's `shuffle`). Don't call the code under test inside a generator, unless the generator is deliberately built from the API (as Hughes's trees are built by `insert`), and then test its validity and completeness.

## Naming

Name generators for what they draw, in domain words, so a property reads as its statement: `Prop.forAll (Arb.fromGen anyPixelRow)`, the worked example's `anyDeck`.
