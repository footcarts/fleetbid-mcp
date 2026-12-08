# Runs FleetBid's hosted MCP server as a local stdio server, for clients and checkers that start a process.
# mcp-remote relays stdio to the Streamable HTTP endpoint. Nothing else runs in the container.
FROM node:22-slim

ARG MCP_REMOTE_VERSION=latest
RUN npm install --global "mcp-remote@${MCP_REMOTE_VERSION}" && npm cache clean --force

USER node
ENTRYPOINT ["mcp-remote", "https://api.fleetbid.co/mcp"]
