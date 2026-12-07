class Superseedr < Formula
  desc "BitTorrent Client in your Terminal"
  homepage "https://github.com/Jagalite/superseedr"
  url "https://github.com/Jagalite/superseedr/archive/refs/tags/v1.0.18.tar.gz"
  sha256 "688bb9ffe87b3cfcd7f5a6769ac4d2d175cff8c3011f4d36e50d9b48b89092a7"
  license "GPL-3.0-or-later"
  head "https://github.com/Jagalite/superseedr.git", branch: "main"

  bottle do
    manifest_sha256 "aaa17741aadac84ae3149d1ed616aa2494dfbc5f7d8f0886a1aced36284583c9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f95fe51e49ec078853f94e8de051612a086fe6682bb81f64913e40307404ff41"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4937b3161a43fc679cfc37f6e2e5446faff38edd5029eeab316115fcdf222dc1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f3d4a4b54d7fa153dfeb2be9a551bc27f394942669c8edc67aa9c9bcdfd50f94"
    sha256 cellar: :any,                 arm64_linux:       "2125be40c91d67dec104e20739663576d78984ba5e96c2936ce66c961e60018a"
    sha256 cellar: :any,                 x86_64_linux:      "b69387c5b989599e104c98a5d778904f5286e75b0e40a71a035309f671955890"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # superseedr is a TUI application
    assert_match version.to_s, shell_output("#{bin}/superseedr --version")
  end
end
