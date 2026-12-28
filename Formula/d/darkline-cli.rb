class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.7.11.tar.gz"
  sha256 "7576f032087185a8e5ba3d1b72b0f3973fa5d324883045a88b6afbcc2362aa3f"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "89060ff2e81397fcef4d8a9ed2f5a8573228011fd61b844795744b4f2cfa955f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f8186181e614f75b4d34df8b3e79d1bb538a8ba5f1cf4ead1ac1d6237f0161c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "44ad68d2fb057fd1ccd9b7426f14cef27ba1554c33266127e12678ccebe6e0cf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6c0eb1ec21325198531f52e955b676a8ac3afefc5009d3fdd96c028b76f04e1"
    sha256 cellar: :any,                 arm64_linux:       "a7086e4f5b9211fef6e05f57bd4b966dd32eeaf4cc7b8e3befbf582e6043a68b"
    sha256 cellar: :any,                 x86_64_linux:      "233ad2e06ebf3b6a59d72e671b21a1b09021207839a85de590255d999f16b549"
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
