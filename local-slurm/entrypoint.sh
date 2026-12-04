#!/bin/bash
set -e

node_line="$(slurmd -C | head -n 1) State=UNKNOWN"
sed "s|__NODE_LINE__|${node_line}|" /etc/slurm/slurm.conf.template > /etc/slurm/slurm.conf

if [ ! -f /etc/munge/munge.key ]; then
    mungekey --create --keyfile /etc/munge/munge.key
fi
chown munge:munge /etc/munge/munge.key
chmod 400 /etc/munge/munge.key
mkdir -p /run/munge && chown munge:munge /run/munge
su -s /bin/bash munge -c "munged"

# Accounting database for sacct. Throwaway password, regenerated each start.
db_pass="$(head -c 18 /dev/urandom | base64 | tr -dc 'A-Za-z0-9')"
mkdir -p /run/mysqld && chown mysql:mysql /run/mysqld
mysqld_safe >/dev/null 2>&1 &
until mysqladmin ping --silent 2>/dev/null; do sleep 0.5; done
mysql -e "CREATE DATABASE IF NOT EXISTS slurm_acct_db;
          CREATE USER IF NOT EXISTS 'slurm'@'localhost';
          ALTER USER 'slurm'@'localhost' IDENTIFIED BY '${db_pass}';
          GRANT ALL ON slurm_acct_db.* TO 'slurm'@'localhost';"

cat > /etc/slurm/slurmdbd.conf <<EOF
AuthType=auth/munge
DbdHost=localhost
SlurmUser=slurm
PidFile=/run/slurmdbd.pid
LogFile=/var/log/slurm/slurmdbd.log
StorageType=accounting_storage/mysql
StorageHost=localhost
StorageUser=slurm
StoragePass=${db_pass}
StorageLoc=slurm_acct_db
EOF
chown slurm:slurm /etc/slurm/slurmdbd.conf
chmod 600 /etc/slurm/slurmdbd.conf

slurmdbd
until sacctmgr -n show cluster >/dev/null 2>&1; do sleep 0.5; done
sacctmgr -i add cluster localcluster >/dev/null 2>&1 || true

rm -f /run/slurmctld.pid /run/slurmd.pid
slurmctld -i
slurmd

# `docker stop` sends SIGTERM to PID 1: shut the daemons down cleanly so
# slurmctld saves its state files and the next `docker start` can recover.
stop_all() {
    scontrol shutdown >/dev/null 2>&1 || true
    sleep 2
    pkill slurmdbd || true
    mysqladmin shutdown 2>/dev/null || true
    exit 0
}
trap stop_all TERM INT
sleep infinity &
wait $!
