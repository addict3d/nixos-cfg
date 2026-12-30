{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    asciinema
    asciinema-scenario

    byzanz

    entangle
    v4l-utils
    webcamoid
  ];
}

