class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.20.3.tgz"
  sha256 "37f5032f11856e529a100182d615385c4d45bfe274e5e6675970cc3605e9f761"
  license "MIT"

  bottle do
    manifest_sha256 "9ca019fc11c331f88c71b3868d6f6f04f6ee527873baebf2592ef8bea51ddc35"
    sha256 cellar: :any, arm64_golden_gate: "7ec3b0f27e8be66e353730c2c946acb071757fe55cbf2b3219dbe2add7d54c94"
    sha256 cellar: :any, arm64_tahoe:       "651db35aac1ed27db3070fa3b32e5a1c634efbf5c6e34615cdaf325f4be5a515"
    sha256 cellar: :any, arm64_sequoia:     "eac2871230ada4b87390cd949fb2728709dde37659b70f69b8f84e26adbfb9df"
    sha256 cellar: :any, arm64_linux:       "427a7172956ccf299c4df93661fddcf843a9c4013c492418badcfac67a7e8057"
    sha256 cellar: :any, x86_64_linux:      "bd7c334fb3f78c01a5b462e50b121c78ec8932e864dbd183f7e36e6eeb3d3c0f"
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
