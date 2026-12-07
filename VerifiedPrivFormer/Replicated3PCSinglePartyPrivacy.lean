import Mathlib.Tactic.Ring

namespace VerifiedPrivFormer.Replicated3PCSinglePartyPrivacy

variable {R : Type*} [CommRing R]

/-- Local product share held by party `P0`: the three cross terms that use only shares `(x0, x1)` and `(y0, y1)`. -/
def localProd0 (x0 x1 y0 y1 : R) : R := x0 * y0 + x0 * y1 + x1 * y0

/-- Local product share held by party `P1`. -/
def localProd1 (x1 x2 y1 y2 : R) : R := x1 * y1 + x1 * y2 + x2 * y1

/-- Local product share held by party `P2`. -/
def localProd2 (x2 x0 y2 y0 : R) : R := x2 * y2 + x2 * y0 + x0 * y2

/-- The product of two replicated 3-party additive sharings splits into the three local 3-term products (nine monomials in all). -/
theorem replicated_3pc_nine_term_local_partition :
    ∀ x0 x1 x2 y0 y1 y2 : R,
      (x0 + x1 + x2) * (y0 + y1 + y2) =
        localProd0 x0 x1 y0 y1 + localProd1 x1 x2 y1 y2 + localProd2 x2 x0 y2 y0 := by
  intros
  unfold localProd0 localProd1 localProd2
  ring

/-- Party `P0`'s view `(x0, x1)` leaves a unique missing share that reconstructs any target secret `x`. -/
theorem single_party_view_hides_secret_via_missing_third_share_bijection :
    ∀ x x0 x1 : R, x0 + x1 + (x - x0 - x1) = x := by
  intros
  ring

/-- Any third share that reconstructs `x` from `P0`'s view equals the canonical missing share. -/
theorem missing_third_share_unique :
    ∀ x x0 x1 x2 : R, x0 + x1 + x2 = x → x2 = x - x0 - x1 := by
  intro x x0 x1 x2 h
  rw [← h]
  ring

end VerifiedPrivFormer.Replicated3PCSinglePartyPrivacy
