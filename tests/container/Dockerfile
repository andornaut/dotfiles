ARG NODE_IMAGE=node:26.15.1
ARG SHELLCHECK_IMAGE=koalaman/shellcheck:v0.12.0

FROM ${SHELLCHECK_IMAGE} AS shellcheck
FROM ${NODE_IMAGE}

COPY --from=shellcheck /bin/shellcheck /usr/local/bin/shellcheck
