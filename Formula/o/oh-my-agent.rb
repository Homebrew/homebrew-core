class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.25.1.tgz"
  sha256 "5f586d31f3d35f194674962255035e493c0eb385c1b975bd85ece708e7fb8e03"
  license "MIT"

  bottle do
    manifest_sha256 "50b98d1ebda48fc454c8429f3cba965d71ac1641202426a19849b6eff3cb8c82"
    sha256 cellar: :any, arm64_golden_gate: "4cceab50d4c48652e10e93088aee89075d7842c8f56f8df10481ba517cda5375"
    sha256 cellar: :any, arm64_tahoe:       "dec255953b69a00d40a64d6184c9b8a6855e4ffbda88dea48094c8e9d77cbdbb"
    sha256 cellar: :any, arm64_sequoia:     "b9bd60b0de5f8fa99deff26e61f844a5f33b6bba4eea2b52fc4a735754e589f9"
    sha256 cellar: :any, arm64_linux:       "96911bff4273060d6522b3a58f7879f895b35f3f795dae65c7507f99a4f05b79"
    sha256 cellar: :any, x86_64_linux:      "b724523e931edfb4119dbc626ac351e3ab79adab6b7a52c7786b687b536cce47"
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
