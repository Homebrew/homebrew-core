class Utimer < Formula
  desc "Multifunction timer tool"
  homepage "https://launchpad.net/utimer"
  url "https://launchpad.net/utimer/0.4/0.4/+download/utimer-0.4.tar.gz"
  sha256 "07a9d28e15155a10b7e6b22af05c84c878d95be782b6b0afaadec2f7884aa0f7"
  license "GPL-3.0-or-later"
  revision 1

  livecheck do
    skip "No longer developed or maintained"
  end

  bottle do
    rebuild 1
    manifest_sha256 "92595179ef918172bd0816cd77bbb621d5c90cbaafe4ca8b4da116f80ac76879"
    sha256 cellar: :any, arm64_golden_gate: "7175bf1273d81e2fc1d812941ee6aefba481b76dcc612fd0e5492ee537a903c7"
    sha256 cellar: :any, arm64_tahoe:       "c94d6e3c27b5d5b4e6618fe461c3232f6244f4d9b4e5a4f2735e816d2841c0ba"
    sha256 cellar: :any, arm64_sequoia:     "94e5121e608133dc4e937df0e1ccf6385bc4abf0d3506cc62e4fd922d61786e1"
    sha256 cellar: :any, arm64_linux:       "96dcb52d93875863a30bd04f2703c64559cda45851f82190b9b188784387f679"
    sha256 cellar: :any, x86_64_linux:      "2b00d9538512be60ae83a5726ab5b1ff2d5cb559d82ca8cb69a6e8a029dc76b5"
  end

  depends_on "gettext" => :build
  depends_on "intltool" => :build
  depends_on "pkgconf" => :build
  depends_on "glib"

  uses_from_macos "perl" => :build

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "perl-xml-parser" => :build
  end

  deny_network_access!

  def install
    # Work around /usr/bin/ld: timer.o:(.bss+0x0): multiple definition of `ut_config'
    ENV.append_to_cflags "-fcommon" if OS.linux?
    # Fix compile with newer Clang. Project is no longer maintained so cannot be fixed upstream.
    ENV.append_to_cflags "-Wno-implicit-function-declaration" if DevelopmentTools.clang_build_version >= 1403

    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    assert_match "Elapsed Time:", shell_output("#{bin}/utimer -t 0ms")
  end
end
