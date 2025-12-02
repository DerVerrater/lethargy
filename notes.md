# Notes & Such

Utilities for automating Debian package builds through GitHub Actions workflow scripts.

- Some info will be fed in from the workflow
    * private apt archives
    * build tools
    * List of target architectures
    * Package signing key (to sign the .dsc and such)
- Some will be learned from the package
    * Build-Deps
    * Debian version
    * Binary package names
        - plural!
        - listed in d/control's `Package:` stanzas

## Options for speeding up an execution

- Feed apt cache into the Actions "tool cache"
    * gotta learn where it is and how it works
- Pre-build Docker images with some tools already installed
    * such as the GH Actions replacement scripts, and gt-tool

## Support for Debian's own build env tools?

Will there be support for pbuilder and/or sbuilder? These are used to ensure a known build environment, which *doesn't* include any host tooling. The container-based execution will do most of the same stuff, but these tools are made specifically to solve the known-environment problem and will do a better job. They also want to do things that don't quite work right in Docker (by default).

## Architecture selection

With pbuilder/sbuilder and the right Qemu tools, we can create and use a chroot with a foreign architecture. `git buildpackage --git-pbuilder --git-arch=arm64` is sufficient for building an ARM package from an x86 host... provided you have pbuilder installed and an arm64 chroot set up already.

Or, we can require that the whole job runner is the target architecture. This would be achieved with real ARM runners... which, for practical reasons, might secretly be Qemu emulation on an x86 host. Either way, it becomes an infra concern, not an explicit component of *this* toolset.

# Tools

**In-container tools**

- `actions/checkout` replacement
- gt-tool, for release-attachments
- artifact-collector
    * find the 1+ binary packages
    * DSC file
    * and maybe collect source tarball(s) & build logs
- pkg-info util
    * easy/short version of `dpkg-parsechangelog`

**Out-container tools**

- apt repo configuration
    * For extra repos (to get gt-tool)
- Use toolcache to hold apt cache between runs
- declarative extra tool install
    * an "action replacement" to install extra pre-build-depends (e.g. git-buildpackage)

# Container image contents

1. Nothing. You're expected to start with Debian and use workflow steps to get the tools before using them.
2. Just an apt list install "action" so you can go straight to installing workflow-deps.
3. Preinstall as much as you want (via a custom base image)
    * Installing a package that's already installed doesn't break anything, making this functionally a trivially easy caching tool.

# Workflows

1. `gbp` based, operating out of the repo at all times
2. Separate source prep and binary build stages
    * `gbp export-orig` and `dpkg-source -b .` to produce source tarballs
    * Secondary job(s) that take these and run the build process

# Goal sequence

1. Move to a stock Debian image
    - Not using Node's Debian variant
    - Will have to write lots of verbose workflow yaml files
    - **Key:** Configure additional Apt source (to find custom tools)
2. Build custom tools
3. Bundle custom tools in a custom image
    * and then use it in place of the stock one.

# GHA Inner workings

## `with:` blocks

Values passed in via a `with:` block are implemented as env vars.

```yaml
- name: echo a thing
  run: echo ${INPUT_MYARG}
  with:
    myarg: "hello, world"
```

The with-arg "myarg" becomes "INPUT_MYARG" as an environment variable.

~~I'm not sure what happens to dashes and underscores. Probably left as-is.~~ [They are left as-is, which can cause problems](#inputs).

## Yaml vars

The workflow scripts have variables, whose values are extracted with the `${{ }}` syntax. These sorta look like environment and shell variables, but they are not. These are not guaranteed to exist by the time execution enters the container -- `${{ secrets.RELEASE_KEY_GITEA }}` only exists *outside* the container until something is done to put it in.

E.g.:

```yaml
- name: Yaml-var to container env-var
  run: echo I\'m leaking a secret! ${INPUT_PASSTHROUGH}
  with:
    passthrough: ${{ secrets.RELEASE_KEY_GITEA }}
```

The variable `secrets.RELEASE_KEY_GITEA` never exists inside the container. It is evaluated by the workflow script interpreter (act_runner, for Gitea), and the result assigned to an env var for the next in-container command.

## Double-duty variables

Some variables appear to exist as both yaml and shell variables. I don't know if they are kept in sync, or how that happens.

Vars include:

| yaml | shell |
|-|-|
| github.ref | GITHUB_REF |

... and some others. I'll have to find them, I guess.

## Inputs

Inputs are the key-value pairs in the `with:` block.

