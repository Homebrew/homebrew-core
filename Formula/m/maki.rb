class Maki < Formula
  desc "Efficient AI coding agent extendable by neovim-like Lua plugins"
  homepage "https://maki.sh"
  url "https://github.com/tontinton/maki/archive/refs/tags/v0.8.3.tar.gz"
  sha256 "18520424ecab001ae64e5adc301f76da20561f800b47146d88fffc726537d546"
  license "MIT"
  head "https://github.com/tontinton/maki.git", branch: "main"

  bottle do
    manifest_sha256 "bce7c1a8c94042dbb08e360ae02f5b4f586c1a4b27e32f1c0dee6391f92e5f46"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1a731766c5649d95cd21500d93f96757d449acdddb43da9f661ec2fc35a1cc0f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "80439f73e3a93405ceee9776b8adb9485e43e372900259b51aafaa67e0a63343"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "551741a425d4cc9af71e657c1ecf5e1a49e53ef7fe25af22a8bb707ad61bc988"
    sha256 cellar: :any,                 arm64_linux:       "7bab290e51d35dfbeaee51f6cbe815e4930ae552350a82c403c9dd40fa3cddf6"
    sha256 cellar: :any,                 x86_64_linux:      "10b45e61cd4c6c5b28bb7f3516c594aecca8e66140dbfb669ecd96d6a104174e"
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
