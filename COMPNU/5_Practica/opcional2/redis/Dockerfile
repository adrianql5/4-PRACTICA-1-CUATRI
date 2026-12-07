FROM debian:stable

RUN apt-get update && apt-get install -y gcc make wget && \
    wget https://download.redis.io/releases/redis-6.2.1.tar.gz && \
    tar xzf redis-6.2.1.tar.gz && \
    cd redis-6.2.1 && make && make install && \
    cd .. && rm -rf redis-6.2.1 redis-6.2.1.tar.gz && \
    groupadd -r redis && useradd -r -g redis -M redis && \
    mkdir /data && chown redis:redis /data

USER redis
WORKDIR /data
EXPOSE 6379
#ENTRYPOINT ["redis-server", "--protected-mode", "no"]
