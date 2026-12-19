"""
verify_model.py
Numerical verification and publication-style figure generation for:
"Post-Labor Political Economy, Asymmetric Bargaining, and Endogenous Identity:
 A Formal Synthesis for the Physical-AI and Superintelligence Transition"

Run tests:   pytest -v simulations/verify_model.py
Run figures: python3 simulations/verify_model.py
"""

from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt


# ---------------------------------------------------------------------------
# Core Model Equations (matching paper.tex and Formalization/PostLaborEconomy.lean)
# ---------------------------------------------------------------------------

def labor_share(I: np.ndarray | float, kappa: float) -> np.ndarray | float:
    """Task-based CES labor share s_L(I, kappa) = (1 - I) / (1 - I + I * kappa)."""
    return (1.0 - I) / (1.0 - I + I * kappa)


def obsolescence_ratio(r: np.ndarray | float) -> np.ndarray | float:
    """Capital obsolescence ratio Omega(r) = 1 - 1/r for r >= 1."""
    return (r - 1.0) / r


def net_legacy_rent(V0: float, pi: float, r: np.ndarray | float) -> np.ndarray | float:
    """Net owner rent under institutional title enforcement pi and obsolescence Omega(r)."""
    return pi * (1.0 - obsolescence_ratio(r)) * V0


def output_work_sharing(Y0: float, phi: float) -> float:
    return Y0 * (1.0 - phi)


def output_transfer_tax(Y0: float, lam: float, tau: np.ndarray | float) -> np.ndarray | float:
    return Y0 * (1.0 - lam * tau**2)


def social_welfare_isoelastic(y_h: float, y_l: float, n_l: float, eta: float = 1.0) -> float:
    """Bergson-Samuelson isoelastic welfare function (eta=1 gives Nash/log welfare)."""
    if abs(eta - 1.0) < 1e-12:
        return (1.0 - n_l) * np.log(y_h) + n_l * np.log(y_l)
    return ((1.0 - n_l) * (y_h ** (1.0 - eta)) + n_l * (y_l ** (1.0 - eta))) / (1.0 - eta)


def nash_bargaining(S: float, d_H: float, d_A: float, beta: float) -> tuple[float, float, float]:
    """Asymmetric Nash bargaining solution (x_H, x_A, cooperative_surplus)."""
    delta = S - (d_H + d_A)
    x_H = d_H + (1.0 - beta) * delta
    x_A = d_A + beta * delta
    return x_H, x_A, delta


def gross_abundance_utility(c: np.ndarray | float, a: np.ndarray | float) -> np.ndarray | float:
    """Endogenous-utility perceived abundance u(c, a) = c / (c + a)."""
    return c / (c + a)


def net_abundance_utility(c: float, a: np.ndarray | float, a0: float, gamma: float) -> np.ndarray | float:
    """Net utility after cultural/adjustment cost gamma * (a0 - a)^2."""
    return gross_abundance_utility(c, a) - gamma * (a0 - a) ** 2


def required_consumption(u_bar: float, a: np.ndarray | float) -> np.ndarray | float:
    """Required physical resource bundle c*(a) = (u_bar / (1 - u_bar)) * a."""
    return (u_bar / (1.0 - u_bar)) * a


def welfare_vr(W0: float, G_VR: float, C_VR: float) -> float:
    return W0 + G_VR - C_VR


def welfare_upload(W0: float, G_UL: float, C_UL: float, psi: np.ndarray | float) -> np.ndarray | float:
    return psi * (W0 + G_UL) - C_UL


def continuity_threshold(W0: float, G_VR: float, C_VR: float, G_UL: float, C_UL: float) -> float:
    return (W0 + G_VR - C_VR + C_UL) / (W0 + G_UL)


# ---------------------------------------------------------------------------
# Pytest Numerical Verification Suite
# ---------------------------------------------------------------------------

def test_theorem_1_labor_share_collapse():
    I_grid = np.linspace(0.0, 1.0, 101)
    for kappa in [0.5, 1.0, 3.0, 10.0]:
        s = labor_share(I_grid, kappa)
        assert np.all(s >= -1e-12) and np.all(s <= 1.0 + 1e-12)
        assert np.isclose(s[0], 1.0)
        assert np.isclose(s[-1], 0.0)
        assert np.all(np.diff(s) < 0.0)
    assert labor_share(0.5, 5.0) < labor_share(0.5, 1.0)


