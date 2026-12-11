**Quanyu Tang, Lei Wu, and Shenhao Xu** are the authors of *A metric conjecture of Waldschmidt on the exponential graph* and its Lean formalization. Doubao and Codex assisted with the formalization.

## Main theorem

Let $`n`$ be a positive integer. For a real or complex tuple $`x`$, write

```math
\Phi(x)=(x_1,\ldots,x_n,e^{x_1},\ldots,e^{x_n}).
```

For an algebraic tuple $`\gamma\in\overline{\mathbb{Q}}^{\,2n}`$, let $`d(\gamma)=[\mathbb{Q}(\gamma_1,\ldots,\gamma_{2n}):\mathbb{Q}]`$ be its joint field degree. Write $`h_{\max}(\gamma)=\max_j h(\gamma_j)`$, where $`h`$ is the absolute logarithmic Weil height.

There exists a positive constant $`c_n`$ with the following property for both $`\mathbb{F}=\mathbb{R}`$ and $`\mathbb{F}=\mathbb{C}`$. For Lebesgue-almost every $`x\in\mathbb{F}^n`$ there is an integer $`M_0(x)\ge 1`$ such that, for every algebraic tuple $`\gamma`$ as above and every real $`\mu`$ satisfying

```math
\mu \ge \max\bigl\{M_0(x),\, d(\gamma),\, d(\gamma) h_{\max}(\gamma)\bigr\},
```

one has the supremum-norm bound

```math
\lVert\Phi(x)-\gamma\rVert_\infty \ge \exp\!\bigl(-c_n\,d(\gamma)^{1/(2n)}\,\mu\bigr).
```

In the real case the coordinates of $`x`$ are embedded in the complex numbers, and the approximants still range over all complex algebraic tuples.

## Statement and proof

After `import ExponentialGraph`, the declaration `ExponentialGraph.metric_simultaneous_approximation` gives Theorem 1 (`thm:main`) of the authors’ manuscript. The two coordinate blocks are indexed by `Fin n ⊕ Fin n`. Integrality over the field of rationals expresses algebraicity, and the norm on this finite function space is the maximum of the complex coordinate norms. [Standalone statement](Challenge.lean) · [Proved theorem](Solution.lean)

The proof takes rectangular boxes of monomials and obtains the tangent-rank bound algebraically. A count of lattice points in an integer box supplies the small auxiliary polynomial used in the manuscript’s Siegel-lemma step. Its nonvanishing derivative is bounded below using the normalized height. [Tangent rank](ExponentialGraph/RelationRank.lean) · [Small integral relation](ExponentialGraph/BoxSmallRelation.lean) · [Auxiliary polynomial](ExponentialGraph/AuxiliaryPolynomial.lean) · [Height normalization](ExponentialGraph/HeightExtension.lean)

Real-coordinate slices give the real sublevel estimate at zero imaginary part. Integrating the slice estimate over the imaginary coordinates gives the complex one. Summability and Borel–Cantelli give an integer threshold, and rounding up gives the bound for every admissible real parameter. The manuscript deduces Waldschmidt’s Conjecture 5.3 from Theorem 1 by monotonicity in the degree. [Slice estimates](ExponentialGraph/CubeSections.lean) · [Exceptional sets](ExponentialGraph/Exceptional.lean) · [Integer-to-real bound](ExponentialGraph/Rounding.lean)

## Verification

`Challenge.lean` states the theorem against Mathlib and has one deliberate `sorry` for Comparator. `Solution.lean` supplies the proof. Its full axiom list is `propext`, `Classical.choice`, and `Quot.sound`.

```sh
python3 verification/check-layout.py
lake exe cache get
lake build
lake env lean verification/Axioms.lean
```

On Linux with bubblewrap installed, `bash verification/comparator.sh` compares Challenge and Solution using Lean’s kernel, NanoDa, and con-ron. GitHub Actions runs these checks on pushes to `main`. [Verification workflow](.github/workflows/ci.yml)

Palomar reads the project authors and automation credits from `formalization.yaml`. The submission form takes the full 40-character commit SHA of the public repository. [Project metadata](formalization.yaml) · [Submission guide](https://palomar-registry.org/how-to-submit)

The repository follows the Palomar starter, with workflow guidance from LeanAutoformalizationSkills and layout inspiration from the Pólya formalization. [Palomar starter](https://github.com/PalomarRegistry/PalomarTemplate) · [LeanAutoformalizationSkills](https://github.com/scottnarmstrong/LeanAutoformalizationSkills) · [Pólya formalization](https://github.com/QuanyuTang/polya-dirichlet-simply-connected-formalization-Palomar-version)

The Apache-2.0 license covers the Lean project files. The source manuscript is identified in the project metadata. [License](LICENSE)
