# Lethargy

This project is an experiment in bridging (what I believe to be) a large gap in the GitHub Actions ecosystem.

**There is no package manager.**

GitHub Actions cannot name their dependencies and there is nothing that would fetch them. Instead, projects must restrict themselves to the NodeJS standard library, vendor their dependencies, or take an *implicit* dependency on the host tools.

Consider how the `actions/checkout` action works. How does `git` get there?

> "Git is already in the base image. We can assume it's present."

You might say.

Sure, and that's a sound argument. These are, after all, *Git*Hub Actions. We could consider Git to be foundational and that environments without it are ineligible for use in a GHA workflow. So what *does* happen when the action is run in an environment that doesn't have Git?

The answer is that it still checks out the repository. It achieves this by *downloading a Git binary for you.* It can be argued that this is simply a bad design choice on the part of the actions/checkout programmers. If this behavior is an issue, downstream projects can choose another checkout action. But I think about all the other actions that will have the same kind of problem: They cannot name their dependencies. I would say this is a design failure.

Usually, the official GitHub Actions [runner-image](https://github.com/actions/runner-images)s are used, making the implicit dependency a fairly safe assumption. But there are several images, most of which are dozens of gigabytes. There's no indication which image the Action needs -- can't name dependencies -- so there is nothing to prevent or even warn about invalid usage.

## TODO

### Add apt-secure support

This thing can't auth against a private Apt repository. Additional steps must be inserted into the workflow to add the auth information when it should just be an input in the `with:` block.

### Create a bootstrapping image

It's really annoying to have a big inline shell script just to set up the apt archive (especially with the [apt-secure issue](#add-apt-secure-support) above). It would be much nicer to have an *almost* stock Debian image. Debian 13 + lethargy-setup.

### Write some usage examples.

How are people meant to use these tools? "In their workflows" *obviously*, but more specifically. How do the tools get there (since there's no base image)? What do they do with them once installed?

This would be a good place to point out the bootstrapping problem. The self-build workflow still depends on a version of the packages already existing. How do those get there? Answer: someone clones the repo and runs `gbp buildpackage`, but that should be written down for people not already acquainted with Debian package development.

### Finish the "why this thing exists"... *thing* in the README

I didn't mean to merge that into the trunk branch quite yet. It doesn't really matter so I'm leaving it there. I'll finish it soon ^TM.

### Reevaluate the placement of scripts in `/actions/.`

Lintian complains every single time, and rightfully so. I did that so I could say "look, you *just* switch some text!" when using it. E.g.:

```yaml
uses: actions/checkout
# becomes
run: /actions/checkout.sh
```

And that's "everything" one has to do. Obviously this is not true. I expect anyone seriously trying to use this thing ~~doesn't exist~~ won't mind some new verbs. Most of the workflow script already has to change, anyway.

### Try packaging for other distros

The point of this is not to automate Debian builds, although that *is* what I had in mind when starting. The point is to have "Actions" that are install-able and handled by a package manager. It could be any package manager. It could be *several* package managers (but not at the same time in the same environment, that's silly).

I'm thinking Arch Linux should be the next platform.
