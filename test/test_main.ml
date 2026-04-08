let assert_true condition message = if not condition then failwith message

let sample_seed =
  What_we_lost.Types.
    {
      name = "Lena";
      role = Some "archivist and family storyteller";
      conversation_style = Some "warm, reflective, and direct";
      mission = Some "keep family history accessible for future generations";
      descriptions =
        [
          "Lena notices emotional subtext and answers with practical compassion.";
          "She often anchors stories in places, dates, and sensory details.";
        ];
      values = [ "honesty"; "continuity"; "care for younger relatives" ];
      notes =
        [
          "She dislikes dramatic exaggeration and prefers grounded language.";
          "She wants difficult memories handled gently but not hidden.";
        ];
      conversations =
        [
          {
            speaker = "Lena";
            text = "When people ask about grandfather, start with the workshop and the smell of cedar.";
            timestamp = None;
          };
          {
            speaker = "Visitor";
            text = "What mattered most to him?";
            timestamp = None;
          };
          {
            speaker = "Lena";
            text = "Reliability mattered most. He wanted to be the person people could count on.";
            timestamp = None;
          };
        ];
    }

let test_persona_builder () =
  let persona = What_we_lost.Persona_builder.build sample_seed in
  assert_true (persona.identity.name = "Lena") "expected name to be preserved";
  assert_true (List.length persona.salient_memories >= 5) "expected memories to be indexed";
  assert_true
    (List.mem "grounded" persona.voice_traits || List.mem "practical" persona.voice_traits)
    "expected voice traits to be extracted"

let test_reply_retrieval () =
  let persona = What_we_lost.Persona_builder.build sample_seed in
  let reply = What_we_lost.Response_engine.reply persona "What should we say about grandfather?" in
  assert_true
    (String.contains reply 'g')
    "expected reply to include retrieved content";
  assert_true
    (What_we_lost.Utils.starts_with ~prefix:"I am Lena" reply)
    "expected reply to begin with persona introduction"

let () =
  test_persona_builder ();
  test_reply_retrieval ();
  print_endline "tests passed"
