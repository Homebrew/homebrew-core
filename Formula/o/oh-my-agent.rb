class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.20.9.tgz"
  sha256 "bfebd400f1d71e09b11e4813cd0174067673ea082dcfdcbe7ec4a145bb97a619"
  license "MIT"

  bottle do
    manifest_sha256 "8758930e2904ad32905d50813af5a9ef01890c9fd8b17cdcf9168ff22f878e4a"
    sha256 cellar: :any, arm64_golden_gate: "0fffd5712af1572588902d5946c92107c2e568724bc4cf438fd60a055f417c5a"
    sha256 cellar: :any, arm64_tahoe:       "4f8b58155647311a3288daba6fdd8675312fd2d6de6c398431d059821359f4f8"
    sha256 cellar: :any, arm64_sequoia:     "07e3b053186c94918471e27ba86403d390992b3c9f59622f07baa4af969f0849"
    sha256 cellar: :any, arm64_linux:       "c49e502b73318ba7896e187f7dcb2ce8f0e2c8d746773f6a98ae901c97021477"
    sha256 cellar: :any, x86_64_linux:      "a7ab0061c7a0830b6d15721e24277e294d7ef3cc9dff027b039cb013b766f64b"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args

    node_modules = libexec/"lib/node_modules/oh-my-agent/node_modules"
    # Remove incompatible pre-built `bare-fs`/`bare-os`/`bare-path`/`bare-url` binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules.glob("{bare-fs,bare-os,bare-path,bare-url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }

    rm_r(node_modules.glob("better-sqlite3/prebuilds/*"))
    cd(node_modules/"better-sqlite3") { system "npm", "run", "build-release" }

    bin.install_symlink Dir[libexec/"bin/*"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oh-my-agent --version")

    output = JSON.parse(shell_output("#{bin}/oh-my-agent memory init --json"))
    assert_empty output["updated"]
    assert_path_exists testpath/".agents/state/memories/orchestrator-session.md"
    assert_path_exists testpath/".agents/state/memories/task-board.md"
  end
end
