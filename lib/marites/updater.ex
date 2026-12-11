defmodule Marites.Updater do
  @moduledoc """
  Disabled in the Marites backend: it used to poll the GitHub releases of
  `Marites-org/Marites`, a repository that does not exist, and the published
  source at `RaNd250/marites-backend` has no releases. The process still runs so
  callers keep working, but it never contacts GitHub and `get_update/1` always
  returns `nil`.
  """
  use GenServer

  @name __MODULE__

  defmodule State, do: defstruct([:update])

  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: Keyword.get(opts, :name, @name))
  end

  def get_update(name \\ @name) do
    GenServer.call(name, :get_update, 50)
  catch
    :exit, {:timeout, _} -> nil
    :exit, {:noproc, _} -> nil
  end

  @impl GenServer
  def init(_opts) do
    {:ok, %State{}}
  end

  @impl GenServer
  def handle_call(:get_update, _from, state) do
    {:reply, nil, state}
  end
end
