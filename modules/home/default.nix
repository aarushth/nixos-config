{ lib, ...}:
let 
	entries = builtins.readDir ./.;
	isModule = name: type:
		(type == "regular" && name != "default.nix" && lib.hasSuffix ".nix" name)
		|| (type == "directory" && builtins.pathExists (./. + "/${name}/default.nix"));
in {
	imports = map (name: ./. + "/${name}")
		(builtins.attrNames (lib.filterAttrs isModule entries));
}
