class Obscura < Formula
  desc "Headless browser for AI agents and web scraping"
  homepage "https://obscura.sh"
  url "https://github.com/h4ckf0r0day/obscura/archive/refs/tags/v0.2.9.tar.gz"
  sha256 "f822b65002a5633bffd06f9668440017867f36c59c215943b27f9bab4a365af4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "5d199518b7d0a8b3abea514821e767fa081d0319910a56d6ec3b8d5939d8eaad"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2fe468036b84fc1a3e60db6f7e7e4231a35a12a94dd0486a22dfca55000fa562"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f21946ae980a71850622fe7af8e708c2d8eae2e32dcd9d32c5c3dd6f48e19432"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "00d94ff1f092ccd503b91567cf880d03fe7f802699a56c2e2220d643425a9383"
    sha256 cellar: :any,                 arm64_linux:       "8244d61148b69162b0c3d54fd42f0af543bbbfbc4308dc0b1a50d8170ff16648"
    sha256 cellar: :any,                 x86_64_linux:      "20284a39207d8242034bc0e3b1c020662fac0f00ef810e8a1d98b66dac56e839"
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
