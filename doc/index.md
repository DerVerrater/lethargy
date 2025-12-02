# Actions Manual

- [checkout](./checkout.md) -- Checkout the git repo into the runner container.
- [release-attachment](./release-attachment.md) -- Upload files from the container to a release.
- [setup-apt-source](./setup-apt-source.md) -- Configure an additional apt source list for access to additional packages.
- [deb-find-pkgs.md](./deb-find-pkgs.md) -- Outputs a list of binary packages for other tasks & jobs in the Workflow YAML.
- [apt-registry-gitea.md](./apt-registry-gitea.md) -- Upload packages to the Apt registry built into Gitea.

# To-Do's & Ideas

- Expand capabitlities of a package info collector
    1. Convert actions/deb-find-pkgs.sh into an equivalent to /usr/share/dpkg/pkg-info.mk
    2. Split version ID info out of deb-find-pkgs.sh and make a second script for all pkg info
