ARG DOCKER_TAG_BASE=openscad/wasm-base-release

FROM ${DOCKER_TAG_BASE} AS build

ARG EMSCRIPTEN_FLAGS=""
ARG CMAKE_BUILD_TYPE=Release
ARG CMAKE_BUILD_PARALLEL_LEVEL=4

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get -y full-upgrade

ENV CMAKE_BUILD_TYPE="${CMAKE_BUILD_TYPE}"
ENV CMAKE_C_FLAGS="${EMSCRIPTEN_FLAGS}"
ENV CMAKE_CXX_FLAGS="${EMSCRIPTEN_FLAGS}"
ENV CMAKE_EXE_LINKER_FLAGS="${EMSCRIPTEN_FLAGS}"

COPY . .
RUN emcmake cmake -B ../build . \
        -DBoost_USE_STATIC_RUNTIME=ON \
        -DBoost_USE_STATIC_LIBS=ON \
        -DCMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE} \
        -DCMAKE_BUILD_PARALLEL_LEVEL=${CMAKE_BUILD_PARALLEL_LEVEL} \
        -DEXPERIMENTAL=ON \
        -DHEADLESS=ON \
        -DNULLGL=ON \
        -DSNAPSHOT=ON \
        -G Ninja && \
    cmake --build ../build --parallel

# For DIST_ONLY=1
FROM scratch AS dist
COPY --from=build /home/build/openscad.js /openscad.wasm.js
COPY --from=build /home/build/openscad.wasm* /

# The full build image stays the default target
FROM build
