module

public import Mathlib.LinearAlgebra.FreeModule.Finite.CardQuotient
public import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Tactic

/-! # Index of the image of a nonsingular integer matrix -/

public section
namespace ExponentialGraph
open Matrix

/-- A square integral matrix with nonzero determinant has image index equal
to the absolute value of its determinant. -/
theorem index_mulVec_range {ι : Type*} [Fintype ι] [DecidableEq ι]
    (A : Matrix ι ι ℤ) (hA : A.det ≠ 0) :
    (LinearMap.range A.toLin').toAddSubgroup.index = A.det.natAbs := by
  classical
  let M : Matrix ι ι ℚ := A.map (Int.castRingHom ℚ)
  have hM : M.det ≠ 0 := by
    rw [show M.det = (A.det : ℚ) from (RingHom.map_det (Int.castRingHom ℚ) A).symm]
    exact_mod_cast hA
  have hInj : Function.Injective A.toLin' := by
    intro x y hxy
    have hq : M.mulVec (fun i ↦ (x i : ℚ)) = M.mulVec (fun i ↦ (y i : ℚ)) := by
      ext i
      have hi := congrFun hxy i
      change A.mulVec x i = A.mulVec y i at hi
      have hm (z : ι → ℤ) : M.mulVec (fun i ↦ (z i : ℚ)) i = ((A.mulVec z i : ℤ) : ℚ) := by
        simp [M, Matrix.mulVec, dotProduct]
      rw [hm, hm, hi]
    have h' := Matrix.mulVec_injective_of_det_ne_zero hM hq
    funext i
    exact_mod_cast congrFun h' i
  let e := LinearEquiv.ofInjective A.toLin' hInj
  let b := (Pi.basisFun ℤ ι).map e
  rw [AddSubgroup.index_eq_natAbs_det (Pi.basisFun ℤ ι) _ b]
  congr 1
  rw [Module.Basis.det_apply]
  congr 1
  ext i j
  change (Pi.basisFun ℤ ι).repr ((b j : LinearMap.range A.toLin') : ι → ℤ) i = A i j
  simp [b, e, Matrix.toLin'_apply, Matrix.mulVec_single]

end ExponentialGraph
