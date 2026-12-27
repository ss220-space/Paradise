// Run: node --test tools/pull_request_hooks/applyLabels.test.js
import { strict as assert } from "node:assert";
import { test } from "node:test";
import { apply_labels } from "./applyLabels.js";

/** A stand-in for GitHub: one pull request with its labels and files. */
function make_repo({ labels = [], files = ["code/a.dm"], events = [] }) {
  const calls = { listLabelsOnIssue() {}, listEventsForTimeline() {}, listFiles() {} };
  const state = { labels: new Set(labels), added: [], removed: [], addError: null, removeError: null, afterRead: () => {} };
  const github = {
    async paginate(call, { owner, repo, issue_number, pull_number, per_page }) {
      assert.deepEqual([owner, repo, issue_number ?? pull_number, per_page], ["o", "r", 7, 100]);
      if (call === calls.listFiles) return files.map((filename) => ({ filename }));
      if (call === calls.listEventsForTimeline) return events;
      const answer = [...state.labels].map((name) => ({ name }));
      state.afterRead();
      return answer;
    },
    rest: {
      pulls: calls,
      issues: {
        ...calls,
        async addLabels({ labels, ...issue }) {
          assert.deepEqual(issue, { owner: "o", repo: "r", issue_number: 7 });
          if (state.addError) throw state.addError;
          state.added.push(...labels);
          for (const name of labels) state.labels.add(name);
        },
        async removeLabel({ name, ...issue }) {
          assert.deepEqual(issue, { owner: "o", repo: "r", issue_number: 7 });
          if (state.removeError) throw state.removeError;
          state.removed.push(name);
          state.labels.delete(name);
        },
      },
    },
  };
  return { github, state };
}

function run(github, event_labels = []) {
  const pull_request = { number: 7, title: "", body: "", diff_url: "x", labels: event_labels.map((name) => ({ name })) };
  return apply_labels({ github, context: { repo: { owner: "o", repo: "r" }, payload: { pull_request } } });
}

test("adds only what is missing", async () => {
  const { github, state } = make_repo({ labels: ["TGUI", "Fix"], files: ["tgui/a.tsx", "SQL/a.sql"] });
  await run(github, ["TGUI", "Fix"]);
  assert.deepEqual([state.added, state.removed], [["SQL"], []]);
});

test("writes nothing when nothing changes", async () => {
  const { github, state } = make_repo({ labels: ["Fix"] });
  github.rest.issues.addLabels = () => assert.fail("a call without labels");
  await run(github, ["Fix"]);
  assert.deepEqual(state.removed, []);
});

test("removes a label that the run before this one added after the event", async () => {
  const { github, state } = make_repo({ labels: ["SQL", "Fix"] });
  await run(github, ["Fix"]);
  assert.deepEqual([...state.labels], ["Fix"]);
});

test("keeps a one-way label that a bot added after the event", async () => {
  const { github, state } = make_repo({ labels: ["TGUI"] });
  await run(github);
  assert.deepEqual([...state.labels], ["TGUI"]);
});

test("keeps a label that somebody adds during the run", async () => {
  const { github, state } = make_repo({ labels: ["SQL"] });
  state.afterRead = () => state.labels.add("Testmerge Candidate");
  await run(github);
  assert.deepEqual([...state.labels], ["Testmerge Candidate"]);
});

test("a label that is gone already is no error", async () => {
  const { github, state } = make_repo({ labels: ["SQL"] });
  state.removeError = Object.assign(new Error("Not Found"), { status: 404 });
  await run(github);
});

test("any other error fails the run", async () => {
  const { github, state } = make_repo({ labels: ["TGUI"], files: ["SQL/a.sql"] });
  state.addError = Object.assign(new Error("Not Found"), { status: 404 });
  await assert.rejects(run(github), /Not Found/);
  for (const status of [403, 500]) {
    const other = make_repo({ labels: ["SQL"] });
    other.state.removeError = Object.assign(new Error("refused"), { status });
    await assert.rejects(run(other.github), /refused/);
  }
});

test("a person's choice wins over the rules", async () => {
  const by = (event, name) => ({ event, actor: { login: "someone" }, label: { name } });
  const { github, state } = make_repo({
    labels: ["Rust"], files: ["SQL/a.sql"], events: [by("unlabeled", "SQL"), by("labeled", "Rust")],
  });
  await run(github);
  assert.deepEqual([[...state.labels], state.added, state.removed], [["Rust"], [], []]);
});
