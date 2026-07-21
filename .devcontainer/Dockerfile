FROM swift:6.2-noble

USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        bubblewrap \
    && rm -rf /var/lib/apt/lists/*

ARG USERNAME=swift
RUN git config --system --add safe.directory '*'

USER ${USERNAME}
