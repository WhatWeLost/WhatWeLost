type message = {
  speaker : string;
  text : string;
  timestamp : string option;
}

type persona_seed = {
  name : string;
  role : string option;
  conversation_style : string option;
  mission : string option;
  descriptions : string list;
  values : string list;
  conversations : message list;
  notes : string list;
}

type memory = {
  category : string;
  source : string;
  content : string;
  weight : float;
}

type persona = {
  identity : persona_seed;
  voice_traits : string list;
  salient_memories : memory list;
}
