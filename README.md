# FleetBid MCP server

[![mcptry](https://mcptry.com/badge/co.fleetbid/fleetbid)](https://mcptry.com/servers/co.fleetbid/fleetbid)

[FleetBid](https://fleetbid.co) is a search for government and fleet vehicle auctions. It reads open lots from public auction sites such as GovDeals, GSA Auctions, Municibid, Public Surplus, Purple Wave and J.J. Kane into one catalog, and keeps the winning bids of lots that sold. Each lot links to the auction site that runs the sale. FleetBid does not run auctions or take bids.

[![Indexed on TensorBlock MCP Index](https://mcp-index.tensorblock.co/v1/servers/github-footcarts-fleetbid-mcp-5ab2a2b8/badge.svg)](https://www.tensorblock.co/mcp/servers/github-footcarts-fleetbid-mcp-5ab2a2b8)

This repository describes FleetBid's MCP server. The server is hosted by FleetBid. There is nothing to install and no key to get.

- Endpoint: `https://api.fleetbid.co/mcp`
- Transport: Streamable HTTP, stateless
- Authentication: none
- Access: read-only
- Developer page: https://fleetbid.co/developers

## Connect

Claude Code:

```sh
claude mcp add --transport http fleetbid https://api.fleetbid.co/mcp
```

Cursor (`~/.cursor/mcp.json`) and Claude Desktop (Settings, Developer, Edit Config) take the same block in current versions:

```json
{
  "mcpServers": {
    "fleetbid": { "url": "https://api.fleetbid.co/mcp" }
  }
}
```

VS Code (`.vscode/mcp.json`):

```json
{
  "servers": {
    "fleetbid": { "type": "http", "url": "https://api.fleetbid.co/mcp" }
  }
}
```

A client that only speaks stdio can reach the same server through `mcp-remote`:

```json
{
  "mcpServers": {
    "fleetbid": {
      "command": "npx",
      "args": ["-y", "mcp-remote", "https://api.fleetbid.co/mcp"]
    }
  }
}
```

The `Dockerfile` in this repository wraps the same relay for tools that start a container:

```sh
docker build -t fleetbid-mcp .
docker run -i --rm fleetbid-mcp
```

You can also call it with plain HTTP:

```sh
curl -sS https://api.fleetbid.co/mcp \
  -H 'content-type: application/json' \
  -H 'accept: application/json, text/event-stream' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"sold_prices","arguments":{"category":"fire-trucks","state":"TX"}}}'
```

## Tools

Five tools, all read-only.

### `search_lots`

Search the open lots. Returns at most 25 lots with price, close time, location and links to the auction site and to the FleetBid page. With no `query`, the lots closing soonest come first.

| Input | Type | Notes |
| --- | --- | --- |
| `query` | string, optional | Words to match, such as `ford f-550 bucket truck`. Up to 200 characters. |
| `category` | string, optional | A category slug, such as `fire-trucks` or `pickups`, or a group slug, such as `trucks-commercial`. |
| `state` | string, optional | Two-letter US state code, such as `TX`. |
| `max_results` | integer, optional | 1 to 25. Default 10. |

### `get_lot`

One lot by its FleetBid id (the `id` in `search_lots` results): specs, bids, close time, description, the seller's name, the sold prices of comparable lots and earlier auction rounds. Seller contact details are not included.

| Input | Type | Notes |
| --- | --- | --- |
| `id` | string | The lot id, a UUID. |

### `sold_prices`

Sold lots that match the filters: how many sold, the median winning bid and the 10 most recent sales. A median from fewer than 5 sales comes with a warning.

| Input | Type | Notes |
| --- | --- | --- |
| `category` | string, optional | A category slug or a group slug, as in `search_lots`. |
| `state` | string, optional | Two-letter US state code. |
| `make` | string, optional | Make, such as `Ford`. |
| `model` | string, optional | Model, such as `F-550`. |

### `vin_report`

What FleetBid knows about one VIN: the specs decoded by NHTSA, every auction lot that carries it, and the number of FMCSA crash and inspection records that name it. A VIN with a wrong check digit is refused.

| Input | Type | Notes |
| --- | --- | --- |
| `vin` | string | A 17-character VIN. |

### `list_sources`

The auction sites FleetBid reads, with the number of open lots each has now. Takes no input.

## Prices

Sold prices are the winning bid the auction site reported. They do not include the buyer's premium, taxes or fees. A median is a guide, not an appraisal.

## Rate limit

60 requests a minute for each IP address. Over the limit, the server answers HTTP 429 with a `Retry-After` header.

## Privacy

- No sign-in, no API key, no cookies. The server ignores cookies.
- Lot replies leave out the seller's contact name, phone and email, the pickup address, the coordinates and the photos. An email address or phone number written in the lot text is replaced with `[removed]`.
- `vin_report` returns FMCSA counts only. The crash and inspection records stay on the VIN page.
- FleetBid logs the tool name, the tool input and the IP address of each request, as it does for its website. See https://fleetbid.co/privacy.

## Files in this repository

- `server.json`: the entry for the official MCP Registry (`co.fleetbid/fleetbid`).
- `Dockerfile`: runs `mcp-remote` against the hosted endpoint, for stdio-only tools.
- `glama.json`: claims the Glama listing for the maintainers.

## Contact

support@fleetbid.co

## License

MIT, see [LICENSE](./LICENSE). The license covers the files in this repository. FleetBid's data is not covered by it.
