class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.5.4.tar.gz"
  sha256 "de2df43ffcca096e7efc60335d2ff4f15ee79d1804c27752295db10cbd2ba5a0"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "24c6ce8aad8cc96b5e03adee4267e7c16c1fadf9e3fec8f4c237ef82b315e9b1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f361c453b6e8f9735a16df0c14c85ce06a7fee8fcf1d14a2ee0c4c817bd20338"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fe4a5e5b12de6b73f6bc4f733bca9a0ecf83db44ffa2565d1edad113f1527583"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "433e7f6fa7f6b15a378bad4af86c04c5dd4bfa059800e900d9b3fb94022cfa21"
    sha256 cellar: :any,                 arm64_linux:       "bd9e9ccf2819b6ec34e6fb63d73b3defc3e530a5a68ba97b65f36e14677e8fd2"
    sha256 cellar: :any,                 x86_64_linux:      "563101a229578970202b8fa51498615ce47a72d4b5c621e39dde3511bf4039bd"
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
