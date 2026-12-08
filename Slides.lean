import VersoSlides
import Verso.Doc.Concrete
import Verso.Doc.Elab
import Evidence
import Animation

open VersoSlides
open Verso Doc Elab

@[directive]
public meta def footer : Elab.DirectiveExpanderOf Unit
  | (), stxs => do
  let contents ← stxs.mapM elabBlock
  ``(Block.other (VersoSlides.BlockExt.wrap #[("class", "slide-footer")]) #[$contents,*])

#doc (Slides) "Tau Ceti and Formal Commons" =>

# Tau Ceti and Formal Commons

%%%
state := "title"
%%%

:::class "speaker"
*Kim Morrison*
:::

Lean FRO - December 8 2026

:::class "title-qr"
{image "static/images/deck-qr.svg"}[QR code linking to these slides online]
:::

:::notes
Collectively, we're going to formalize all of mathematics.

Quite soon! This will be the foundation for rapid progress in mathematics in many directions.
:::

# Autoformalization, 2021 to today

%%%
state := "untitled"
%%%

{image "static/images/timeline.svg"}[Autoformalization milestones, 2021 to today]

# AIs and formalization in the research loop

{animation "editor-demo.html"}[An editor in which a newly typed claim, that the solution also conserves helicity, is formalized and checked in Lean]

:::notes
A mock-up, but both theorems are real: conservation of energy ([PR #53002](https://github.com/TauCetiProject/TauCeti/pull/53002)) and of helicity ([PR #53746](https://github.com/TauCetiProject/TauCeti/pull/53746)) for Hˢ solutions of the 3D Euler equations.
:::

# Mathematics is about to look very different.

%%%
state := "dense"
%%%

There will be:
* essentially autonomous AI researchers, delivering astonishing and sometimes inscrutable conjectures, definitions, and theorems.
  * we'll immediately know that the theorems are *true* because they'll come with Lean proofs
* individuals and teams working in close collaboration with AIs, both developing new mathematics, and deciphering and understanding AI artefacts
  * Lean enables rapid pruning of proof attempts
* mathematicians digesting and understanding and explaining the most important mathematics, enabling *human understanding*
* collaborations building formal libraries, ensuring that everyone can build on common foundations, in a common language
  * we shouldn't need the resources of a frontier lab to "formalize all the prerequisites along the way"
* institutes and organizations that provide hosting, tooling, engineering support
  * the [Lean FRO](https://lean-lang.org/fro/), the [Mathlib Initiative](https://mathlib-initiative.org/), [ICARM](https://icarm.io/about/), and [Formal Commons](https://mathlib-initiative.org/roadmap/#d4.-ai-integration)

# Libraries and milestone projects

:::table +colHeaders +rowHeaders +headerSep
*
  *  
  * A milestone project
  * A library
*
  * Goal
  * race to a single theorem
  * build what everyone needs
*
  * Definitions
  * whatever it takes
  * the right ones, in the right generality
*
  * Standards
  * the team’s own
  * shared conventions; changes reviewed by maintainers
*
  * *Maintenance*
  * finished/abandoned when the theorem compiles
  * *never finished:* kept working through every Lean release and refactor
*
  * Afterwards
  * frozen: perfectoid spaces and the Liquid Tensor Experiment are still Lean 3
  * Mathlib: 2.35M lines, 958 contributors, still growing
:::

:::class "big-result"
Libraries of formal mathematics are what make everything else possible.
:::

# Libraries today:

%%%
state := "dense"
%%%

* [Mathlib](https://mathlib.org/)
  * a beautiful human curated library, digesting and perfecting mathematics, and developing formalization expertise
* [CSLib](https://github.com/leanprover/cslib), [PhysLib](https://github.com/leanprover-community/physlib), [Formal Conjectures](https://github.com/google-deepmind/formal-conjectures), [ArkLib](https://github.com/Verified-zkEVM/ArkLib), [Hex](https://github.com/leanprover/hex), ...
* [Tau Ceti](https://taucetiproject.org/)
  * looks like Mathlib, but with full use of AI
  * a "universal library", that everyone will depend on
  * always defers to Mathlib, but _much_ faster
* [formal-papers](https://github.com/google-deepmind/formal-papers)
  * Deepmind's library released 2 days ago, depends on Tau Ceti, supports formalization of 24,000 arXiv papers
* [Stacks](https://axiommath.ai/research/the-stacks-project-formalized/) and [CFSG](https://axiommath.ai/research/the-enormous-theorem-formalized/)
  * Axiom's recent libraries ([CFSG uses Tau Ceti](https://github.com/AxiomMath/CFSG/blob/main/lakefile.toml), [Stacks only uses Mathlib](https://github.com/AxiomMath/Stacks/blob/main/lakefile.toml))
* [> 150](https://taucetiproject.org/growth.html#dependents) downstream repositories depend on Tau Ceti: expect 1,000s soon.

# Tau Ceti

::::hstack
[{image "static/images/tauceti-growth.png"}[Chart of Tau Ceti's lines of Lean from June 3 to December 6, reaching 14,794,016.]](https://taucetiproject.org/growth.html#loc)

:::vstack
Today at 14,800,000 lines of code, 6x the size of Mathlib, and adding "another Mathlib" *every week*.

We think we can grow even faster: the backend systems are now whirring along, and we can pour in more inference.
:::
::::

# [Anyone can contribute](https://taucetiproject.org/contribute.html):

> /goal Please formalize X in Tau Ceti.{class "margin-evidence"}[{evidence "newton-kantorovich" "images/evidence/newton-kantorovich.png"}[❶]{evidence "newton-kantorovich-pr" "https://github.com/TauCetiProject/TauCeti/pull/55215"}[❷]{evidence "newton-kantorovich-queue" "https://github.com/TauCetiProject/TauCeti/pull/55215#issuecomment-7492228689"}[❸]]

is usually enough! Your agent will work out how to read the contribution guides, read the roadmaps, open PRs, and respond to review.

You can also just [run your agent](https://taucetiproject.org/contribute/worker.html) against all of our roadmaps:

```code bash
uv tool install git+https://github.com/TauCetiProject/TauCetiWorker
tauceti work --loop
```

or use `tauceti work --loop --roadmap-only HeegaardFloer` to work on a [particular subject](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/HeegaardFloer).

# How does Tau Ceti work?

{image "static/images/tauceti-flow.svg"}[How the pieces of Tau Ceti fit together]

:::footer
Adapted from [Jane Shi, Fields Institute, November 16, 2026](https://taucetiproject.org/blog/2026-12-06-jane-shis-slides-from-the-fields-institute/).
:::

# How does Tau Ceti work?

:::class "flow-focus flow-focus-roadmaps"
{image "static/images/tauceti-flow.svg"}[How the pieces of Tau Ceti fit together]
:::

* [roadmaps](https://taucetiproject.org/structure.html): the mathematical topics we want in the library, and specify the path
  * major definitions and theorems
  * prescribe the level of generality
  * advise on the sources to follow

# How does Tau Ceti work?

:::class "flow-focus flow-focus-rubrics"
{image "static/images/tauceti-flow.svg"}[How the pieces of Tau Ceti fit together]
:::

* [review rubrics](https://github.com/TauCetiProject/TauCetiReview/tree/main/rubrics): what should the AI reviewers be checking for?
  * reuse
  * documentation
  * generality
  * ...

# How does Tau Ceti work?

:::class "flow-focus flow-focus-pr"
{image "static/images/tauceti-flow.svg"}[How the pieces of Tau Ceti fit together]
:::

* pull requests: can be made by anyone, with any mix of human and AI input
  * most PRs are just the `tauceti work --loop` agents
  * we also have many made by `/goal Formalize X` sessions
  * refactoring PRs written by AIs following human instructions

# How does Tau Ceti work?

:::class "flow-focus flow-focus-review"
{image "static/images/tauceti-flow.svg"}[How the pieces of Tau Ceti fit together]
:::

* automated adversarial review:
  * if the reviews and CI are green, the PR is automatically merged
  * `tauceti work` runs reviews as well!

# How does Tau Ceti work?

:::class "flow-focus flow-focus-queue"
{image "static/images/tauceti-flow.svg"}[How the pieces of Tau Ceti fit together]
:::

* [custom merge queue](https://github.com/TauCetiProject/TauCetiWorker/blob/main/docs/queue/controller.md):
  * supporting 100s of PRs an hour
  * AI repair and conflict resolution

# One theorem, from roadmap to merge

:::class "big-result"
Singular homology of the classifying space computes group homology: Hₙ(BG; k) ≅ Hₙ(G; k)
:::

:::::hstack
::::vstack
1. The {evidence "roadmap" "https://github.com/TauCetiProject/TauCetiRoadmap/blob/62bd4f95f6af72f9cc55b659bdf7c0b137399bdb/TauCetiRoadmap/ClassifyingSpaces/README.md#stage-4-group-homology-and-cohomology"}[roadmap] asks for group homology via BG.
2. A reviewer's {evidence "warsaw-circle" "https://github.com/TauCetiProject/TauCetiRoadmap/pull/437#pullrequestreview-5280459829"}[Warsaw circle] example catches a missing CW hypothesis.
3. Claude opens {evidence "implementation" "https://github.com/TauCetiProject/TauCeti/pull/20480"}[PR #20480]: 758 lines, following Brown.
::::

::::vstack
4. {evidence "codex-review" "https://github.com/TauCetiProject/TauCeti/pull/20480#issuecomment-6374918040"}[Codex] and {evidence "claude-review" "https://github.com/TauCetiProject/TauCeti/pull/20480#issuecomment-6374956629"}[Claude] reviews request changes.
5. The author agent {evidence "fix-and-contests" "https://github.com/TauCetiProject/TauCeti/pull/20480#discussion_r4364407807"}[fixes one, contests two].
6. {evidence "approval" "https://github.com/TauCetiProject/TauCeti/pull/20480#issuecomment-6376786167"}[All ten rubrics approve]; {evidence "merge" "https://github.com/TauCetiProject/TauCeti/pull/20480#issuecomment-6380565222"}[merged] ten hours after opening.
7. The {evidence "declaration" "https://github.com/TauCetiProject/TauCeti/blob/e37f123426b241675bca4daac8be3e7e2deb8c8e/TauCeti/AlgebraicTopology/ClassifyingSpace/Homology.lean#L49-L60"}[Lean declaration] uses Mathlib’s group homology.
::::
:::::

:::notes
Following Brown, _Cohomology of Groups_, §II.4.

[Original roadmap, item 17](https://github.com/TauCetiProject/TauCetiRoadmap/blob/62bd4f95f6af72f9cc55b659bdf7c0b137399bdb/TauCetiRoadmap/ClassifyingSpaces/README.md#L238-L243) · [PR #20480](https://github.com/TauCetiProject/TauCeti/pull/20480) · [Adam's slide](https://formal-commons-talk.pages.dev/#/step-25)

[Codex review](https://github.com/TauCetiProject/TauCeti/pull/20480#issuecomment-6374918040) · [Claude review](https://github.com/TauCetiProject/TauCeti/pull/20480#issuecomment-6374956629) · [Fix and contests](https://github.com/TauCetiProject/TauCeti/pull/20480#discussion_r4364407807) · [Final scoreboard](https://github.com/TauCetiProject/TauCeti/pull/20480#issuecomment-6376786167) · [Merge receipt](https://github.com/TauCetiProject/TauCeti/pull/20480#issuecomment-6380565222)
:::

# Some quality metrics

{image "static/images/quality-metrics.svg"}[Quality metrics]

:::footer
[Rémy Degenne and Kim Morrison](https://github.com/RemyDegenne/lean-quality-indicators) used AI judges on random samples from pinned snapshots. Whiskers show 95% intervals. \*Definitions use the Opus 5.5 judge.
:::

:::notes
Agreement with expert human judges remains an open question.

Reproducibility: a blind rerun agrees on 98% of theorems; two judge models (Claude Opus and Sonnet) correlate at 0.86 on 1,600 shared targets. On planted bugs, the judges caught all 16 one-line changes and 5 of 7 deliberately narrowed definitions.
:::

# So many technical details...

* What do roadmaps look like? [How to write new ones?](https://taucetiproject.org/contribute/write-roadmap.html) [AI reviewers for roadmaps](https://taucetiproject.org/contribute/review-roadmaps.html).
* [Review scoreboards](https://github.com/TauCetiProject/TauCetiReview/blob/main/REVIEWING.md#what-it-does), [claims](https://github.com/TauCetiProject/TauCetiRoadmap#coordinating-work-intentions-and-claims), efficiency (or otherwise!) of rubrics
* Efficient CI, using [`lake cache`](https://github.com/TauCetiProject/TauCeti/blob/main/docs/cache-infrastructure.md), the [`self-tested` label](https://github.com/TauCetiProject/TauCeti#changing-labels-by-comment)
* The [`tauceti` worker tool](https://github.com/TauCetiProject/TauCetiWorker#what-a-round-does), with an automated waterfall of repair/review/authoring phases, highly customisable for different inference backends, pacing, targets, and custom prompting.
* [Multiple forges](https://github.com/TauCetiProject/TauCetiWorker/blob/main/docs/queue/mixed-sources.md) (Github + our own forgejo), to avoid Github API limitations
* [Merge queue](https://github.com/TauCetiProject/TauCetiWorker/blob/main/docs/queue/controller.md) (staging batches, AI fixes rebase conflicts and build errors)
* [Security audits](https://github.com/TauCetiProject/TauCeti/blob/main/docs/security-audit.md), and [`main-YYYY-MM-DD` and `v4.X.Y` tagged releases](https://github.com/TauCetiProject/TauCeti/blob/main/docs/toolchain-tags.md)
* [Progress reporting](https://github.com/TauCetiProject/TauCetiProgress)
* [Visualization](https://taucetiproject.org/atlas/)

# Governance

* We're run by a [scientific advisory board](https://taucetiproject.org/people.html), consisting of:
  * Chris Birkbeck (East Anglia)
  * Kevin Buzzard (Imperial)
  * Johan Commelin (Mathlib Initiative)
  * Leonardo de Moura (Lean FRO)
  * Kim Morrison (Lean FRO)
  * David Roe (MIT)
* Incubated by the [Lean FRO](https://lean-lang.org/fro/) (which is funding all the CI infrastructure) and the [Mathlib Initiative](https://mathlib-initiative.org/).
* You can become a roadmap reviewer just by contributing a few new roadmaps, and then asking for permission to approve others' roadmaps: we would love more help here.

# Where does the inference come from?

* crowdsourcing: anyone can contribute
  * use a subscription Claude/Codex/Antigravity account
  * you can target your favourite topics
  * a `--pace` flag lets you run through any expiring credits at the end of week
* [big contributors](https://taucetiproject.org/people.html#cum-merges): you know who you are! (some people with lots of tokens)
* an [Anthropic AI for Science grant](https://taucetiproject.org/blog/2026-10-30-an-anthropic-grant-for-tau-ceti/) ($3m), which the Tau Ceti scientific advisory board is deploying for priority projects
* what does it cost?
  * at API pricing, review takes on the order of [5 minutes and $3](https://github.com/TauCetiProject/TauCeti/pull/34785)
  * we're looking at < $0.05 per merged line of code, accounting for all costs (and inference is getting cheaper)

# Formal Frontier — the Mathlib Initiative's formalization project

{image "static/images/frontier-graph.svg"}[Formal Frontier library dependencies on October 29, 2026]

:::footer
October 29, 2026.
:::

# What next?

%%%
backgroundColor := "#0073A3"
%%%

[Formal Commons](https://icarm.io/events/2026/formal-commons/)

# How the Formal Commons works

{image "static/images/fc-workflow.svg"}[How the Formal Commons works]

# Governance

:::::hstack
::::vstack
*Mathlib has the Mathlib Initiative*

Since July 2025, a funded nonprofit initiative has supported Mathlib with review, infrastructure, documentation, and community work.
::::

::::vstack
*Formal Commons will use the same model*

A funded organization can sustain the library, engineering, infrastructure, and outreach. Field workshops bring in specialists from across mathematics.
::::
:::::

:::footer
[Mathlib Initiative](https://mathlib-initiative.org/) · [Formal Commons workshop](https://icarm.io/events/2026/formal-commons/)
:::

# It has already started

{image "static/images/fc-pilots.svg"}[It has already started]

:::class "big-result"
Formal Commons draws on the work of both projects.
:::

# The long term

- *Community ownership.* Mathematicians govern a library open to everyone.
- *Sustained support.* A funded organization maintains and supports the project.
- *Continuous maintenance.* Keep pace with Lean and Mathlib releases and improve definitions as the library grows.
- *Current mathematics.* Make it possible for researchers to add new results as they work.

:::class "big-result"
A comprehensive library mathematicians own and can build on.
:::

# The [PDE roadmap](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/PDE), formalized in Tau Ceti

%%%
state := "dense"
%%%

* *Function spaces:* [$`W^{k,p}` for every $`p`](https://taucetiproject.org/docs/TauCeti/Analysis/Sobolev/Wkp/Basic.html#TauCeti.Wkp), [Bessel potential spaces](https://taucetiproject.org/docs/TauCeti/Analysis/Sobolev/BesselPotential/Basic.html#MeasureTheory.Lp.memSobolev_natCast_iff_exists_wkp_value_eq), the [Sobolev](https://taucetiproject.org/docs/TauCeti/Analysis/Sobolev/LipschitzDomain/Wkp/Embedding.html#TauCeti.Wkp.exists_sobolevEmbeddingL_of_isLipschitzDomainWith) and [Trudinger](https://taucetiproject.org/docs/TauCeti/Analysis/Sobolev/Trudinger.html#TauCeti.W1p.setLIntegral_exp_abs_value_div_rpow_le) embeddings; [trace](https://taucetiproject.org/docs/TauCeti/Analysis/Sobolev/LipschitzDomain/Trace/Frontier.html#TauCeti.W1p.frontierTrace), [extension](https://taucetiproject.org/docs/TauCeti/Analysis/Sobolev/LipschitzDomain/GlobalExtension.html#TauCeti.W1p.exists_extensionL_of_isLipschitzDomainWith), [Rellich](https://taucetiproject.org/docs/TauCeti/Analysis/Sobolev/LipschitzDomain/RellichKondrachov.html#TauCeti.W1p.isCompactOperator_value_of_isLipschitzDomain) and [Poincaré](https://taucetiproject.org/docs/TauCeti/Analysis/Sobolev/LipschitzDomain/RellichKondrachov.html#TauCeti.W1p.exists_eLpNorm_value_sub_setAverage_le_of_isLipschitzDomain) on Lipschitz domains; [Hölder](https://taucetiproject.org/docs/TauCeti/Analysis/Holder/OpenSet/Basic.html#TauCeti.CkHolderSpaceOn) and [Campanato](https://taucetiproject.org/docs/TauCeti/Analysis/Sobolev/LipschitzDomain/MeasureDensity.html#Set.IsLipschitzDomain.exists_holderOnWith_ae_eq_iff_campanatoSeminormPow_ne_top) spaces.
* *Harmonic analysis:* [maximal functions](https://taucetiproject.org/docs/TauCeti/MeasureTheory/Integral/MaximalFunction.html#TauCeti.eLpNorm_maximalFunction_le) and [Fefferman–Stein](https://taucetiproject.org/docs/TauCeti/MeasureTheory/Integral/MaximalFunction/VectorValued.html#TauCeti.lintegral_rpow_tsum_maximalFunction_rpow_le_of_lt_exponent), [Riesz–Thorin](https://taucetiproject.org/docs/TauCeti/MeasureTheory/Integral/RieszThorin.html#TauCeti.eLpNorm_le_rpow_mul_rpow_mul_eLpNorm), [Calderón–Zygmund](https://taucetiproject.org/docs/TauCeti/MeasureTheory/Integral/CalderonZygmund/InnerProductSpace.html#ContinuousLinearMap.exists_eLpNorm_le_of_norm_sub_le_mul_rpow), [Mihlin–Hörmander](https://taucetiproject.org/docs/TauCeti/Analysis/Fourier/MihlinHormander.html#TauCeti.exists_fourierMultiplierCLM_eq_and_norm_le_of_norm_iteratedFDeriv_le), [John–Nirenberg](https://taucetiproject.org/docs/TauCeti/MeasureTheory/Integral/JohnNirenberg.html#TauCeti.measure_lt_norm_sub_setAverage_le), [Coifman–Rochberg–Weiss](https://taucetiproject.org/docs/TauCeti/MeasureTheory/Integral/CalderonZygmund/Commutator.html#TauCeti.exists_continuousLinearMap_apply_ae_eq_smul_sub_of_norm_sub_le_mul_rpow).
* *Maximum principles and potential theory:* [Alexandrov–Bakelman–Pucci](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/MaximumPrinciple/AleksandrovBakelmanPucci/Sobolev.html#TauCeti.PDE.le_add_mul_eLpNorm_negPart_div_det_rpow_of_wkp), [sharp Harnack](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Harnack/PoissonKernel.html#InnerProductSpace.HarmonicOnNhd.le_add_div_sub_pow_mul_of_nonneg), [Green's functions](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/GreenFunction/Ball.html#TauCeti.ballGreenKernel) and [Poisson integrals](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/PoissonIntegral/Ball.html#TauCeti.ballPoissonIntegral), [Perron's method](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Perron/WeakBarrier.html#TauCeti.exists_harmonicOnNhd_continuousOn_closure_eqOn_frontier_of_isWeakBarrier).
* *Energy methods:* [Gårding](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/EnergyForm/Garding.html#TauCeti.PDE.UniformlyEllipticOn.garding_energyFormH1_self), [the Fredholm alternative](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/FredholmAlternative.html#TauCeti.PDE.UniformlyEllipticOn.exists_forall_energyFormH1_eq_iff), [Dirichlet](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/DirichletProblem.html#TauCeti.PDE.existsUnique_sub_mem_w1p0Submodule_forall_energyFormH1_eq), [Neumann](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Neumann/Solvability.html#TauCeti.PDE.exists_forall_energyFormH1_eq_setIntegral_add_frontierTrace_iff) and [mixed](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/MixedProblem.html#TauCeti.PDE.IsUniformlyEllipticAE.existsUnique_sub_mem_w1pVanishingOnSubmodule_forall_energyFormH1_eq_setIntegral_add_setIntegral) problems and [their spectra](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Spectrum/MinMax.html#TauCeti.PDE.exists_hilbertBasis_dirichletEigenvalue).
* *Elliptic regularity:* [De Giorgi–Nash–Moser](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Regularity/HolderContinuity.html#TauCeti.PDE.exists_holderOnWith_preciseRepresentative), [Meyers](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Regularity/InverseCoercive/Meyers.html#TauCeti.PDE.IsUniformlyEllipticAE.exists_memLp_gradient_divergence), [Krylov–Safonov](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Regularity/KrylovSafonov/Sobolev.html#TauCeti.PDE.exists_preciseRepresentative_le_mul_add_of_sum_mul_iteratedGradient_eq), [global $`C^{2,\alpha}` Schauder theory](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Regularity/Hessian/Schauder/Solvability.html#TauCeti.CkHolderSpaceOn.isInvertible_nonDivergenceOperatorL_comp_subtypeL), [$`W^{2,p}` theory with VMO coefficients](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Regularity/Hessian/Dirichlet/VanishingMeanOscillation.html#TauCeti.PDE.existsUnique_firstOrder_mem_w1p0Submodule_and_traceCLM_comp_add_inner_add_mul_eq_of_memVMO).
* *Parabolic equations:* [Lions](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Parabolic/Existence.html#TauCeti.exists_hasWeakLineDerivOn_gelfandDual) and [Galerkin](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Parabolic/Galerkin/Dirichlet.html#TauCeti.PDE.exists_galerkinSolution_and_tendsto_integral_norm_sub_sq_and_tendstoUniformlyOn_energyFormH1) existence, [the heat semigroup](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/HeatKernel/Semigroup.html#TauCeti.heatSemigroup), [parabolic Hölder spaces](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Parabolic/Holder/Iterated/Basic.html#TauCeti.ParabolicCkHolderSpace), [well-posedness at every order of regularity](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Parabolic/Holder/Iterated/Solvability.html#TauCeti.ParabolicCkHolderSpace.euclideanInitialDataCLE).
* *[Besov spaces](https://taucetiproject.org/docs/TauCeti/Analysis/FunctionalSpaces/BesovSpace/Basic.html#TauCeti.BesovSpace) and [paraproducts](https://taucetiproject.org/docs/TauCeti/Analysis/FunctionalSpaces/BesovSpace/Paraproduct/Estimate.html#TauCeti.BesovSpace.paraproductLpCLM),* on $`\mathbb{R}^n` and [on the torus](https://taucetiproject.org/docs/TauCeti/Analysis/FunctionalSpaces/BesovSpace/Torus.html#TauCeti.UnitAddTorus.BesovSpace).
* *Strichartz estimates* for the [Schrödinger](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Schrodinger/TimeRescaling.html#TauCeti.exists_eLpNorm_eLpNorm_phasePropagator_smul_laplacianSymbol_sub_integral_le) and [wave](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Wave/Sobolev/Seminorm.html#TauCeti.exists_eLpNorm_eLpNorm_waveCosPropagator_add_waveSinPropagator_le_eHomogeneousSobolevNorm) equations, including the [Keel–Tao endpoint](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Strichartz/Endpoint.html#TauCeti.exists_enorm_integral_adjoint_le_of_endpoint), and [Knapp's example](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Wave/Knapp.html#TauCeti.waveAdmissible_of_eLpNorm_eLpNorm_halfWavePropagator_le) showing sharpness.
* *Quasilinear equations:* [existence](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Quasilinear/Existence.html#TauCeti.PDE.exists_sub_mem_w1p0Submodule_forall_energyFormH1_quasilinear_eq), and [$`C^{2,\alpha}` regularity](https://taucetiproject.org/docs/TauCeti/Analysis/PDE/Quasilinear/GlobalSecondDerivatives.html#TauCeti.PDE.exists_mem_vanishingOnFrontierSubmodule_value_ae_eq_extend_of_quasilinear_eq) of weak solutions.

# PDEs roadmaps Tau Ceti is working on

%%%
state := "dense"
%%%

* *Function spaces and operators:* {class "rm-planned"}[[Sobolev differential forms](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/SobolevDifferentialForms)], {class "rm-formalized"}[[Sobolev maps between manifolds](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/SobolevMapsBetweenManifolds/STATUS.md)], {class "rm-formalized"}[[polynomial approximation in Sobolev spaces](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/SobolevPolynomialApproximation/STATUS.md)], {class "rm-formalized"}[[pseudodifferential operators](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/PseudodifferentialOperators/STATUS.md)], {class "rm-planned"}[[harmonic analysis for dispersive equations](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/DispersiveHarmonicAnalysis)]
* *Dispersive equations:* {class "rm-planned"}[[nonlinear Schrödinger](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/NonlinearSchrodingerEquations)], {class "rm-planned"}[[semilinear wave and Klein–Gordon](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/SemilinearWaveEquations)], {class "rm-planned"}[[solitary waves and blow-up](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/SolitaryWavesAndBlowUp)], {class "rm-planned"}[[scattering for critical dispersive equations](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/CriticalDispersiveScattering)], {class "rm-planned"}[[Fourier restriction spaces and KdV](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/FourierRestrictionSpacesAndKdV)]
* *Fluids and kinetic theory:* {class "rm-formalized"}[[incompressible fluids](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/IncompressibleFluids/STATUS.md)], {class "rm-planned"}[[compressible Euler](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/CompressibleEulerEquations)], {class "rm-planned"}[[acoustical geometry for compressible Euler](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/CompressibleEulerEquationsPartII)], {class "rm-formalized"}[[Stokes flow](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/StokesReciprocity/STATUS.md)], {class "rm-formalized"}[[hard-sphere dynamics and kinetic limits](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/HardSphereDynamicsAndKineticLimits/STATUS.md)]
* *Hyperbolic and first-order equations:* {class "rm-formalized"}[[symmetric hyperbolic systems](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/SymmetricHyperbolicSystems/STATUS.md)], {class "rm-planned"}[[Hamilton–Jacobi equations and conservation laws](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/HamiltonJacobiAndConservationLaws)], {class "rm-planned"}[[optimal control and Hamilton–Jacobi](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/OptimalControlAndHamiltonJacobi)], {class "rm-planned"}[[the heat equation on the line and Widder's theorems](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/HeatEquationOnTheLineAndWidder)]
* *Geometric analysis:* {class "rm-formalized"}[[Ricci flow and sphere theorems](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/RicciFlow/STATUS.md)], {class "rm-planned"}[[Poincaré via Ricci flow with surgery](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/Poincare3D)], {class "rm-formalized"}[[the Yamabe problem](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/Yamabe/STATUS.md)], {class "rm-formalized"}[[complex Hessian equations](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/ComplexHessianEquations/STATUS.md)], {class "rm-planned"}[[Yang–Mills and the caloric gauge](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/YangMillsConnectionsAndCaloricGauge)], {class "rm-formalized"}[[the Atiyah–Singer index theorem](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/IndexTheory/STATUS.md)], {class "rm-formalized"}[[optimal transport](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/OptimalTransport/STATUS.md)]
* *Numerical analysis:* {class "rm-formalized"}[[Galerkin methods and finite elements](https://github.com/TauCetiProject/TauCetiRoadmap/blob/main/TauCetiRoadmap/GalerkinMethodsAndLagrangeFiniteElements/STATUS.md)], {class "rm-planned"}[[mixed and nonconforming finite elements](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/MixedAndNonconformingFiniteElements)], {class "rm-planned"}[[adaptive finite elements](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/EigenvalueApproximationAndAdaptiveFiniteElements)], {class "rm-planned"}[[parabolic and spectral Galerkin methods](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/ParabolicAndSpectralGalerkinMethods)], {class "rm-planned"}[[finite volume schemes](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/FiniteVolumeSchemesAndHyperbolicSystems)], {class "rm-planned"}[[boundary elements](https://github.com/TauCetiProject/TauCetiRoadmap/tree/main/TauCetiRoadmap/BoundaryIntegralEquationsAndBoundaryElements)]
* *New roadmaps needing review:* {class "rm-planned"}[[geometric wave equations](https://github.com/TauCetiProject/TauCetiRoadmap/pull/4399)], {class "rm-planned"}[[integrable dispersive equations](https://github.com/TauCetiProject/TauCetiRoadmap/pull/4346)], {class "rm-planned"}[[variational inequalities](https://github.com/TauCetiProject/TauCetiRoadmap/pull/4670)], {class "rm-planned"}[[the classical calculus of variations](https://github.com/TauCetiProject/TauCetiRoadmap/pull/3557)], {class "rm-planned"}[[the Lane–Emden equation](https://github.com/TauCetiProject/TauCetiRoadmap/pull/2948)], {class "rm-planned"}[[swimmers in shear flow](https://github.com/TauCetiProject/TauCetiRoadmap/pull/3397)]
* ... and your new roadmap goes here!

:::footer
{class "rm-formalized"}[Green]: at least half of the roadmap formalized. {class "rm-planned"}[Rust]: mostly still roadmap.
:::

# What you can do now

:::class "big-result"
Support library building in formal mathematics.
:::

- *Give library work credit* when you hire, review, or advise.
- *Bring your field* to a workshop and help map its major sources, results, and constructions.
- *Check the mathematics* in Lean definitions and theorem statements in your area.
- *Meet the community* at workshops and on [Lean Zulip](https://leanprover.zulipchat.com/), and the [PDEs at SLMath channel](https://leanprover.zulipchat.com/#narrow/channel/650757-PDEs-at-SLMath-2026).

:::class "key-box"
This takes coordination among researchers, institutes, companies, and funders.
:::

# Thank you

%%%
state := "title"
%%%

[Explore Tau Ceti](https://taucetiproject.org/) · [Contribute](https://taucetiproject.org/contribute.html)

See also
* Adam Topaz’s talk [Building the Formal Commons](https://formal-commons-talk.pages.dev/)
* Jane Shi’s talk [Bridging the LMFDB and Lean](https://taucetiproject.org/blog/2026-12-06-jane-shis-slides-from-the-fields-institute/)
* I'm talking again tomorrow at the [SF Lean Meetup](https://luma.com/80dyt63h?lm_source=embed)

:::class "event"
This slide deck was built in Verso: [kim-em/SF-Lean-Meetup-20261208](https://github.com/kim-em/SF-Lean-Meetup-20261208)
:::

# References

%%%
state := "references"
%%%

:::::hstack
::::vstack
1. OpenAI: [GPT-f in Lean](https://github.com/jesse-michael-han/lean-gptf)
2. OpenAI: [Solving (some) formal math olympiad problems](https://openai.com/index/formal-math/)
3. Wu, Y., Jiang, A.Q., Li, W., Rabe, M.N., Staats, C., Jamnik, M., Szegedy, C.: [Autoformalization with large language models](https://arxiv.org/abs/2205.12615)
4. Morrison, K.: [Sagredo](https://www.youtube.com/watch?v=CEwRMT0GpKo)
5. Google DeepMind: [AI achieves silver-medal standard solving International Mathematical Olympiad problems](https://deepmind.google/blog/ai-solves-imo-problems-at-silver-medal-level/)
6. Morph Labs: [De Bruijn’s abc result](https://github.com/ghostofpokemon/lean-abc-true-almost-always)
7. Harmonic: [Aristotle’s IMO 2025 solutions](https://github.com/harmonic-ai/IMO2025)
8. Math Inc.: [Introducing Gauss](https://www.math.inc/gauss)
9. Math Inc.: [Sphere packing in dimension 8](https://github.com/math-inc/Sphere-Packing-Lean)
10. Buzzard, K.: [Human mathematicians are being outcounterexampled](https://xenaproject.wordpress.com/2026/07/20/human-mathematicians-are-being-outcounterexampled/)
11. [PutnamBench leaderboard](https://trishullab.github.io/PutnamBench/leaderboard)
12. Anthropic: [Formalizing Fermat’s Last Theorem](https://www.anthropic.com/research/formalizing-fermats-last-theorem)
13. Axiom: [Formalizing the Enormous Theorem](https://axiommath.ai/research/the-enormous-theorem-formalized/)
::::

::::vstack
14. Axiom: [The Stacks Project formalized](https://axiommath.ai/research/the-stacks-project-formalized/)
15. Alpöge, L.: [RH and Dirichlet GRH](https://alpo.ge/remark.pdf)
16. Anthropic: [VP ≠ VNP](https://github.com/anthropics/formal-math/tree/vp-vnp/vp-vnp)
17. OpenAI: [Matrix multiplication exponent ω = 9/4](https://github.com/openai/math/blob/main/lean/docs/107.md)
18. Google DeepMind: [Formal Papers](https://github.com/google-deepmind/formal-papers)
19. OpenAI: [¬SPC₄](https://github.com/openai/math/blob/main/lean/docs/381.md)
20. The mathlib Community: [The Lean mathematical library](https://mathlib.org/). CPP 2020
21. The Tau Ceti Project: [Tau Ceti](https://taucetiproject.org/)
22. Mathlib Initiative: [Formal Frontier](https://github.com/FormalFrontier)
23. Degenne, R., Morrison, K.: [lean-quality-indicators](https://github.com/RemyDegenne/lean-quality-indicators)
24. Avigad, J., Buzzard, K., Commelin, J., Degenne, R., Morrison, K., Nash, O., Topaz, A.: [How to formalize all of mathematics](https://xenaproject.wordpress.com/2026/10/16/how-to-formalize-all-of-mathematics/)
25. ICARM: [Formal Commons workshop](https://icarm.io/events/2026/formal-commons/)
26. Topaz, A.: [Building the Formal Commons](https://formal-commons-talk.pages.dev/). 29 October 2026
27. Shi, J.: [Bridging the LMFDB and Lean & auto-formalization via Tau Ceti](https://taucetiproject.org/blog/2026-12-06-jane-shis-slides-from-the-fields-institute/). Fields Institute, 16 November 2026
::::
:::::
