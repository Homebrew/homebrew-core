class Wavemon < Formula
  desc "Ncurses-based monitoring application for wireless network devices on Linux"
  homepage "https://github.com/uoaerg/wavemon"
  url "https://github.com/uoaerg/wavemon/archive/refs/tags/v0.9.8.tar.gz"
  sha256 "d5b59396d899b48ff0c27f11b8a2ca8158c379b156b545a40524eb490cc4bdb5"
  license all_of: ["GPL-3.0-or-later", "ISC"]

  bottle do
    manifest_sha256 "de7d5669a2803a08aea643aa4ea5625ea2f29681d445ef02feb81646a7042174"
    sha256 cellar: :any, arm64_linux:  "6e4fe89bfb589d562c4a6848b874d93923af9e4d2c43006c8655dc6a227ea5e3"
    sha256 cellar: :any, x86_64_linux: "af44686f9f2fb42d0c95b72474961ca2506cc49823071d0f804155e10251bddb"
  end

  depends_on "pkgconf" => :build
  depends_on "libnl"
  depends_on :linux
  depends_on "ncurses"

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    # homebrew's linux runners don't have wifi kernel module
    assert_match "wavemon: option requires an argument -- 'i'", shell_output("#{bin}/wavemon -i 2>&1", 1)
  end
end
