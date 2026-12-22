class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.5.2.tar.gz"
  sha256 "0bab56333575dbee8fe61d54382a49ae0226d4de2dc3a73ffaa1a4b1f5c9a2cc"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ba7ca5f2ff046e6daa3682a3cc300136bc59f5c6d5927f080c2608b795f4ef0c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "889a5a7d220c2e0822e3a98ed9d5dd1286a66e7c759ec479d84c2ebc8abe6923"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a4b457351736bed84ae11d2f1ec9c992387956d808873400c1cf39566592277d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "db5a630b034a4ca4f5bef70c257a88ebbe8e86aa0996419cd40cb2c911d09bd4"
    sha256 cellar: :any,                 arm64_linux:       "c707166869964019e95a6dcad7fe3acfccc56c118eb9d63794e89c4997a2007a"
    sha256 cellar: :any,                 x86_64_linux:      "21aa7dd7fd21917cdcf2ec15ff92f959d3e97f1c62ea46e0c6bbd46672d1672b"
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
