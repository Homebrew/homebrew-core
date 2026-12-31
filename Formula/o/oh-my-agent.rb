class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.23.0.tgz"
  sha256 "c3892d9566695ecdc6efca99bbd7e4d3010d774b5b166363036c018aef1d0c63"
  license "MIT"

  bottle do
    manifest_sha256 "48322a4d032f000ea8438fe9373e8f101ffc677ece25276473157119b77ae1fa"
    sha256 cellar: :any, arm64_golden_gate: "47d67977d037f0c73f66ff686acd4ae07886502e43b7153e96c662bc56ceb7bf"
    sha256 cellar: :any, arm64_tahoe:       "ac2aca598d2bba204cd62a04523d668cc8d1db5c1205ec0abdc1571a12b20cec"
    sha256 cellar: :any, arm64_sequoia:     "381328ca5a5e03a19849a7e659b7b83039021ae98cf9d56d9155f667c4122c84"
    sha256 cellar: :any, arm64_linux:       "281666c8104757eca2ea5cf8f7e8e1c4ee4aba305c5de004300d3f1056b89de5"
    sha256 cellar: :any, x86_64_linux:      "73c1c3abc6b773be5232bff2e2cb89b3385b4843b6196761034102c37a73af2e"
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
