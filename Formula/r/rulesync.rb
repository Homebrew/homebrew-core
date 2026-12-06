class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-43.20.1.tgz"
  sha256 "818aa2f19072433161440b7d30e727e6fcc212465555f23aedbe2e678a669b9b"
  license "MIT"

  bottle do
    manifest_sha256 "de67606e1e29988aae39143fe6f4bb481992639b82e23cb0c9fa2a8cc538379f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2bc3c92663c3297b231af0d692cceade94006397b0888531a9cd9c18729318f6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2bc3c92663c3297b231af0d692cceade94006397b0888531a9cd9c18729318f6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2bc3c92663c3297b231af0d692cceade94006397b0888531a9cd9c18729318f6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "afa743af2469a23c48dea035810eabd84da60c07264bca3e0de978c75724faf4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "afa743af2469a23c48dea035810eabd84da60c07264bca3e0de978c75724faf4"
  end

  depends_on "node"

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
