class Weave < Formula
  desc "Entity-level semantic merge driver for Git using tree-sitter"
  homepage "https://ataraxy-labs.github.io/weave/"
  url "https://github.com/Ataraxy-Labs/weave/archive/refs/tags/v0.7.1.tar.gz"
  sha256 "2c3c913b1b2ae8c2c90ec152211a5818828714f142436c32df6b21391ad9cc35"
  license any_of: ["MIT", "Apache-2.0"]
  revision 1
  head "https://github.com/Ataraxy-Labs/weave.git", branch: "main"

  bottle do
    manifest_sha256 "2259edf0f41acb5e699178d95b468e2dd88b2f1baa1b23a931b07bae03d14c4d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "204bcd2a85a8c822ab1006ff392262847b186f771282364a162c3fa0ab30e362"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4b019e24d193018179f28d3307586b24707fcb9ee7d6f1a40f4711b2d27f05e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2f57f57345fe017d95c77cb523cf9bb538d266cc014b40af16bdd59419675330"
    sha256 cellar: :any,                 arm64_linux:       "a9c674fd85f3b7c78860642f11babe7f8669a9f56a844ffe02d88fe10927158e"
    sha256 cellar: :any,                 x86_64_linux:      "c1b4052d41f448989ddd291b449e498f0fb2f5b1bd2351e370eed86bc70ea148"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "texlive", because: "both install a `weave` binary"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/weave-cli")
    system "cargo", "install", *std_cargo_args(path: "crates/weave-driver")
    system "cargo", "install", *std_cargo_args(path: "crates/weave-mcp")
  end

  test do
    (testpath/"hello.py").write <<~PYTHON
      def greet():
          print("hello")

      def farewell():
          print("bye")
    PYTHON
    system "git", "init", testpath
    system "git", "-C", testpath, "add", "."
    system "git", "-C", testpath, "commit", "-m", "init"

    output = shell_output("#{bin}/weave setup 2>&1")
    assert_match "weave", output.downcase
  end
end
