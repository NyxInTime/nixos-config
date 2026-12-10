{
  inputs,
  config,
  ...
}:
{

  imports = [
    inputs.sops-nix.nixosModules.sops
  ];

  sops = {
    age.keyFile = "/home/nyx/.config/sops/age/keys.txt";
    defaultSopsFile = secrets/secrets.yaml;

    secrets."cloudflared-creds" = {
      owner = "nyx";
      group = "users";
      mode = "0400";
    };
  };

  services.cloudflared = {
    enable = true;
    tunnels = {
      "535576c7-11ee-421f-8bb9-f7684c2458c0" = {
        credentialsFile = "${config.sops.secrets.cloudflared-creds.path}";
        # NOTE after new ingress route made, dns record still needs to be made.
        # to do this, use command: cloudflared tunnel route dns <tunnel id or name> <hostname>
        # ex: cloudflared tunnel route dns server1 ssh.nyxintime.ca
        ingress = {
          "ssh.nyxintime.ca" = "ssh://localhost:22";
          "nyxintime.ca" = {
            originRequest = {
              noTLSVerify = true;
              httpHostHeader = "nyxintime.ca";
            };
            service = "http://127.0.0.1:8080";
          };
          "clone.nyxintime.ca" = {
            originRequest = {
              noTLSVerify = true;
              httpHostHeader = "clone.nyxintime.ca";
            };
            service = "http://127.0.0.1:8080";
          };
          "upload.nyxintime.ca" = {
            originRequest = {
              noTLSVerify = true;
              httpHostHeader = "upload.nyxintime.ca";
            };
            service = "http://127.0.0.1:8000";
          };
          "navi.nyxintime.ca" = "http://localhost:4533";
          "git.nyxintime.ca" = {
            originRequest = {
              httpHostHeader = "git.nyxintime.ca";
            };
            service = "http://localhost:3001";
          };
          "push.nyxintime.ca" = {
            service = "ssh://localhost:2222";
          };

        };
        default = "http_status:404";
      };
    };

  };
}
