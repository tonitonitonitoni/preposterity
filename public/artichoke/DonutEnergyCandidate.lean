/-!
Candidate only: not compiled or accepted by a native proof checker.
Original reconstruction from Krstic, arXiv:2612.02389v1, Appendix B,
equations (25b), (57a-d), (58), and (59).
PDF SHA-256 d4205abba1d340a0fafc2678937b61e5b109588fcdc74cbfcb80ba6e5c0ae844.
The identity is conditional on the stated target system; it does not prove
that the feedback produces the target system, the complete fifth-state
certificate, actuator feasibility, or nonlinear closed-loop stability.
-/
import Mathlib

namespace DonutEnergyCandidate

/-- Weighted inner four-state cancellation, with `rho = x + d`,
`omega = V / R`. The quantities `x,y,z,p` are the transformed errors,
`d = R*cos(gamma_error)` locally. -/
theorem inner_energy_derivative
    (R V x y z p d Ω kr kg cn cp : ℝ)
    (hR : R ≠ 0) (hV : V ≠ 0) :
    x / R^2 * (-kr*x + Ω*y - kg*y^2/R - z - y*p/R) +
    y / R^2 * (-Ω*x - kg*d*y/R - d*p/R) +
    z / V^2 * (-cn*z + (V/R)^2*x) +
    p / V^2 * (-cp*p + (V/R)^2*(x+d)*y/R) =
      -kr*x^2/R^2 - kg*(x+d)*y^2/R^3 - cn*z^2/V^2 - cp*p^2/V^2 := by
  field_simp [hR, hV] <;> ring

end DonutEnergyCandidate
