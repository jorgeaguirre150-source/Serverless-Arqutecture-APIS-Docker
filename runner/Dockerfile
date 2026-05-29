# Mercedes Serverless Runner — Fase 1
# Run-to-completion container that executes Terraform against LocalStack.
# Pattern: same shape as Fargate/Container Apps Jobs in later phases.

FROM hashicorp/terraform:1.9.5

# Runtime tooling kept slim. azure-cli arrives in Fase 4.
RUN apk add --no-cache \
        bash \
        curl \
        jq \
        git \
        aws-cli \
    && rm -rf /var/cache/apk/*

# Non-root user — matches the "least privilege" pattern of real serverless tasks.
RUN addgroup -S runner && adduser -S runner -G runner -h /home/runner

WORKDIR /workspace

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh \
 && chown -R runner:runner /workspace /home/runner

USER runner

# Default env can be overridden by docker-compose / `docker run -e`.
ENV TF_IN_AUTOMATION=1 \
    TF_INPUT=0 \
    TF_CLI_ARGS_init="-no-color" \
    TF_CLI_ARGS_plan="-no-color" \
    TF_CLI_ARGS_apply="-no-color -auto-approve" \
    TF_CLI_ARGS_destroy="-no-color -auto-approve"

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["help"]
