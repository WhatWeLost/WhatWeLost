open Yojson.Safe.Util
open Types

let message_of_json json =
  {
    speaker = json |> member "speaker" |> to_string;
    text = json |> member "text" |> to_string;
    timestamp =
      (match json |> member "timestamp" with
      | `Null -> None
      | value -> Some (to_string value));
  }

let persona_seed_of_json json =
  {
    name = json |> member "name" |> to_string;
    role =
      (match json |> member "role" with `Null -> None | value -> Some (to_string value));
    conversation_style =
      (match json |> member "conversation_style" with
      | `Null -> None
      | value -> Some (to_string value));
    mission =
      (match json |> member "mission" with `Null -> None | value -> Some (to_string value));
    descriptions = json |> member "descriptions" |> to_list |> List.map to_string;
    values = json |> member "values" |> to_list |> List.map to_string;
    conversations = json |> member "conversations" |> to_list |> List.map message_of_json;
    notes = json |> member "notes" |> to_list |> List.map to_string;
  }

let json_of_memory memory =
  `Assoc
    [
      ("category", `String memory.category);
      ("source", `String memory.source);
      ("content", `String memory.content);
      ("weight", `Float memory.weight);
    ]

let json_of_persona persona =
  let identity = persona.identity in
  `Assoc
    [
      ("name", `String identity.name);
      ( "role",
        match identity.role with None -> `Null | Some value -> `String value );
      ( "conversation_style",
        match identity.conversation_style with None -> `Null | Some value -> `String value );
      ("mission", match identity.mission with None -> `Null | Some value -> `String value);
      ("descriptions", `List (List.map (fun s -> `String s) identity.descriptions));
      ("values", `List (List.map (fun s -> `String s) identity.values));
      ("notes", `List (List.map (fun s -> `String s) identity.notes));
      ("voice_traits", `List (List.map (fun s -> `String s) persona.voice_traits));
      ("salient_memories", `List (List.map json_of_memory persona.salient_memories));
    ]

let load_seed path = Yojson.Safe.from_file path |> persona_seed_of_json

let save_persona path persona = Yojson.Safe.to_file path (json_of_persona persona)