def test_theorem_2_capital_obsolescence():
    r_grid = np.linspace(1.0, 20.0, 200)
    omega = obsolescence_ratio(r_grid)
    assert np.isclose(omega[0], 0.0)
    assert np.all(omega[1:] > 0.0) and np.all(omega < 1.0)
    assert np.all(np.diff(omega) > 0.0)
    for pi in [0.5, 0.8, 1.0]:
        assert np.allclose(net_legacy_rent(100.0, pi, r_grid), pi * 100.0 / r_grid)


def test_theorem_3_distribution_regimes():
    Y0, phi, lam = 100.0, 0.16, 1.0
    tau_star = np.sqrt(phi / lam)
    assert np.isclose(output_work_sharing(Y0, phi), output_transfer_tax(Y0, lam, tau_star))
    assert output_transfer_tax(Y0, lam, 0.30) > output_work_sharing(Y0, phi)
    assert output_transfer_tax(Y0, lam, 0.50) < output_work_sharing(Y0, phi)
    W_high_transfer = social_welfare_isoelastic(y_h=120.0, y_l=65.0, n_l=0.8, eta=1.0)
    W_low_transfer = social_welfare_isoelastic(y_h=300.0, y_l=20.0, n_l=0.8, eta=1.0)
    assert W_high_transfer > W_low_transfer


def test_theorem_4_asymmetric_nash_bargaining():
    S = 100.0
    V_H, C_H, C_A = 60.0, 20.0, 55.0
    d_H, d_A = V_H - C_H, S - C_A
    x_H, x_A, delta = nash_bargaining(S, d_H, d_A, beta=0.7)
    assert np.isclose(delta, C_A + C_H - V_H)
    assert delta > 0
    assert np.isclose(x_H + x_A, S)
    assert x_H > d_H and x_A > d_A
    x_H_high_beta, _, _ = nash_bargaining(S, d_H, d_A, beta=0.95)
    assert x_H_high_beta < x_H
    _, _, delta_adv = nash_bargaining(S, d_H, S - 10.0, beta=0.7)
    assert delta_adv < 0


def test_theorem_5_endogenous_abundance():
    c = 1.0
    a_grid = np.linspace(0.05, 5.0, 100)
    u = gross_abundance_utility(c, a_grid)
    assert np.all(np.diff(u) < 0.0)
    assert gross_abundance_utility(c, 1e-4) > 0.999
    assert np.isclose(required_consumption(0.8, 0.5), 0.5 * required_consumption(0.8, 1.0))


def test_theorem_6_uploading_vs_vr():
    W0, G_VR, C_VR, G_UL, C_UL = 100.0, 40.0, 10.0, 200.0, 20.0
    psi_star = continuity_threshold(W0, G_VR, C_VR, G_UL, C_UL)
    assert np.isclose(psi_star, 0.5)
    assert np.isclose(welfare_vr(W0, G_VR, C_VR), welfare_upload(W0, G_UL, C_UL, psi_star))
    assert welfare_upload(W0, G_UL, C_UL, psi_star + 0.05) > welfare_vr(W0, G_VR, C_VR)
    assert welfare_upload(W0, G_UL, C_UL, psi_star - 0.05) < welfare_vr(W0, G_VR, C_VR)
    assert welfare_upload(W0, G_UL, C_UL, 0.0) < welfare_vr(W0, G_VR, C_VR)


# ---------------------------------------------------------------------------
# Figure Generation (Publication Style)
# ---------------------------------------------------------------------------

