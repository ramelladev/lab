FROM fedora:41

# System tools — all available natively
RUN dnf install -y \
      git curl wget unzip \
      tmux vim \
      age \
      python3 python3-pip \
      # kubectl from Kubernetes repo
    && cat <<'EOF' > /etc/yum.repos.d/kubernetes.repo
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/v1.31/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/v1.31/rpm/repodata/repomd.xml.key
EOF
    && dnf install -y kubectl \
    # starship
    && dnf copr enable -y atim/starship \
    && dnf install -y starship \
    # azure-cli
    && rpm --import https://packages.microsoft.com/keys/microsoft.asc \
    && dnf install -y https://packages.microsoft.com/config/rhel/9/packages-microsoft-prod.rpm \
    && dnf install -y azure-cli \
    && dnf clean all

# Install mise
RUN curl https://mise.run | sh
ENV PATH="/root/.local/bin:$PATH"

# Copy and activate mise config so tools are baked in
COPY .devcontainer/.mise.toml /root/.config/mise/config.toml
RUN mise install

ARG USERNAME=bjr
RUN useradd -m -s /bin/bash $USERNAME \
    && echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

USER $USERNAME
