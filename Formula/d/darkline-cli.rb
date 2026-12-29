class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.9.6.tar.gz"
  sha256 "e9d0822735375020beb40e3de489ea503907057c684f9283ef3b4771bedc6b76"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1731789e3dec3bc3f64e2d1ecef8ecc59c84424f1161f1216e447e24639a1d03"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e3765ef1532f0f26419b782505bd8e2bf5c69fc0431a464b478f177cfbe85eb3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "91c37018d0a3e86b8933f9da69449ce5b09bf9412679834e8bc2154ec6eb8643"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6a46de9352f0921e56c8686173a091d99597f4576190e9f6aa52e5b89791a64a"
    sha256 cellar: :any,                 arm64_linux:       "a90eca6fb6d29cf0a0ebb4bdd5bd5e3c5ed83c9822ac55076cef1899a4c26302"
    sha256 cellar: :any,                 x86_64_linux:      "05af797ade97e4927c7a0bb943a179d07c1351a393d68935fc1e255cfd468d2e"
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
