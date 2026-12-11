# Workflow: Replace Example Tests with Properties

## Required Reading

**Read all of these in full now, before Step 1, in one go:**
1. [choosing-properties.md](choosing-properties.md)
2. [model-based-and-stateful.md](model-based-and-stateful.md)
3. [generators.md](generators.md)
4. [writing-property-tests.md](writing-property-tests.md)
5. [common-pitfalls.md](common-pitfalls.md)

**Optional:** [worked-example.md](worked-example.md), to see the whole process applied end to end.

## Context

Each example is one instance of a rule; the goal is to state the rules and let generators draw many instances. Examples keep a role next to the properties: they document behaviour in concrete terms, pin boundaries that random generation can miss, and record past failures. Relying only on examples is the mistake, not having them.

## Process

## Step 1: Extract the rule behind each example

For every example test, write the general rule it is an instance of: `add 1 2 = 3` and `add 2 2 = 4` are instances of "parameter order doesn't matter", "adding 1 twice equals adding 2", "adding zero does nothing" and "grouping doesn't matter". Several examples often share one rule, and one example often hides several. If an example encodes a decision the domain has not made explicit, ask the user.

## Step 2: Judge each rule from the domain

Apply the write-new workflow's checks: true of the domain and of every correct implementation, not a restatement of the code, not a test of an out-of-scope dependency, not a case the types make unrepresentable. Examples whose rule fails these checks are findings, not candidates.

## Step 3: Design properties and generators that cover the examples

Write one property per rule. Make sure its generator draws every example's input class: if an example used a boundary (the Roman numeral encoders' 3999 to 4001), the generator reaches it or the boundary gets an exhaustive check; if an example used a boundary size, the generator reaches that size.

## Step 4: Decide which examples stay

An example is covered when both hold:

- the property's generator draws the example's input class, and
- the property's assertion implies the example's assertion.

Covered examples stay by default when they document a case, pin a boundary or record a past failure. Propose removing only true duplicates (two examples of the same case, or an example that adds nothing a reader needs). Present the mapping (example → property that covers it, kept or proposed for removal, and why) to the user, and wait for agreement. Without anyone to agree, keep every example and list the proposed removals in the output.

## Step 5: Write, run, tidy

Write the properties (writing-property-tests.md), run them and judge failures by the domain. Remove only the examples the user explicitly agreed to remove; a request to "replace" the tests is not that agreement. Rerun the final suite.

## Success Criteria

- [ ] Every required reference was read in full, and the output names them
- [ ] Every example is mapped to the rule it instantiates
- [ ] Every rule was judged from the domain before becoming a property
- [ ] Each property's generator draws the input classes of the examples it replaces
- [ ] Every example is listed as kept or removed, with the property that covers it and the reason
- [ ] The final suite passes, and any code changes it forced are reported
