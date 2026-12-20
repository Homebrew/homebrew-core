class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.7.0.tgz"
  sha256 "a24a2b63ea8dd79d460a15adafb7ef08edf3ff5bfa0fdc80fc2b1207db6a96f6"
  license "MIT"

  bottle do
    manifest_sha256 "c8dda8a3b058ad460589840b31085eb0d97bc254d34fa881c052e830f9607dd9"
    sha256 cellar: :any, arm64_golden_gate: "b61acf0d49dd5321e0c3f4df77399893ece42ff141da9a20e86e2fa095ff97de"
    sha256 cellar: :any, arm64_tahoe:       "f045160640d4a04e2e94a7d9930c66922309379f212d9af708b61f910fc0070f"
    sha256 cellar: :any, arm64_sequoia:     "a23b5317cb20f4f8439de98b298610ebeb7c308e90ba2162cbe1ec939c08e13f"
    sha256 cellar: :any, arm64_linux:       "2e208ea93a10ef43a841b1d8c627cca5c52f0845b57102cbf78ad36bca229a1f"
    sha256 cellar: :any, x86_64_linux:      "bd93db97745204a4e0756d0c4adcbf93ba44b1ec19902abb82e63afc9579fd80"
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
