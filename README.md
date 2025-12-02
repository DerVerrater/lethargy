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
