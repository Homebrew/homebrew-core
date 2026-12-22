class Nmail < Formula
  desc "Terminal-based email client for Linux and macOS"
  homepage "https://github.com/d99kris/nmail"
  url "https://github.com/d99kris/nmail/archive/refs/tags/v5.18.25.tar.gz"
  sha256 "178b9fbc134778fb233871d79a2e4891437a8cb9ba902b309b534e5e57d16b9b"
  license "MIT"
  head "https://github.com/d99kris/nmail.git", branch: "master"

  bottle do
    manifest_sha256 "220b44ff491dccbbaf0b479fdb3b0b5f2a8fe2f1883e97695be233c7293c2b32"
    sha256 cellar: :any, arm64_golden_gate: "ce978cdc424db1ac1f1e3a6cf80c247b8b39b96d8987c676bda83767229dbdba"
    sha256 cellar: :any, arm64_tahoe:       "e3467b918386a7ef759fe6674a315399f8a2314da4c2c4699021a97f6fef608b"
    sha256 cellar: :any, arm64_sequoia:     "d545e262cf1ac2b04a5aa1733e98db666157d59ca97bbd5f0edb82ae162f4979"
    sha256 cellar: :any, arm64_linux:       "ac7641af00f8ca42d8d024b2b96c7fce61c32dfa17e04e5d8f45ae30fc701f39"
    sha256 cellar: :any, x86_64_linux:      "eff3aa22aaf50253237d9684a7d34c15a3becd4fd26bab04aaaf565eb43512bb"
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
    depends_on "util-linux" # for libuuid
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
