class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.9.0.tgz"
  sha256 "2ee1048c6151cec268d3790f75434419a0e474793841cea8038069003ace50ac"
  license "MIT"

  bottle do
    manifest_sha256 "28a4e26732e65ee2d64b8c1183fd0592da2cf3750957b27f5b1ffc2ee32359e2"
    sha256 cellar: :any, arm64_golden_gate: "33227587ae6ef2a363614cae89a0f995c8d70a7399b397b536cd7bc72265f08a"
    sha256 cellar: :any, arm64_tahoe:       "84c5075dea0d3f62324f1ea9b3362043a396447e176a1560493f4f071aa96ed9"
    sha256 cellar: :any, arm64_sequoia:     "426255bf68ae120035733559306775b489e7179a62f077117fd5da7849a2e090"
    sha256 cellar: :any, arm64_linux:       "7b57d6ab08c346047464d2d8c3664c684becc8af841b104befdc90646a4b4122"
    sha256 cellar: :any, x86_64_linux:      "045367600c97040b5dfd88fe98c834c21513b8c8c36b94efb20cf5131d0d6219"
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
