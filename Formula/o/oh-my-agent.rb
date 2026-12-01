class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.0.3.tgz"
  sha256 "ffadf7a60afb00fb49e35da904b7eee44ec0c482e096f832fca6678302c0b0f0"
  license "MIT"

  bottle do
    manifest_sha256 "fbca96dd9fddc7ab66a8a342437725c2dc6229c41541aa013eb8ec04b6040386"
    sha256 cellar: :any, arm64_golden_gate: "6aa9ada0827922fb96f059660a34405064c9e8a469b0b9a5adb6efb184beb89a"
    sha256 cellar: :any, arm64_tahoe:       "8e0f34a76accae5233601d478adaf19157250f4bd13c0cc5a8c9e2a1ee01675f"
    sha256 cellar: :any, arm64_sequoia:     "9c0a2e443e6c3993c1e2e07d3f25ff0fdac5c5eaeaaa2fb52d3bb94f1e008d36"
    sha256 cellar: :any, arm64_linux:       "9645f581bf37902b0ed4d2abdf0f3372fb535678a10214e04efcd2ba23e2f218"
    sha256 cellar: :any, x86_64_linux:      "76c073fad164897507c8d1c0c6eb9f0ba7b7e36f91e2625267860bfc83160ffa"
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
