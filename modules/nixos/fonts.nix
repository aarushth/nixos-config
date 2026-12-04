{ pkgs, ... }: 
{
	fonts.packages = with pkgs; [
		nerd-fonts.hack
		noto-fonts-color-emoji
	];
}
