{ pkgs, ... }:
let
  profile = "default";

  # Package an .xpi from addons.thunderbird.net so home-manager can drop it
  # into the profile's extensions directory.
  mkXpi =
    {
      pname,
      version,
      addonId,
      url,
      hash,
    }:
    pkgs.stdenvNoCC.mkDerivation {
      inherit pname version;
      src = pkgs.fetchurl { inherit url hash; };
      dontUnpack = true;
      installPhase = ''
        install -Dm644 $src "$out/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}/${addonId}.xpi"
      '';
      passthru = { inherit addonId; };
    };

  # Published TbSync / EAS-4-TbSync declare strict_max_version = 160.*,
  # which is why Thunderbird is pinned to the 153 ESR below.
  tbsync = mkXpi {
    pname = "tbsync";
    version = "5.3.9";
    addonId = "tbsync@jobisoft.de";
    url = "https://addons.thunderbird.net/thunderbird/downloads/file/1055915/tbsync_manager-5.3.9-tb.xpi";
    hash = "sha256-TU9jmYFaVcDIuh9LPB0uffQ2ovdVkGEcfVwMWnNX0WY=";
  };

  eas4tbsync = mkXpi {
    pname = "eas-4-tbsync";
    version = "5.3.13";
    addonId = "eas4tbsync@jobisoft.de";
    url = "https://addons.thunderbird.net/thunderbird/downloads/file/1055917/provider_fur_exchange_activesync-5.3.13-tb.xpi";
    hash = "sha256-TT10cWdQNNEZxqad7j/V2AA0w9HQ9loYja5xekLkrps=";
  };

  purplepolId = "{37c7ddff-df5c-45eb-9136-68481dbf248c}";
  purplepol = mkXpi {
    pname = "purplepol-theme";
    version = "1.0";
    addonId = purplepolId;
    url = "https://addons.thunderbird.net/thunderbird/downloads/file/1014817/purplepol-1.0-tb.xpi";
    hash = "sha256-a92PA3rghEL3CgAc90zFBc7klC0HmeIvpMRwcX+rL2w=";
  };

  realName = "Aarush Thadani";

  # Settings shared by every identity (from the Fedora profile).
  commonIdentity = id: {
    "mail.identity.id_${id}.reply_on_top" = 1;
    "mail.identity.id_${id}.sig_bottom" = true;
  };
in
{
  programs.thunderbird = {
    enable = true;
    # 153 ESR: newest release the published TbSync/EAS add-ons support (153.0 - 160.*).
    package = pkgs.thunderbird-esr;

    profiles.${profile} = {
      isDefault = true;

      extensions = [
        tbsync
        eas4tbsync
        purplepol
      ];

      accountsOrder = [
        "outlook"
        "gmail"
        "uw-cs"
        "uw"
      ];

      settings = {
        # Enable the add-ons installed above without a prompt.
        "extensions.autoDisableScopes" = 0;

        # Appearance
        "extensions.activeThemeID" = purplepolId;
        "mail.appearance.accentColor" = "purple";
        "mail.uifontsize" = 12;
        "mail.threadpane.cardsview.rowcount" = 2;

        # Calendar
        "calendar.timezone.useSystemTimezone" = true;
        "calendar.timezone.local" = "America/Los_Angeles";

        # Misc
        "privacy.clearOnShutdown.cache" = true;
        "browser.download.lastDir" = "/home/aarushth/Downloads";
        "mail.compose.attach.dir" = "/home/aarushth/Downloads";
      };
    };
  };

  accounts.email.accounts = {
    outlook = {
      primary = true;
      address = "aarush.thadani@outlook.com";
      inherit realName;
      flavor = "outlook.office365.com";
      thunderbird = {
        enable = true;
        settings = id: {
          "mail.server.server_${id}.trash_folder_name" = "Deleted";
        };
        perIdentitySettings = commonIdentity;
      };
    };

    gmail = {
      address = "thadaniaarush@gmail.com";
      inherit realName;
      flavor = "gmail.com";
      thunderbird = {
        enable = true;
        settings = id: {
          "mail.server.server_${id}.trash_folder_name" = "[Gmail]/Trash";
          "mail.server.server_${id}.moveTargetMode" = 1;
          "mail.server.server_${id}.spamActionTargetFolder" =
            "imap://thadaniaarush%40gmail.com@imap.gmail.com/[Gmail]/Spam";
        };
        perIdentitySettings =
          id:
          let
            base = "imap://thadaniaarush%40gmail.com@imap.gmail.com";
          in
          commonIdentity id
          // {
            "mail.identity.id_${id}.archive_folder" = "${base}/[Gmail]/All Mail";
            "mail.identity.id_${id}.archives_folder_picker_mode" = "1";
            "mail.identity.id_${id}.draft_folder" = "${base}/[Gmail]/Drafts";
            "mail.identity.id_${id}.drafts_folder_picker_mode" = "1";
            "mail.identity.id_${id}.fcc_folder" = "${base}/[Gmail]/Sent Mail";
            "mail.identity.id_${id}.fcc_folder_picker_mode" = "1";
          };
      };
    };

    uw-cs = {
      address = "athadani@cs.washington.edu";
      inherit realName;
      flavor = "outlook.office365.com";
      thunderbird = {
        enable = true;
        perIdentitySettings = commonIdentity;
      };
    };

    uw = {
      address = "athadani@uw.edu";
      inherit realName;
      flavor = "outlook.office365.com";
      thunderbird = {
        enable = true;
        perIdentitySettings = commonIdentity;
      };
    };
  };

  # Outlook.com calendars (Calendar / Birthdays / Your family) come from
  # TbSync + EAS and are set up inside TbSync, not here.
  accounts.calendar = {
    basePath = ".calendar";
    accounts.gmail = {
      remote = {
        type = "caldav";
        url = "https://apidata.googleusercontent.com/caldav/v2/thadaniaarush%40gmail.com/events/";
        userName = "thadaniaarush@gmail.com";
      };
      thunderbird = {
        enable = true;
        color = "#9FE1E7";
      };
    };
  };

  accounts.contact = {
    basePath = ".contacts";
    accounts.gmail = {
      remote = {
        type = "carddav";
        url = "https://www.googleapis.com/carddav/v1/principals/thadaniaarush@gmail.com/lists/default/";
        userName = "thadaniaarush@gmail.com";
      };
      thunderbird = {
        enable = true;
        settings = id: {
          "ldap_2.servers.contact_${id}.carddav.vcard3" = true;
        };
      };
    };
  };

  home.packages = with pkgs; [
    zoho-mail-desktop
  ];

  # Carried over from the old hand-written ~/.config/mimeapps.list (now managed
  # by xdg.mimeApps). The userapp-*.desktop files are ones Thunderbird wrote
  # itself into ~/.local/share/applications.
  xdg.mimeApps =
    let
      mail = "userapp-Thunderbird-R8Z9Z3.desktop";
      calendar = "userapp-Thunderbird-HVXA03.desktop";
      assoc = {
        "x-scheme-handler/mailto" = mail;
        "x-scheme-handler/mid" = mail;
        "message/rfc822" = mail;
        "x-scheme-handler/webcal" = calendar;
        "x-scheme-handler/webcals" = calendar;
        "text/calendar" = calendar;
        "application/x-extension-ics" = calendar;
        "x-scheme-handler/net.thunderbird" = "userapp-Thunderbird-V6Z6Z3.desktop";
      };
    in
    {
      defaultApplications = assoc;
      associations.added = assoc;
    };
}
