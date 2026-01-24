open List
open Printf

let n = ref 9

let id_n () = init !n (fun i -> i)
let id_n_1 () = init !n (fun i -> i+1)
let varNum i j k = !n * !n * i + !n * j + k


let digitToChar d =
  if !n = 9 then
    char_of_int (d + int_of_char '0')  
  else
    let bef = d - 1 in  
    if bef < 10 then char_of_int (bef + int_of_char '0')
    else char_of_int (bef - 10 + int_of_char 'A')

let read_model () =
  let inFile = Scanf.Scanning.from_file "sat_out.txt" in
  let rec loop solved acc =
    try
      Scanf.bscanf inFile " %s" (fun s ->
        match s with
        | "SATISFIABLE"   -> loop true acc
        | "UNSATISFIABLE" -> Scanf.Scanning.close_in inFile; (false, [])
        | "0"             -> Scanf.Scanning.close_in inFile; (solved, acc)
        | "s" | "v"       -> loop solved acc
        | _ -> loop solved ((int_of_string s) :: acc))
    with End_of_file -> Scanf.Scanning.close_in inFile; (solved, acc)
  in
  loop false []

let processCNF inFile outFile =
  let header = input_line inFile in
  let parts = String.split_on_char ' ' (String.trim header) in
  (match rev parts with
   | clauseCount :: rest ->
       let newCount = int_of_string clauseCount + 1 in
       let newHeader = String.concat " " (rev (string_of_int newCount :: rest)) in
       fprintf outFile "%s\n" newHeader
   | _ -> ());
  try
    while true do
      fprintf outFile "%s\n" (input_line inFile)
    done
  with End_of_file -> ()

let printGrid fout vars =
  let sz = !n * !n * !n in
  let arr = Array.make (sz + 1) 0 in
  List.iter (fun x -> arr.(abs x) <- x) vars;

  List.iter (fun i ->
    List.iter (fun j ->
      List.iter (fun k ->
        if arr.(varNum i j k) > 0 then fprintf fout "%c" (digitToChar k)
      ) (id_n_1 ())
    ) (id_n ());
    fprintf fout "\n"
  ) (id_n ())


let () =

  let inFile = open_in "input.txt" in
  let first = input_line inFile in
  n := String.length first;
  close_in inFile;

  let (solved, model) = read_model () in
  let fout = open_out "output.txt" in
  
  if not solved then begin
    eprintf "\nNo solution found\n\n";
    close_out fout;
  end 
  else begin
    let inCNF = open_in "clauses.cnf" in
    let outCNF = open_out "extra_clause.cnf" in
    processCNF inCNF outCNF;
    
    iter (fun x -> fprintf outCNF "%d " (-x)) model;
    fprintf outCNF "0\n";
    close_in inCNF; 
    close_out outCNF;

    printGrid fout model;
    close_out fout;

  end