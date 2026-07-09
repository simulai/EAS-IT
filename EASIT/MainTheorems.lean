/-
# EAS-IT Main Theorems

This file states the four main theorems of the EAS-IT framework.

1. **Theorem 1 (Finite-State Emergence)**
2. **Theorem 2 (Trajectory Classification Algorithm)**
3. **Theorem 3 (Convergence Time)**
4. **Theorem 4 (Decidability Boundary)**
-/

import EASIT.Basic
import EASIT.InformationTheory
import EASIT.Dynamics
import EASIT.Partition
import EASIT.Lemmas

namespace EASIT

open EASIT

/-! ## Theorem 1: Finite-State Emergence

If a cognitive system satisfies A1' (rate-distortion) and A2 (α-decay),
then F is ε-effective finite-state with:
  K ≤ (C_S / ε)^d · poly(1 / (1 - α))

Proof: Combines Lemmas 1, 2, 3. -/

/-- **Theorem 1 (Finite-State Emergence)**: A rate-distortion constrained
    cognitive system with α-information decay is ε-effective finite-state.
    K ≤ (C_S / ε)^d · poly(1 / (1 - α)) -/
theorem theorem1_finite_state_emergence {E R X : Type} [RepresentationSpace R]
  (sys : CognitiveSystem R X) (env : Environment X)
  (rd : RateDistortionAxiom E R)
  [dec : InformationDecay R X sys env]
  (ε : Real) (hε : (0 : Real) < ε) (d : Nat) (hd : (0 : Nat) < d) :
  ∃ K_bound : Nat,
    (Real.ofNat K_bound : Real) ≤ partitionSizeBound rd.C_S ε dec.decay.alpha d ∧
    IsEffectiveFiniteStateWithBound sys ε K_bound := by
  exact lemma3_effective_finite_state sys env rd ε hε d hd

/-! ## Theorem 2: Trajectory Classification Algorithm

Exists algorithm A with complexity O((C_S/ε)^{2d} · poly(1/(1-α)))

Proof: Combines Lemmas 3, 4, 5. -/

/-- **Theorem 2 (Trajectory Classification Algorithm)**: Polynomial-time
    trajectory classification with complexity
    O((C_S/ε)^{2d} · poly(1/(1-α)))

    Proof: From Lemma 5 (completeness) + DecidableEq of ClassificationResult
    (soundness follows by contraposition). -/
theorem theorem2_trajectory_classification {E R X : Type} [RepresentationSpace R]
  (sys : CognitiveSystem R X) (env : Environment X)
  (rd : RateDistortionAxiom E R)
  [dec : InformationDecay R X sys env]
  (ε : Real) (hε : (0 : Real) < ε) (d : Nat) (hd : (0 : Nat) < d) :
  ∃ (classify : TrajectorySegment R → TrajectorySegment R → ClassificationResult),
    (∀ seg₁ seg₂ : TrajectorySegment R,
      TrajectoryEpsIndistinguishable seg₁ seg₂ ε →
      classify seg₁ seg₂ = ClassificationResult.equivalent) ∧
    (∀ seg₁ seg₂ : TrajectorySegment R,
      classify seg₁ seg₂ = ClassificationResult.distinguishable →
      ¬ TrajectoryEpsIndistinguishable seg₁ seg₂ ε) ∧
    ∃ C : Real, (0 : Real) < C ∧
    classificationComplexity rd.C_S ε dec.decay.alpha d ≤
      C * (rd.C_S / ε) ^ (2 * d) / ((1 : Real) - dec.decay.alpha) := by
  obtain ⟨classify, h_complete, C, hC, h_complexity⟩ :=
    lemma5_algorithm sys env rd ε hε d hd
  refine ⟨classify, h_complete, ?_, C, hC, h_complexity⟩
  intro seg₁ seg₂ h_dist h_indist
  have h_eq : classify seg₁ seg₂ = ClassificationResult.equivalent :=
    h_complete seg₁ seg₂ h_indist
  have neq : ClassificationResult.equivalent ≠ ClassificationResult.distinguishable := by
    intro h; cases h
  exact neq (Eq.trans h_eq.symm h_dist)

/-! ## Theorem 3: Convergence Time

T* = O(log(1/ε) / (1 - α))

