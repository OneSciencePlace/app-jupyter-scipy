# app-jupyter-scipy

JupyterLab with the scientific Python packages of the
[Jupyter Docker Stacks](https://github.com/jupyter/docker-stacks)'
`scipy-notebook` (pandas, NumPy, SciPy, scikit-learn, matplotlib, Dask and the
rest), made for shared research computing systems: one image that works at
many HPC centers, where many people's sessions run side by side on the same
machines and each stays private to the person who started it.

It is also **the example to copy**. To make a Jupyter app with your own
packages, you change a list of package names. You don't need the command
line, Docker, or to know how the image is built.

This repository builds the image `ghcr.io/onescienceplace/app-jupyter-scipy`
and its Apptainer copy, `ghcr.io/onescienceplace/app-jupyter-scipy-sif`.

## Make your own

All of it happens in GitHub's web pages:

1. On this repository's page, click **Use this template** > **Create a new
   repository**, owned by `OneSciencePlace`, named `app-jupyter-<what it is for>`.
2. Edit `requirements.txt`: one Python package per line, as `name==version`.
3. Only if a package needs one, add a system package to `apt.txt`.
4. Wait for the build in the **Actions** tab (10 to 20 minutes), and read its
   `WARNING` lines.
5. Make a release, `v1.0.0`.

Each step in detail, what to do when a build fails, and what your image
inherits from its base: [docs/build-your-own.md](docs/build-your-own.md).
OSP staff can help at every step.

## Using it

On OSP you start the app from the portal and open the private link you are
given (to set it up in a portal yourself: [docs/osp-app-setup.md](docs/osp-app-setup.md)).
To try it on your own computer, see [docs/local-testing.md](docs/local-testing.md).

If you know the Docker Stacks images: on HPC systems this image runs as an
Apptainer (Singularity) image, not a Docker container, and that changes a few
things.

- **Who you are.** The session runs as the cluster account that started it
  (your own, or the account the portal uses), not as `jovyan`. `whoami` and
  file owners show that account.
- **Where your files are.** JupyterLab opens in the session's working
  directory (on a cluster, the job's directory), not `/home/jovyan/work`.
  **Save your work there.** Your home directory depends on how the app is set
  up: often a fresh, empty one for each session, but a class or your own
  cluster account may give you one that lasts. If you are not sure, save in
  the working directory.
- **What the session sees.** It starts with a clean environment and only the
  directories it is given: your cluster shell's settings, loaded modules and
  other directories aren't inside it.
- **Packages of your own.** Run `osp-venv` in a terminal: it makes an
  environment and a kernel, "Python 3 (mine)", where `%pip install` works, if
  the machine can reach the internet. With a home that lasts, the environment
  lasts too: run `osp-venv <name>` again in each new session to get its kernel
  back. Packages everyone needs belong in `requirements.txt`, in a new
  release.
- **Saved outputs need a re-run in a new session:** charts and widgets
  reappear when their cells are run again, because Jupyter does not trust
  output from an earlier session.
- **The session ends** when you choose **File > Shut Down**, or when the
  job's time runs out. Closing the tab does not end it.

### Dask

`Client()` and `LocalCluster()` start a cluster as in any tutorial. Behind
the scenes the base image makes a certificate for each session, so no other
session on the same machine can connect to your cluster.

One exception: Dask's dashboard (port 8787) has no login, and anyone who can
reach the machine over the network can view it. It shows your tasks and logs,
not your data, and cannot run code. If you don't need it, start the cluster
with `LocalCluster(dashboard_address=None)`.

## What is in it, compared with scipy-notebook

| | |
|---|---|
| Python packages | The same list (`requirements.txt`), pinned to versions that install together. Python 3.14. |
| Command-line tools | git, curl, nano, vim, less, unzip (`apt.txt`), and a terminal in JupyterLab. |
| PDF export | pandoc and TeX Live: **File > Save and Export Notebook As > PDF** works. |
| LaTeX in plots, animations | dvipng and cm-super (matplotlib's `usetex`), ffmpeg. |
| Compilers | build-essential, for Cython. |
| Installing packages | From PyPI with pip, at build time; `osp-venv` in a session. No conda or mamba, so conda-only packages are not available. |
| Not included | The classic Notebook interface, JupyterHub's single-user server. |

## More documentation

| Document | For |
|---|---|
| [docs/build-your-own.md](docs/build-your-own.md) | making your own app from this one: your program, your packages, the command it runs |
| [docs/local-testing.md](docs/local-testing.md) | running the image on your own computer, with Docker or Apptainer |
| [docs/osp-app-setup.md](docs/osp-app-setup.md) | setting the app up in an OSP portal, step by step |
| [docs/osp-portal.md](docs/osp-portal.md) | how OSP runs the image: the run options, the token, versions |
| [docs/osp-staff.md](docs/osp-staff.md) | for OSP staff: testing and validation before a release |
| [OVERVIEW.md](OVERVIEW.md) | the short description shown to users |
| [app-jupyter](https://github.com/OneSciencePlace/app-jupyter) | the base image: how sessions work, `osp-venv`, session hooks, the build tools (its `docs/how-it-works.md`) |

## Files

| File | What it is |
|---|---|
| `requirements.txt` | Python packages. **The file to change.** |
| `apt.txt` | System packages, Debian names. Change only if a package needs one. |
| `Dockerfile` | Three steps on the base image `app-jupyter`, pinned by tag and digest. No need to edit. |
| `OVERVIEW.md` | What the app is, in plain language, for its users. |
| `test/kernel-code.py` | For OSP staff's checks ([docs/osp-portal.md](docs/osp-portal.md)). Not part of the image. |
| `.github/workflows/build-and-push.yml` | Builds the image and its `.sif` on every commit to `main` and every release. Do not edit. |
| `docs/` | The documentation above. Not part of the image. |

An image may also run its own commands at the start of every session, and add
its own build steps: [docs/build-your-own.md](docs/build-your-own.md#more-than-a-list-of-packages).
