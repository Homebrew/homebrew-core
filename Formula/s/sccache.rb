class Sccache < Formula
  desc "Used as a compiler wrapper and avoids compilation when possible"
  homepage "https://github.com/mozilla/sccache"
  url "https://github.com/mozilla/sccache/archive/refs/tags/v0.22.0.tar.gz"
  sha256 "0ae6beb0d06d5816b2057edbb16febc497c55109859a8642b8549e2422a26d6c"
  license "Apache-2.0"
  head "https://github.com/mozilla/sccache.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f49f6871c6ca328d06f35366a7245b64a89365819bc1e762b54a9248e122beb1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8de30821b99fa3c6f238ada0bd03df31011765f7211f7750c51bd0a636ba3e41"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b96b10743784b050f477a32184f084e78acd4f0a1610783a5dfd5af76321a25b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c1f52cc7eb55d60cf4d6f9410d25057c045d343e91b43e4b2e20dc8f786ed131"
    sha256 cellar: :any,                 arm64_linux:       "f942e0f71a96d5b0da23876094b86f464a7b28aafaf9c04b95d949444beb5053"
    sha256 cellar: :any,                 x86_64_linux:      "73f1a3d5909dfe104fdd25b1a3997d35ea6ca6d274b771fe781f71fb9c2676ae"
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
