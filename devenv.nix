{ pkgs, lib, ... }:

{
  packages = [
    pkgs.quickshell
    pkgs.qt6.qtdeclarative
  ];

  env.QML_IMPORT_PATH = lib.makeSearchPath "lib/qt-6/qml" [
    pkgs.qt6.qtdeclarative
    pkgs.quickshell
  ];
}
