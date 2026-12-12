import Config

config :marites, MaritesWeb.Endpoint,
  cache_static_manifest: "priv/static/cache_manifest.json",
  root: ".",
  server: true,
  version: Application.spec(:marites, :vsn)

# Session cookie: Secure + __Secure- prefix (see MaritesWeb.SessionOptions).
config :marites, :secure_session_cookie, true

config :logger,
  level: :info

config :logger, :console,
  format: "$date $time $metadata[$level] $message\n",
  metadata: [:car_id]
