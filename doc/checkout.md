# Checkout

## Usage

```yaml
jobs:
  example-job:
    runs-on: ...
    steps:
      - name: Checkout repository
        run: /actions/checkout.sh
        with:
          ref: 'trunk'
          # Optional. Specify a git-ref to checkout.
          # Defaults to empty string, which uses the origin repository's
          #   default branch (usually "main", "master", or "trunk")
          depth: 0
          # Optional. Specify a history depth to download.
          # Defaults to 1. Use 0 for a full clone.
      - name: Next task
        run: ...
        ...
```

# TODO:

- Add inputs to specify Git address
    * In case the repo being cloned isn't the one triggering the workflow 
    * e.g.: a single, centralized automation repo for several code repos within an organization.
- Support SSH transport.
    * Right now, everything is assumed to be HTTP transport.
