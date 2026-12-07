FROM ubuntu:24.04

RUN export DEBIAN_FRONTEND=noninteractive && \
    apt-get update && \
    apt-get install -y openjdk-11-jdk gosu wget ssh vim

COPY hadoop-3.4.1.tar.gz /hadoop-3.4.1.tar.gz
COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh && \
    tar -xf hadoop-3.4.1.tar.gz && \
    rm -f hadoop-3.4.1.tar.gz && \
    mv hadoop-3.4.1 /usr/local/hadoop && mkdir -p /usr/local/hadoop/hdfs && \
    ln -s /usr/lib/jvm/java-11-openjdk-$(dpkg --print-architecture) /usr/lib/jvm/java-11 && \
    \
    useradd -m hadoop -s /usr/bin/bash && chown -R hadoop:hadoop /usr/local/hadoop && \
    \
    echo 'export HADOOP_HOME=/usr/local/hadoop' >> /etc/bash.bashrc && \
    echo 'export JAVA_HOME=/usr/lib/jvm/java-11' >> /etc/bash.bashrc && \
    echo 'export PATH=${PATH}:${HADOOP_HOME}/bin:${HADOOP_HOME}/sbin' >> /etc/bash.bashrc && \
    echo 'export JAVA_HOME=/usr/lib/jvm/java-11' >> /usr/local/hadoop/etc/hadoop/hadoop-env.sh

USER hadoop

COPY core-site.xml /usr/local/hadoop/etc/hadoop/core-site.xml
COPY hdfs-site.xml /usr/local/hadoop/etc/hadoop/hdfs-site.xml

RUN ssh-keygen -t rsa -P '' -f ~/.ssh/id_rsa && \
    cat ~/.ssh/id_rsa.pub >> ~/.ssh/authorized_keys

ENTRYPOINT ["/entrypoint.sh"]

USER root
