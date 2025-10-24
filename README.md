# routeros-geo-address-list

This script downloads the latest IP address allocation data from APNIC and generates a script (`.rsc`) for MikroTik RouterOS.

## Usage

```bash
./generate_addresses_list.sh [options]
```

-   `--region=` : Generate list for a specific 2-letter country code (e.g.,`CN`, `US`, `JP`)
-   `--type=` : Generate list for a specific IP type. TYPE can be `ipv4`, `ipv6`, or `all`.(default: `all`)

## Examples
1.  **Generate IPv4 addresses for the US**

    ```bash
    ./generate_addresses_list.sh --region=US --type=ipv4
    ```

    It will generate a `US_ipv4.rsc` file in the current directory.

2.  **Generate IPv4 addresses for all countries**

    ```bash
    ./generate_addresses_list.sh --type=ipv4
    ```

    It will generate a `all_ipv4.rsc` file.

3.  **Import into RouterOS via CLI or WinBox:**

    ```routeros
    /import file-name=US_ipv4.rsc
    ```
