import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.Linarith

namespace VerifiedPrivFormer.ReLUAttentionSimplexBound

def reluQ (x : ℚ) : ℚ := max 0 x

theorem relu_nonneg_all : ∀ x : ℚ, 0 ≤ reluQ x := by
  intro x
  unfold reluQ
  exact le_max_left 0 x

theorem eps_regularized_relu_row_denominator_strictly_positive
    (n : ℕ) (scores : Fin n → ℚ) (eps : ℚ) (hε : 0 < eps) :
    0 < (Finset.univ.sum (fun j => reluQ (scores j))) + eps := by
  have hsum : 0 ≤ Finset.univ.sum (fun j => reluQ (scores j)) :=
    Finset.sum_nonneg (fun j _ => le_max_left 0 (scores j))
  linarith

/-- Each ReLU coordinate is strictly below the ε-regularized row denominator,
so the induced attention weight lies in the open sub-simplex. -/
theorem eps_regularized_relu_coord_strictly_below_denominator
    (n : ℕ) (scores : Fin n → ℚ) (eps : ℚ) (hε : 0 < eps) (i : Fin n) :
    reluQ (scores i) < (Finset.univ.sum (fun j => reluQ (scores j))) + eps := by
  have hnonneg : ∀ j : Fin n, 0 ≤ reluQ (scores j) := fun j => le_max_left 0 (scores j)
  have hi : reluQ (scores i) ≤ Finset.univ.sum (fun j => reluQ (scores j)) :=
    Finset.single_le_sum (fun j _ => hnonneg j) (Finset.mem_univ i)
  linarith

end VerifiedPrivFormer.ReLUAttentionSimplexBound
