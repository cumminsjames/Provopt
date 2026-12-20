# Integer square root

<div align="center">

| [📄 Specification](../../src/root_finding/provopt-integer_sqrt.ads) | [⚙️ Implementation](../../src/root_finding/provopt-integer_sqrt.adb) | [💎 Proof level: Platinum](../proof-levels.md) |
|:---:|:---:|:---:|

</div>

## Math

$\lfloor \sqrt{N} \rfloor$ is the unique $R$ with $R^2 \le N < (R+1)^2$. Bisect $[lo, hi)$ keeping $lo^2 \le N < hi^2$, starting from $[0, N + 1)$, until $hi = lo + 1$. Squares are taken in 64 bits, as $(2^{31})^2$ overflows `Integer`.

## Contracts

```ada
Post => Square (Wide (Isqrt'Result)) <= Long_Long_Integer (N)
          and then Long_Long_Integer (N) < Square (Wide (Isqrt'Result) + 1)
```

## Proved

- The result is $\lfloor \sqrt{N} \rfloor$ for every `N` in `Natural`.
- No overflow.
- The loop terminates.

## Not proved

- The $O(\log N)$ bound on steps.
