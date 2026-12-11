module

public import Mathlib.NumberTheory.Height.NumberField
public import Mathlib.MeasureTheory.Measure.Lebesgue.Complex
public import Mathlib.Analysis.Complex.Exponential

/-! # Metric simultaneous approximation on the exponential graph

Theorem 1 (`thm:main`) of *Metric Simultaneous Approximation on the
Exponential Graph*, by Quanyu Tang, Lei Wu, and Shenhao Xu. This module gives
Comparator the statement in terms of Mathlib's absolute logarithmic Weil
height, its Lebesgue measures, and the supremum norm on finite tuples.
-/

@[expose] public section

namespace ExponentialGraph

/-- The two coordinate blocks of the exponential graph. -/
abbrev Vars (n : ℕ) := Fin n ⊕ Fin n

/-- Complex algebraic tuples, in the given embedding. -/
abbrev AlgebraicTuple (n : ℕ) := Vars n → {z : ℂ // IsIntegral ℚ z}

/-- Degree of the joint field over the rationals. -/
noncomputable def tupleDegree {n : ℕ} (γ : AlgebraicTuple n) : ℕ :=
  Module.finrank ℚ (IntermediateField.adjoin ℚ (Set.range fun j ↦ (γ j : ℂ)))

/-- Maximum of the absolute logarithmic Weil heights. -/
noncomputable def maxHeight {n : ℕ} (γ : AlgebraicTuple n) : ℝ :=
  ⨆ j, NumberField.absLogHeight₁ (γ j : ℂ)

/-- The exponential graph with the given coordinate order. -/
noncomputable def graph {n : ℕ} (x : Fin n → ℂ) : Vars n → ℂ :=
  Sum.elim x (fun j ↦ Complex.exp (x j))

/-- The supremum norm of the difference in the two blocks. -/
noncomputable def graphError {n : ℕ} (x : Fin n → ℂ) (γ : AlgebraicTuple n) : ℝ :=
  ‖graph x - fun j ↦ (γ j : ℂ)‖

open MeasureTheory

/-- A single positive constant depending on the dimension works over both
`ℝ` and `ℂ`. Almost every point in each space has an integer threshold that
works for every complex algebraic approximant and every admissible real scale. -/
theorem metric_simultaneous_approximation (n : ℕ) (hn : 0 < n) :
    ∃ c : ℝ, 0 < c ∧
      (∀ᵐ x : Fin n → ℝ ∂volume, ∃ M₀ : ℕ, 1 ≤ M₀ ∧
        ∀ (γ : AlgebraicTuple n) (μ : ℝ),
          max (M₀ : ℝ) (max (tupleDegree γ : ℝ) ((tupleDegree γ : ℝ) * maxHeight γ)) ≤ μ →
          Real.exp (-c * (tupleDegree γ : ℝ) ^ (1 / (2 * (n : ℝ))) * μ) ≤
            graphError (fun i ↦ (x i : ℂ)) γ) ∧
      (∀ᵐ x : Fin n → ℂ ∂volume, ∃ M₀ : ℕ, 1 ≤ M₀ ∧
        ∀ (γ : AlgebraicTuple n) (μ : ℝ),
          max (M₀ : ℝ) (max (tupleDegree γ : ℝ) ((tupleDegree γ : ℝ) * maxHeight γ)) ≤ μ →
          Real.exp (-c * (tupleDegree γ : ℝ) ^ (1 / (2 * (n : ℝ))) * μ) ≤ graphError x γ) := by
  sorry

end ExponentialGraph
