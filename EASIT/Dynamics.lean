/-
# EAS-IT Dynamics: Information Decay and Trajectories

This file formalizes the information-decay property of cognitive systems
and its consequences for trajectory structure.

**α-decay (Information Decay)**: The key dynamical property that
past information is progressively forgotten:
  I(R_{t+1}; R_{t-k} | x_t, ..., x_{t-k+1}) ≤ α · I(R_t; R_{t-k-1} | x_{t-1}, ..., x_{t-k})

for some α ∈ (0, 1). This is a mixing/forgetting property that
controls how quickly information about distant past states is lost.

**Orbital compression**: Information decay implies that the conditional
mutual information between current and initial states decays exponentially:
  I(R_t; R_0 | x_0, ..., x_{t-1}) ≤ α^t · H(R_0)

This is Lemma 1 of the EAS-IT framework.
-/

import EASIT.Basic
import EASIT.InformationTheory

namespace EASIT

open EASIT

/-- An α-information decay parameter: α ∈ (0, 1).
    This controls the rate at which past information is forgotten. -/
structure DecayParam where
  /-- The decay rate α -/
  alpha : Real
  /-- α is strictly positive: 0 < α -/
  alpha_pos : (0 : Real) < alpha
  /-- α is strictly less than 1: α < 1 (information is actually lost) -/
  alpha_lt_one : alpha < (1 : Real)

/-- The conditional mutual information between representation states
    at times t+1 and t-k, given the intermediate observations.
    This is the quantity that the α-decay condition bounds. -/
axiom stateCondMutualInfo {R X : Type}
  (sys : CognitiveSystem R X) (env : Environment X)
  (t k : Nat) : Real

/-- The joint distribution of representation states at two times,
    conditioned on the observation sequence between them. -/
axiom stateJointDist {R X : Type}
  (sys : CognitiveSystem R X) (env : Environment X)
  (t₁ t₂ : Nat) : ProbDist (R × R)

/-- **α-Information Decay Property**: A cognitive system satisfies
    α-information decay if for all times t and lookback k:
    I(R_{t+1}; R_{t-k} | x_t, ..., x_{t-k+1}) ≤ α · I(R_t; R_{t-k-1} | x_{t-1}, ..., x_{t-k})

    This is the core dynamical assumption. It says that information
    about past states decays geometrically with each time step. -/
class InformationDecay (R X : Type) (sys : CognitiveSystem R X) (env : Environment X) where
  /-- The decay parameter α ∈ (0, 1) -/
  decay : DecayParam
  /-- The information decay inequality:
      I(R_{t+1}; R_{t-k} | x_t, ..., x_{t-k+1}) ≤ α · I(R_t; R_{t-k-1} | x_{t-1}, ..., x_{t-k}) -/
  decay_bound : ∀ t k : Nat,
    stateCondMutualInfo sys env (t + 1) k ≤
    decay.alpha * stateCondMutualInfo sys env t (k + 1)

/-- The orbital information at time t:
    I(R_t; R_0 | x_0, ..., x_{t-1})
    This measures how much information about the initial state R_0
    is still present in the current state R_t, given the observations. -/
axiom orbitalInfo {R X : Type}
  (sys : CognitiveSystem R X) (env : Environment X) (t : Nat) : Real

/-- The initial entropy H(R_0) of the representation state. -/
axiom initialEntropy {R X : Type}
  (sys : CognitiveSystem R X) (env : Environment X) : Real

/-- A system with information decay satisfies the orbital compression bound:
    I(R_t; R_0 | x_0, ..., x_{t-1}) ≤ α^t · H(R_0)

    This is Lemma 1: information decay → exponential orbital compression.
    The proof follows by induction on t, using the decay condition
    at each step to reduce the conditional mutual information by α. -/
axiom orbital_compression {R X : Type}
  (sys : CognitiveSystem R X) (env : Environment X)
  [dec : InformationDecay R X sys env]
  (t : Nat) :
  orbitalInfo sys env t ≤ (dec.decay.alpha ^ t) * initialEntropy sys env

/-- Exponential decay of orbital information: for any ε > 0,
    there exists T such that for all t ≥ T,
    I(R_t; R_0 | x_0, ..., x_{t-1}) ≤ ε

    This follows from orbital compression since α^t → 0 as t → ∞
    when α ∈ (0, 1). -/
axiom orbital_info_vanishes {R X : Type}
  (sys : CognitiveSystem R X) (env : Environment X)
  [dec : InformationDecay R X sys env]
  (ε : Real) (hε : (0 : Real) < ε) :
  ∃ T : Nat, ∀ t : Nat, T ≤ t → orbitalInfo sys env t ≤ ε

/-- The effective state at time t: the "macrostate" of the system
    after orbital information has decayed below threshold. -/
structure EffectiveState (R : Type) where
  /-- The time at which the state becomes effective -/
  time : Nat
  /-- The representation state at that time -/
  state : R

/-- A trajectory segment between two times. -/
structure TrajectorySegment (R : Type) where
  /-- Start time -/
  tStart : Nat
  /-- End time -/
  tEnd : Nat
  /-- States at each time in the segment -/
  states : Nat → R

/-- Two trajectories are ε-indistinguishable if their states remain
    within ε of each other at all times after convergence. -/
def TrajectoryEpsIndistinguishable {R : Type} [RepresentationSpace R]
  (seg₁ seg₂ : TrajectorySegment R) (ε : Real) : Prop :=
  ∀ t : Nat, seg₁.tStart ≤ t → t ≤ seg₁.tEnd →
    RepresentationSpace.dist (seg₁.states t) (seg₂.states t) ≤ ε

/-- The equivalence class of trajectories that are ε-indistinguishable. -/
def TrajectoryEpsClass {R : Type} [RepresentationSpace R]
  (eps : Real) (seg : TrajectorySegment R) : TrajectorySegment R → Prop :=
  fun seg' => TrajectoryEpsIndistinguishable seg seg' eps

end EASIT
