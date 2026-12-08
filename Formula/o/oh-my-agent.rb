class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.5.0.tgz"
  sha256 "6f193b8f8087e7343d9a9d06d76610891502278c7c38f28c641075abbe9a6fb8"
  license "MIT"

  bottle do
    manifest_sha256 "5c1f73f36186cf31abfcf883d177b44421ebe779b9b07a66662fb574ec7743a1"
    sha256 cellar: :any, arm64_golden_gate: "52461673354ff40e67252f2a902c2829a52a162e043eed29f55e3c59e7c8ab80"
    sha256 cellar: :any, arm64_tahoe:       "7287554a5e908f3dc7b2d252fa5d7738cd2305a30c0aec48a6e7a87c1ecf2d91"
    sha256 cellar: :any, arm64_sequoia:     "aa7c11646dca0c3b407def68784a9d20fb942aa5744d67d59513aec0e9ad5d52"
    sha256 cellar: :any, arm64_linux:       "2b1eff4e67bac9f4e61c00a2786ed4a59cc30b81788e8db24d07c8c72371b292"
    sha256 cellar: :any, x86_64_linux:      "8d9ffc2b1853e602e5bbb31d667bfd32a00a24f5b09503c55deca574a6700193"
  end

  depends_on "node"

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
