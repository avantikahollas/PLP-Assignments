## Build

Ensure you are in the project root (directory that contains `FORTH.cabal`). Then build with:

```
cabal build
```

Note: older versions of this project constrained `base` tightly (e.g. `<4.11`), which caused dependency resolution failures on newer GHCs. I relaxed the upper bound in `FORTH.cabal` to allow `base <5` so the package builds with recent GHC/base versions.

## Running the executable on a test file

The executable reads a `.4TH` file containing a FORTH program and prints output to stdout.

Example:

```
cabal run FORTH -- tests/t1.4TH
```

The program prints the interpreter output exactly. If the final stack is non-empty, the program prints a stack-not-empty message after the output.

## Unit tests

Run HSpec unit tests with `runhaskell`:

```
runhaskell ValSpec.hs
runhaskell EvalSpec.hs
runhaskell InterpretSpec.hs
```

Running `runhaskell InterpretSpec.hs` directly may fail with errors like "Could not load module 'Flow'" because GHC hides packages installed via Cabal by default. Run tests inside the project's Cabal environment so all declared dependencies are available:

```
cabal v2-exec -- runhaskell InterpretSpec.hs
# or run all test-suites (once configured):
cabal test
```

## Functional tests

There are 10 functional tests in `tests/`:

- `t1.4TH` .. `t10.4TH` — input programs
- `t1.out` .. `t10.out` — expected output files

To run and compare program output to expected files, build once and then execute the binary (this avoids build logs in stdout):

```
cabal build
cabal exec -- FORTH tests/t1.4TH > /tmp/actual1.out
diff -u tests/t1.out /tmp/actual1.out
```

I used the same approach to validate all ten tests during development.

## Notable implementation/decisions

- `Main.hs`: now prints program output and, if the stack is not empty at the end, prints a message and the stack contents.
- `Eval.hs`: added arithmetic operators `+`, `-`, `/`, `^` and built-ins `EMIT`, `CR`, `STR`, `CONCAT2`, `CONCAT3`.
- Unit tests (`*.hs`) and functional tests (`tests/*`) added/updated.
- Operand order: the interpreter pushes tokens onto the stack in left-to-right order. To make binary operators act in the intuitive FORTH way (where the first pushed value is the left operand), I implemented operators in `Eval.hs` to use the correct operand order. `eval` treats a stack of `(x:y:tl)` as meaning `y` is the left operand and `x` is the right operand.
- Exact output matching and trailing newlines: unit and functional tests expect exact byte-for-byte matches. Initially some `.out` files lacked a trailing newline while the program printed one (or vice versa). I changed `Main.hs` to print the program output without automatically appending a trailing newline so the expected `.out` files can be written precisely. 
