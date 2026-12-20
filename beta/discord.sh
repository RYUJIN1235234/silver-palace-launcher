#!/bin/bash
# hook the beta server up to a discord bot: /betacode hands a code to members with the beta tester role.
# run once after beta/setup.sh. asks for the ids and keys; the bot token is read without echo and only
# goes to cloudflare (worker secret) and discord (to register the command), never to a file.
source "$(dirname "$0")/common.sh"
url="$(cat "$STATE/url" 2>/dev/null)" || die "run beta/setup.sh first"
ask() { local v; read -r -p "$1: " v; [[ "$v" =~ $2 ]] || die "that doesn't look right"; printf '%s' "$v"; }
echo "developer portal > your app > General Information:"
app="$(ask "  Application ID" '^[0-9]{15,22}$')"
pk="$(ask "  Public Key" '^[0-9a-f]{64}$')"
echo "discord (developer mode on) > right click the server / the role > Copy ID:"
guild="$(ask "  Server ID" '^[0-9]{15,22}$')"
role="$(ask "  Beta tester role ID" '^[0-9]{15,22}$')"
read -r -s -p "developer portal > Bot > Reset Token, paste it (hidden): " tok; echo
[ -n "$tok" ] || die "no token"
sed "s/REPLACE_WITH_KV_ID/$(kv_id)/" "$HERE/wrangler.toml" > "$HERE/wrangler.local.toml"
for kv in "DISCORD_PUBLIC_KEY=$pk" "DISCORD_GUILD_ID=$guild" "DISCORD_ROLE_ID=$role" "DISCORD_TOKEN=$tok"; do
  printf '%s' "${kv#*=}" | wr secret put "${kv%%=*}" -c wrangler.local.toml >/dev/null || die "could not set ${kv%%=*}"
done
echo "$guild $role" > "$STATE/discord"
# deploy again so the hourly role check (cron in wrangler.toml) is on
wr deploy -c wrangler.local.toml >/dev/null || die "deploy failed"
body='{"name":"betacode","name_localizations":{"ko":"베타코드"},"description":"Get your Beta Silver Palace Launcher code","description_localizations":{"ko":"Beta 실버 팰리스 런처 코드 받기"},"contexts":[0]}'
code="$(curl -sS -o /tmp/silver-beta-cmd.$$ -w '%{http_code}' -X POST "https://discord.com/api/v10/applications/$app/guilds/$guild/commands" \
  -H "Authorization: Bot $tok" -H "Content-Type: application/json" --data "$body")"
unset tok
[ "$code" = 200 ] || [ "$code" = 201 ] || { cat /tmp/silver-beta-cmd.$$; rm -f /tmp/silver-beta-cmd.$$; die "discord refused the command ($code)"; }
rm -f /tmp/silver-beta-cmd.$$
echo
echo "last step, in the developer portal > General Information > Interactions Endpoint URL, paste:"
echo "  $url/discord"
echo "and save (discord checks it right away). then /betacode works in the server."
