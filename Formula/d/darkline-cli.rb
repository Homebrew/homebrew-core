class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.7.6.tar.gz"
  sha256 "327ebaa9484c0dd85ca27cbafefda83899e1409aaf35cfa1c312c836e59d0030"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6488314ba272902dcd3a46702eb302f31c854d8dc3f24a790d91ece818e236d5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8753c6568f125b658006a78b74eac82dd2d23357b06379360d5b2f8b69f33646"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ddc16b265e0fd9762b64082ef78070a5a10fd2f7d795d8d7db9aa720841a502b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "857712011c45bf2a438c13a542d4c91f184431274ca2f90b5a9078f3c8e078a6"
    sha256 cellar: :any,                 arm64_linux:       "8590c2562712971158727f2bf7ef342f8d0e8349c2eec1c303124983eeb9c58d"
    sha256 cellar: :any,                 x86_64_linux:      "c8e7b3e1c8339212034dc18df13ec0388868ff6b65255d43543aad0473a70986"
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
