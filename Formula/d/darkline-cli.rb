class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.8.3.tar.gz"
  sha256 "c04eee4044b21f0389b2c690e3f8660d360c2ee4633ee724be2754ecd452a73e"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7ffe7d1d581b94006e7a0b84f01bdddc4e4516c126b4c6dcca76223fca770c29"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ddacd55cb88184bb23dc521481cc96675e43df891f4b561b1134657013f0c102"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "121cc02ef33bf1f45345c9a072e6cddb056bcf228e9c9e5adf000c9bf511dfdd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "98c14a9adf2e9608952e46a386bc1d669d8a81a4c2b29980584b80651fbd7328"
    sha256 cellar: :any,                 arm64_linux:       "f922da6d9e6e9f22c01ac5fe674ad45354b939d36b396718127975442066c7e7"
    sha256 cellar: :any,                 x86_64_linux:      "d842427107c1aa14d59ccc6db9c50ac2f5940a1a0f4d1034dfa7427280525ddf"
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
