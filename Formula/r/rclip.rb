class Rclip < Formula
  desc "Local, offline image search for the terminal"
  homepage "https://github.com/yurijmikhalevich/rclip"
  url "https://github.com/yurijmikhalevich/rclip/archive/refs/tags/v5.1.0.tar.gz"
  sha256 "370da0593b4ed76bffe41174db85231bae1328b7c2e8369b439659dec39027df"
  license "MIT"
  head "https://github.com/yurijmikhalevich/rclip.git", branch: "main"

  bottle do
    manifest_sha256 "e4c3e6f3b012f7e096efe4fc2a8be49995f39be993bd067a1bd0811dd0872ffa"
    sha256 cellar: :any, arm64_golden_gate: "c532fedd6baeb5dbe2d2142fbab7a0e29e99a5007ed4179c75737f7630900a8f"
    sha256 cellar: :any, arm64_tahoe:       "f86bb8c17be80548eb34f30d7b672c443f5c0a9e3f36878518c50dfe622af502"
    sha256 cellar: :any, arm64_sequoia:     "afe099a282ada3e9aa132859a0465aebf8fa6de764e4f997b4067d733d8b549a"
    sha256 cellar: :any, arm64_linux:       "3981daaab6e57abc44151703ab546693cee030be12dbe8f2536469f98c212609"
    sha256 cellar: :any, x86_64_linux:      "6a8c0bdfaf8158334ac2de3f96ed41d93759ea87f9a0929f996d82080915db2f"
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
