class Nmail < Formula
  desc "Terminal-based email client for Linux and macOS"
  homepage "https://github.com/d99kris/nmail"
  url "https://github.com/d99kris/nmail/archive/refs/tags/v5.19.2.tar.gz"
  sha256 "fe1a8b7ea46552541b85e5c756060bab9ac3bbb3204cc1e5d585f342f3b30356"
  license "MIT"
  head "https://github.com/d99kris/nmail.git", branch: "master"

  bottle do
    manifest_sha256 "de102c2a06d0b00573773de997efbb7432d98751a9a1bf6ac844d00e95b5d43e"
    sha256 cellar: :any, arm64_golden_gate: "5e5c0ff6f508043c365117e01374d0cb8e0f07dba24b921946355978b195319e"
    sha256 cellar: :any, arm64_tahoe:       "c599abf290b4bfabf74490a04f805ddc68b140ebd7491f81158065c72d89dbe8"
    sha256 cellar: :any, arm64_sequoia:     "8844ad07aff99ef8889b4c591f4a5fa71a8696942f416fb2d657589cd6c2ebe2"
    sha256 cellar: :any, arm64_linux:       "09a6496e10e4d37bad94a8e42c5d03d8defa2492eee2b2824ff2bc4c063f882a"
    sha256 cellar: :any, x86_64_linux:      "6e5658879a2d9f6d4456304b0d17fd5a3f81f113b6e635129eb45d57c8dce44d"
  end

  depends_on "cmake" => :build
  depends_on "libmagic"
  depends_on "ncurses"
  depends_on "openssl@4"
  depends_on "xapian"

  uses_from_macos "curl"
  uses_from_macos "cyrus-sasl"
  uses_from_macos "expat"
  uses_from_macos "sqlite"

  on_linux do
    depends_on "libuuid"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = []
    # Workaround to use uuid from Xcode CLT
    args << "-DLIBUUID_LIBRARIES=System" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/".nmail/main.conf").write "user = test"
    output = shell_output("#{bin}/nmail --confdir #{testpath}/.nmail 2>&1", 1)
    assert_match "error: imaphost not specified in config file", output

    assert_match version.to_s, shell_output("#{bin}/nmail --version")
  end
end
