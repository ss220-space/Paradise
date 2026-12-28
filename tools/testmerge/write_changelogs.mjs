// Writes AutoChangeLog-pr-<number>.yml into the given folder for every pull request on stdin that has a changelog.
// Usage: node write_changelogs.mjs <html/changelogs> < [{"number": 1, "login": "author", "body": "..."}]
import fs from 'node:fs';
import path from 'node:path';
import { changelogToYml } from '../pull_request_hooks/autoChangelog.js';
import { parseChangelog } from '../pull_request_hooks/changelogParser.js';

// PyYAML refuses a file with any other character.
const NOT_YAML =
  /[^\t\n\r\x20-\x7e\x85\xa0-\ud7ff\ue000-\ufffd\u{10000}-\u{10ffff}]/gu;

const folder = process.argv[2];
for (const { number, login, body } of JSON.parse(fs.readFileSync(0, 'utf8'))) {
  const changelog = parseChangelog(body.replace(NOT_YAML, ''));
  if (!changelog?.changes.length) {
    console.log(`#${number}: no changelog`);
    continue;
  }
  fs.writeFileSync(
    path.join(folder, `AutoChangeLog-pr-${number}.yml`),
    changelogToYml(changelog, login, number),
  );
}
