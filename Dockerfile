# Lightweight Ubuntu base
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Etc/UTC

# Install desktop + XRDP + tools
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      xrdp xorgxrdp \
      lxde-core lxterminal lxsession \
      dbus-x11 sudo curl wget unzip ca-certificates \
      net-tools iproute2 python3 && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Create user
ARG APPUSER=app
RUN useradd -m -s /bin/bash ${APPUSER} && \
    usermod -aG sudo ${APPUSER} && \
    echo "${APPUSER} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${APPUSER}

# Default desktop session for XRDP
RUN echo "startlxsession" > /home/${APPUSER}/.xsession && \
    chown ${APPUSER}:${APPUSER} /home/${APPUSER}/.xsession

# Install ngrok
RUN curl -L -o /tmp/ngrok.zip https://bin.equinox.io/c/4VmDzA7iaHb/ngrok-stable-linux-amd64.zip && \
    unzip -o /tmp/ngrok.zip -d /usr/local/bin && \
    chmod +x /usr/local/bin/ngrok && \
    rm -f /tmp/ngrok.zip

# Copy startup script
COPY start.sh /usr/local/bin/start.sh
RUN chmod +x /usr/local/bin/start.sh

# Default ENV
ENV XRDP_USER=app
ENV XRDP_PASS=123456
ENV NGROK_AUTHTOKEN=2zoLgLlsk2wAQl4f3b63GftvBJl_7bob4yt73qKpvb27s55X7

# Run
CMD ["/usr/local/bin/start.sh"]
