class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.7.7.tar.gz"
  sha256 "f10113847d2fa1bbdff021bf688df0456839ae81cb2c033e5331476b78967bbe"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "317b54326cc11adf2b38b098644da5654beff9eea35f0d0060af7445ea516ddb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "76a92af6b6ffc9af70955956cc32a70ba66c44e81f1585eb2a4c2586e30083a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b5f38ca98565e5a97224c16202332662c4279020a098006007b0651f30d1b69d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f4e0cd5f0f97db0161909f366010a65743ebf62939a3598c17795e81e160f446"
    sha256 cellar: :any,                 arm64_linux:       "ec88db11fa3cd5596c537b7d036ef5ccf62b41740111c03adf4f165fdda8c572"
    sha256 cellar: :any,                 x86_64_linux:      "09645f73baab8e1d3dd3dbcdde2683a09d545eed553d537105aca27bb7591aa2"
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
