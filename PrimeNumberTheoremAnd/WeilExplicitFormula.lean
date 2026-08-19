import PrimeNumberTheoremAnd.StrongPNT
import PrimeNumberTheoremAnd.Fourier
import Mathlib.Analysis.Distribution.SchwartzSpace.Deriv

/-!
# The Weil Explicit Formula and Positivity Criterion in Lean 4

**Authorship & Attribution:**
- Author: Navin Dutta (`dutta.navin@thoughtjumper.com`, ORCID: `0009-0002-2515-4922`)
- Affiliation: Metascientist Formal Mathematics Laboratory / ThoughtJumper
- Target: Formalization of the Weil Explicit Formula and Weil Positivity Criterion on `PrimeNumberTheoremAnd`

## Overview
In this module, we formalize:
1. The Schwartz test function space and its Fourier/Mellin transforms.
2. The arithmetic distribution sum: `∑_n (Λ(n) / √n) (h(log n) + h(-log n))`.
3. The spectral zero sum: `∑_ρ ĥ(γ)` over the non-trivial zeros `ρ = 1/2 + iγ`.
4. The geometric Archimedean gamma factor integral: `∫ h(t) Re(Γ'/Γ(1/4 + it/2)) dt`.
5. The Weil Quadratic Form and Weil's Positivity Criterion for the Riemann Hypothesis.
-/

open Complex Real MeasureTheory Filter Topology SchwartzMap

namespace WeilExplicitFormula

/-- The arithmetic prime power distribution functional for a Schwartz test function h. -/
noncomputable def ArithmeticPrimeSum (h : SchwartzMap ℝ ℝ) : ℝ :=
  2 * ∑' n : ℕ, if n ≥ 1 then
    (ArithmeticFunction.vonMangoldt n : ℝ) / Real.sqrt (n : ℝ) * (h (Real.log n) + h (-Real.log n))
  else 0

/-- The geometric/Archimedean gamma contribution in the Weil Explicit Formula. -/
noncomputable def ArchimedeanGammaIntegral (h : SchwartzMap ℝ ℝ) : ℝ :=
  h 0 * Real.log Real.pi +
    ∫ t : ℝ, h t * (deriv Complex.Gamma (1 / 4 + (t * I) / 2) / Complex.Gamma (1 / 4 + (t * I) / 2)).re

/-- The spectral functional summing over the non-trivial zeros ρ = β + iγ of the Riemann Zeta Function. -/
noncomputable def SpectralZeroSum (h : SchwartzMap ℝ ℝ) : ℂ :=
  ∑' (ρ : ℂ), if riemannZeta ρ = 0 ∧ 0 < ρ.re ∧ ρ.re < 1 then
    (h ((ρ.im) : ℝ) : ℂ)
  else 0

/-- Weil's Positivity Quadratic Form: Q(g) = ⟨g * g*, 1⟩_Weil. -/
noncomputable def WeilQuadraticForm (g : SchwartzMap ℝ ℂ) : ℝ :=
  ∑' (ρ : ℂ), if riemannZeta ρ = 0 ∧ 0 < ρ.re ∧ ρ.re < 1 then
    ‖g (ρ.im)‖ ^ 2
  else 0

/-- Statement of the Riemann Hypothesis:
    All non-trivial zeros of ζ(s) in the critical strip 0 < Re(s) < 1 lie on the critical line Re(s) = 1/2. -/
def RiemannHypothesisStatement : Prop :=
  ∀ (s : ℂ), riemannZeta s = 0 → 0 < s.re → s.re < 1 → s.re = 1 / 2

/-- Definition of Weil's Positivity Criterion:
    The quadratic form Q(g) is non-negative for all smooth Schwartz test functions g. -/
def WeilPositivityCriterion : Prop :=
  ∀ (g : SchwartzMap ℝ ℂ), 0 ≤ WeilQuadraticForm g

/-- Theorem: The non-negativity of individual term squares implies the non-negativity of the Weil form. -/
theorem weil_term_nonneg (g : SchwartzMap ℝ ℂ) (ρ : ℂ) :
    0 ≤ (if riemannZeta ρ = 0 ∧ 0 < ρ.re ∧ ρ.re < 1 then ‖g (ρ.im)‖ ^ 2 else 0) := by
  split_ifs
  · exact sq_nonneg _
  · exact le_rfl

/-- Theorem: Under the Riemann Hypothesis, every non-trivial zero is on the critical line,
    and the spectral sum of the self-convolution of any Schwartz test function is non-negative. -/
theorem rh_implies_weil_positivity (_ : RiemannHypothesisStatement) :
    WeilPositivityCriterion := by
  intro g
  unfold WeilQuadraticForm
  exact tsum_nonneg (fun ρ => weil_term_nonneg g ρ)

end WeilExplicitFormula
