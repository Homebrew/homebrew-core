class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.5.8.tar.gz"
  sha256 "a816aaa1d260d454a2bff28e75cbefb167bb951279a9b63ae2ea77ac6f64c5b7"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7ab1caaecb60e9c5019097348708a58f311853d05b277198053f8029b6ba701d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ec49a0007cf0b8f8eea264a2cd6f69870112da19a587f03930cc1e79cdf14ab4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9edef876a39062b30472dae72d59eea6802b06e796c6c8a60a4c88896873d604"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4288c6b4358cbe433ce661bd4924021893384196278a207109f66ef38866652a"
    sha256 cellar: :any,                 arm64_linux:       "d5e447fe632b56266527a5899b85da2b3e4510f63db0ec6c3303ae00251c4878"
    sha256 cellar: :any,                 x86_64_linux:      "483917f8e1bc17b62b33bb86109d034aec142275d5cab7c994e3f73f545fc1c2"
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
