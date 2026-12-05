{ pkgs, ... }:
{
  services.clipse = {
    enable = true;
    settings = {
      allowDuplicates = false;
      maxHistory = 50;
      autoPaste = {
        enabled = true;
        keybind = "ctrl+shift+v";
        buffer = 100;
      };
      keyBindings = {
        choose = "enter";
        clearSelected = "S";
        down = "down,j";
        end = "end,G";
        filter = "/";
        forceQuit = "Q";
        home = "home";
        more = "?";
        nextPage = "right,l";
        prevPage = "left,h";
        preview = "space";
        quit = "esc,q";
        remove = "backspace";
        selectDown = "shift+down";
        selectSingle = "s";
        selectUp = "shift+up";
        togglePin = "p";
        togglePinned = "tab";
        up = "up,k";
        yankFilter = "ctrl+s";
      };
      imageDisplay = {
        type = "kitty";
        scaleX = 15;
        scaleY = 15;
        heightCut = 2;
      };
    };
  };
}
