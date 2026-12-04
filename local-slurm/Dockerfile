FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        slurm-wlm slurmdbd mariadb-server munge lmod g++ make python3 python3-matplotlib \
    && rm -rf /var/lib/apt/lists/*

# Stub "gcc" and "python" modulefiles so the job scripts' `module load` lines
# run unmodified, the way they would under Lmod on an RCAC cluster.
RUN mkdir -p /opt/modulefiles/gcc /opt/modulefiles/python \
    && printf 'help([[Local stub for RCAC gcc module]])\n' > /opt/modulefiles/gcc/local.lua \
    && printf 'help([[Local stub for RCAC python module]])\n' > /opt/modulefiles/python/local.lua \
    && echo 'export MODULEPATH=/opt/modulefiles' > /etc/profile.d/zz-modulepath.sh

RUN mkdir -p /etc/slurm /var/spool/slurmctld /var/spool/slurmd /var/log/slurm \
    && chown -R slurm:slurm /var/spool/slurmctld /var/log/slurm

COPY slurm.conf /etc/slurm/slurm.conf.template
# No systemd/cgroup delegation inside a plain container.
COPY cgroup.conf /etc/slurm/cgroup.conf
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /work
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
