class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.1.5.tgz"
  sha256 "1d8e95e02db92b499c7d6e7395528aaf7c874cb4342e288bb90f62d99b23e51d"
  license "MIT"

  bottle do
    manifest_sha256 "03c883e92efc518d90243bc0c2c55d97c1494b281703a42465f8ba6df0235348"
    sha256 cellar: :any, arm64_golden_gate: "b073c48cd15557940915d25924739ec54d3516dac45ace5a7bdff7633f094883"
    sha256 cellar: :any, arm64_tahoe:       "0bba528f64a72ef1cf78d2be489203663eb13e0ebcc888398d4f186b512c58cc"
    sha256 cellar: :any, arm64_sequoia:     "4237c7d8cd6490e1980dc582da583254cde0d315facbb550e6376761ec96e721"
    sha256 cellar: :any, arm64_linux:       "30c5370f77af97ac2606fe2c9cc6a358237e34da66355fc13b24d11f65a30a46"
    sha256 cellar: :any, x86_64_linux:      "a83089154a9dfa9911960740a46b7a59d9ae04b398f6bb90c364e68593c41c6e"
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
