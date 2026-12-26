<p align="center">
  <img src="assets/logo.svg" alt="Provopt logo" width="55%">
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
- [Design by contract](#design-by-contract)
- [Formal proofs](#formal-proofs)
- [Getting started](#getting-started)
- [Layout](#layout)
- [License](#license)

## Introduction

Provopt is a library of optimization methods written in SPARK, the formally verifiable subset of Ada. Each method has a contract stating what it requires and what it guarantees, and GNATprove proves that the code meets that contract for every valid input, not just the ones tested. Each method's [proof level](docs/proof-levels.md) says how much is proved.

## Methods

Provopt currently has four methods. Each one works by repeatedly narrowing a range.

| Method | What it does | Works on | Proof level |
|---|---|---|---|
| [Binary search](docs/methods/binary-search.md) | Finds a value in a sorted array, or reports that it is absent | Integers | 💎 Platinum |
| [Integer square root](docs/methods/integer-sqrt.md) | Computes the square root of a natural number, rounded down | Integers | 💎 Platinum |
| [Ternary search](docs/methods/ternary-search.md) | Finds where a function that falls and then rises is smallest | Integers | 💎 Platinum |
| [Bisection](docs/methods/bisection.md) | Narrows down where a function changes sign, to locate a root | Floating point | 🥇 Gold |

The proof level says how much GNATprove has proved about a method:

- 💎 **Platinum:** the result is fully specified and proved correct. For example, ternary search always returns a point where the function is smallest.
- 🥇 **Gold:** key properties are proved, but not everything you might want to know about the result. Bisection always returns a range within the original one where the function still changes sign, but it is not proved that the range contains an exact root.

Both levels also rule out runtime errors such as overflow. See [proof levels](docs/proof-levels.md) for the full scale. Each method's page explains the math, its contract, and what is and isn't proved.

## Design by contract

A contract is part of a method's specification. The **precondition** is what the caller must supply, and the **postcondition** is what the method guarantees in return. For example, [binary search](src/search/provopt-binary_search.ads):

```ada
function Search (A : Int_Array; Value : Integer) return Natural
with
  Pre            => Is_Sorted (A),
  Contract_Cases =>
    (Contains (A, Value)     =>
       Search'Result in A'Range and then A (Search'Result) = Value,
     not Contains (A, Value) => Search'Result = Not_Found);
```

- **Precondition:** the array is sorted.
- **Postcondition**, split into two cases: if the value is in the array, the result is an index where it occurs; if not, the result is `Not_Found`.

### What you need to ensure

The guarantee holds only if the caller meets the precondition, and the default build doesn't check contracts at run time. If you pass binary search an unsorted array, it can return a wrong answer without raising an error. If your own code is in SPARK, GNATprove can check that each call meets the precondition.

Ternary search and bisection also rely on the function you supply: it must have no side effects, and for bisection it must return finite values.

## Formal proofs

A test checks a contract on chosen inputs. A proof shows that it holds for every input that meets the precondition. [GNATprove](https://docs.adacore.com/spark2014-docs/html/ug/) does this without running the code: it turns the contract, and every possible runtime error, into logical formulas, and automated theorem provers check that each one always holds.

Loops need help, because the prover can't step through an unknown number of iterations. A **loop invariant** states what is true on every iteration. These are from the [binary search body](src/search/provopt-binary_search.adb):

```ada
pragma Loop_Invariant
  (for all I in A'Range => (if I < Lo then A (I) < Value));
pragma Loop_Invariant
  (for all I in A'Range => (if I > Hi then A (I) > Value));
pragma Loop_Variant (Decreases => Hi - Lo);
```

For example, searching for 7 takes three iterations:

<p align="center">
  <img src="assets/binary-search-invariant.svg" alt="Binary search for 7 in the array 2, 3, 5, 7, 11, 13. On each iteration, values left of Lo are too small and values right of Hi are too large. The range between them shrinks until 7 is found at index 4." width="80%">
</p>

GNATprove shows that the invariants hold on the first iteration and that each iteration preserves them. Everything left of `Lo` is then too small and everything right of `Hi` too large, so once `Lo` passes `Hi` the value can't be in the array and `Not_Found` is correct. The **loop variant** shows that the loop terminates: `Hi - Lo` shrinks on every iteration.

A proof guarantees only what the contract states. The [proof levels](docs/proof-levels.md) show how much that is for each method.

## Getting started

You can build the library, run the examples and tests, and check the proofs yourself. The only tool you need to install first is [Alire](https://alire.ada.dev), the Ada package manager, which provides `alr`. It downloads the compiler and the prover for you. Run all commands from the root of the repository.

### Build the library

Get the source, select the compiler version Provopt is tested with, and build. `--local` applies the compiler choice to this project only:

```sh
git clone https://github.com/cumminsjames/provopt.git
cd provopt
alr toolchain --select --local gnat_native=16.1.0 gprbuild
alr build
```

### Use it in your project

Provopt isn't in the Alire index yet, so add it to your own Alire project by its URL:

```sh
alr with provopt --use=https://github.com/cumminsjames/provopt.git
```

Then `with` the package for the method you want:

```ada
with Ada.Text_IO;
with Provopt.Binary_Search; use Provopt.Binary_Search;

procedure Main is
   Primes : constant Int_Array := (2, 3, 5, 7, 11, 13);
begin
   Ada.Text_IO.Put_Line (Search (Primes, 7)'Image);  --  4
end Main;
```

### Run the examples

There is one small demo program per method in [examples/](examples/), which is a good place to see how each method is called. Build them all, then run one:

```sh
alr exec -- gprbuild -P examples/provopt_examples.gpr
./examples/bin/bisection_demo
```

### Check the proofs

This runs GNATprove on the whole library. The command fails if anything is left unproved.

```sh
(cd prove && alr exec -- gnatprove -P ../provopt.gpr -j0)
```

It runs from `prove/`, a separate Alire crate that pins GNATprove 16.1.0, so that the library itself doesn't depend on the prover. `-j0` uses all your processor cores.

**macOS:** if `gnatprove` crashes with `unexpected character 'd'`, run `brew install gmp`.

### Run the tests

The unit tests are built with contract checking turned on, so preconditions and postconditions are also checked as the code runs:

```sh
alr exec -- gprbuild -P tests/provopt_tests.gpr
./tests/bin/test_search
./tests/bin/test_root_finding
```

Once the tests are built, you can also compare Provopt's results with those of SciPy, NumPy and Python's standard library. This needs Python with SciPy installed (`python3 -m pip install scipy`):

```sh
python3 tests/scipy/compare.py
```

## Layout

```text
src/              the library, one package per method
  search/         binary search, ternary search
  root_finding/   integer square root, bisection
  core/           code shared between methods
  proof/          instances of generic methods, used only for proofs
prove/            separate Alire crate that pins GNATprove
tests/            unit tests and the SciPy comparison
examples/         one demo program per method
docs/             proof levels, and a page for each method
```

Each package in `src/` is split into two files. The specification (`.ads`) declares the method and its contract, so it is the file to read if you want to use a method. The body (`.adb`) holds the implementation, along with the loop invariants that help GNATprove prove it.

Ternary search and bisection are generic: they work on a function that you supply. GNATprove can only analyze a generic once it is given a specific function, so `src/proof/` supplies one whose body is hidden from the prover. The proof then can't rely on what that particular function does. This folder is left out of the normal library build.

## License

Apache-2.0 — see [LICENSE](LICENSE).