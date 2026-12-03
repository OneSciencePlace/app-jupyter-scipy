# How OSP runs app-jupyter-scipy

For OSP staff, and for anyone curious about what happens between a release
and a user's session. Everything about the session comes from the base image,
app-jupyter, so its
[docs/osp-portal.md](https://github.com/OneSciencePlace/app-jupyter/blob/main/docs/osp-portal.md)
applies here unchanged: the path from the portal to JupyterLab, the run
profile, the token, readiness, a persistent home, and what a session's exit
status means. This page has what differs.

## Images and versions

| Image | What it is | Pinned by |
|---|---|---|
| `ghcr.io/onescienceplace/app-jupyter-scipy` | the Docker (OCI) image | Docker app definitions; the `FROM` line of an image built on this one |
| `ghcr.io/onescienceplace/app-jupyter-scipy-sif` | the Apptainer `.sif` | Apptainer app definitions, validation records |

The two have different digests. App definitions pin `<version>@sha256:<digest>`,
never `latest`. Versions are semver from `1.0.0`; a release is a git tag
`v<version>` ("Make your own", step 5, in the [README](../README.md)).

The `FROM` line pins app-jupyter by tag and the **Docker** image's digest (not
the `.sif`'s). After an app-jupyter release, OSP staff move it to the new
digest, the image is rebuilt and released, and validated again.
