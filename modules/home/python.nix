
{ config, pkgs, ... }: {
	home.packages = with pkgs;
      [ 
 (pkgs.python314.withPackages (ps: [
 
      ps.dbus-python
    ]))
      ];
    
}
