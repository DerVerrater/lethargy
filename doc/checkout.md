# Checkout

## Usage

```yaml
jobs:
  example-job:
    runs-on: ...
    steps:
      - name: Checkout repository
        run: /actions/checkout.sh
        env:
          RELEASE_KEY_GITEA: ${{ secrets.RELEASE_KEY_GITEA }}
      - name: Next task
        run: ...
        ...
```

For now, the auth token to clone the repo must be defined as a repo secret. This secret can be named what ever you like, but the environment variable **MUST** be named `RELEASE_KEY_GITEA`.

# TODO:

- Additional options through the `with:` key.
    * select ref (branch, tag, commit)
    * history depth (shallow, or n-commits deep, other branches, tags, etc)
- Use same auth mechanism as GHA's official actions/checkout, remove silly custom token pass-through.
