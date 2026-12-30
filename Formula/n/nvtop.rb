class Nvtop < Formula
  desc "Interactive GPU process monitor"
  homepage "https://github.com/Syllo/nvtop"
  url "https://github.com/Syllo/nvtop/archive/refs/tags/4.1.0.tar.gz"
  sha256 "22e935192aefc14bac6ddd7ab618fa0a91e99bb7d87071a55983d417cf977a14"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "0f58bfa95e3424cbbbe6c3f64d98754111adcaf6534593d80bd6279ef1d5f77a"
    sha256 cellar: :any, arm64_golden_gate: "68c2d71289071010e356b28549522e29a3450b887e77909a1387f7581ddc8cfe"
    sha256 cellar: :any, arm64_tahoe:       "df6ae68feb405c2be0e67d117b8483be2fab07a718b2e30f3478000f7f8a49b4"
    sha256 cellar: :any, arm64_sequoia:     "11b62838733ba86c3dd2621e83eb445eb07aa069d7f07d351e2dce5cb6eb10ed"
    sha256 cellar: :any, arm64_linux:       "a64f06be8083ee6c872aec958da6bb7fce74adbae966af7d8acd11b1d2d8353c"
    sha256 cellar: :any, x86_64_linux:      "5d5efc5add8fc1901acb8ad97858c17ba1de2f606f689f4670356eca49441ce4"
  end

  depends_on "cmake" => :build
  uses_from_macos "ncurses"

  on_linux do
    depends_on "libdrm"
    depends_on "systemd"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # nvtop is a TUI application
    assert_match version.to_s, shell_output("#{bin}/nvtop --version")
  end
end
