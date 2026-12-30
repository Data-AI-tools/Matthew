# Matthew

Talk with him, he remembers what matters.

You tell Matthew about your life: a relationship, your studies, an important project. He answers, asks one question at a time, and keeps a record of each part of your life, with its moments, their dates and the people in them. When something you told him months ago sheds light on today, he brings it back. Everything stays on your machine. He is written in [Hesychia](https://github.com/The-Hesychia-language/Hesychia).

![Matthew holding a conversation](images/matthew.png)

**Status:** first version. The tests run on Linux; it has not been tried on a Mac yet.

## Open Matthew

With [Hesychia](https://github.com/The-Hesychia-language/Hesychia#install) v0.3.0 or newer:

```sh
git clone https://github.com/Data-AI-tools/Matthew.git && cd Matthew && hsy run
```

The page opens at http://127.0.0.1:4444/. Next time, `hsy run` in this folder is enough; `git pull` first gets the latest Matthew. He stops by himself a few seconds after you close his last tab.

To run Matthew in containers, with his model and everything he needs, use [Cephas](https://github.com/Data-AI-tools/Cephas).

## Give him a model

Matthew needs a local model to talk. The one Maria, Joseph, Paul and John use works for him too: [Qwen3-4B-Q4_K_M.gguf](https://huggingface.co/unsloth/Qwen3-4B-GGUF/resolve/main/Qwen3-4B-Q4_K_M.gguf) (2.5 GB, Apache 2.0 licence). In the page: Options, “Choose a model”, then open the folder where it is. The model reads its instructions once, which is slow. After that, on the 4-core Linux machine used for testing, an answer took 10 to 25 seconds, and the notes that follow about as long; you can write your next message meanwhile.

## Talk to him

| You say | Matthew |
| --- | --- |
| “Clara had her baby on Sunday” | answers, asks a question, then shows what he noted and where |
| “What did I tell you about Clara?” | answers from the records, which you can see under the answer |
| “What do you notice?”, “How have I changed since spring?” | puts your moments side by side: what comes back, what changed |
| “Let's talk about my studies” | goes deeper into this record |
| “No, it was in May” | corrects what he just noted |
| “Put it in Work”, “Rename Work to The bank”, “Merge Work into The bank”, “Delete Work” | arranges the records |
| “Remember that my exam is on 12 June” | notes it, without a conversation |
| “Export” | hands you the JSON file |

The left side keeps your records and the people in them. A record opens on its summary; its moments are behind a button, and each one can be corrected or forgotten. When something is no longer true, Matthew says so and keeps the earlier moment, with the day it ended.

Matthew is a program, not a therapist: he makes no diagnosis. When a message suggests that somebody is in danger, he does not go into it, and asks you to turn to a professional. He can miss it: do not rely on him in an emergency.

## The JSON file

```json
{
  "records": [
    {
      "title": "Clara",
      "summary": "Your sister Clara lives in Nantes. You saw her again after her son was born.",
      "characters": [
        {
          "name": "Clara",
          "known": ["Your sister Clara lives in Nantes."]
        }
      ],
      "memories": [
        {
          "memory": "Your sister Clara lives in Nantes.",
          "on": "2026-12-29",
          "until": "",
          "people": ["Clara"],
          "said": "My sister Clara lives in Nantes"
        }
      ]
    }
  ]
}
```

`on` is the day you told it, `until` the day it stopped being true, and `said` your own words: read the file before you share it. The conversation is not in it. “+ Import a file” reads it back.

How it works, the options and the tests are in [DEV_DOC.md](DEV_DOC.md).
