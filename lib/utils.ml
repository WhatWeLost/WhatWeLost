let read_file path =
  let ic = open_in_bin path in
  Fun.protect
    ~finally:(fun () -> close_in ic)
    (fun () ->
      let len = in_channel_length ic in
      really_input_string ic len)

let write_file path contents =
  let oc = open_out_bin path in
  Fun.protect
    ~finally:(fun () -> close_out oc)
    (fun () -> output_string oc contents)

let stopwords =
  [
    "a";
    "an";
    "and";
    "are";
    "as";
    "at";
    "be";
    "but";
    "by";
    "for";
    "from";
    "he";
    "her";
    "his";
    "i";
    "in";
    "is";
    "it";
    "its";
    "me";
    "my";
    "of";
    "on";
    "or";
    "our";
    "she";
    "that";
    "the";
    "their";
    "them";
    "they";
    "this";
    "to";
    "us";
    "was";
    "we";
    "were";
    "will";
    "with";
    "you";
    "your";
  ]

let is_stopword token = List.mem token stopwords

let normalize_char = function
  | 'A' .. 'Z' as c -> Char.lowercase_ascii c
  | 'a' .. 'z' as c -> c
  | '0' .. '9' as c -> c
  | _ -> ' '

let tokenize text =
  text
  |> String.to_seq
  |> List.of_seq
  |> List.map normalize_char
  |> List.to_seq
  |> String.of_seq
  |> String.split_on_char ' '
  |> List.filter (fun token -> token <> "" && not (is_stopword token))

let dedupe strings =
  let tbl = Hashtbl.create 32 in
  List.filter
    (fun value ->
      if Hashtbl.mem tbl value then false
      else (
        Hashtbl.add tbl value ();
        true))
    strings

let take n xs =
  let rec loop acc remaining ys =
    match (remaining, ys) with
    | 0, _ | _, [] -> List.rev acc
    | _, x :: tl -> loop (x :: acc) (remaining - 1) tl
  in
  loop [] n xs

let starts_with ~prefix text =
  let prefix_len = String.length prefix in
  String.length text >= prefix_len
  && String.sub text 0 prefix_len = prefix
