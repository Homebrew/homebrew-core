class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.5.1.tar.gz"
  sha256 "ac2aa5fa193f759ac4f4b85fd52c9050432ff7e50a9067ead4ca7a45e7e4e649"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1ebc5d671c1c6dbf69d3ec4c1d0da5aa42339ab84c6c85de54a5338a5adedc53"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8e82515747030b30edb651a4a7ff50865737c00ee41a01e9c02b7a2316b0f88e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9aaf6ff63015497668def74d9c25d231abb7606d2a685a3494ece5f9f088976a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "59c3a7ac13043925d79bf61a706c5b2c5c1e5b387798746fc9ddc9dcde9e81a0"
    sha256 cellar: :any,                 arm64_linux:       "7bbbc3ab22079298868b747b94e1307ee20ed5fcf660866bd5b357c921940ed4"
    sha256 cellar: :any,                 x86_64_linux:      "5b10150f08a5e1b935b447457bc91175970154ac491c63332a4869dd1e7b03e7"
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
