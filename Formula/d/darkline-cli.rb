class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.5.7.tar.gz"
  sha256 "35b22d1945e709cee278a09b7a009c0e129d47a555a6f87a6114b3f442d8f816"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "561a309a1a944d229bbf479602e838b40242aa9c658f6f5df436d81f9e459596"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "28631cf27451acc674eb63758f821fe77100517cbdedf8139fc30952149c275a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9909a30b81991f2c9e32929eadb16108ad444f3c7fe925ef56d07d7f626d54c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e30fa9c1858593f5b05f6dd11eccf67c309c60599e50b3e916bdf98fb5376a4c"
    sha256 cellar: :any,                 arm64_linux:       "371ce99e2f8230996e7aa1fcdb971981025314a8c49bb7e47bd9acdaaf45f5eb"
    sha256 cellar: :any,                 x86_64_linux:      "73f0efd7d2bdbb0b0ebb04013f4ede76b572f377fbb3c3b379f79d2f25ed2aed"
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
