class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.7.0.tgz"
  sha256 "a24a2b63ea8dd79d460a15adafb7ef08edf3ff5bfa0fdc80fc2b1207db6a96f6"
  license "MIT"

  bottle do
    manifest_sha256 "75759da1fdbec7aaafa9cc13751d292825dd53f2f9494f3f7a977e5a098e5841"
    sha256 cellar: :any, arm64_golden_gate: "6742267a81a0e3538d7cc19a9f1dbd8f7ea3c1afe0b37a38945179565265b6b3"
    sha256 cellar: :any, arm64_tahoe:       "2f49226447333311946c3928be545438e836d3a0a989a405dc8fbdec999de89a"
    sha256 cellar: :any, arm64_sequoia:     "9c101e7488ebd37af0f6a0bf60ff59fcd3fb7d93eacc7e1baef67f176c9fff5e"
    sha256 cellar: :any, arm64_linux:       "0ec68aa056a89830c63bd12f5554b374e450c17d2e88b72ab417328a1560fac3"
    sha256 cellar: :any, x86_64_linux:      "58262ec734457cce3d5fc2c0377914cdc54c06225f598a2c440aa9719fb5e209"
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
