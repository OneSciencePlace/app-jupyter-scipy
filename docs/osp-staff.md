# app-jupyter-scipy: for OSP staff

What OSP staff test and validate before OSP offers this image, and when. The
procedures are in OSP's internal `osp-ops` repository
(`runbooks/validate-system.md`, with the scripts in `tools/`); this page has
what is particular to this image. How OSP runs the image is in
[osp-portal.md](osp-portal.md); how to set it up in the portal, in
[osp-app-setup.md](osp-app-setup.md).

## Validation

Before the portal offers an interactive image on a system, three validations
must pass: the system, the image (by digest) and the two together, through the
Satellite proxy. They are recorded in OSP's internal `osp-ops` repository
(`inventory/validations.yml`). Every rebuild, a release included, is a new
digest and is validated again.

## Testing before a release

This repository has no tests of its own: app-jupyter's `test/run.sh` covers
what it inherits. Part B runs from an `osp-ops` checkout, with the script that
starts what this image ships, on the build to be released (`sha-<short>` for a
branch build, or the digest of `latest` for a change made on `main`) and again
on the release:

```bash
bash tools/validate.sh app --kind web \
  --image ghcr.io/onescienceplace/app-jupyter-scipy-sif:<tag> \
  --kernel-code test/kernel-code.py --by "<your name>"
```

`test/kernel-code.py` starts a Dask cluster, imports every package, and says
which port is which (`listener <host:port> <role>` lines). `validate.sh`
matches those to the listeners it finds and probes each from outside the
session; the record gets a table. Expect:

| Listener | Result |
|---|---|
| Dask scheduler, nanny, worker | PASS: they refuse a client without the session's certificate (app-jupyter's `50-dask-tls.sh`) |
| Dask dashboard on `0.0.0.0:8787`; each worker's `/health` and `/metrics` | WARN: they answer without a login (NEW-19, open) |
| the kernel's own pipe | INFO (ZeroMQ, signed with the kernel's key) |
| the kernel's debugger | WARN, explained in the record by `validate.sh` (app-jupyter `4.6.3-osp4` and later) |

For an image made from this one, copy `test/kernel-code.py` and keep what it
ships: drop Dask's lines if Dask is gone, and add lines for any other package
that starts a server. `test/` is not part of the image.

The order of a release, and what every repository runs: `osp-ops`,
`runbooks/validate-system.md`, "What to run, per repository".

## A new image made from this one

It gets its own row in that runbook table, and the same part B command with
its own image name. If its packages start servers this one doesn't (Ray,
TensorBoard, Bokeh or Panel servers…), its `test/kernel-code.py` starts them
too, so the record lists every listener.
