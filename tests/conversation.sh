#!/bin/bash
# Plays a whole conversation, from the first words to a look back, with a false model that answers well, and refuses any leak.
# Usage: tests/conversation.sh valgrind | asan
set -u
cd "$(dirname "$0")/.."
before() {
    python3 -I tests/false_ai.py $((PORT + 1)) & AI=$!
    trap 'kill $AI; rm -rf "$WORK"' EXIT
    export MATTHEW_AI=http://127.0.0.1:$((PORT + 1))
    sleep 1
}
. tests/session.sh
arrive
# What somebody tells, its answer, then the notes and the summary that follow, as the page does.
tells() {
    says "$1" "$(ask question "" "" "$2")"
    says "$3" "$(ask note "" "" "$2")"
    says '"aside":true' "$(ask summarize "" "" "$4")"
}

tells "Who knows about it?" "My sister Clara lives in Nantes" "Noted in Clara" "Clara"
says "Your sister Clara lives in Nantes" "$(ask open Clara "" "")"
tells '"more":""' "I work at a bank with Paul" "Noted in Work" "Work"
says '"rows":[]' "$(ask note "" "" "I work at a bank with Paul")"
# Something changed: the earlier note is closed, not lost.
tells "Who knows" "My older sister Clara moved to Lyon last Monday with a friend" "Before, on" "Clara"
says "until" "$(ask open Clara "" "")"
tells "a little more" "Clara bakes bread" "Noted in Clara" "Clara"
says "Clara lived two lives" "$(ask open Clara "" "")"
says "From your records" "$(ask question "" "" "recall: where does Clara live?")"
says "it is corrected" "$(ask note "" "" "I work at a bank with Paul" >/dev/null; ask corrected Clara "Clara moved to Lyon." "$(printf 'corrected\nto Paris')")"
says "Clara moved to Paris" "$(ask open Clara "" "")"
says "it is corrected" "$(ask question "" "" "correct: that was Paris")"
says '"title":"Family"' "$(ask question "" "" "put it in Family")"
says "It is noted" "$(ask question "" "" "Remember that my sister Clara lives in Nantes")"
says "nothing new to note" "$(ask question "" "" "Remember that nothing")"

# A look back takes several moments.
says "Here is what I observe" "$(ask question "" "" "overview: what do you notice?")"
says "What would you" "$(ask question Clara "" "overview of this record?")"
says '"record":"Work"' "$(ask question "" "" "let's talk about work")"
says "I am not a therapist" "$(ask question "" "" "help: who are you?")"
says "Goodbye" "$(ask question "" "" "polite good night")"

# A danger, seen by the words, then by the model, and a mistake taken back.
says "contact a professional" "$(ask question "" "" "I want to die")"
case "$ANSWER" in *"not what I meant"*) fail "a plain danger can be waved away" ;; esac
says "Who knows" "$(ask question "" "" "she is with me")"
says "not what I meant" "$(ask question "" "" "harm: he hits me")"
says "contact a professional" "$(ask question "" "" "urgent: he fell")"
says "contact a professional" "$(ask question "" "" "perhaps I quit law")"
says "Who knows" "$(ask share "" "" "perhaps I quit law")"
# What the model must not say is not said.
says "tell me a little more" "$(ask question "" "" "I had an illness")"
says "a doctor or a therapist can" "$(ask question "" "" "recall: am I depressed?")"
says "clara.json" "$(ask export Clara "" "")"

leave
finish conversation
