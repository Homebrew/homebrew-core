class SevenKingdomsAmbition < Formula
  desc "Real-time strategy game, based on 7K:AA by Trevor Chan of Enlight Software"
  homepage "https://sourceforge.net/projects/seven-kingdoms-ambition/"
  url "https://downloads.sourceforge.net/seven-kingdoms-ambition/v3.2.16/seven-kingdoms-ambition-code-v3.2.16.zip"
  sha256 "b3988f28591b4b186597b66bafb6bd38f35fa18a8d3b10b0e447bcb1a342fe83"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(%r{url=.*/v?(\d+(?:\.\d+)+)/seven-kingdoms-ambition-code-v?\1\.z}i)
  end

  depends_on "autoconf" => :build
  depends_on "autoconf-archive" => :build
  depends_on "automake" => :build
  depends_on "gettext" => :build
  depends_on "pkgconf" => :build

  depends_on "boost"
  depends_on "sdl2-compat"

  on_macos do
    on_intel do
      depends_on "gcc@14" => :build
    end

    depends_on "gettext"
  end

  on_linux do
    depends_on "gcc@14" => :build

    depends_on "openal-soft"
  end

  # Multiplayer support requires -mfpmath=387. Otherwise it is automatically
  # disabled, which also disables `enet` and `curl` usage.
  on_intel do
    depends_on "enet"

    # FIXME: `uses_from_macos` is not allowed in `on_intel` block
    on_linux do
      depends_on "curl"
    end

    fails_with :clang do
      cause "needs support for -mfpmath=387"
    end
  end

  deny_network_access!

  def install
    if OS.linux? || Hardware::CPU.intel?
      gcc = formula_opt_bin("gcc@14")
      ENV["CC"] = gcc/"gcc-14"
      ENV["CXX"] = gcc/"g++-14"
    end

    if OS.mac?
      gettext = Formula["gettext"]
      ENV.append "CPPFLAGS", "-I#{gettext.opt_include}"
      ENV.append "LDFLAGS", "-L#{gettext.opt_lib}"
      ENV.append "PKG_CONFIG_PATH", "#{gettext.opt_lib}/pkgconfig"
    end

    args = ["--disable-silent-rules"]
    args += ["--disable-curl", "--disable-enet", "--disable-multiplayer"] unless Hardware::CPU.intel?

    system "autoreconf", "--verbose", "--install"
    system "./configure", *args, *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    pid = spawn bin/"7k-ambition", "-win", "-demo"
    sleep 10
    system "kill", "-9", pid
  end
end
