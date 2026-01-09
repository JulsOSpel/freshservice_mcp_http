# Freshservice MCP Server

[![smithery badge](https://smithery.ai/badge/@effytech/freshservice_mcp)](https://smithery.ai/server/@effytech/freshservice_mcp)

## Overview

A powerful MCP (Model Context Protocol) server implementation that seamlessly integrates with Freshservice, enabling AI models to interact with Freshservice modules and perform various IT service management operations. This integration bridge empowers your AI assistants to manage and resolve IT service tickets, streamlining your support workflow.

## Key Features

- **Enterprise-Grade Freshservice Integration**: Direct, secure communication with Freshservice API endpoints
- **AI Model Compatibility**: Enables Claude and other AI models to execute service desk operations through Freshservice
- **Automated ITSM Management**: Efficiently handle ticket creation, updates, responses, and asset management
- **Workflow Acceleration**: Reduce manual intervention in routine IT service tasks
- **HTTP Transport Support**: Production-ready HTTP transport with API key authentication for Azure AI Foundry and other cloud services

## Supported Freshservice Modules

**This MCP server currently supports operations across a wide range of Freshservice modules**:

-  Tickets
-  Changes
-  Conversations
-  Products
-  Requesters
-  Agents
-  Agent Groups
-  Requester Groups
-  Canned Responses
-  Canned Response Folders
-  Workspaces
-  Solution Categories
-  Solution Folders
-  Solution Articles

## Components & Tools

The server provides a comprehensive toolkit for Freshservice operations:

### Ticket Management

| Tool | Description | Key Parameters |
|------|-------------|----------------|
| `create_ticket` | Create new service tickets | `subject`, `description`, `source`, `priority`, `status`, `email` |
| `update_ticket` | Update existing tickets | `ticket_id`, `updates` |
| `delete_ticket` | Remove tickets | `ticket_id` |
| `filter_tickets` | Find tickets matching criteria | `query` |
| `get_ticket_fields` | Retrieve ticket field definitions | None |
| `get_tickets` | List all tickets with pagination | `page`, `per_page` |
| `get_ticket_by_id` | Retrieve single ticket details | `ticket_id` |

### Change Management

| Tool | Description | Key Parameters |
|------|-------------|----------------|
| `get_changes` | List all changes with pagination | `page`, `per_page`, `query` |
| `filter_changes` | Filter changes with advanced queries | `query`, `page`, `per_page` |
| `get_change_by_id` | Retrieve single change details | `change_id` |
| `create_change` | Create new change request | `requester_id`, `subject`, `description`, `priority`, `impact`, `status`, `risk`, `change_type` |
| `update_change` | Update existing change | `change_id`, `change_fields` |
| `close_change` | Close change with result explanation | `change_id`, `change_result_explanation` |
| `delete_change` | Remove change | `change_id` |
| `get_change_tasks` | Get tasks for a change | `change_id` |
| `create_change_note` | Add note to change | `change_id`, `body` |

#### Important: Query Syntax for Filtering

When using `get_changes` or `filter_changes` with the `query` parameter, **the query string must be wrapped in double quotes** for the Freshservice API to work correctly:

**CORRECT**: `"status:3"`, `"approval_status:1 AND status:<6"`
**WRONG**: `status:3` (will cause 500 Internal Server Error)

**Common Query Examples:**
- `"status:3"` - Changes awaiting approval
- `"approval_status:1"` - Approved changes
- `"approval_status:1 AND status:<6"` - Approved changes that are not closed
- `"planned_start_date:>'2025-07-14'"` - Changes starting after specific date
- `"status:3 AND priority:1"` - High priority changes awaiting approval

## Transport Modes

The server supports three transport modes to accommodate different deployment scenarios:

| Transport | Use Case | Authentication | Protocol |
|-----------|----------|----------------|----------|
| `stdio` | Local development, Claude Desktop, CLI tools | None (local only) | Standard I/O |
| `http` | Production, Azure AI Foundry, cloud services | API key required | Streamable HTTP |
| `sse` | Legacy clients, real-time streaming | API key required | Server-Sent Events |

## Getting Started

### Installing via Smithery

To install freshservice_mcp automatically via Smithery:

```bash
npx -y @smithery/cli install @effytech/freshservice_mcp --client claude
```

### Prerequisites

- A Freshservice account (sign up at [freshservice.com](https://www.freshservice.com))
- Freshservice API key
- Python 3.13+ or `uvx` installed (`pip install uv` or `brew install uv`)
- For HTTP/SSE transport: A secure API key for MCP authentication

### Freshservice API Key Setup

1. Generate your Freshservice API key from the admin panel:
   - Navigate to Profile Settings → API Settings
   - Copy your API key for configuration

2. Set up your domain and authentication details as shown in the transport sections below

## Environment Variables

All transport modes use these common environment variables:

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `FRESHSERVICE_DOMAIN` | Yes | - | Your Freshservice domain (e.g., `company.freshservice.com`) |
| `FRESHSERVICE_APIKEY` | Yes | - | Your Freshservice API key |
| `MCP_TRANSPORT` | No | `http` | Transport type: `stdio`, `http`, or `sse` |

Additional variables for HTTP/SSE transports:

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `MCP_API_KEY` | Yes* | - | API key for authenticating MCP HTTP requests |
| `MCP_HOST` | No | `0.0.0.0` | Host to bind the HTTP server to |
| `MCP_PORT` | No | `8000` | Port for the HTTP server |
| `MCP_CORS_ORIGINS` | No | `*` | Allowed CORS origins (use specific domains in production) |

*Required for production security. The server will warn if not set.

---

## STDIO Transport (Local Development)

The stdio transport uses standard input/output for communication. This is ideal for local development and integration with desktop applications like Claude Desktop.

### When to Use STDIO

- Local development and testing
- Claude Desktop integration
- CLI-based MCP clients
- Single-user scenarios where network access isn't needed

### Claude Desktop Configuration

1. Install Claude Desktop from the [official website](https://claude.ai/desktop)
2. Locate your configuration file:
   - **macOS**: `~/Library/Application Support/Claude/claude_desktop_config.json`
   - **Windows**: `%APPDATA%\Claude\claude_desktop_config.json`
   - **Linux**: `~/.config/Claude/claude_desktop_config.json`

3. Add the following configuration:

```json
{
  "mcpServers": {
    "freshservice-mcp": {
      "command": "uvx",
      "args": ["freshservice-mcp"],
      "env": {
        "FRESHSERVICE_APIKEY": "<YOUR_FRESHSERVICE_APIKEY>",
        "FRESHSERVICE_DOMAIN": "<YOUR_FRESHSERVICE_DOMAIN>",
        "MCP_TRANSPORT": "stdio"
      }
    }
  }
}
```

### Running STDIO Manually

**Using uvx:**
```bash
export FRESHSERVICE_DOMAIN="yourcompany.freshservice.com"
export FRESHSERVICE_APIKEY="your-freshservice-api-key"
export MCP_TRANSPORT="stdio"

uvx freshservice-mcp
```

**Using Python directly:**
```bash
export FRESHSERVICE_DOMAIN="yourcompany.freshservice.com"
export FRESHSERVICE_APIKEY="your-freshservice-api-key"
export MCP_TRANSPORT="stdio"

python -m freshservice_mcp.server
```

### Testing STDIO with MCP Inspector

```bash
# Install and run the MCP Inspector
npx -y @modelcontextprotocol/inspector

# In another terminal, the inspector will connect to your stdio server
```

---

## HTTP Transport (Production Deployment)

The HTTP transport uses the Streamable HTTP protocol, which is the recommended transport for production deployments. It provides a stateless, scalable architecture suitable for cloud services.

### When to Use HTTP

- Production deployments
- Azure AI Foundry integration
- Cloud-hosted MCP services
- Multi-user or multi-tenant scenarios
- Kubernetes/container orchestration
- Load-balanced deployments

### Running HTTP Transport

**Using Python directly:**
```bash
export FRESHSERVICE_DOMAIN="yourcompany.freshservice.com"
export FRESHSERVICE_APIKEY="your-freshservice-api-key"
export MCP_API_KEY="your-secure-mcp-api-key"
export MCP_TRANSPORT="http"
export MCP_HOST="0.0.0.0"
export MCP_PORT="8000"

python -m freshservice_mcp.server
```

**Using uvx:**
```bash
FRESHSERVICE_DOMAIN="yourcompany.freshservice.com" \
FRESHSERVICE_APIKEY="your-api-key" \
MCP_TRANSPORT=http \
MCP_API_KEY="your-secure-key" \
uvx freshservice-mcp
```

### Docker Deployment

Build and run the Docker container:

```bash
# Build the image
docker build -t freshservice-mcp .

# Run with HTTP transport
docker run -d \
  --name freshservice-mcp \
  -p 8000:8000 \
  -e FRESHSERVICE_DOMAIN="yourcompany.freshservice.com" \
  -e FRESHSERVICE_APIKEY="your-freshservice-api-key" \
  -e MCP_API_KEY="your-secure-mcp-api-key" \
  -e MCP_TRANSPORT="http" \
  freshservice-mcp
```

### Docker Compose

Create a `docker-compose.yml` file:

```yaml
version: '3.8'
services:
  freshservice-mcp:
    build: .
    ports:
      - "8000:8000"
    environment:
      - FRESHSERVICE_DOMAIN=yourcompany.freshservice.com
      - FRESHSERVICE_APIKEY=${FRESHSERVICE_APIKEY}
      - MCP_API_KEY=${MCP_API_KEY}
      - MCP_TRANSPORT=http
      - MCP_HOST=0.0.0.0
      - MCP_PORT=8000
      - MCP_CORS_ORIGINS=${MCP_CORS_ORIGINS:-*}
    healthcheck:
      test: ["CMD", "python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')"]
      interval: 30s
      timeout: 10s
      retries: 3
    restart: unless-stopped
```

Create a `.env` file for secrets:

```bash
FRESHSERVICE_APIKEY=your-freshservice-api-key
MCP_API_KEY=your-secure-mcp-api-key
MCP_CORS_ORIGINS=https://your-allowed-domain.com
```

Run with:
```bash
docker-compose up -d
```

### HTTP Endpoints

| Endpoint | Auth Required | Description |
|----------|---------------|-------------|
| `/mcp` | Yes | Main MCP protocol endpoint |
| `/sse` | Yes | SSE endpoint (when using SSE transport) |
| `/health` | No | Health check - returns `{"status": "healthy"}` |
| `/ready` | No | Readiness check - validates Freshservice credentials |
| `/` | No | Root endpoint |

### HTTP Authentication

All requests to protected endpoints must include authentication:

**Bearer Token (Recommended):**
```bash
curl -H "Authorization: Bearer your-mcp-api-key" http://localhost:8000/mcp
```

**X-API-Key Header:**
```bash
curl -H "X-API-Key: your-mcp-api-key" http://localhost:8000/mcp
```

### Connecting HTTP Clients

**Python Client Example:**
```python
from mcp import Client
from mcp.client.streamable_http import StreamableHttpTransport

transport = StreamableHttpTransport(
    url="http://localhost:8000/mcp",
    headers={"Authorization": "Bearer your-mcp-api-key"}
)

async with Client(transport) as client:
    # Use the client
    tools = await client.list_tools()
```

### Azure AI Foundry Integration

1. Deploy the MCP server with HTTP transport (see Docker deployment above)
2. Ensure the server is accessible from Azure (use a public endpoint or Azure Private Link)
3. Configure Azure AI Foundry with:
   - **MCP Endpoint**: `https://your-server-address:8000/mcp`
   - **Authentication**: Bearer token with your `MCP_API_KEY`

**Security Recommendations for Azure:**
- Use HTTPS via a reverse proxy (nginx, Azure Application Gateway) or Azure Front Door
- Restrict `MCP_CORS_ORIGINS` to your Azure AI Foundry domain
- Use Azure Key Vault for storing API keys
- Consider Azure Private Endpoints for internal access

---

## SSE Transport (Server-Sent Events)

The SSE transport uses Server-Sent Events over HTTP, providing real-time streaming capabilities. This is useful for clients that prefer or require the SSE protocol.

### When to Use SSE

- Legacy MCP clients that only support SSE
- Applications requiring server-push capabilities
- Browser-based clients using EventSource API
- Real-time streaming scenarios

### Running SSE Transport

**Using Python directly:**
```bash
export FRESHSERVICE_DOMAIN="yourcompany.freshservice.com"
export FRESHSERVICE_APIKEY="your-freshservice-api-key"
export MCP_API_KEY="your-secure-mcp-api-key"
export MCP_TRANSPORT="sse"
export MCP_HOST="0.0.0.0"
export MCP_PORT="8000"

python -m freshservice_mcp.server
```

**Using uvx:**
```bash
FRESHSERVICE_DOMAIN="yourcompany.freshservice.com" \
FRESHSERVICE_APIKEY="your-api-key" \
MCP_TRANSPORT=sse \
MCP_API_KEY="your-secure-key" \
uvx freshservice-mcp
```

### Docker with SSE

```bash
docker run -d \
  --name freshservice-mcp-sse \
  -p 8000:8000 \
  -e FRESHSERVICE_DOMAIN="yourcompany.freshservice.com" \
  -e FRESHSERVICE_APIKEY="your-freshservice-api-key" \
  -e MCP_API_KEY="your-secure-mcp-api-key" \
  -e MCP_TRANSPORT="sse" \
  freshservice-mcp
```

### SSE Endpoints

| Endpoint | Auth Required | Description |
|----------|---------------|-------------|
| `/sse` | Yes | SSE streaming endpoint |
| `/health` | No | Health check |
| `/ready` | No | Readiness check |

### Connecting SSE Clients

**Python Client Example:**
```python
from mcp import Client
from mcp.client.sse import SSETransport

transport = SSETransport(
    url="http://localhost:8000/sse",
    headers={"Authorization": "Bearer your-mcp-api-key"}
)

async with Client(transport) as client:
    tools = await client.list_tools()
```

**JavaScript/Browser Example:**
```javascript
const eventSource = new EventSource(
  'http://localhost:8000/sse',
  {
    headers: {
      'Authorization': 'Bearer your-mcp-api-key'
    }
  }
);

eventSource.onmessage = (event) => {
  console.log('Received:', JSON.parse(event.data));
};
```

---

## Transport Comparison

| Feature | STDIO | HTTP | SSE |
|---------|-------|------|-----|
| Network Access | No | Yes | Yes |
| Authentication | N/A | API Key | API Key |
| Scalability | Single process | Horizontal | Horizontal |
| Load Balancing | N/A | Yes | Yes (sticky sessions) |
| Container Ready | Limited | Yes | Yes |
| Real-time Streaming | Yes | Request/Response | Yes |
| Browser Support | No | Yes | Yes |
| Firewall Friendly | N/A | Yes | Yes |
| Best For | Local dev | Production | Streaming clients |

---

## Production Security Checklist

- [ ] Set a strong, unique `MCP_API_KEY` (minimum 32 characters recommended)
- [ ] Use HTTPS in production (via reverse proxy or load balancer)
- [ ] Restrict `MCP_CORS_ORIGINS` to trusted domains only
- [ ] Run container as non-root user (default in provided Dockerfile)
- [ ] Store secrets in a secrets manager (Azure Key Vault, AWS Secrets Manager, etc.)
- [ ] Monitor `/health` and `/ready` endpoints for availability
- [ ] Set up log aggregation for audit trails
- [ ] Configure network policies to restrict access
- [ ] Enable rate limiting at the load balancer level
- [ ] Regularly rotate API keys

## Example Operations

Once configured, you can ask Claude to perform operations like:

**Tickets:**
- "Create a new incident ticket with subject 'Network connectivity issue in Marketing department' and description 'Users unable to connect to Wi-Fi in Marketing area', set priority to high"
- "List all critical incidents reported in the last 24 hours"
- "Update ticket #12345 status to resolved"

**Changes:**
- "Create a change request for scheduled server maintenance next Tuesday at 2 AM"
- "Update the status of change request #45678 to 'Approved'"
- "Close change #5092 with result explanation 'Successfully deployed to production. All tests passed.'"
- "List all pending changes"

**Other Operations:**
- "Show asset details for laptop with asset tag 'LT-2023-087'"
- "Create a solution article about password reset procedures"

## Testing

For testing purposes, you can start the server manually:

**stdio mode (local testing):**
```bash
MCP_TRANSPORT=stdio uvx freshservice-mcp --env FRESHSERVICE_APIKEY=<your_api_key> --env FRESHSERVICE_DOMAIN=<your_domain>
```

**HTTP mode (API testing):**
```bash
# Start server
MCP_TRANSPORT=http MCP_API_KEY=test-key python -m freshservice_mcp.server

# Test health endpoint
curl http://localhost:8000/health

# Test MCP endpoint (requires auth)
curl -H "Authorization: Bearer test-key" http://localhost:8000/mcp
```

## Troubleshooting

- Verify your Freshservice API key and domain are correct
- Ensure proper network connectivity to Freshservice servers
- Check API rate limits and quotas
- Verify the `uvx` command is available in your PATH
- For HTTP transport issues:
  - Check `MCP_API_KEY` is set correctly
  - Verify firewall rules allow traffic on the configured port
  - Check container logs: `docker logs freshservice-mcp`
  - Test health endpoint: `curl http://localhost:8000/health`


## License

This MCP server is licensed under the MIT License. See the LICENSE file in the project repository for full details.

## Additional Resources

- [Freshservice API Documentation](https://api.freshservice.com/)
- [Claude Desktop Integration Guide](https://docs.anthropic.com/claude/docs/claude-desktop)
- [MCP Protocol Specification](https://modelcontextprotocol.io/)
- [Azure AI Foundry Documentation](https://learn.microsoft.com/en-us/azure/ai-studio/)

---

<p align="center">Built with love by effy</p>
