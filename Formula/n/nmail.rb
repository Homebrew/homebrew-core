class Nmail < Formula
  desc "Terminal-based email client for Linux and macOS"
  homepage "https://github.com/d99kris/nmail"
  url "https://github.com/d99kris/nmail/archive/refs/tags/v5.18.25.tar.gz"
  sha256 "178b9fbc134778fb233871d79a2e4891437a8cb9ba902b309b534e5e57d16b9b"
  license "MIT"
  head "https://github.com/d99kris/nmail.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "b64701263700ad83fe58087c20bf3b5d3bcacd0886129b6eac9e0b7d6db67907"
    sha256 cellar: :any, arm64_golden_gate: "68ce1c40659d7e96d2841ffebaf6f3431b8efcf83ec7de5c157647e3c6ca1fdc"
    sha256 cellar: :any, arm64_tahoe:       "9bbae769a3446acbba99f165900d88708e5474aa4167f6507f03d369239fb361"
    sha256 cellar: :any, arm64_sequoia:     "67e0a7724a467aa4cc452c27937cb5fa7736f93dde19d8c4be218b0b9bf09915"
    sha256 cellar: :any, arm64_linux:       "f9b66f5f0762f44fd7ea676987f1c5719dafc7899ea68551270661d77a228898"
    sha256 cellar: :any, x86_64_linux:      "cce1df0528ccf8f7443e7cdeeef9de7cb66ecf1df18bcf4dc2e2b744f188d7cb"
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
