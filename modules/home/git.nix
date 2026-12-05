{ config, pkgs, ... }:
let
	key = "${config.home.homeDirectory}/.ssh/id_ed25519";
	sshAskpass = pkgs.writeShellScript "ssh-askpass-keyring" ''
		exec ${pkgs.coreutils}/bin/timeout 10 \
			${pkgs.libsecret}/bin/secret-tool lookup ssh-key id_ed25519
	'';
	sshAddFromKeyring = pkgs.writeShellScript "ssh-add-keyring" ''
		fp=$(${pkgs.openssh}/bin/ssh-keygen -lf ${key}.pub | ${pkgs.coreutils}/bin/cut -d' ' -f2)
		${pkgs.openssh}/bin/ssh-add -l 2>/dev/null | ${pkgs.gnugrep}/bin/grep -qF "$fp" && exit 0
		# The keyring may still be unlocking right after login: retry briefly.
		for _ in 1 2 3 4 5; do
			${pkgs.openssh}/bin/ssh-add ${key} </dev/null && exit 0
			${pkgs.coreutils}/bin/sleep 2
		done
		echo "ssh-add-keyring: no passphrase in keyring (or keyring locked)" >&2
		exit 1
	'';
in
{
	programs.git = {
		enable = true;
		settings = {
			user = {
				name = "aarushth";
				email = "aarush.thadani@outlook.com";
			};
			init.defaultBranch = "main";
		};
	};
	programs.ssh = {
		enable = true;
		enableDefaultConfig = false;
		settings."github.com" = {
			User = "git";
			identityFile = "~/.ssh/id_ed25519";
			AddKeysToAgent = "yes";
		};
	};

	services.ssh-agent.enable = true;

	# secret-tool, for storing the key passphrase in the oo7 keyring once:
	#   secret-tool store --label="SSH id_ed25519" ssh-key id_ed25519
	home.packages = [ pkgs.libsecret ];

	# At each graphical login, load the key into ssh-agent using the passphrase
	# from oo7 (which biopass/pam_oo7 unlocks at login), so git never prompts.
	systemd.user.services.ssh-add-keyring = {
		Unit = {
			Description = "Load SSH key into ssh-agent with passphrase from the keyring";
			After = [ "ssh-agent.service" "oo7-daemon.service" "graphical-session.target" ];
			Wants = [ "ssh-agent.service" ];
			PartOf = [ "graphical-session.target" ];
		};
		Service = {
			Type = "oneshot";
			Environment = [
				"SSH_AUTH_SOCK=%t/ssh-agent"
				"SSH_ASKPASS=${sshAskpass}"
				"SSH_ASKPASS_REQUIRE=force"
			];
			ExecStart = "${sshAddFromKeyring}";
		};
		Install.WantedBy = [ "graphical-session.target" ];
	};
}
