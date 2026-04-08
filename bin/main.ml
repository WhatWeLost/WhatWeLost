open Cmdliner

let ingest_cmd =
  let input =
    let doc = "Path to a seed JSON file describing the target digital human." in
    Arg.(required & pos 0 (some string) None & info [] ~docv:"INPUT" ~doc)
  in
  let output =
    let doc = "Output path for the generated persona state JSON." in
    Arg.(required & pos 1 (some string) None & info [] ~docv:"OUTPUT" ~doc)
  in
  let run input output =
    let seed = What_we_lost.Json_io.load_seed input in
    let persona = What_we_lost.Persona_builder.build seed in
    What_we_lost.Json_io.save_persona output persona;
    Printf.printf "Wrote persona state for %s to %s\n" seed.name output
  in
  let doc = "Build a digital-human persona state from seed memories." in
  Cmd.v (Cmd.info "ingest" ~doc) Term.(const run $ input $ output)

let profile_cmd =
  let input =
    let doc = "Path to a seed JSON file describing the target digital human." in
    Arg.(required & pos 0 (some string) None & info [] ~docv:"INPUT" ~doc)
  in
  let run input =
    let seed = What_we_lost.Json_io.load_seed input in
    let persona = What_we_lost.Persona_builder.build seed in
    Printf.printf "Name: %s\n" persona.identity.name;
    (match persona.identity.role with
    | None -> ()
    | Some role -> Printf.printf "Role: %s\n" role);
    Printf.printf "Voice traits: %s\n" (String.concat ", " persona.voice_traits);
    Printf.printf "Memories indexed: %d\n" (List.length persona.salient_memories)
  in
  let doc = "Inspect the synthesized digital-human profile." in
  Cmd.v (Cmd.info "profile" ~doc) Term.(const run $ input)

let reply_cmd =
  let input =
    let doc = "Path to a seed JSON file describing the target digital human." in
    Arg.(required & pos 0 (some string) None & info [] ~docv:"INPUT" ~doc)
  in
  let prompt =
    let doc = "Prompt to send to the digital human." in
    Arg.(required & pos 1 (some string) None & info [] ~docv:"PROMPT" ~doc)
  in
  let run input prompt =
    let seed = What_we_lost.Json_io.load_seed input in
    let persona = What_we_lost.Persona_builder.build seed in
    let response = What_we_lost.Response_engine.reply persona prompt in
    print_endline response
  in
  let doc = "Generate a retrieval-based reply from the digital human." in
  Cmd.v (Cmd.info "reply" ~doc) Term.(const run $ input $ prompt)

let default_cmd =
  let doc = "Build digital humans from descriptions and conversations." in
  let info = Cmd.info "whatwelost" ~version:"0.1.0" ~doc in
  Cmd.group info [ ingest_cmd; profile_cmd; reply_cmd ]

let () = exit (Cmd.eval default_cmd)
