#checkov:skip=CKV_DOCKER_2: HEALTHCHECK not required - Health checks are implemented downstream of this image

FROM docker.io/library/ubuntu:24.04@sha256:541f4bc68ba6724c7bbf055e3f8e9fd1be134f690a5521a22e7904249ed82f09

LABEL org.opencontainers.image.vendor="Ministry of Justice" \
      org.opencontainers.image.authors="Analytical Platform (analytical-platform@digital.justice.gov.uk)" \
      org.opencontainers.image.title="Airflow R Base" \
      org.opencontainers.image.description="Airflow R base image for Analytical Platform" \
      org.opencontainers.image.url="https://github.com/ministryofjustice/analytical-platform-airflow-r-base"

ARG AIRFLOW_RUNTIME_VERSION="default"

ENV CONTAINER_USER="analyticalplatform" \
    CONTAINER_UID="1000" \
    CONTAINER_GROUP="analyticalplatform" \
    CONTAINER_GID="1000" \
    AIRFLOW_RUNTIME="r" \
    AIRFLOW_RUNTIME_VERSION="${AIRFLOW_RUNTIME_VERSION}" \
    ANALYTICAL_PLATFORM_DIRECTORY="/opt/analyticalplatform" \
    DEBIAN_FRONTEND="noninteractive" \
    AWS_CLI_VERSION="2.44.9" \
    CUDA_VERSION="13.5.0" \
    NVIDIA_DISABLE_REQUIRE="true" \
    NVIDIA_CUDA_COMPAT_VERSION="620.70.10-1ubuntu1" \
    NVIDIA_CUDA_CUDART_VERSION="13.5.76-1" \
    R_VERSION="4.6.2-3.2404.0" \
    NVIDIA_VISIBLE_DEVICES="all" \
    NVIDIA_DRIVER_CAPABILITIES="compute,utility" \
    LD_LIBRARY_PATH="/usr/local/nvidia/lib:/usr/local/nvidia/lib64" \
    PATH="/usr/local/nvidia/bin:/usr/local/cuda/bin:/home/analyticalplatform/.local/bin:${PATH}"

SHELL ["/bin/bash", "-e", "-u", "-o", "pipefail", "-c"]

# User Configuration
RUN <<EOF
userdel --remove --force ubuntu

groupadd \
  --gid ${CONTAINER_GID} \
  ${CONTAINER_GROUP}

useradd \
  --uid ${CONTAINER_UID} \
  --gid ${CONTAINER_GROUP} \
  --create-home \
  --shell /bin/bash \
  ${CONTAINER_USER}
EOF

# Base Configuration
RUN <<EOF
apt-get update --yes

apt-get install --yes \
  "apt=2.8.4ubuntu0.1" \
  "apt-transport-https=2.8.4ubuntu0.1" \
  "libapt-pkg6.0t64=2.8.4ubuntu0.1" \
  "gzip=1.12-1ubuntu3.2" \
  "ca-certificates=20261130ubuntu0.24.04.1" \
  "curl=8.5.0-2ubuntu10.18" \
  "libbrotli1=1.1.0-2ubuntu0.1" \
  "libcurl3t64-gnutls=8.5.0-2ubuntu10.18" \
  "libcurl4t64=8.5.0-2ubuntu10.18" \
  "git=1:2.43.0-1ubuntu7.5" \
  "git-man=1:2.43.0-1ubuntu7.5" \
  "gpg=2.4.4-2ubuntu17.7" \
  "jq=1.7.1-3ubuntu0.24.04.4" \
  "libjq1=1.7.1-3ubuntu0.24.04.4" \
  "libcap2=1:2.66-5ubuntu2.4" \
  "libaom3=3.8.2-2ubuntu0.2" \
  "libgnutls30t64=3.8.3-1.1ubuntu3.6" \
  "unzip=6.0-28ubuntu4.1" \
  "libc-bin=2.39-0ubuntu8.14" \
  "libc-dev-bin=2.39-0ubuntu8.14" \
  "libc-devtools=2.39-0ubuntu8.14" \
  "libc6=2.39-0ubuntu8.14" \
  "libc6-dev=2.39-0ubuntu8.14" \
  "libauthen-sasl-perl=2.1700-1ubuntu0.1" \
  "libperl5.38t64=5.38.2-3.2ubuntu0.9" \
  "perl=5.38.2-3.2ubuntu0.9" \
  "perl-base=5.38.2-3.2ubuntu0.9" \
  "perl-modules-5.38=5.38.2-3.2ubuntu0.9" \
  "libssl3t64=3.0.13-0ubuntu3.18" \
  "libpcre2-8-0=10.42-4ubuntu2.2" \
  "openssl=3.0.13-0ubuntu3.18" \
  "openssh-client=1:9.6p1-3ubuntu13.20" \
  "libheif1=1.17.6-1ubuntu4.12" \
  "libheif-plugin-aomdec=1.17.6-1ubuntu4.12" \
  "libheif-plugin-aomenc=1.17.6-1ubuntu4.12" \
  "zlib1g=1:1.3.dfsg-3.1ubuntu2.3" \
  "krb5-locales=1.20.1-6ubuntu2.13" \
  "libgssapi-krb5-2=1.20.1-6ubuntu2.13" \
  "libk5crypto3=1.20.1-6ubuntu2.13" \
  "libkrb5-3=1.20.1-6ubuntu2.13" \
  "libkrb5support0=1.20.1-6ubuntu2.13" \
  "libelf1t64=0.190-1.1ubuntu0.2" \
  "libexpat1=2.6.1-2ubuntu0.10" \
  "libsasl2-2=2.1.28+dfsg1-5ubuntu3.2" \
  "libsasl2-modules=2.1.28+dfsg1-5ubuntu3.2" \
  "libsasl2-modules-db=2.1.28+dfsg1-5ubuntu3.2" \
  "bsdutils=1:2.39.3-9ubuntu6.7" \
  "libblkid1=2.39.3-9ubuntu6.7" \
  "libmount1=2.39.3-9ubuntu6.7" \
  "libsmartcols1=2.39.3-9ubuntu6.7" \
  "libuuid1=2.39.3-9ubuntu6.7" \
  "mount=2.39.3-9ubuntu6.7" \
  "util-linux=2.39.3-9ubuntu6.7" \
  "login=1:4.13+dfsg1-4ubuntu3.4" \
  "passwd=1:4.13+dfsg1-4ubuntu3.4"

