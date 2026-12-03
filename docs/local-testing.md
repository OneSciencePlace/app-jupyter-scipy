# Running app-jupyter-scipy on your own computer

You don't need any of this to make your own image: GitHub builds it (see
"Make your own" in the [README](../README.md)). This is for trying an image on
your own computer or a cluster before it is used through OSP.

The image is built for Intel and AMD (amd64) processors. On a Mac with Apple
Silicon a session cannot start, even under emulation (app-jupyter's
[docs/local-testing.md](https://github.com/OneSciencePlace/app-jupyter/blob/main/docs/local-testing.md)
says why).

## With Docker

From the folder with your notebooks:

```bash
export OSP_APP_TOKEN=$(openssl rand -hex 32)
docker run --rm --user "$(id -u):$(id -g)" \
  -p 127.0.0.1:8888:8888 -v "$PWD:/data" \
  -e OSP_APP_PORT=8888 -e OSP_APP_BIND=0.0.0.0 -e OSP_APP_TOKEN \
  ghcr.io/onescienceplace/app-jupyter-scipy:latest
```

Then open `http://localhost:8888/?token=` followed by the token. Use
`localhost`, not your computer's address.

- `-e OSP_APP_TOKEN` with no `=value` copies the token from your environment:
  a token on a command line can be seen by other users of the machine. Leave
  it out and the container makes its own token and prints the link.
- `--user "$(id -u):$(id -g)"` makes files the session saves belong to you,
  not to `root`. app-jupyter's
  [docs/local-testing.md](https://github.com/OneSciencePlace/app-jupyter/blob/main/docs/local-testing.md#why---user)
  explains the rest, including the harmless "whoami will fail" line.
- For your own image, replace `app-jupyter-scipy` with your repository's
  name. To build it yourself instead: `docker build -t my-image:dev .` in a
  copy of the repository, then run `my-image:dev`.

## With Apptainer, as OSP does

On a Linux machine or a cluster login:

```bash
apptainer pull app-jupyter-scipy.sif oras://ghcr.io/onescienceplace/app-jupyter-scipy-sif:latest

export OSP_APP_TOKEN=$(openssl rand -hex 32)
export APPTAINERENV_OSP_APP_TOKEN="$OSP_APP_TOKEN"   # SingularityCE: SINGULARITYENV_OSP_APP_TOKEN
mkdir -p tmp
apptainer run \
  --contain --pid --ipc --cleanenv --no-mount bind-paths,cwd \
  --pwd "$PWD" --bind "$PWD:$PWD" \
  --env OSP_APP_PORT=8888 --env TMPDIR="$PWD/tmp" \
  app-jupyter-scipy.sif
```

The flags on the `apptainer run` line are OSP's interactive run profile
([osp-portal.md](osp-portal.md)): the session sees only the working directory,
and its home and `/tmp` are private and empty. On a cluster node, forward the
port to your computer first (`ssh -L 8888:127.0.0.1:8888 <node>`), then open
the link on `localhost`.

`latest` is fine for a try. What OSP uses is a release, pinned by its digest.

## What to check

- Every package you listed imports in a notebook.
- A notebook that uses Dask runs (`from distributed import Client; Client()`).
- **File > Shut Down** ends the session, and the terminal you started it from
  returns.
- The build log has no `WARNING` besides the debugger's.

OSP staff run the full checks before a release
([osp-portal.md](osp-staff.md#testing-before-a-release)).
