open Types

let overlap_score query content =
  let query_tokens = Utils.tokenize query in
  let content_tokens = Utils.tokenize content in
  let matches =
    List.fold_left
      (fun acc token -> if List.mem token content_tokens then acc + 1 else acc)
      0 query_tokens
  in
  float_of_int matches

let rank_memories persona query =
  persona.salient_memories
  |> List.map (fun memory ->
         let score = overlap_score query memory.content +. memory.weight in
         (score, memory))
  |> List.sort (fun (a, _) (b, _) -> Float.compare b a)

let top_memories persona query =
  rank_memories persona query
  |> List.filter (fun (score, _) -> score > 0.0)
  |> List.map snd
  |> Utils.take 4
