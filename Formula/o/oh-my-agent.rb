class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.2.1.tgz"
  sha256 "bfc191230c830ee29c67568cb423a809231619bf286f4c41cfca30ee54a22080"
  license "MIT"

  bottle do
    manifest_sha256 "2dc5cf54f7dc1eb54e5f29f568f27dbb68c7535b95cf6e466fc7cd7407f6e31a"
    sha256 cellar: :any, arm64_golden_gate: "e231d3f3456ff855b2c77f989f0379f0356373051325f7f9bd920bdd1cf38e74"
    sha256 cellar: :any, arm64_tahoe:       "6ca6b75cb84d282204075cf4d03f89d307cd82240019084466ca011d0ecad32f"
    sha256 cellar: :any, arm64_sequoia:     "74e5e2cbe55042397dad17b33f599e5d04e6226a8dcc2013f6b543c4983dc050"
    sha256 cellar: :any, arm64_linux:       "223ea4c87c1b0a227d5bfe5ac7f5e24fd9e2fdd0481191539473fd4cf6b040bc"
    sha256 cellar: :any, x86_64_linux:      "b88e651120af3f2731bb762ea79fed787334bcf96f8acafe88203a5b979c0aeb"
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
