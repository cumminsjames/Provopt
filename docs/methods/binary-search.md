# Binary search

<div align="center">

| [📄 Specification](../../src/search/provopt-binary_search.ads) | [⚙️ Implementation](../../src/search/provopt-binary_search.adb) | [💎 Proof level: Platinum](../proof-levels.md) |
|:---:|:---:|:---:|

</div>

## Math

In a sorted array $A$, compare $A(mid)$ with `Value` and discard the half that cannot hold it. The loop keeps $A(i) <$ `Value` for $i <$ `Lo` and $A(i) >$ `Value` for $i >$ `Hi`, so `Value` can only be in `A (Lo .. Hi)`. That range halves each step: $O(\log n)$ comparisons.

## Contracts

```ada
Pre            => Is_Sorted (A),
Contract_Cases =>
  (Contains (A, Value)     =>
     Search'Result in A'Range and then A (Search'Result) = Value,
   not Contains (A, Value) => Search'Result = Not_Found)
```

## Proved

- If `Value` occurs in `A`, `Search` returns an index holding it.
- If not, it returns `Not_Found`.
- No overflow, even at `Positive'Last` indices.
- The loop terminates.

## Not proved

- The $O(\log n)$ bound on steps.
- Which index is returned when `Value` occurs more than once.
