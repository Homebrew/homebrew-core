class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.9.11.tar.gz"
  sha256 "c02ff3755b9fca72e21619066316225c3f728bccd0df2d09d1e5a64313af0328"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "ee7c0482187a7746e50fa210651ac8d94f1cea559a99ef85668301bcdfcd00a8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "32f270dd612d369e2bd225ef5aa5f2d1d29a26ce51805471e00a6b6c7cd9db72"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7a72fdaafa25f82c05de7e5bbe2189082f3ff27271bc1843d45bd012e86daa26"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "34e68f5df33fb96d0df12c79fa0f25fd1288851d7577ce7327a9d701b50ef2e8"
    sha256 cellar: :any,                 arm64_linux:       "78abb4f766946dd7e9d78197399c58df61770abcf755dbed654c03b11970c756"
    sha256 cellar: :any,                 x86_64_linux:      "f08dcc2d524ed77d13cb116bd83fca39f301be3387202ed5e02ddb17a67c6714"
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
