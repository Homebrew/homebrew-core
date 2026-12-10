class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.1.1.tgz"
  sha256 "17259231299db52ffc9a683ae3fb9fbcee1cf97732600d70628941f689fe5918"
  license "MIT"

  bottle do
    manifest_sha256 "27f647e147cd99fdda93c75a6a3fdc054e527411bbf821739581fd2c077fdaf7"
    sha256 cellar: :any, arm64_golden_gate: "57896f107c9797658547ecc2b70daa258e0cea6798e21624982d7bfa2d91bfa6"
    sha256 cellar: :any, arm64_tahoe:       "23c1c8a32b9cd88a79d052d6478e156593eb8f4ca0d1cdbe2dd8924766b1b6d6"
    sha256 cellar: :any, arm64_sequoia:     "13a8eba502197088a0e18493b963aefe35e7990479bcdff27367b5d7b84a9d1e"
    sha256 cellar: :any, arm64_linux:       "162f98181105ffff249b52411005a2935b6f8cdc7343922a5a62874c8034c959"
    sha256 cellar: :any, x86_64_linux:      "db43bbbcc791cdedfcb01b3130294151448d8f65f642c8d3ebccb90b1d5e4a4d"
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
