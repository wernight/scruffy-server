FROM python:3.15-alpine3.25

LABEL org.opencontainers.image.authors="Werner Beroux <werner@beroux.com>"

COPY requirements.txt /opt/scruffy-server/

RUN set -x \
    && apk add --no-cache \
        fontconfig \
        graphviz \
        rsvg-convert \
    && apk add --no-cache -t .build-deps \
        make \
        g++ \
    # Scruffy-looking font.
    && mkdir -p /usr/share/fonts/opentype/dion \
    && cd /usr/share/fonts/opentype/dion \
    && wget -O dion.zip 'https://dl.dafont.com/dl/?f=dion' \
    && unzip dion.zip \
    && rm dion.zip \
    && fc-cache -f -v \
    # pic2plot (GNU plotutils is not packaged for Alpine).
    && wget -O- https://mirrors.kernel.org/gnu/plotutils/plotutils-2.6.tar.gz | tar -xz -C /tmp \
    && cd /tmp/plotutils-2.6 \
    # Its 2009 C code needs an old C standard to compile with a current GCC.
    && ./configure --without-libpng --without-x CFLAGS='-O2 -std=gnu89' \
    && make install \
    && make installcheck \
    && cd pic2plot \
    && make install \
    && cd / \
    && rm -rf /tmp/plotutils-2.6 \
    && pip install --no-cache-dir -r /opt/scruffy-server/requirements.txt \
    && apk del --purge .build-deps \
    && adduser -S -u 35726 -s /sbin/nologin scruffy

COPY . /opt/scruffy-server

# Run as non-root user
USER scruffy

WORKDIR /opt/scruffy-server
EXPOSE 8080
CMD ["python", "server.py"]
