class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "232940bdb78f5f65acdbcb2155887b6077000fca75fe2f92ec309fdf16064256"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b68349dfe423f37e32dd2612a44047fe02a7be4eaeedf83aed1b45dd09966d0b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3fdf03404b655381f7a2473ba16b2fcdb102f43ce9118cb4673694ebe4c5458e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d2e4bf8036b6154edcebcff5925b14895daaf285e3a579dfe5bb4fcdd9f34a90"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fbd1e577e98d09da62a32b0fd738f793bd79bac84315ce5f31ff89a4d6509100"
    sha256 cellar: :any,                 arm64_linux:       "67e93e5b2a32bb8ee6df33ade8877215193a7a2f5d537feb1392f7d4f3ec1ac2"
    sha256 cellar: :any,                 x86_64_linux:      "1e149f09c072e5ea85f9cd619d0889c9a6e9fc25a24969241439dfb4c2869fcb"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "apps/cli/Cargo.toml"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/cli")
  end

  def caveats
    on_macos do
      <<~EOS
        Only the `darkline` CLI is installed. For Darkline.app:
          brew install --cask darkline
      EOS
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/darkline --version")

    system bin/"darkline", "create", "-o", testpath/"sample.pdf"
    assert_path_exists testpath/"sample.pdf"
    info = JSON.parse(shell_output("#{bin}/darkline info --json #{testpath}/sample.pdf"))
    assert_equal 1, info["page_count"]
  end
end
