class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.20.3.tgz"
  sha256 "37f5032f11856e529a100182d615385c4d45bfe274e5e6675970cc3605e9f761"
  license "MIT"

  bottle do
    manifest_sha256 "e5312991c0627951f697d18122b474ce9c588894bb64df0863b581af04aef080"
    sha256 cellar: :any, arm64_golden_gate: "902264f911c1d7d822a2685a2e20ace142d1046852c00f1a2d8e17e23d8a7deb"
    sha256 cellar: :any, arm64_tahoe:       "0a0bc482f0c7146c069b64f0811057c104a2060989acf742be57a2fa2168a1be"
    sha256 cellar: :any, arm64_sequoia:     "79c2ec40a56d046e0e5a011eacf9b6765c4e7e0d4fb24335d09158ae2d09b55d"
    sha256 cellar: :any, arm64_linux:       "b1e3414496d120435e89b570bbf7e1bc8fc4af05db238c9bde32ca582a50d223"
    sha256 cellar: :any, x86_64_linux:      "7a97b6fe26071260c1ef77b1468cb6d7b5d0138690bc66aa129baff1366f1400"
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
