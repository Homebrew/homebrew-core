class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-49.0.0.tgz"
  sha256 "e4cc1e0e0e9a0b325c0581954c05a7cf62ee8d763fe89ba550b426ccfede596d"
  license "MIT"

  bottle do
    manifest_sha256 "25eb993b9ffdde9d51d08a7fa351957d77291a0a115a000da783c2cf51ea8724"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3308b96f081c4926d29113fb0a88ef70a706da20629fab497a93c07778d15e82"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3308b96f081c4926d29113fb0a88ef70a706da20629fab497a93c07778d15e82"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3308b96f081c4926d29113fb0a88ef70a706da20629fab497a93c07778d15e82"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5cdbb84c307e37e9c2ae0819aad7583fd7d075feab04b155549737cff0cb98c8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5cdbb84c307e37e9c2ae0819aad7583fd7d075feab04b155549737cff0cb98c8"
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
