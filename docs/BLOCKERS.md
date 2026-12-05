# Sprint blockers

## Publishing `sprint/ai-core`

- **Affected path and operation** `.git/config` houses the HTTPS `origin` remote. `git push --set-upstream origin sprint/ai-core` needs an authenticated GitHub session.
- **Expected** Git publishes the local development branch and sets its upstream.
- **Actual** The authenticated operation could not start. Git reported `fatal: could not read Username for 'https://github.com': terminal prompts disabled` and exited 128. The commits are present locally.
- **Attempted** Ran the push with noninteractive Git. The GitHub CLI is unavailable in this environment.
- **Next step** Run the following from the repository in a terminal with GitHub credentials.

```bash
git push --set-upstream origin sprint/ai-core
```
