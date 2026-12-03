class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.1.3.tgz"
  sha256 "377e015a60a4c290a8089736d801a550937d2dde4be195c5cdadff3357516e10"
  license "MIT"

  bottle do
    manifest_sha256 "3e618024feffe53543ec5c50ef42040bff5b0ab96b7de1005a4b09e38aa2144d"
    sha256 cellar: :any, arm64_golden_gate: "bc690c2f474eac384cce96fa1b0bf3dc036e4405ae8f62c520da39b0f606458c"
    sha256 cellar: :any, arm64_tahoe:       "a6cc1611d14b55dcd283fa27f595d1ecab3b7425316e7c93ab5db520d6867728"
    sha256 cellar: :any, arm64_sequoia:     "6ed87e1c1eac5ba9701a8dc3de44c1c08f82a61b0dd84c578aab2f8ce95bb432"
    sha256 cellar: :any, arm64_linux:       "bcd01056bee955aed95199907c23b38afe575bdc7182f33ff95e620b39846fa5"
    sha256 cellar: :any, x86_64_linux:      "44653670404cfc7be92cddc78c3b9762b098f2705dc2c4b63226a8a651d8395e"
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
