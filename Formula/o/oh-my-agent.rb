class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.22.1.tgz"
  sha256 "cc047ec2d769de694ba39146797639e8bb63e41f07bd049d2120724795e6bf23"
  license "MIT"

  bottle do
    manifest_sha256 "d1a5a92c85cae225cafbd03802fb7afae0698f9df2e278ddef9db0046359a01f"
    sha256 cellar: :any, arm64_golden_gate: "6fe904e3918ae088c4840432ca9cd982659d293d60583251ba5ada10a0cc04ee"
    sha256 cellar: :any, arm64_tahoe:       "4ed05a2daae753d110e737f25b06866ddd687ddd12cc8977384b270bd662bf32"
    sha256 cellar: :any, arm64_sequoia:     "088d9d2969636449f0efacc6497f871259c2dfa12a6031ec4dd1ee459135ca45"
    sha256 cellar: :any, arm64_linux:       "f18c217bbe8e4efa3ab3197d4a5cd18184c4aeaef286bb4bef83f29f373c8408"
    sha256 cellar: :any, x86_64_linux:      "7d86ebfa987ce9369f8aac77aa6a61f3787e7f6dc163ec30247af93edfa10967"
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
