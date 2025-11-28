# Setup apt repo

Add an Apt source list to `/etc/apt/sources.list.d/`. Use this to enable additional official archives, or to install the configuration for a private one.

## Usage

```yaml
jobs:
  example-job:
    runs-on: ...
    steps:
      - name: Add apt source
        run: /actions/setup-apt-source.sh
        with:
          types: deb
          uris: http://deb.debian.org/debian
          suites: trixie
          components: main backports updates
          signed_by: ${{ vars.APT_REPO_PUB_KEY }}
      ...
```

These fields are matched to the DEB822-style apt sources.list files. Note that `signed_by` uses snake_case, not kebab-case. This is to ensure it's env var is a valid shell name.

The `types:` input must be "deb", "deb-src", or "deb deb-src". This script will do *nothing* to stop you from using another value, but Apt itself might.

# TODO

- Add support for the `Snapshot` field ([man 5 sources.list](https://manpages.debian.org/stretch/apt/sources.list.5.en.html))
- Enforce valid input (at least for the "types" field)
- Support multiple custom sources (the file name is hard-coded...)
    * serialize the file names
    * randomly generate them (read a few bytes from `/dev/random`?)
    * Expose an (optional) file name input arg
