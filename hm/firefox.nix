{ config, lib, pkgs, nixgl, system, rycee-nurpkgs, ... }:
let
  disroot-domain = "apps.disroot.org";

  domain = "4get.joygnu.org";
  lock-false = {
    Value = false;
    Status = "locked";
  };
  lock-true = {
    Value = true;
    Status = "locked";
  };
  lock-empty-string = {
    Value = "";
    Status = "locked";
  };
in {

  programs.browserpass = {
    enable = true;
    browsers = [ "firefox" "librewolf" ];
  };
  programs.firefox = {
    enable = true;
    policies = {
      DefaultDownloadDirectory = "${config.home.homeDirectory}/dlds";
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DisableFirefoxScreenshots = true;
      HardwareAcceleration = true;
      TranslateEnabled = true;
      Homepage.StartPage = "previous-session";
      DontCheckDefaultBrowser = true;
      DisablePocket = true;
      SearchBar = "unified";
      UserMessaging = {
        UrlbarInterventions = false;
        SkipOnboarding = true;
      };

      FirefoxSuggest = {
        #WebSuggestions = false;
        SponsoredSuggestions = false;
        ImproveSuggest = false;
      };

      EnableTrackingProtection = {
        Value = true;
        Cryptomining = true;
        Fingerprinting = true;
      };
      FirefoxHome = # Make new tab only show search
        {
          Search = true;
          TopSites = false;
          SponsoredTopSites = false;
          Highlights = false;
          Pocket = false;
          SponsoredPocket = false;
          Snippets = false;
        };

      Handlers.schemes.element = {
        action = "useSystemDefault"; # Open Element app
        ask = false;
      };
      Preferences = { };

      search.engines = {
        "disroot" = {
          urls = [{
            template = "https://disroot.${disroot-domain}/web";
            params = [{
              name = "s";
              value = "{searchTerms}";
            }];
          }];
          definedAliases = [ "@disroot" ];
        };
        "4get" = {
          urls = [{
            template = "https://4get.${domain}/web";
            params = [{
              name = "s";
              value = "{searchTerms}";
            }];
          }];
          definedAliases = [ "@4get" ];
        };
      };
      search.force = true;
      search.default = "disroot";
      search.order = [ "disroot" "duckduckgo" ];
      bookmarks = [{
        name = "Bookmarks";
        toolbar = true;
        bookmarks = [
          {
            name = "Packages";
            url = "https://search.nixos.org/packages?channel=unstable";
          }
          {
            name = "PR";
            url = "https://nixpk.gs/pr-tracker.html";
          }
          {
            name = "Homemanager";
            url =
              "https://home-manager-options.extranix.com/?query=&release=master";
          }
          {
            name = "Stylix";
            url = "https://stylix.danth.me/options/nixos.html";
          }
          {
            name = "Git";
            url = "https://git.${domain}/";
          }
          {
            name = "Syncserver";
            url = "https://sync.${domain}/";
          }
          {
            name = "Photos";
            url = "https://immich.${domain}/";
          }
          {
            name = "Translate";
            url = "https://trans.${domain}/";
          }
          {
            name = "invidious";
            url = "https://yt.${domain}/";
          }
          {
            name = "Server";
            url =
              "https://avoro.eu/cp/clientarea.php?action=productdetails&id=27920";
          }
          {
            name = "Domain";
            url = "https://ap.www.namecheap.com/domains/list/";
          }
          {
            name = "Github";
            url = "https://www.github.com";
          }
          {
            name = "Hyprland";
            url = "https://wiki.hyprland.org/";
          }
          {
            name = "Helix";
            url = "https://helix-editor.com/";
          }
          {
            name = "Yazi";
            url = "https://yazi-rs.github.io/docs/installation";
          }
          {
            name = "Monkeytype";
            url = "https://monkeytype.com/";
          }
          {
            name = "Zophar's Domain";
            url = "https://www.zophar.net/music";
          }
          {
            name = "Syncthing";
            url = "http://localhost:8384/";
          }
        ];
      }];
      settings = let
        lock-false = {
          Value = false;
          Status = "locked";
        };
        lock-true = {
          Value = true;
          Status = "locked";
        };
      in {
        "network.dns.enabled" = true;
        "network.dns.server" = "https://cloudflare-dns.com/dns-query";
        "browser.newtabpage.pinned" = [{
          url =
            "https://apps.disroot.org/?idle=true&passwordModified=false&publicOnly=false";
          title = " searxng";
        }];
        "browser.tabs.closeWindowWithLastTab" = lock-false;
        "browser.tabs.warnOnClose" = lock-true;
        "browser.contentblocking.category" = {
          Value = "strict";
          Status = "locked";
        };
        "extensions.autoDisableScopes" = 0; # automatically enable plugins
        "extensions.pocket.enabled" = lock-false;
        "extensions.screenshots.disabled" = lock-true;
        "browser.topsites.contile.enabled" = lock-false;
        "browser.formfill.enable" = lock-false;
        "browser.search.suggest.enabled" = lock-true;
        "browser.search.suggest.enabled.private" = lock-false;
        "browser.urlbar.suggest.searches" = lock-true;
        "browser.urlbar.showSearchSuggestionsFirst" = lock-false;
        "browser.newtabpage.activity-stream.topSitesRows" = 4;
        "browser.newtabpage.activity-stream.feeds.section.topstories" =
          lock-false;
        "browser.newtabpage.activity-stream.feeds.snippets" = lock-false;
        "browser.newtabpage.activity-stream.section.highlights.includePocket" =
          lock-false;
        "browser.newtabpage.activity-stream.section.highlights.includeBookmarks" =
          lock-false;
        "browser.newtabpage.activity-stream.section.highlights.includeDownloads" =
          lock-false;
        "browser.newtabpage.activity-stream.section.highlights.includeVisited" =
          lock-false;
        "browser.newtabpage.activity-stream.showSponsored" = lock-false;
        "browser.newtabpage.activity-stream.system.showSponsored" = lock-false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = lock-false;
        "services.sync.prefs.sync.browser.newtabpage.activity-stream.showSponsored" =
          lock-false;
        "services.sync.prefs.sync.browser.newtabpage.activity-stream.showSponsoredTopSites" =
          lock-false;
        "browser.urlbar.sponsoredTopSites" = lock-false;
        "browser.urlbar.suggest.quicksuggest.nonsponsored" = lock-false;
        "browser.urlbar.suggest.quicksuggest.sponsored" = lock-false;
      };
    };

    package = config.lib.nixGL.wrap pkgs.firefox.override {
      cfg.enableGnomeExtensions = true;
      cfg.enablePipewireSupoort = true;
      cfg.enableJemallocSupport = false;
    };
    profiles.default = {
      id = 0;
      name = "default";
      isDefault = true;
      containersForce = true;
      extensions = with rycee-nurpkgs.packages.${system}; [
        # These are free, and work completely fine
        privacy-badger
        ublock-origin
        darkreader
        wayback-machine
        browserpass
        substitoot
        sponsorblock
        tridactyl
        youtube-shorts-block
        # paid
        #foxyproxy-standard
        org-capture
        # These are unfree, and nix refuses to install them
        #tampermonkey
        # enhancer-for-youtube
        #dashlane
      ];
    };
  };
}
