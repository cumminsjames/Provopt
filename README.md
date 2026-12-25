<p align="center">
  <img src="assets/logo.svg" alt="Provopt logo" width="40%">
</p>

<p align="center">
  <a href="https://github.com/cumminsjames/provopt/actions/workflows/build-and-test.yml">
    <img
      src="https://img.shields.io/github/actions/workflow/status/cumminsjames/provopt/build-and-test.yml?branch=main&style=flat-square&label=tests"
      alt="Tests status"
    />
  </a>
  <a href="https://github.com/cumminsjames/provopt/actions/workflows/prove.yml">
    <img
      src="https://img.shields.io/github/actions/workflow/status/cumminsjames/provopt/prove.yml?branch=main&style=flat-square&label=proofs"
      alt="Proofs status"
    />
  </a>
  <a href="https://github.com/cumminsjames/provopt/releases/latest">
    <img
      src="https://img.shields.io/github/v/release/cumminsjames/provopt?style=flat-square"
      alt="Latest release"
    />
  </a>
  <img
    src="https://img.shields.io/badge/Ada%2FSPARK-2022-blue?style=flat-square&logo=ada"
    alt="Ada/SPARK 2022"
  />
  <a href="https://github.com/cumminsjames/provopt/blob/main/LICENSE">
    <img
      src="https://img.shields.io/github/license/cumminsjames/provopt?style=flat-square"
      alt="Apache-2.0 License"
    />
  </a>
</p>

**Provopt** (*proved optimization*) is a library of optimization methods in Ada/SPARK, each formally verified with GNATprove.

## Contents

- [Introduction](#introduction)
- [Methods](#methods)
- [Build, prove, test](#build-prove-test)
- [Layout](#layout)
- [License](#license)

## Introduction

Provopt is a library of optimization methods written in SPARK, the formally verifiable subset of Ada. It follows design by contract: each method's specification states what the caller must supply (precondition) and what the result guarantees (postcondition), and GNATprove checks that the code meets these contracts for every input, not just the ones tested. Each method's [proof level](docs/proof-levels.md) says how much is proved.

## Methods

| Method | Arithmetic | Proof level | Docs |
|---|---|---|---|
| Binary search | Integer | 💎 Platinum | [binary-search.md](docs/methods/binary-search.md) |
| Integer square root | Integer | 💎 Platinum | [integer-sqrt.md](docs/methods/integer-sqrt.md) |
| Ternary search | Integer | 💎 Platinum | [ternary-search.md](docs/methods/ternary-search.md) |
| Bisection | Floating point | 🥇 Gold | [bisection.md](docs/methods/bisection.md) |

Proof levels are defined in [docs/proof-levels.md](docs/proof-levels.md).

## Build, prove, test

Requires [Alire](https://alire.ada.dev), which fetches the compiler and prover.

```sh
alr toolchain --select gnat_native=16.1.0 gprbuild
alr build

# Proofs (pins GNATprove 16.1.0)
(cd prove && alr exec -- gnatprove -P ../provopt.gpr -j0)

# Tests
alr exec -- gprbuild -P tests/provopt_tests.gpr
./tests/bin/test_search && ./tests/bin/test_root_finding
python tests/scipy/compare.py   # needs scipy

# Examples
alr exec -- gprbuild -P examples/provopt_examples.gpr
./examples/bin/bisection_demo
```

**macOS:** if `gnatprove` crashes with `unexpected character 'd'`, run `brew install gmp`.

## Layout

```text
src/        one package per method; contracts live in the .ads specs
prove/      proof crate pinning GNATprove
tests/      unit tests and SciPy comparison
examples/   one demo per method
docs/       proof levels and per-method notes
```

## License

Apache-2.0 — see [LICENSE](LICENSE).