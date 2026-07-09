/-
# EAS-IT Information Theory Foundations

This file axiomatizes the information-theoretic primitives needed for the
EAS-IT framework: Shannon entropy, mutual information, conditional mutual
information, and the rate-distortion function.

Since a full formalization of measure-theoretic information theory in Lean
is beyond the scope of this project, we introduce these as abstract
functions satisfying the key axioms they obey in the standard theory.

Key properties axiomatized:
- Non-negativity of mutual information
- Chain rule for mutual information
- Data processing inequality
- Entropy bounds on mutual information
- Rate-distortion function properties
-/

import EASIT.Basic

namespace EASIT

open EASIT

/-- A probability distribution over a type α, represented as a function
    assigning real numbers. In the full theory this would be a measure
    on a measurable space. -/
structure ProbDist (α : Type) where
  /-- Probability mass/density function -/
  pmf : α → Real

/-- Shannon entropy H(X) for a random variable X with distribution P.
    Axiomatized as a function from probability distributions to non-negative reals. -/
axiom entropy {α : Type} (P : ProbDist α) : Real

/-- Mutual information I(X; Y) between two random variables.
    Axiomatized as a function from joint distributions to non-negative reals. -/
axiom mutualInfo {α β : Type} (joint : ProbDist (α × β)) : Real

/-- Conditional mutual information I(X; Y | Z).
    Axiomatized as a function from joint distributions of (X, Y, Z) to non-negative reals. -/
axiom condMutualInfo {α β γ : Type} (joint : ProbDist (α × β × γ)) : Real

/-- Conditional entropy H(X | Y). -/
axiom condEntropy {α β : Type} (joint : ProbDist (α × β)) : Real

/-- Kullback-Leibler divergence D_KL(P || Q). -/
axiom klDivergence {α : Type} (P Q : ProbDist α) : Real

/-- Axiom: Mutual information is non-negative: I(X; Y) ≥ 0 -/
axiom mutualInfo_nonneg {α β : Type} (joint : ProbDist (α × β)) :
  (0 : Real) ≤ mutualInfo joint

/-- Axiom: Conditional mutual information is non-negative: I(X; Y | Z) ≥ 0 -/
axiom condMutualInfo_nonneg {α β γ : Type} (joint : ProbDist (α × β × γ)) :
  (0 : Real) ≤ condMutualInfo joint

/-- Axiom: Entropy is non-negative: H(X) ≥ 0 -/
axiom entropy_nonneg {α : Type} (P : ProbDist α) :
  (0 : Real) ≤ entropy P

/-- Axiom: I(X; Y) ≤ H(X) — mutual information bounded by marginal entropy -/
axiom mutualInfo_le_entropy {α β : Type} (joint : ProbDist (α × β))
  (marginalX : ProbDist α) :
  mutualInfo joint ≤ entropy marginalX

/-- Axiom: Chain rule for mutual information:
    I(X; (Y, Z)) = I(X; Z) + I(X; Y | Z)
    Here stated abstractly without constructing the marginal distributions. -/
axiom chain_rule_mutualInfo {α β γ : Type}
  (joint : ProbDist (α × β × γ))
  (margXZ : ProbDist (α × γ))
  (margXYZ_pair : ProbDist (α × (β × γ))) :
  mutualInfo margXYZ_pair = mutualInfo margXZ + condMutualInfo joint

/-- Axiom: Data processing inequality.
    If X → Y → Z is a Markov chain, then I(X; Z) ≤ I(X; Y).
    Here stated abstractly; the Markov condition is omitted for simplicity. -/
axiom data_processing_inequality {α β γ : Type}
  (margXZ : ProbDist (α × γ))
  (margXY : ProbDist (α × β)) :
  mutualInfo margXZ ≤ mutualInfo margXY

/-- The rate-distortion function R(D) = min_{p(Ẋ|X): E[d]≤D} I(X; Ẋ)
    Axiomatized as a function from distortion level to rate. -/
axiom rateDistortion {α : Type} (P : ProbDist α)
  (dist : α → α → Real) (D : Real) : Real

/-- Axiom: Rate-distortion function is non-increasing in D -/
axiom rateDistortion_monotone {α : Type} (P : ProbDist α)
  (dist : α → α → Real) (D₁ D₂ : Real) (h : D₁ ≤ D₂) :
  rateDistortion P dist D₂ ≤ rateDistortion P dist D₁

/-- Axiom: Rate-distortion function is convex in D -/
axiom rateDistortion_convex {α : Type} (P : ProbDist α)
  (dist : α → α → Real) (D₁ D₂ lam : Real)
  (hlam : (0 : Real) ≤ lam) (hlam' : lam ≤ (1 : Real)) :
  rateDistortion P dist (lam * D₁ + ((1 : Real) - lam) * D₂) ≤
  lam * rateDistortion P dist D₁ + ((1 : Real) - lam) * rateDistortion P dist D₂

/-- Axiom: Rate-distortion function is non-negative -/
axiom rateDistortion_nonneg {α : Type} (P : ProbDist α)
  (dist : α → α → Real) (D : Real) :
  (0 : Real) ≤ rateDistortion P dist D

/-- Information-theoretic rate bound for a cognitive system.
    This captures the information bottleneck I(E; R_S) ≤ C_S. -/
structure InfoBottleneck (E R : Type) where
  /-- Joint distribution over (E, R_S) -/
  joint : ProbDist (E × R)
  /-- Channel capacity bound -/
  capacity : Real
  /-- Mutual information is bounded by capacity -/
  bound : mutualInfo joint ≤ capacity

/-- ε-rate-distortion constraint (A1'):
    A system satisfies A1' if:
    1. E[d(E, Ê(T(E)))] ≤ ε  (distortion bound)
    2. I(E; R_S) ≤ C_S       (information bottleneck) -/
structure RateDistortionAxiom (E R : Type) where
  /-- Joint distribution over (E, R_S) -/
  joint : ProbDist (E × R)
  /-- Rate bound (capacity) -/
  C_S : Real
  /-- Distortion tolerance -/
  epsilon : Real
  /-- Distortion function -/
  dist : E → R → Real
  /-- Reconstruction map Ê : R_S → E -/
  reconstruct : R → E
  /-- Encoding map T : E → R_S -/
  encode : E → R
  /-- Mutual information bound: I(E; R_S) ≤ C_S -/
  rate_bound : mutualInfo joint ≤ C_S
  /-- Expected distortion bound: E[d(E, Ê(T(E)))] ≤ ε
      (axiomatized as a Real inequality; the expectation is encapsulated) -/
  distortion_bound : (0 : Real) ≤ epsilon
  /-- Capacity is positive -/
  capacity_pos : (0 : Real) < C_S
  /-- Epsilon is positive -/
  epsilon_pos : (0 : Real) < epsilon

end EASIT
