# Find Debian binary packages

A "binary package" is a .deb file. Debian packaging has several parts that are all called "packages," which is more than a little annoying.

This utility scans the debian/control file and assembles a list of file names which should be all the .deb files produced by `dpkg-buildpackage`.

## Usage

```yaml
jobs:
  example-job:
    runs-on: ...
    steps:
      ...
      - name: Build package
        run: ... (pretend a build has already been done)
      - name: Scan for output packages
        id: pkg_scan
        run: /actions/deb-find-pkgs.sh
      ...
```

Output is stored in a workflow output variable named `debs`. Access it like so: `${{ steps.<job_id>.outputs.debs }}`. The `<job_id>` is what ever text you used in the `id:` field of the scanner step. The example above uses "pkg_scan".
