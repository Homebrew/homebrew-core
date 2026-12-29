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
    manifest_sha256 "38238a7c98aea563e3626218178e3d2ee1d48b40c452c4f587aa6f2205efea60"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "221cbaf9fa9d83a5ad05b5030ce90eb27779097c3b201f85a58d9af7979406ce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3f2dc10de3e070c36e73fe9f0a2931ec641dc6990150ce2532275c1d93be0d3d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "72f603a72947bc65917ad365a504d4bf3fa3c9c4f812e7aa17e52dd6b5699db7"
    sha256 cellar: :any,                 arm64_linux:       "011f696a327f49299c88e958b49bf5123f11685a906c9d60ed22b704047025d9"
    sha256 cellar: :any,                 x86_64_linux:      "8ccdaaa0fc52138998d931f91b1c8f2c273d0622f40a0a432ad43955c7132939"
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
