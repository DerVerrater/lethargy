# Release attachment

Attach files to a release.

**Compatibility:** Gitea only. The `gt-tool` only speaks (some of) the Gitea API and none of the GitHub API.

## Usage

```yaml
jobs:
  example-job:
    runs-on: ...
    steps:
      - name: Checkout repository
        run: ...
      - name: Post program on Releases page
        run: /actions/release-attachment.sh
        with:
          release: v1.0.0
          url: https://git.yoursite.com
          owner: robert
          repo: auto-debian
          files: ./build/my-program
        env:
          RELEASE_KEY_GITEA: ${{ secrets.RELEASE_KEY }}
      ...
```

The `release:` should be the name of a Git tag with an associated Release entry on the releases page.

The URL, owner, and repo are normally one continuous string. The full address `https://gitea.com/gitea/act_runner` is split to become

- url: `https://gitea.com`
- owner: `gitea`, the organization within the site.
- repo: `act_runner`, the repository belonging to that owner.

The `files:` is a space-separated list of files to upload.

# TODO:

- What happens when `gt-tool` receives a list of files with newlines in between?
- Auto-detect the url, owner, and repo information.
- Add creates-if-not-exists release mode.
- *Maybe* try to auto-detect the release based on the git-ref in the workflow.
  * This feels fragile, but if a workflow triggers on a tag, then it could be useful.
