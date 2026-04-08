open Types

let add_memory memories category source content weight =
  { category; source; content; weight } :: memories

let extract_voice_traits seed =
  let text_blocks =
    seed.descriptions
    @ seed.values
    @ seed.notes
    @ List.filter_map (fun s -> s) [ seed.role; seed.conversation_style; seed.mission ]
  in
  let tokens =
    text_blocks
    |> List.concat_map Utils.tokenize
    |> List.filter (fun token -> String.length token > 4)
    |> Utils.dedupe
  in
  Utils.take 10 tokens

let seed_memories seed =
  let memories = ref [] in
  List.iter
    (fun desc -> memories := add_memory !memories "description" "descriptions" desc 1.0)
    seed.descriptions;
  List.iter
    (fun value ->
      memories := add_memory !memories "value" "values" ("Belief: " ^ value) 1.1)
    seed.values;
  List.iter
    (fun note -> memories := add_memory !memories "note" "notes" note 0.8)
    seed.notes;
  List.iter
    (fun msg ->
      let weight = if String.lowercase_ascii msg.speaker = String.lowercase_ascii seed.name then 1.2 else 0.9 in
      memories := add_memory !memories "conversation" msg.speaker msg.text weight)
    seed.conversations;
  List.rev !memories

let build seed =
  {
    identity = seed;
    voice_traits = extract_voice_traits seed;
    salient_memories = seed_memories seed;
  }
