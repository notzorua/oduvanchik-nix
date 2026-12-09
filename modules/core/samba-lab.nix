
{ ... }:

{
  services.samba = {
    enable = true;

    # Для учебной работы в доверенной локальной сети.
    openFirewall = true;

    settings = {
      global = {
        workgroup = "WORKGROUP";
        "server role" = "standalone server";
        "security" = "user";
        "map to guest" = "Never";
        "server min protocol" = "SMB2";
      };

      Group_Full = {
        path = "/home/zoroa/Group_Full";
        browseable = true;
        "read only" = false;
        "valid users" = "zoroa";
        "create mask" = "0600";
        "directory mask" = "0700";
      };

      Group_ReadOnly = {
        path = "/home/zoroa/Group_ReadOnly";
        browseable = true;
        "read only" = true;
        "valid users" = "zoroa";
      };
    };
  };
}
