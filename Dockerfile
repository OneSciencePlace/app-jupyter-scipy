# app-jupyter-scipy: JupyterLab with the scientific Python stack of the Jupyter
# Docker Stacks' scipy-notebook, adapted for shared research computing systems.
#
# You do not need to edit this file. To make your own image, change
# requirements.txt (Python packages) and, rarely, apt.txt (system packages):
# see README.md, "Make your own".
#
# Everything about the session -- the token gate, JupyterLab on a Unix socket,
# the private session directory, Dask secured per session -- comes from the
# base image, app-jupyter, pinned here by tag and digest.
FROM ghcr.io/onescienceplace/app-jupyter:4.6.3-osp4@sha256:fe97870ab2827ed4696329c7612dbb06d0ddcd547820dba30c8b3911501eeefe

# Your packages: requirements.txt, apt.txt (and session.d/, if you add one).
COPY . /tmp/osp/
RUN /app/osp/install.sh /tmp/osp

# Always the last RUN line: strips setuid bits, then warns about anything amiss
# (it never stops the build; read the WARNING lines in the log).
RUN /app/osp/finish-build.sh
