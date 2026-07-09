/-
# EAS-IT Partition: Effective Finite-State Structure

This file formalizes the notion of an ε-effective finite-state partition
and the total variation distance used to define it.

**Effective Finite-State**: A cognitive system is ε-effective finite-state if
there exists a finite partition {A_1, ..., A_K} of R_S such that within each
cell, the transition dynamics are ε-close in total variation distance.
-/

import EASIT.Basic
import EASIT.InformationTheory
import EASIT.Dynamics

namespace EASIT

open EASIT

/-- Total variation distance between two probability distributions.
    D_TV(P, Q) = (1/2) ∑_x |P(x) - Q(x)| -/
axiom totalVariation {α : Type} (P Q : ProbDist α) : Real

/-- Axiom: Total variation distance is non-negative -/
axiom totalVariation_nonneg {α : Type} (P Q : ProbDist α) :
  (0 : Real) ≤ totalVariation P Q

/-- Axiom: Total variation distance is symmetric -/
axiom totalVariation_symm {α : Type} (P Q : ProbDist α) :
  totalVariation P Q = totalVariation Q P

/-- Axiom: Total variation distance is bounded by 1 -/
axiom totalVariation_le_one {α : Type} (P Q : ProbDist α) :
  totalVariation P Q ≤ (1 : Real)

/-- Axiom: Total variation distance satisfies triangle inequality -/
axiom totalVariation_triangle {α : Type} (P Q R : ProbDist α) :
  totalVariation P R ≤ totalVariation P Q + totalVariation Q R

/-- Axiom: Total variation distance is zero iff distributions are equal -/
axiom totalVariation_eq_zero {α : Type} (P Q : ProbDist α) :
  totalVariation P Q = (0 : Real) ↔ P = Q

/-- The transition kernel: given state R and observation x,
    distribution over next states P(· | F(R, x)). -/
axiom transitionKernel {R X : Type} (sys : CognitiveSystem R X)
  (r : R) (x : X) : ProbDist R

/-- An ε-partition of the representation space R_S.
    Cells are represented as characteristic functions (R → Prop)
    to avoid depending on Mathlib's Set theory. -/
structure EpsPartition (R X : Type) (sys : CognitiveSystem R X) where
  /-- Number of partition cells -/
  K : Nat
  /-- The partition cells as characteristic functions -/
  cells : Fin K → (R → Prop)
  /-- Cells are pairwise disjoint: ∀i≠j, cells i and cells j are disjoint -/
  pairwise_disjoint : ∀ i j : Fin K, i ≠ j →
    ∀ r : R, ¬(cells i r ∧ cells j r)
  /-- Cells cover the entire representation space -/
  covers : ∀ r : R, ∃ i : Fin K, cells i r
  /-- Within each cell, the transition dynamics are ε-close:
      ∀i, ∀R, R' ∈ A_i, ∀x: D_TV(P(·|F(R,x)), P(·|F(R',x))) ≤ ε -/
  consistency : ∀ i : Fin K, ∀ r r' : R,
    cells i r → cells i r' → ∀ x : X,
    totalVariation (transitionKernel sys r x) (transitionKernel sys r' x) ≤ eps
  /-- The approximation tolerance -/
  eps : Real
  /-- Epsilon is positive -/
  eps_pos : (0 : Real) < eps

/-- A cognitive system is ε-effective finite-state if there exists
    an ε-partition of its representation space. -/
def IsEffectiveFiniteState {R X : Type} (sys : CognitiveSystem R X) (ε : Real) : Prop :=
  ∃ part : EpsPartition R X sys, part.eps = ε

/-- A cognitive system is effective finite-state with a bound on K
    if there exists an ε-partition with at most K cells. -/
def IsEffectiveFiniteStateWithBound {R X : Type}
  (sys : CognitiveSystem R X) (ε : Real) (K_bound : Nat) : Prop :=
  ∃ part : EpsPartition R X sys,
    part.eps = ε ∧ part.K ≤ K_bound

/-- The ε-covering number N(ε) of a set. -/
axiom coveringNumber {α : Type} [RepresentationSpace α]
  (S : α → Prop) (ε : Real) : Nat

/-- The metric entropy (log of covering number): H_ε(S) = log N(ε) -/
noncomputable def metricEntropy {α : Type} [RepresentationSpace α]
  (S : α → Prop) (ε : Real) : Real :=
  Real.log (Real.ofNat (coveringNumber S ε))

/-- Axiom: Rate-distortion bound on covering number
    N(ε) ≤ 2^{C_S} · poly(1/ε)
    This is Lemma 2. -/
axiom rateDistortion_covering_bound {E R : Type} [RepresentationSpace R]
  (rd : RateDistortionAxiom E R)
  (S : R → Prop) (ε : Real) :
  ∃ C : Real, (0 : Real) < C ∧
  (Real.ofNat (coveringNumber S ε) : Real) ≤
    ((2 : Real) ^ (1 : Real)) ^ rd.C_S * C / ε

/-- The polynomial factor in the partition size bound.
    poly(1/(1-α)) arises from the geometric series: ∑α^k = 1/(1-α). -/
noncomputable def partitionPolyFactor (α : Real) : Real :=
  (1 : Real) / ((1 : Real) - α)

/-- The bound on partition cells:
    K ≤ (C_S / ε)^d · poly(1 / (1 - α)) -/
noncomputable def partitionSizeBound (C_S ε α : Real) (d : Nat) : Real :=
  (C_S / ε) ^ d * partitionPolyFactor α

/-- A labeled partition cell. -/
structure LabeledCell (R : Type) where
  label : Nat
  cell : R → Prop

/-- The effective finite-state machine induced by an ε-partition. -/
structure EffectiveFiniteStateMachine (R X : Type) where
  numStates : Nat
  partition : Fin numStates → (R → Prop)
  trans : Fin numStates → X → Fin numStates
  eps : Real

end EASIT
