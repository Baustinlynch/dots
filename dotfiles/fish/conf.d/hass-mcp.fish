# Home Assistant long-lived access token for OpenCode's "homeassistant" MCP server.
# The token lives in ~/.config/environment.d/hass-mcp.conf (single source of truth,
# mode 600; also sourced by ~/.profile and read by the systemd user manager at login).
if test -f "$HOME/.config/environment.d/hass-mcp.conf"
    set -l _hass_line (grep '^HASS_TOKEN=' "$HOME/.config/environment.d/hass-mcp.conf" | head -n1)
    if test -n "$_hass_line"
        set -gx HASS_TOKEN (string replace -r '^HASS_TOKEN=' '' -- $_hass_line)
    end
end
