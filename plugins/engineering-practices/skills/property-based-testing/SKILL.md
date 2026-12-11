---
name: property-based-testing
description: >-
  This skill should be used when writing, reviewing, or replacing tests with
  property-based tests: finding the rules a domain must always satisfy,
  designing and testing generators, writing properties with a QuickCheck-style
  library (FsCheck, Hypothesis, fast-check, jqwik, PropEr and similar),
  model-based and stateful testing, reviewing any test suite (example-based or
  property-based) for weak tests and gaps properties could close, or turning
  example-based tests into properties. Also use when the user mentions property
  tests, invariants, generators or shrinking, or asks what to test in domain
  logic. Language-agnostic, leaning on functional domain modeling.
---

# Property-Based Testing

## Overview

Derives property-based tests from a domain, writes each one as a rule of that domain, and audits existing suites for tests that look safer than they are.

A property-based test is defined by its design, not its tool: fed many inputs, its failures reveal real problems. Static types, randomness and QuickCheck-style libraries help but are not required. A small fixed set of inputs is example-based testing; arbitrary data with no stated rule is fuzzing.

The core, in three lines: find properties with the categories and kinds in choosing-properties.md; beat the adversary by combining them; generate interesting inputs and test the generators too.

## Workflows

| Goal | Workflow | Read with it, in full |
|------|----------|------|
| Write properties for a domain or module | [write-new-properties-workflow.md](references/write-new-properties-workflow.md) | choosing-properties, model-based-and-stateful, generators, writing-property-tests, common-pitfalls |
| Review an existing test suite | [review-existing-tests-workflow.md](references/review-existing-tests-workflow.md) | common-pitfalls, choosing-properties, model-based-and-stateful, generators |
| Turn example-based tests into properties | [replace-example-tests-workflow.md](references/replace-example-tests-workflow.md) | choosing-properties, model-based-and-stateful, generators, writing-property-tests, common-pitfalls |

Route by intent:

- Domain code or rules, and a request for tests → write-new
- A test suite (of any kind) and a question about its quality → review
- Example-based tests to convert → replace
- A doubt in the middle of writing properties → answer from the principles and the matching reference, without a full workflow

Ask which workflow only when intent is ambiguous.

Once routed, read the workflow file and every reference listed next to it, in full, before taking any other action; all of them are in `references/` and are short. Skipping one skips part of the workflow. Name the references you read in the output, then follow the workflow.

## Without Anyone to Ask

When no one can answer questions or approve changes, route by intent, list every domain decision you assumed in the output, and take the defaults the sources recommend for decisions the user would otherwise make:

- **Keep every example test.** Propose removals in the output instead of making them.
- **Keep generator and shrinker properties** and distribution labels in the suite.
- **Run adversaries and planted bugs in a scratch copy,** never in the user's files.
- **Record scope decisions** (such as an untested dependency) in the test file.
- **Fix code only when the domain clearly blames it,** and report the change as needing review.

## Essential Principles

1. **Properties come from the domain, not the code.** Read the code for its vocabulary and types, not as an oracle. A passing property only shows that code and property agree; when one fails, decide from the domain whether the code, the property, the generator or the model is wrong. The specification is often the one at fault.
2. **Examples and properties work together.** Examples help discover the rules and document them; properties generalize them. Relying only on examples is the mistake, not having them.
3. **State requirements; don't recompute the answer with the code's formula.** Assert observations: sizes, membership, prefixes, round trips, invariants. An independent, simpler implementation or model is a valid oracle; a copy of the code is not.
4. **Combine properties, then confront them with adversaries.** No single property pins behaviour. Write cheating implementations and plausible planted bugs from the domain, run them, and see which properties catch them.
5. **Mutation scores are not evidence of safety.** Mutants derived mechanically from the code test the tests against the code's shape, not the domain. Adversaries and planted bugs come from the domain.
6. **Be explicit about what is under test.** Separate the domain code from its dependencies (standard library, frameworks, external systems). Testing a dependency is a deliberate choice, recorded in the test file, never a side effect of testing the domain.
7. **Test your generators.** Start from the library's default generators, measure what they draw, and customize for structure, collisions and domain sizes; check small domains exhaustively. Keep properties in the suite that generators and shrinkers produce only valid values and can reach every case, and label the distribution as tests run.
8. **Stay inside the declared domain.** Don't bring in concepts from a more specific domain than the code models. When a rule depends on a decision the code doesn't settle, ask the user.
9. **Every test reads as a rule.** The name states the rule; Given/When/Then comments mark the steps, in properties too ("given any list of integers").
10. **Properties are a design tool.** A trivial implementation that passes points at a gap; a surprising failure can reveal a missing concept. Feed both back into the model, often as a type. A type can make some tests unnecessary, but the code that enforces it (constructors, parsers) still deserves properties.

## Conversation Style

- **Analysis before edits.** Present the properties or findings and the open domain questions first; change test files once the user agrees.
- **Ask domain questions one or two at a time**, each answerable on its own: "Which numbers must the Roman numeral encoder accept: does the range end at 3999 or at 4000?"
- **Explain rejections** of candidate properties in one line, naming the principle or pitfall.
- **Report runs faithfully:** the shrunk counterexample for every failure, and whether the domain blames the code, the property, the generator or the model.

## When Not to Use

- **A test strategy for a whole system:** use a testing-strategy skill.
- **Performance, load or fuzz testing** with no domain rules to state.
- **Writing requirements from scratch:** use a requirements skill, then return once the rules exist.

## References

- [choosing-properties.md](references/choosing-properties.md): kinds and categories of properties, combining them, adversaries and planted bugs, properties as a design tool, non-properties.
- [model-based-and-stateful.md](references/model-based-and-stateful.md): model-based properties, stateful testing with state machines, parallel testing.
- [generators.md](references/generators.md): defaults first, domain-realistic inputs, collisions, exhaustive checks, testing generators and shrinkers, distribution labels.
- [writing-property-tests.md](references/writing-property-tests.md): naming, Given/When/Then, helpers, speed, reading failures.
- [common-pitfalls.md](references/common-pitfalls.md): mistakes that make a suite look safer than it is, with fixes.
- [worked-example.md](references/worked-example.md): a card game taken from rules to properties, including rejected candidates and adversaries.
