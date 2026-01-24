open List
open Printf

let n = ref 9
let m = ref 3

let id_n () = init !n (fun i -> i)
let id_n_1 () = init !n (fun i -> i+1)
let id_m () = init !m (fun i -> i)
let mult_m () = init !m (fun i -> i * !m)

let varNum i j k = !n * !n * i + !n * j + k

let negPairs lst = concat_map (
  fun x -> map (
    fun y -> [-x; -y]) (
      filter ((<) x) lst)
  ) lst

let charToDigit c =
  match c with
  | '1'..'9' when !n = 9 -> int_of_char c - int_of_char '0'  
  | '0'..'9' when !n = 16 -> (int_of_char c - int_of_char '0') + 1  
  | 'A'..'F' when !n = 16 -> (int_of_char c - int_of_char 'A' + 10) + 1
  | _ -> -1 

let readInput () =
  let inFile = open_in "input.txt" in
  let first = input_line inFile in
  n := String.length first;
  m := int_of_float(sqrt(float_of_int !n));
  close_in inFile;

  let inFile = open_in "input.txt" in
  let res = concat_map (fun i ->
    let line = input_line inFile in
    concat_map (fun j ->
      let c = String.get line j in
      let vars = map (varNum i j) (id_n_1()) in
      match charToDigit c with
      | -1 -> vars :: negPairs vars  
      | x -> map (fun k -> if k = x then [varNum i j k] else [-varNum i j k]) (id_n_1())
    ) (id_n())
  ) (id_n()) in
  close_in inFile; res

let rowCons () = concat_map (
  fun i -> concat_map (
    fun k -> 
      let vars = map (fun j -> varNum i j k) (id_n()) in
      vars :: negPairs vars
  ) (id_n_1())) 
(id_n())

let colCons () = concat_map (
  fun j -> concat_map (
    fun k -> 
      let vars = map (fun i -> varNum i j k) (id_n()) in
      vars :: negPairs vars
  ) (id_n_1())) 
(id_n())

let blockCons () = concat_map (
  fun x -> concat_map (
    fun y -> concat_map (
      fun k -> 
        let vars = concat_map (fun i -> map (fun j -> varNum (x + i) (y + j) k) (id_m())) (id_m()) in
        vars :: negPairs vars
    ) (id_n_1())
  ) (mult_m())) (mult_m())


let writeOutput clauses =
  let outFile = open_out "clauses.cnf" in
  fprintf outFile "p cnf %d %d\n" (!n * !n * !n) (length clauses);
  iter (fun x -> iter (fprintf outFile "%d ") x; fprintf outFile "0\n") clauses;
  close_out outFile

let () = 
  let inputClauses = readInput() in
  let clauses = inputClauses @ rowCons() @ colCons() @ blockCons() in
  writeOutput clauses