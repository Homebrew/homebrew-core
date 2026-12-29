class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.9.1.tar.gz"
  sha256 "9756a83441badc5141622bfef41613a757a4bc1ec0f2deb8b1459c2d2bc605e5"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "767c9078c039a5e7dffe2899766c177ce298f9acafb105e4071d8a7d420ea42d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a6b1e0bb2f1a633e284b029c92fc2dc957bfa7fe706085847e75c954ac49da2f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3086f942cb5ab5cd3b1e2bf1202a767a7547f6a8790b6fa8b9e24fe08a9fd9b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0132c18c26c74ee333d0459051cc78740136e6051c5dc8454c269259b200e216"
    sha256 cellar: :any,                 arm64_linux:       "05829133b676526f8f2ab41e7b9278e13261f741e5ad4508767f28de0b638b3a"
    sha256 cellar: :any,                 x86_64_linux:      "f5e6bde3a0eb4cef1d2e7e526f832bc9b2466fdcf4bdbbd77e30842004d40e5d"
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
