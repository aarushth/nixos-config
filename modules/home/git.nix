{ pkgs, ... }:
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
			# Private key lives in KeePassXC; the .pub selects the matching agent key.
			identityFile = "~/.ssh/id_ed25519.pub";
			IdentitiesOnly = "yes";
			AddKeysToAgent = "yes";
		};
	};

	services.ssh-agent.enable = true;

	# ssh-agent holds the keys; KeePassXC adds them on unlock and removes them on
	# lock (see keepassxc.nix). If the private key is deleted from ~/.ssh, ssh
	# still uses ~/.ssh/id_ed25519.pub to pick the matching key from the agent.

	# secret-tool: generic Secret Service CLI, talks to KeePassXC now
	#   secret-tool store --label=foo service foo   /   secret-tool lookup service foo
	home.packages = [ pkgs.libsecret ];
}
