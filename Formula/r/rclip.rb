class Rclip < Formula
  desc "Local, offline image search for the terminal"
  homepage "https://github.com/yurijmikhalevich/rclip"
  url "https://github.com/yurijmikhalevich/rclip/archive/refs/tags/v5.1.5.tar.gz"
  sha256 "7b3b08a89c557aa30767328e2330e73ecd82d8b63da17c805f122830452857eb"
  license "MIT"
  head "https://github.com/yurijmikhalevich/rclip.git", branch: "main"

  bottle do
    manifest_sha256 "1633c7dfa58b8ab09e05350e7ba3adc232c0131baadd95bb6f66b29b83995938"
    sha256 cellar: :any, arm64_golden_gate: "d3d4e5bb8447a41b9fba3c10cf074c100078331ea37a6264fef936f558125b1a"
    sha256 cellar: :any, arm64_tahoe:       "9bb68d26a7d06347119658c08fe0618f60cadc95a0ae140b3658e89b1b023806"
    sha256 cellar: :any, arm64_sequoia:     "a2c988534e52aa802859f4ab4b64edde2b8ba258208c889b3b169c6589d28983"
    sha256 cellar: :any, arm64_linux:       "5450ee9ab4757802727a757dd4ae2133a77243d33909e7b01e56def75c979033"
    sha256 cellar: :any, x86_64_linux:      "2d3517cdc56f868214aeff5210ccd31d8f0ea984b6054412f86a219336deaa45"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libraw"
  depends_on "onnxruntime"

  on_intel do
    depends_on "nasm" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--no-default-features", *std_cargo_args(features: "system-libs")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rclip --version")

    # rclip downloads its model on first use, which the test can't, so check that it gets that far
    ENV["RCLIP_DATADIR"] = testpath/"data"
    mkdir testpath/"images" do
      assert_match "cannot list the model files", shell_output("#{bin}/rclip --index-only 2>&1", 1)
    end
    assert_path_exists testpath/"data/db.sqlite3"
  end
end
