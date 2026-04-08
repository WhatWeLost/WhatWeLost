open Types

let join_with_semicolon xs = String.concat "; " xs

let voice_prefix persona =
  let style =
    match persona.identity.conversation_style with
    | None -> "measured"
    | Some value -> value
  in
  Printf.sprintf "%s speaks in a %s voice." persona.identity.name style

let memory_summary memories =
  memories
  |> List.map (fun memory -> memory.content)
  |> join_with_semicolon

let values_sentence values =
  match values with
  | [] -> None
  | xs -> Some ("Core values: " ^ join_with_semicolon xs ^ ".")

let reply persona prompt =
  let memories = Retrieval.top_memories persona prompt in
  let identity = persona.identity in
  let intro =
    match identity.role with
    | None -> Printf.sprintf "I am %s." identity.name
    | Some role -> Printf.sprintf "I am %s, %s." identity.name role
  in
  let mission =
    match identity.mission with
    | None -> None
    | Some mission -> Some ("Purpose: " ^ mission ^ ".")
  in
  let memory_block =
    match memories with
    | [] ->
        "I do not have a closely matching memory for that prompt, so I will answer from the standing profile."
    | xs -> "Relevant memories: " ^ memory_summary xs ^ "."
  in
  let traits =
    match persona.voice_traits with
    | [] -> None
    | xs -> Some ("Voice traits: " ^ join_with_semicolon xs ^ ".")
  in
  let parts =
    [ Some intro; mission; Some (voice_prefix persona); traits; values_sentence identity.values; Some memory_block ]
  in
  String.concat "\n" (List.filter_map (fun x -> x) parts)
