import json, subprocess, base64, sys
# usage: bible2-api-push.py <parent_api_sha> <file_path> <msg_file>
HELPER = "/home/hatch/workspace/custom-connectors/custom.github-pat/bin/github_api.py"
REPO = "/repos/robertpelloni/bible2"
def api(method, path, body=None):
    args = ["python3", HELPER, "request", method, path]
    if body is not None:
        with open("/tmp/api-body-push.json","w") as f: json.dump(body,f)
        args += ["--body-file","/tmp/api-body-push.json"]
    out = subprocess.run(args, capture_output=True, text=True)
    r = json.loads(out.stdout)
    if r["status"] not in (200,201):
        print("FAIL", method, path, r["status"], json.dumps(r["body"])[:500]); sys.exit(1)
    return r["body"]
parent, path, msg_file = sys.argv[1], sys.argv[2], sys.argv[3]
base_tree = api("GET", f"{REPO}/git/commits/{parent}")["tree"]["sha"]
with open(f"/home/hatch/workspace/bible2/{path}","rb") as f: data = f.read()
blob = api("POST", f"{REPO}/git/blobs", {"content": base64.b64encode(data).decode(), "encoding":"base64"})
print("blob", blob["sha"], len(data))
tree = api("POST", f"{REPO}/git/trees", {"base_tree": base_tree, "tree":[{"path":path,"mode":"100644","type":"blob","sha":blob["sha"]}]})
with open(msg_file) as f: msg = f.read().rstrip("\n")
commit = api("POST", f"{REPO}/git/commits", {"message": msg, "tree": tree["sha"], "parents":[parent]})
print("commit", commit["sha"])
ref = api("PATCH", f"{REPO}/git/refs/heads/main", {"sha": commit["sha"], "force": False})
print("ref now", ref["object"]["sha"])
