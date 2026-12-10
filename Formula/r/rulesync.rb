class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-45.0.0.tgz"
  sha256 "3015d38b328a41a76ab47814e33e8e49870221fcf59bcf1e59ecfd19e3085634"
  license "MIT"

  bottle do
    manifest_sha256 "c1b209349bf02c69a243c42b082a904de2a270948db1faf82781e410b0864d8b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0e4ddfbc0b05c156f9ca676a7cc11556735d020255826e07c27e3027c4b2a28e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0e4ddfbc0b05c156f9ca676a7cc11556735d020255826e07c27e3027c4b2a28e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0e4ddfbc0b05c156f9ca676a7cc11556735d020255826e07c27e3027c4b2a28e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "22c8d3e35483af98cfb1981b4964be83b071b8f370107b627d933b239ff73893"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "22c8d3e35483af98cfb1981b4964be83b071b8f370107b627d933b239ff73893"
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
