# Bisection

<div align="center">

| [📄 Specification](../../src/root_finding/provopt-bisection.ads) | [⚙️ Implementation](../../src/root_finding/provopt-bisection.adb) | [🥇 Proof level: Gold](../proof-levels.md) |
|:---:|:---:|:---:|

</div>

## Math

If $F$ is continuous and $F(lo)$, $F(hi)$ differ in sign, a root lies in $[lo, hi]$. Each step takes $m = (lo + hi)/2$ and keeps the half that still has a sign change, or collapses onto $m$ if $F(m) = 0$. The width halves each step.

On floats the bracket stops shrinking once $lo$ and $hi$ are adjacent, so "tight" means width $\le$ `Tol` or adjacent ends.

## Contracts

```ada
Pre  => Valid (Lo, Hi) and then Tol >= 0.0
Post => Valid (Lo, Hi)
          and then Lo'Old <= Lo and then Hi <= Hi'Old
          and then Converged = Tight (Lo, Hi, Tol)
```

`Valid`: both ends in `-Bound .. Bound` (`Bound = Long_Float'Last / 2`), `Lo <= Hi`, and a sign change.

## Assumes

- `F` has no side effects and returns finite values.

## Proved

- The result lies inside the original bracket and keeps a sign change.
- `Converged` is `True` exactly when the bracket is tight.
- Each step strictly shrinks the bracket: the midpoint lies strictly inside unless the ends are adjacent (`Lemma_Midpoint_Strict` in [Provopt.Float_Brackets](../../src/core/provopt-float_brackets.ads)).
- No overflow, NaN or infinity.
- Termination (`Always_Terminates`).

## Not proved

- That a real root exists: continuity is not modeled; only the sign change is guaranteed.
- The number of steps. Tests show at most 2,098 take `[-Bound, Bound]` to adjacent floats.
- That the bracket is within any epsilon of a true root.
