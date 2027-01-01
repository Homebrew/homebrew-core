class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.10.7.tar.gz"
  sha256 "89dcb83d6229648a0825c02a67600b980dbd88100543a3dca29cebe969082c75"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "01829b75e2d172d7fdb38283a1471ac68787acc6f18d99f054b7359e726d1490"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "07a2ff59dbf8b60a27cdbb4c6fd3975994e33773bbfc7dd15cec696366e4fed9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3ab5f26cf4dcfd664e0ffae48ad5bc89bec588ae9bd1f9352b15845da6f20603"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "26435af077349bfc45ecd8c346c824a98cc1da1ad6a6f095ceda8717e0e3a564"
    sha256 cellar: :any,                 arm64_linux:       "296442d92ea6c071ad2acb85b1e702f57befe509b854156514468d17cf654454"
    sha256 cellar: :any,                 x86_64_linux:      "56b76d014425ef9021b63ffdc0708cbabda2e188c2ac93c9b77e88c23ed29200"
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
