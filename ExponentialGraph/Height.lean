module

public import ExponentialGraph.TupleField
import Mathlib.Tactic

/-! # The height in the statement and the simple-field formula -/

public section

namespace ExponentialGraph
open IntermediateField
open scoped NumberField

/-- The height appearing in the statement is exactly the unnormalized logarithmic
height of the generator in `ℚ(z)`, divided by the degree of `ℚ(z)`. -/
theorem absLogHeight_eq_simple (z : {z : ℂ // IsIntegral ℚ z}) :
    letI : FiniteDimensional ℚ ℚ⟮(z : ℂ)⟯ := adjoin.finiteDimensional z.property
    letI : NumberField ℚ⟮(z : ℂ)⟯ := {}
    NumberField.absLogHeight₁ (z : ℂ) =
      Height.logHeight₁ (AdjoinSimple.gen ℚ (z : ℂ)) / (Module.finrank ℚ ℚ⟮(z : ℂ)⟯ : ℝ) := by
  letI : FiniteDimensional ℚ ℚ⟮(z : ℂ)⟯ := adjoin.finiteDimensional z.property
  letI : NumberField ℚ⟮(z : ℂ)⟯ := {}
  rw [NumberField.absLogHeight₁, NumberField.absMulHeight₁, dite_eq_left z.property,
    Real.log_rpow (Height.mulHeight₁_pos _), Height.logHeight₁_eq_log_mulHeight₁, div_eq_mul_inv,
    mul_comm]

/-- The maximum of the coordinate heights bounds each coordinate height. -/
theorem absLogHeight_le_maxHeight {n : ℕ} (γ : AlgebraicTuple n) (j : Vars n) :
    NumberField.absLogHeight₁ (γ j : ℂ) ≤ maxHeight γ := by
  exact Finite.le_ciSup_of_le j le_rfl

end ExponentialGraph
