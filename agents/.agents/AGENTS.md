# Working preferences

- **Autonomy is opt-in.** By default, check with me before making open decisions or going too far (crossing a phase boundary, choosing a dependency, changing a plan's decisions). Make open calls yourself only when I explicitly ask for more autonomy, and only for that request; a grant never carries over to another session or project.

# Cloudflare accounts

- Use the `cf` CLI (not an MCP server) for Cloudflare. The account comes from a `cf auth` profile bound to the directory (`cf auth activate`): `riverschurch` under `~/dev/riverschurch`, `17xande` (personal) everywhere else under `~/dev`. Never set `CLOUDFLARE_API_TOKEN` globally: it overrides every profile. Check `cf auth whoami` before any change, and ask if the account is unclear.
