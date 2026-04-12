# BaklaVue docs (VitePress) for Coolify / Docker.
#
# Build args (set in Coolify → Build → Docker Build Arguments):
#   DOCS_BASE  — VitePress base path, e.g. / for root domain or /baklavue/ for a subpath
#   DOCS_HOST  — Canonical site URL with no trailing slash (must match how the site is served),
#                e.g. https://baklavue.erbilnas.com
#
# Defaults match production (Coolify root deploy):
#   DOCS_BASE=/
#   DOCS_HOST=https://baklavue.erbilnas.com

FROM oven/bun:1 AS builder
WORKDIR /app

ARG DOCS_BASE=/
ARG DOCS_HOST=https://baklavue.erbilnas.com
ENV DOCS_BASE=${DOCS_BASE}
ENV DOCS_HOST=${DOCS_HOST}
ENV HUSKY=0

COPY package.json bun.lock bunfig.toml ./
COPY packages ./packages
COPY docs ./docs

RUN bun install --frozen-lockfile
RUN bun run docs:build

RUN H="$(printf '%s' "$DOCS_HOST" | sed 's/\/*$//')" && \
    printf '%s\n' 'User-agent: *' 'Allow: /' '' "Sitemap: ${H}/sitemap.xml" > docs/.vitepress/dist/robots.txt

FROM nginx:alpine
COPY docker/nginx-docs.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/docs/.vitepress/dist /usr/share/nginx/html
EXPOSE 80
