class OpenOcd < Formula
  desc "On-chip debugging, in-system programming and boundary-scan testing"
  homepage "https://openocd.org/"
  url "https://downloads.sourceforge.net/project/openocd/openocd/0.12.0/openocd-0.12.0.tar.bz2"
  sha256 "af254788be98861f2bd9103fe6e60a774ec96a8c374744eef9197f6043075afa"
  license "GPL-2.0-or-later"
  revision 1

  livecheck do
    url :stable
    regex(%r{url=.*?/openocd[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "e4f629882e50e90bbe6d84ab92ce7fcd031fab09e27de2eec7d913b928dd93b3"
    sha256 arm64_golden_gate: "dfe199d8c836ec42c9e880813b93fe18d4112ec02e0cf88d436ecf6b45d1e375"
    sha256 arm64_tahoe:       "af58401df37e165212644a5e597bec08d20c8e0672f9da6eea3568807dd0cd77"
    sha256 arm64_sequoia:     "ff00bd68a8c415de6c8952bb58c086f56f8c906c7bbcefec145c188ded3cc672"
    sha256 arm64_linux:       "cb51a6648c2f2bdaff9d66e9d63178ccf4ba5332cd8bed5f3ef56d738e114601"
    sha256 x86_64_linux:      "ffa6a07bc7c97f6da49f8f4a79f84369be4bb603ed5fab08e5ddc23c928e0384"
  end

  head do
    url "https://github.com/openocd-org/openocd.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
    depends_on "texinfo" => :build
    depends_on "jimtcl"
  end

  depends_on "pkgconf" => :build
  depends_on "capstone"
  depends_on "hidapi"
  depends_on "libftdi"
  depends_on "libusb"

  deny_network_access!

  def install
    ENV["CCACHE"] = "none"

    system "./bootstrap", "nosubmodule" if build.head?
    system "./configure", "--enable-buspirate",
                          "--enable-stlink",
                          "--enable-dummy",
                          "--enable-jtag_vpi",
                          "--enable-remote-bitbang",
                          *std_configure_args
    system "make", "install"
  end

  test do
    # Parse bundled interface/target configs with the dummy adapter and query
    # the resulting setup, shutting down before `init` touches any hardware.
    output = shell_output("#{bin}/openocd -s #{pkgshare}/scripts " \
                          "-f interface/dummy.cfg -f target/stm32f1x.cfg " \
                          "-c 'echo \"targets: [target names]\"' " \
                          "-c 'echo \"flash: [flash list]\"' " \
                          "-c 'echo \"answer [expr {6*7}]\"' " \
                          "-c shutdown 2>&1")
    assert_match "targets: stm32f1x.cpu", output
    assert_match "stm32f1x.flash", output
    assert_match "answer 42", output
    assert_match "shutdown command invoked", output
  end
end
