class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.6.0.tgz"
  sha256 "8bad5df476e46fad0691ce21dabfcf9d01b44c82626276aae4f03ba449c1bf2f"
  license "MIT"

  bottle do
    manifest_sha256 "bd43a9838f5585a051da8860eda5b6af474b15c319ff70e5825ee459b72b5c15"
    sha256 cellar: :any, arm64_golden_gate: "6bc2888d65f99ca2b79294bb60126d9dccfb047edde20fdec2774978f8b9b3d6"
    sha256 cellar: :any, arm64_tahoe:       "86d26233fbd4f5aa67f4ad24cb46c5fcf7f6aee070725077a6455aabf56bf2dc"
    sha256 cellar: :any, arm64_sequoia:     "4e1464586b90050abba2b2361f9647308c87e2e9365bcedf9f1c852df9f5653d"
    sha256 cellar: :any, arm64_linux:       "a82480c2741baf35d300a0bfc34b60346c3799f13c6985f5de58c7cb3ae6f021"
    sha256 cellar: :any, x86_64_linux:      "c75d5988870128a40e962bc0f5a449d7d58148f0f2729ba15d045d7d0d690b43"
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
