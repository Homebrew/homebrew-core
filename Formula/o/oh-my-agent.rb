class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.22.1.tgz"
  sha256 "cc047ec2d769de694ba39146797639e8bb63e41f07bd049d2120724795e6bf23"
  license "MIT"

  bottle do
    manifest_sha256 "13662087cc534cceb5c9d3b511cf660349eed625371079bdeb949a8db42435f1"
    sha256 cellar: :any, arm64_golden_gate: "45ee18cb59870f9186e8f098f9014f52d19c333359c77fbca9702bd3bc283872"
    sha256 cellar: :any, arm64_tahoe:       "f9dc75a922b56a0aad9b516403fac9bd421b0cb6c79802e7e1b40c926d16ae5f"
    sha256 cellar: :any, arm64_sequoia:     "cc57c2b287ebd9e9867ab89103d6a47e488ca841a836575628083adf679ffe86"
    sha256 cellar: :any, arm64_linux:       "5d89506364ad8ed4149ce1a23b011a45276a9d200faa6032878166baceee000e"
    sha256 cellar: :any, x86_64_linux:      "95a56b2359268999a838c26a924a1c120b509791e20d3eaa792b2116cc150ba8"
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