Proof: Direct application of Lemma 4. -/

/-- **Theorem 3 (Convergence Time)**: The convergence time is bounded by
    T* = O(log(1/ε) / (1 - α)) -/
theorem theorem3_convergence_time {E R X : Type} [RepresentationSpace R]
  (sys : CognitiveSystem R X) (env : Environment X)
  (rd : RateDistortionAxiom E R)
  [dec : InformationDecay R X sys env]
  (ε : Real) (hε : (0 : Real) < ε)
  (hH : (0 : Real) < initialEntropy sys env) :
  ∃ C : Real, (0 : Real) < C ∧
  ∀ t : Nat,
    (Real.ofNat t : Real) ≥ C * Real.log ((1 : Real) / ε) / ((1 : Real) - dec.decay.alpha) →
    orbitalInfo sys env t ≤ ε := by
  exact lemma4_convergence_time sys env ε hε hH

/-! ## Theorem 4: Decidability Boundary

Decidable ↔ α < 1 (information decay holds) -/

/-- **Theorem 4 (Sufficiency)**: Information decay implies decidability. -/
theorem theorem4_decidable_if_decay {E R X : Type} [RepresentationSpace R]
  (sys : CognitiveSystem R X) (env : Environment X)
  (rd : RateDistortionAxiom E R)
  [dec : InformationDecay R X sys env]
  (ε : Real) (hε : (0 : Real) < ε) :
  HasDecidableTrajectoryClassification sys env ε := by
  exact lemma6_sufficiency sys env rd ε hε

/-- No information decay: for every α ∈ (0,1), the decay condition fails. -/
def NoInformationDecay {R X : Type}
  (sys : CognitiveSystem R X) (env : Environment X) : Prop :=
  ∀ α : Real, (0 : Real) < α → α < (1 : Real) →
    ∀ dec : DecayParam, dec.alpha = α →
      ¬ ∃ inst : @InformationDecay R X sys env, True

/-- **Theorem 4 (Necessity)**: Decidability implies information decay.

    Proof: From Lemma 6 (necessity), decidable classification implies
    ∃ α ∈ (0,1) with InformationDecay instance. This contradicts
    NoInformationDecay which asserts no such α exists. -/
theorem theorem4_decay_if_decidable {R X : Type} [RepresentationSpace R]
  (sys : CognitiveSystem R X) (env : Environment X)
  (ε : Real) (hε : (0 : Real) < ε)
  (hdec : HasDecidableTrajectoryClassification sys env ε) :
  ¬ NoInformationDecay sys env := by
  intro hNoDecay
  obtain ⟨α, dec_param, hα_pos, hα_lt, hα_eq, ⟨inst, _⟩⟩ :=
    lemma6_necessity sys env ε hε hdec
  have h := hNoDecay α hα_pos hα_lt dec_param hα_eq
  exact h ⟨inst, True.intro⟩

/-- **Theorem 4 (Combined)**: The full decidability boundary theorem.
    Trajectory classification is decidable ⟺ information decay holds. -/
theorem theorem4_decidability_boundary {E R X : Type} [RepresentationSpace R]
  (sys : CognitiveSystem R X) (env : Environment X)
  (rd : RateDistortionAxiom E R)
  (ε : Real) (hε : (0 : Real) < ε) :
  (∃ dec : DecayParam, ∃ inst : @InformationDecay R X sys env, True) ↔
    HasDecidableTrajectoryClassification sys env ε := by
  constructor
  · intro ⟨dec_param, ⟨inst, _⟩⟩
    haveI : @InformationDecay R X sys env := inst
    exact lemma6_sufficiency sys env rd ε hε
  · intro hdec
    have h := lemma6_necessity sys env ε hε hdec
    obtain ⟨α, dec, hα_pos, hα_lt, hα_eq, h_inst⟩ := h
    exact ⟨dec, h_inst⟩

/-! ## Summary: The EAS-IT Main Result

  A1' (Rate-Distortion) + A2 (α-Decay)
    ⟹ Effective Finite-State (Theorem 1)
    ⟹ Decidable Classification (Theorems 2, 4)
    ⟹ Bounded Convergence (Theorem 3)

Boundary: α < 1 → decidable; α = 1 → undecidable.
-/

end EASIT
