# RFC 0007 — Evidence for relying on a classifier-backed rubric

**Status** Draft for community discussion, 29 November 2026.

**Proposer** Shaun Conway, IXO ecosystem contributor. IXO has an implementation interest in this proposal.

**Target** Informative guidance for core 0.1.0-draft.1 and Decision Evals 0.1.0-draft.1.

**Discussion** The pull request introducing this RFC. Disposition and independent implementer review are pending.

## Decision requested

Adopt a reporting convention for answering three questions about the same kit release. **What does the encoded policy guarantee? Does the release executable implement it? How well do the observations and resulting decisions agree with independent human judgments in the intended population?** Each answer needs its own evidence and scope. Reviewers can adopt this convention with any prover, programming language or evaluator. The proposed artifact is an informative release document. This RFC introduces no wire fields, method identifiers or conformance claims.

## Why a relying party needs all three answers

Consider a fictional assessor that flips a finding from supported to unsupported while citing the same passage. Replay can reproduce the resulting decision exactly. A proof can establish that no score bypasses a required gate. Neither operation can establish whether the passage supports the claim. Conversely, a high-quality reader cannot repair an implementation that reverses an inclusive threshold. A relying party needs to know **which failure a piece of evidence can detect**. [Research and precedents](../docs/research/lean-rubric-assurance.md)

## Proposed assurance report

A publisher writes a dated document for one use, population and release. The following are sections of that document, not a JSON schema. Keep the underlying resources immutable. Bind the report to the final release externally, avoiding any self-referential release digest.

| Section | Publisher supplies | Relying party verifies |
| --- | --- | --- |
| Subject and intended use | Kit, method and versions, release and configuration digests, population, unit of observation, allowed input sources, consequences, exclusions, reviewer and accountable operator | Resolve exact artifacts and identify how the proposed use matches the studied scope. |
| Formal claims | Each proposition in plain language and formal source, hypotheses and input projection, kernel/toolchain and dependency versions, axiom inventory, reproduction command and intentionally broken control | Independently check the theorem and inspect the translation against the policy. List behavior outside the proof, including decoding and supplied-world facts. |
| Implementation correspondence | Implementation revision or build digest, normal entry point, fixtures, expected outcomes and reasons, boundary/failure comparisons, divergences and untested paths | Reproduce the comparison against the exact candidate build. Distinguish finite implementation agreement from a proof of equivalence. For a deployed-use claim, identify the deployed artifact. |
| Empirical validity | Decision Evals subject, suite, frozen configuration, report/card/release, reference-label process, risk limits, uncertainty, coverage, material strata and residual errors | Check label independence, sampling, freeze chronology, class denominators, and results for the intended use. Validate the final determination at report/case level if that is what will be automated. |
| Disposition and observation | Evidence owner, independent reviewers, qualified scope, unresolved objections, expiry, monitoring and suspension policy | Record separately which checks were performed, failed, or have insufficient evidence. A relying operator accepts a bounded use under its own mandate. |

The evaluation oracle records a model's observation and any failure against an immutable request. Bind the question, allowed labels, model revision, evidence projection, raw response, normalization, calibration and rounding. The decision engine consumes the frozen typed observations and policy. Missing evidence, conflicting evidence, provider failure, unsupported mappings and genuine negative observations have distinct meanings. A missing or expired artifact, unknown method, unresolved serving revision or failed check cannot meet a release condition that depends on it. An optional report remains advisory to existing records. A digest binds bytes and supplies no evidence of competence or truth. [Core](../spec/0.1.0-draft.1/core.md) · [Decision Evals](../spec/decision-evals/0.1.0-draft.1/core.md)

## A worked formal claim

For `threshold-gates-v1`, after validating the snapshot and projecting evidence availability and freshness, eligibility is equivalent to having all required evidence current and every configured gate observed at or above its acceptance threshold. A supplied evaluator error takes precedence even when another input is absent. Both numerical endpoints are inclusive. Live calibration references are checked separately by the bundle validator.

| Fictional input | Expected behavior |
| --- | --- |
| All evidence current, boolean gate true, score exactly at the acceptance boundary | Eligible, with the sole option selected |
| Score one basis point below that boundary but above the reject boundary | Review for the threshold gap |
| Failing gate and another evaluator error | Review for evaluator error |
| Required evidence stale at the decision time | Needs information |
| Unknown method or version, or a re-sealed but incorrect recorded decision | Invalid bundle |

