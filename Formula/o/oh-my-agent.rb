class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.10.0.tgz"
  sha256 "1789e3026fa60b9bbb961bea9df8e079d645a3f4898b3aaab7dd78b731af5ebf"
  license "MIT"

  bottle do
    manifest_sha256 "719044e743f1efa8b29d0c948e44fa694a07468fe8a87d4346ae0751b68d8403"
    sha256 cellar: :any, arm64_golden_gate: "2343557da0f50e99405feda947a460cdf648ab02dc1096cf386deafbe5363d85"
    sha256 cellar: :any, arm64_tahoe:       "a8e2bc7ebc8fb31346ab17d32cb3469bd4cdf4176ecab7659996a753313e0a7a"
    sha256 cellar: :any, arm64_sequoia:     "10e3e4896fa4a86ccbc3a759e1d87b0de29a90f377a6132b0a62b42c4411d8cf"
    sha256 cellar: :any, arm64_linux:       "491498a37b99e271829ba62b6a3952171cf422513db1c396b7dbc5dcb8660939"
    sha256 cellar: :any, x86_64_linux:      "23fe834f0195c3d96be2c9eb4ab467662e2ea7dd74ccd0669a275cbbb4381f5f"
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