```yaml
jobs:
  example-job:
    runs-on: ...
    steps:
      - name: Post program on Releases page
        run: echo ${INPUT_FOO} ${INPUT_BAR}
        with:
          foo: hello # these
          bar: world # things
```

Their names are capitalized, prefixed with `INPUT_`, and then passed through to the program as an environment variable.

**The problem with dashes**

Inputs with dashes in their names are translated the same way -- capitalized and prefixed. The problem is that dashes aren't valid characters for a shell variable.

The `env` program will let you create such variables before starting a new program:

```sh
$ env 'my-hyphenated-variable=hello' /bin/bash
$ name='my-hyphenated-variable'
$ echo ${!name}
hello
```

This specific example, spawning bash trying to print the variable anyway, stopped working during the Bash 4.x release. Apparently it had to do with the ShellShock hack from several years ago.



References:

- https://unix.stackexchange.com/questions/23659/can-shell-variable-name-include-a-hyphen-or-dash
- https://stackoverflow.com/questions/36989263/why-cant-environment-variables-with-dashes-be-accessed-in-bash-4-1-2

## Outputs

Jobs can have named outputs whose values are filled by the steps they run. Individual tasks write output to the file `${GITHUB_OUTPUT}`. To associate outputs with their job and step, an `id:` must be provided. The example uses key-value pairs, which allows for a nicer syntax when extracting the data elsewhere in the workflow.

```yaml
# Snippets taken from GitHub docs (link below).
# Annotations are my own.

# First job, running tasks that write some output data
---
jobs:
  job1:
    runs-on: ubuntu-latest
    outputs:
      output1: ${{ steps.step1.outputs.test }}
      output2: ${{ steps.step2.outputs.test }}
    steps:
      - id: step1
        run: echo "test=hello" >> "$GITHUB_OUTPUT"
      - id: step2
        run: echo "test=world" >> "$GITHUB_OUTPUT"
...

# Second job, reading the data output from the first
---
jobs:
  job2:
    runs-on: ubuntu-latest
    needs: job1 # Depend on job1 so things are ordered properly
    steps:
      - env:
          # variable names have changed from `steps...` to `needs.job1.outputs.<var>`
          OUTPUT1: ${{needs.job1.outputs.output1}}
          OUTPUT2: ${{needs.job1.outputs.output2}}
        run: echo "$OUTPUT1 $OUTPUT2"
...
```

References:

- https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/pass-job-outputs#defining-and-using-job-outputs

# How to _

## Get list of binary packages (.debs)

Debhelper's `dh_listpackages` tool will inspect the d/control file for the list of `Package:` blocks.

Combine this with architecture and version information to get the full .deb file names of all build results.

## Get build env architecture

`dpkg --print-architecture` prints the arch name.

`dpkg-architecture` can be used to manipulate the arch settings, which may be useful for cross-compilation and emulation environments.

## Get package version

`dpkg-parsechangelog` will read d/changelog for all sorts of info. The `--show-field Version` filter gets the full Debian-ized version. Getting only the upstream name requires filtering through `sed`.

e.g.:

```sh
dpkg-parsechangelog --show-field Version | sed -e 's/-[^-]*$//'
```

Other fields can be queried, as well. Source-package name, release status/suite ("UNRELEASED", "unstable", "boookworm", "trixie"), and urgency (but I don't think I care about that one).

## Pass yaml-list to a task as a shell-list

In short: You don't.

```yaml
# This does not work. It's a syntax/type error
- name: Print a list
  run: echo ${INPUT_DEMO}
  with:
    demo:
      - one
      - another
      - third
      - several words in one arg index
      - two
```

Instead, make a string that *looks* like a list.

```yaml
- name: Print a list
  run: echo ${INPUT_DEMO}
  # or, let the YAML interpolation do it
  # run: echo ${{ inputs.demo }}
  with:
    demo: >
      one
      another
      third
      several words in one arg index
      two
```

The different line wrapping options are important.

- `>` strips the extra spaces from the front, and the newlines from the back. The result is a string `"one another third several words in one"`... etc.
- `|` strips the extra spaces from the front, but *leaves* the newlines at the back. If a pipe is used in the above example, the result is the shell script:

```sh
echo one
another
third
several words in one arg index
two
```

I.e.: the list of things becomes a list of *commands.*

## Un-shallow a Git repo

```sh
git fetch --unshallow
git config remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*"

# Then fetch again to learn all the "new" branches and such
git fetch
```

I don't know Git nearly well enough to explain what this does or why it's important that it does those things. The short version is that it clears the dummy commits (from the truncated history) and then makes all the remote branches visible. From here, you can fetch, pull, and checkout the other branches.
