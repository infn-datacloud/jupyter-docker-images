# Image name: harbor.cloud.infn.it/datacloud-jupyter/jhub-singlenode:2.3.1

# JupyterHub with DockerSpawner and OAuth (IAM); Ubuntu 24.04 from the base image.
ARG BASE_IMAGE="jupyterhub/jupyterhub:5.6.0"
FROM ${BASE_IMAGE}

LABEL org.opencontainers.image.title="jhub-singlenode" \
      org.opencontainers.image.description="JupyterHub single-node" \
      org.opencontainers.image.vendor="INFN-DataCloud"

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    SHELL=/bin/bash 

# The Hub uses the external configurable-http-proxy container: no Node.js here.
RUN DEBIAN_FRONTEND=noninteractive apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get full-upgrade -y && \
    DEBIAN_FRONTEND=noninteractive apt-get purge -y nodejs npm && \
    DEBIAN_FRONTEND=noninteractive apt autoremove -y && \
    rm -rf /var/lib/apt/lists/* /usr/local/lib/node_modules /usr/local/lib/package*.json \
           /usr/local/bin/configurable-http-proxy

# --- Python packages -----------------------------------------------
RUN python3 -m pip install --no-cache-dir --upgrade \
        "dockerspawner==13.*" \
        "oauthenticator>=17.1.0,<18" \
        "jupyterhub-idle-culler==1.*" \
        "pyjwt>=2.8"

# --- Hub Config ----------------------------------------------------------
COPY jupyterhub_config.py /srv/jupyterhub/jupyterhub_config.py

# State Directories 
RUN mkdir -p /srv/jupyterhub/cookies /srv/jupyterhub/db

WORKDIR /srv/jupyterhub

EXPOSE 8088 8081

CMD ["jupyterhub", "--config=/srv/jupyterhub/jupyterhub_config.py"]
