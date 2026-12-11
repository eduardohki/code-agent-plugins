# Workflow: Write New Properties

## Required Reading

**Read all of these in full now, before Step 1, in one go:**
1. [choosing-properties.md](choosing-properties.md)
2. [model-based-and-stateful.md](model-based-and-stateful.md)
3. [generators.md](generators.md)
4. [writing-property-tests.md](writing-property-tests.md)
5. [common-pitfalls.md](common-pitfalls.md)

**Optional:** [worked-example.md](worked-example.md), to see the whole process applied end to end.

## Process

## Step 1: Learn the declared domain

Read the domain code for its vocabulary, types and public functions. Note what the types make unrepresentable, which functions are the only way to create each value, which invariants the types do not carry, and whether the code has state. Do not read function bodies to decide what is correct. Existing example tests are a source of rules: note the rule each one is an instance of.

Note the dependencies the domain relies on (standard library, frameworks, external systems) and ask, if it is unclear, whether any of them is in scope for testing.

Read the property-testing library's documentation, including any material it links on property-based testing: runner, generator combinators, weighting, sampling, shrinking.

## Step 2: State the domain rules

List the rules in domain words. Sources, in order: the user, the project's specs or docs, the real-world domain the code names. Where the domain leaves a decision open (ordering, repetition, limits), ask the user, one or two questions at a time, and record each answer.

Stay inside the domain the code declares; if the real domain is more specific, raise that as a modeling question instead of testing unstated rules.

## Step 3: Consider types

For each rule, ask whether a type could make the violation unrepresentable (an abstract type with a single constructor function, a value only obtainable through the operation that guarantees the rule). Propose it where it fits the model. A rule carried by a type may need fewer tests, but the code that constructs the type still deserves properties.

## Step 4: Choose candidate properties

For each remaining rule, pick a kind or category from choosing-properties.md and phrase the property. If a simple model of the API exists, start with a model-based property per operation plus validity properties for each invariant; with state, use a state machine (model-based-and-stateful.md). Check each property:

- true of the domain, and true for every correct implementation;
- asserts observations, never rebuilds the expected value with the code's formula (an independent, simpler oracle or model is fine);
- holds uniformly, without singling out special values, and without preconditions that exclude the tricky cases;
- not an outcome of randomness, and not a test of a dependency unless that dependency is in scope.

## Step 5: Adversaries and redundancy

Run the adversary check from choosing-properties.md: write domain-plausible cheats and planted bugs as alternative implementations (in a scratch copy, or behind a test-only switch), run the properties against each, and add the properties the domain implies for any that pass. Then drop properties implied by others, tautologies through helpers, and cases the types make unrepresentable.

Present the resulting set to the user: each property with its domain rule, each rejected candidate with the reason in one line. Wait for agreement before writing files.

## Step 6: Design the generators

Follow generators.md: start from the defaults and measure them; check small domains exhaustively; otherwise build from structure, make the main case appear, weight edge cases, generate collisions, size to the domain, and use dependent generation where inputs constrain each other. Add properties for the validity and completeness of each custom generator and shrinker, and label the distribution inside the properties.

## Step 7: Write the tests

Follow writing-property-tests.md: name each test after its rule, mark the steps with Given/When/Then, one `Prop.forAll` per test, helpers in domain words, every loop bounded, and the work per case kept small. Record scope decisions (such as an untested dependency) in the test file. Keep existing examples that document a case, pin a boundary or record a past failure.

## Step 8: Run and judge

Run the suite. For every failure, read the shrunk counterexample, phrase it in domain words, and decide from the domain whether the code, the property, the generator or the model is wrong. Fix that side, rerun the counterexample, then keep generating: a fix that passes the shrunk case can still be wrong. Treat a trivial implementation that would pass, or a surprising failure, as a design signal: propose the missing type or property (see "Properties as a design tool" in choosing-properties.md). Report results faithfully, including which code and model changes the properties forced.

## Success Criteria

- [ ] Every required reference was read in full, and the output names them
- [ ] Every property states a domain rule in its name and comments
- [ ] Every open domain decision was asked, not inferred from the code
- [ ] Rules a type could carry were considered as types
- [ ] No property rebuilds its expected value with the code's formula
- [ ] Dependencies are tested only where they were declared in scope
- [ ] Generators produce the domain's main case and weighted edge cases, and their validity and completeness are tested
- [ ] Domain adversaries and planted bugs were run against the properties, and every one is caught or explained
- [ ] The rejected candidates and their reasons were shown to the user
- [ ] Failures were judged by the domain, and the fixes are reported
- [ ] Design signals from weak or failing properties were raised as model changes
