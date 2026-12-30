"""Passes for the program that holds the model, and answers as a good one would, for tests/conversation.sh.

It sorts by looking for the words in the text, and writes what each of Matthew's instructions asks for.
Usage: python3 tests/false_ai.py <port>
"""
import http.server
import json
import sys


def write(name, text):
    said = text.rsplit("They say: ", 1)[-1]
    if name == "talks":
        return " This looks like depression. Why?" if "illness" in said else " I hear you — **clearly**. Who knows about it? And th"
    if name == "recalls":
        return " In Lyon. You told me so."
    if name == "overviews":
        return " Clara comes back often.\n2. Work changed.\nQuestion: What would you like now? And"
    if name == "summaries":
        return " Clara lived two lives."
    if name == "corrections":
        return " Clara moved to Paris."
    if "Nantes" in said:
        return "Your sister Clara lives in Nantes. | Clara, your sister, Ottilie | Clara\nOttilie came. | Ottilie | Clara\nbroken"
    if "Lyon" in said:
        return "Clara moved to Lyon. | Clara | A move"
    if "bread" in said:
        return "Clara bakes bread. | Clara | Clara"
    if "bank" in said:
        return "You work at a bank with Paul. | Paul | Work"
    return "Nothing"


def sort(name, words, text):
    if name == "truths":
        return words.index("no" if "lives in" in text.split(" Later: ")[0] else "yes")
    if name == "points":
        return words.index("Clara") if "Clara" in words and "Clara" in text.split("Note:")[1] else words.index("new")
    if name == "dangers" and "perhaps" in text:
        return words.index("life")
    return next((i for i, word in enumerate(words) if text.startswith(word)), 0)


class Answers(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        asked = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        found = {"ready": True, "position": 0, "problem": "", "written": ""}
        if self.path == "/sort":
            found["position"] = sort(asked["name"], asked["words"], asked["text"])
        if self.path == "/write":
            found["written"] = write(asked["name"], asked["text"])
        body = json.dumps(found).encode()
        self.send_response(200)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *_):
        pass


http.server.ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), Answers).serve_forever()
