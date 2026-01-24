open Printf

let read inFile =
  let rec loop () =
    try
      Scanf.bscanf inFile " %s" (fun token ->
        match token with
        | "v" | "s" -> loop ()
        | "SATISFIABLE" -> true
        | "UNSATISFIABLE" -> false
        | _ -> loop ()
      )
    with End_of_file -> false
  in
  loop ()

let () =
  let filename = "sat_out_new.txt" in
  let fin = Scanf.Scanning.from_file filename in
  let solved = read fin in
  Scanf.Scanning.close_in fin;
  
  if solved then eprintf  "\nSolution is not unique\n\n"
  else eprintf "\nSolution is unique\n\n";

