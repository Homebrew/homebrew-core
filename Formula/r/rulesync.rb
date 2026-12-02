class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-43.18.1.tgz"
  sha256 "65cfcc27e504ccbd7609ab5813e9ce2448d3618a0e5e12b07169d1c7fb6930c7"
  license "MIT"

  bottle do
    manifest_sha256 "c33ee2e3586ff951709eab23790ad9e9490c5b19bd223bbd8fa928e65b3cb6c4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cb50eaf7fcfa7c00e5a3cf1aba5fb8e53b8c7dd7e9fc2355e4a1ccdc04cb1d0c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cb50eaf7fcfa7c00e5a3cf1aba5fb8e53b8c7dd7e9fc2355e4a1ccdc04cb1d0c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cb50eaf7fcfa7c00e5a3cf1aba5fb8e53b8c7dd7e9fc2355e4a1ccdc04cb1d0c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "620e130143b8897f9891d759b0d660b9bf4959a511bb86c67062999dc5b90049"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "620e130143b8897f9891d759b0d660b9bf4959a511bb86c67062999dc5b90049"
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
