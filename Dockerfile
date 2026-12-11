# One environment for everyone: the same Node, the same install, and no root
# user, on every computer and in CI. docker-compose.yml runs two of them:
# `dev` (the Vite dev server) and `preview` (the production build, served
# with vercel.json's security headers).

# Node 24 (the version in .nvmrc), pinned by digest so the image can't change
# under us. Dependabot proposes updates.
FROM node:24.22.3-bookworm-slim@sha256:873f586f3794f52281bd039bf02c048a0be08fde619338f9941bad1eb6b34530 AS base
WORKDIR /app
# The image comes with a non-root user, "node". Everything runs as that user.
RUN chown node:node /app
USER node
# The dependencies first, so editing app code doesn't redo the install.
COPY --chown=node:node package.json package-lock.json ./
RUN npm ci
COPY --chown=node:node . .

# The production build behind vercel.json's headers, like Vercel serves it.
# The QA agent and CI's Docker job test this one.
FROM base AS preview
RUN npm run build
EXPOSE 4174
CMD ["node", "scripts/serve-preview.mjs", "4174"]
