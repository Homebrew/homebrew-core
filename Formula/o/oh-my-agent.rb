class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.25.0.tgz"
  sha256 "60f72ed224fc28cbfa3ed77f3c6f1e79cb8b44d41ae4eef08148210450197206"
  license "MIT"

  bottle do
    manifest_sha256 "8c8a544a832652d600e85ec200fff72874dd37a2fc4346151388765ff7563a04"
    sha256 cellar: :any, arm64_golden_gate: "ccacfdfc132e32181128ad96ca89568d88d4e3ca0c7ac42187e0134d749e121b"
    sha256 cellar: :any, arm64_tahoe:       "adafad850d2c8cd73da05c543a8d63e1f1c380d837711f3194610d712c25647d"
    sha256 cellar: :any, arm64_sequoia:     "b1c8fc20feb835819ef2f55124d574a57a01c120ae2e5be21e76f5c15fed71a5"
    sha256 cellar: :any, arm64_linux:       "709e586a43e848100051e5d70a830ec24146611e98612fe1ec9a95c47e18efab"
    sha256 cellar: :any, x86_64_linux:      "7d6daa4a8368be023c32ceaf4421f4c823aa733cf0047d86568443c001f490d5"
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
