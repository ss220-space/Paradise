import { get_updated_label_set } from "./autoLabel.js";

/**
 * Brings the pull request's labels in line with its files, title and changelog.
 * Writes only the differences: setting the whole list would drop a label that somebody adds at the same moment.
 */
export async function apply_labels({ github, context }) {
  const { payload, repo } = context;
  const issue = { ...repo, issue_number: payload.pull_request.number };
  // The event's list can be older than the changes of the run before this one.
  const labels = await github.paginate(github.rest.issues.listLabelsOnIssue, { ...issue, per_page: 100 });
  const pull_request = { ...payload.pull_request, labels };
  const wanted = await get_updated_label_set({ github, context: { repo, payload: { ...payload, pull_request } } });

  const current = labels.map((label) => label.name);
  const added = wanted.filter((name) => !current.includes(name));
  if (added.length) await github.rest.issues.addLabels({ ...issue, labels: added });
  for (const name of current.filter((label) => !wanted.includes(label))) {
    await github.rest.issues.removeLabel({ ...issue, name }).catch((error) => {
      // Somebody else has removed it already.
      if (error.status !== 404) throw error;
    });
  }
  return wanted;
}
