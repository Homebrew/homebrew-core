class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.4.6.tgz"
  sha256 "20bbcb7fc0546f3469d542a3b4675c1a0b613bf87aaf0bd1b18d944a4233c8e7"
  license "MIT"

  bottle do
    manifest_sha256 "9facd653f5d4223e6787fa0e185cb005d5beca6103a844f98ca40b84bf1805f1"
    sha256 cellar: :any, arm64_golden_gate: "1f64d9bd731eb7aa2ef3a190370ea1987a036a01208359969ee18b9f4272e717"
    sha256 cellar: :any, arm64_tahoe:       "1f66b849340c0d96a15e2074055653bdd63c894b4f7070391a36ff76298e9bb1"
    sha256 cellar: :any, arm64_sequoia:     "e6e660271da159128d2487d32b286161ae8330f87fff85035cc1f0a0799796fa"
    sha256 cellar: :any, arm64_linux:       "e7b0f27382b06c9da60853e2ce8dd4846fd5e4e1cd366e0c087efc50d840e4d3"
    sha256 cellar: :any, x86_64_linux:      "3db2473adddf59305e73b2d4146714dd6187b9979ad19499bf02e0ade2f16896"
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
