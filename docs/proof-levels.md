# Proof levels

Every method in Provopt is checked by [GNATprove](https://docs.adacore.com/spark2014-docs/html/ug/). Its **proof level** says how much has been proved about it.

## Levels

From weakest to strongest; each level includes everything below it.

| | Level | What is proved |
|:---:|---|---|
| 🪨 | **Stone** | Valid SPARK: the code is in the subset GNATprove can analyze. |
| 🥉 | **Bronze** | Initialization and data flow are correct: no variable is read before it is set. |
| 🥈 | **Silver** | No runtime errors: no overflow, out-of-range index, division by zero, NaN or infinity. |
| 🥇 | **Gold** | Key properties of the method are proved, beyond Silver. |
| 💎 | **Platinum** | Full functional correctness: the result is exactly what the specification says. |

> Generic methods are proved through instances in [src/proof/](../src/proof/) whose functions are opaque to the prover, so each proof holds for any function that meets the method's precondition.

## Status per method

| Area | Method | Level |
|---|---|---|
| [core](../src/core/) | [Float brackets](../src/core/provopt-float_brackets.ads) | 🥇 Gold |
| [root_finding](../src/root_finding/) | [Integer square root](methods/integer-sqrt.md) | 💎 Platinum |
| | [Bisection](methods/bisection.md) | 🥇 Gold |
| [search](../src/search/) | [Binary search](methods/binary-search.md) | 💎 Platinum |
| | [Ternary search](methods/ternary-search.md) | 💎 Platinum |
