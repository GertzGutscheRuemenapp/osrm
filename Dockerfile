FROM ghcr.io/project-osrm/osrm-backend:v5.27.1@sha256:855614a38f464b0558a2ad6eaa7cb8c139f39887da9b38b485ce453c6e6e6124 AS osrm
FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        expat \
        libboost-chrono1.74.0 \
        libboost-date-time1.74.0 \
        libboost-filesystem1.74.0 \
        libboost-iostreams1.74.0 \
        libboost-program-options1.74.0 \
        libboost-regex1.74.0 \
        libboost-system1.74.0 \
        libboost-thread1.74.0 \
        liblua5.4-0 \
        python3-venv \
    && rm -rf /var/lib/apt/lists/*

# Retain the original OSRM executables, TBB libraries, and Lua profiles.
COPY --from=osrm /usr/local/bin/ /usr/local/bin/
COPY --from=osrm /usr/local/lib/ /usr/local/lib/
COPY --from=osrm /opt/ /opt/
RUN ldconfig \
    && python3 -m venv /venv
ENV PATH="/venv/bin:${PATH}"

WORKDIR /app
COPY code/requirements.txt .
RUN python -m pip install --no-cache-dir -r requirements.txt
COPY code/app.py code/test_app.py ./
COPY code/testdata/ ./testdata/

EXPOSE 5000-5010
EXPOSE 8001

CMD ["python", "app.py"]

