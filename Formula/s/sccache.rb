class Sccache < Formula
  desc "Used as a compiler wrapper and avoids compilation when possible"
  homepage "https://github.com/mozilla/sccache"
  url "https://github.com/mozilla/sccache/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "a4c1584c65c705f4b574f05a401a5a4321e95b5e40ad690f48ca489a41f85458"
  license "Apache-2.0"
  head "https://github.com/mozilla/sccache.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "aad23c8e234355bcfa91d1b2dc02eafe924c554f7235509269f9be31ce6a39ff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5a74ebd9fc0e3d6642b5f41b8b5eec662e922f1e29ebde5a124572a2a9ccc006"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3e8b31b44596d46c82bd22a2e970448d72c817a089d3bd4faaa69404afe80d46"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d3c6992ee582ad6bd19c8b7d644e2d2e97f51ed1a36edf396487f1e0fb675d9c"
    sha256 cellar: :any,                 arm64_linux:       "4369c5f3359bce9d9c73d61257dfa606ea15829cdb9f88e91e24a3233d556834"
    sha256 cellar: :any,                 x86_64_linux:      "7c3bfecd52f70177ac3b2ab5c9e846edfa3b7b674a201073c2c3230f7f194d9a"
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
