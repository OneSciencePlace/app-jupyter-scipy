# Making your own Jupyter app from app-jupyter-scipy

app-jupyter-scipy is the example to copy. To make a Jupyter app with your own
packages, you change a list of package names. You don't need the command line,
Docker, or to know how the image is built.

## The steps

All of this happens in GitHub's web pages.

1. **Copy this repository.** Open
   [OneSciencePlace/app-jupyter-scipy](https://github.com/OneSciencePlace/app-jupyter-scipy)
   and click **Use this template** > **Create a new repository**. Owner:
   `OneSciencePlace` (ask OSP staff if you cannot choose it). Name it
   `app-jupyter-<what it is for>`, lowercase, words joined by hyphens, for
   example `app-jupyter-genomics`.

2. **List your packages.** In your new repository, open `requirements.txt`
   and click the pencil icon to edit it. One package per line, as
   `name==version`, for example `biopython==1.86`. Find the name and the
   newest version on [pypi.org](https://pypi.org). Delete the lines for
   packages you don't need. Click **Commit changes**.

3. **System packages, only if needed.** If a package's instructions say it
   needs a system library or program (for example "requires libgdal"), add
   its Debian package name to `apt.txt` the same way. Most images need
   nothing here.

4. **Wait for the build.** Open the **Actions** tab: committing started a
   build. It takes 10 to 20 minutes. A green check means your image is ready;
   a red cross means it is not, and why is in the last lines of the failed
   step's log. The usual reasons:
   - *pip could not install requirements.txt*: a version that does not exist,
     or two packages that need different versions of a third. The log names
     them; change a version and commit again.
   - *Unable to locate package*: a typo in `apt.txt`.

   A green check can still come with warnings: open the build's log and
   search for `WARNING`. One is always there, about the debugger (below).
   Others mean the image may not work as tested, for example one of your
   packages wanting another version of the Jupyter software: pick a version
   of it that accepts this one, or ask OSP staff for help.

5. **Make a release.** Click **Releases** > **Draft a new release**. Under
   *Choose a tag*, type `v1.0.0` and pick *Create new tag on publish*. Click
   **Publish release**. This builds the version that goes into use,
   `ghcr.io/onescienceplace/<your repository>-sif:1.0.0`. For later changes,
   release `v1.0.1` for a small fix, `v1.1.0` for added packages, `v2.0.0` if
   notebooks written for the old version may no longer work.

6. **Update the description.** Edit `OVERVIEW.md` (what users see) and the
   top of the README to say what your image is for.

**Help is available at every step.** OSP staff can help you choose packages,
work out why a build failed, test your image, or check it for use on a
cluster. Send them your repository's name and what you need.

Leave the other files as they are. The `Dockerfile` does not need editing:
everything about the session comes from the base image, `app-jupyter`.

## What your image inherits

Some things come with the base image, `app-jupyter`, whatever packages you
list. They are what lets many people's sessions share a machine safely. The
build checks them and writes a `WARNING` in its log if one is broken; it does
not stop. OSP staff check an image again before it is offered on a cluster,
and some of these are needed for that:

- **Only the person who started the session gets in.** JupyterLab sits
  behind a gate that asks for the session's own token.
- **The Jupyter software stays at the tested versions** (JupyterLab 4.6.3
  and its parts). A package that needs another version is installed anyway,
  with a warning, and the image then runs Jupyter software that was not
  tested (step 4).
- **Packages come from the image only.** Kernels ignore packages installed
  in a home directory (with `pip install --user`, or left in `~/.local` from
  earlier work on the cluster), so a notebook finds the same packages in
  every session, for everyone. To give everyone a package, add it to
  `requirements.txt`. For a package of your own during a session, use
  `osp-venv` (the README's "Using it").
- **The debugger is there, with a caution.** While it is on, and until the
  kernel restarts, other programs on the same machine can connect to that
  notebook's kernel and read its variables. Leave it off for work you would
  not want seen.
- **Programs run with your own rights.** None can gain more, including ones
  installed from `apt.txt`: the build removes setuid bits. An image that
  keeps them is not offered on shared clusters.
- **The base image's own files stay as they are.** If a change replaces one,
  the build warns "files of app-jupyter were changed".
- **Servers a notebook starts are secured where possible.** Dask's cluster
  is set up for each session (the README's "Dask").

If one of these gets in the way of what you need, ask OSP staff: there is
often another way to do it.

## More than a list of packages

An image may also run its own commands at the start of every session (a
`session.d/` folder of hooks), and add build steps of its own to the
`Dockerfile`, between `install.sh` and `finish-build.sh`. app-jupyter's
[docs/build-your-own.md](https://github.com/OneSciencePlace/app-jupyter/blob/main/docs/build-your-own.md)
explains both;
[app-object-detection-jupyter](https://github.com/OneSciencePlace/app-object-detection-jupyter)
uses them.

## Testing your image

To try your image on your own computer, or on a cluster before it is used
through OSP: [local-testing.md](local-testing.md). OSP staff validate it before
it is offered to other users ([osp-staff.md](osp-staff.md)).
