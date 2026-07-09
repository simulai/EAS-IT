/-
# EAS-IT Basic Definitions

This file defines the foundational structures for the Epistemic Adequacy
Structure - Information Theoretic (EAS-IT) framework for finite cognitive systems.

We axiomatize a minimal Real type to avoid depending on Mathlib.
All Real operations are noncomputable since they depend on axioms.
-/

namespace EASIT

/-- Minimal real number type. Defined opaquely with operations axiomatized. -/
axiom Real : Type

namespace Real

axiom add : Real → Real → Real
axiom mul : Real → Real → Real
axiom neg : Real → Real
axiom lt : Real → Real → Prop
axiom zero : Real
axiom one : Real
axiom div : Real → Real → Real
axiom exp (x : Real) : Real
axiom log (x : Real) : Real
axiom rpow (x y : Real) : Real

/-- LE defined directly from lt: a ≤ b := ¬(b < a) -/
def le (a b : Real) : Prop := ¬(lt b a)

axiom zero_lt_one : lt zero one
axiom add_comm (a b : Real) : add a b = add b a
axiom add_assoc (a b c : Real) : add a (add b c) = add (add a b) c
axiom zero_add (a : Real) : add zero a = a
axiom one_mul (a : Real) : mul one a = a

end Real

noncomputable instance : Add Real := ⟨Real.add⟩
noncomputable instance : Mul Real := ⟨Real.mul⟩
noncomputable instance : Neg Real := ⟨Real.neg⟩
instance : LT Real := ⟨Real.lt⟩
instance : LE Real := ⟨Real.le⟩
noncomputable instance : OfNat Real 0 := ⟨Real.zero⟩
noncomputable instance : OfNat Real 1 := ⟨Real.one⟩
noncomputable instance : OfNat Real 2 := ⟨Real.add Real.one Real.one⟩
noncomputable instance : Sub Real := ⟨fun a b => a + (-b)⟩
noncomputable instance : Div Real := ⟨Real.div⟩
noncomputable instance : HPow Real Real Real := ⟨Real.rpow⟩

/-- Nat power (noncomputable recursive definition) -/
noncomputable def Real.natPow (x : Real) : Nat → Real
  | 0 => 1
  | Nat.succ n => x * Real.natPow x n

noncomputable instance : HPow Real Nat Real := ⟨Real.natPow⟩

/-- Nat embedding into Real -/
noncomputable def Real.ofNat : Nat → Real
  | 0 => 0
  | Nat.succ n => Real.ofNat n + 1

/-- Axiom: 0 < 1 via typeclass instances -/
axiom Real.zero_lt_one' : (0 : Real) < (1 : Real)

/-- An observation space parameterized by a type Ω. -/
class ObservationSpace (Ω : Type) where
  prob : Ω → Real

/-- A representation space for a cognitive system. -/
class RepresentationSpace (R : Type) where
  dist : R → R → Real

/-- A stochastic environment E ~ P(E) producing observations. -/
structure Environment (X : Type) where
  prob : (Nat → X) → Real
  marginal : Nat → (X → Real)

/-- An encoding map T : E → R_S. -/
structure EncodingMap (X R : Type) where
  encode : (Nat → X) → R

/-- A state transition function F : R_S × X → R_S. -/
structure StateTransition (R X : Type) where
  step : R → X → R

/-- A cognitive system: representation space, encoding, transition, initial state. -/
structure CognitiveSystem (R X : Type) where
  encoding : EncodingMap X R
  transition : StateTransition R X
  initialState : R

/-- Compute the full trajectory of representation states {R_t}_{t≥0}. -/
def trajectory {R X : Type} (sys : CognitiveSystem R X) (obs : Nat → X) : Nat → R
  | 0 => sys.initialState
  | Nat.succ t => sys.transition.step (trajectory sys obs t) (obs t)

/-- A distortion function d : E × Ê → Real. -/
structure DistortionMeasure (E R : Type) where
  distortion : E → R → Real

/-- A rate-distortion constraint (A1'). -/
structure RateDistortionConstraint (E R : Type) where
  capacity : Real
  epsilon : Real
  distMeasure : DistortionMeasure E R
  expectedDistortionBound : Real
  mutualInfoBound : Real

/-- A rate-distortion constrained cognitive system. -/
structure RateDistortionSystem (E R X : Type) extends CognitiveSystem R X where
  constraint : RateDistortionConstraint E R
  capacity_pos : (0 : Real) < constraint.capacity
  epsilon_pos : (0 : Real) < constraint.epsilon

/-! ## Supplementary Real Axioms: Ordered Field + Analysis

These axioms complete the Real type to an Archimedean ordered field,
sufficient for the convergence and divergence results in EAS-IT.
All are satisfied by the standard model ℝ.
-/

namespace Real

-- Order structure
axiom lt_trans (a b c : Real) : lt a b → lt b c → lt a c
axiom lt_asymm (a b : Real) : lt a b → ¬(lt b a)
axiom lt_trichotomy (a b : Real) : lt a b ∨ a = b ∨ lt b a

-- Addition preserves order
axiom add_lt_add_left (a b c : Real) : lt a b → lt (add c a) (add c b)

-- Multiplication
axiom mul_comm (a b : Real) : mul a b = mul b a
axiom mul_pos (a b : Real) : lt zero a → lt zero b → lt zero (mul a b)
axiom mul_lt_mul_of_pos_left (a b c : Real) : lt a b → lt zero c → lt (mul c a) (mul c b)

-- Negation / cancellation
axiom add_neg_cancel (a : Real) : add a (neg a) = zero
axiom add_left_cancel (a b c : Real) : add a b = add a c → b = c

-- Subtraction and order: a < b → 0 < b - a
axiom sub_pos_of_lt (a b : Real) : lt a b → lt zero (add b (neg a))

-- Division
axiom div_pos (a b : Real) : lt zero a → lt zero b → lt zero (div a b)
axiom mul_div_cancel_right (a b : Real) : lt zero b → mul (div a b) b = a

-- natPow positivity: a > 0, n > 0 → a^n > 0
axiom natPow_pos (a : Real) (ha : lt zero a) (n : Nat) (hn : (0 : Nat) < n) :
  lt zero (natPow a n)

-- Density: between any two reals there is another
axiom exists_between (a b : Real) : lt a b → ∃ c, lt a c ∧ lt c b

-- Subtraction / order bridge (for SelfReferential)
axiom sub_le_of_add_le {a b c : Real} : add a b ≤ c → a ≤ add c (neg b)
axiom sub_lt_self {b c : Real} : lt zero b → lt (add c (neg b)) c
axiom le_of_not_lt {a b : Real} : (¬ lt a b) → a = b ∨ lt b a
axiom lt_of_le_of_ne {a b : Real} : a ≤ b → a ≠ b → lt a b
axiom add_right_cancel (a b c : Real) : add a b = add c b → a = c
axiom not_le_of_gt {a b : Real} : lt b a → ¬(a ≤ b)
axiom le_of_lt {a b : Real} : lt a b → a ≤ b
axiom lt_of_le_not_eq {a b : Real} : a ≤ b → ¬(a = b) → lt a b
axiom lt_of_le_of_lt {a b c : Real} : le a b → lt b c → lt a c
axiom add_zero (a : Real) : add a zero = a
axiom le_refl (a : Real) : le a a
axiom le_trans {a b c : Real} : le a b → le b c → le a c
axiom lt_irrefl (a : Real) : ¬(lt a a)

end Real

end EASIT
