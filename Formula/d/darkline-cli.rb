class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.8.1.tar.gz"
  sha256 "f234f07e1d4b2c6eea4572557d5fb078511a9f48c44078fe46ba2559322383c6"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "10dd09a41cfa19a28a085c94a915b09e7089ac1623bf00b22d0879ee798762cf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "caab31c04e3e3fbd257c16807df289e0420b1b9cb55d5d217bbf70f1f949a43d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a3867622e93e1195cbc34966aacc9cb1893fa47356b6f50d8dbaec5a60cc013f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3fd1a76ee583786ec22f2799aeeac10dddda2fc03f3657fb834998a81dc23e86"
    sha256 cellar: :any,                 arm64_linux:       "be56d582fb5fec885968569dafe920e92370497192eddbddeef4c3f12cf9c361"
    sha256 cellar: :any,                 x86_64_linux:      "0e46add2a44801d6ab6e28089a3e16ccf230059405ff37c20290588d52bd819d"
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
