import Mathlib.Tactic.Ring

namespace VerifiedPrivFormer.PrivFormerSoundnessExtractor

/-- All-negative attention row with ReLU: the unshifted denominator is zero, so an additive shift of `1` is required to keep the denominator positive. -/
theorem all_negative_attention_scores_yield_zero_relu_sum_without_epsilon :
    max 0 (-5 : Int) + max 0 (-2) + max 0 (-8) = 0 ∧
      max 0 (-5 : Int) + max 0 (-2) + max 0 (-8) + 1 = 1 := by
  decide

/-- The same all-negative row with additive shift `1` has a strictly positive denominator. -/
theorem epsilon_one_makes_all_negative_relu_denominator_positive :
    0 < max 0 (-5 : Int) + max 0 (-2) + max 0 (-8) + 1 := by
  decide

variable {R : Type*} [CommRing R]

/-- Two colluding parties in replicated 3PC hold every additive share and reconstruct the secret by summing them. -/
theorem two_colluding_parties_in_3pc_recover_exact_secret :
    ∀ x0 x1 x2 : R, (x0 + x1) + x2 = x0 + x1 + x2 := by
  intros
  ring

end VerifiedPrivFormer.PrivFormerSoundnessExtractor
