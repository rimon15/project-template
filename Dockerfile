FROM nvidia/cuda:13.5.1-cudnn-runtime-ubuntu26.04

# General stuff
RUN apt update && apt install -y --no-install-recommends \
  vim \
  tmux \
  git \
  curl \
  procps \
  unzip \
  ca-certificates \
  ncurses-term \
  openssh-client \
  htop

# Ubuntu 26.04 ships NVTOP 3.2. Use the stable PPA for 4.x.
RUN curl -fsSL 'https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x841D3BCEAB2EAB90D9FBCD98C39C03E944854141' \
    -o /etc/apt/keyrings/nvtop.asc \
  && echo 'deb [signed-by=/etc/apt/keyrings/nvtop.asc] https://ppa.launchpadcontent.net/quentiumyt/nvtop/ubuntu resolute main' \
    > /etc/apt/sources.list.d/nvtop.list

# C compiler and Python headers: Triton builds a small C module at runtime (vllm and torch.compile kernels)
RUN apt-get update --error-on=any && apt-get install -y --no-install-recommends \
  nvtop \
  gcc \
  libc6-dev \
  python3-dev

# Matplotlib text.usetex support for plotting notebooks
RUN apt-get update && apt-get install -y --no-install-recommends \
  cm-super \
  dvipng \
  ghostscript \
  texlive-fonts-recommended \
  texlive-latex-base \
  texlive-latex-extra

# Install AWS CLI
RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "/tmp/awscliv2.zip"
RUN unzip /tmp/awscliv2.zip -d /tmp
RUN bash /tmp/aws/install
RUN rm -rf /tmp/aws /tmp/awscliv2.zip

# install gcloud cli
RUN apt update && apt install -y apt-transport-https gnupg curl
RUN curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg \
  | gpg --dearmor --yes -o /usr/share/keyrings/cloud.google.gpg
RUN chmod 644 /usr/share/keyrings/cloud.google.gpg
RUN echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" \
  | tee /etc/apt/sources.list.d/google-cloud-sdk.list
RUN apt update && apt install -y google-cloud-cli

# install FZF
RUN git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
RUN ~/.fzf/install --all

# install uv
ADD https://astral.sh/uv/install.sh /uv-installer.sh
RUN sh /uv-installer.sh && rm /uv-installer.sh
ENV PATH="/root/.local/bin/:$PATH"
