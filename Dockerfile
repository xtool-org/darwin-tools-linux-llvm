FROM alpine:3.23

RUN apk add cmake ninja clang lld python3 git patch

ENV CC=clang CXX=clang++

COPY build.sh /work/build.sh
COPY resources /work/resources

WORKDIR /work

ENTRYPOINT [ "/bin/sh" ]
