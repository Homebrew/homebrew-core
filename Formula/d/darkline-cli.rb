class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.7.10.tar.gz"
  sha256 "b447b828c1f05525b2d8930d4f73b83a094c0857349e057f63846f70050456b5"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "420c85e14fc2d8b3ffe3e4c69dfb7a60dbda363fd7a243570d9e1c2260c6022b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e66134d59db59980517f8f1c8f44722fd83ad34ebb3d0f6610408396e06e1123"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cd12a7dfa8b4cc242dfb12f974d4c9fefad98c90eff9a4d983da3b34438cf65d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ce6aeb9a71a131ca480d4f230681f244812db558bbbd268e3a829af7b755e5d1"
    sha256 cellar: :any,                 arm64_linux:       "52042f85c4f8777cdb5ccd3e35f6a2a7ca2e9f15d0d613bcef11d2340711558b"
    sha256 cellar: :any,                 x86_64_linux:      "b49c6ec3f5debd7e4ff1309ae433439aca4397810a2b944f38e466ac68f49673"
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
