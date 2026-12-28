class HappyCoder < Formula
  desc "CLI for operating AI coding agents from mobile devices"
  homepage "https://happy.engineering"
  url "https://github.com/slopus/happy-cli/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "42e1281f806aa2e604d684853213e4936f2424ea220e90f2cd6c06f4f37f297d"
  license "MIT"
  head "https://github.com/slopus/happy-cli.git", branch: "main"

  livecheck do
    skip "Newer versions use non-FOSS @anthropic-ai/claude-agent-sdk"
  end

  bottle do
    manifest_sha256 "650c586ed784362aa53ddbbc717aebfd89563ccd2b304c8cccf1a8a9cc94e9f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8d704260106cd9ecda3700549f7ca2a3f49b50ee9cd568f3fa1f6766580bb100"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "03313b663fe8310e65192bf523cec55c71aac6c6921a19812e713789647cc11c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "03313b663fe8310e65192bf523cec55c71aac6c6921a19812e713789647cc11c"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "03313b663fe8310e65192bf523cec55c71aac6c6921a19812e713789647cc11c"
    sha256 cellar: :any_skip_relocation, sonoma:            "7e961c5aaee5f1b54553a239ec2dee90a4b16942217ce6027d3ee442a904a9f2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bb9de9d2959ccac07a1d8ec38ea92c54cb850cb98b5da6e038ebaf077a475d17"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bb9de9d2959ccac07a1d8ec38ea92c54cb850cb98b5da6e038ebaf077a475d17"
  end

  # As of 1.1.5, happy has a required dependency on non-FOSS @anthropic-ai/claude-agent-sdk
  # Ref: https://github.com/slopus/happy/commit/aa0014e501fb7263ab4f80a2447e65a0d5079f5a
  deprecate! date: "2026-07-11", because: "uses non-FOSS @anthropic-ai/claude-agent-sdk since 1.1.5"
  disable! date: "2027-07-11", because: "uses non-FOSS @anthropic-ai/claude-agent-sdk since 1.1.5"

  depends_on "yarn" => :build
  depends_on "difftastic"
  depends_on "node"
  depends_on "ripgrep"

  allow_network_access! :build

  def install
    # Remove bundled binary archives before build
    rm_r "tools/archives"

    system "yarn", "install", "--immutable", "--ignore-scripts"
    system "yarn", "build"
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Create tools/unpacked with symlinks to Homebrew versions
    unpacked = libexec/"lib/node_modules/happy-coder/tools/unpacked"
    unpacked.mkpath
    unpacked.install_symlink formula_opt_bin("difftastic")/"difft"
    unpacked.install_symlink formula_opt_bin("ripgrep")/"rg"
  end

  test do
    output = shell_output("#{bin}/happy doctor")
    assert_match version.to_s, output
    assert_match "Doctor diagnosis complete!", output
  end
end