apt-get clean --yes

rm --force --recursive /var/lib/apt/lists/*

install --directory --owner "${CONTAINER_USER}" --group "${CONTAINER_GROUP}" --mode 0755 "${ANALYTICAL_PLATFORM_DIRECTORY}"
EOF

# AWS CLI
COPY --chown=nobody:nogroup --chmod=0644 src/opt/aws-cli/aws-cli@amazon.com.asc /opt/aws-cli/aws-cli@amazon.com.asc
RUN --mount=type=secret,id=build_ca_bundle,target=/etc/ssl/certs/ca-certificates.crt,mode=0444 <<EOF
gpg --import /opt/aws-cli/aws-cli@amazon.com.asc

curl --location --fail-with-body \
  "https://awscli.amazonaws.com/awscli-exe-linux-x86_64-${AWS_CLI_VERSION}.zip.sig" \
  --output "awscliv2.sig"

curl --location --fail-with-body \
  "https://awscli.amazonaws.com/awscli-exe-linux-x86_64-${AWS_CLI_VERSION}.zip" \
  --output "awscliv2.zip"

gpg --verify awscliv2.sig awscliv2.zip

unzip awscliv2.zip

./aws/install

rm --force --recursive awscliv2.sig awscliv2.zip aws
EOF

# R
# Install R (https://www.r-project.org/)
RUN --mount=type=secret,id=build_ca_bundle,target=/etc/ssl/certs/ca-certificates.crt,mode=0444 <<EOF
curl --location --fail-with-body \
  "https://cloud.r-project.org/bin/linux/ubuntu/marutter_pubkey.asc" \
  --output "marutter_pubkey.asc"

cat marutter_pubkey.asc | gpg --dearmor --output marutter_pubkey.gpg

install -D --owner root --group root --mode 644 marutter_pubkey.gpg /etc/apt/keyrings/marutter_pubkey.gpg

echo "deb [signed-by=/etc/apt/keyrings/marutter_pubkey.gpg] https://cloud.r-project.org/bin/linux/ubuntu noble-cran40/" > /etc/apt/sources.list.d/cran.list

apt-get update --yes

apt-get install --yes \
  "r-base=${R_VERSION}" \
  "r-base-core=${R_VERSION}" \
  "r-recommended=${R_VERSION}" \
  "icu-devtools=74.2-1ubuntu3.3" \
  "libicu-dev=74.2-1ubuntu3.3" \
  "libicu74=74.2-1ubuntu3.3"

apt-get clean --yes

rm --force --recursive /var/lib/apt/lists/* marutter_pubkey.asc marutter_pubkey.gpg

chown --recursive "${CONTAINER_USER}:${CONTAINER_GROUP}" /usr/local/lib/R/site-library
EOF

# NVIDIA CUDA
RUN --mount=type=secret,id=build_ca_bundle,target=/etc/ssl/certs/ca-certificates.crt,mode=0444 <<EOF
curl --location --fail-with-body \
  "https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/x86_64/3bf863cc.pub" \
  --output "3bf863cc.pub"

cat 3bf863cc.pub | gpg --dearmor --output nvidia.gpg

install -D --owner root --group root --mode 644 nvidia.gpg /etc/apt/keyrings/nvidia.gpg

echo "deb [signed-by=/etc/apt/keyrings/nvidia.gpg] https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/x86_64 /" > /etc/apt/sources.list.d/cuda.list

apt-get update --yes

apt-get install --yes \
  "cuda-cudart-13-5=${NVIDIA_CUDA_CUDART_VERSION}" \
  "cuda-compat-13-5=${NVIDIA_CUDA_COMPAT_VERSION}"

echo "/usr/local/nvidia/lib" >> /etc/ld.so.conf.d/nvidia.conf
echo "/usr/local/nvidia/lib64" >> /etc/ld.so.conf.d/nvidia.conf

apt-get clean --yes

rm --force --recursive /var/lib/apt/lists/* 3bf863cc.pub nvidia.gpg
EOF

USER ${CONTAINER_UID}
WORKDIR ${ANALYTICAL_PLATFORM_DIRECTORY}
