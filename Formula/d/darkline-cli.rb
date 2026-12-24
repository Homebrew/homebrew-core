class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.5.11.tar.gz"
  sha256 "d09fb94e7607aac31e61ea5d438f0fd66a5eb6762bdc6ac967f6358adc138ae4"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "54ca5e8796c86c9e35218e54c3cfa2510007e46d7a19b697ea64f2bd67857b7d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e11332fe76ad331ae9dd6c6279008f65c13c9e9b10787ebaa2a64753811dab4f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4eecac097e153cacbda90831645b1e51c7d6ee483a7cc5505b9f138834d32106"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bdeff1f8e728ac1954b1570f71d407953a3fef66ef9db1baebee4e3fdec7e1b6"
    sha256 cellar: :any,                 arm64_linux:       "2e5a172c7e3ea0e90c735a223547430cc6d74053406f3dfd71db2e1ec24db375"
    sha256 cellar: :any,                 x86_64_linux:      "5246927e0f1ca052e84d8f46b0442caf3e1f8d46cd6b84a828539fc418f921ce"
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
