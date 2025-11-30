# Upload a .deb to a Gitea Apt package registry

Gitea has built-in package registries for all sorts of package managers, including [Debian](https://docs.gitea.com/usage/packages/debian#publish-a-package).

This script accepts a list of files and will upload them to the package registry. By default, it uses the source forge hosting the GH Actions runner, but all settings can be overriden to point it to another Gitea instance.

This is specifically meant to hit the Gitea API. Other implementations of the Debian Apt registry will work differently.

## Usage

```yaml
jobs:
  example-job:
    runs-on: ...
    steps:
      - name: Checkout repository
        run: /actions/apt-registry-gitea.sh
        with:
          # Required
          pkgs: my-pkg_1.0.0-1_all.deb
          suite: trixie
          components: main
          archive_token: ${{ secrets.APT_ARCHIVE_UPLOAD_KEY }}
          # Optional
          archive_url: "http://yourgitea.org"
            # Defaults to the host forge, i.e.: ${{ github.server_url }}
          archive_owner: testuser
            # Defaults to the repo owner, i.e.: ${{ github.repo_owner }}
      ...
```
