ARG DEBIAN_VERSION=trixie

FROM debian:${DEBIAN_VERSION}-slim AS build

ARG LIBSTRANGLE_VERSION=0273e318e3b0cc759155db8729ad74266b74cb9b

ENV DEBIAN_FRONTEND=noninteractive

# Install prerequisites
# - ca-certificates and git to fetch libstrangle source code
# - build-essential for gcc compiler and make
# - g++-multilib, gcc-multilib, libx11-dev, mesa-common-dev required by libstrangle
RUN apt-get update \
 && apt-get install --no-install-recommends -y \
        build-essential \
        ca-certificates \
        g++-multilib \
        gcc-multilib \
        git \
        libx11-dev \
        mesa-common-dev \
 && rm -rf /var/lib/apt/lists/*

# Build libstrangle
# Apply patch to specific commit to fix compilation errors
WORKDIR /workspace
ADD https://gitlab.com/torkel104/libstrangle.git#${LIBSTRANGLE_VERSION} .
COPY libstrangle.patch .
RUN git apply libstrangle.patch && make

FROM scratch

COPY --from=build /workspace/build/* /libstrangle/
COPY --from=build /workspace/src/vulkan/libstrangle_vk.json /libstrangle/
COPY --from=build /workspace/src/strangle.sh /workspace/src/stranglevk.sh /libstrangle/
