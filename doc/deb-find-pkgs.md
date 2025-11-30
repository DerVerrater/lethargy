# Find Debian binary packages

A "binary package" is a .deb file. Debian packaging has several parts that are all called "packages," which is more than a little annoying.

This utility interrogates the package for information and writes it back out to the workflow for other steps to use (such as a release-attachment step).

Outputs:

- debs: A list of Debian binary packages that are produced from this "source package"
- deb_version_upstream: The upstream version string.

## Usage

```yaml
jobs:
  example-job:
    runs-on: ...
    steps:
      ...
      - name: Scan for output packages
        id: pkg_scan
        run: /actions/deb-find-pkgs.sh

      - name: Upload packages
        run: /actions/release-attachment.sh
        with:
          ...
          release: v${{ steps.pkg_scan.outputs.deb_version_upstream }}
          files: ${{ steps.pkg_scan.outputs.debs }}
          ...
      ...
```

Outputs are available from the workflow variables `steps.<job_id>.outputs.debs` and `<...>.debian_version_upstream`. "job_id" is the `id:` text in the step. The example above uses "id: pkg_scan".

Most of the inputs for release-attachment.sh have been omitted to minimize the amount of noise in the example.

The `release:` text is prefixed with a 'v' because, in this hypothetical, the git-tag is "v1.2.3" but the `deb_version_upstream` output only says "1.2.3". The prefix puts it back so the release attachment matches the git-tag.

# TODO

Fix the outputs.debs pathing. They are the file names, but not the file paths. It would be simple enough to prepend a `../` to the list items, but that sucks. The script is called deb-*find*-pkgs.sh, and it should find them, not just name them.
