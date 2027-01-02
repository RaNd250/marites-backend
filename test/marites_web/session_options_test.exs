defmodule MaritesWeb.SessionOptionsTest do
  use ExUnit.Case, async: true

  alias MaritesWeb.SessionOptions

  test "secure: Secure flag, __Secure- prefix, SameSite=Strict" do
    opts = SessionOptions.build(true, "salt")
    assert opts[:secure] == true
    assert opts[:key] == "__Secure-_Marites_key"
    assert opts[:same_site] == "Strict"
    assert opts[:store] == :cookie
    assert opts[:signing_salt] == "salt"
  end

  test "non-secure (dev/test): plain key, no Secure flag" do
    opts = SessionOptions.build(false, "salt")
    assert opts[:secure] == false
    assert opts[:key] == "_Marites_key"
  end

  test "a Secure cookie is emitted with Secure, HttpOnly and SameSite=Strict" do
    opts = SessionOptions.build(true, "salt")

    conn =
      Plug.Test.conn(:get, "/")
      |> Map.put(:secret_key_base, String.duplicate("a", 64))
      |> Plug.Session.call(Plug.Session.init(opts))
      |> Plug.Conn.fetch_session()
      |> Plug.Conn.put_session(:x, 1)
      |> Plug.Conn.send_resp(200, "")

    [cookie] = Plug.Conn.get_resp_header(conn, "set-cookie")
    assert cookie =~ "__Secure-_Marites_key="
    assert cookie =~ "secure"
    assert cookie =~ "HttpOnly"
    assert cookie =~ "SameSite=Strict"
  end
end
