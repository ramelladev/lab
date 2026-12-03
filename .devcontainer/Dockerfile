FROM fedora:41

RUN dnf install -y \
    git curl wget unzip \
    tmux vim \
    age \
    python3 python3-pip \
    && dnf clean all

RUN printf '[kubernetes]\nname=Kubernetes\nbaseurl=https://pkgs.k8s.io/core:/stable:/v1.31/rpm/\nenabled=1\ngpgcheck=1\ngpgkey=https://pkgs.k8s.io/core:/stable:/v1.31/rpm/repodata/repomd.xml.key\n' \
    > /etc/yum.repos.d/kubernetes.repo \
    && dnf install -y kubectl \
    && dnf clean all

RUN dnf copr enable -y atim/starship \
    && dnf install -y starship \
    && dnf clean all

RUN rpm --import https://packages.microsoft.com/keys/microsoft.asc \
    && dnf install -y https://packages.microsoft.com/config/rhel/9/packages-microsoft-prod.rpm \
    && dnf install -y azure-cli \
    && dnf clean all

RUN curl https://mise.run | sh
ENV PATH="/root/.local/bin:$PATH"

COPY .mise.toml /root/.config/mise/config.toml
RUN mise install

ARG USERNAME=bjr
RUN useradd -m -s /bin/bash $USERNAME \
    && echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

USER $USERNAME
