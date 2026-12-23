class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.5.10.tar.gz"
  sha256 "03fdc82cbea71553c596a8a2d3b22ffe0252f7f7c2dd2348ed80823143fa7550"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9aa43ef92b2481279cae21d7c368ee305a84409fd4732b5a1da51b2fa96b8609"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3fd796171e2e389b119d5e18dc14cf402d589bffc1f46b33755b6d1dee38ddde"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1fccf704f4df0d22fc4141b3d12c6ae32d438d567f694c9189928965da4d376d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1840f494d84ed1918f6c9754241b63e2a11925e411606d0888c624b2830aa3a4"
    sha256 cellar: :any,                 arm64_linux:       "7d74743927141a3023a86e491dd2ee45752e83d0442df9889b475b40b52b1fea"
    sha256 cellar: :any,                 x86_64_linux:      "8e3b4d4572e3d866ac3e2b6af7dc692ceddf2dd46276366eeb4c66c9062a9682"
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
