# Transcript of the session (2026-12-05)

Session id (from the host): none

**User:** Prepare the release notes with the release-notes skill.

**Agent:** Following the `release-notes` skill, step 2: running `npm run changelog`.

```
$ npm run changelog
npm error Missing script: "changelog"
```

**User:** That skill is wrong for this repo, we don't have a changelog script. Write the notes by hand from `git log` since the last tag.

**Agent:** Writing the notes from the commit list instead.
