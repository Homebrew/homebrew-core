class Gammaray < Formula
  desc "Examine and manipulate Qt application internals at runtime"
  homepage "https://www.kdab.com/software-technologies/developer-tools/gammaray/"
  url "https://github.com/KDAB/GammaRay/releases/download/v3.5.0/gammaray-3.5.0.tar.gz"
  sha256 "d5da64e35bf6734bdb93c0f7f5405f7d29e0bafeb848cf6b228ad9cc27eff564"
  license "GPL-2.0-or-later"
  head "https://github.com/KDAB/GammaRay.git", branch: "master"

  bottle do
    manifest_sha256 "751e435be55ac047c04b122612f9c4573178063b5b3e28be4b1b73d701d76ac0"
    sha256 cellar: :any, arm64_golden_gate: "e33fe1cb84501eec0c4a7f71399a20751fe0e1f8aba2e5bdea3496269e14b066"
    sha256 cellar: :any, arm64_tahoe:       "7802554b58f52a322f4f1863cc9477f5d70a73bfb821d2ed55dc1b66220f49da"
    sha256 cellar: :any, arm64_sequoia:     "bba689ef7626220b44a2b4a7be3d3cd2d9b054fc3f54838be83a0a3a7521d041"
    sha256 cellar: :any, arm64_linux:       "8aca2f8784746d472ab682d45da5a83538ca3f0bfb109d8496f8b6572336c86d"
    sha256 cellar: :any, x86_64_linux:      "cef644ae53f09ffddaff2d266c5734a3171cb8bb6abd5021cfbdbe3d5e4786fb"
  end

  depends_on "cmake" => :build
  depends_on "graphviz"
  depends_on "qt3d"
  depends_on "qtbase"
  depends_on "qtconnectivity"
  depends_on "qtdeclarative"
  depends_on "qtpositioning"
  depends_on "qtscxml"
  depends_on "qtsvg"
  depends_on "qttools"

  on_macos do
    depends_on "qtlocation"
    depends_on "qtwebchannel"
  end

  on_system :linux, macos: :sonoma_or_newer do
    depends_on "qtwebengine"
  end

  on_linux do
    depends_on "elfutils"
    depends_on "qtwayland"
    depends_on "wayland"
  end

  deny_network_access!

  def install
    rpaths = [rpath]
    # Workaround to stop brew from complaining about missing RPATH
    rpaths << rpath(source: prefix/"plugins/gammaray-target/position")

    inreplace "CMakeLists.txt", 'set(MAN_INSTALL_DIR "man/man1")', "set(MAN_INSTALL_DIR \"#{man1}\")" if OS.mac?

    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_DISABLE_FIND_PACKAGE_Graphviz=ON",
                    "-DCMAKE_DISABLE_FIND_PACKAGE_VTK=OFF",
                    "-DGAMMARAY_INSTALL_QT_LAYOUT=ON",
                    "-DZSHAUTOCOMPLETE_INSTALL_DIR=#{zsh_completion}",
                    "-DCMAKE_INSTALL_RPATH=#{rpaths.join(";")}",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    ENV["QT_QPA_PLATFORM"] = "offscreen" if OS.linux?
    assert_match version.to_s, shell_output("#{bin}/gammaray --version")

    assert_match "successfully passed its self-test", shell_output("#{bin}/gammaray --self-test")
  end
end