The attached Lean program proves the modeled eligibility equivalence and error and boundary properties. The companion program compares it with the existing validator using 10,221 comparisons on fictional inputs, including eight repetitions across two sweeps, and checks four invalid controls. The theorem makes no assumptions about the classifier's accuracy. An independent implementation or a decoder-to-executable equivalence proof would provide additional evidence. [Proof](../docs/research/lean/ThresholdGates.lean) · [Comparison and controls](../docs/research/lean/compare.mjs) · [Reproduction](../docs/research/lean-rubric-assurance.md)

## Independent human validation before consequential use

1. **Define the decision and its cost before data collection.** A domain owner specifies the intended users, eligible reports and exclusions, the unit at which harm occurs, material population strata and reviewer capacity. Preregister the harmful error(s), their denominators, confidence method, target bounds, minimum coverage, sample size, stopping rule and treatment of unresolved labels. Protect both people wrongly approved and people wrongly rejected. A field-level study can qualify only that field-level use.
2. **Establish independent references.** Use representative, lawfully accessible cases. At least two qualified domain reviewers independently label the same frozen packet while blind to each other, model outputs, confidence and existing decisions. Exclude people with a material interest in the case or responsibility for its model label. Record competence, conflicts, rubric version, labels, locators and rationales in restricted storage. A third qualified reviewer adjudicates disagreements while still blind to the candidate. Preserve original labels and indeterminacy.
3. **Keep the acceptance set unseen.** Group related sources, reports, revisions and repeats into one family. Separate development, fact fitting, determination fitting and acceptance by family and source. Freeze the evaluator, prompt/order, adapter, mappings, thresholds, rubric, engine, eligibility rules and evaluation plan before running acceptance. Use an independently sampled primary case per family or a prespecified cluster-aware design. Another run on the same family measures repeatability.
4. **Evaluate the complete policy against the right denominator.** Report false approvals among adverse reference cases, false rejections among acceptable cases, wrong outcomes among cases the system would automatically decide, auto-decision coverage, referrals and failed dependencies over everyone scheduled. Keep ambiguous, missing and disputed labels visible and sensitivity-test how they affect risk. Examine calibration where probabilities are used, with reliability counts, and report material strata, drift, baselines and uncertainty. Use simultaneous bounds or prespecified multiplicity control if claiming several guarantees.
5. **Make a bounded release decision.** All preregistered required limits must be met on the frozen independent holdout. A missing denominator or inadequately sampled required stratum is insufficient. A measured breach fails the proposed use. Next show acceptable performance and review burden in prospective shadow operation with no effect on actual decisions. Named domain and operator reviewers sign off independently of the kit author, with scope, review deadline, monitoring, appeals and a tested suspension route. Changes of population or configuration require renewed evidence. Authorization, execution and settlement remain separate lifecycle steps.

For scale, a preregistered **single** 1% error ceiling with zero observed errors needs at least 299 independent observations from the relevant denominator for a one-sided exact 95% binomial upper bound. The existing Decision Evals Hoeffding interval needs 18,445 such observations at zero errors for the same ceiling. Choose the study and interval in advance. An auxiliary exact interval cannot stand in for the existing profile's required field. Domain risk budgets need explicit owner approval. [Interval derivation and limitations](../docs/research/lean-rubric-assurance.md)

## Authority, privacy and migration

Keep model calls and any action adapters outside conformance. Exchange aggregate measurements and opaque evidence references where possible. Raw reports, individual ratings, reviewer identities and dispute records need access, retention and redaction controls. A party unable to examine a restricted artifact reports the corresponding check as unperformed. The external report cannot make a core extension mandatory, override a human review mandate or grant permission to act.

Existing producers and consumers continue to use their explicitly supported versions. If interoperability later requires a machine-mandatory assurance claim, introduce a separate versioned profile through an RFC with jointly reviewed schema, semantics, checker, positive and negative fixtures and downgrade refusal tests. Do not repurpose existing calibration or integrity fields. [Governance](../GOVERNANCE.md)

## Alternatives, review and disposition

Running a verified evaluator on every request could tighten the proof-to-execution link when decoding, compilation and deployment identity are accounted for. A per-record witness checker can work for decidable assertions such as sums over identified rows. The offline reference costs less to introduce, works with existing implementations and exposes discrepancies without placing a prover or a vendor on the decision path.

Reviewers are asked to supply a counterexample to a theorem's intended interpretation, an independent replay, or an empirical design in which a proposed gate would falsely qualify a rubric. Open questions include whether two implementations need a portable machine-readable claim and which evidence can be shared across domains. Maintainers record substantive objections and their disposition. An independent implementer and domain-methods reviewer have yet to review this draft. Any later normative proposal follows the minimum 14-day public review after complete text and fixtures are available.
