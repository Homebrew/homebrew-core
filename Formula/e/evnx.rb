class Evnx < Formula
  desc "Comprehensive CLI tool for managing .env files"
  homepage "https://evnx.dev"
  url "https://github.com/urwithajit9/evnx/archive/refs/tags/v0.16.1.tar.gz"
  sha256 "a548b295abafff461950d647d245ba98ede2ae47e80cb2390afa2c4e1c308bf2"
  license "MIT"

  bottle do
    manifest_sha256 "c6c43871040d8890c1630c90ad8a442860448a23d301cdd6a5aa5d8eb81b598a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0a80fa1695cd66ef84ba6b48de309232c0433b7ae5c94497e59a222e653b46f4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "68d21a84d9774397211accfffb619948fc574b438f5804e4cbbd6e7e68c63557"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "18c4101afd6fb6ac81763586c5d7f896a9a1302c8c216f50c3de2762125842b9"
    sha256 cellar: :any,                 arm64_linux:       "7a586bf0e308913f5b12137ddf9f294bafa86c72e5623bdbc1e3352dd373b554"
    sha256 cellar: :any,                 x86_64_linux:      "19342253d04b76e31183cfead3eeb28d40c63dfe17fabbe30657038bdb358c48"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/evnx --version")

    system bin/"evnx", "init", "--yes"
    assert_path_exists testpath/".env"
    assert_match "All checks passed", shell_output("#{bin}/evnx validate")

    (testpath/".env.example").append_lines "API_KEY="
    assert_match "Validation failed", shell_output("#{bin}/evnx validate 2>&1", 1)
  end
end
