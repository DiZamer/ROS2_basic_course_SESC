FROM ubuntu:24.04 AS freecad

ARG FREECAD_URL=https://github.com/FreeCAD/FreeCAD/releases/download/1.1.3/FreeCAD_1.1.3-Linux-x86_64-py311.AppImage

# Official SHA256: 3a853eb69ee595f779f2255dbf80a765926981d8ff68903cefee4dfb03a8f5ef
ADD --checksum=sha256:3a853eb69ee595f779f2255dbf80a765926981d8ff68903cefee4dfb03a8f5ef ${FREECAD_URL} /tmp/freecad.AppImage
RUN chmod +x /tmp/freecad.AppImage \
    && cd /tmp \
    && /tmp/freecad.AppImage --appimage-extract \
    && rm -rf /opt/freecad \
    && mv /tmp/squashfs-root /opt/freecad \
    && rm -f /tmp/freecad.AppImage

FROM osrf/ros:jazzy-desktop

ENV DEBIAN_FRONTEND=noninteractive
ENV PIP_NO_CACHE_DIR=1

ARG USERNAME=ubuntu
ARG USER_UID=1000
ARG USER_GID=$USER_UID

# Work around apt HTTP pipelining/mirror response mixups (seen on Docker Desktop Windows).
RUN printf '%s\n' \
        'Acquire::http::Pipeline-Depth "0";' \
        'Acquire::https::Pipeline-Depth "0";' \
        'Acquire::http::No-Cache "true";' \
        'Acquire::https::No-Cache "true";' \
        'Acquire::Retries "5";' \
        > /etc/apt/apt.conf.d/99course-apt \
    && rm -rf /var/lib/apt/lists/*

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    gdb \
    git \
    curl \
    ca-certificates \
    gnupg \
    lsb-release \
    tree \
    sudo \
    python3-pip \
    python3-colcon-common-extensions \
    python3-rosdep \
    python3-vcstool \
    python3-setuptools \
    python3-wheel \
    python3-venv \
    xvfb \
    x11vnc \
    novnc \
    python3-websockify \
    fluxbox \
    net-tools \
    x11-utils \
    xterm \
    mesa-utils \
    xauth \
    dbus-x11 \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get update && apt-get install -y --no-install-recommends \
    ros-jazzy-ros-gz \
    ros-jazzy-robot-state-publisher \
    ros-jazzy-joint-state-publisher \
    ros-jazzy-joint-state-publisher-gui \
    ros-jazzy-xacro \
    ros-jazzy-tf2-tools \
    ros-jazzy-nav2-bringup \
    ros-jazzy-slam-toolbox \
    ros-jazzy-robot-localization \
    ros-jazzy-twist-mux \
    ros-jazzy-ros2-control \
    ros-jazzy-ros2-controllers \
    ros-jazzy-moveit \
    ros-jazzy-cv-bridge \
    && rm -rf /var/lib/apt/lists/* \
    && if ! id -u $USER_UID >/dev/null 2>&1; then \
        groupadd --gid $USER_GID $USERNAME && \
        useradd -s /bin/bash --uid $USER_UID --gid $USER_GID -m $USERNAME; \
    fi \
    && echo "$USERNAME ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME \
    && usermod --append --groups video,dialout,plugdev $USERNAME

# GUI assets for headless VNC/noVNC access
COPY .devcontainer/start_gui.sh /usr/local/bin/start_gui.sh
COPY .devcontainer/gui_check.sh /usr/local/bin/gui_check.sh
COPY .devcontainer/novnc_index.html /usr/share/novnc/index.html
COPY .devcontainer/freecad.sh /usr/local/bin/freecad
COPY .devcontainer/freecad_check.sh /usr/local/bin/freecad_check.sh
COPY --from=freecad /opt/freecad /opt/freecad
RUN /opt/freecad/usr/bin/python -m pip install --no-cache-dir \
        urdf_parser_py xmltodict pycollada PyQt5 lxml
RUN chmod +x /usr/local/bin/start_gui.sh /usr/local/bin/gui_check.sh \
             /usr/local/bin/freecad /usr/local/bin/freecad_check.sh \
    && ln -s /opt/freecad/usr/bin/freecadcmd /usr/local/bin/freecadcmd \
    && mkdir -p /tmp/.X11-unix \
    && chmod 1777 /tmp/.X11-unix

USER $USERNAME

ARG ROBOTCAD_REPO=https://github.com/drfenixion/freecad.robotcad.git
ARG ROBOTCAD_REF=d2e3a3bd6186491db39bc08ec7034a1ce90cd88b

RUN mkdir -p ~/.local/share/FreeCAD/Mod/freecad.robotcad \
    && cd ~/.local/share/FreeCAD/Mod/freecad.robotcad \
    && git init -q \
    && git remote add origin "$ROBOTCAD_REPO" \
    && git fetch --depth 1 origin "$ROBOTCAD_REF" \
    && git checkout -q FETCH_HEAD

RUN echo "source /opt/ros/jazzy/setup.bash" >> ~/.bashrc

# Fallback overlay: whenever a workspace overlay exists, source it automatically
# in new terminals, even if postCreateCommand was skipped (e.g. plain Reopen).
RUN echo 'for _d in /workspaces/*/2_code /workspaces/*/2_homework; do [ -f "$_d/install/setup.bash" ] && source "$_d/install/setup.bash"; done; unset _d' >> ~/.bashrc