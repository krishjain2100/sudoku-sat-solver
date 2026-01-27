open Printf

(* Checks if string starts with "un" *)
let unsat_check s = let lower = String.lowercase_ascii s in String.starts_with ~prefix:"un" lower

(* Checks if string starts with "sat" *)
let sat_check s = let lower = String.lowercase_ascii s in (String.starts_with ~prefix:"sat" lower)

(* Read sat output from sat_out_new.txt to check for multiple solutions *)
let read inFile =
  let rec loop () =
    try
      Scanf.bscanf inFile " %s" (fun token ->
        if(unsat_check token) then false
        else if(sat_check token) then true
        else
          match token with
          | "v" | "s" -> loop ()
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

