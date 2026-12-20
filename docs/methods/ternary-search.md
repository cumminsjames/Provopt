# Ternary search

<div align="center">

| [📄 Specification](../../src/search/provopt-ternary_search.ads) | [⚙️ Implementation](../../src/search/provopt-ternary_search.adb) | [💎 Proof level: Platinum](../proof-levels.md) |
|:---:|:---:|:---:|

</div>

## Math

$F$ is unimodal on $[lo, hi]$ if, for some $m$, it strictly decreases on $[lo, m]$ and strictly increases on $[m, hi]$. Take $m_1 < m_2$ at the inner thirds:

- $F(m_1) < F(m_2)$ means $m < m_2$, so drop $[m_2, hi]$.
- Otherwise $m > m_1$, so drop $[lo, m_1]$.

Each step removes about a third: $O(\log n)$ steps. Once at most three points are left, scan them.

## Contracts

```ada
Pre  => Lo <= Hi and then Is_Unimodal (Lo, Hi),
Post => Arg_Min'Result in Lo .. Hi
          and then (for all X in Lo .. Hi => F (Arg_Min'Result) <= F (X))
```

Checking `Is_Unimodal` at run time costs $O((hi - lo)^3)$ calls to $F$.

## Assumes

- `F` has no side effects.

## Proved

- `Arg_Min` returns a point of `[Lo, Hi]` where `F` is smallest, for any `F` that meets the precondition.
- No overflow, even for `Lo = Integer'First` and `Hi = Integer'Last`.
- The loop terminates.

## Not proved

- The $O(\log n)$ bound on steps.
