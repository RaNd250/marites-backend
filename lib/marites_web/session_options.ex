defmodule MaritesWeb.SessionOptions do
  @moduledoc """
  Plug.Session options for the endpoint.

  In production (`secure?` true, from `config :marites, :secure_session_cookie`) the
  cookie is `Secure` (never sent over plain HTTP) and carries the `__Secure-` name
  prefix, which makes browsers refuse to accept it unless it is set with `Secure`
  over HTTPS, so a plain-HTTP or sibling-subdomain response can no longer plant or
  overwrite it. Dev/test stay on the unprefixed, non-Secure cookie: plain-HTTP
  localhost (Safari does not treat it as a secure context) must keep working.
  """

  @spec build(boolean(), String.t()) :: keyword()
  def build(secure?, signing_salt) do
    [
      store: :cookie,
      key: if(secure?, do: "__Secure-_Marites_key", else: "_Marites_key"),
      signing_salt: signing_salt,
      same_site: "Strict",
      secure: secure?
    ]
  end
end
