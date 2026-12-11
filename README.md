# Marites

**Backend engine for [marit.es](https://marit.es)** — Tesla Sentry alerts, drive history, charging and battery health tracking, available as Android apps (Core and Lite) and a web dashboard, all at [marit.es](https://marit.es). This repository is the open-source (AGPL-3.0) data engine that powers it.

[![License](https://img.shields.io/badge/license-AGPL--3.0--or--later-green.svg)](https://github.com/RaNd250/marites-backend/blob/main/LICENSE)

A powerful, self-hosted data logger for your Tesla.

- Written in **[Elixir](https://elixir-lang.org/)**
- Data is stored in a **Postgres** database
- Visualization and data analysis with **Grafana**
- Vehicle data is published to a local **[MQTT](https://en.wikipedia.org/wiki/MQTT)** Broker

## ⚠️ Security Warning

[!CAUTION]
**Use Official Versions Only**

To protect yourself from malicious forks, malware, and data theft, please ensure you only obtain Marites from the official source:

- Official Repository: [https://github.com/RaNd250/marites-backend](https://github.com/RaNd250/marites-backend)
- Official Website: [https://marit.es](https://marit.es/)

We have received reports of deceptive websites and unofficial mobile apps (e.g. on the App Store) using the Marites name to distribute modified or harmful versions. If you are using a version from another source, your Tesla account credentials and vehicle data may be at risk.

## Documentation

Marites is a modified version of [TeslaMate](https://github.com/teslamate-org/teslamate), originally developed by Adrian Kumpf and the TeslaMate contributors. Documentation for the inherited functionality (installation, configuration, MQTT integration, Grafana dashboards) is available upstream at [https://docs.teslamate.org](https://docs.teslamate.org/) and largely applies to Marites.

## Features

### General

- High precision drive data recording
- No additional vampire drain: the car will fall asleep as soon as possible
- Automatic address lookup
- Easy integration into Home Assistant (via MQTT)
- Easy integration into Node-Red & Telegram (via MQTT)
- Geo-fencing feature to create custom locations
- Supports multiple vehicles per Tesla Account
- Charge cost tracking
- Import from TeslaFi and tesla-apiscraper
- Customizable theme mode (light, dark, or system default)

### Dashboards

Sample screenshots of bundled dashboards can be seen by clicking the links below.

- [Battery Health](https://docs.teslamate.org/docs/screenshots/#battery-health)
- [Charge Level](https://docs.teslamate.org/docs/screenshots/#charge-level)
- [Charges (Energy added / used)](https://docs.teslamate.org/docs/screenshots#charges)
- [Charge Details](https://docs.teslamate.org/docs/screenshots#charge-details)
- [Charging Stats](https://docs.teslamate.org/docs/screenshots#charging-stats)
- [Database Information](https://docs.teslamate.org/docs/screenshots/#database-information)
- [Drive Stats](https://docs.teslamate.org/docs/screenshots#drive-stats)
- [Drives (Distance / Energy consumed (net))](https://docs.teslamate.org/docs/screenshots/#drives)
- [Drive Details](https://docs.teslamate.org/docs/screenshots/#drive-details)
- [Efficiency (Consumption (net / gross))](https://docs.teslamate.org/docs/screenshots#efficiency)
- [Locations (addresses)](https://docs.teslamate.org/docs/screenshots/#location-addresses)
- [Mileage](https://docs.teslamate.org/docs/screenshots/#mileage)
- [Overview](https://docs.teslamate.org/docs/screenshots/#overview)
- [Projected Range (battery degradation)](https://docs.teslamate.org/docs/screenshots#projected-range)
- [States (see when your car was online or asleep)](https://docs.teslamate.org/docs/screenshots#states)
- [Statistics](https://docs.teslamate.org/docs/screenshots/#statistics)
- [Timeline](https://docs.teslamate.org/docs/screenshots/#timeline)
- [Trip](https://docs.teslamate.org/docs/screenshots/#trip)
- [Updates (History of installed updates)](https://docs.teslamate.org/docs/screenshots#updates)
- [Vampire Drain](https://docs.teslamate.org/docs/screenshots#vampire-drain)
- [Visited (Lifetime driving map)](https://docs.teslamate.org/docs/screenshots/#visited-lifetime-driving-map)

## Screenshots

Sneak peak into Marites interface and bundled dashboards. See [the docs](https://docs.teslamate.org/docs/screenshots) for additional screenshots.

![Web Interface](/website/static/screenshots/web_interface.png)

![Drive Details](/website/static/screenshots/drive.png)

![Battery Health](/website/static/screenshots/battery-health.png)

## License

Marites is licensed under the **GNU Affero General Public License, version 3 or (at your option) any later version (AGPL-3.0-or-later)**, like upstream TeslaMate. See [LICENSE](LICENSE) and [NOTICE](NOTICE).

This license is designed to ensure that Marites remains free and open for everyone. By using, modifying, or building upon this project, you agree to the following:

- Reciprocal Sharing (Copyleft): If you modify Marites or incorporate it into another project, you must release the entire source code of your version under the same AGPLv3 license.
- Universal Access to Source: This requirement applies regardless of how you provide the software to others—whether you distribute it as a downloadable application (e.g., in an App Store), as a pre-packaged image, or provide access to its functionality via a network service (SaaS).
- No Closed-Source Derivatives: We do not permit the use of Marites or its components in closed-source commercial products. If your software interacts with or relies on Marites, it must be open-source. If you build upon this project, you are expected to contribute back to the community.

For the full legal terms, please refer to the [LICENSE](LICENSE) file.

Key Requirements:

- Copyleft: If you modify Marites and distribute it (e.g., as an app, binary, or package) or offer it as a service over a network (SaaS), you must make your modified source code available to all users under the same AGPLv3 license.
- No "Closed" Forks: This license ensures that improvements made by commercial entities or third parties remain open to the entire community.
- Attribution: You must keep all original copyright notices and license information intact.

**Trademark**: See the [Trademark Notice](TRADEMARK.md). The TeslaMate name is governed by the upstream [TeslaMate Trademark Policy](https://github.com/teslamate-org/teslamate/blob/main/TRADEMARK.md).

**Contributions** are accepted under the AGPL-3.0-or-later license of this repository.

## Credits

- TeslaMate, originally developed by Adrian Kumpf: [teslamate-org/teslamate](https://github.com/teslamate-org/teslamate)
- [TeslaMate contributors](https://github.com/teslamate-org/teslamate/graphs/contributors)
- Modified by RaNd250 / VitalData for [marit.es](https://marit.es)
