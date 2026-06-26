# Copyright 2021 The terraform-docs Authors.
#
# Licensed under the MIT license (the "License"); you may not
# use this file except in compliance with the License.
#
# You may obtain a copy of the License at the LICENSE file in
# the root directory of this source tree.

FROM --platform=$BUILDPLATFORM cgr.dev/chainguard/go:latest-dev AS builder
RUN apk update && apk add --no-cache make
WORKDIR /go/src/terraform-docs

# Target architecture/OS arguments automatically populated by Docker Buildx
ARG TARGETOS
ARG TARGETARCH

# Copy dependency manifests first to leverage Docker layer caching
COPY go.mod go.sum ./
RUN go mod download
COPY . .

# Cross-compile the statically-linked binary for the target architecture
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} make build

# Use Chainguard's minimal, distroless-like static runtime image
FROM cgr.dev/chainguard/static:latest

ARG TARGETOS
ARG TARGETARCH

# Copy the statically linked binary to /usr/local/bin (which is in the default PATH)
COPY --from=builder /go/src/terraform-docs/bin/${TARGETOS}-${TARGETARCH}/terraform-docs /usr/local/bin/terraform-docs

ENTRYPOINT ["terraform-docs"]
