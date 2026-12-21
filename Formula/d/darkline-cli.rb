class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "232940bdb78f5f65acdbcb2155887b6077000fca75fe2f92ec309fdf16064256"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ece5fa9142881f27bc05a82296904ea5754d01c7eb213c5cfb2458a9e9db8f91"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "61006dc5c5db8d13d831543bf9355747787e86a2bd1c7dfd29faefa0f0628402"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "91e5fcca99b7242348119ce86a5582fb15b932102521a9ff5d989f0381fc17df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7e52207cef239bd9ac16a1acacd45223699408b5447dc00261ee19ad885f6d2b"
    sha256 cellar: :any,                 arm64_linux:       "1473f1d5a4bf1387d36360a5f0826f9b7e8541fdac5c411a73ba427f574e1a82"
    sha256 cellar: :any,                 x86_64_linux:      "cf48d421ce24ac65524b8886a6b1f0b7344f2551e4a2817ce1553294a5cc1a24"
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
