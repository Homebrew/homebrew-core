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
    manifest_sha256 "776fd71b721b942d8e68ee99a16fe1a5522182bb9a9dbd51ad46e71b40f3649b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1de1c0997bacb2179150001927251987403eb60e950a84bd33665120648781b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "464fccff159b341f7d0c7cfa0266993c08d807def558eacd841d7ab7fff7b9a6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f4e3bfdaba35935ff796e709a76fbec4d7f4b685e22c311133e3251dc3c6ad1e"
    sha256 cellar: :any,                 arm64_linux:       "88a91e2c992560cd5770b9a58fc4efc028cb17b35a5cc199e9637e0f2bbe05e3"
    sha256 cellar: :any,                 x86_64_linux:      "c182d6e91c441f7ed8d80ba33da3237c97a57e3829cd71d51c4d612298364a37"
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
