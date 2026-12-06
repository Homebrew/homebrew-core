class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.4.1.tgz"
  sha256 "ae1d464d9ceee08de7a101ab9f68aa03d05a255902bae2a4d8545d88cf947619"
  license "MIT"

  bottle do
    manifest_sha256 "5dbd09d3b27a7a1787c0a048d6901f788c582afd825527bc41f28943ac9e09d5"
    sha256 cellar: :any, arm64_golden_gate: "9a03d3a8f0958fdb10dca28d64d37c1665eaabe7991d58136d5181d0e2500cb0"
    sha256 cellar: :any, arm64_tahoe:       "5e10e2edeb4d21005c06468b16f899cf54c99d89e6eb94292cacc202fe5856c9"
    sha256 cellar: :any, arm64_sequoia:     "eab37f45c0c4d294eda67a1758b437d4a145d05c757a90e30a908feb7ee81277"
    sha256 cellar: :any, arm64_linux:       "0fb693023948ef74a4b9de3203ab513e0fc1d571b87913229779d51146589687"
    sha256 cellar: :any, x86_64_linux:      "a94b8fcd7d4ce5f502a0d41f3268f46be53936aa06f5fb31a8d9fda99f20f5d0"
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
