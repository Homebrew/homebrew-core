class Maki < Formula
  desc "Efficient AI coding agent extendable by neovim-like Lua plugins"
  homepage "https://maki.sh"
  url "https://github.com/tontinton/maki/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "f052db82b4cc1673324631eae0a618cdf42ee7b2faf66a1c51a525da51fa6253"
  license "MIT"
  head "https://github.com/tontinton/maki.git", branch: "main"

  bottle do
    manifest_sha256 "afdd4c3242d5b72de23b4fb2c944509461bd9525473360d5a2e127edd90eb0f7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "616508d1c182715f9055594ff8a9b3ecefbc6f2ee5d41018221653f7d9a06b1f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "427e17d20436522dd86568112d80332ed31a13579aa8c31f2456c27474cf283e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2712bac85176745a88bf229f6b602a05a2749ae61d39c6f21c9af38c49371e80"
    sha256 cellar: :any,                 arm64_linux:       "d931759a3f5db271be4bbd865be65f728c949e64474cb75a569fbde5aea8083c"
    sha256 cellar: :any,                 x86_64_linux:      "1827751c92abdcd6c7aedc3c4c7ba9493255cad41f2ea052730ad6869a32c9d8"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/maki --version")

    (testpath/"test.rs").write <<~RUST
      fn greet(name: &str) -> String {
          format!("hi {name}")
      }
    RUST
    assert_match "greet(name: &str) -> String [1-3]", shell_output("#{bin}/maki index test.rs")
  end
end
