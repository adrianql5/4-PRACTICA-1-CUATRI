#!/bin/bash
set -e
PS1=1 source /etc/bash.bashrc
mkdir /run/sshd && /usr/sbin/sshd
chown hadoop /usr/local/hadoop/hdfs
if [ "$1" = "master" ]; then
  [ -z "$(ls -A /usr/local/hadoop/hdfs)" ] && gosu hadoop hdfs namenode -format -nonInteractive
  gosu hadoop start-dfs.sh
else
  gosu hadoop hdfs --daemon start datanode
fi
exec tail -f /dev/null
