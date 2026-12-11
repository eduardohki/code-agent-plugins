# property-based-testing

A Claude Code skill that derives property-based tests from a domain, writes them so each one reads as a rule, and audits existing suites for the mistakes that make tests look safer than they are.

## Install

Ships in the `engineering-practices` plugin of the [runlevel0 marketplace](https://github.com/eduardohki/code-agent-plugins):

```sh
/plugin marketplace add eduardohki/code-agent-plugins
/plugin install engineering-practices@runlevel0
```

For other coding agents (OpenCode, Pi, etc.), install through the `skills` CLI:

```sh
npx skills add eduardohki/code-agent-plugins
```

## Why this skill exists

Example-based tests check the cases someone thought of. Property-based tests state what must always hold and let a generator look for the cases nobody thought of. Writing them well is harder than it looks: an agent (or a person) easily writes properties that restate the implementation, trusts the code it is testing, tests a dependency nobody decided to test, or feeds the property inputs that never reach the case that matters. The suite passes, and it means little.

This skill encodes the corrections for those mistakes.

## What it does

Three workflows:

1. **Write new properties**: learn the declared domain, state its rules, push what the types can enforce into types, choose and stress-test properties by adversary reasoning, design domain-realistic generators, write the tests with Given/When/Then, and judge every failure by the domain.
2. **Review existing tests**: map each test to the rule it claims, check it against the pitfalls, sample the generators, find gaps by adversary reasoning, and report findings before changing anything.
3. **Replace example tests**: extract the rule behind each example, cover the examples with properties whose generators draw their inputs, and remove the examples those properties make redundant.

The skill is language-agnostic. Its examples use F#-flavoured pseudocode and lean on functional domain modeling (abstract types, functions as the only way to create a value), which is where property-based testing is most at home.

## The thinking behind it

- **Properties come from the domain, not the code.** A passing property only shows code and property agree.
- **State requirements, never recompute the answer.**
- **Combine properties and confront them with adversaries and planted bugs written from the domain.** Mechanical mutation scores are not evidence.
- **Be explicit about what is under test.** Testing a dependency is a choice, never a side effect.
- **Test your tests.** Generators draw the domain's inputs, including its main case, edge cases and collisions; their validity and completeness are properties too.
- **Prefer a model when one exists,** with validity properties alongside; for state, a state machine; for concurrency, parallel runs against the same model.
- **Keep examples next to properties:** they document, pin boundaries and record past failures.
- **Properties are a design tool.** Weak properties point at design gaps; failures reveal missing concepts, which often become types.

## Sources

- Scott Wlaschin, [property-based testing series](https://fsharpforfunandprofit.com/series/property-based-testing/): [The Enterprise Developer From Hell](https://fsharpforfunandprofit.com/posts/property-based-testing/), [Choosing properties for property-based testing](https://fsharpforfunandprofit.com/posts/property-based-testing-2/), Choosing properties in practice ([part 1](https://fsharpforfunandprofit.com/posts/property-based-testing-3/), [part 2](https://fsharpforfunandprofit.com/posts/property-based-testing-4/), [part 3](https://fsharpforfunandprofit.com/posts/property-based-testing-5/)) and [Generating interesting inputs](https://fsharpforfunandprofit.com/posts/return-of-the-edfh-2/). The references' examples (addition, sorting, list reversal, string splitting, Roman numerals, the `Dollar` type, run-length encoding) come from these posts.
- David R. MacIver, [What is property based testing?](https://hypothesis.works/articles/what-is-property-based-testing/)
- John Hughes, [How to Specify It! A Guide to Writing Properties of Pure Functions](https://research.chalmers.se/publication/517894/file/517894_Fulltext.pdf) (TFP 2019): the five kinds of property, planted bugs, testing generators and shrinkers, collisions.
- John Hughes, [Experiences with QuickCheck: Testing the Hard Stuff and Staying Sane](https://link.springer.com/chapter/10.1007/978-3-319-30936-1_9) (2016): stateful and parallel testing with state machine models.
- Scott Wlaschin, *Domain Modeling Made Functional*, for the card game domain used in the worked example.
