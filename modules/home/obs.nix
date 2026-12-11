{ pkgs, config, ... }:
{
  programs.obs-studio.enable = true;
  xdg.userDirs.videos = "${config.home.homeDirectory}/Videos";
  xdg.configFile."obs-studio/basic/profiles/Untitled/basic.ini".source =
    (pkgs.formats.ini { }).generate "basic.ini"
      {
        SimpleOutput = {
          FilePath = "${config.home.homeDirectory}/Videos";
          RecFormat2 = "hybrid_mp4";
          VBitrate = 6000;
          ABitrate = 160;
          UseAdvanced = false;
          Preset = "veryfast";
          NVENCPreset2 = "p5";
          RecQuality = "Stream";
          RecRB = false;
          RecRBTime = 20;
          RecRBSize = 512;
          RecRBPrefix = "Replay";
          StreamAudioEncoder = "aac";
          RecAudioEncoder = "aac";
          RecTracks = 1;
        };
        AdvOut = {
          RecFilePath = "${config.home.homeDirectory}/Videos";
          ApplyServiceSettings = true;
          UseRescale = false;
          TrackIndex = 1;
          VodTrackIndex = 2;
          Encoder = "obs_x264";
          RecType = "Standard";
          RecFormat2 = "hybrid_mp4";
          RecUseRescale = false;
          RecTracks = 1;
          RecEncoder = "none";
          FLVTrack = 1;
          StreamMultiTrackAudioMixes = 1;
          FFOutputToFile = true;
          FFFilePath = "/home/aarushth";
          FFExtension = "mp4";
          FFVBitrate = 6000;
          FFVGOPSize = 250;
          FFUseRescale = false;
          FFIgnoreCompat = false;
          FFABitrate = 160;
          FFAudioMixes = 1;
          Track1Bitrate = 160;
          Track2Bitrate = 160;
          Track3Bitrate = 160;
          Track4Bitrate = 160;
          Track5Bitrate = 160;
          Track6Bitrate = 160;
          RecSplitFileTime = 15;
          RecSplitFileSize = 2048;
          RecRB = false;
          RecRBTime = 20;
          RecRBSize = 512;
        };

        General.Name = "Untitled";

        Output = {
          Mode = "Simple";
          FilenameFormatting = "%CCYY-%MM-%DD %hh-%mm-%ss";
          DelayEnable = false;
          DelaySec = 20;
          DelayPreserve = true;
          Reconnect = true;
          RetryDelay = 2;
          MaxRetries = 25;
          BindIP = "default";
          IPFamily = "IPv4+IPv6";
          NewSocketLoopEnable = false;
          LowLatencyEnable = false;
        };

        Stream1 = {
          IgnoreRecommended = false;
          EnableMultitrackVideo = false;
          MultitrackVideoMaximumAggregateBitrateAuto = true;
          MultitrackVideoMaximumVideoTracksAuto = true;
        };
        Video = {
          BaseCX = 1920;
          BaseCY = 1080;
          OutputCX = 1280;
          OutputCY = 720;
          FPSType = 0;
          FPSCommon = 30;
          FPSInt = 30;
          FPSNum = 30;
          FPSDen = 1;
          ScaleType = "bicubic";
          ColorFormat = "NV12";
          ColorSpace = 709;
          ColorRange = "Partial";
          SdrWhiteLevel = 300;
          HdrNominalPeakLevel = 1000;
        };
        Audio = {
          MonitoringDeviceId = "default";
          MonitoringDeviceName = "Default";
          SampleRate = 48000;
          ChannelSetup = "Stereo";
          MeterDecayRate = 23.53;
          PeakMeterType = 0;
        };
        Panels.CookieId = "DEC66F2F6C6F267C";
      };
}
