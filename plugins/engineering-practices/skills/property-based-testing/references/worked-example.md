# Worked Example: A Card Game

A card game modeled with types and tested with three properties in FsCheck, plus the candidates rejected on the way.

## The domain model

The module's signature file, `CardGame.fsi`. `ShuffledDeck` and `Hand` are abstract: only `shuffle` creates a shuffled deck, and a hand starts empty and grows only by picking up dealt cards.

```fsharp
module CardGame

type Suit = Club | Diamond | Spade | Heart
type Rank = Two | Three | Four | Five | Six | Seven | Eight | Nine | Ten | Jack | Queen | King | Ace
type Card = { Suit: Suit; Rank: Rank }
type Deck = Card list

type ShuffledDeck
type Hand
type DealtCard = { Card: Card; Remaining: ShuffledDeck }
type EmptyDeck = EmptyDeck

val shuffle   : Deck -> ShuffledDeck
val deal      : ShuffledDeck -> Result<DealtCard, EmptyDeck>
val emptyHand : Hand
val pickUp    : Hand -> DealtCard -> Hand
val cards     : Hand -> Card list
```

## What the types make unrepresentable

- Dealing from a deck that was never shuffled.
- A hand holding a card that did not come out of `deal`.
- Ignoring the failure of dealing from an empty deck.
- Confusing the dealt card with the remaining deck (labelled record, not a tuple).

No test checks these cases; `shuffle`, `deal` and `pickUp`, which build the values, still get properties.

## Scope

`shuffle` delegates to the standard library, and its randomness is declared out of scope: the properties test what the domain code adds. The test file says so in a comment, so a reader knows the shuffle's fairness is untested on purpose.

## Domain rules

- Shuffling never changes which cards are in the deck.
- A shuffled deck is one arrangement: looking at its top card twice gives the same card.
- A hand holds its cards in the order they were dealt. (The model leaves this open; here the domain experts say order matters.)
- A deck is part of one full deck: no card appears twice. (`Deck` is a plain list, so this is another decision the experts make; here, no repeats.)

## The properties

The generators and helpers they use follow below.

```fsharp
let ``shuffling keeps the cards of the deck`` () =
    // given any deck
    forAll anyDeck (fun deck ->

        // when it is shuffled and dealt out
        let dealt = dealEveryCard (shuffle deck)

        // then the dealt cards are the deck's cards, each as often as in the deck
        isPermutationOf deck dealt
        |> Prop.classify (List.isEmpty deck) "empty deck"
        |> Prop.classify (List.length deck = 52) "full deck")

let ``dealing from the same deck gives the same card`` () =
    // given any deck
    forAll anyDeck (fun deck ->

        // and it is shuffled
        let shuffled = shuffle deck

        // when it is dealt from twice
        let first = deal shuffled
        let second = deal shuffled

        // then both deals give the same card and leave the same deck
        first = second)

let ``a hand holds its cards in the order they were dealt`` () =
    // given any deck and a number of cards to deal from it
    forAll anyDeckWithAHandSize (fun (deck, handSize) ->

        // and the deck is shuffled
        let shuffled = shuffle deck

        // when that many cards are dealt from it into a new hand
        let hand = dealHand shuffled handSize

        // then the hand holds the first cards dealt from the deck, in their order
        cards hand = List.truncate handSize (dealEveryCard shuffled))

let ``the deck generator only draws parts of one full deck`` () =
    // given any generated deck
    forAll anyDeck (fun deck ->

        // when its distinct cards are counted
        let distinctCount = deck |> List.distinct |> List.length

        // then no card repeats
        let noRepeats = distinctCount = List.length deck

        // and every card comes from the full deck
        let allFromFullDeck = deck |> List.forall (fun card -> List.contains card fullDeck)

        (noRepeats |> Prop.label "no card repeats")
        .&. (allFromFullDeck |> Prop.label "every card is in the full deck")
        |> Prop.classify (List.length deck >= 1 && List.length deck <= 10) "1 to 10 cards"
        |> Prop.classify (List.length deck >= 41 && List.length deck <= 51) "41 to 51 cards")
```

`deal` could plausibly be impure (it might draw from a random source, or reshuffle), so repeatability is a rule worth stating. The last property tests the generator itself: it may only draw valid decks, and its labels show every range of sizes being reached.

## The generators

The full deck is the game's main case and never comes out of a uniform list generator, so it gets its own weight, as does the empty deck. Partial decks draw their size first, so every size from 1 to 51 is equally likely; `Gen.subListOf` would make every subset equally likely instead, and sizes would cluster around 26. The hand size depends on the deck, so both come from one generator.

