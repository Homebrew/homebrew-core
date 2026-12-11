class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.1.5.tgz"
  sha256 "3c33642ea9fffae7f54ee92ab1ba8f286bc1d0812c75c27c0a4bb800c5b145ae"
  license "MIT"

  bottle do
    manifest_sha256 "8d212cc1d664ef820ef764dfcfde622d9499ea150dccd766259dc09735849728"
    sha256 cellar: :any, arm64_golden_gate: "7a0cfce44ddb26b88093091baee1788001c8b06940202776cef6d49f99efb028"
    sha256 cellar: :any, arm64_tahoe:       "cbb75c14ea720d4b7c62f926b7de75b9af81e1a07c0fbfaec8a962aadb639fea"
    sha256 cellar: :any, arm64_sequoia:     "8e799f97d22204e2dc59a96f4ce2cc9315fddb501024047be269657900589a71"
    sha256 cellar: :any, arm64_linux:       "66612aa1afb676a09914e4c526e9b7071a3fb32ec0e93bda72151b7e984ba8fe"
    sha256 cellar: :any, x86_64_linux:      "f0ebaaa5c50134d5facc7a0917b8b4cbb23631d67392bb9fbd036702b155fa35"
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
