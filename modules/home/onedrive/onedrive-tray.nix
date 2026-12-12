{ lib, stdenv, fetchFromGitHub, libsForQt5 }:
stdenv.mkDerivation {
	pname = "onedrive-tray";
	version = "0-unstable-2026-12-07";

	src = fetchFromGitHub {
		owner = "DanielBorgesOliveira";
		repo = "onedrive_tray";
		rev = "b5aa5f6a1e9a2055285171590a91f2a321dc2b26";
		hash = "sha256-mQxFtE+tSSfJTLXPSvoBO98DZd5dutd+me1evT0pPvo=";
	};

	# Qt 5 only: uses QLibraryInfo::location, which Qt 6 removed.
	nativeBuildInputs = [ libsForQt5.qmake libsForQt5.wrapQtAppsHook ];
	buildInputs = [ libsForQt5.qtbase ];

	# The .pro installs to /usr/local; do it by hand. Translations are looked
	# up next to the binary (applicationDirPath), so they go in bin/ too.
	installPhase = ''
		runHook preInstall
		install -Dm755 onedrive_tray -t $out/bin
		install -Dm644 *.qm -t $out/bin
		runHook postInstall
	'';

	meta = {
		description = "System tray icon for the abraunegg OneDrive client";
		homepage = "https://github.com/DanielBorgesOliveira/onedrive_tray";
		license = lib.licenses.gpl3Only;
		platforms = lib.platforms.linux;
		mainProgram = "onedrive_tray";
	};
}
