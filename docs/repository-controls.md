# Repository controls

Calavera generated a committed desired-state policy for `schalkneethling/rangegroup`.

Run the read-only drift check before applying any remote changes:

```sh
node scripts/repository-controls.mjs
```

Review the reported plan, then apply it interactively:

```sh
node scripts/repository-controls.mjs --apply
```

For intentional unattended administration, add `--yes` to the apply command.

## CodeQL merge protection

The generated policy uses the extended query suite and does not manage the code scanning rule, because the recipe sets `requireCodeqlResults` to false. Calavera neither creates, changes, nor removes that rule. A code scanning rule that already exists in the ruleset stays and keeps requiring CodeQL results; to stop requiring them, delete it in **Settings → Rules**. To have Calavera require CodeQL results, set `requireCodeqlResults` to true in the recipe and re-apply it.

Checks verify active branch enforcement, default-branch scope without exclusions, and an explicitly empty bypass list. Applying repairs these shared protections and preserves unrelated rules and other scanners. Review the plan before applying.

## Required status checks

The generated policy requires no status checks, so `mainRuleset.requiredChecks` is empty. A required check is the exact name that a check reports on a pull request, usually the workflow job name. A name that no check reports blocks every merge, so add names only after your first continuous integration run.

To require another check, add its name to `requiredChecks` in the Calavera recipe and re-apply the recipe. Do not add checks to the `protect-default-branch` ruleset in the repository settings: the drift check reports them and apply removes them. To require a check outside Calavera, create a separate ruleset in the repository settings that Calavera does not manage. See [Available rules for rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets) and [Creating rulesets for a repository](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository).

## CodeQL languages

GitHub rejects a default setup language that it does not detect in the repository. The drift check reports such a language as blocked, with the reason. GitHub detects `actions` when the default branch has workflow files in `.github/workflows/`. Add the missing code, or remove the language from `security.codeqlDefaultSetup.languages`, then run the drift check again. GitHub can take a short time to detect code after a push.

## Partial apply

Apply runs the default-branch ruleset first, CodeQL default setup last, and every other change in between. A failed change does not stop the others; a change runs only after the changes it requires (Dependabot security updates require Dependabot alerts). A blocked CodeQL language skips CodeQL default setup and nothing else. An apply that does not fully succeed ends with a summary of the changes applied, failed (with the error), and not attempted, with what to do about each, and exits with a non-zero code.

## Manual controls

- In **Settings → Advanced Security**, enable Dependabot malware alerts.

The generated script verifies the repository identity before planning or applying changes. Unsupported GitHub plan features are reported separately from drift.
