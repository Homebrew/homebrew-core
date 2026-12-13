class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-46.0.0.tgz"
  sha256 "f5ae4794e31b9d667508ed742df4410afce5792e767873b7fc7b6cfbfea48e7a"
  license "MIT"

  bottle do
    manifest_sha256 "d72263cffc6af9514e434f7921e6d4d30023b6a8468c21ac73eee598965f5e54"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d5f790e583df3748d8ff9fcb399e528fe41ab435105cde4de617dec2327e8fed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d5f790e583df3748d8ff9fcb399e528fe41ab435105cde4de617dec2327e8fed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d5f790e583df3748d8ff9fcb399e528fe41ab435105cde4de617dec2327e8fed"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7835c6f55bdf6f1c4abcf456c36d70e7564adc6b1466f4b2a33b8d5aa3539e7b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7835c6f55bdf6f1c4abcf456c36d70e7564adc6b1466f4b2a33b8d5aa3539e7b"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rulesync --version")

    output = shell_output("#{bin}/rulesync init")
    assert_match "rulesync initialized successfully", output
    assert_match "Project overview and general development guidelines", (testpath/".rulesync/rules/overview.md").read
  end
end
