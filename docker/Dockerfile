FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    USER_NAME=user \
    USER_UID=6000 \
    USER_GID=6000 \
    TZ=UTC

# Базовые пакеты + sudo + tiny-init
RUN echo "deb http://deb.debian.org/debian bookworm-backports main contrib non-free non-free-firmware" \
      > /etc/apt/sources.list.d/bookworm-backports.list \
    && apt-get update && apt-get install -y --no-install-recommends \
    bash sudo tzdata ca-certificates curl wget git \
    make cmake ninja-build pkg-config upx-ucl zip unzip xz-utils \
    patch autoconf \
    gosu tini openssh-server \
    mingw-w64 mingw-w64-tools gcc-mingw-w64 g++-mingw-w64 \
    wine wine64 \
    golang-go \
 && rm -rf /var/lib/apt/lists/*

# директории
RUN mkdir -p /sources /builds /run/sshd && \
    chmod -R 777 /sources /builds

# таймзона
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ >/etc/timezone

# пользователь
RUN groupadd -g $USER_GID $USER_NAME && \
    useradd -m -s /bin/bash -u $USER_UID -g $USER_GID -G sudo $USER_NAME && \
    echo "$USER_NAME ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/10-$USER_NAME && \
    chmod 400 /etc/sudoers.d/10-$USER_NAME

# алиасы
RUN echo "alias ll='ls -lart'" >> /home/${USER_NAME}/.bashrc && \
    echo "alias g='which gcc g++ i686-w64-mingw32-gcc x86_64-w64-mingw32-gcc make upx wine go | sort -u'" >> /home/${USER_NAME}/.bashrc && \
    chown -R ${USER_NAME}:${USER_NAME} /home/${USER_NAME}

# entrypoint
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

WORKDIR /sources

ENTRYPOINT ["/usr/bin/tini", "--", "/entrypoint.sh"]
CMD ["/bin/bash"]
