class Carla < Formula
  desc "Audio plugin host supporting LADSPA, LV2, VST2/3, SF2 and more"
  homepage "https://kx.studio/Applications:Carla"
  license "GPL-2.0-or-later"
  revision 2

  stable do
    url "https://github.com/falkTX/Carla/archive/refs/tags/v2.5.10.tar.gz"
    sha256 "ae2835b12081f7271a6b0b25d34b87d36b022c40370028ca4a10f90fcedfa661"

    # TODO: Use `pyqt` and `qt` from HEAD in 2.6.0
    depends_on "pyqt@5" => :no_linkage
    depends_on "qt@5"
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "d0f22fd930c1a55427c09290d0d294e1774b3988423d0cd8e8473bc40bd1e32a"
    sha256 cellar: :any, arm64_golden_gate: "203eca7436ac5e6749c38c6ddc74e9abe3eb0b003428580b02275d65b451316e"
    sha256 cellar: :any, arm64_tahoe:       "2786417815729e042c77c1d830b7c3d021b7eb39b38da809340e481d8738b537"
    sha256 cellar: :any, arm64_sequoia:     "496356f2feb6523dbae1942d004940a58f97133a88f729f52725ef91948b9100"
    sha256 cellar: :any, arm64_linux:       "bfe9614a17eba7b173cffe9d729d9ba44b8f81575960e0279f9c689165fc0b47"
    sha256 cellar: :any, x86_64_linux:      "66e8a5971d5cb20a73744c066c81e93fbd4496c1395f887b6956bc0baf62f1be"
  end

  head do
    url "https://github.com/falkTX/Carla.git", branch: "main"

    depends_on "pyqt" => :no_linkage
    depends_on "qtbase"
    depends_on "qtsvg"
  end

  # Can undeprecate if new release with Qt 6 support is available.
  deprecate! date: "2026-05-19", because: "needs end-of-life Qt 5"
  disable! date: "2027-05-19", because: "needs end-of-life Qt 5"

  depends_on "pkgconf" => :build

  depends_on "fluid-synth"
  depends_on "liblo"
  depends_on "libmagic"
  depends_on "libsndfile"
  depends_on "python@3.15" => :no_linkage

  on_linux do
    depends_on "alsa-lib"
    depends_on "freetype"
    depends_on "libglvnd"
    depends_on "libx11"
    depends_on "pulseaudio"
    depends_on "sdl2-compat"
  end

  deny_network_access!

  def install
    # Workaround for https://github.com/falkTX/Carla/issues/1926
    if build.stable? && OS.mac? && MacOS.version >= :sequoia
      odie "Remove deployment target!" if version >= "2.6"
      ENV["MACOSX_DEPLOYMENT_TARGET"] = "14.0"
    end

    system "make"
    system "make", "install", "PREFIX=#{prefix}"

    inreplace bin/"carla", "PYTHON=$(which python3 2>/dev/null)",
                           "PYTHON=#{python3}"
  end

  test do
    system bin/"carla", "--version"
    system lib/"carla/carla-discovery-native", "internal", ":all"
  end
end
