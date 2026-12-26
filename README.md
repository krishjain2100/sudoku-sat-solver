# Sudoku SAT Solver

This project solves Sudoku puzzles by converting them into a SAT problem and using the Z3 solver. It works for both 9×9 puzzles and 16×16 puzzles.

## How It Works

The solver follows a simple procedure:
1. **Encode**: Convert the Sudoku puzzle into logical clauses (CNF format)
2. **Solve**: Let Z3 find an assignment that satisfies all clauses
3. **Decode**: Convert the SAT solution back into a Sudoku grid
4. **Verify**: Check that the solution is unique and valid

## Why the CNF Encoding is Correct

The key insight is that we can represent a Sudoku puzzle using Boolean variables where `X[i,j,k]` means "cell (i,j) contains value k". The variable number is computed as `n² × i + n × j + k`.

### The Four Types of Constraints

The encoding generates clauses that enforce four essential Sudoku rules:

#### 1. **Cell Constraints** (Given Clues + At Least/Most One Value)

For cells with given values, we directly encode them:
- If cell (i,j) must be k: set `X[i,j,k] = true`
- Block all other values: set `X[i,j,x] = false` for all x ≠ k

For empty cells, each must contain exactly one value:
- **At least one**: `(X[i,j,1] ∨ X[i,j,2] ∨ ... ∨ X[i,j,n])` 
- **At most one**: For every pair of values `(k₁, k₂)`, we add `(¬X[i,j,k₁] ∨ ¬X[i,j,k₂])`
  - This says "it can't be both k₁ AND k₂ at the same time"

**Why this works**: The "at least one" clause ensures we don't leave cells empty. The "at most one" clauses prevent multiple values in the same cell. Together, they guarantee exactly one value per cell.

#### 2. **Row Constraints** (Each Value Once Per Row)

For each row i and each value k:
- **At least once**: `(X[i,0,k] ∨ X[i,1,k] ∨ ... ∨ X[i,n-1,k])`
- **At most once**: For every pair of columns `(j₁, j₂)`, add `(¬X[i,j₁,k] ∨ ¬X[i,j₂,k])`

**Why this works**: We ensure value k appears at least once in row i (can't skip it) and at most once (can't duplicate it).

#### 3. **Column Constraints** (Each Value Once Per Column)

Same logic as rows, but for each column j and value k:
- **At least once**: `(X[0,j,k] ∨ X[1,j,k] ∨ ... ∨ X[n-1,j,k])`
- **At most once**: For every pair of rows `(i₁, i₂)`, add `(¬X[i₁,j,k] ∨ ¬X[i₂,j,k])`

#### 4. **Block Constraints** (Each Value Once Per √n × √n Block)

For each block and each value k:
- Gather all cells in that block
- **At least once**: At least one cell in the block contains k
- **At most once**: No two cells in the block contain k

**Why this works**: Same principle as rows and columns, but applied to each block region.


## Build Everything
```bash
make all
```

## Solve a Puzzle
```bash
make run
```

This runs the full pipeline and outputs:
- Whether a solution exists
- The completed grid (in `output.txt`)
- Whether the solution is unique
- Validation status


## Input Format

Create an `input.txt` file with your puzzle:

**9×9 puzzles**: Use digits 1-9 and `.` for empty cells
```
.6.3..8.4
537.9....
...
```

**16×16 puzzles**: Use 0-9 and A-F (hexadecimal), with `.` for empty cells
```
0123456789ABCDEF
456789ABCDEF0123
...
```

One row per line, no spaces between characters.

## Files

- **`sudoku2cnf.ml`**: Converts Sudoku → CNF clauses
- **`model2grid.ml`**: Converts SAT solution → Sudoku grid 
- **`multichecker.ml`**: Checks if the solution is unique
- **`Makefile`**: Build and run
- **`input.txt`**: Input grid

## Edge Cases

1. **No solution**: Empty `output.txt`, message to stderr
2. **Multiple solutions**: Detected and reported by `multichecker`

## Elaboration on multiple solution checking

After finding a solution, we check if it's the only one:
1. Add a clause that negates the found solution
2. Run Z3 again
3. If UNSAT → solution is unique
4. If SAT → multiple solutions exist

## Requirements

- OCaml compiler
- Z3 SAT solver (must be in your PATH)
- Unix-like environment (Linux/macOS)

