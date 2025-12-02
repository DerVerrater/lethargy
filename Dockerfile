# This Dockerfile is a shortcut for the bootstrapping problem.
#
# See README.md section titled "Using the prototype image"
FROM debian:13

# Cache for building
RUN echo 'Acquire::http { Proxy "http://10.0.0.25:3142"; }' > /etc/apt/apt.conf.d/99proxy
RUN apt update;
RUN apt install -y --no-install-recommends curl git

RUN curl http://10.0.0.25:3000/api/packages/robert/debian/repository.key -o /etc/apt/keyrings/gitea-robert.asc
RUN echo "deb [signed-by=/etc/apt/keyrings/gitea-robert.asc] http://10.0.0.25:3000/api/packages/robert/debian trixie main" | tee -a /etc/apt/sources.list.d/gitea.list

# Cache for running (in my pocket-datacenter docker compose network)
RUN echo 'Acquire::http { Proxy "http://aptcache:3142"; }' > /etc/apt/apt.conf.d/99proxy

COPY actions /actions
RUN chmod +x /actions/*
RUN chmod +x /actions/lib/*

