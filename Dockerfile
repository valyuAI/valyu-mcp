# stdio MCP server. Pass the key at run time, never at build time:
#   docker run --rm -i -e VALYU_API_KEY valyu-mcp

# Base image pinned by digest: a re-pushed tag cannot change what is built.
FROM node:26.15.1-slim@sha256:4c639e467eb49f2898bf18c790355d70dbc50d4b179af2370e202e30e57d96bf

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