```fsharp
open FsCheck
open FsCheck.FSharp
open CardGame

let fullDeck =
    [ for suit in [ Club; Diamond; Spade; Heart ] do
        for rank in [ Two; Three; Four; Five; Six; Seven; Eight; Nine; Ten; Jack; Queen; King; Ace ] do
            { Suit = suit; Rank = rank } ]

let anyPartOfAFullDeck : Gen<Deck> =
    gen {
        let! size = Gen.choose (1, 51)
        let! shuffled = Gen.shuffle fullDeck
        return shuffled |> Array.truncate size |> List.ofArray
    }

let anyDeck : Gen<Deck> =
    Gen.frequency [
        6, anyPartOfAFullDeck
        2, Gen.constant fullDeck
        1, Gen.constant [] ]

let anyDeckWithAHandSize : Gen<Deck * int> =
    gen {
        let! deck = anyDeck
        let! handSize = Gen.frequency [ 9, Gen.choose (0, List.length deck); 1, Gen.constant 0 ]
        return deck, handSize
    }
```

## The helpers

`forAll` keeps the first line of each property readable. `dealEveryCard` stops after one deal more than a full deck, so a deck that never empties fails the test instead of hanging it. `isPermutationOf` is the helper from writing-property-tests.md.

```fsharp
let forAll (generator: Gen<'T>) body = Prop.forAll (Arb.fromGen generator) body

let dealEveryCard (deck: ShuffledDeck) : Card list =
    let rec loop deck dealsLeft =
        match dealsLeft, deal deck with
        | 0, _ | _, Error EmptyDeck -> []
        | _, Ok dealt -> dealt.Card :: loop dealt.Remaining (dealsLeft - 1)
    loop deck 53

let dealHand (deck: ShuffledDeck) (size: int) : Hand =
    let rec loop hand deck count =
        match count, deal deck with
        | 0, _ | _, Error EmptyDeck -> hand
        | _, Ok dealt -> loop (pickUp hand dealt) dealt.Remaining (count - 1)
    loop emptyHand deck size
```

## How the properties shaped the model

The first version had `Hand = Card list` and `pickUp : Hand -> Card -> Hand`, with a comment saying the hand keeps cards "in the order they were dealt". Working out the properties exposed that nothing enforced this:

- Any list could pose as a hand, and any card could be picked up, dealt or not. The types became abstract: a hand starts empty and grows only through `pickUp` with a `DealtCard`.
- The accessor was first named `cardsInDealtOrder` to carry the rule. A property can check the rule instead of a name promising it, so the accessor became `cards` and the order property took over.
- The order property then failed with a shrunk counterexample of a one-card hand: the code put each new card first. The domain said order of dealing, so the code changed, not the property.

## Candidates that were rejected

| Candidate | Why it was dropped |
|---|---|
| `sort (pickUp hand card) = sort (card :: hand)` | Rebuilds the expected value with the code's formula (pitfall 1) |
| Picking up `a` then `b` equals `b` then `a` | Contradicts the domain decision that order matters |
| Dealing `k` cards into a hand, then dealing the rest, equals dealing the whole deck | Both sides come from repeated `deal` calls; implied by the order property (pitfall 7) |
| Shuffling changes the order | Not a property: the unchanged order is a valid outcome (pitfall 10) |
| Every order of a small deck, every card at every position, every card after every other, all about equally likely | Tests the shuffle's randomness, which is out of scope here (pitfall 4). With it in scope, distribution tests like these are the deliberate way to test it |
| Inject the random choices into `shuffle` to check fairness structurally | A valid technique when the shuffle's randomness is in scope; not here |
| Multi-deck shoes, hands up to 22 cards | Concepts of a more specific game than the model declares (pitfall 6) |
| Dealing from the bottom | Not observable: `deal` defines what the top is (choosing-properties.md, adversary step 3) |
| The suite caught every mutant, so it is safe | Mutation score is not evidence (pitfall 3) |

## Examples kept

"A new hand holds no cards" stays as an example test: the order property covers it with hand size 0, but the example states the case in one line for a reader (pitfall 8).

## Adversaries, written and run

Each cheat is a few lines: an alternative `deal`, `pickUp` or `shuffle` in a scratch copy, run against the properties.

| Cheat | Outcome |
|---|---|
| A dealer who reshuffles before every deal | Caught: dealing from the same deck gives the same card |
| A hand that puts each new card first | Caught: the order property |
| A deal that loses or duplicates a card | Caught: shuffling keeps the cards |
| A shuffle that does not shuffle | Passes every property. Accepted only because the shuffle's randomness is out of scope; with it in scope, a distribution test is needed |
