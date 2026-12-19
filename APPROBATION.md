# Approbation Matrix / Snowman

## Approbated Versions

> This report is actual for the following product versions: 

0.5.1, 0.5.2, 0.5.3, 0.5.4, 0.5.5, [0.6.0](https://github.com/PerseusRealDeal/TheDarkMoon/releases/tag/0.6.0)

## Approbation Note

> NOTE: To catch all log messages Mac Console should be started first then after a little while the logged app.

> Compilation: macOS Monterey 12.7.6 / Xcode 14.2

# macOS approbation result

> Approbated capability: Fetching current location<br/>

| macOS       | Version  | Ok? | Details |
| ----------- | -------- | --- | ------- |
| High Sierra | 10.13.6  | ok  | -       |
| Mojave      | 10.14.6  | ok  | -       |
| Catalina    | 10.15.7  | ok  | -       |
| Big Sur     | 11.7.10  | ok  | -       |
| Monterey    | 12.7.6   | ok  | -       |
| Ventura     | 13.7.4   | ??  | -       |
| Sonoma      | 14.7.4   | ??  | -       |
| Sequoia     | 15.3.1   | ??  | -       |

> Approbated capability: Fetching current weather (Popover and StatusMenusButton) via Open-Meteo API<br/>

| macOS       | Version  | Ok? | Details |
| ----------- | -------- | --- | ------- |
| High Sierra | 10.13.6  | no  | StatusMenusButton Icon: not visible |
| Mojave      | 10.14.6  | no  | StatusMenusButton Icon: not visible |
| Catalina    | 10.15.7  | no  | StatusMenusButton Icon: not visible |
| Big Sur     | 11.7.10  | ok  | StatusMenusButton Icon: visible, but not alway in accord with others wight or black |
| Monterey    | 12.7.6   | ok  | -       |
| Ventura     | 13.7.4   | ??  | -       |
| Sonoma      | 14.7.4   | ??  | -       |
| Sequoia     | 15.3.1   | ??  | -       |

> Approbated capability: Fetching current weather (Popover and StatusMenusButton) via OpenWeatherMap API<br/>

| macOS       | Version  | Ok? | Details |
| ----------- | -------- | --- | ------- |
| High Sierra | 10.13.6  | no  | StatusMenusButton Icon: not visible |
| Mojave      | 10.14.6  | no  | StatusMenusButton Icon: not visible |
| Catalina    | 10.15.7  | no  | StatusMenusButton Icon: not visible |
| Big Sur     | 11.7.10  | ok  | StatusMenusButton Icon: visible, but not alway in accord with others wight or black |
| Monterey    | 12.7.6   | ok  | -       |
| Ventura     | 13.7.4   | ??  | -       |
| Sonoma      | 14.7.4   | ??  | -       |
| Sequoia     | 15.3.1   | ??  | -       |

> Approbated capability: Fetching forecast via Open-Meteo API<br/>

| macOS       | Version  | Ok? | Details |
| ----------- | -------- | --- | ------- |
| High Sierra | 10.13.6  | ok  | -       |
| Mojave      | 10.14.6  | ok  | -       |
| Catalina    | 10.15.7  | ok  | -       |
| Big Sur     | 11.7.10  | ok  | -       |
| Monterey    | 12.7.6   | ok  | -       |
| Ventura     | 13.7.4   | ??  | -       |
| Sonoma      | 14.7.4   | ??  | -       |
| Sequoia     | 15.3.1   | ??  | -       |

> Approbated capability: Fetching forecast via OpenWeatherMap API<br/>

| macOS       | Version  | Ok? | Details |
| ----------- | -------- | --- | ------- |
| High Sierra | 10.13.6  | ok  | -       |
| Mojave      | 10.14.6  | ok  | -       |
| Catalina    | 10.15.7  | ok  | -       |
| Big Sur     | 11.7.10  | ok  | -       |
| Monterey    | 12.7.6   | ok  | -       |
| Ventura     | 13.7.4   | ??  | -       |
| Sonoma      | 14.7.4   | ??  | -       |
| Sequoia     | 15.3.1   | ??  | -       |

> Approbated capability: Fetching list of locations by name using direct geocoding via Open-Meteo API<br/>

| macOS       | Version  | Ok? | Details |
| ----------- | -------- | --- | ------- |
| High Sierra | 10.13.6  | no  | If suggestions is empty, UI elements shouldn't be hidden. Manual request should work even if auto is turned on |
| Mojave      | 10.14.6  | no  | If suggestions is empty, UI elements shouldn't be hidden. Manual request should work even if auto is turned on |
| Catalina    | 10.15.7  | no  | If suggestions is empty, UI elements shouldn't be hidden. Manual request should work even if auto is turned on |
| Big Sur     | 11.7.10  | no  | Manual request should work even if auto is turned on |
| Monterey    | 12.7.6   | no  | Manual request should work even if auto is turned on |
| Ventura     | 13.7.4   | ??  | -       |
| Sonoma      | 14.7.4   | ??  | -       |
| Sequoia     | 15.3.1   | ??  | -       |

> Approbated capability: Fetching list of locations by name using direct geocoding via OpenWeatherMap API<br/>

| macOS       | Version  | Ok? | Details |
| ----------- | -------- | --- | ------- |
| High Sierra | 10.13.6  | no  | If suggestions is empty, UI elements shouldn't be hidden. Manual request should work even if auto is turned on |
| Mojave      | 10.14.6  | no  | If suggestions is empty, UI elements shouldn't be hidden. Manual request should work even if auto is turned on |
| Catalina    | 10.15.7  | no  | If suggestions is empty, UI elements shouldn't be hidden. Manual request should work even if auto is turned on |
| Big Sur     | 11.7.10  | no  | Manual request should work even if auto is turned on |
| Monterey    | 12.7.6   | no  | Manual request should work even if auto is turned on |
| Ventura     | 13.7.4   | ??  | -       |
| Sonoma      | 14.7.4   | ??  | -       |
| Sequoia     | 15.3.1   | ??  | -       |

> Approbated capability: Favorite places option (CRUD operations)<br/>

| macOS       | Version  | Ok? | Details |
| ----------- | -------- | --- | ------- |
| High Sierra | 10.13.6  | ok  | -       |
| Mojave      | 10.14.6  | ok  | -       |
| Catalina    | 10.15.7  | ok  | -       |
| Big Sur     | 11.7.10  | ok  | -       |
| Monterey    | 12.7.6   | ok  | -       |
| Ventura     | 13.7.4   | ??  | -       |
| Sonoma      | 14.7.4   | ??  | -       |
| Sequoia     | 15.3.1   | ??  | -       |

> Approbated capability: Options (window with the app's options, also and all other options)<br/>

| macOS       | Version  | Ok? | Details |
| ----------- | -------- | --- | ------- |
| High Sierra | 10.13.6  | No  | Long UI response if forecast is not empty |
| Mojave      | 10.14.6  | No  | Long UI response if forecast is not empty |
| Catalina    | 10.15.7  | No  | Long UI response if forecast is not empty |
| Big Sur     | 11.7.10  | No  | Long UI response if forecast is not empty |
| Monterey    | 12.7.6   | No  | Long UI response if forecast is not empty |
| Ventura     | 13.7.4   | ??  | -       |
| Sonoma      | 14.7.4   | ??  | -       |
| Sequoia     | 15.3.1   | ??  | -       |

> Approbated capability: Proxy<br/>

| macOS       | Version  | Ok? | Details |
| ----------- | -------- | --- | ------- |
| High Sierra | 10.13.6  | ok  | -       |
| Mojave      | 10.14.6  | ok  | -       |
| Catalina    | 10.15.7  | ok  | -       |
| Big Sur     | 11.7.10  | ok  | -       |
| Monterey    | 12.7.6   | ok  | -       |
| Ventura     | 13.7.4   | ??  | -       |
| Sonoma      | 14.7.4   | ??  | -       |
| Sequoia     | 15.3.1   | ??  | -       |

## A3 environment

### List of available Apple machines

> Excluded: virtualization (e.g. VirtualBox) and hackintosh

| Machine     | Memory | Storage                |
| ----------- | ------ | ---------------------- |
| Mac mini    | 16GB   | SATA 480GB, NVMe 256GB |
| MacBook Pro | 8GB    | 256GB                  |

### System configuration for A3 environment

| macOS       | Version | Machine     | Xcode  | OpenCore | Git Client     |
| ----------- | ------- | ----------- | ------ | -------- | -------------- |
| High Sierra | 10.13.6 | Mac mini    | 10.1   | -        | GitHub Desktop |
| Mojave      | 10.14.6 | Mac mini    | 11.3.1 | -        | GitHub Desktop |
| Catalina    | 10.15.7 | Mac mini    | 11.7   | -        | GitHub Desktop |
| Big Sur     | 11.7.10 | Mac mini    | 13.2.1 | -        | GitHub Desktop |
| Monterey    | 12.7.6  | Mac mini    | 14.2   | -        | SmartGit       |
| Ventura     | 13.7.4  | MacBook Pro | 15.2   | -        | GitHub Desktop |
| Sonoma      | 14.7.4  | MacBook Pro | 16.2   | yes      | GitHub Desktop |
| Sequoia     | 15.3.1  | MacBook Pro | 16.2   | yes      | GitHub Desktop |
