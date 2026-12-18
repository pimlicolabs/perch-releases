# perch

Releases of perch: a dev machine for your agents. Point it at a bare Ubuntu
server you can ssh into, and it installs and maintains everything your coding
agents need, showing every change before it is made.

## Install

```
curl -fsSL https://raw.githubusercontent.com/pimlicolabs/perch-releases/main/install.sh | sh
```

It installs the latest release for macOS or Linux (amd64 or arm64) as
`/usr/local/bin/perch`, after checking it against the release's
`SHA256SUMS`. Set `PERCH_VERSION=v0.1.0` for a given release, or
`PERCH_INSTALL_DIR` for another directory. You can also download a binary from
[Releases](https://github.com/pimlicolabs/perch-releases/releases).

## Use

```
perch up dev@devbox      # set up, repair or upgrade the host: the same command
perch plan dev@devbox    # show what `up` would change; changes nothing
```

The host needs Ubuntu and a login user with sudo.
