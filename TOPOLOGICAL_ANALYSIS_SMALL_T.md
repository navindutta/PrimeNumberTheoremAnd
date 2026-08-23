# Topological Analysis of the $|t| \le 3$ Domain in StrongPNT.lean

This document outlines two mathematical and formalization gaps discovered in the current signatures of `small_t_asymptotic_domain` and `small_t_compact_domain` in `StrongPNT.lean`. We are sharing these insights for the project authors' review. To preserve Alex Kontorovich's intended blueprint, we have left the signatures untouched and the `sorry`s exactly as they were in commit 7715064.

## Gap 1: The Asymptotic Domain Extent (`small_t_asymptotic_domain`)

The current signature requires the local residue bound to hold for the entire strip $|t| \le 3$:
```lean
lemma small_t_asymptotic_domain ... :
  ∃ (T0 : ℝ), ∀ (σ t T : ℝ), ... → |t| ≤ 3 → σ = 1 - F / Real.log T → 
    ‖ζ' (σ + t * I) / ζ (σ + t * I)‖ ≤ Real.log T / F + C_res
```

**The Mathematical Issue:**
The bound `‖(s - 1)⁻¹‖ + C_res` relies on the Laurent expansion of $\zeta'/\zeta$ strictly within a small punctured disk around the pole at $s=1$. By requiring this bound for the entire domain $|t| \le 3$, the signature asserts that the asymptotic pole residue dominates the continuous function up to $t=3$, which is analytically false (the residue formula only applies locally near the pole).

**Exploration Insight:**
The $|t| \le 3$ case likely needs to be split into two sub-cases:
1. $|t| < \epsilon/2$: Where the pole's residue bound applies.
2. $\epsilon/2 \le |t| \le 3$: Where the continuous function is bounded by a compact supremum.

## Gap 2: The Non-Constructive Zero-Free Region (`small_t_compact_domain`)

The continuous bound relies on the function being holomorphic on the compact set. 

**The Mathematical Context:**
The internal constant $E$ is bounded by `EinIoo : 0 < E < 1/14`. Since $F = E/3$, this guarantees that the contour $\sigma' = 1 - F / \log T$ is always strictly bounded below by $41/42$ (even for the minimum value $T=3$). Thus, the contour stays extremely far to the right, avoiding all trivial zeros ($s = -2, -4 \dots$) and ensuring the integral $I_3$ is well-defined.

**The Formalization Issue:**
To prove the continuous bound, we must rely on `ZetaNoZerosInBox 3` from `ZetaBounds.lean`. However, this lemma was proven using a **non-constructive** compactness argument (`by_contra`). It yields an existential boundary:
```lean
∃ (σ₂ < 1), ∀ |t| ≤ 3, ∀ σ ≥ σ₂, ζ(σ + it) ≠ 0
```
Because $\sigma_2$ is strictly existential and opaque to the compiler, Lean 4 cannot formally evaluate the inequality $41/42 \ge \sigma_2$. Without this inequality, Lean cannot verify that our integration contour $\sigma = 1 - F/\log T$ actually falls inside the proven zero-free region.

**Exploration Insight:**
To formally close this gap without cheating, the blueprint might require either:
1. Providing a constructive, numerical bound for $\sigma_2$ in `ZetaNoZerosInBox 3` (e.g., explicitly proving there are no zeros for $\sigma \ge 1/2$).
2. Or, a cascading global refactor that introduces $T \ge T_{\text{safe}}$ into the main theorem chain, where $T_{\text{safe}}$ is existentially linked to $\sigma_2$.

## Conclusion
We are leaving the `sorry`s in `small_t_asymptotic_domain` and `small_t_compact_domain` untouched to ensure we do not modify the original author's intent without prior review of these topological nuances.
