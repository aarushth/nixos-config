{ pkgs, ... }:
let
  alsactl = "${pkgs.alsa-utils}/bin/alsactl";
  initfile = "${pkgs.alsa-utils}/share/alsa/init/00main";
in
{
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # Port of Fedora's 90-alsa-restore.rules (alsa-utils), which nixpkgs doesn't ship. Running `alsactl restore` as root on the HDA analog card executes the
  # UCM FixedBootSequence from ucm2/HDA/HDA.conf. On AMD ACP machines (HDA codec
  # + ACP digital mic), that sequence creates a "Mic ACP LED Capture Switch"
  # control, attaches it to the mic-mute LED and detaches the codec's real
  # "Capture Switch". PipeWire then uses that control as the digital mic's
  # mute, so the F4 LED follows it. Without this, the LED stays bound to the
  # headset-mic Capture Switch (off by default), so it is stuck on.
  services.udev.extraRules = ''
    		ACTION=="add", SUBSYSTEM=="sound", KERNEL=="controlC*", KERNELS!="card*", GOTO="alsa_restore_go"
    		GOTO="alsa_restore_end"

    		LABEL="alsa_restore_go"
    		ENV{ALSA_CARD_NUMBER}="$attr{device/number}"

    		# mark HDA analog card; HDMI/DP card does not have capture devices
    		DRIVERS=="snd_hda_intel", TEST=="device/pcmC$env{ALSA_CARD_NUMBER}D0c", RUN+="${pkgs.bash}/bin/sh -c 'echo ALSA_CARD_HDA_ANALOG=$env{ALSA_CARD_NUMBER} >> /run/udev/alsa-hda-analog-card'"

    		# check for ACP hardware
    		TEST=="device/device/acp3x-dmic-capture", GOTO="alsa_hda_analog"
    		TEST=="device/device/acp6x-dmic-capture", GOTO="alsa_hda_analog"
    		TEST=="device/device/acp63-dmic-capture", GOTO="alsa_hda_analog"
    		TEST=="device/device/acp-dmic-codec", GOTO="alsa_hda_analog"
    		GOTO="alsa_restore_std"

    		LABEL="alsa_hda_analog"
    		# restore configuration for profile with combined cards (HDA + digital mic)
    		TEST!="/run/udev/alsa-hda-analog-card", GOTO="alsa_restore_std"
    		IMPORT{program}="${pkgs.coreutils}/bin/cat /run/udev/alsa-hda-analog-card"
    		ENV{ALSA_CARD_HDA_ANALOG}!="", ENV{ALSA_CARD_NUMBER}="$env{ALSA_CARD_HDA_ANALOG}"

    		LABEL="alsa_restore_std"
    		IMPORT{program}="${alsactl} --initfile=${initfile} --export restore $env{ALSA_CARD_NUMBER}"

    		LABEL="alsa_restore_end"
    	'';
  hardware.alsa.enablePersistence = true;
}
