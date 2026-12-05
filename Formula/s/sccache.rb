class Sccache < Formula
  desc "Used as a compiler wrapper and avoids compilation when possible"
  homepage "https://github.com/mozilla/sccache"
  url "https://github.com/mozilla/sccache/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "9c4e1b4f0da88a35b4018141d8331535b538a662027d8138b39d1f8099df7027"
  license "Apache-2.0"
  head "https://github.com/mozilla/sccache.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "286a9d2564206238d84560ba3aaa0da424d1b1ace46dc499e2d8cffcce47070e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d92be9bcd8e40763bfbb084136ca41c3a5c7895df2db2882cfeb775918fab92d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "adc6f057d117789a69d11c2499f6933022894aba921b8d740c735e2df845728a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3de147b02da621233ff502b4f6c7fbb789dedef1c186626d2fa1b4ad51de6a17"
    sha256 cellar: :any,                 arm64_linux:       "04ec011cf8d36f97727d00a5b2a6b0d78040c9cd13480abc4a6979e013df6d2f"
    sha256 cellar: :any,                 x86_64_linux:      "c950b443546442c9f8db8b12a0a50c7bcfbbb253f47f41562918a745070a8fa6"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4" # Uses Secure Transport on macOS
  end

  # `test do` block starts a local sccache server
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(features: "all")
  end

  test do
    (testpath/"hello.c").write <<~C
      #include <stdio.h>
      int main() {
        puts("Hello, world!");
        return 0;
      }
    C
    system bin/"sccache", "cc", "hello.c", "-o", "hello-c"
    assert_equal "Hello, world!", shell_output("./hello-c").chomp
  end
end