def generate_figures(out_dir: Path) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    plt.rcParams.update({
        "font.size": 10,
        "axes.titlesize": 11,
        "axes.labelsize": 10,
        "figure.dpi": 180,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.grid": True,
        "grid.alpha": 0.25,
    })

    fig, axes = plt.subplots(1, 2, figsize=(9.6, 3.8))
    I = np.linspace(0.0, 1.0, 200)
    for kappa, color in [(0.5, "#2b6cb0"), (1.0, "#2f855a"), (3.0, "#d97706"), (10.0, "#c53030")]:
        axes[0].plot(I, labor_share(I, kappa), label=rf"$\kappa = {kappa}$", color=color, lw=2)
    axes[0].set_title("(a) CES Task-Based Labor Share Collapse")
    axes[0].set_xlabel(r"Automated Task Share ($I$)")
    axes[0].set_ylabel(r"Labor Share ($s_L$)")
    axes[0].legend(frameon=False, fontsize=9)

    r = np.linspace(1.0, 12.0, 200)
    axes[1].plot(r, obsolescence_ratio(r), color="#1a365d", lw=2.2, label=r"Obsolescence $\Omega(r)=1-1/r$")
    axes[1].plot(r, net_legacy_rent(1.0, 1.0, r), color="#c53030", lw=1.8, ls="--", label=r"Net Rent ($\pi=1.0$)")
    axes[1].plot(r, net_legacy_rent(1.0, 0.6, r), color="#d97706", lw=1.8, ls=":", label=r"Net Rent ($\pi=0.6$)")
    axes[1].set_title("(b) Capital Obsolescence & Rent Erosion")
    axes[1].set_xlabel(r"Frontier-to-Legacy Efficiency Ratio ($r$)")
    axes[1].set_ylabel("Ratio / Share of Initial Rent")
    axes[1].legend(frameon=False, fontsize=9)
    fig.tight_layout()
    fig.savefig(out_dir / "fig1_labor_share_obsolescence.png", bbox_inches="tight")
    plt.close(fig)

    fig, axes = plt.subplots(1, 2, figsize=(9.6, 3.8))
    tau = np.linspace(0.0, 0.8, 200)
    Y_ws = output_work_sharing(100.0, 0.16)
    axes[0].plot(tau, output_transfer_tax(100.0, 1.0, tau), color="#2b6cb0", lw=2.2, label=r"Transfer Tax ($\lambda=1.0$)")
    axes[0].plot(tau, output_transfer_tax(100.0, 0.5, tau), color="#2f855a", lw=2.0, ls="--", label=r"Transfer Tax ($\lambda=0.5$)")
    axes[0].axhline(Y_ws, color="#c53030", lw=1.8, ls=":", label=r"Work-Sharing ($\phi=0.16$)")
    axes[0].axvline(0.4, color="#718096", lw=1.0, ls="--")
    axes[0].set_title("(a) Output: Transfer Tax vs Work-Sharing")
    axes[0].set_xlabel(r"Transfer Tax Rate ($\tau$)")
    axes[0].set_ylabel("Net Distributable Output")
    axes[0].legend(frameon=False, fontsize=8.5)

    n_l = 0.8
    w_vals = []
    for t in tau:
        Y_net = output_transfer_tax(100.0, 1.0, t)
        y_l = max(1e-3, (t * Y_net) / n_l)
        y_h = max(1e-3, ((1.0 - t) * Y_net) / (1.0 - n_l))
        w_vals.append(social_welfare_isoelastic(y_h, y_l, n_l, eta=1.0))
    axes[1].plot(tau, w_vals, color="#2b6cb0", lw=2.2, label="Isoelastic Welfare ($\\eta=1$)")
    tau_opt = tau[int(np.argmax(w_vals))]
    axes[1].axvline(tau_opt, color="#2f855a", lw=1.5, ls="--", label=rf"Social Opt ($\tau^* \approx {tau_opt:.2f}$)")
    axes[1].axvline(0.25, color="#c53030", lw=1.5, ls=":", label="Myopic Political Equilibrium")
    axes[1].set_title("(b) Bergson-Samuelson Welfare & Political Cycle")
    axes[1].set_xlabel(r"Transfer Tax Rate ($\tau$)")
    axes[1].set_ylabel("Social Welfare Index")
    axes[1].legend(frameon=False, fontsize=8.5)
    fig.tight_layout()
    fig.savefig(out_dir / "fig2_distribution_welfare.png", bbox_inches="tight")
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(6.2, 4.3))
    c_a = np.linspace(0.0, 80.0, 200)
    c_h = np.linspace(0.0, 80.0, 200)
    CA, CH = np.meshgrid(c_a, c_h)
    V_H = 60.0
    delta_grid = CA + CH - V_H
    im = ax.contourf(CA, CH, delta_grid, levels=20, cmap="RdYlBu")
    ax.contour(CA, CH, delta_grid, levels=[0.0], colors=["black"], linewidths=2.0, linestyles="--")
    ax.text(12, 12, "Adversarial /\nCoercive Regime\n($\\Delta < 0$)", fontsize=9.5, color="#7f1d1d", fontweight="bold")
    ax.text(44, 52, "Cooperative /\nCompute-Sharing\n($\\Delta > 0$)", fontsize=9.5, color="#1e3a8a", fontweight="bold")
    cbar = fig.colorbar(im, ax=ax)
    cbar.set_label(r"Cooperative Surplus ($\Delta = C_A + C_H - V_H^0$)")
    ax.set_title(r"Asymmetric Bargaining Regime Boundary ($V_H^0 = 60$)")
    ax.set_xlabel(r"ASI Unilateral Acquisition Cost ($C_A$)")
    ax.set_ylabel(r"Incumbent Enforcement Cost ($C_H$)")
    fig.tight_layout()
    fig.savefig(out_dir / "fig3_nash_bargaining_regimes.png", bbox_inches="tight")
    plt.close(fig)

    fig, axes = plt.subplots(1, 2, figsize=(9.6, 3.8))
    a_vals = np.linspace(0.1, 3.0, 200)
    for c_val, color in [(0.5, "#c53030"), (1.0, "#2b6cb0"), (2.0, "#2f855a")]:
        axes[0].plot(a_vals, gross_abundance_utility(c_val, a_vals), lw=2, color=color, label=rf"$c = {c_val}$")
    axes[0].set_title("(a) Gross Satisfaction vs Aspiration ($a$)")
    axes[0].set_xlabel(r"Aspiration / Reference Level ($a$)")
    axes[0].set_ylabel(r"Gross Utility $c/(c+a)$")
    axes[0].legend(frameon=False, fontsize=9)

    for u_bar, color in [(0.5, "#2f855a"), (0.75, "#2b6cb0"), (0.9, "#c53030")]:
        axes[1].plot(a_vals, required_consumption(u_bar, a_vals), lw=2, color=color, label=rf"Target $\bar{{u}} = {u_bar}$")
    axes[1].set_title("(b) Required Physical Throughput $c^*(a)$")
    axes[1].set_xlabel(r"Aspiration / Reference Level ($a$)")
    axes[1].set_ylabel("Required Resource Consumption")
    axes[1].set_ylim(0, 15)
    axes[1].legend(frameon=False, fontsize=9)
    fig.tight_layout()
    fig.savefig(out_dir / "fig4_endogenous_abundance.png", bbox_inches="tight")
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(6.2, 4.0))
    psi = np.linspace(0.0, 1.0, 200)
    W0, G_VR, C_VR, G_UL, C_UL = 100.0, 40.0, 10.0, 200.0, 20.0
    w_vr = welfare_vr(W0, G_VR, C_VR)
    w_ul = welfare_upload(W0, G_UL, C_UL, psi)
    psi_star = continuity_threshold(W0, G_VR, C_VR, G_UL, C_UL)
    ax.plot(psi, w_ul, color="#2b6cb0", lw=2.3, label=r"Destructive Uploading $W_{UL}(\psi)$")
    ax.axhline(w_vr, color="#2f855a", lw=2.0, ls="--", label=rf"Non-Destructive VR $W_{{VR}} = {w_vr:.0f}$")
    ax.axvline(psi_star, color="#c53030", lw=1.6, ls=":", label=rf"Critical Threshold $\psi^* = {psi_star:.2f}$")
    ax.fill_between(psi, w_vr, w_ul, where=(psi > psi_star), alpha=0.12, color="#2b6cb0")
    ax.fill_between(psi, w_ul, w_vr, where=(psi < psi_star), alpha=0.10, color="#2f855a")
    ax.text(0.06, 175, "VR Preferred\n(Biological Continuity)", fontsize=9, color="#22543d")
    ax.text(0.62, 175, "Upload Preferred\n(Parfitian Relation R)", fontsize=9, color="#1e3a8a")
    ax.set_title("Mind Uploading vs VR Welfare under Parfitian Continuity")
    ax.set_xlabel(r"Psychological-Continuity Weight ($\psi$)")
    ax.set_ylabel("Self-Weighted Expected Welfare")
    ax.legend(frameon=False, fontsize=8.5, loc="lower right")
    fig.tight_layout()
    fig.savefig(out_dir / "fig5_uploading_vs_vr.png", bbox_inches="tight")
    plt.close(fig)


if __name__ == "__main__":
    repo_root = Path(__file__).resolve().parent.parent
    fig_dir = repo_root / "simulations" / "figures"
    generate_figures(fig_dir)
    print(f"Generated 5 publication-style figures in {fig_dir}")
