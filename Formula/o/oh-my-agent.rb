class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.4.1.tgz"
  sha256 "603d027e47c9ea68fbbbd8b6d5d59333c65d06c9a2488f4b93c97c25bfa1b8f4"
  license "MIT"

  bottle do
    manifest_sha256 "b88b4ccd729be5375fe6196a8460d213fc1420f4407551a99616aef2e79038e5"
    sha256 cellar: :any, arm64_golden_gate: "334300e3b3c44b90494363615ab4241e7fd889800c8ee078ed9e667e0da59dce"
    sha256 cellar: :any, arm64_tahoe:       "a3b82bda0e9c2e99b1b1df3fb89915f310c8c08050177762dc0226ebe0bb827a"
    sha256 cellar: :any, arm64_sequoia:     "761b5aa762b816d98aabb87c5a91343565bb7ffe0298825f5e0223be594ab232"
    sha256 cellar: :any, arm64_linux:       "c9ee01d037f4a181b52e34c0579e307ed0db0f40f8a4f3aad1a308697bd86c90"
    sha256 cellar: :any, x86_64_linux:      "d0cbdfcf3acfcf1b078ad828dbd1ef689340e95b46060782a9635b1969fc6aa8"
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
