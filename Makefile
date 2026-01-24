OCAMLC := ocamlc
TARGETS := sudoku2cnf model2grid multichecker check_sudoku
TIMEOUT := 10

all: $(TARGETS)

sudoku2cnf: sudoku2cnf.ml
	@$(OCAMLC) -o $@ $<

model2grid: model2grid.ml
	@$(OCAMLC) -o $@ $<

multichecker: multichecker.ml
	@$(OCAMLC) -o $@ $<

check_sudoku: check_sudoku.ml
	@$(OCAMLC) -o $@ $<

cnf: sudoku2cnf
	@./sudoku2cnf

solve1: cnf
	@z3 -dimacs clauses.cnf > sat_out.txt

output: solve1 model2grid
	@./model2grid 

solve2: output
	@if [ -s output.txt ]; then \
		z3 -dimacs extra_clause.cnf > sat_out_new.txt; \
	fi

check: solve2 multichecker
	@if [ -s output.txt ]; then \
		./multichecker; \
	fi

validate: check check_sudoku
	@if [ -s output.txt ]; then \
		./check_sudoku output.txt input.txt; \
	else \
		echo "Skipping validation.\n"; \
	fi

run: clean all
	@timeout $(TIMEOUT)s $(MAKE) cnf solve1 output solve2 validate || true

clean: 
	@rm -f $(TARGETS) *.cmi *.cmo
	@rm -f clauses.cnf extra_clause.cnf sat_out.txt sat_out_new.txt output.txt

.PHONY: all cnf solve1 output solve2 check validate run clean