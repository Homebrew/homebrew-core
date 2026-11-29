class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-23.0.1.tgz"
  sha256 "6307b31259eb72c9ce10244076ed967f8610d415ed3c58b768f85b9346dfae54"
  license "MIT"

  bottle do
    manifest_sha256 "43d3f941f1f608e499fa252ab94a42c4495c145fe86cc46a746e6f7edea3784a"
    sha256 cellar: :any, arm64_golden_gate: "6e9b6f5acce8e6f291ec6df2cfb58d8a0c068f9e87632adf02a96c5c991250e7"
    sha256 cellar: :any, arm64_tahoe:       "1cea51f3fdfc6376df1ffe87b78fecceb4606fe1a12a20cee8ad5011c9e2ec80"
    sha256 cellar: :any, arm64_sequoia:     "13f2d173b68f0c39272ab495bb9b5d73a214cff8322817d39dcf5e8f8da2dcf7"
    sha256 cellar: :any, arm64_linux:       "99fd0202bb307f56fd2cb03cd542d6fbaeda5577b040a84894a47364099f5ddf"
    sha256 cellar: :any, x86_64_linux:      "739fb14a4c7ac1f3bd78abc41cdb8fc9f6c75afc231f94edeee68c7649e24c4a"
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
