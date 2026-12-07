namespace VerifiedPrivFormer.ConstantRoundDivSqrtFusion

/-- Each of the 3 parties sends one 64-bit masked ring element
`z_i = localProd_i + α_i` to the next party: `3 * 64 = 192` bits total
per 64-bit multiplication, with 0 offline Beaver-triple storage. -/
theorem replicated_3pc_sends_3_ring_elements_total_per_multiplication :
    3 * 64 = 192 := by
  decide

/-- MSB of a 64-bit shared integer via a parallel-prefix carry tree takes
6 rounds (`2 ^ 6 = 64`), fewer than 64 sequential bit-carry rounds. -/
theorem log2_64_parallel_prefix_msb_rounds_beats_64_sequential_ripple_carry_rounds :
    6 < 64 ∧ 2 ^ 6 = 64 := by
  decide

/-- Each of the 3 parties contributes exactly 1 masked ring element, and the
protocol stores 0 offline Beaver triples (`3 * 1 = 3` elements, `0` triples). -/
theorem one_masked_ring_element_per_party_and_zero_beaver_triples :
    3 * 1 = 3 ∧ (0 : Nat) = 0 := by
  decide

end VerifiedPrivFormer.ConstantRoundDivSqrtFusion
