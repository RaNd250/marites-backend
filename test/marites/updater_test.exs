defmodule Marites.UpdaterTest do
  use Marites.DataCase, async: true

  alias Marites.Updater
  import Mock

  test "update check is disabled and never reports an update", %{test: name} do
    with_mocks [
      {Tesla.Adapter.Finch, [], call: fn _, _ -> flunk("updater must not contact GitHub") end}
    ] do
      {:ok, pid} =
        start_supervised({Updater, [name: :"updater_#{name}", version: "1.0.0", check_after: 0]})

      Process.sleep(100)
      assert nil == Updater.get_update(pid)
      assert_not_called(Tesla.Adapter.Finch.call(:_, :_))
    end
  end

  test "returns nil when the updater is not running" do
    assert nil == Updater.get_update(:no_such_updater)
  end
end
