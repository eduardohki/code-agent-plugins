# Workflow: Review Existing Tests

## Required Reading

**Read all of these in full now, before Step 1, in one go:**
1. [common-pitfalls.md](common-pitfalls.md)
2. [choosing-properties.md](choosing-properties.md)
3. [model-based-and-stateful.md](model-based-and-stateful.md)
4. [generators.md](generators.md)

**Optional:** [worked-example.md](worked-example.md), to see the whole process applied end to end.

## Context

The user has a test suite (property-based, example-based or mixed) and wants to know whether it can be trusted. The review is analysis only: findings first, edits after the user agrees. Anything you run (generator samples, adversaries, planted bugs) runs in a scratch copy, never in the user's files.

## Process

## Step 1: Learn the declared domain

Read the domain code for its types, public functions and the domain it says it models. Note what the types make unrepresentable and which dependencies the domain relies on. Identify the domain rules from the user and the docs, and list any domain decisions the tests assume but the code does not settle.

## Step 2: Map each test to a rule

For every test, write the domain rule it claims to check in one sentence. Tests with no domain rule (they check mechanics, a library, or a generator) are findings in themselves.

## Step 3: Check each test against the pitfalls

Go through common-pitfalls.md for every test. The usual suspects:

- expected values rebuilt with the code's formula;
- confidence drawn from mutation scores or from "it passes";
- tests of a dependency nobody decided to test;
- concepts from a more specific domain than the code declares;
- tautologies through helpers, implied properties, cases the types make unrepresentable;
- a rule checked only by examples, which a lookup-table cheat would pass;
- properties that single out special values, or whose preconditions exclude the tricky cases;
- custom generators and shrinkers with no validity or completeness property;
- stateful code tested without a model of its state;
- unbounded helper loops, or work per case that grows with permutations;
- rules stated only in names or comments that a type or property could check.

## Step 4: Check the generators

Sample each generator (in a scratch copy) and count the kinds of input it draws. Report whether the domain's main case appears, whether edge cases are weighted, whether collisions happen, and whether sizes cover the domain. Note sampling results as numbers ("strings with a run: 0 of 1000" for a run-length encoder). Where a domain is small enough to check every value, say so: sampling it is a finding.

## Step 5: Look for gaps with adversaries

Write domain-plausible cheats and planted bugs (see choosing-properties.md) and, in a scratch copy, run the suite against them. Each one that passes, that the domain rejects and the API can observe, is a missing property. Mechanically generated mutants are not a substitute.

## Step 6: Report

Lead with a verdict in one or two sentences, then the findings, most misleading first. For each finding: the test, what it does, why it misleads (by pitfall), and what the domain implies instead. List open domain questions separately, each phrased so the user can answer it on its own. Offer to apply the changes; apply them only once the user agrees, then follow the write-new workflow's Steps 6 to 8 for any new properties.

## Success Criteria

- [ ] Every required reference was read in full, and the output names them
- [ ] Every test is mapped to a domain rule, or flagged for having none
- [ ] Every finding names its pitfall and the domain reason
- [ ] Generator distributions are reported with sampled numbers
- [ ] Gaps were found with domain adversaries and planted bugs, not mutation scores
- [ ] Open domain decisions are listed as questions, not settled from the code
- [ ] No user files were changed before the user agreed
