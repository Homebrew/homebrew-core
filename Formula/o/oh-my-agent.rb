class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.9.0.tgz"
  sha256 "2ee1048c6151cec268d3790f75434419a0e474793841cea8038069003ace50ac"
  license "MIT"

  bottle do
    manifest_sha256 "e5fa7079d08783e4889e0767b35142ce3fca576049ac7b621d3609da7f21a2d4"
    sha256 cellar: :any, arm64_golden_gate: "4b2879aa39e12c6dd4a1899153f833e3bf4915597d24fe5138f2bec026f7ca05"
    sha256 cellar: :any, arm64_tahoe:       "71d97e14ec06b595a20f8c01019ac6bfc3aa2c16bb62ee6eaf5499ae42e0999d"
    sha256 cellar: :any, arm64_sequoia:     "6c8e4b85bd0d494cdd19008e844bd3b4e0c465b086866b1dae9fc237e2704f1b"
    sha256 cellar: :any, arm64_linux:       "e20dd75d758cec14ee328b37b26cfa545d820ebab8c9d9bc44ad7b82510bcfb5"
    sha256 cellar: :any, x86_64_linux:      "40dc821bd8752aae8f7d0fdbe5f7b364c513d8c0cec769a3dd4dd20e9b7e9720"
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
