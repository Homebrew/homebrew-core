class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-28.0.10.tgz"
  sha256 "39c03d94bd4f711c3d2c2edada710bdb90ffdc20db78bb037af28360fcbe7d34"
  license "MIT"

  bottle do
    manifest_sha256 "abcc01d554b214f2666a930082daa731b60bc2b0826f76627de84567de492b15"
    sha256 cellar: :any, arm64_golden_gate: "55d77bbd023c5f1694d716417b7ac99f5343dfea01c977f0400eb303f1248256"
    sha256 cellar: :any, arm64_tahoe:       "b8777a65f41fb2f140cec7e57078634512172f081da0a0aca31868f58b01af92"
    sha256 cellar: :any, arm64_sequoia:     "89f8f1497443b721dc7c840a46fe28f2fea1c74dc2803db97b17e8f8dd5db291"
    sha256 cellar: :any, arm64_linux:       "bd20349096b5f2e51808cb14b063e6522c8339bc19faf2ffe21d9f125161690f"
    sha256 cellar: :any, x86_64_linux:      "eb2f3360ee5dcafc743e893bbea39ae8220f61a5f3474eca024f1bc86ec2bc93"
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
