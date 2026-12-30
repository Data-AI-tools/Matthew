# Developer documentation

The technical details of Matthew. To install and use him, see the [README](README.md).

## Running

`hsy run` builds for speed (`release = true` in `hesychia.toml`); a debug build, `hsy run --debug`, is much slower with a model. Words after `--` go to Matthew: `hsy run -- --port 5000`, or `--no-browser`. `hsy build` gives the program in `target/release/`.

| Variable | Use |
| --- | --- |
| `MATTHEW_HOME` | Where Matthew keeps everything, `~/.matthew` by default |
| `MATTHEW_LISTEN` | The address he listens on, `127.0.0.1` by default |
| `MATTHEW_AI` | The address of a program that holds the model, such as `http://ai:4949`, instead of a model loaded by Matthew; it speaks as the one of [Cephas](https://github.com/Data-AI-tools/Cephas) does |

The page loads nothing from the internet and refuses requests from other sites.

## What is saved

In `~/.matthew`: `book.json`, the records, the whole conversation and what was noted last; `options.json`, the model and the night mode; `model/`, what the model has read of its instructions, so that it reads them only once. None of it is encrypted.

## How memory fits in the model

The model sees 2048 pieces of words at once, as in the other tools, and its own instructions take a good part of them. A larger view would take more memory than an 8 GB computer can spare, and reading is what takes the longest. So the model never sees the whole memory:

1. The code compares the message with every moment, by the roots of the words (`src/remembering/roots.hsy`, `choosing.hsy`). The two closest go back in view for an answer, six for a question, twelve for a look back, taken from every record.
2. What was told the same day is not brought back in an answer. The turn before is only given when the message needs it: it is short, or speaks of “she” or “it” (`talking.hsy`). Given more, the model mixes up the subjects.
3. The moments shown under “From your records” are exactly those the model saw.

This finds words, not meanings: a question that shares no word with a moment does not find it, unless its record is open.

## What happens to a message

1. Dangers come first: plain words are seen by the code, without any model, then the model sorts the rest (`dangers.txt`, `watching.hsy`). Matthew then answers with fixed words (`safety.hsy`), and notes nothing. A false alarm is better than a missed one; “It is not that” goes on.
2. Plain orders are read by the code (`orders.hsy`).
3. The model sorts what is left (`requests.txt`), then answers (`talks.txt`, `recalls.txt`, `overviews.txt`). The code gives what the question is about, one side after the other: left alone, the model always asks “what made you...”.
4. The page then asks for the notes by itself (`then` in an answer): the model writes facts, people and a title (`notes.txt`), chooses the record among those there (`points.txt`), and says if an earlier moment is still true (`truths.txt`).
5. From three moments on, the summary of a record is written again (`summaries.txt`).

What the model writes is never trusted. An answer with a date or an illness that it was not given is written again, then replaced (`is_sound`). A fact that comes from the message before, or that is already there, is not noted (`is_said_now`, `holds`). Somebody nobody spoke of is left out (`people_in`).

Changing a `.txt` file of `src/thinking/` makes the model read it again at the next start.

## The help numbers

They are in `src/answering/safety.hsy`. Checked on 30 December 2026; look again from time to time, since a wrong number does harm.

| Number | Source |
| --- | --- |
| 112, European Union | [europa.eu](https://europa.eu/youreurope/citizens/travel/security-and-emergencies/emergency/index_en.htm) |
| 911 and 988, United States | [samhsa.gov](https://www.samhsa.gov/mental-health/988/faqs) |
| 911 and 988, Canada | [988.ca](https://988.ca/get-help/im-worried-about-someone-else) |
| 999 and the domestic abuse lines, United Kingdom | [gov.uk](https://www.gov.uk/guidance/domestic-abuse-how-to-get-help) |
| 116 123, United Kingdom and Ireland | [samaritans.org](https://www.samaritans.org/how-we-can-help/contact-samaritan/), [hse.ie](https://www2.hse.ie/mental-health/services-support/get-urgent-help/) |
| 3114, France | [3114.fr](https://3114.fr/3114-qui-sommes-nous/) |
| 3919, France | [arretonslesviolences.gouv.fr](https://arretonslesviolences.gouv.fr/besoin-d-aide/violences-au-sein-du-couple) |
| 116 006, France | [service-public.gouv.fr](https://lannuaire.service-public.gouv.fr/centres-contact/R167) |
| 1-800-799-7233, United States | [thehotline.org](https://www.thehotline.org/get-help/) |
| Other countries | [findahelpline.com](https://findahelpline.com/) |

## Folders

| Folder | Holds |
| --- | --- |
| `src/remembering/` | The records, their moments, the conversation, and which moments come back |
| `src/thinking/` | The model, its instructions, and what messages mean |
| `src/answering/` | What Matthew answers to each request |
| `src/exporting/` | The JSON files |
| `src/storing/` | What is saved |
| `src/serving/` | The page and its local server, shared in spirit with Maria, Joseph, Paul and John |

## Check

```sh
hsy test                       # the tests of the code
tests/page.sh asan             # the page, mistakes included, with a tiny model that writes nonsense
tests/conversation.sh asan     # a whole conversation, with a false model that answers well
```

Both sessions refuse any leak and need python3. `valgrind` instead of `asan` also works; it is slower.
