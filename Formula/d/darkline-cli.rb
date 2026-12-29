class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.9.3.tar.gz"
  sha256 "a53be4912ed9db4e737da2dd12f928aad1d099c266aee9a66ded5f9cf3c823bd"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9c4380e742d00fc9d66c1c0044a963df7fb02ed68f0a359a444dd53ab46699dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a45066e253f1148011dc2beaa0a27fb619ddd348bebf9414d198e6525c35e984"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "40517aacab0ea4aeae3cbb334133e48bfe8ed3d2ca3eb5120d87409d54706d81"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d9823fd64ba0630e73f0cac1b37854c91a38c899b875d51efe21c472b3e1d73c"
    sha256 cellar: :any,                 arm64_linux:       "2821111ece5fd8d6b72b0d8f7b3759fa47a053e5600d59ad459253e7afed4336"
    sha256 cellar: :any,                 x86_64_linux:      "d02460a3a0d7096c101ad5e35ef65939999e13e469785d480f7b3e75fb6abf54"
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
