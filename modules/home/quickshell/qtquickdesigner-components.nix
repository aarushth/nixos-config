{ qt6, fetchFromGitHub }:
qt6.qtModule {
	pname = "qtquickdesigner-components";
	version = "0-unstable-2026-04-10";

	src = fetchFromGitHub {
		owner = "qt-labs";
		repo = "qtquickdesigner-components";
		rev = "227950231590b06a956e4a13102fb6a509403aec";
		hash = "sha256-wKbTaZMq7WrQzi2jmF+4Nh3eqs22NjVaIBJduxBdacc=";
	};

	propagatedBuildInputs = [
		qt6.qtbase
		qt6.qtdeclarative
		qt6.qtshadertools
	];
}
