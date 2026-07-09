import Lake
open Lake DSL

package EASIT where
  leanOptions := #[
    ⟨`relaxedAutoImplicit, true⟩
  ]

@[default_target]
lean_lib EASIT where
  roots := #[
    `EASIT.Basic,
    `EASIT.InformationTheory,
    `EASIT.Dynamics,
    `EASIT.Partition,
    `EASIT.Lemmas,
    `EASIT.MainTheorems,
    `EASIT.GodelBoundary,
    `EASIT.SelfReferential,
    `EASIT.AGIBounds
  ]
