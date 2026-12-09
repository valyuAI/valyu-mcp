# stdio MCP server. Pass the key at run time, never at build time:
#   docker run --rm -i -e VALYU_API_KEY valyu-mcp

# Base image pinned by digest: a re-pushed tag cannot change what is built.
FROM node:26.15.0-slim@sha256:d1bc497dd8ceb2b022365a924f667bca16d1cfe64079911ede70f426a8346818

ENV NODE_ENV=production
WORKDIR /app

# The pnpm pinned in package.json, installed only if its tarball matches the
# integrity hash in pnpm-lock.yaml. Install scripts never run.
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY scripts/install-pnpm.mjs ./scripts/
RUN node scripts/install-pnpm.mjs && pnpm install --frozen-lockfile --prod

COPY tsconfig.json stdio.ts ./
COPY lib ./lib

USER node
CMD ["node", "node_modules/tsx/dist/cli.mjs", "stdio.ts"]
