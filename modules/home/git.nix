{ ... }:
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
}
