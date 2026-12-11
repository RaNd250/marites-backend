defmodule Marites.Mqtt.PubSub.VehicleSubscriberTest do
  use Marites.DataCase, async: true

  alias Marites.Mqtt.PubSub.VehicleSubscriber
  alias Marites.Vehicles.Vehicle.Summary
  alias Marites.Log.Car
  alias Marites.Locations.GeoFence

  defp start_subscriber(name, car_id, namespace \\ nil) do
    publisher_name = :"mqtt_publisher_#{name}"
    vehicles_name = :"vehicles_#{name}"

    {:ok, _pid} = start_supervised({MqttPublisherMock, name: publisher_name, pid: self()})
    {:ok, _pid} = start_supervised({VehiclesMock, name: vehicles_name, pid: self()})

    start_supervised(
      {VehicleSubscriber,
       [
         name: name,
         car_id: car_id,
         namespace: namespace,
         deps_publisher: {MqttPublisherMock, publisher_name},
         deps_vehicles: {VehiclesMock, vehicles_name}
       ]}
    )
  end

  test "publishes vehicle data", %{test: name} do
    {:ok, pid} = start_subscriber(name, 0)

    assert_receive {VehiclesMock, {:subscribe_to_summary, 0}}

    summary = %Summary{
      healthy: true,
      display_name: "Foo",
      odometer: 42_000,
      windows_open: true,
      doors_open: true,
      shift_state: "D",
      state: :online,
      since: DateTime.utc_now(),
      latitude: 37.889602,
      longitude: 41.129182,
      power: -9,
      speed: 40,
      heading: 340,
      outside_temp: 15,
      inside_temp: 20.0,
      locked: true,
      sentry_mode: false,
      plugged_in: false,
      version: "2019.42",
      update_available: false,
      update_version: "2019.43",
      is_preconditioning: true,
      is_user_present: false,
      is_climate_on: true,
      geofence: %GeoFence{id: 0, name: "Home", latitude: 0.0, longitude: 0.0, radius: 20},
      model: "S",
      trim_badging: "P100D",
      frunk_open: true,
      trunk_open: false,
      elevation: 100
    }

    send(pid, summary)

    for {key, val} <- Map.from_struct(summary),
        not is_nil(val) and key not in [:since, :geofence] do
      topic = "Marites/cars/0/#{key}"
      data = to_string(val)
      retain = key not in [:healthy]
      assert_receive {MqttPublisherMock, {:publish, ^topic, ^data, [retain: ^retain, qos: 1]}}
    end

    iso_time = DateTime.to_iso8601(summary.since)

    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/since", ^iso_time, [retain: true, qos: 1]}}

    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/geofence", "Home", [retain: true, qos: 1]}}

    for key <- [
          :charge_energy_added,
          :charger_actual_current,
          :charger_phases,
          :charger_power,
          :charger_voltage,
          :scheduled_charging_start_time,
          :time_to_full_charge
        ] do
      topic = "Marites/cars/0/#{key}"
      assert_receive {MqttPublisherMock, {:publish, ^topic, "", [retain: true, qos: 1]}}
    end

    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/location", data, [retain: true, qos: 1]}}

    assert Jason.decode!(data) == %{
             "latitude" => 37.889602,
             "longitude" => 41.129182
           }

    # Published as nil
    for key <- [
          :active_route_destination,
          :active_route_longitude,
          :active_route_latitude
        ] do
      topic = "Marites/cars/0/#{key}"
      assert_receive {MqttPublisherMock, {:publish, ^topic, "nil", [retain: true, qos: 1]}}
    end

    # Published as nil
    for key <- [
          :active_route
        ] do
      topic = "Marites/cars/0/#{key}"
      assert_receive {MqttPublisherMock, {:publish, ^topic, data, [retain: true, qos: 1]}}
      assert Jason.decode!(data) == %{"error" => "No active route available"}
    end

    # The healthy topic is published with retain: true to clean up previously retained messages
    # See: https://github.com/Marites-org/Marites/pull/4817
    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/healthy", "", [retain: true, qos: 1]}}

    refute_receive _
  end

  test "publishes charging data", %{test: name} do
    {:ok, pid} = start_subscriber(name, 0)

    assert_receive {VehiclesMock, {:subscribe_to_summary, 0}}

    summary = %Summary{
      plugged_in: false,
      battery_level: 60.0,
      usable_battery_level: 59,
      charge_energy_added: 25,
      charge_limit_soc: 90,
      charge_port_door_open: false,
      charger_actual_current: 42,
      charger_phases: 3,
      charger_power: 50,
      charger_voltage: 16,
      est_battery_range_km: 220.05,
      ideal_battery_range_km: 230.52,
      rated_battery_range_km: 230.52,
      scheduled_charging_start_time: DateTime.utc_now() |> DateTime.add(60 * 60 * 10, :second),
      time_to_full_charge: 2.5
    }

    send(pid, summary)

    # The healthy topic is published with retain: true to clean up previously retained messages
    # See: https://github.com/Marites-org/Marites/pull/4817
    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/healthy", "", [retain: true, qos: 1]}}

    for {key, val} <- Map.from_struct(summary),
        not is_nil(val) and key != :scheduled_charging_start_time do
      topic = "Marites/cars/0/#{key}"
      data = to_string(val)
      retain = key not in [:healthy]
      assert_receive {MqttPublisherMock, {:publish, ^topic, ^data, [retain: ^retain, qos: 1]}}
    end

    # Formatted dates
    iso_time = DateTime.to_iso8601(summary.scheduled_charging_start_time)

    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/scheduled_charging_start_time", ^iso_time,
                     [retain: true, qos: 1]}}

    # Always published
    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/shift_state", "", [retain: true, qos: 1]}}

    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/geofence", "", [retain: true, qos: 1]}}

    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/trim_badging", "", [retain: true, qos: 1]}}

    # Published as nil
    for key <- [
          :active_route_destination,
          :active_route_longitude,
          :active_route_latitude
        ] do
      topic = "Marites/cars/0/#{key}"
      assert_receive {MqttPublisherMock, {:publish, ^topic, "nil", [retain: true, qos: 1]}}
    end

    # Published as nil
    for key <- [
          :active_route
        ] do
      topic = "Marites/cars/0/#{key}"
      assert_receive {MqttPublisherMock, {:publish, ^topic, data, [retain: true, qos: 1]}}
      assert Jason.decode!(data) == %{"error" => "No active route available"}
    end

    # The healthy topic is always published without retain to prevent stale status
    # See: https://github.com/Marites-org/Marites/pull/4817
    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/healthy", "", [retain: false, qos: 1]}}

    refute_receive _
  end

  test "publishes geofence only if it has changed", %{test: name} do
    {:ok, pid} = start_subscriber(name, 0)

    assert_receive {VehiclesMock, {:subscribe_to_summary, 0}}

    geofence = %GeoFence{id: 0, name: "Home", latitude: 0.0, longitude: 0.0, radius: 20}
    other_geofence = %GeoFence{id: 0, name: "Work", latitude: 0.0, longitude: 0.0, radius: 20}

    # Send geofence
    send(pid, %Summary{geofence: geofence, version: "1"})
    assert_receive {MqttPublisherMock, {:publish, "Marites/cars/0/geofence", "Home", _}}
    assert_receive {MqttPublisherMock, {:publish, "Marites/cars/0/version", "1", _}}

    # Send geofence again and expect no message
    send(pid, %Summary{geofence: geofence, version: "2"})
    refute_receive {MqttPublisherMock, {:publish, "Marites/cars/0/geofence", _, _}}
    assert_receive {MqttPublisherMock, {:publish, "Marites/cars/0/version", "2", _}}

    # Send another geofence
    send(pid, %Summary{geofence: other_geofence, version: "3"})
    assert_receive {MqttPublisherMock, {:publish, "Marites/cars/0/geofence", "Work", _}}
    assert_receive {MqttPublisherMock, {:publish, "Marites/cars/0/version", "3", _}}
  end

  test "allows namespaces", %{test: name} do
    {:ok, pid} = start_subscriber(name, 0, "account_0")

    assert_receive {VehiclesMock, {:subscribe_to_summary, 0}}

    summary = %Summary{
      display_name: "Foo",
      state: :online
    }

    send(pid, summary)

    # The healthy topic is published with retain: true to clean up previously retained messages
    # See: https://github.com/Marites-org/Marites/pull/4817
    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/account_0/cars/0/healthy", "", [retain: true, qos: 1]}}

    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/account_0/cars/0/display_name", "Foo",
                     [retain: true, qos: 1]}}

    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/account_0/cars/0/state", "online",
                     [retain: true, qos: 1]}}

    # Always published
    for key <- [
          :charge_energy_added,
          :charger_actual_current,
          :charger_phases,
          :charger_power,
          :charger_voltage,
          :scheduled_charging_start_time,
          :time_to_full_charge,
          :shift_state,
          :geofence,
          :trim_badging
        ] do
      topic = "Marites/account_0/cars/0/#{key}"
      assert_receive {MqttPublisherMock, {:publish, ^topic, "", [retain: true, qos: 1]}}
    end

    # Published as nil
    for key <- [
          :active_route_destination,
          :active_route_longitude,
          :active_route_latitude
        ] do
      topic = "Marites/account_0/cars/0/#{key}"
      assert_receive {MqttPublisherMock, {:publish, ^topic, "nil", [retain: true, qos: 1]}}
    end

    # Published as nil
    for key <- [
          :active_route
        ] do
      topic = "Marites/account_0/cars/0/#{key}"
      assert_receive {MqttPublisherMock, {:publish, ^topic, data, [retain: true, qos: 1]}}
      assert Jason.decode!(data) == %{"error" => "No active route available"}
    end

    # The healthy topic is always published without retain to prevent stale status
    # See: https://github.com/Marites-org/Marites/pull/4817
    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/account_0/cars/0/healthy", "", [retain: false, qos: 1]}}

    refute_receive _
  end

  # Upstream TeslaMate #5611
  test "starts when the namespace option is absent (MQTT_NAMESPACE unset)", %{test: name} do
    publisher_name = :"mqtt_publisher_#{name}"
    vehicles_name = :"vehicles_#{name}"

    {:ok, _pid} = start_supervised({MqttPublisherMock, name: publisher_name, pid: self()})
    {:ok, _pid} = start_supervised({VehiclesMock, name: vehicles_name, pid: self()})

    {:ok, _pid} =
      start_supervised(
        {VehicleSubscriber,
         [
           name: name,
           car_id: 0,
           deps_publisher: {MqttPublisherMock, publisher_name},
           deps_vehicles: {VehiclesMock, vehicles_name}
         ]}
      )

    assert_receive {VehiclesMock, {:subscribe_to_summary, 0}}
  end

  # Upstream TeslaMate #5950
  test "publishes vehicle VIN only when it changes", %{test: name} do
    {:ok, pid} = start_subscriber(name, 0)

    send(pid, %Summary{})
    refute_receive {MqttPublisherMock, {:publish, "Marites/cars/0/vin", _, _}}

    summary = %Summary{car: %Car{vin: "5YJSA1E26JF123456"}}
    send(pid, summary)

    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/vin", "5YJSA1E26JF123456",
                     [retain: true, qos: 1]}}

    send(pid, summary)
    refute_receive {MqttPublisherMock, {:publish, "Marites/cars/0/vin", _, _}}

    send(pid, %Summary{car: %Car{vin: "5YJSA1E26JF654321"}})

    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/vin", "5YJSA1E26JF654321",
                     [retain: true, qos: 1]}}

    send(pid, %Summary{car: %Car{vin: nil}})
    refute_receive {MqttPublisherMock, {:publish, "Marites/cars/0/vin", _, _}}
  end

  # Upstream TeslaMate #5967
  test "publishes floats in plain decimal notation without losing digits", %{test: name} do
    {:ok, pid} = start_subscriber(name, 0)

    assert_receive {VehiclesMock, {:subscribe_to_summary, 0}}

    for {value, payload} <- [
          {1000.0, "1000.0"},
          {1200.0, "1200.0"},
          {12300.0, "12300.0"},
          {13000.0, "13000.0"},
          {150_000.0, "150000.0"},
          {-13000.0, "-13000.0"},
          {1.0e22, "10000000000000000000000.0"},
          {1.0e-5, "0.00001"},
          {-2.5e-7, "-0.00000025"},
          {1.234e-11, "0.00000000001234"},
          {0.0, "0.0"},
          {100.0, "100.0"},
          {-0.0, "-0.0"},
          {16093.0, "16093.0"},
          {16093.44, "16093.44"},
          {402.34, "402.34"},
          {-1.5, "-1.5"},
          {0.1 + 0.2, "0.30000000000000004"},
          {52.51452123456789, "52.51452123456789"},
          {42_000, "42000"}
        ] do
      send(pid, %Summary{odometer: value})

      assert_receive {MqttPublisherMock,
                      {:publish, "Marites/cars/0/odometer", ^payload, [retain: true, qos: 1]}}
    end
  end

  test "publishes decimals in plain decimal notation", %{test: name} do
    {:ok, pid} = start_subscriber(name, 0)

    assert_receive {VehiclesMock, {:subscribe_to_summary, 0}}

    for {value, payload} <- [
          {Decimal.new("1E3"), "1000"},
          {Decimal.new("1E-7"), "0.0000001"},
          {Decimal.new("52.500000"), "52.500000"}
        ] do
      send(pid, %Summary{outside_temp: value})

      assert_receive {MqttPublisherMock,
                      {:publish, "Marites/cars/0/outside_temp", ^payload,
                       [retain: true, qos: 1]}}
    end
  end

  test "publishes floats in JSON payloads in plain decimal notation", %{test: name} do
    {:ok, pid} = start_subscriber(name, 0)

    assert_receive {VehiclesMock, {:subscribe_to_summary, 0}}

    send(pid, %Summary{
      latitude: 52.5,
      longitude: 1.0e-5,
      active_route_destination: "Berlin",
      active_route_latitude: 52.5,
      active_route_longitude: 1.0e-5,
      active_route_energy_at_arrival: 12.5,
      active_route_miles_to_arrival: 1000.0,
      active_route_minutes_to_arrival: 15.0,
      active_route_traffic_minutes_delay: 0
    })

    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/location", location, [retain: true, qos: 1]}}

    assert_receive {MqttPublisherMock,
                    {:publish, "Marites/cars/0/active_route", active_route,
                     [retain: true, qos: 1]}}

    for token <- [~s("latitude":52.5), ~s("longitude":0.00001)] do
      assert location =~ token
    end

    for token <- [
          ~s("latitude":52.5),
          ~s("longitude":0.00001),
          ~s("energy_at_arrival":12.5),
          ~s("miles_to_arrival":1000.0),
          ~s("minutes_to_arrival":15.0),
          ~s("traffic_minutes_delay":0)
        ] do
      assert active_route =~ token
    end

    assert Jason.decode!(location) == %{"latitude" => 52.5, "longitude" => 1.0e-5}

    assert Jason.decode!(active_route) == %{
             "destination" => "Berlin",
             "energy_at_arrival" => 12.5,
             "error" => nil,
             "location" => %{"latitude" => 52.5, "longitude" => 1.0e-5},
             "miles_to_arrival" => 1000.0,
             "minutes_to_arrival" => 15.0,
             "traffic_minutes_delay" => 0
           }
  end
end
