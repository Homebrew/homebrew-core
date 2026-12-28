class Obscura < Formula
  desc "Headless browser for AI agents and web scraping"
  homepage "https://obscura.sh"
  url "https://github.com/h4ckf0r0day/obscura/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "4747ea48e31bfe3d045de710065159452225a414efbe340a7fcdc32719b3bf65"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d0d5c48cb4a27bfcfdb90d57d57d35c9866f520aa81bd3ef5eae4e49c30e0ea3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "37f2944cbb43a6962e9e1730c4987ad7a26e835d6a9d8fcce4479bbe512cfcfa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b4651b4375c95633f882e2729fc479be8c80545bd26365a18be5490753d41863"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ece04b7956a7111c25adbf52e56e8b0ff632e0dd9e7229feeed3312152432f5b"
    sha256 cellar: :any,                 arm64_linux:       "609cb4de80a384323c1122d67e5ba70bed9dabaebc884b6b7b0c32b890a498c7"
    sha256 cellar: :any,                 x86_64_linux:      "7aaca9d7c6deae929e34d877ffecbbc61316c5f3e96e4e8f20e3c87f27cfdd38"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/obscura-cli", features: "render")
  end

  test do
    output = shell_output(
      "#{bin}/obscura fetch 'data:text/html,<title>Homebrew Test</title>' --eval 'document.title'",
    )
    assert_equal "Homebrew Test\n", output

    assert_equal "rgb(255, 0, 0)\n", shell_output(
      %Q(#{bin}/obscura fetch 'data:text/html,<style>p{color:red}</style><p>x' \
      --eval 'getComputedStyle(document.querySelector("p")).color'),
    )

    # obscura blocks fetches to loopback/private addresses by default (SSRF protection)
    blocked = shell_output("#{bin}/obscura fetch http://127.0.0.1:1/ 2>&1", 1)
    assert_match "private/internal IP address", blocked
  end
end
