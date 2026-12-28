class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-56.0.1.tgz"
  sha256 "2b2a54c7dc8a0fbdaa9065a4ce0f11f2fbab598894327554ef6b4fb938ec9467"
  license "MIT"

  bottle do
    manifest_sha256 "f30ca3d04a98f30b0cb7789799e5e9b6f59c2fbbd80a3e2aaba039135cc32cc7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92c412be2b51185ab2bfe21e8e2e9ea1e42577b36d466554746b82151fb5378a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "92c412be2b51185ab2bfe21e8e2e9ea1e42577b36d466554746b82151fb5378a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "92c412be2b51185ab2bfe21e8e2e9ea1e42577b36d466554746b82151fb5378a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f5053eb497ac54a48d626c408071def041dc7a267b77efbe01b1cb189714d711"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f5053eb497ac54a48d626c408071def041dc7a267b77efbe01b1cb189714d711"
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
