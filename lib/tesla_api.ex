defmodule TeslaApi do
  use Tesla

  @version Mix.Project.config()[:version]

  adapter Tesla.Adapter.Finch, name: Marites.HTTP, receive_timeout: 35_000

  plug Tesla.Middleware.BaseUrl, "https://owner-api.teslamotors.com"
  plug Tesla.Middleware.Headers, [{"user-agent", "Marites/#{@version}"}]
  plug Tesla.Middleware.JSON
  plug TeslaApi.Middleware.TokenAuth

  plug Tesla.Middleware.Logger,
    log_level: &log_level/1,
    filter_headers: ["authorization"],
    debug: false

  defp log_level(%Tesla.Env{} = env) when env.status >= 500, do: :warning
  defp log_level(%Tesla.Env{} = env) when env.status >= 400, do: :info
  defp log_level(%Tesla.Env{}), do: :debug
end
