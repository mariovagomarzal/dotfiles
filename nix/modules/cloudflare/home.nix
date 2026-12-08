/**
The Cloudflare command-line tools: `cf` for the Cloudflare API and Workers projects, and `cloudflared` to run tunnels and
reach services behind Cloudflare Access.

The two are independent: `cf` manages resources through the API, while only `cloudflared` runs a tunnel connector. `cf`
sends usage telemetry unless it is turned off.
*/
{pkgs, ...}: {
  home.packages = [
    pkgs.cf
    pkgs.cloudflared
  ];

  home.sessionVariables.CF_SEND_TELEMETRY = "false";
}
