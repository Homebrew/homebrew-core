class Obscura < Formula
  desc "Headless browser for AI agents and web scraping"
  homepage "https://obscura.sh"
  url "https://github.com/h4ckf0r0day/obscura/archive/refs/tags/v0.2.8.tar.gz"
  sha256 "aa75a0cfd0336fb790faa074b5c971c6975e987a477f3aeb75c2226e6fa9ddca"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "dd05fcbb6c536e423fc95791d8aedb1f822e09665237c6b9ef2d87412b1cb96a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de97252d41c835f9f9121513b6370e0e053f7019b6955502680aa1332422a525"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2ca33c33ed5c47518b6eedf7a602815b489714faea3e4c23478e213fe27a10aa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "df672b70e6dbf8b2f59a1355da1e7be655943cb6369887de7faf145ddb7d89c9"
    sha256 cellar: :any,                 arm64_linux:       "f4393397eaff888361b93a25bf36ebf47bf82295e795868f35d9c6fd627e8754"
    sha256 cellar: :any,                 x86_64_linux:      "343b5af3449639abf1865f0cca17dca0d24ea92bd9aea1fb8a5714ea4f5d9a42"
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
