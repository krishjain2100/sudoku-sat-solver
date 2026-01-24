# Sudoku SAT Solver

A SAT-based solver for 9×9 and 16×16 Sudoku puzzles using CNF encoding and Z3.

## Overview

This project converts Sudoku puzzles to CNF clauses, solves them using Z3, and decodes the solution back to a grid. It also checks solution uniqueness.

## Files

### Core Implementation
- **`sudoku2cnf.ml`** — Encodes Sudoku puzzle to DIMACS CNF format
- **`model2grid.ml`** — Decodes Z3 SAT model back to Sudoku grid
- **`multichecker.ml`** — Checks solution uniqueness by adding negated solution clause

### Provided
- **`check_sudoku.ml`** — Validates Sudoku solution (provided by course staff)
- **`input.txt`** — Input puzzle file

## Input Format

- **9×9**: Use digits `1-9` with `.` for empty cells
- **16×16**: Use `0-9` and `A-F` (hex) with `.` for empty cells
- One row per line, no spaces

Example (9×9):
```
.6.3..8.4
537.9....
...
```

Example (16×16):
```
0123456789ABCDEF
456789ABCDEF0123
...
```

## CNF Encoding

Variables: `X[i,j,k]` = cell `(i,j)` contains value `k`
- Variable number: `n² × i + n × j + k`

### Constraints
1. **Cell**: Each cell has exactly one value
   - At least one: `(X[i,j,1] ∨ ... ∨ X[i,j,n])`
   - At most one: `(¬X[i,j,k1] ∨ ¬X[i,j,k2])` for all pairs

2. **Row**: Each value appears exactly once per row
3. **Column**: Each value appears exactly once per column  
4. **Block**: Each value appears exactly once per √n × √n block


## How to Use

### Build
```bash
make all          # Compile all executables
```

### Run Full Pipeline
```bash
make run          # Encode → Solve → Decode → Verify uniqueness
```

This executes:
1. `sudoku2cnf` — generates `clauses.cnf`
2. Z3 solver — produces `sat_out.txt`
3. `model2grid` — creates `output.txt` with solution
4. Z3 again — checks uniqueness via `extra_clause.cnf`
5. `multichecker` — reports if solution is unique
6. `check_sudoku` — validates solution correctness

### Clean
```bash
make clean        # Remove all generated files
```

## Pipeline Stages
```
input.txt → sudoku2cnf → clauses.cnf → z3 → sat_out.txt → model2grid → output.txt → extra_clause.cnf → z3 → multichecker → check_sudoku (validation)
```

## Output

- **If solvable**: `output.txt` contains the complete grid
- **If unsolvable**: `output.txt` is empty, terminal shows "No solution found"
- **Uniqueness**: Terminal shows "Solution is unique" or "Solution is not unique"
- **Validation**: Terminal shows "pass: Valid Solution." or error message

## Uniqueness Checking

After finding a solution, the pipeline:
1. Adds a clause negating the found solution to `extra_clause.cnf`
2. Runs Z3 again to check if another solution exists
3. If UNSATISFIABLE → solution is unique; if SATISFIABLE → multiple solutions exist

## Requirements

- OCaml compiler
- Z3 SAT solver (must be in system PATH)
- Standard Unix environment (Linux/macOS)

## Timeout

The full pipeline has a 10-second timeout via `make run`.

## Edge Cases

1. **No solution**: Empty `output.txt`, message to stderr
2. **Multiple solutions**: Detected and reported by `multichecker`