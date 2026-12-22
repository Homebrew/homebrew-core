class Maki < Formula
  desc "Efficient AI coding agent extendable by neovim-like Lua plugins"
  homepage "https://maki.sh"
  url "https://github.com/tontinton/maki/archive/refs/tags/v0.8.2.tar.gz"
  sha256 "adeee5b8ce4ef9f64fdc04285c05520d7a9e90a22257a9f8b78df2c886b25165"
  license "MIT"
  head "https://github.com/tontinton/maki.git", branch: "main"

  bottle do
    manifest_sha256 "a3ecc88d9cb155782b21ba506dddcd9a47ec07631af05915a8057654e0ae77b5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bcb47e2a28bdbbfc60215f9868dea1398f7c679fc5e1837365943a8497ad39b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d73017032ca47afa032ab4e5961a5eba19b8c06b5905b5dcb65ee831edfdfe79"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c16d9dff0a0e77a3f06b3366312a95f0eee02fb35f2275a7e529a25855a459ec"
    sha256 cellar: :any,                 arm64_linux:       "b5f9e6bb3fc4fe74273885ccfa450ae334e17b1885d747cfdb09080b0a8555ea"
    sha256 cellar: :any,                 x86_64_linux:      "dbb0e8693c15a68426e8e5577e7c4abe63fa789a0c05d187511461eb407576da"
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
