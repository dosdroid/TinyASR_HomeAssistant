FROM rust:1.94-slim-bookworm AS build
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /src

# TinyASR's source and one model, from a fixed commit (git checks their hashes against it)
ARG TINYASR_REV=39021c5372df3d311c9968583c60331e03ab097b
ARG MODEL=pl-cs-sk
RUN git init -q vendor/tinyasr && cd vendor/tinyasr \
    && git remote add origin https://github.com/dkaraush/tinyasr.git \
    && git sparse-checkout set --no-cone /Cargo.toml /README.md /LICENSE /src/ "/models/$MODEL.tzf.gz" /models/silero_vad.onnx.gz \
    && git fetch -q --depth 1 --filter=blob:none origin "$TINYASR_REV" \
    && git checkout -q FETCH_HEAD \
    && mkdir /models \
    && gunzip -c "models/$MODEL.tzf.gz" > /models/model.tzf \
    && gunzip -c models/silero_vad.onnx.gz > /models/silero_vad.onnx

# our changes to TinyASR; the build stops here if one no longer fits a newer TINYASR_REV
COPY patches ./patches
RUN cd vendor/tinyasr && git apply --verbose ../../patches/*.patch

COPY Cargo.toml Cargo.lock ./
COPY src ./src
RUN cargo build --release --locked

# The Home Assistant app (docker build --target homeassistant); its models are downloaded at run time, by run.sh.
FROM build AS index
COPY tinyasr/config.yaml ./
# git's ids of the models, to check the downloads; the build stops here if the app's list of models is out of date
RUN mkdir /index \
    && git -C vendor/tinyasr rev-parse HEAD > /index/rev \
    && git -C vendor/tinyasr ls-tree HEAD models/ > /index/models \
    && sed -n 's/^  model: list(\(.*\))$/\1/p' config.yaml | tr '|' '\n' | sort > /tmp/offered \
    && sed -n 's/.*models\/\(.*\)\.tzf\.gz$/\1/p' /index/models | sort | diff /tmp/offered -

FROM ghcr.io/home-assistant/base-debian:bookworm AS homeassistant
COPY --from=build /src/target/release/wyoming-tinyasr /usr/bin/wyoming-tinyasr
COPY --from=build /models/silero_vad.onnx /usr/share/tinyasr/
COPY --from=index /index /usr/share/tinyasr
COPY tinyasr/run.sh /run.sh
ENV MALLOC_ARENA_MAX=2
CMD ["/run.sh"]

# The plain server, for Docker Compose
FROM gcr.io/distroless/cc-debian12:nonroot
COPY --from=build /src/target/release/wyoming-tinyasr /usr/bin/wyoming-tinyasr
COPY --from=build /models /models
# less memory kept after several requests at once
ENV MALLOC_ARENA_MAX=2
EXPOSE 10300
ENTRYPOINT ["/usr/bin/wyoming-tinyasr", "--model", "/models/model.tzf", "--vad", "/models/silero_vad.onnx"]
